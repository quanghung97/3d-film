part of 'interpretation_deep_dive_bloc.dart';

@freezed
abstract class InterpretationDeepDiveState with _$InterpretationDeepDiveState {
  const factory InterpretationDeepDiveState({
    /// Async state of the current interpretation request.
    @Default(AppBlocStatus.initial) AppBlocStatus status,

    /// Latest completed interpretation for the current domain.
    Interpretation? interpretation,

    /// Partial Markdown accumulated while SSE is streaming.
    @Default('') String streamingContent,

    /// Error code if the interpretation request failed.
    ApiException? errorCode,
  }) = _InterpretationDeepDiveState;
}

extension InterpretationDeepDiveStateX on InterpretationDeepDiveState {
  bool get isBusy =>
      status == AppBlocStatus.loading || status == AppBlocStatus.refreshing;

  bool get hasData =>
      status == AppBlocStatus.success &&
      interpretation != null &&
      content.isNotEmpty;

  bool get isStreaming =>
      status == AppBlocStatus.loading && streamingContent.isNotEmpty;

  String get content =>
      isStreaming ? streamingContent : (interpretation?.content ?? '');
}
