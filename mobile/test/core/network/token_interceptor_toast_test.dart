import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/app/router/app_router.dart';
import 'package:lifelight/core/bloc/auth/auth_bloc.dart';
import 'package:lifelight/core/network/token_interceptor.dart';
import 'package:lifelight/core/storage/secure_store.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/l10n/app_localizations.dart';

import '../../support/test_auth_bloc.dart';

void main() {
  group('forced logout toast', () {
    testWidgets('explains an expired session for AUTH-006', (tester) async {
      await _pumpApp(tester);

      await _failingRequest(tester, code: 'AUTH-006');

      expect(
        find.text('Your session has expired. Please sign in again.'),
        findsOneWidget,
      );
    });

    testWidgets('explains an unavailable account for AUTH-001', (tester) async {
      await _pumpApp(tester);

      await _failingRequest(tester, code: 'AUTH-001');

      expect(
        find.text('This account is no longer available. Please sign in again.'),
        findsOneWidget,
      );
    });

    testWidgets('shows one toast when parallel requests hit the same dead session', (
      tester,
    ) async {
      await _pumpApp(tester);
      final dio = _dio(code: 'AUTH-006');

      await tester.runAsync(
        () => Future.wait([
          _swallow(dio.get<dynamic>('/a')),
          _swallow(dio.get<dynamic>('/b')),
          _swallow(dio.get<dynamic>('/c')),
        ]),
      );
      await tester.pump();

      expect(
        find.text('Your session has expired. Please sign in again.'),
        findsOneWidget,
        reason: 'concurrent 401s must not stack duplicate toasts',
      );
    });

    testWidgets('stays silent for a 401 that does not invalidate the session', (
      tester,
    ) async {
      await _pumpApp(tester);

      await _failingRequest(tester, code: 'AUTH-003');

      expect(find.textContaining('sign in again'), findsNothing);
    });
  });
}

/// Mounts a minimal app so `rootNavigatorKey` has a real overlay to insert into.
Future<void> _pumpApp(WidgetTester tester) async {
  await tester.pumpWidget(
    MaterialApp(
      navigatorKey: rootNavigatorKey,
      theme: AppTheme.dark,
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: BlocProvider<AuthBloc>(
        create: (_) => TestAuthBloc(),
        child: const Scaffold(body: SizedBox()),
      ),
    ),
  );
  await tester.pump();
}

Future<void> _failingRequest(
  WidgetTester tester, {
  required String code,
}) async {
  // Dio drives real timers, so the request must run outside the fake-async
  // zone that testWidgets installs.
  await tester.runAsync(
    () => _swallow(_dio(code: code).get<dynamic>('/protected')),
  );
  await tester.pump();
}

/// A Dio whose app and refresh calls both answer 401 with [code].
Dio _dio({required String code}) {
  final store = _MemorySecureStore({
    TokenInterceptor.accessTokenKey: 'access',
    TokenInterceptor.refreshTokenKey: 'refresh',
  });
  final respond = _Adapter(
    () => ResponseBody.fromString(
      jsonEncode({'error': 'denied', 'code': code}),
      401,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    ),
  );
  final dio = Dio()..httpClientAdapter = respond;
  final refreshDio = Dio()..httpClientAdapter = respond;

  return dio
    ..interceptors.add(
      TokenInterceptor(dio: dio, refreshDio: refreshDio, store: store),
    );
}

Future<void> _swallow(Future<void> request) async {
  try {
    await request;
  } on DioException {
    // The failure itself is the trigger under test.
  }
}

final class _Adapter implements HttpClientAdapter {
  _Adapter(this._respond);

  final ResponseBody Function() _respond;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async => _respond();

  @override
  void close({bool force = false}) {}
}

final class _MemorySecureStore implements SecureStore {
  _MemorySecureStore(this.values);

  final Map<String, String> values;

  @override
  Future<void> delete(String key) async => values.remove(key);

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String value) async => values[key] = value;
}
