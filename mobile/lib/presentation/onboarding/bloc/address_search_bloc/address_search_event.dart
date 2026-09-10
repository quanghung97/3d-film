part of 'address_search_bloc.dart';

@freezed
sealed class AddressSearchEvent with _$AddressSearchEvent {
  /// Fired for every edit in the city search field.
  const factory AddressSearchEvent.queryChanged(String query) =
      AddressSearchQueryChanged;

  /// Hides the current suggestions after a place is selected or the field is
  /// cleared.
  const factory AddressSearchEvent.cleared() = AddressSearchCleared;
}
