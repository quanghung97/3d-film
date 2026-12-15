import 'dart:convert';
import 'dart:typed_data';

import 'package:astara/data/film/film_repository.dart';
import 'package:astara/domain/astrology/entities/astrology_mode.dart';
import 'package:astara/domain/core/failures/app_failure.dart';
import 'package:astara/domain/core/failures/app_failure_reason.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'polls the authenticated API and sends retry only on the first call',
    () async {
      final adapter = _FixtureAdapter();
      final dio = Dio(BaseOptions(baseUrl: 'https://example.test/api/v1'))
        ..httpClientAdapter = adapter;
      final repository = FilmRepository(dio);
      final manifest = await repository
          .watch(locale: 'vi', retry: true, mode: AstrologyMode.western)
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
    },
  );

  test(
    'falls back once to English after the requested language fails',
    () async {
      final adapter = _FixtureAdapter(failedLocales: {'vi'});
      final repository = FilmRepository(
        Dio(BaseOptions(baseUrl: 'https://example.test/api/v1'))
          ..httpClientAdapter = adapter,
      );

      final film = await repository
          .watch(locale: 'vi', mode: AstrologyMode.western)
          .single;

      expect(film.locale, 'en');
      expect(film.mode, AstrologyMode.western);
      expect(adapter.requests.map((request) => request.data), [
        {'locale': 'vi', 'mode': 'western', 'notifyWhenReady': true},
        {'locale': 'vi', 'mode': 'western'},
        {'locale': 'en', 'mode': 'western', 'notifyWhenReady': true},
        {'locale': 'en', 'mode': 'western'},
      ]);
    },
  );

  test('does not loop or switch languages for an unavailable chart', () async {
    for (final (httpStatus, failedLocales, expected, locales) in [
      (412, <String>{}, AppFailureReason.invalidResourceState, ['vi']),
      (
        200,
        {'vi', 'en'},
        AppFailureReason.filmGenerationFailed,
        ['vi', 'vi', 'en', 'en'],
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

  test(
    'explicit retry clears a cached English failure after Vietnamese fails again',
    () async {
      final adapter = _FixtureAdapter(
        failedLocales: {'vi'},
        cachedEnglishFailure: true,
      );
      final dio = Dio(BaseOptions(baseUrl: 'https://example.test/api/v1'))
        ..httpClientAdapter = adapter;
      addTearDown(dio.close);
      final repository = FilmRepository(dio);

      final film = await repository
          .watch(locale: 'vi', mode: AstrologyMode.western, retry: true)
          .single;

      expect(film.locale, 'en');
      expect(adapter.requests.map((request) => request.data), [
        {
          'locale': 'vi',
          'mode': 'western',
          'retry': true,
          'notifyWhenReady': true,
        },
        {'locale': 'vi', 'mode': 'western'},
        {'locale': 'en', 'mode': 'western', 'notifyWhenReady': true},
        {
          'locale': 'en',
          'mode': 'western',
          'retry': true,
          'notifyWhenReady': true,
        },
        {'locale': 'en', 'mode': 'western'},
      ]);
    },
  );

  test(
    'explicit retry reuses an available English fallback without restarting it',
    () async {
      final adapter = _FixtureAdapter(failedLocales: {'vi'});
      final dio = Dio(BaseOptions(baseUrl: 'https://example.test/api/v1'))
        ..httpClientAdapter = adapter;
      addTearDown(dio.close);

      final film = await FilmRepository(
        dio,
      ).watch(locale: 'vi', mode: AstrologyMode.western, retry: true).single;

      expect(film.locale, 'en');
      expect(adapter.requests.map((request) => request.data), [
        {
          'locale': 'vi',
          'mode': 'western',
          'retry': true,
          'notifyWhenReady': true,
        },
        {'locale': 'vi', 'mode': 'western'},
        {'locale': 'en', 'mode': 'western', 'notifyWhenReady': true},
        {'locale': 'en', 'mode': 'western'},
      ]);
    },
  );
}

final class _FixtureAdapter implements HttpClientAdapter {
  _FixtureAdapter({
    this.failedLocales = const {},
    this.httpStatus = 200,
    this.cachedEnglishFailure = false,
    this.malformedManifest = false,
  });

  final Set<String> failedLocales;
  final int httpStatus;
  final bool cachedEnglishFailure;
  final bool malformedManifest;
  final requests = <RequestOptions>[];
  final _attempts = <String, int>{};
  bool _englishRestarted = false;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final request = options.data as Map<String, dynamic>;
    final locale = request['locale'] as String;
    if (cachedEnglishFailure && locale == 'en' && request['retry'] == true) {
      _englishRestarted = true;
      _attempts.remove('en');
    }
    final attempt = _attempts.update(
      locale,
      (count) => count + 1,
      ifAbsent: () => 1,
    );
    final data = cachedEnglishFailure && locale == 'en' && !_englishRestarted
        ? {'status': 'failed', 'errorCode': 'FILM_GENERATION_FAILED'}
        : attempt == 1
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
              'locale': locale,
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
