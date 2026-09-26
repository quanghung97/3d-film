import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'package:injectable/injectable.dart';
import 'package:lifelight/app/router/app_router.dart';
import 'package:lifelight/common/widgets/toast/app_toast.dart';
import 'package:lifelight/core/logging/app_talker.dart';
import 'package:lifelight/domain/notification/entities/device_platform.dart';
import 'package:lifelight/domain/notification/entities/notification_permission_state.dart';
import 'package:lifelight/domain/notification/i_notification_permission_manager.dart';
import 'package:lifelight/domain/notification/i_notification_repository.dart';
import 'package:lifelight/presentation/notification/notification_navigation_service.dart';
import 'package:lifelight/presentation/notification/notification_route_mapper.dart';

/// Receives FCM push notifications, owns this device's token registration, and
/// requests notification permission.
///
/// Every step is best-effort: a platform or network failure is logged via
/// [appTalker] and swallowed, so a notification error never crashes startup or
/// blocks sign-in/sign-out. Foreground pushes surface as an in-app [AppToast]
/// (no local-notification banner — this project ships push-only notifications)
/// and are also republished on [foregroundPushData] for a feature that wants
/// to react immediately rather than wait for its own poll.
///
/// Token lifecycle is driven from auth, not from here: [registerCurrentToken]
/// once a session exists and [unregisterCurrentToken] before one is torn down.
/// Only auth knows when a bearer token is available to authenticate the call.
@lazySingleton
class PushNotificationService implements INotificationPermissionManager {
  PushNotificationService(
    this._messaging,
    this._notificationRepository, {
    // Keep the public named parameter stable for generated DI while retaining
    // a private field for this implementation detail.
    NotificationNavigationService? navigationService,
  }) {
    _navigationService = navigationService;
  }

  final FirebaseMessaging _messaging;
  final INotificationRepository _notificationRepository;
  late final NotificationNavigationService? _navigationService;
  final Set<String> _activeMessageKeys = <String>{};

  StreamSubscription<String>? _tokenRefreshSub;
  StreamSubscription<RemoteMessage>? _onMessageSub;
  StreamSubscription<RemoteMessage>? _onMessageOpenedSub;

  final _foregroundPushController =
      StreamController<Map<String, dynamic>>.broadcast();

  /// The `data` payload of every push received while the app is foregrounded.
  ///
  /// Deliberately `Map<String, dynamic>`, not [RemoteMessage]: the same shape
  /// [NotificationRouteMapper.locationForPushData] already reads, so a
  /// listener depends on the wire payload, not the FCM SDK. Broadcast, so any
  /// number of features can listen without racing each other.
  Stream<Map<String, dynamic>> get foregroundPushData =>
      _foregroundPushController.stream;

  /// Whether a session is currently signed in.
  ///
  /// `onTokenRefresh` fires on FCM's schedule, including while signed out —
  /// when registering could only earn a 401. Gating on this keeps the refresh
  /// listener from issuing doomed requests.
  bool _hasSession = false;

  /// Initializes FCM: requests authorization and subscribes to token refresh +
  /// foreground messages. Safe to call at bootstrap; never throws.
  Future<void> init() async {
    // TEMP DEBUG (unconditional — not gated by kDebugMode — remove once the
    // simulator push issue is diagnosed).
    debugPrint('🔔 [PushInit] init() starting');
    try {
      final settings = await _requestPermission();
      debugPrint(
        '🔔 [PushInit] permission status: ${settings?.authorizationStatus}',
      );
      _tokenRefreshSub = _messaging.onTokenRefresh.listen(
        _onTokenRefreshed,
        onError: (Object e, StackTrace st) =>
            appTalker.error('FCM onTokenRefresh error', e, st),
      );
      _onMessageSub = FirebaseMessaging.onMessage.listen(
        _onForegroundMessage,
        onError: (Object e, StackTrace st) {
          debugPrint('🔔 [PushInit] onMessage STREAM ERROR: $e');
          appTalker.error('FCM onMessage stream error', e, st);
        },
      );
      // Tapped while the app was backgrounded.
      _onMessageOpenedSub = FirebaseMessaging.onMessageOpenedApp.listen(
        _routeFromMessage,
        onError: (Object e, StackTrace st) =>
            appTalker.error('FCM onMessageOpenedApp stream error', e, st),
      );
      debugPrint('🔔 [PushInit] onMessage/onMessageOpenedApp listeners wired');
      // Tapped while the app was terminated: the launch message is delivered
      // once, here, instead of through the stream above.
      final initialMessage = await _messaging.getInitialMessage();
      if (kDebugMode) {
        appTalker.debug(
          '[Push] getInitialMessage: '
          '${initialMessage == null ? "none (not a cold-start tap)" : initialMessage.data}',
        );
      }
      if (initialMessage != null) _routeFromMessage(initialMessage);
      debugPrint('🔔 [PushInit] init() completed successfully');
    } on Exception catch (e, st) {
      debugPrint('🔔 [PushInit] init() THREW: $e');
      appTalker.error('Failed to init push notifications', e, st);
    }
  }

  /// Cancels the foreground listeners. Call only if the service is torn down.
  Future<void> dispose() async {
    await _tokenRefreshSub?.cancel();
    await _onMessageSub?.cancel();
    await _onMessageOpenedSub?.cancel();
    await _foregroundPushController.close();
    _activeMessageKeys.clear();
  }

  /// Registers this device's current token against the signed-in user.
  ///
  /// Call once a session exists. Best-effort: a failure costs the user push
  /// notifications, not their sign-in.
  Future<void> registerCurrentToken() async {
    _hasSession = true;
    await _register(await _currentToken());
  }

  /// Unregisters this device's token so a signed-out device stops receiving
  /// this user's notifications.
  ///
  /// Must run BEFORE the local session is cleared — the request needs the
  /// bearer token to authenticate.
  Future<void> unregisterCurrentToken() async {
    _hasSession = false;
    final token = await _currentToken();
    if (token == null) return;
    try {
      await _notificationRepository.unregisterDeviceToken(token);
    } on Exception catch (e, st) {
      // The session is going away regardless. A row left behind is pruned
      // server-side once FCM reports the token dead on a later send.
      appTalker.error('Failed to unregister FCM device token', e, st);
    }
  }

  @override
  Future<NotificationPermissionState> getNotificationPermission() async {
    try {
      final settings = await _messaging.getNotificationSettings();
      return _mapPermissionStatus(settings.authorizationStatus);
    } on Exception catch (e, st) {
      appTalker.error('Failed to read FCM permission', e, st);
      return NotificationPermissionState.unableToDetermine;
    }
  }

  @override
  Future<NotificationPermissionState> requestNotificationPermission() async {
    final settings = await _requestPermission();
    return settings == null
        ? NotificationPermissionState.unableToDetermine
        : _mapPermissionStatus(settings.authorizationStatus);
  }

  @override
  Future<void> openNotificationSettings() async {
    try {
      await Geolocator.openAppSettings();
    } on Exception catch (e, st) {
      appTalker.error('Failed to open notification settings', e, st);
    }
  }

  void _onTokenRefreshed(String token) {
    // FCM rotated the token: the previous one is dead, so the new one must be
    // registered or this device silently stops receiving pushes.
    if (!_hasSession) return;
    unawaited(_register(token));
  }

  Future<String?> _currentToken() async {
    try {
      return await _messaging.getToken();
    } on Exception catch (e, st) {
      appTalker.error('Failed to get FCM token', e, st);
      return null;
    }
  }

  /// The platform this device registers as.
  ///
  /// An overridable seam rather than a direct [DevicePlatform.current] call:
  /// under `flutter test` the host is macOS, so the real resolver returns
  /// `null` and registration would silently no-op in every test.
  @visibleForTesting
  DevicePlatform? resolvePlatform() => DevicePlatform.current();

  Future<void> _register(String? token) async {
    if (token == null) return;
    // Only iOS and Android ship push; any other host has nothing to register.
    final platform = resolvePlatform();
    if (platform == null) return;

    try {
      await _notificationRepository.registerDeviceToken(
        token: token,
        platform: platform,
      );
    } on Exception catch (e, st) {
      appTalker.error('Failed to register FCM device token', e, st);
    }
  }

  Future<NotificationSettings?> _requestPermission() async {
    try {
      return await _messaging.requestPermission();
    } on Exception catch (e, st) {
      appTalker.error('Failed to request FCM permission', e, st);
      return null;
    }
  }

  NotificationPermissionState _mapPermissionStatus(
    AuthorizationStatus status,
  ) => switch (status) {
    AuthorizationStatus.authorized => NotificationPermissionState.authorized,
    AuthorizationStatus.provisional => NotificationPermissionState.provisional,
    AuthorizationStatus.notDetermined =>
      NotificationPermissionState.notDetermined,
    AuthorizationStatus.denied => NotificationPermissionState.denied,
    AuthorizationStatus.deniedPermanently =>
      NotificationPermissionState.deniedPermanently,
  };

  /// Navigates to the destination a tapped push names in its `data` payload.
  ///
  /// Deferred to after the current frame because a terminated-app launch
  /// resolves `getInitialMessage` before the navigator has mounted, when
  /// `rootNavigatorKey.currentContext` is still null. A push whose type has no
  /// destination (or that this build does not recognise) is a no-op: the
  /// notification itself was the whole message.
  @visibleForTesting
  void routeFromMessage(RemoteMessage message) => _routeFromMessage(message);

  void _routeFromMessage(RemoteMessage message) {
    // TEMP DEBUG (unconditional — remove once diagnosed).
    debugPrint('🔔 [PushRoute] _routeFromMessage fired, data=${message.data}');
    final location = NotificationRouteMapper.locationForPushData(message.data);
    debugPrint('🔔 [PushRoute] resolved location=$location');
    if (kDebugMode) {
      appTalker.debug(
        '[Push] tapped/launched: data=${message.data} '
        '-> ${location ?? "no destination for this type"}',
      );
    }
    if (location == null) return;

    final messageKey = _messageKey(message);
    if (!_activeMessageKeys.add(messageKey)) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final context = rootNavigatorKey.currentContext;
      if (context == null) {
        _activeMessageKeys.remove(messageKey);
        appTalker.error(
          'Dropped a push deep link to $location: no navigator mounted',
        );
        return;
      }
      final navigationService = _navigationService;
      if (navigationService != null) {
        if (kDebugMode) {
          appTalker.debug(
            '[Push] resolving stateful destination from $location',
          );
        }
        unawaited(
          navigationService
              .followPushData(context, message.data)
              .whenComplete(() => _activeMessageKeys.remove(messageKey)),
        );
        return;
      }

      if (kDebugMode) appTalker.debug('[Push] navigating to $location');
      final router = GoRouter.of(context);
      if (router.state.uri.toString() == location) {
        _activeMessageKeys.remove(messageKey);
        return;
      }
      unawaited(
        router
            .push(location)
            .whenComplete(() => _activeMessageKeys.remove(messageKey)),
      );
    });
    // A post-frame callback only runs once a frame is actually produced, and
    // a tap arriving on an idle app schedules none — without this the
    // navigation would wait for the next unrelated repaint.
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  String _messageKey(RemoteMessage message) {
    final messageId = message.messageId;
    if (messageId != null && messageId.isNotEmpty) return 'message:$messageId';

    final notificationId = message.data['notificationId'];
    if (notificationId is String && notificationId.isNotEmpty) {
      return 'notification:$notificationId';
    }

    final type = message.data[NotificationRouteMapper.typeKey];
    final turnId = message.data[NotificationRouteMapper.turnIdKey];
    return 'payload:$type:$turnId';
  }

  /// Handles a push received while the app is foregrounded: the existing
  /// toast, plus republishing its `data` on [foregroundPushData].
  ///
  /// Exposed for tests the same way [routeFromMessage] is — `init()` is the
  /// only production caller, since it is what wires this to the real FCM
  /// stream.
  @visibleForTesting
  void handleForegroundMessage(RemoteMessage message) =>
      _onForegroundMessage(message);

  void _onForegroundMessage(RemoteMessage message) {
    // TEMP DEBUG (unconditional — remove once diagnosed).
    debugPrint(
      '🔔 [PushForeground] _onForegroundMessage FIRED, data=${message.data}, '
      'notification.title=${message.notification?.title}',
    );
    if (kDebugMode) {
      appTalker.debug(
        '[Push] foreground (app open): data=${message.data} — this never '
        'navigates on its own; only a tap (see _routeFromMessage) does',
      );
    }
    _showForegroundToast(message);
    _foregroundPushController.add(message.data);
  }

  void _showForegroundToast(RemoteMessage message) {
    final title = message.notification?.title;
    final body = message.notification?.body;
    final text = [title, body].nonNulls.join(' — ');
    if (text.isEmpty) return;
    AppToast.show(message: text);
  }
}
