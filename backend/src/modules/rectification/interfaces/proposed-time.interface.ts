import type { TimeWindow } from './time-window.interface';

/**
 * One candidate produced by a `kind: 'result'` `RectificationEvent` from
 * `VedicGrpcClient.rectifyBirthTime()` (mirrors the SDK's
 * `RectificationResultEvent`), persisted into
 * `RectificationSession.proposedTimes` (jsonb array — `terminal-result-persists-proposal`).
 * `id` is app-generated (not from the engine) so `RectificationSession.selectedTimeId`
 * can point at one entry of the array.
 */
export interface ProposedTime {
  id: string;
  finalTime: string; // "HH:MM:00" local — the pada-resolved final pick
  ascSign: string;
  narrowedWindow?: TimeWindow;
  confidenceTier: 'Very High' | 'High' | 'Moderate' | 'Low';
  // Backend-derived presentation convention (CONFIDENCE_SCORE_BY_TIER) — not
  // an engine measurement. See rectification.constants.ts.
  confidenceScore: number;
  remainingCandidateCount: number;
  rationale: string;
  truncated: boolean;
  ascendantPada?: number;
  ascendantQuarter?: number;
  ascendantNakshatra?: string;
  ascendantLunarMansion?: string;
  ascendantResolutionPhase?: 'sign' | 'station' | 'pada';
  proposedAt: string; // ISO timestamp, when this candidate was appended
}
