part of 'interpretation_deep_dive_bloc.dart';

@freezed
abstract class InterpretationDeepDiveState with _$InterpretationDeepDiveState {
  const factory InterpretationDeepDiveState({
    /// Async state of the current interpretation request.
    @Default(AppBlocStatus.initial) AppBlocStatus status,

    /// Domain currently represented by [interpretation].
    InterpretationDomain? domain,

    /// Mapping of interpretation domains to their latest successful interpretations.
    Map<InterpretationDomain, Interpretation>? mapInterpretation,

    /// Partial Markdown accumulated for domains whose SSE stream is active.
    @Default(<InterpretationDomain, String>{})
    Map<InterpretationDomain, String> streamingContent,
  }) = _InterpretationDeepDiveState;
}

extension InterpretationDeepDiveStateX on InterpretationDeepDiveState {
  /// Whether the initial load or an explicit refresh is in flight.
  bool get isBusy =>
      status == AppBlocStatus.loading || status == AppBlocStatus.refreshing;

  /// Whether a successful interpretation is available to render.
  bool get hasData =>
      status == AppBlocStatus.success &&
      (mapInterpretation?.containsKey(domain) ?? false);

  Interpretation? get currentInterpretation {
    try {
      return mapInterpretation?[domain];
    } catch (_) {
      return null;
    }
  }

  /// Content rendered immediately while the current interpretation streams.
  String get currentContent =>
      streamingContent[domain] ?? currentInterpretation?.content ?? '';
}
