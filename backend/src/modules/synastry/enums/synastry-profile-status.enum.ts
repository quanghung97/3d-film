/**
 * Status of a SYNASTRY_PROFILE. A profile is immutable once created (no
 * edit/delete) — the only allowed mutation is a `status` transition, driven by
 * the wallet's lock/unlock lifecycle (applyDropLock / applyRepurchaseUnlock).
 */
export enum SynastryProfileStatus {
  DRAFT = 'draft',
  ACTIVE = 'active',
  LOCKED = 'locked',
}
