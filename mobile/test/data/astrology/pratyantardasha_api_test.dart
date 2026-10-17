import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/data/astrology/apis/life_map_chart_api.dart';
import 'package:lifelight/data/astrology/repositories/life_map_chart_repository_impl.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/astrology/entities/astrology_planet.dart';
import 'package:lifelight/domain/astrology/entities/chart_life_period.dart';
import 'package:lifelight/domain/core/failures/app_failure.dart';

void main() {
  test(
    'sends the parent window and explicit mode through the existing client',
    () async {
      final adapter = _Adapter();
      final dio = Dio(BaseOptions(baseUrl: 'https://fixture.invalid/api/v1'))
        ..httpClientAdapter = adapter;
      addTearDown(dio.close);
      final repository = LifeMapChartRepositoryImpl(LifeMapChartApi(dio));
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
      });
      expect(result, hasLength(2));
      expect(result.first.planet, AstrologyPlanet.rahu);
      expect(result.last.planet, AstrologyPlanet.ketu);
      expect(result.last.end, parent.end);
      expect(result.every((period) => period.meaning == null), isTrue);
    },
  );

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
        final repository = LifeMapChartRepositoryImpl(LifeMapChartApi(dio));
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
      final repository = LifeMapChartRepositoryImpl(LifeMapChartApi(dio));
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
        'data': {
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
