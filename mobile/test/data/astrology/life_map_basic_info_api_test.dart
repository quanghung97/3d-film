import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/data/astrology/apis/life_map_basic_info_api.dart';
import 'package:lifelight/data/astrology/repositories/life_map_basic_info_repository_impl.dart';
import 'package:lifelight/domain/astrology/entities/astrology_house.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/astrology/entities/astrology_planet.dart';
import 'package:lifelight/domain/core/failures/app_failure.dart';
import 'package:lifelight/data/astrology/models/responses/life_map_basic_info_response.dart';

void main() {
  test(
    'catalog planet IDs preserve the canonical enum without changing chart wire values',
    () {
      const converter = BasicInfoPlanetIdConverter();
      for (final (wire, planet) in [
        ('sun', AstrologyPlanet.sun),
        ('moon', AstrologyPlanet.moon),
        ('mars', AstrologyPlanet.mars),
        ('mercury', AstrologyPlanet.mercury),
        ('jupiter', AstrologyPlanet.jupiter),
        ('venus', AstrologyPlanet.venus),
        ('saturn', AstrologyPlanet.saturn),
        ('rahu', AstrologyPlanet.rahu),
        ('ketu', AstrologyPlanet.ketu),
      ]) {
        expect(converter.fromJson(wire), planet);
        expect(converter.toJson(planet), wire);
        expect(planet.wireValue, isNot(wire));
      }
      expect(converter.fromJson('Sun'), AstrologyPlanet.unknown);
      expect(converter.fromJson(null), AstrologyPlanet.unknown);
    },
  );

  late _Adapter adapter;
  late Dio dio;
  late LifeMapBasicInfoRepositoryImpl repository;

  void setUpWith(_Adapter a) {
    adapter = a;
    dio = Dio(BaseOptions(baseUrl: 'https://fixture.invalid/api/v1'))
      ..httpClientAdapter = adapter;
    addTearDown(dio.close);
    repository = LifeMapBasicInfoRepositoryImpl(LifeMapBasicInfoApi(dio));
  }

  test('houses: GET with lowercase mode, no ids, maps ids and prose', () async {
    setUpWith(
      _Adapter(
        items: [
          {'id': 1, 'name': 'Nhà 1', 'meaning': ' Bản thân.\nDòng hai '},
          {'id': 13, 'name': 'x', 'meaning': 'dropped'},
          {'id': 12, 'name': 'Nhà 12', 'meaning': ''},
        ],
        language: 'vi',
      ),
    );
    final catalog = await repository.loadHouses(mode: AstrologyMode.western);

    final request = adapter.requests.single;
    expect(request.method, 'GET');
    expect(request.uri.path, '/api/v1/vedic/basic-info/houses');
    expect(request.uri.queryParameters, {'mode': 'western'});
    expect(catalog.mode, AstrologyMode.vedic);
    expect(catalog.language, 'vi');
    expect(catalog.items.map((i) => i.id), [
      AstrologyHouse.first,
      AstrologyHouse.twelfth,
    ]);
    expect(catalog.items.first.meaning, ' Bản thân.\nDòng hai ');
    expect(catalog.items.last.meaning, '');
  });

  test('planets: lowercase ids map, unknown dropped', () async {
    setUpWith(
      _Adapter(
        items: [
          {'id': 'sun', 'name': 'S', 'meaning': 's'},
          {'id': 'ketu', 'name': 'K', 'meaning': 'k'},
          {'id': 'pluto', 'name': 'P', 'meaning': 'p'},
          {'id': 'Sun', 'name': 'S2', 'meaning': 's'},
        ],
      ),
    );
    final catalog = await repository.loadPlanets(mode: AstrologyMode.vedic);

    expect(
      adapter.requests.single.uri.path,
      '/api/v1/vedic/basic-info/planets',
    );
    expect(catalog.items.map((i) => i.id), [
      AstrologyPlanet.sun,
      AstrologyPlanet.ketu,
    ]);
  });

  test('missing data and gateway failures become AppFailure', () async {
    setUpWith(_Adapter(status: 502));
    await expectLater(
      repository.loadHouses(mode: AstrologyMode.vedic),
      throwsA(isA<AppFailure>()),
    );
    setUpWith(_Adapter(omitData: true));
    await expectLater(
      repository.loadPlanets(mode: AstrologyMode.vedic),
      throwsA(isA<AppFailure>()),
    );
  });
}

class _Adapter implements HttpClientAdapter {
  _Adapter({
    this.status = 200,
    this.items = const [],
    this.language = 'en',
    this.omitData = false,
  });
  final int status;
  final List<Map<String, Object?>> items;
  final String language;
  final bool omitData;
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
        if (!omitData && status == 200)
          'data': {'mode': 'vedic', 'language': language, 'items': items},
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
