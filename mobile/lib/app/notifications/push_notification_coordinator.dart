import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/common/widgets/toast/app_toast.dart';
import 'package:lifelight/core/logging/app_talker.dart';
import 'package:lifelight/core/notifications/push_message.dart';
import 'package:lifelight/core/notifications/push_notification_service.dart';
import 'package:lifelight/presentation/notification/notification_navigation_service.dart';
import 'package:lifelight/presentation/notification/notification_route_mapper.dart';

/// Turns the push transport's events into app behavior: a toast for a push
/// received in the foreground, a route for one the user tapped.
///
/// Owned by the app composition rather than by [PushNotificationService],
/// which is why the navigator arrives through [resolveContext] — a callback the
/// owner backs with its own router — instead of a `BuildContext` held statically
/// inside the transport.
class PushNotificationCoordinator {
  PushNotificationCoordinator({
    required this.service,
    required this.resolveContext,
    this.navigationService,
  });

  /// The FCM transport whose events this coordinator interprets.
  final PushNotificationService service;

  /// Reads back the current navigator context from the owner's router. A
  /// callback rather than a stored context, so the transport never holds one.
  final BuildContext? Function() resolveContext;

  /// Resolves destinations that depend on server state; absent where only
  /// static route mapping is needed.
  final NotificationNavigationService? navigationService;

  /// Deep links already being navigated, so one push creates at most one route.
  ///
  /// A key is released once its navigation completes (i.e. once the route it
  /// opened is popped), after which a later deliberate tap may navigate again.
  final Set<String> _activeMessageKeys = <String>{};

  StreamSubscription<PushMessage>? _foregroundSub;
  StreamSubscription<PushMessage>? _openedSub;

  @visibleForTesting
  bool get debugDiagnosticsEnabled => kDebugMode;

  /// Subscribes to the transport. A repeat call is a no-op, so the coordinator
  /// never ends up handling one push twice.
  void start() {
    _foregroundSub ??= service.foregroundMessages.listen(_onForegroundMessage);
    _openedSub ??= service.openedMessages.listen(_onOpenedMessage);
  }

  /// Detaches from the transport. Call when the owning app widget is disposed.
  ///
  /// Cancelling takes effect immediately — no further event is delivered — so
  /// the returned futures are not awaited; this is called from a synchronous
  /// `State.dispose`.
  void dispose() {
    unawaited(_foregroundSub?.cancel());
    unawaited(_openedSub?.cancel());
    _foregroundSub = null;
    _openedSub = null;
    _activeMessageKeys.clear();
  }

  void _onForegroundMessage(PushMessage message) {
    final text = [message.title, message.body].nonNulls.join(' — ');
    if (text.isEmpty) return;
    AppToast.show(message: text);
  }

  /// Navigates to the destination a tapped push names in its `data` payload.
  ///
  /// Deferred to after the current frame because a terminated-app launch
  /// resolves the tap before the navigator has mounted, when
  /// [resolveContext] is still null. A push whose type has no destination (or
  /// that this build does not recognise) is a no-op: the notification itself
  /// was the whole message.
  void _onOpenedMessage(PushMessage message) {
    final location = NotificationRouteMapper.locationForPushData(message.data);
    _debugLog(
      () =>
          '[Push] tapped/launched: data=${message.data} '
          'title=${message.title} id=${message.messageId} '
          '-> ${location ?? "no destination for this type"}',
    );
    if (location == null) return;

    final messageKey = _messageKey(message);
    if (!_activeMessageKeys.add(messageKey)) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final context = resolveContext();
      if (context == null) {
        _activeMessageKeys.remove(messageKey);
        appTalker.error(
          'Dropped a push deep link to $location: no navigator mounted',
        );
        return;
      }
      final resolver = navigationService;
      if (resolver != null) {
        _debugLog(() => '[Push] resolving stateful destination from $location');
        unawaited(
          resolver
              .followPushData(context, message.data)
              .whenComplete(() => _activeMessageKeys.remove(messageKey)),
        );
        return;
      }

      _debugLog(() => '[Push] navigating to $location');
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

  String _messageKey(PushMessage message) {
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

  void _debugLog(String Function() message) {
    if (debugDiagnosticsEnabled) appTalker.debug(message());
  }
}
