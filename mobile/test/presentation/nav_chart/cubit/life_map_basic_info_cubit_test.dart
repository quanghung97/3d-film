import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/domain/astrology/entities/astrology_house.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/astrology/entities/life_map_basic_info.dart';
import 'package:lifelight/presentation/nav_chart/cubit/life_map_basic_info_cubit.dart';

import '../../../support/fake_life_map_basic_info_repository.dart';

void main() {
  test('house requests deduplicate without signs; planets stay lazy', () async {
    final repository = FakeLifeMapBasicInfoRepository();
    final cubit = LifeMapBasicInfoCubit(repository);
    addTearDown(cubit.close);
    await Future.wait([
      cubit.loadHouses(mode: AstrologyMode.western, language: 'vi'),
      cubit.loadHouses(mode: AstrologyMode.western, language: 'vi'),
    ]);
    expect(repository.houseCalls, [AstrologyMode.western]);
    expect(repository.signCalls, isEmpty);
    expect(repository.planetCalls, isEmpty);
    expect(cubit.state.houses.status, AppBlocStatus.success);
    await cubit.loadPlanets(mode: AstrologyMode.western, language: 'vi');
    await cubit.loadPlanets(mode: AstrologyMode.western, language: 'vi');
    expect(repository.planetCalls, [AstrologyMode.western]);
  });

  test(
    'house failure does not block planets and retries only houses',
    () async {
      final repository = FakeLifeMapBasicInfoRepository()..failHouses = true;
      final cubit = LifeMapBasicInfoCubit(repository);
      addTearDown(cubit.close);
      await cubit.loadHouses(mode: AstrologyMode.vedic, language: 'vi');
      expect(cubit.state.houses.status, AppBlocStatus.failure);
      await cubit.loadPlanets(mode: AstrologyMode.vedic, language: 'vi');
      expect(cubit.state.planets.status, AppBlocStatus.success);
      repository.failHouses = false;
      await cubit.retry(LifeMapBasicInfoKind.houses);
      expect(cubit.state.houses.status, AppBlocStatus.success);
      expect(repository.houseCalls, hasLength(2));
      expect(repository.planetCalls, hasLength(1));
      expect(repository.signCalls, isEmpty);
    },
  );

  test(
    'obsolete locale completion cannot overwrite current catalog state',
    () async {
      final repository = FakeLifeMapBasicInfoRepository();
      final pending = Completer<LifeMapBasicInfoCatalog<AstrologyHouse>>();
      repository.pendingHouses = pending;
      final cubit = LifeMapBasicInfoCubit(repository);
      addTearDown(cubit.close);
      final old = cubit.loadHouses(mode: AstrologyMode.western, language: 'vi');
      repository
        ..pendingHouses = null
        ..language = 'en';
      await cubit.loadHouses(mode: AstrologyMode.western, language: 'en');
      pending.complete(
        const LifeMapBasicInfoCatalog(
          mode: AstrologyMode.western,
          language: 'vi',
          items: [
            LifeMapBasicInfo(
              id: AstrologyHouse.first,
              name: 'Old',
              meaning: 'Old',
            ),
          ],
        ),
      );
      await old;
      expect(cubit.state.language, 'en');
      expect(cubit.state.houses.catalog?.language, 'en');
      expect(
        cubit.state.houses.item(AstrologyHouse.first)?.meaning,
        contains('(en)'),
      );
    },
  );

  test('mode cache is reused without cross-mode results', () async {
    final repository = FakeLifeMapBasicInfoRepository();
    final cubit = LifeMapBasicInfoCubit(repository);
    addTearDown(cubit.close);
    await cubit.loadHouses(mode: AstrologyMode.western, language: 'vi');
    await cubit.loadHouses(mode: AstrologyMode.vedic, language: 'vi');
    await cubit.loadHouses(mode: AstrologyMode.western, language: 'vi');
    expect(repository.houseCalls, [AstrologyMode.western, AstrologyMode.vedic]);
    expect(cubit.state.mode, AstrologyMode.western);
    expect(cubit.state.houses.catalog?.mode, AstrologyMode.western);
  });

  test('disposed flow ignores outstanding catalog results', () async {
    final repository = FakeLifeMapBasicInfoRepository();
    final pending = Completer<LifeMapBasicInfoCatalog<AstrologyHouse>>();
    repository.pendingHouses = pending;
    final cubit = LifeMapBasicInfoCubit(repository);
    final load = cubit.loadHouses(mode: AstrologyMode.western, language: 'vi');
    await cubit.close();
    pending.complete(
      const LifeMapBasicInfoCatalog(
        mode: AstrologyMode.western,
        language: 'vi',
        items: [],
      ),
    );
    await load;
    expect(cubit.isClosed, isTrue);
  });
}
