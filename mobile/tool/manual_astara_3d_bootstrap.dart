import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:astara/app/app.dart';
import 'package:astara/app/di/injection.dart';
import 'package:astara/core/bloc/app_language/app_language_bloc.dart';
import 'package:astara/core/logging/app_bloc_observer.dart';
import 'package:astara/core/storage/secure_store.dart';
import 'package:astara/data/auth/datasources/local_auth_session_store.dart';
import 'package:astara/data/auth/models/responses/auth_user_response.dart';
import 'package:astara/domain/astrology/entities/astrology_mode.dart';
import 'package:astara/firebase_options.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

const _fixtureUrl = String.fromEnvironment('ASTARA_3D_SESSION_BOOTSTRAP_URL');
const _fixtureUserId = String.fromEnvironment(
  'ASTARA_3D_FIXTURE_USER_ID',
  defaultValue: '3d000000-0000-4000-8000-000000000001',
);
const _fixtureModeValue = String.fromEnvironment(
  'ASTARA_3D_FIXTURE_MODE',
  defaultValue: 'western',
);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations(<DeviceOrientation>[
    DeviceOrientation.portraitUp,
  ]);
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  Bloc.observer = const AppBlocObserver();
  await dotenv.load();
  await configureDependencies();

  final fixture = await _loadFixture();
  final expectedMode = AstrologyMode.fromWireValue(_fixtureModeValue);
  final authUser = AuthUserResponse.fromJson(
    Map<String, dynamic>.from(fixture['user'] as Map),
  );
  final user = authUser.toEntity().copyWith(language: 'vi');
  if (user.id != _fixtureUserId ||
      user.mode != expectedMode ||
      authUser.isPro != (expectedMode == AstrologyMode.vedic)) {
    throw StateError('The local 3D simulator fixture identity is invalid.');
  }

  await sl<LocalAuthSessionStore>().save(
    accessToken: fixture['access_token'] as String,
    refreshToken: fixture['refresh_token'] as String,
    user: user,
  );
  await sl<SecureStore>().write(AppLanguageBloc.cacheKey, 'vi');

  runApp(const AstaraApp());
}

Future<Map<String, dynamic>> _loadFixture() async {
  if (_fixtureUrl.isEmpty) {
    throw StateError('The local 3D simulator fixture URL is missing.');
  }
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 10);
  try {
    final request = await client.getUrl(Uri.parse(_fixtureUrl));
    final response = await request.close().timeout(const Duration(seconds: 15));
    if (response.statusCode != HttpStatus.ok) {
      throw StateError('The local 3D simulator fixture is unavailable.');
    }
    final decoded = jsonDecode(await response.transform(utf8.decoder).join());
    if (decoded is! Map<String, dynamic> ||
        decoded['access_token'] is! String ||
        decoded['refresh_token'] is! String ||
        decoded['user'] is! Map) {
      throw const FormatException('The local 3D simulator fixture is invalid.');
    }
    return decoded;
  } finally {
    client.close(force: true);
  }
}
