import 'dart:convert';
import 'dart:typed_data';

import 'package:astara/data/film/film_repository.dart';
import 'package:astara/core/i18n/app_language_manager.dart';
import 'package:astara/core/network/accept_language_interceptor.dart';
import 'package:astara/domain/astrology/entities/astrology_mode.dart';
import 'package:astara/domain/core/failures/app_failure.dart';
import 'package:astara/domain/core/failures/app_failure_reason.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'polls the authenticated API and sends retry only on the first call',
    () async {
      final adapter = _FixtureAdapter();
      final dio = Dio(BaseOptions(baseUrl: 'https://example.test/api/v1'))
        ..httpClientAdapter = adapter;
      dio.interceptors.add(
        AcceptLanguageInterceptor(AppLanguageManager()..updateLanguage('en')),
      );
      final repository = FilmRepository(dio);
      final manifest = await repository
          .watch(locale: 'vi-VN', retry: true, mode: AstrologyMode.western)
          .single;

      expect(manifest.filmId, 'verified-film');
      expect(manifest.toJson()['locale'], 'vi');
      expect(manifest.toJson()['mode'], 'western');
      expect(adapter.requests.map((request) => request.uri.path), [
        '/api/v1/vedic/chart-film',
        '/api/v1/vedic/chart-film',
      ]);
      expect(adapter.requests.map((request) => request.data), [
        {
          'locale': 'vi',
          'mode': 'western',
          'retry': true,
          'notifyWhenReady': true,
        },
        {'locale': 'vi', 'mode': 'western'},
      ]);
      expect(adapter.requests.map((r) => r.headers['Accept-Language']), [
        'vi',
        'vi',
      ]);
    },
  );

  test('reports a failed Vietnamese Film without requesting English', () async {
    final adapter = _FixtureAdapter(failedLocales: {'vi'});
    final repository = FilmRepository(
      Dio(BaseOptions(baseUrl: 'https://example.test/api/v1'))
        ..httpClientAdapter = adapter,
    );

    await expectLater(
      repository.watch(locale: 'vi', mode: AstrologyMode.western).single,
      throwsA(
        isA<AppFailure>().having(
          (failure) => failure.reason,
          'reason',
          AppFailureReason.filmGenerationFailed,
        ),
      ),
    );
    expect(adapter.requests.map((request) => request.data), [
      {'locale': 'vi', 'mode': 'western', 'notifyWhenReady': true},
      {'locale': 'vi', 'mode': 'western'},
      {
        'locale': 'vi',
        'mode': 'western',
        'retry': true,
        'notifyWhenReady': true,
      },
    ]);
  });

  test('retries a failed job once and returns the regenerated Film', () async {
    final adapter = _FixtureAdapter(
      failedLocales: {'vi'},
      recoverOnRetry: true,
    );
    final repository = FilmRepository(
      Dio(BaseOptions(baseUrl: 'https://example.test/api/v1'))
        ..httpClientAdapter = adapter,
    );

    final film = await repository
        .watch(locale: 'vi', mode: AstrologyMode.western)
        .single;

    expect(film.filmId, 'verified-film');
    expect(adapter.requests.map((request) => request.data), [
      {'locale': 'vi', 'mode': 'western', 'notifyWhenReady': true},
      {'locale': 'vi', 'mode': 'western'},
      {
        'locale': 'vi',
        'mode': 'western',
        'retry': true,
        'notifyWhenReady': true,
      },
      {'locale': 'vi', 'mode': 'western'},
    ]);
  });

  test('does not retry again after an explicit retry fails', () async {
    final adapter = _FixtureAdapter(failedLocales: {'vi'});
    final repository = FilmRepository(
      Dio(BaseOptions(baseUrl: 'https://example.test/api/v1'))
        ..httpClientAdapter = adapter,
    );

    await expectLater(
      repository
          .watch(locale: 'vi', mode: AstrologyMode.western, retry: true)
          .single,
      throwsA(
        isA<AppFailure>().having(
          (failure) => failure.reason,
          'reason',
          AppFailureReason.filmGenerationFailed,
        ),
      ),
    );
    expect(adapter.requests.map((request) => request.data), [
      {
        'locale': 'vi',
        'mode': 'western',
        'retry': true,
        'notifyWhenReady': true,
      },
      {'locale': 'vi', 'mode': 'western'},
    ]);
  });

  test('does not loop or switch languages for an unavailable chart', () async {
    for (final (httpStatus, failedLocales, expected, locales) in [
      (412, <String>{}, AppFailureReason.invalidResourceState, ['vi']),
      (
        200,
        {'vi', 'en'},
        AppFailureReason.filmGenerationFailed,
        ['vi', 'vi', 'vi'],
      ),
    ]) {
      final adapter = _FixtureAdapter(
        failedLocales: failedLocales,
        httpStatus: httpStatus,
      );
      final repository = FilmRepository(
        Dio(BaseOptions(baseUrl: 'https://example.test/api/v1'))
          ..httpClientAdapter = adapter,
      );
      await expectLater(
        repository.watch(locale: 'vi', mode: AstrologyMode.western).single,
        throwsA(
          isA<AppFailure>().having(
            (failure) => failure.reason,
            'reason',
            expected,
          ),
        ),
      );
      expect(
        adapter.requests.map(
          (request) => (request.data as Map<String, dynamic>)['locale'],
        ),
        locales,
      );
    }
  });

  test(
    'distinguishes an invalid manifest and a service outage from a failed job',
    () async {
      for (final (adapter, reason) in [
        (
          _FixtureAdapter(malformedManifest: true),
          AppFailureReason.filmInvalidManifest,
        ),
        (
          _FixtureAdapter(responseLocale: 'en'),
          AppFailureReason.filmInvalidManifest,
        ),
        (_FixtureAdapter(httpStatus: 503), AppFailureReason.aiUnavailable),
        (_FixtureAdapter(httpStatus: 429), AppFailureReason.rateLimited),
      ]) {
        final dio = Dio(BaseOptions(baseUrl: 'https://example.test/api/v1'))
          ..httpClientAdapter = adapter;
        addTearDown(dio.close);
        await expectLater(
          FilmRepository(
            dio,
          ).watch(locale: 'vi', mode: AstrologyMode.western).single,
          throwsA(
            isA<AppFailure>().having(
              (failure) => failure.reason,
              'reason',
              reason,
            ),
          ),
        );
        expect(
          adapter.requests.every(
            (request) =>
                (request.data as Map<String, dynamic>)['locale'] == 'vi',
          ),
          isTrue,
        );
      }
    },
  );

  test('explicit retry sends only the selected language again', () async {
    final adapter = _FixtureAdapter();
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test/api/v1'))
      ..httpClientAdapter = adapter;
    addTearDown(dio.close);
    final repository = FilmRepository(dio);

    final film = await repository
        .watch(locale: 'vi', mode: AstrologyMode.western, retry: true)
        .single;

    expect(film.locale, 'vi');
    expect(adapter.requests.map((request) => request.data), [
      {
        'locale': 'vi',
        'mode': 'western',
        'retry': true,
        'notifyWhenReady': true,
      },
      {'locale': 'vi', 'mode': 'western'},
    ]);
  });
}

final class _FixtureAdapter implements HttpClientAdapter {
  _FixtureAdapter({
    this.failedLocales = const {},
    this.httpStatus = 200,
    this.malformedManifest = false,
    this.responseLocale,
    this.recoverOnRetry = false,
  });

  final Set<String> failedLocales;

  /// Restarts a failed locale's job when a request carries `retry`.
  final bool recoverOnRetry;
  final int httpStatus;
  final bool malformedManifest;
  final String? responseLocale;
  final requests = <RequestOptions>[];
  final _attempts = <String, int>{};

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final request = options.data as Map<String, dynamic>;
    final locale = request['locale'] as String;
    if (recoverOnRetry && request['retry'] == true) {
      _attempts.remove(locale);
      failedLocales.remove(locale);
    }
    final attempt = _attempts.update(
      locale,
      (count) => count + 1,
      ifAbsent: () => 1,
    );
    final data = attempt == 1
        ? {'status': 'pending', 'retryAfterMs': 1}
        : failedLocales.contains(locale)
        ? {'status': 'failed', 'errorCode': 'FILM_GENERATION_FAILED'}
        : {
            'status': 'ready',
            'manifest': {
              'filmId': 'verified-film',
              'status': malformedManifest ? 'draft' : 'committed',
              'registryVersion': '1.0',
              'policyVersion': '1.0',
              'chartRevision': '2026-12-02T05:00:00.000Z',
              'dashaAsOf': '2026-12-02',
              'knowledgeVersion': 'core-vedic-d1-v1',
              'openingScene': 'OPENING',
              'endingScene': 'ENDING',
              'locale': responseLocale ?? locale,
              'mode': 'western',
              'readings': <Object>[],
            },
          };
    return ResponseBody.fromString(
      jsonEncode({'success': true, 'data': data}),
      httpStatus,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
