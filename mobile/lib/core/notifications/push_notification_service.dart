import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:injectable/injectable.dart';
import 'package:lifelight/core/logging/app_talker.dart';
import 'package:lifelight/core/notifications/push_message.dart';
import 'package:lifelight/domain/core/failures/app_failure.dart';
import 'package:lifelight/domain/notification/entities/device_platform.dart';
import 'package:lifelight/domain/notification/entities/notification_permission_state.dart';
import 'package:lifelight/domain/notification/i_notification_permission_manager.dart';
import 'package:lifelight/domain/notification/i_notification_repository.dart';

/// The FCM transport: permission, this device's token, and the push events
/// Firebase delivers.
///
/// Deliberately knows nothing about routes, navigation or toasts. It publishes
/// [foregroundMessages] and [openedMessages] as typed [PushMessage]s, and the
/// app composition (see `app/notifications/push_notification_coordinator.dart`)
/// decides what a push does to the UI. Keeping the SDK on this side of the
/// boundary is the point: a listener depends on the wire payload, not on
/// `RemoteMessage`.
///
/// Every step is best-effort: a platform or network failure is logged via
/// [appTalker] and swallowed, so a notification error never crashes startup or
/// blocks sign-in/sign-out.
///
/// Token lifecycle is driven from auth, not from here: [registerCurrentToken]
/// once a session exists and [unregisterCurrentToken] before one is torn down.
/// Only auth knows when a bearer token is available to authenticate the call.
@lazySingleton
class PushNotificationService implements INotificationPermissionManager {
  PushNotificationService(this._messaging, this._notificationRepository);

  final FirebaseMessaging _messaging;
  final INotificationRepository _notificationRepository;

  @visibleForTesting
  bool get debugDiagnosticsEnabled => kDebugMode;

  StreamSubscription<String>? _tokenRefreshSub;
  StreamSubscription<RemoteMessage>? _onMessageSub;
  StreamSubscription<RemoteMessage>? _onMessageOpenedSub;

  /// Whether [init] already wired the FCM listeners.
  ///
  /// Set before the first `await` so two concurrent `init()` calls still
  /// subscribe once: a second set of listeners would deliver every push twice.
  bool _initialized = false;

  final _foregroundController = StreamController<PushMessage>.broadcast();

  final _openedController = StreamController<PushMessage>();

  /// Every push received while the app is foregrounded.
  ///
  /// Broadcast, so any number of features can listen without racing each
  /// other. Carries no UI decision: the app shows the toast.
  Stream<PushMessage> get foregroundMessages => _foregroundController.stream;

  /// Every push the user tapped, whether the app was backgrounded or launched
  /// by the tap itself.
  ///
  /// Single-subscription on purpose, for the one navigation owner: a tap that
  /// launched the app from terminated is resolved by [init] before the app can
  /// compose that owner, and only a single-subscription stream buffers it until
  /// the listener arrives. A broadcast stream would silently drop the
  /// cold-start deep link.
  Stream<PushMessage> get openedMessages => _openedController.stream;

  /// Whether a session is currently signed in.
  ///
  /// `onTokenRefresh` fires on FCM's schedule, including while signed out —
  /// when registering could only earn a 401. Gating on this keeps the refresh
  /// listener from issuing doomed requests.
  bool _hasSession = false;
  int _sessionRevision = 0;
  Future<void> _tokenOperation = Future<void>.value();

  Future<void> _queueTokenOperation(Future<void> Function() operation) {
    final next = _tokenOperation.then((_) => operation());
    _tokenOperation = next.catchError((Object _) {});
    return next;
  }

  bool _ownsSession(int revision) =>
      _hasSession && revision == _sessionRevision;

  /// Initializes FCM: requests authorization and subscribes to token refresh +
  /// foreground/tap messages. Safe to call at bootstrap; never throws, and a
  /// repeat call is a no-op.
  Future<void> init() async {
    if (_initialized) {
      _debugLog(() => '🔔 [PushInit] init() already wired — ignoring');
      return;
    }
    _initialized = true;
    _debugLog(() => '🔔 [PushInit] init() starting');
    try {
      final settings = await _requestPermission();
      _debugLog(
        () =>
            '🔔 [PushInit] permission status: '
            '${settings?.authorizationStatus}',
      );
      _tokenRefreshSub = _messaging.onTokenRefresh.listen(
        _onTokenRefreshed,
        onError: (Object e, StackTrace st) =>
            appTalker.error('FCM onTokenRefresh error', e, st),
      );
      _onMessageSub = FirebaseMessaging.onMessage.listen(
        _onForegroundMessage,
        onError: (Object e, StackTrace st) {
          _debugLog(() => '🔔 [PushInit] onMessage STREAM ERROR: $e');
          appTalker.error('FCM onMessage stream error', e, st);
        },
      );
      // Tapped while the app was backgrounded.
      _onMessageOpenedSub = FirebaseMessaging.onMessageOpenedApp.listen(
        _onOpenedMessage,
        onError: (Object e, StackTrace st) =>
            appTalker.error('FCM onMessageOpenedApp stream error', e, st),
      );
      _debugLog(
        () => '🔔 [PushInit] onMessage/onMessageOpenedApp listeners wired',
      );
      // Tapped while the app was terminated: the launch message is delivered
      // once, here, instead of through the stream above.
      final initialMessage = await _messaging.getInitialMessage();
      _debugLog(
        () =>
            '[Push] getInitialMessage: '
            '${initialMessage == null ? "none (not a cold-start tap)" : initialMessage.data}',
      );
      if (initialMessage != null) _onOpenedMessage(initialMessage);
      _debugLog(() => '🔔 [PushInit] init() completed successfully');
    } on Exception catch (e, st) {
      _debugLog(() => '🔔 [PushInit] init() THREW: $e');
      appTalker.error('Failed to init push notifications', e, st);
    }
  }

  /// Cancels the FCM listeners and closes the event streams.
  ///
  /// Wired as the GetIt dispose callback for this singleton, so a container
  /// reset tears the transport down instead of leaving a listener attached to
  /// FCM's static streams.
  @disposeMethod
  Future<void> dispose() async {
    _hasSession = false;
    ++_sessionRevision;
    await _tokenRefreshSub?.cancel();
    await _onMessageSub?.cancel();
    await _onMessageOpenedSub?.cancel();
    _tokenRefreshSub = null;
    _onMessageSub = null;
    _onMessageOpenedSub = null;
    await _foregroundController.close();
    // Not awaited: a single-subscription controller's `close()` future only
    // completes once its listener receives the done event, so awaiting it would
    // hang forever when nothing ever subscribed. The stream is closed
    // synchronously regardless.
    unawaited(_openedController.close());
    _initialized = false;
  }

  /// Registers this device's current token against the signed-in user.
  ///
  /// Call once a session exists. Best-effort: a failure costs the user push
  /// notifications, not their sign-in.
  Future<void> registerCurrentToken() {
    _hasSession = true;
    final revision = ++_sessionRevision;
    return _queueTokenOperation(() async {
      final token = await _currentToken();
      if (_ownsSession(revision)) await _register(token);
    });
  }

  /// Unregisters this device's token so a signed-out device stops receiving
  /// this user's notifications.
  ///
  /// Must run BEFORE the local session is cleared — the request needs the
  /// bearer token to authenticate.
  Future<void> unregisterCurrentToken() {
    _hasSession = false;
    ++_sessionRevision;
    return _queueTokenOperation(() async {
      try {
        final token = await _currentToken();
        if (token != null) {
          await _notificationRepository.unregisterDeviceToken(token);
        }
      } on Exception catch (e, st) {
        if (!_isCancelled(e)) {
          appTalker.error('Failed to unregister FCM device token', e, st);
        }
      } finally {
        await _deleteNativeToken();
      }
    });
  }

  /// Invalidates the native token after the server has already removed it,
  /// for example when account deletion revoked the departing credentials.
  Future<void> deleteCurrentToken() {
    _hasSession = false;
    ++_sessionRevision;
    return _queueTokenOperation(_deleteNativeToken);
  }

  Future<void> _deleteNativeToken() async {
    try {
      await _messaging.deleteToken();
    } on Exception catch (e, st) {
      appTalker.error('Failed to delete native FCM token', e, st);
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
    final revision = _sessionRevision;
    unawaited(
      _queueTokenOperation(() async {
        if (_ownsSession(revision)) await _register(token);
      }),
    );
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
      if (!_isCancelled(e)) {
        appTalker.error('Failed to register FCM device token', e, st);
      }
    }
  }

  bool _isCancelled(Object error) => error is AppFailure && error.isCancelled;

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

  /// Publishes a tapped push on [openedMessages].
  ///
  /// Exposed for tests the same way [handleForegroundMessage] is — `init()` is
  /// the only production caller, since it is what wires this to the real FCM
  /// streams.
  @visibleForTesting
  void handleOpenedMessage(RemoteMessage message) => _onOpenedMessage(message);

  void _onOpenedMessage(RemoteMessage message) {
    final push = message.toPushMessage();
    _debugLog(
      () =>
          '[Push] tapped/launched: data=${push.data} '
          'title=${push.title} id=${push.messageId}',
    );
    if (_openedController.isClosed) return;
    _openedController.add(push);
  }

  /// Publishes a foregrounded push on [foregroundMessages].
  ///
  /// Exposed for tests; `init()` is the only production caller.
  @visibleForTesting
  void handleForegroundMessage(RemoteMessage message) =>
      _onForegroundMessage(message);

  void _onForegroundMessage(RemoteMessage message) {
    final push = message.toPushMessage();
    _debugLog(
      () =>
          '[Push] foreground (app open): data=${push.data} — this never '
          'navigates on its own; only a tap does; '
          'title=${push.title} id=${push.messageId}',
    );
    _foregroundController.add(push);
  }

  void _debugLog(String Function() message) {
    if (debugDiagnosticsEnabled) appTalker.debug(message());
  }
}

extension on RemoteMessage {
  PushMessage toPushMessage() => PushMessage(
    data: data,
    messageId: messageId,
    title: notification?.title,
    body: notification?.body,
  );
}
