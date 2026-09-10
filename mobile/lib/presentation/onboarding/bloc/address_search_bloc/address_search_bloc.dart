import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/domain/onboarding/entities/birth_place_entity.dart';
import 'package:lifelight/domain/onboarding/i_birth_place_repository.dart';

part 'address_search_event.dart';
part 'address_search_state.dart';
part 'address_search_bloc.freezed.dart';

/// Searches city candidates while the address field is being edited.
@injectable
class AddressSearchBloc extends Bloc<AddressSearchEvent, AddressSearchState> {
  AddressSearchBloc(this._repository) : super(const AddressSearchState()) {
    on<AddressSearchQueryChanged>(
      _onQueryChanged,
      transformer: _debounceRestartable(const Duration(milliseconds: 400)),
    );
    on<AddressSearchCleared>(_onCleared);
  }

  final IBirthPlaceRepository _repository;
  int _requestVersion = 0;

  Future<void> _onQueryChanged(
    AddressSearchQueryChanged event,
    Emitter<AddressSearchState> emit,
  ) async {
    final query = event.query.trim();
    final requestVersion = ++_requestVersion;

    if (query.length < 2) {
      emit(
        state.copyWith(
          query: event.query,
          status: AddressSearchStatus.idle,
          results: const [],
          failure: null,
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        query: event.query,
        status: AddressSearchStatus.loading,
        results: const [],
        failure: null,
      ),
    );

    try {
      final results = await _repository.searchCities(query);
      if (emit.isDone || requestVersion != _requestVersion) return;
      emit(
        state.copyWith(
          query: event.query,
          status: results.isEmpty
              ? AddressSearchStatus.empty
              : AddressSearchStatus.success,
          results: results,
          failure: null,
        ),
      );
    } catch (error) {
      if (kDebugMode) {
        emit(
          state.copyWith(
            query: event.query,
            status: AddressSearchStatus.success,
            results: [
              const BirthPlaceEntity(
                displayName: 'Mock failure data for DEBUG',
                placeId: 0,
                latitude: 0.0,
                longitude: 0.0,
              ),
            ],
          ),
        );
      } else {
        emit(
          state.copyWith(
            query: event.query,
            status: AddressSearchStatus.failure,
            results: const [],
            failure: _mapFailure(error),
          ),
        );
      }
    }
  }

  void _onCleared(
    AddressSearchCleared event,
    Emitter<AddressSearchState> emit,
  ) {
    _requestVersion++;
    emit(const AddressSearchState());
  }

  AddressSearchFailure _mapFailure(Object error) {
    final exception = error is ApiException ? error : ApiException.error(error);
    return switch (exception.kind) {
      ApiExceptionKind.network => AddressSearchFailure.network,
      ApiExceptionKind.timeout => AddressSearchFailure.timeout,
      ApiExceptionKind.rateLimited => AddressSearchFailure.rateLimited,
      _ => AddressSearchFailure.unknown,
    };
  }
}

/// Debounces text edits and cancels the previous search when a newer query is
/// ready, without adding a second stream package just for this feature.
EventTransformer<T> _debounceRestartable<T>(Duration delay) {
  return (events, mapper) {
    late StreamController<T> controller;
    StreamSubscription<T>? sourceSubscription;
    StreamSubscription<T>? activeSubscription;
    Timer? timer;
    var sourceDone = false;

    void closeIfComplete() {
      if (sourceDone && activeSubscription == null) controller.close();
    }

    controller = StreamController<T>(
      onListen: () {
        sourceSubscription = events.listen(
          (event) {
            timer?.cancel();
            timer = Timer(delay, () {
              activeSubscription?.cancel();
              late final StreamSubscription<T> currentSubscription;
              currentSubscription = mapper(event).listen(
                controller.add,
                onError: controller.addError,
                onDone: () {
                  if (identical(activeSubscription, currentSubscription)) {
                    activeSubscription = null;
                    closeIfComplete();
                  }
                },
              );
              activeSubscription = currentSubscription;
            });
          },
          onError: controller.addError,
          onDone: () {
            sourceDone = true;
            timer?.cancel();
            closeIfComplete();
          },
        );
      },
      onCancel: () async {
        timer?.cancel();
        await sourceSubscription?.cancel();
        await activeSubscription?.cancel();
      },
    );
    return controller.stream;
  };
}
