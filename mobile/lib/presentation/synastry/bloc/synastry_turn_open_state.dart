part of 'synastry_turn_open_cubit.dart';

@freezed
abstract class SynastryTurnOpenState with _$SynastryTurnOpenState {
  const factory SynastryTurnOpenState({
    @Default(AppBlocStatus.initial) AppBlocStatus status,

    /// The opened turn once [status] is success. Carries
    /// `resultText`/`result`/`dashaTimeline` now that the backend has
    /// authorized them, but [SynastrySealedEnvelopeScreen] never reads those
    /// fields off it — it only forwards the whole value to `onOpened` for
    /// F-07 to render.
    SynastryTurn? turn,
    ApiException? error,
  }) = _SynastryTurnOpenState;
}
