part of 'synastry_letters_bloc.dart';

@freezed
abstract class SynastryLettersState with _$SynastryLettersState {
  const factory SynastryLettersState({
    @Default(AppBlocStatus.initial) AppBlocStatus status,
    @Default(<SynastryTurn>[]) List<SynastryTurn> turns,
    @Default(<String, SynastryProfile>{})
    Map<String, SynastryProfile> profilesById,
    @Default(1) int page,
    @Default(false) bool hasNextPage,
    @Default(false) bool isLoadingMore,

    /// The notified turn to scroll to and highlight, once found in [turns].
    /// Null when no notification launched this screen, or the requested
    /// turn was not found within the bounded search.
    String? focusedTurnId,
    ApiException? error,
  }) = _SynastryLettersState;
}

extension SynastryLettersStateX on SynastryLettersState {
  /// The saved partner name for [profileId], or null when unresolved.
  String? partnerNameFor(String profileId) => profilesById[profileId]?.name;
}
