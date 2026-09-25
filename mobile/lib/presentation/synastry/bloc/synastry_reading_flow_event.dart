part of 'synastry_reading_flow_bloc.dart';

@freezed
sealed class SynastryReadingFlowEvent with _$SynastryReadingFlowEvent {
  /// The envelope was deliberately tapped (F-06).
  const factory SynastryReadingFlowEvent.openRequested(String turnId) =
      SynastryReadingFlowOpenRequested;

  /// One frame arrived on the narrative stream.
  const factory SynastryReadingFlowEvent.streamEventReceived(
    SynastryStreamEvent event,
  ) = SynastryReadingFlowStreamEventReceived;

  /// The stream failed. The already-revealed text stays on screen.
  const factory SynastryReadingFlowEvent.streamFailed() =
      SynastryReadingFlowStreamFailed;

  /// The stream closed, with or without a terminal frame.
  const factory SynastryReadingFlowEvent.streamEnded() =
      SynastryReadingFlowStreamEnded;
}
