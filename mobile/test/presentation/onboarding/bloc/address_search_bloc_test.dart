import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/domain/onboarding/entities/birth_place_entity.dart';
import 'package:lifelight/domain/onboarding/i_birth_place_repository.dart';
import 'package:lifelight/presentation/onboarding/bloc/address_search_bloc/address_search_bloc.dart';

void main() {
  test(
    'clears the search state without calling the repository for one letter',
    () async {
      final repository = _FakeBirthPlaceRepository();
      final bloc = AddressSearchBloc(repository);
      addTearDown(bloc.close);

      bloc.add(const AddressSearchEvent.queryChanged('V'));
      await Future<void>.delayed(const Duration(milliseconds: 450));

      expect(repository.queries, isEmpty);
      expect(bloc.state.status, AddressSearchStatus.idle);
      expect(bloc.state.query, 'V');
      expect(bloc.state.results, isEmpty);
    },
  );

  test('debounces input by 400ms and keeps only the latest query', () async {
    final repository = _FakeBirthPlaceRepository();
    final bloc = AddressSearchBloc(repository);
    addTearDown(bloc.close);

    bloc.add(const AddressSearchEvent.queryChanged('Ho'));
    await Future<void>.delayed(const Duration(milliseconds: 200));
    bloc.add(const AddressSearchEvent.queryChanged('Hanoi'));
    await Future<void>.delayed(const Duration(milliseconds: 450));

    expect(repository.queries, ['Hanoi']);
    expect(bloc.state.status, AddressSearchStatus.success);
    expect(bloc.state.results.single.displayName, 'Hanoi, Vietnam');
  });

  test('emits loading then empty when the backend returns no cities', () async {
    final repository = _FakeBirthPlaceRepository()..response = const [];
    final bloc = AddressSearchBloc(repository);
    addTearDown(bloc.close);
    final states = <AddressSearchStatus>[];
    final subscription = bloc.stream.listen(
      (state) => states.add(state.status),
    );
    addTearDown(subscription.cancel);

    bloc.add(const AddressSearchEvent.queryChanged('Var'));
    await Future<void>.delayed(const Duration(milliseconds: 450));

    expect(
      states,
      containsAllInOrder([
        AddressSearchStatus.loading,
        AddressSearchStatus.empty,
      ]),
    );
    expect(bloc.state.results, isEmpty);
  });

  test('maps repository failures to a UI-safe failure state', () async {
    final repository = _FakeBirthPlaceRepository()
      ..error = StateError('Geocoder unavailable');
    final bloc = AddressSearchBloc(repository);
    addTearDown(bloc.close);

    bloc.add(const AddressSearchEvent.queryChanged('Var'));
    await Future<void>.delayed(const Duration(milliseconds: 450));

    expect(bloc.state.status, AddressSearchStatus.failure);
    expect(bloc.state.failure, AddressSearchFailure.unknown);
    expect(bloc.state.results, isEmpty);
  });

  test('ignores a stale response after a newer query has started', () async {
    final repository = _CompletingBirthPlaceRepository();
    final bloc = AddressSearchBloc(repository);
    addTearDown(bloc.close);

    bloc.add(const AddressSearchEvent.queryChanged('Var'));
    await Future<void>.delayed(const Duration(milliseconds: 450));
    bloc.add(const AddressSearchEvent.queryChanged('Hanoi'));
    await Future<void>.delayed(const Duration(milliseconds: 450));

    repository.complete('Var', [_place(1, 'Varanasi, India')]);
    await Future<void>.delayed(Duration.zero);
    expect(bloc.state.query, 'Hanoi');
    expect(bloc.state.results, isEmpty);

    repository.complete('Hanoi', [_place(2, 'Hanoi, Vietnam')]);
    await Future<void>.delayed(Duration.zero);
    expect(bloc.state.results.single.displayName, 'Hanoi, Vietnam');
  });

  test('ignores a stale failure after a newer query has started', () async {
    final repository = _CompletingBirthPlaceRepository();
    final bloc = AddressSearchBloc(repository);
    addTearDown(bloc.close);

    bloc.add(const AddressSearchEvent.queryChanged('Var'));
    await Future<void>.delayed(const Duration(milliseconds: 450));
    bloc.add(const AddressSearchEvent.queryChanged('Hanoi'));
    await Future<void>.delayed(const Duration(milliseconds: 450));

    repository.fail('Var', StateError('stale failure'));
    await Future<void>.delayed(Duration.zero);

    expect(bloc.state.query, 'Hanoi');
    expect(bloc.state.status, AddressSearchStatus.loading);
    expect(bloc.state.failure, isNull);
  });
}

final class _FakeBirthPlaceRepository implements IBirthPlaceRepository {
  final queries = <String>[];
  List<BirthPlaceEntity> response = [_place(1, 'Hanoi, Vietnam')];
  Object? error;

  @override
  Future<List<BirthPlaceEntity>> searchCities(String query) async {
    queries.add(query);
    if (error != null) throw error!;
    return response;
  }
}

final class _CompletingBirthPlaceRepository implements IBirthPlaceRepository {
  final _completers = <String, Completer<List<BirthPlaceEntity>>>{};

  @override
  Future<List<BirthPlaceEntity>> searchCities(String query) {
    return (_completers[query] ??= Completer<List<BirthPlaceEntity>>()).future;
  }

  void complete(String query, List<BirthPlaceEntity> result) {
    (_completers[query] ??= Completer<List<BirthPlaceEntity>>()).complete(
      result,
    );
  }

  void fail(String query, Object error) {
    (_completers[query] ??= Completer<List<BirthPlaceEntity>>()).completeError(
      error,
    );
  }
}

BirthPlaceEntity _place(int id, String displayName) => BirthPlaceEntity(
  placeId: id,
  displayName: displayName,
  latitude: 10,
  longitude: 106,
  city: displayName.split(',').first,
  country: 'Vietnam',
);
