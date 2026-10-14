import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/domain/astrology/entities/astrology_house.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/astrology/entities/astrology_planet.dart';
import 'package:lifelight/domain/astrology/entities/zodiac_sign.dart';
import 'package:lifelight/domain/astrology/entities/life_map_basic_info.dart';
import 'package:lifelight/domain/astrology/i_life_map_basic_info_repository.dart';
import 'package:lifelight/domain/core/failures/app_failure.dart';

// Enum identities refer to catalog resources, not localized description prose.
enum LifeMapBasicInfoKind { houses, signs, planets }

final class LifeMapBasicInfoSlot<T> {
  const LifeMapBasicInfoSlot({
    this.status = AppBlocStatus.initial,
    this.catalog,
  });

  final AppBlocStatus status;
  final LifeMapBasicInfoCatalog<T>? catalog;

  LifeMapBasicInfo<T>? item(T id) {
    final matches = catalog?.items.where((item) => item.id == id);
    return matches != null && matches.length == 1 ? matches.single : null;
  }
}

final class LifeMapBasicInfoState {
  const LifeMapBasicInfoState({
    this.mode,
    this.language,
    this.houses = const LifeMapBasicInfoSlot<AstrologyHouse>(),
    this.signs = const LifeMapBasicInfoSlot<ZodiacSign>(),
    this.planets = const LifeMapBasicInfoSlot<AstrologyPlanet>(),
  });

  final AstrologyMode? mode;
  final String? language;
  final LifeMapBasicInfoSlot<AstrologyHouse> houses;
  final LifeMapBasicInfoSlot<ZodiacSign> signs;
  final LifeMapBasicInfoSlot<AstrologyPlanet> planets;
}

@injectable
class LifeMapBasicInfoCubit extends Cubit<LifeMapBasicInfoState> {
  LifeMapBasicInfoCubit(this._repository)
    : super(const LifeMapBasicInfoState());

  final ILifeMapBasicInfoRepository _repository;

  final _houseCache =
      <(AstrologyMode, String), LifeMapBasicInfoSlot<AstrologyHouse>>{};
  final _signCache =
      <(AstrologyMode, String), LifeMapBasicInfoSlot<ZodiacSign>>{};
  final _planetCache =
      <(AstrologyMode, String), LifeMapBasicInfoSlot<AstrologyPlanet>>{};
  final _pending =
      <(LifeMapBasicInfoKind, AstrologyMode, String), Future<void>>{};

  void _context(AstrologyMode mode, String language) {
    if (isClosed || (state.mode == mode && state.language == language)) return;
    final key = (mode, language);
    emit(
      LifeMapBasicInfoState(
        mode: mode,
        language: language,
        houses:
            _houseCache[key] ?? const LifeMapBasicInfoSlot<AstrologyHouse>(),
        signs: _signCache[key] ?? const LifeMapBasicInfoSlot<ZodiacSign>(),
        planets:
            _planetCache[key] ?? const LifeMapBasicInfoSlot<AstrologyPlanet>(),
      ),
    );
  }

  Future<void> loadHouses({
    required AstrologyMode mode,
    required String language,
  }) async {
    _context(mode, language);
    if (isClosed) return;
    await _houses(mode, language);
  }

  Future<void> loadHouseDetail({
    required AstrologyMode mode,
    required String language,
  }) async {
    _context(mode, language);
    if (isClosed) return;
    await Future.wait([_houses(mode, language), _signs(mode, language)]);
  }

  Future<void> loadPlanets({
    required AstrologyMode mode,
    required String language,
  }) async {
    _context(mode, language);
    if (isClosed) return;
    await _planets(mode, language);
  }

  Future<void> retry(LifeMapBasicInfoKind kind) async {
    final mode = state.mode;
    final language = state.language;
    if (mode == null || language == null || isClosed) return;
    await switch (kind) {
      LifeMapBasicInfoKind.houses => _houses(mode, language, force: true),
      LifeMapBasicInfoKind.signs => _signs(mode, language, force: true),
      LifeMapBasicInfoKind.planets => _planets(mode, language, force: true),
    };
  }

  Future<void> _houses(
    AstrologyMode mode,
    String language, {
    bool force = false,
  }) => _load(
    kind: LifeMapBasicInfoKind.houses,
    mode: mode,
    language: language,
    cache: _houseCache,
    force: force,
    fetch: () => _repository.loadHouses(mode: mode),
    update: (slot) => emit(
      LifeMapBasicInfoState(
        mode: state.mode,
        language: state.language,
        houses: slot,
        signs: state.signs,
        planets: state.planets,
      ),
    ),
  );

  Future<void> _signs(
    AstrologyMode mode,
    String language, {
    bool force = false,
  }) => _load(
    kind: LifeMapBasicInfoKind.signs,
    mode: mode,
    language: language,
    cache: _signCache,
    force: force,
    fetch: () => _repository.loadSigns(mode: mode),
    update: (slot) => emit(
      LifeMapBasicInfoState(
        mode: state.mode,
        language: state.language,
        houses: state.houses,
        signs: slot,
        planets: state.planets,
      ),
    ),
  );

  Future<void> _planets(
    AstrologyMode mode,
    String language, {
    bool force = false,
  }) => _load(
    kind: LifeMapBasicInfoKind.planets,
    mode: mode,
    language: language,
    cache: _planetCache,
    force: force,
    fetch: () => _repository.loadPlanets(mode: mode),
    update: (slot) => emit(
      LifeMapBasicInfoState(
        mode: state.mode,
        language: state.language,
        houses: state.houses,
        signs: state.signs,
        planets: slot,
      ),
    ),
  );

  Future<void> _load<T>({
    required LifeMapBasicInfoKind kind,
    required AstrologyMode mode,
    required String language,
    required Map<(AstrologyMode, String), LifeMapBasicInfoSlot<T>> cache,
    required Future<LifeMapBasicInfoCatalog<T>> Function() fetch,
    required void Function(LifeMapBasicInfoSlot<T>) update,
    bool force = false,
  }) {
    final key = (mode, language);
    final request = (kind, mode, language);
    if (_pending[request] case final future?) return future;
    if (!force && cache[key]?.status == AppBlocStatus.success) {
      return Future.value();
    }
    void publish(LifeMapBasicInfoSlot<T> slot) {
      cache[key] = slot;
      if (!isClosed && state.mode == mode && state.language == language) {
        update(slot);
      }
    }

    publish(LifeMapBasicInfoSlot<T>(status: AppBlocStatus.loading));
    final future = () async {
      try {
        final catalog = await fetch();
        publish(
          LifeMapBasicInfoSlot(
            status: catalog.mode == mode
                ? AppBlocStatus.success
                : AppBlocStatus.failure,
            catalog: catalog.mode == mode ? catalog : null,
          ),
        );
      } on AppFailure {
        publish(LifeMapBasicInfoSlot<T>(status: AppBlocStatus.failure));
      } finally {
        _pending.remove(request);
      }
    }();
    _pending[request] = future;
    return future;
  }
}
