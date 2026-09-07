import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:injectable/injectable.dart';
import 'package:lifelight/common/widgets/toast/app_toast.dart';
import 'package:lifelight/core/logging/app_talker.dart';

/// Receives FCM push notifications and requests notification permission.
///
/// Every step is best-effort: a platform failure is logged via [appTalker]
/// and swallowed so a notification error never crashes startup. Foreground
/// pushes surface as an in-app [AppToast] (no local-notification banner —
/// this base project ships push-only notifications).
@lazySingleton
class PushNotificationService {
  PushNotificationService(this._messaging);

  final FirebaseMessaging _messaging;

  StreamSubscription<String>? _tokenRefreshSub;
  StreamSubscription<RemoteMessage>? _onMessageSub;

  /// Initializes FCM: requests authorization, logs the current token, and
  /// subscribes to token refresh + foreground messages. Safe to call at
  /// bootstrap; never throws.
  Future<void> init() async {
    try {
      await _requestPermission();
      await _logCurrentToken();
      _tokenRefreshSub = _messaging.onTokenRefresh.listen(
        _logToken,
        onError: (Object e, StackTrace st) =>
            appTalker.error('FCM onTokenRefresh error', e, st),
      );
      _onMessageSub = FirebaseMessaging.onMessage.listen(
        _showForegroundToast,
        onError: (Object e, StackTrace st) =>
            appTalker.error('FCM onMessage stream error', e, st),
      );
    } on Exception catch (e, st) {
      appTalker.error('Failed to init push notifications', e, st);
    }
  }

  /// Cancels the foreground listeners. Call only if the service is torn down.
  Future<void> dispose() async {
    await _tokenRefreshSub?.cancel();
    await _onMessageSub?.cancel();
  }

  Future<void> _requestPermission() async {
    try {
      await _messaging.requestPermission();
    } on Exception catch (e, st) {
      appTalker.error('Failed to request FCM permission', e, st);
    }
  }

  Future<void> _logCurrentToken() async {
    try {
      final token = await _messaging.getToken();
      if (token != null) _logToken(token);
    } on Exception catch (e, st) {
      appTalker.error('Failed to get FCM token', e, st);
    }
  }

  void _logToken(String token) {
    // TODO(replace-api): POST this token to a real device-token endpoint
    // once one exists — for now it is only logged.
    appTalker.info('FCM device token: $token');
  }

  void _showForegroundToast(RemoteMessage message) {
    final title = message.notification?.title;
    final body = message.notification?.body;
    final text = [title, body].nonNulls.join(' — ');
    if (text.isEmpty) return;
    AppToast.show(message: text);
  }
}
