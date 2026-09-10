part of 'address_search_bloc.dart';

/// Render states for the address suggestion dropdown.
enum AddressSearchStatus { idle, loading, success, empty, failure }

/// UI-safe error categories exposed by the search BLoC.
enum AddressSearchFailure { network, timeout, rateLimited, unknown }

@freezed
abstract class AddressSearchState with _$AddressSearchState {
  const factory AddressSearchState({
    @Default('') String query,
    @Default(AddressSearchStatus.idle) AddressSearchStatus status,
    @Default(<BirthPlaceEntity>[]) List<BirthPlaceEntity> results,
    AddressSearchFailure? failure,
  }) = _AddressSearchState;
}
