import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:lifelight/app/app.dart';
import 'package:lifelight/app/di/injection.dart';
import 'package:lifelight/core/logging/app_bloc_observer.dart';
import 'package:lifelight/core/notifications/push_notification_service.dart';
import 'package:lifelight/firebase_options.dart';
import 'package:lifelight/presentation/notification/notification_navigation_service.dart';

/// Handles a data push that arrives while the app is backgrounded.
///
/// Runs in its own isolate with no access to the app's state, so it does no
/// work: the notification is displayed by the OS, and the tap is routed by
/// `PushNotificationService` once the app is resumed. FCM nonetheless requires
/// a registered handler for background delivery to behave consistently, so
/// this exists deliberately empty rather than being omitted.
@pragma('vm:entry-point')
Future<void> _onBackgroundMessage(RemoteMessage message) async {}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations(<DeviceOrientation>[
    DeviceOrientation.portraitUp,
  ]);
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  FirebaseMessaging.onBackgroundMessage(_onBackgroundMessage);
  Bloc.observer = const AppBlocObserver();
  await dotenv.load();
  await configureDependencies();
  // Push notifications are best-effort: the service swallows its own errors,
  // so this never blocks startup.
  final pushService = sl<PushNotificationService>();
  unawaited(pushService.init());
  runApp(
    LifelightApp(
      // The transport publishes events; the app decides the toast and route.
      pushNotificationService: pushService,
      notificationNavigationService: sl<NotificationNavigationService>(),
    ),
  );
}
