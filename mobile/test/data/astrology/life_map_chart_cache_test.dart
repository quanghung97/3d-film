import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';
import 'package:astara/core/i18n/app_language_manager.dart';
import 'package:astara/core/storage/conversation_cache_cipher.dart';
import 'package:astara/data/astrology/apis/life_map_chart_api.dart';
import 'package:astara/data/astrology/datasources/life_map_chart_isar_data_source.dart';
import 'package:astara/data/astrology/models/local/life_map_chart_cache_record.dart';
import 'package:astara/data/astrology/models/responses/life_map_chart_response.dart';
import 'package:astara/data/astrology/models/responses/pratyantardasha_response.dart';
import 'package:astara/data/astrology/repositories/life_map_chart_repository_impl.dart';
import 'package:astara/data/auth/datasources/local_auth_session_store.dart';
import 'package:astara/domain/astrology/entities/astrology_mode.dart';
import 'package:astara/domain/astrology/entities/astrology_planet.dart';
import 'package:astara/domain/astrology/entities/chart_content_equality.dart';
import 'package:astara/domain/astrology/entities/chart_life_period.dart';
import 'package:astara/domain/auth/entities/user_entity.dart';
import 'package:astara/domain/core/failures/app_failure.dart';

import 'life_map_chart_cache_fixtures.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(initializeChartCacheIsar);
  late Directory directory;
  late Isar isar;
  late LifeMapChartIsarDataSource cache;
  late ChartCacheSecureStore secureStore;
  late _SessionStore session;
  late Dio dio;
  late _Adapter adapter;
  late LifeMapChartRepositoryImpl repository;
  late AppLanguageManager languageManager;
  void switchLanguage(String code) {
    languageManager.invalidateContent();
    languageManager.updateLanguage(code);
  }

  final user = UserEntity.empty().copyWith(
    id: 'owner-a',
    language: 'en',
    mode: AstrologyMode.vedic,
    birthDate: DateTime.utc(1990, 5, 15),
    birthCity: 'PRIVATE_BIRTH_CITY',
    birthTimezone: 'Asia/Ho_Chi_Minh',
    birthLatitude: 21,
    birthLongitude: 105,
    birthHour: 10,
    birthMinute: 30,
  );
  final parent = ChartLifePeriod(
    planet: AstrologyPlanet.moon,
    start: DateTime.utc(2026),
    end: DateTime.utc(2027),
  );
  setUp(() async {
    directory = await Directory.systemTemp.createTemp(
      'chart-repository-cache-',
    );
    isar = await Isar.open(
      [LifeMapChartCacheRecordSchema],
      directory: directory.path,
      name: 'repository-cache',
      inspector: false,
    );
    secureStore = ChartCacheSecureStore();
    session = _SessionStore(secureStore);
    await session.save(
      accessToken: 'access',
      refreshToken: 'refresh',
      user: user,
    );
    cache = LifeMapChartIsarDataSource(
      isar,
      cipher: ConversationCacheCipher(
        secureStore,
        keyPrefix: LifeMapChartIsarDataSource.keyPrefix,
      ),
    );
    adapter = _Adapter();
    dio = Dio(BaseOptions(baseUrl: 'https://fixture.invalid/api/v1'))
      ..httpClientAdapter = adapter;
    languageManager = AppLanguageManager()..updateLanguage('en');
    repository = LifeMapChartRepositoryImpl(
      LifeMapChartApi(dio),
      cache: cache,
      sessionStore: session,
      languageManager: languageManager,
    );
  });
  tearDown(() async {
    dio.close();
    await isar.close(deleteFromDisk: true);
    await directory.delete(recursive: true);
  });

  test('remote chart and minor periods populate typed cached reads', () async {
    expect(await repository.readCachedChart(), isNull);
    final chart = await repository.loadChart();
    final hit = await repository.readCachedChart();
    expect(hit, isNotNull);
    expect(chartContentEquals(hit!.chart, chart), isTrue);
    final minors = await repository.loadMinorPeriods(
      parent: parent,
      mode: AstrologyMode.vedic,
    );
    final cachedMinors = await repository.readCachedMinorPeriods(
      parent: parent,
      mode: AstrologyMode.vedic,
    );
    expect(cachedMinors, isNotNull);
    expect(lifePeriodsContentEquals(cachedMinors!, minors), isTrue);
    expect(
      await repository.readCachedMinorPeriods(
        parent: ChartLifePeriod(
          planet: parent.planet,
          start: parent.start,
          end: DateTime.utc(2028),
        ),
        mode: AstrologyMode.vedic,
      ),
      isNull,
    );
    expect(adapter.requests, hasLength(2));
  });

  test(
    'stored chart read preserves the backend mode without writing preference cache',
    () async {
      adapter.chart = chartCacheFixture('western');

      final chart = await repository.loadStoredChart();

      expect(chart?.mode, AstrologyMode.western);
      expect(adapter.requests.single.method, 'GET');
      expect(adapter.requests.single.path, '/home/lifemap/chart');
      expect(await isar.lifeMapChartCacheRecords.count(), 0);
    },
  );

  test(
    'stored chart response is discarded after session replacement',
    () async {
      final started = Completer<void>();
      final release = Completer<void>();
      adapter.beforeResponse = () async {
        started.complete();
        await release.future;
      };
      final pending = repository.loadStoredChart();
      await started.future;

      await session.save(
        accessToken: 'replacement-access',
        refreshToken: 'replacement-refresh',
        user: user.copyWith(id: 'owner-b'),
      );
      final rejected = expectLater(
        pending,
        throwsA(
          isA<AppFailure>().having(
            (failure) => failure.isCancelled,
            'cancelled',
            isTrue,
          ),
        ),
      );
      release.complete();
      await rejected;

      expect(adapter.requests.single.method, 'GET');
      expect(await isar.lifeMapChartCacheRecords.count(), 0);
    },
  );

  test(
    'valid null chart and empty minor results are hits, not misses',
    () async {
      adapter.chart = {'chartResult': null};
      adapter.minors = {'pratyantardasas': []};
      expect(await repository.loadChart(), isNull);
      final hit = await repository.readCachedChart();
      expect(hit, isNotNull);
      expect(hit!.chart, isNull);
      await repository.loadMinorPeriods(
        parent: parent,
        mode: AstrologyMode.vedic,
      );
      expect(
        await repository.readCachedMinorPeriods(
          parent: parent,
          mode: AstrologyMode.vedic,
        ),
        isEmpty,
      );
    },
  );

  test('cache scope isolates owner, mode and every birth input', () async {
    await repository.loadChart();
    final variants = [
      user.copyWith(id: 'owner-b'),
      user.copyWith(mode: AstrologyMode.western),
      user.copyWith(birthDate: DateTime.utc(1990, 5, 16)),
      user.copyWith(birthCity: 'Different'),
      user.copyWith(birthTimezone: 'UTC'),
      user.copyWith(birthLatitude: 22),
      user.copyWith(birthLongitude: 104),
      user.copyWith(birthHour: 11),
      user.copyWith(birthMinute: 31),
    ];
    for (final variant in variants) {
      await session.updateCachedUser(variant);
      expect(
        await repository.readCachedChart(),
        isNull,
        reason: 'Changed scope must miss: $variant',
      );
    }
    await session.updateCachedUser(user);
    expect(await repository.readCachedChart(), isNotNull);
    final record =
        (await isar.lifeMapChartCacheRecords.where().findAll()).single;
    expect(record.cacheKey, isNot(contains('PRIVATE_BIRTH_CITY')));
    expect(record.cacheKey, isNot(contains('1990-05-15')));
    expect(record.cacheKey, isNot(contains('Asia/Ho_Chi_Minh')));
  });

  test('active EN VI EN retains separate chart and minor cache rows', () async {
    final englishChart = await repository.loadChart();
    final englishMinors = await repository.loadMinorPeriods(
      parent: parent,
      mode: AstrologyMode.vedic,
    );
    switchLanguage('vi');
    expect(await repository.readCachedChart(), isNull);
    expect(
      await repository.readCachedMinorPeriods(
        parent: parent,
        mode: AstrologyMode.vedic,
      ),
      isNull,
    );
    adapter.chart = chartCacheFixture('vedic', meaning: 'Vietnamese chart');
    adapter.minors = {'pratyantardasas': []};
    final vietnameseChart = await repository.loadChart();
    await repository.loadMinorPeriods(
      parent: parent,
      mode: AstrologyMode.vedic,
    );
    expect((await session.read())!.cachedUser.language, 'en');
    expect(await isar.lifeMapChartCacheRecords.count(), 4);
    expect(
      chartContentEquals(
        (await repository.readCachedChart())!.chart,
        vietnameseChart,
      ),
      isTrue,
    );
    expect(
      await repository.readCachedMinorPeriods(
        parent: parent,
        mode: AstrologyMode.vedic,
      ),
      isEmpty,
    );
    switchLanguage('en');
    expect(
      chartContentEquals(
        (await repository.readCachedChart())!.chart,
        englishChart,
      ),
      isTrue,
    );
    expect(
      lifePeriodsContentEquals(
        (await repository.readCachedMinorPeriods(
          parent: parent,
          mode: AstrologyMode.vedic,
        ))!,
        englishMinors,
      ),
      isTrue,
    );
    expect(await isar.lifeMapChartCacheRecords.count(), 4);
    expect(adapter.requests, hasLength(4));
  });

  test(
    'account language changes do not replace the active language cache',
    () async {
      await repository.loadChart();
      await repository.loadMinorPeriods(
        parent: parent,
        mode: AstrologyMode.vedic,
      );
      await session.updateCachedUser(user.copyWith(language: 'vi'));
      expect(await repository.readCachedChart(), isNotNull);
      expect(
        await repository.readCachedMinorPeriods(
          parent: parent,
          mode: AstrologyMode.vedic,
        ),
        isNotNull,
      );
      expect(languageManager.languageCode, 'en');
      expect(await isar.lifeMapChartCacheRecords.count(), 2);
    },
  );

  for (final minor in [false, true]) {
    test(
      'pre-switch ${minor ? 'minor' : 'chart'} response is rejected after EN VI EN',
      () async {
        final started = Completer<void>();
        final release = Completer<void>();
        adapter.beforeResponse = () async {
          started.complete();
          await release.future;
        };
        final pending = minor
            ? repository.loadMinorPeriods(
                parent: parent,
                mode: AstrologyMode.vedic,
              )
            : repository.loadChart();
        await started.future;
        switchLanguage('vi');
        switchLanguage('en');
        final rejected = expectLater(
          pending,
          throwsA(
            isA<AppFailure>().having(
              (failure) => failure.isCancelled,
              'cancelled',
              isTrue,
            ),
          ),
        );
        release.complete();
        await rejected;
        expect(await isar.lifeMapChartCacheRecords.count(), 0);
        expect((await session.read())!.cachedUser.language, 'en');
      },
    );
  }

  for (final operation in ['chart', 'minor', 'cached chart', 'cached minor']) {
    test(
      'captures app language and revision before first await for $operation',
      () async {
        final entered = Completer<void>();
        final release = Completer<void>();
        session.afterRead = () async {
          entered.complete();
          await release.future;
        };
        final pending = switch (operation) {
          'chart' => repository.loadChart(),
          'minor' => repository.loadMinorPeriods(
            parent: parent,
            mode: AstrologyMode.vedic,
          ),
          'cached chart' => repository.readCachedChart(),
          _ => repository.readCachedMinorPeriods(
            parent: parent,
            mode: AstrologyMode.vedic,
          ),
        };
        await entered.future;
        switchLanguage('vi');
        switchLanguage('en');
        final rejected = expectLater(
          pending,
          throwsA(
            isA<AppFailure>().having(
              (failure) => failure.isCancelled,
              'cancelled',
              isTrue,
            ),
          ),
        );
        session.afterRead = null;
        release.complete();
        await rejected;
        expect(adapter.requests, isEmpty);
        expect(await isar.lifeMapChartCacheRecords.count(), 0);
      },
    );
  }

  test(
    'cleanup before auth clear cancels old chart and tier three responses',
    () async {
      for (final minor in [false, true]) {
        final release = Completer<void>();
        final started = Completer<void>();
        adapter.beforeResponse = () async {
          started.complete();
          await release.future;
        };
        final pending = minor
            ? repository.loadMinorPeriods(
                parent: parent,
                mode: AstrologyMode.vedic,
              )
            : repository.loadChart();
        await started.future;
        await cache.clearOwner(ownerUserId: user.id);
        final rejected = expectLater(
          pending,
          throwsA(
            isA<AppFailure>().having(
              (failure) => failure.isCancelled,
              'cancelled',
              isTrue,
            ),
          ),
        );
        release.complete();
        await rejected;
        expect(await isar.lifeMapChartCacheRecords.count(), 0);
        expect(
          secureStore.values,
          isNot(contains('${LifeMapChartIsarDataSource.keyPrefix}${user.id}')),
        );
      }
    },
  );

  test(
    'same-owner relogin and birth/language changes reject pending results',
    () async {
      for (final change in ['relogin', 'birth', 'language', 'mode', 'owner']) {
        await session.save(
          accessToken: 'access',
          refreshToken: 'refresh',
          user: user,
        );
        final release = Completer<void>();
        final started = Completer<void>();
        adapter.beforeResponse = () async {
          started.complete();
          await release.future;
        };
        final pending = repository.loadChart();
        await started.future;
        switch (change) {
          case 'relogin':
            await session.save(
              accessToken: 'new-access',
              refreshToken: 'new-refresh',
              user: user,
            );
          case 'birth':
            await session.updateCachedUser(user.copyWith(birthMinute: 31));
          case 'language':
            switchLanguage('vi');
          case 'mode':
            await session.updateCachedUser(
              user.copyWith(mode: AstrologyMode.western),
            );
          case 'owner':
            await session.updateCachedUser(user.copyWith(id: 'owner-b'));
        }
        final rejected = expectLater(
          pending,
          throwsA(
            isA<AppFailure>().having(
              (failure) => failure.isCancelled,
              'cancelled',
              isTrue,
            ),
          ),
        );
        release.complete();
        await rejected;
        expect(await isar.lifeMapChartCacheRecords.count(), 0);
      }
    },
  );

  test(
    'captures session revision before resolving owner and rejects cleanup during read',
    () async {
      for (final invalidate in [false, true]) {
        final entered = Completer<void>();
        final release = Completer<void>();
        session.afterRead = () async {
          entered.complete();
          await release.future;
        };
        final pending = repository.loadChart();
        await entered.future;
        if (invalidate) {
          await cache.clearOwner(ownerUserId: user.id);
        } else {
          await session.save(
            accessToken: 'new',
            refreshToken: 'new',
            user: user,
          );
        }
        final rejected = expectLater(
          pending,
          throwsA(
            isA<AppFailure>().having(
              (failure) => failure.isCancelled,
              'cancelled',
              isTrue,
            ),
          ),
        );
        release.complete();
        await rejected;
        expect(adapter.requests, isEmpty);
        session.afterRead = null;
      }
    },
  );

  test(
    'explicit minor mode cannot read or publish another current mode',
    () async {
      await expectLater(
        repository.loadMinorPeriods(
          parent: parent,
          mode: AstrologyMode.western,
        ),
        throwsA(
          isA<AppFailure>().having(
            (failure) => failure.isCancelled,
            'cancelled',
            isTrue,
          ),
        ),
      );
      expect(adapter.requests, isEmpty);
    },
  );

  test(
    'DTO JSON round trips retain every modeled field and both chart discriminators',
    () {
      for (final mode in ['vedic', 'western']) {
        final response = LifeMapChartResponse.fromJson(chartCacheFixture(mode));
        final decoded = LifeMapChartResponse.fromJson(
          jsonDecode(jsonEncode(response)) as Map<String, dynamic>,
        );
        expect(
          chartContentEquals(response.toEntity(), decoded.toEntity()),
          isTrue,
        );
      }
      final response = PratyantardashaResponse.fromJson(minorCacheFixture());
      final decoded = PratyantardashaResponse.fromJson(
        jsonDecode(jsonEncode(response)) as Map<String, dynamic>,
      );
      expect(
        lifePeriodsContentEquals(response.toEntity(), decoded.toEntity()),
        isTrue,
      );
    },
  );
}

class _SessionStore extends LocalAuthSessionStore {
  _SessionStore(super.secureStore);
  Future<void> Function()? afterRead;
  @override
  Future<LocalAuthSession?> read() async {
    final result = await super.read();
    await afterRead?.call();
    return result;
  }
}

class _Adapter implements HttpClientAdapter {
  Map<String, dynamic> chart = chartCacheFixture('vedic');
  Map<String, dynamic> minors = minorCacheFixture();
  final requests = <RequestOptions>[];
  Future<void> Function()? beforeResponse;
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<dynamic>? cancelFuture,
  ) async {
    requests.add(options);
    await beforeResponse?.call();
    return ResponseBody.fromString(
      jsonEncode({
        'success': true,
        'message': 'OK',
        'data': options.path.contains('pratyantardasha') ? minors : chart,
      }),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
