part of 'synastry_reading_flow_bloc.dart';

/// Where the narrative stream stands, independently of [SynastryReadingFlowState.status],
/// which describes the open command alone.
enum SynastryStreamStatus {
  /// No stream for this turn — either not started, or deliberately skipped
  /// because the turn is not streamable in its current lifecycle (for
  /// example, sealed or locked).
  idle,

  /// Connected and appending deltas.
  streaming,

  /// A terminal `done` frame arrived: the narrative is whole.
  completed,

  /// The stream dropped. Whatever was revealed stays; `turn.resultText`
  /// remains the authoritative full text.
  failed,
}

@freezed
abstract class SynastryReadingFlowState with _$SynastryReadingFlowState {
  const factory SynastryReadingFlowState({
    /// The `POST /synastry/:id/open` round trip.
    @Default(AppBlocStatus.initial) AppBlocStatus status,

    /// The opened turn. Its full/locked `contentAccess` projection decides
    /// what F-07 renders.
    SynastryTurn? turn,
    @Default(SynastryStreamStatus.idle) SynastryStreamStatus streamStatus,

    /// Narrative revealed so far, accumulated from the stream's deltas.
    @Default('') String streamedText,

    /// Last applied frame sequence — the resume cursor.
    @Default(0) int lastSequence,
    ApiException? error,
  }) = _SynastryReadingFlowState;
}

extension SynastryReadingFlowStateX on SynastryReadingFlowState {
  bool get isOpening => status.isLoading;

  /// Whether the reading screen should render the live stream rather than the
  /// turn's settled `resultText`.
  ///
  /// Only while frames are still arriving: once the stream completes or fails,
  /// `resultText` is the authoritative text and is what gets rendered, so a
  /// dropped stream degrades to the full reading instead of a truncated one.
  bool get isStreaming => streamStatus == SynastryStreamStatus.streaming;
}
