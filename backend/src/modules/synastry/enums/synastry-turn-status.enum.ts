/**
 * Lifecycle of a SYNASTRY_TURN.
 *
 *   pending          — created by `POST /synastry`, awaiting the synastry-reply job
 *   answered_sealed  — narrative produced; full text hidden until the user opens
 *   answered_opened  — user opened the full (paid-tier) answer
 *   answered_locked  — revealed only as a teaser (free tier) / content locked
 *   failed           — the partner chat errored; wallet refunded, user notified
 */
export enum SynastryTurnStatus {
  PENDING = 'pending',
  ANSWERED_SEALED = 'answered_sealed',
  ANSWERED_OPENED = 'answered_opened',
  ANSWERED_LOCKED = 'answered_locked',
  FAILED = 'failed',
}
