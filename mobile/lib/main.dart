import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:lifelight/app/app.dart';
import 'package:lifelight/app/di/injection.dart';
import 'package:lifelight/core/logging/app_bloc_observer.dart';
import 'package:lifelight/core/notifications/push_notification_service.dart';
import 'package:lifelight/firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  Bloc.observer = const AppBlocObserver();
  await dotenv.load();
  await configureDependencies();
  // Push notifications are best-effort: the service swallows its own errors,
  // so this never blocks startup.
  unawaited(sl<PushNotificationService>().init());
  runApp(const LifelightApp());
}
