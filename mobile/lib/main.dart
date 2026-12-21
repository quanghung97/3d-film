import 'dart:async';

import 'package:chucker_flutter/chucker_flutter.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:astara/app/app.dart';
import 'package:astara/app/di/injection.dart';
import 'package:astara/core/analytics/ads_consent_service.dart';
import 'package:astara/core/analytics/apple_ads_attribution.dart';
import 'package:astara/core/analytics/tiktok_ads_events.dart';
import 'package:astara/core/bloc/auth/auth_bloc.dart';
import 'package:astara/core/config/app_config.dart';
import 'package:astara/core/logging/app_bloc_observer.dart';
import 'package:astara/core/notifications/push_notification_service.dart';
import 'package:astara/data/film/film_voice_pack_store.dart';
import 'package:astara/firebase_options.dart';
import 'package:astara/presentation/notification/notification_navigation_service.dart';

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
  // The inspector opens from the LOG button, so Chucker's own toast is off.
  // SHOW_CHUCKER also lets it record in release builds.
  ChuckerFlutter.showNotification = false;
  ChuckerFlutter.showOnRelease = AppConfig.showChucker;
  await dotenv.load();
  await configureDependencies();
  final adsConsent = sl<AdsConsentService>();
  sl<TikTokAdsEvents>().attach();
  sl<AppleAdsAttribution>().attach(sl<AuthBloc>());
  unawaited(adsConsent.initialize());
  // Push notifications are best-effort: the service swallows its own errors,
  // so this never blocks startup.
  final pushService = sl<PushNotificationService>();
  // Permission UI must be presented over a rendered destination, not the
  // unpainted Flutter surface underneath the native launch screen.
  unawaited(
    WidgetsBinding.instance.waitUntilFirstFrameRasterized.then(
      (_) => pushService.init(),
    ),
  );
  // Keep the platform launch screen until the restored locale and initial
  // router destination have produced a ready frame (including login images).
  final binding = WidgetsBinding.instance;
  binding.deferFirstFrame();
  runApp(
    AstaraApp(
      adsConsent: adsConsent,
      filmVoicePackFor: FilmVoicePackStore.shared,
      onStartupReady: binding.allowFirstFrame,
      // The transport publishes events; the app decides the toast and route.
      pushNotificationService: pushService,
      notificationNavigationService: sl<NotificationNavigationService>(),
    ),
  );
}
