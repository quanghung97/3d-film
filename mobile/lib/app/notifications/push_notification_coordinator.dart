import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:astara/common/widgets/toast/app_toast.dart';
import 'package:astara/core/logging/app_talker.dart';
import 'package:astara/core/bloc/auth/auth_bloc.dart';
import 'package:astara/core/bloc/app_bloc_status.dart';
import 'package:astara/core/notifications/push_message.dart';
import 'package:astara/core/notifications/push_notification_service.dart';
import 'package:astara/domain/notification/entities/notification_entity.dart';
import 'package:astara/presentation/notification/notification_navigation_service.dart';
import 'package:astara/presentation/notification/notification_route_mapper.dart';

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
    this.readAuthState,
    this.authChanges,
    this.isConversationDetailVisible,
  });

  /// The FCM transport whose events this coordinator interprets.
  final PushNotificationService service;

  /// Reads back the current navigator context from the owner's router. A
  /// callback rather than a stored context, so the transport never holds one.
  final BuildContext? Function() resolveContext;

  /// Resolves destinations that depend on server state; absent where only
  /// static route mapping is needed.
  final NotificationNavigationService? navigationService;

  /// App-owned auth boundary. Without it, push ownership cannot be verified.
  final AuthState Function()? readAuthState;
  final Stream<AuthState>? authChanges;
  final bool Function()? isConversationDetailVisible;
  StreamSubscription<AuthState>? _authSub;
  PushMessage? _pendingMessage;
  String? _sessionUserId;
  bool _drainScheduled = false;
  bool _disposed = false;

  /// In-flight keys avoid concurrent resolution; handled keys suppress repeated
  /// delivery of the same push for the current signed-in session.
  final Set<String> _activeMessageKeys = <String>{};
  final Set<String> _handledMessageKeys = <String>{};
  final Set<String> _filmToastKeys = <String>{};

  StreamSubscription<PushMessage>? _foregroundSub;
  StreamSubscription<PushMessage>? _openedSub;

  @visibleForTesting
  bool get debugDiagnosticsEnabled => kDebugMode;

  /// Subscribes to the transport. A repeat call is a no-op, so the coordinator
  /// never ends up handling one push twice.
  void start() {
    _disposed = false;
    _sessionUserId = readAuthState?.call().user?.id;
    _authSub ??= authChanges?.listen(_onAuthChanged);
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
    _handledMessageKeys.clear();
    _filmToastKeys.clear();
    unawaited(_authSub?.cancel());
    _authSub = null;
    _pendingMessage = null;
    _disposed = true;
  }

  bool _isAuthenticatedOwner(PushMessage message) {
    final state = readAuthState?.call();
    return state is AuthAuthenticated &&
        state.logoutStatus != AppBlocStatus.loading &&
        state.deleteAccountStatus != AppBlocStatus.loading &&
        message.recipientUserId != null &&
        message.recipientUserId == state.user.id;
  }

  void _onForegroundMessage(PushMessage message) {
    if (!_isAuthenticatedOwner(message)) return;
    if (message.data['type'] == 'ask-answered' &&
        isConversationDetailVisible?.call() == true) {
      return;
    }
    final text = [message.title, message.body].nonNulls.join(' — ');
    if (text.isEmpty) return;
    if (message.data[NotificationRouteMapper.typeKey] ==
            NotificationType.filmReady.wireValue &&
        !_filmToastKeys.add(_messageKey(message))) {
      return;
    }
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
    final auth = readAuthState?.call();
    if (auth == null || message.recipientUserId == null) return;
    final userId = auth.user?.id;
    if (userId != null && message.recipientUserId != userId) return;
    final location = NotificationRouteMapper.locationForPushData(message.data);
    if (navigationService == null && location == null) return;
    final messageKey = _messageKey(message);
    if (_handledMessageKeys.contains(messageKey) ||
        _activeMessageKeys.contains(messageKey) ||
        _pendingMessage != null &&
            _messageKey(_pendingMessage!) == messageKey) {
      return;
    }
    // One pending intent survives startup, login and onboarding. The newest
    // deliberate tap replaces any earlier intent that has not run.
    _pendingMessage = message;
    navigationReady();
  }

  void _onAuthChanged(AuthState state) {
    final userId = state.user?.id;
    if (_sessionUserId != null && userId != _sessionUserId) {
      _pendingMessage = null;
      _activeMessageKeys.clear();
      _handledMessageKeys.clear();
      _filmToastKeys.clear();
      navigationService?.resetSession();
    }
    _sessionUserId = userId;
    navigationReady();
  }

  /// Called after the app navigator mounts and whenever auth becomes ready.
  void navigationReady() {
    if (_disposed || _drainScheduled || _pendingMessage == null) return;
    if (readAuthState?.call() is! AuthAuthenticated) return;
    _drainScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _drainScheduled = false;
      if (_disposed || readAuthState?.call() is! AuthAuthenticated) return;
      final message = _pendingMessage;
      if (message == null) return;
      if (!_isAuthenticatedOwner(message)) {
        _pendingMessage = null;
        return;
      }
      final context = resolveContext();
      if (context == null) return;
      _pendingMessage = null;
      final messageKey = _messageKey(message);
      if (!_activeMessageKeys.add(messageKey)) return;
      _handledMessageKeys.add(messageKey);
      final resolver = navigationService;
      if (resolver != null) {
        _debugLog(() => '[Push] resolving owned notification');
        unawaited(
          resolver
              .followPushData(context, message.data)
              .whenComplete(() => _activeMessageKeys.remove(messageKey)),
        );
        return;
      }
      final location = NotificationRouteMapper.locationForPushData(
        message.data,
      );
      if (location == null) {
        _activeMessageKeys.remove(messageKey);
        return;
      }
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
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  String _messageKey(PushMessage message) {
    final notificationId = message.data['notificationId'];
    if (notificationId is String && notificationId.isNotEmpty) {
      return 'notification:$notificationId';
    }
    final messageId = message.messageId;
    if (messageId != null && messageId.isNotEmpty) return 'message:$messageId';

    final type = message.data[NotificationRouteMapper.typeKey];
    final turnId = message.data[NotificationRouteMapper.turnIdKey];
    return 'payload:$type:$turnId';
  }

  void _debugLog(String Function() message) {
    if (debugDiagnosticsEnabled) appTalker.debug(message());
  }
}
