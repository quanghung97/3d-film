import { ApiProperty } from '@nestjs/swagger';

import type { EntitlementTier } from '@common/security/entitlement-reader';

import type { ProposedTime } from '../interfaces';

/**
 * Everything the client needs to decide where a "rectify my birth time"
 * tap should land, resolved in one round-trip before the user leaves the
 * entry screen.
 *
 * It exists because `GET /rectification/sessions` carries no entitlement or
 * quota signal at all, so a client reading only sessions cannot tell a user
 * who may start a new session from one who would be refused — it would find
 * out only when `POST /rectification/sessions` rejects the turn, several
 * screens deep into the flow. Re-rectification is currently unrestricted.
 *
 * The client's decision order is: free-swap window first (it is free for
 * every tier, per permission-matrix row 8b), then quota.
 */
export class RecommendedRectificationDto {
  /**
   * The caller's entitlement tier. Only `free` and `pro` exist; the product
   * has no Lifetime tier despite permission-matrix row 8 naming one.
   */
  @ApiProperty({
    enum: ['free', 'pro'],
    description:
      'Authorization-bearing tier. Mobile maps additive unknown values to non-entitling free.',
  })
  tier!: EntitlementTier;

  /**
   * Re-rectification slots left. While temporary unrestricted access is
   * active, this is `Number.MAX_SAFE_INTEGER`.
   */
  @ApiProperty()
  quotaRemaining!: number;

  /** Re-rectification limit; `Number.MAX_SAFE_INTEGER` while unrestricted. */
  @ApiProperty()
  quotaLimit!: number;

  /**
   * Whether the caller has ever started a session. `false` means their
   * first session is still unused.
   */
  @ApiProperty()
  hasAnySession!: boolean;

  /**
   * The next quota-reset instant as an ISO-8601 UTC timestamp. Always `null`
   * while temporary unrestricted access is active.
   */
  @ApiProperty({ nullable: true, example: '2026-10-01T00:00:00.000Z' })
  proResetIn!: string | null;

  /**
   * Id of the caller's most recently applied session, or `null` when none
   * has been applied. Addresses the swap screen.
   */
  @ApiProperty({ nullable: true })
  appliedSessionId!: string | null;

  /**
   * Last day the applied session may still be swapped for free,
   * `YYYY-MM-DD` in the user's timezone. Passed through verbatim from the
   * session row.
   */
  @ApiProperty({ nullable: true, example: '2026-09-22' })
  freeSwapUntil!: string | null;

  /**
   * The caller's current birth date from BirthData, `YYYY-MM-DD`, when one
   * has been saved. This is returned independently of the applied session.
   */
  @ApiProperty({ nullable: true, example: '1990-01-01' })
  birthDate!: string | null;

  /**
   * Whether the free-swap window is still open today, decided server-side
   * with the same comparison `swap()` enforces, so the client never has to
   * re-derive it against a different clock or timezone.
   */
  @ApiProperty()
  isWithinFreeSwapWindow!: boolean;

  /**
   * Proposals belonging to [appliedSessionId], for the swap screen. Empty
   * when no session has been applied.
   */
  @ApiProperty({ type: 'array', items: { type: 'object' } })
  proposedTimes!: ProposedTime[];
}
