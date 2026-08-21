---
status: active
---

# Vedic-partner module architecture for `backend/`

## Context

`lifelight/backend` is a **partner client** of `core-vedic/backend` (the "main
backend" that computes Vedic astrology charts/interpretations and runs the
LLM chat engine) — the same *role* `tmp/backend_demo` plays as core-vedic's
own reference/demo app. `core-vedic/backend` source is not published to
lifelight developers; the only access points are:

- gRPC `InterpretationChatService`, wrapped by the `public-vedic-sdk` package
  (already a dependency — see `backend/docs/vedic-sdk-integration.md`).
- REST `/api/v1/partner/*` (plain `fetch`, not covered by the SDK — see
  `backend/docs/vedic-partner-rest-api.md`).

Both are documented but **not yet wired into any module** — `backend/src/modules/`
currently has `admin`, `auth`, `health`, `notifications`, `payment`, `storage`,
`users` only. None of the lifelight-specific product features that need
core-vedic exist yet.

This doc designs the module architecture that lets `backend/` grow those
features — it does **not** design each feature's full business logic
(that follows per-feature, via `writing-plans`, once this architecture is
approved).

### Source of truth for scope

`docs/lifelight-documentation/srs/04-features/00-priority-matrix.md` — 8 MVP
features, Wave 1 (P0): F01 Auth (exists), F02 Onboarding, F03 Rectification,
F04 Journal & PIN, F06 Ask (the priest chat), F08 Subscription (exists as
`payment`). Wave 2: F05 Life map, F10 Home/Transit news. Phase 2 (deferred,
out of scope here): F07 Family, F09 Alerts.

Confirmed from SRS: **no guest mode** (F01) — every request carries a real
user JWT, so identity resolution needs only one branch (authenticated user),
unlike `backend_demo`'s profile/hand-typed/guest three-way split.

## Architecture overview

```
lifelight/backend                                    core-vedic/backend
┌───────────────────────────────────────────┐        ┌──────────────────────┐
│ Foundation (shared)                        │        │                      │
│  modules/vedic/     — gRPC + REST client   │──gRPC──▶ InterpretationChat   │
│  modules/identity/  — customer/chart cache │──REST──▶ /partner/*          │
│                                             │        └──────────────────────┘
│ Feature modules — Wave 1                   │
│  modules/onboarding/     (F02)             │
│  modules/rectification/  (F03)             │
│  modules/journal/        (F04)             │
│  modules/ask/            (F06)             │
│                                             │
│ Feature modules — Wave 2                   │
│  modules/life-map/  (F05)                  │
│  modules/home/      (F10)                  │
│                                             │
│ Reused as-is, no changes needed here:      │
│  SecurityModule (JWT) · QuotaModule (@Global) │
│  PaymentModule.ENTITLEMENT_READER · NotificationsModule │
│  common/sqs (JobDispatcher/@SqsJob) · users (User entity) │
└───────────────────────────────────────────┘
```

### Module organization — decision

One NestJS module per SRS feature (F02/F03/F04/F06/F05/F10), plus two shared
foundation modules (`vedic`, `identity`). Matches how `backend/` already
organizes itself (`auth`, `payment`, `users`, `notifications` are each a
product concern, not a technical layer) and keeps PM/QA traceability directly
against SRS feature codes.

Rejected alternatives:
- **One consolidated `vedic-features` module** — violates single-responsibility
  (`backend-service-responsibility`): Journal changing has no reason to
  couple to Ask changing.
- **Mirror `backend_demo`'s module names** (`chat`, `calendar`, `identity`,
  `history`, `profiles`) — optimizes for resemblance to the reference demo
  instead of the real product SRS; misleading since Ask ≠ realtime chat and
  Journal ≠ interpretation history.

## Foundation: `modules/vedic/`

- `VedicGrpcClient` (wraps `JyotishClient` from `public-vedic-sdk`) and
  `VedicRestClient` (plain `fetch`) — per the skeleton already sketched in
  `backend/docs/vedic-sdk-integration.md` §4.
- Config via the project's 3-touch-point rule (`config.validation.ts`,
  `app.config.ts`, `.env.example`): `GRPC_TARGET_HOST`, `GRPC_TARGET_PORT`,
  `GRPC_USE_TLS`, `PARTNER_API_KEY`, `REST_TARGET_BASE_URL` — none of these
  exist yet in `backend/.env.example`.
- **`@Global()`**: 5 of 6 feature modules (all but `journal`) need this
  client; no module it could depend on in return, so zero cycle risk — same
  justification as `SecurityModule`/`QuotaModule` already being `@Global`.
- **Stream error handling**: streaming RPCs (`chat`, `rectifyBirthTime`,
  `deepDive`) are consumed **server-side** here (inside a job or a service),
  never passed straight through to a browser via SSE like `backend_demo`
  does. So `VedicGrpcClient` lets `JyotishError` **throw** out of the
  `for await…of` loop — callers wrap in `try/catch` — rather than the
  "yield a synthetic error event" pattern, which only makes sense for an
  SSE pass-through consumer.

## Foundation: `modules/identity/`

- Owns entity **`BirthData`** (1:1 with `User`): `birthDate`, `birthTime?`,
  `birthCity`, `timezone`, `timeVerified`, `customerId?`, `chartId?`.
  Placed in `identity` rather than `onboarding` because both `onboarding`
  (creates it) and `rectification` (updates `birthTime`) need to write to
  it — putting it in `onboarding` would force `rectification` to depend
  back on it, violating the leaf-module pattern from
  `backend-avoid-circular-dependencies`. `identity` has no outgoing
  dependency on either feature module, so it stays a leaf both can import.
- `CustomerChartResolverService`:
  - `bootstrap(userId, birth)` — first-time customer+chart creation via
    `VedicRestClient` (called from `onboarding`).
  - `getOrHeal(userId)` — returns `{customerId, chartId}`, healing a stale
    cached id (same fail-safe pattern as `backend_demo`: verify existence
    via `customerExists` before trusting a cached id, recreate if gone).
  - `updateBirthTime(userId, newTime)` — called from `rectification` on
    apply/swap; re-creates the chart via `VedicRestClient.createChart` and
    stores the new `chartId`.

**Open item, not blocking this design**: `backend/src/modules/users/entities/user.entity.ts`
currently has no `gender`, `sexualOrientation`, `accessMode`,
`onboardingCompleted`, `preferredInterpretationStyle`/`preferredInterpretationLength`
columns. These are needed once `onboarding` is implemented (migration) —
flagged here so it's not a surprise at planning time.

## Feature modules — Wave 1

| Module | Depends on | Notes |
|---|---|---|
| `onboarding` (F02) | `identity`, `users` | One transaction: write `User` prefs + `BirthData`, bootstrap customer/chart via `identity`. Birth data is immutable after — enforced in the service, rejected with `AUTH-003`. |
| `rectification` (F03) | `identity`, `vedic`, `common/quota` (re-rect monthly quota) | Q&A is **turn-based request/response** (server receives one answer at a time and calls the engine again) — not a token-stream to the UI. Matches the SRS's "3 to 14 questions" framing, not a realtime conversation. Apply/swap → `identity.updateBirthTime()`. |
| `journal` (F04) | `users` (PIN hash) — **no** `vedic` dependency | Most self-contained module: CRUD entry + PIN-lock session (3 wrong attempts → 3h lock, `AUTH-004`). "AI reads journal" opt-in is just a permission flag that `ask` reads as context — it does not itself call `vedic`. |
| `ask` (F06) | `identity`, `vedic`, `common/quota` (daily Free 1 / Pro 3 / Lifetime 10), `common/sqs`, `notifications` | **Async, not SSE** — see data flow below. This is the biggest structural departure from `backend_demo`. |

Wave 2 (`life-map`, `home`) keep the same `identity` + `vedic` dependency
shape; their internals get designed when their wave starts — not detailed
here so as not to over-specify ahead of need.

## Data flow — Ask (F06), the pattern most different from `backend_demo`

```
1. POST /ask/turns
   AskController → QuotaService.check(userId, 'ask-daily')
   → IdentityService.getOrHeal(userId)
   → persist AskTurn{status: pending}
   → JobDispatcher.dispatch('ask-reply', {turnId, customerId})
   → 202 Accepted (UI shows "waiting")

2. Worker process (worker.ts)
   @SqsJob('ask-reply') AskReplyJob
   → VedicGrpcClient.chat(...) (stream; throws JyotishError on failure)
   → accumulate full text → persist AskTurn{status: sealed, reply}
   → on failure after quota was already spent: refund quota
     (QuotaService.refund) + surface AI-001, per the error catalog
   → NotificationService.notify(userId, 'ask-answered')  // bell, N-ASK-05/06

3. GET /ask/letters, PATCH /ask/letters/:id/open
   → reads sealed AskTurn rows, marks opened
```

## Data flow — Onboarding bootstrap (F02)

```
POST /onboarding/complete
  → transaction:
      write User{gender, sexualOrientation, preferredInterpretationStyle/Length, ...}
      write BirthData{birthDate, birthTime?, birthCity, timezone, timeVerified}
      IdentityService.bootstrap(userId, birth)
        → VedicRestClient.findOrCreateCustomer(...) → customerId
        → VedicRestClient.createChart(...) → chartId
        → cache both on BirthData
      set User.accessMode = timeVerified ? 'life_map' : 'journal'
```

## Error handling — maps onto the *existing* lifelight error catalog

No new error catalog needed; map onto `docs/lifelight-documentation/srs/08-error-catalog.md`:

| Error source | Code |
|---|---|
| `JyotishError` (transport/engine failure) from a streaming RPC | `SRV-001` (rectification/life-map) or `AI-001` + quota refund (Ask) |
| Vedic REST 429 (core-vedic's own `QUOTA-001`) | Not surfaced to the user — lifelight enforces its own quota via `QuotaModule` before ever calling core-vedic; a 429 here is an operational log/alert, and only degrades to `SRV-001` if it somehow reaches a user-facing call |
| Stale cached `customerId`/`chartId` (wiped on core-vedic's side) | `IdentityService` self-heals (recreates), never surfaced as an error — same as `backend_demo` |
| SQS job failure | `JOB-001`, retried via the existing 3-lane + DLQ setup |

## Testing

- `vedic` clients: unit tests mock `JyotishClient`/`fetch` — no real
  core-vedic calls in CI.
- `identity`: unit tests for cache-hit and cache-heal branches.
- `ask`'s job handler: tested like other `@SqsJob` handlers in the repo
  (`send-notification.job.ts` is the existing model).
- Each module: `*.e2e-spec.ts`, per the repo's existing convention.

## Assumptions to confirm before/while planning

1. `User` entity needs new columns for onboarding (gender, sexualOrientation,
   accessMode, onboardingCompleted, preferredInterpretationStyle/Length) —
   a migration, not covered by this architecture doc.
2. Rectification's Q&A is turn-based request/response against the engine,
   not a token-stream to the UI — inferred from the SRS's question-count
   framing, not explicitly stated as an API shape anywhere yet.
3. `vedic` module is `@Global()` — revisit if a future module's tests need
   to avoid pulling it in.

## Next steps

1. Confirm this architecture (this doc).
2. Check `docs/lifelight-documentation/srs/`/`design/` coverage for any
   gaps (see review note below).
3. Hand off Wave 1 (`vedic`, `identity`, `onboarding`, `rectification`,
   `journal`, `ask`) to `writing-plans` for an implementation plan,
   sequenced by wave.
</content>
