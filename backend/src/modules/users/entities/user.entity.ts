import { EntitySchema } from '@mikro-orm/core';

import { AccountDeletionState } from '@/modules/account-deletion/enums';
import { BaseEntity, baseEntitySchema } from '@common/entities';
import {
  InterpretationLength,
  InterpretationStyle,
  ProfileGender,
  SexualOrientation,
} from '@/modules/onboarding/enums';
import { UserNameSource, UserRole } from '../enums';
import {
  ConversationMode,
  ConversationPersonaId,
} from '@/modules/conversation/enums';

/**
 * USER — account created/loaded via social OAuth (docs/design/database/user.md).
 *
 * The uuid PK is `BaseEntity.id` (mapped to the `user_id` column below). Concrete
 * feature columns are snake_case in the DB via `fieldName`. Soft-delete travels
 * on the inherited `deletedAt` + global `softDelete` filter from baseEntitySchema.
 */
export class User extends BaseEntity {
  email?: string | null;
  language!: string;
  /** Display name, seeded from the first social provider that supplies one. */
  name?: string | null;
  /** Whether the current display name came from social identity or Profile. */
  nameSource?: UserNameSource;
  /** Avatar URL, seeded from the first social provider that supplies one. */
  avatarUrl?: string | null;
  timezone!: string;
  role: UserRole = UserRole.USER;
  conversationMode: ConversationMode = ConversationMode.WESTERN;
  conversationPersonaId: ConversationPersonaId =
    ConversationPersonaId.DIGITAL_SOULMATE;
  // ⬇ F02 onboarding columns (Task 3) — all additive/defaulted, safe on existing rows.
  gender?: ProfileGender;
  sexualOrientation?: SexualOrientation;
  preferredInterpretationStyle: InterpretationStyle =
    InterpretationStyle.BEGINNER_FRIENDLY;
  preferredInterpretationLength: InterpretationLength =
    InterpretationLength.BRIEF;
  // MED-2: left unset until the onboarding consent checkpoint sets it — a
  // not-yet-onboarded user must not read as 'journal' or 'life_map'.
  accessMode?: string; // 'journal' | 'life_map' — set by onboarding consent
  onboardingCompleted: boolean = false;
  journalAiOptin: boolean = false;
  /** Whether this account has opted in to receive remote push notifications. */
  pushNotificationsEnabled: boolean = true;
  journalPinHash?: string;
  // F04 journal PIN lock (Task 5). Additive nullable timestamptz. Set when 3
  // consecutive wrong unlock attempts trigger a 3h lock (REQ-JOUR-001
  // pin-lockout); cleared on successful re-auth (AuthService.social/refresh) and
  // on forgot-PIN reset. Known gap in 2026-08-21-database.md — doc owner to note.
  journalPinLockedUntil?: Date;
  // HIGH-08: sliding-window unlock — set on a successful unlock()/setPin()/
  // resetPin(), and re-slid forward on every journal CRUD call. journal.service's
  // assertUnlocked() requires `now < journalPinUnlockedUntil`, not just "PIN is
  // set" (see JOURNAL_UNLOCK_IDLE_MS in journal.constants.ts).
  journalPinUnlockedUntil?: Date;
  // MED-16: consecutive wrong-unlock counter, persisted (was a process-local
  // Map in JournalService — lost on restart, not shared across instances).
  // Incremented/reset by JournalService.unlock()/setPin()/resetPin().
  journalPinWrongAttempts: number = 0;
  // One-shot proof-of-reauth for forgot-PIN. ONLY AuthService.social() sets it
  // (that branch has just re-verified a live IdP id_token); ONLY
  // JournalService.resetPin() consumes it, clearing it on the success path so a
  // single re-auth cannot reset the PIN twice. refresh() deliberately does NOT
  // set it — see the SEC comment in auth.service.ts. A stamp older than
  // JOURNAL_REAUTH_WINDOW_MS is treated as absent.
  journalReauthAt?: Date;
  ahaConsumed: boolean = false;
  lastActiveAt?: Date;
  // ⬇ Wave-2 (F06 home) — additive flag set to true on first GET /home.
  // Additive, default false; safe on existing rows (immutable-additive rule).
  lifeMapHomeVisited: boolean = false;
  // ⬇ Permanent account deletion (Task 1) — `deletionState`, not `deletedAt`,
  // is the authoritative permanence signal (database reference, "Altered
  // tables"). `deletedAt` alone still means "legacy restorable".
  // Typed as the enum, not a bare string: a comparison against an
  // AccountDeletionState member is otherwise unchecked and can be silently
  // always-false. The DB column stays `text` + CHECK (house convention).
  deletionState: AccountDeletionState = AccountDeletionState.ACTIVE;
  deletionRequestedAt?: Date;
  // Backfilled by Task 3's M2 migration; indexed for the retention sweep's
  // ownership guard and the single-active-owner partial unique index below.
  quotaSubjectId?: string;
  /** Private durable notification planning state; excluded from profile DTOs. */
  notificationNextPlanAt?: Date;
  notificationPlanVersion: number = 0;
  notificationPlanLeaseToken?: string;
  notificationPlanLeaseUntil?: Date;
  notificationPlanStartedAt?: Date;
  notificationPlanWakeupAt?: Date;
}

export const userSchema = new EntitySchema<User, BaseEntity>({
  class: User,
  extends: baseEntitySchema,
  tableName: 'users',
  checks: [
    {
      name: 'users_deletion_state_check',
      expression: `"deletion_state" in ('active', 'deletion_pending', 'purging')`,
    },
  ],
  indexes: [
    { properties: ['email'] },
    { properties: ['deletedAt'], name: 'users_deleted_at_index' },
    { properties: ['quotaSubjectId'], name: 'users_quota_subject_id_index' },
    {
      name: 'users_notification_next_plan_at_id_index',
      properties: ['notificationNextPlanAt', 'id'],
      where: `"notification_next_plan_at" is not null and "deleted_at" is null and "deletion_state" = 'active'`,
    },
    {
      name: 'users_notification_plan_lease_until_index',
      properties: ['notificationPlanLeaseUntil'],
      where: `"notification_plan_lease_token" is not null and "deleted_at" is null and "deletion_state" = 'active'`,
    },
    {
      name: 'users_timezone_id_active_index',
      properties: ['timezone', 'id'],
      where: `"deleted_at" is null and "deletion_state" = 'active'`,
    },
    // Partial — almost every row is 'active', so the index stays tiny.
    {
      name: 'users_deletion_state_index',
      properties: ['deletionState'],
      where: `"deletion_state" <> 'active'`,
    },
  ],
  uniques: [
    // Enforces the single-active-owner invariant (amendment 2): a quota
    // subject has at most one ACTIVE application-account owner. Rows being
    // deleted drop out of the index entirely (deletion_state <> 'active'),
    // so a purged account never blocks a re-registration. See the database
    // reference, "Single-active-owner invariant".
    {
      name: 'users_active_quota_subject_unique',
      properties: ['quotaSubjectId'],
      where: `"quota_subject_id" is not null and "deletion_state" = 'active'`,
    },
  ],
  properties: {
    email: { type: 'string', nullable: true },
    language: { type: 'string' },
    name: { type: 'string', fieldName: 'name', nullable: true },
    nameSource: { type: 'text', fieldName: 'name_source', nullable: true },
    avatarUrl: { type: 'string', fieldName: 'avatar_url', nullable: true },
    timezone: { type: 'string', default: 'UTC' },
    role: { type: 'string', default: UserRole.USER, nullable: false },
    conversationMode: {
      type: 'string',
      fieldName: 'conversation_mode',
      default: ConversationMode.WESTERN,
      nullable: false,
    },
    conversationPersonaId: {
      type: 'string',
      fieldName: 'conversation_persona_id',
      default: ConversationPersonaId.DIGITAL_SOULMATE,
      nullable: false,
    },
    gender: { type: 'text', nullable: true },
    sexualOrientation: {
      type: 'text',
      fieldName: 'sexual_orientation',
      nullable: true,
    },
    preferredInterpretationStyle: {
      type: 'text',
      fieldName: 'preferred_interpretation_style',
      default: 'beginner_friendly',
    },
    preferredInterpretationLength: {
      type: 'text',
      fieldName: 'preferred_interpretation_length',
      default: 'brief',
    },
    accessMode: {
      type: 'text',
      fieldName: 'access_mode',
      nullable: true,
    },
    onboardingCompleted: {
      type: 'boolean',
      fieldName: 'onboarding_completed',
      default: false,
    },
    journalAiOptin: {
      type: 'boolean',
      fieldName: 'journal_ai_optin',
      default: false,
    },
    pushNotificationsEnabled: {
      type: 'boolean',
      fieldName: 'push_notifications_enabled',
      default: true,
    },
    journalPinHash: {
      type: 'text',
      fieldName: 'journal_pin_hash',
      nullable: true,
    },
    journalPinLockedUntil: {
      type: 'Date',
      fieldName: 'journal_pin_locked_until',
      nullable: true,
    },
    journalPinUnlockedUntil: {
      type: 'Date',
      fieldName: 'journal_pin_unlocked_until',
      nullable: true,
    },
    journalPinWrongAttempts: {
      type: 'integer',
      fieldName: 'journal_pin_wrong_attempts',
      default: 0,
    },
    journalReauthAt: {
      type: 'Date',
      fieldName: 'journal_reauth_at',
      nullable: true,
    },
    ahaConsumed: {
      type: 'boolean',
      fieldName: 'aha_consumed',
      default: false,
    },
    lastActiveAt: {
      type: 'Date',
      fieldName: 'last_active_at',
      nullable: true,
    },
    lifeMapHomeVisited: {
      type: 'boolean',
      fieldName: 'life_map_home_visited',
      default: false,
    },
    deletionState: {
      type: 'text',
      fieldName: 'deletion_state',
      default: 'active',
    },
    deletionRequestedAt: {
      type: 'Date',
      fieldName: 'deletion_requested_at',
      nullable: true,
    },
    quotaSubjectId: {
      type: 'uuid',
      fieldName: 'quota_subject_id',
      nullable: true,
    },
    notificationNextPlanAt: {
      type: 'timestamptz',
      fieldName: 'notification_next_plan_at',
      nullable: true,
      defaultRaw: 'now()',
    },
    notificationPlanVersion: {
      type: 'integer',
      fieldName: 'notification_plan_version',
      default: 0,
    },
    notificationPlanLeaseToken: {
      type: 'uuid',
      fieldName: 'notification_plan_lease_token',
      nullable: true,
    },
    notificationPlanLeaseUntil: {
      type: 'timestamptz',
      fieldName: 'notification_plan_lease_until',
      nullable: true,
    },
    notificationPlanStartedAt: {
      type: 'timestamptz',
      fieldName: 'notification_plan_started_at',
      nullable: true,
    },
    notificationPlanWakeupAt: {
      type: 'timestamptz',
      fieldName: 'notification_plan_wakeup_at',
      nullable: true,
    },
  },
});
