import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:astara/core/i18n/app_language_manager.dart';
import 'package:astara/data/astrology/models/responses/life_map_chart_response.dart';
import 'package:astara/data/astrology/apis/life_map_chart_api.dart';
import 'package:astara/data/astrology/datasources/life_map_chart_isar_data_source.dart';
import 'package:astara/data/astrology/models/responses/pratyantardasha_response.dart';
import 'package:astara/data/auth/datasources/local_auth_session_store.dart';
import 'package:astara/domain/auth/entities/user_entity.dart';
import 'life_map_chart_cache_fixtures.dart';
import 'package:astara/data/astrology/repositories/life_map_chart_repository_impl.dart';
import 'package:astara/domain/astrology/entities/astrology_mode.dart';
import 'package:astara/domain/astrology/entities/astrology_planet.dart';
import 'package:astara/domain/astrology/entities/chart_life_period.dart';
import 'package:astara/domain/core/failures/app_failure.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'sends the parent window and explicit mode through the existing client',
    () async {
      final adapter = _Adapter();
      final dio = Dio(BaseOptions(baseUrl: 'https://fixture.invalid/api/v1'))
        ..httpClientAdapter = adapter;
      addTearDown(dio.close);
      final repository = _repository(dio, AstrologyMode.western);
      final parent = ChartLifePeriod(
        planet: AstrologyPlanet.rahu,
        start: DateTime.utc(2026),
        end: DateTime.utc(2027),
      );
      final result = await repository.loadMinorPeriods(
        parent: parent,
        mode: AstrologyMode.western,
      );
      expect(adapter.requests, hasLength(1));
      final request = adapter.requests.single;
      expect(request.uri.path, '/api/v1/vedic/pratyantardasha');
      expect(request.method, 'POST');
      expect(request.data, {
        'antarPlanet': 'Rahu',
        'antarStartDate': '2026-01-01',
        'antarEndDate': '2027-01-01',
        'mode': 'western',
        'language': 'vi',
      });
      expect(result, hasLength(2));
      expect(result.first.planet, AstrologyPlanet.rahu);
      expect(result.last.planet, AstrologyPlanet.ketu);
      expect(result.last.end, parent.end);
      expect(result.every((period) => period.meaning == null), isTrue);
    },
  );

  test('chart POST explicitly sends active language and saved mode', () async {
    for (final mode in AstrologyMode.values) {
      final adapter = _Adapter();
      final dio = Dio(BaseOptions(baseUrl: 'https://fixture.invalid/api/v1'))
        ..httpClientAdapter = adapter;
      addTearDown(dio.close);
      final languageManager = AppLanguageManager()..updateLanguage('en');
      final repository = LifeMapChartRepositoryImpl(
        LifeMapChartApi(dio),
        cache: _UnusedCache(),
        sessionStore: _ApiSession(mode),
        languageManager: languageManager,
      );
      for (final language in ['en', 'vi', 'en']) {
        languageManager.updateLanguage(language);
        await repository.loadChart();
        final request = adapter.requests.last;
        expect(request.uri.path, '/api/v1/home/lifemap/chart');
        expect(request.method, 'POST');
        expect(request.data, {'language': language, 'mode': mode.wireValue});
        await repository.loadMinorPeriods(
          parent: ChartLifePeriod(
            planet: AstrologyPlanet.moon,
            start: DateTime.utc(2026),
            end: DateTime.utc(2027),
          ),
          mode: mode,
        );
        expect(
          (adapter.requests.last.data as Map<String, dynamic>)['language'],
          language,
        );
      }
    }
  });

  test(
    'retains localized minor-period meaning through the API in both modes',
    () async {
      for (final mode in AstrologyMode.values) {
        final meaning = mode == AstrologyMode.western
            ? {'en': '  **Minor period**\n\n- Keep this text.  '}
            : {'vi': 'Tiểu vận\nGiữ nguyên nội dung.'};
        final adapter = _Adapter(meaning: meaning);
        final dio = Dio(BaseOptions(baseUrl: 'https://fixture.invalid/api/v1'))
          ..httpClientAdapter = adapter;
        addTearDown(dio.close);
        final repository = _repository(dio, mode);
        final result = await repository.loadMinorPeriods(
          parent: ChartLifePeriod(
            planet: AstrologyPlanet.rahu,
            start: DateTime.utc(2026),
            end: DateTime.utc(2027),
          ),
          mode: mode,
        );
        expect(result.first.meaning, meaning);
        expect(result.first.id, 'rahu-2026-01-01-2026-06-01');
        expect(result.last.meaning, isNull);
        expect(() => result.first.meaning!.clear(), throwsUnsupportedError);
        final requestData =
            adapter.requests.single.data as Map<String, dynamic>;
        expect(requestData['mode'], mode.name);
      }
    },
  );

  test(
    'translates gateway failures through the existing repository boundary',
    () async {
      final dio = Dio(BaseOptions(baseUrl: 'https://fixture.invalid/api/v1'))
        ..httpClientAdapter = _Adapter(status: 502);
      addTearDown(dio.close);
      final repository = _repository(dio, AstrologyMode.vedic);
      await expectLater(
        repository.loadMinorPeriods(
          parent: ChartLifePeriod(
            planet: AstrologyPlanet.sun,
            start: DateTime.utc(2026),
            end: DateTime.utc(2027),
          ),
          mode: AstrologyMode.vedic,
        ),
        throwsA(isA<AppFailure>()),
      );
    },
  );
}

LifeMapChartRepositoryImpl _repository(Dio dio, AstrologyMode mode) =>
    LifeMapChartRepositoryImpl(
      LifeMapChartApi(dio),
      cache: _UnusedCache(),
      sessionStore: _ApiSession(mode),
      languageManager: AppLanguageManager()..updateLanguage('vi'),
    );

class _ApiSession extends LocalAuthSessionStore {
  _ApiSession(this.mode) : super(ChartCacheSecureStore());
  final AstrologyMode mode;
  @override
  Future<LocalAuthSession?> read() async => LocalAuthSession(
    accessToken: 'access',
    refreshToken: 'refresh',
    cachedUser: UserEntity.empty().copyWith(
      id: 'api-owner',
      mode: mode,
      language: 'en',
    ),
  );
}

class _UnusedCache implements LifeMapChartIsarDataSource {
  @override
  int get revision => 0;
  @override
  int ownerGeneration(String ownerUserId) => 0;
  @override
  Future<void> writeMinorPeriods({
    required String ownerUserId,
    required String cacheKey,
    required PratyantardashaResponse response,
    required int ownerGeneration,
    Future<bool> Function()? isCurrent,
  }) async {}
  @override
  Future<void> writeChart({
    required String ownerUserId,
    required String cacheKey,
    required LifeMapChartResponse response,
    required int ownerGeneration,
    Future<bool> Function()? isCurrent,
  }) async {}
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Adapter implements HttpClientAdapter {
  _Adapter({this.status = 200, this.meaning});
  final int status;
  final Map<String, String>? meaning;
  final requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<dynamic>? cancelFuture,
  ) async {
    requests.add(options);
    return ResponseBody.fromString(
      jsonEncode({
        'success': status == 200,
        'message': status == 200 ? 'OK' : 'Gateway failure',
        'data': options.path.endsWith('/home/lifemap/chart')
            ? {'chartResult': null}
            : {
                'pratyantardasas': [
                  {
                    'planet': 'North Node',
                    'startDate': '2026-01-01',
                    'endDate': '2026-06-01',
                    if (meaning != null) 'meaning': meaning,
                  },
                  {
                    'planet': 'South Node',
                    'startDate': '2026-06-01',
                    'endDate': '2027-01-01',
                  },
                ],
              },
        if (status != 200) 'error': {'code': 'SRV-001'},
      }),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
