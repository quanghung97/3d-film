/**
 * Lifecycle of a SYNASTRY_TURN.
 *
 *   pending          — created by `POST /synastry`, awaiting the synastry-reply job
 *   answered_sealed  — narrative produced; full text hidden until the user opens
 *   answered_opened  — user opened the envelope; the complete reading is available
 *   answered_locked  — historical reading content is locked after entitlement loss
 *   failed           — the partner chat errored; wallet refunded, user notified
 */
export enum SynastryTurnStatus {
  PENDING = 'pending',
  ANSWERED_SEALED = 'answered_sealed',
  ANSWERED_OPENED = 'answered_opened',
  ANSWERED_LOCKED = 'answered_locked',
  FAILED = 'failed',
}
