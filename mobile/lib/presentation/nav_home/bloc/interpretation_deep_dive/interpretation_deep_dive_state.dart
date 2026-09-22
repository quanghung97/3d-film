part of 'interpretation_deep_dive_bloc.dart';

@freezed
abstract class InterpretationDeepDiveState with _$InterpretationDeepDiveState {
  const factory InterpretationDeepDiveState({
    /// Async state of the current interpretation request.
    @Default(AppBlocStatus.initial) AppBlocStatus status,

    /// Domain currently represented by [interpretation].
    InterpretationDomain? domain,

    /// Latest successful interpretation, retained during same-domain refresh.
    Interpretation? interpretation,
  }) = _InterpretationDeepDiveState;
}

extension InterpretationDeepDiveStateX on InterpretationDeepDiveState {
  /// Whether the initial load or an explicit refresh is in flight.
  bool get isBusy =>
      status == AppBlocStatus.loading || status == AppBlocStatus.refreshing;

  /// Whether a successful interpretation is available to render.
  bool get hasData => status == AppBlocStatus.success && interpretation != null;
}
