import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:mobile/app/app.dart';
import 'package:mobile/app/di/injection.dart';
import 'package:mobile/core/logging/app_bloc_observer.dart';
import 'package:mobile/core/notifications/push_notification_service.dart';
import 'package:mobile/firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  Bloc.observer = const AppBlocObserver();
  await dotenv.load();
  await configureDependencies();
  // Push notifications are best-effort: the service swallows its own errors,
  // so this never blocks startup.
  unawaited(sl<PushNotificationService>().init());
  runApp(const MyApp());
}
