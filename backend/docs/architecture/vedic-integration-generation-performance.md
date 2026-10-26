---
type: architecture-flow
name: vedic-integration-generation-performance
feature: Vedic integration generation performance and recovery
status: implemented
subrepos: [backend]
related:
  - ../vedic-sdk-integration.md
  - src/modules/synastry/services/synastry.service.ts
  - src/worker/jobs/handlers/synastry-reply.job.ts
  - src/common/outbox/schedules/outbox-relay.task.ts
  - src/modules/life-map/services/life-map.service.ts
  - src/modules/life-map/services/life-map-generation-lease.service.ts
  - src/modules/conversation/services/conversation-generation.service.ts
  - src/modules/vedic/services/vedic-grpc-client.service.ts
last-updated: 2026-10-26
---

# Vedic integration generation performance and recovery

## Summary

Lifelight reserves Synastry work before calling Core, generates each unscoped LifeMap topic once per user's birth chart and reuses its stored content, and batches durable Conversation text. Short database transactions and ownership checks keep remote generation outside transaction lifetimes while preserving replay, retry, and publication boundaries.

## Entry points and key files

LifeMap line numbers below were checked against the source on 2026-10-26; other anchors retain their 2026-10-18 check. Paths are relative to `backend/`.

| Layer | File and line | Symbol | Role |
|---|---|---|---|
| Synastry HTTP | [synastry.controller.ts:91](../../src/modules/synastry/controllers/synastry.controller.ts#L91) | `SynastryController.sendTurn` | Accept a turn and return the hidden HTTP 202 result. |
| Synastry reservation | [synastry.service.ts:45](../../src/modules/synastry/services/synastry.service.ts#L45) | `SynastryService.sendTurn` | Deduplicate, spend, and enqueue atomically. |
| Worker | [synastry-reply.job.ts:105](../../src/worker/jobs/handlers/synastry-reply.job.ts#L105) | `SynastryReplyJob.handle` | Claim, prepare, stream, seal or refund under an owner fence. |
| Relay | [outbox-relay.task.ts:42](../../src/common/outbox/schedules/outbox-relay.task.ts#L42) | `OutboxRelayTask.tick` | Claim rows, dispatch outside the transaction, and finalize owned rows. |
| Queue execution | [sqs-worker.service.ts:487](../../src/common/sqs/services/sqs-worker.service.ts#L487) | `SqsWorkerService.runHandler` | Create an execution signal and abort it on job timeout. |
| Busy delivery | [sqs-worker.service.ts:355](../../src/common/sqs/services/sqs-worker.service.ts#L355) | `SqsWorkerService.processOne` | Apply `JobLockBusyError.retryAfterSeconds` to message visibility. |
| LifeMap HTTP | [interpretation.controller.ts:59](../../src/modules/life-map/controllers/interpretation.controller.ts#L59) | `InterpretationController.streamInterpretation` | Stream the owner generation or replay a shared result. |
| LifeMap identity and flight | [life-map.service.ts:125](../../src/modules/life-map/services/life-map.service.ts#L125) | `LifeMapService.getOrGenerate` | Check access/cache, pin the chart, and select shared work. |
| LifeMap coordination | [life-map-generation-lease.service.ts:16](../../src/modules/life-map/services/life-map-generation-lease.service.ts#L16) | `LifeMapGenerationLeaseService.run` | Claim and renew the database lease; fence publication. |
| LifeMap publication | [life-map.service.ts:287](../../src/modules/life-map/services/life-map.service.ts#L287) | Publication callback | Lock and recheck the source chart before saving. |
| Conversation worker | [conversation-generate-reply.job.ts:38](../../src/worker/jobs/handlers/conversation-generate-reply.job.ts#L38) | `ConversationGenerateReplyJob.handle` | Forward the SQS execution signal to generation. |
| Conversation generation | [conversation-generation.service.ts:153](../../src/modules/conversation/services/conversation-generation.service.ts#L153) | `ConversationGenerationService.generate` | Claim an assistant message and consume the chat stream. |
| Conversation context | [conversation-generation.service.ts:468](../../src/modules/conversation/services/conversation-generation.service.ts#L468) | `resolveContext` | Assemble the current question with optional transit and quote context. |
| Conversation batching | [conversation-generation.service.ts:285](../../src/modules/conversation/services/conversation-generation.service.ts#L285) | `batchTextDeltas` | Flush text at 1,024 UTF-16 units or 100 ms. |
| Durable text | [conversation-generation.service.ts:692](../../src/modules/conversation/services/conversation-generation.service.ts#L692) | `appendTextDelta` | Commit answer text, renewed lease, and replay event together. |
| Conversation SSE | [conversation.controller.ts:184](../../src/modules/conversation/controllers/conversation.controller.ts#L184) | `ConversationController.streamEvents` | Read durable events independently of worker generation. |
| RPC wrapper | [vedic-grpc-client.service.ts:171](../../src/modules/vedic/services/vedic-grpc-client.service.ts#L171) | `withUnaryTimeout`, `withStreamIdleTimeout` | Bound unary and stream waits and forward cancellation. |
| SDK install | [package.json:74](../../package.json#L74), [package-lock.json:12409](../../package-lock.json#L12409) | `public-vedic-sdk@0.2.7`, `JyotishCallOptions` | Install the official published transport lifecycle implementation. |
| Schema | [Migration20261018090100.ts:3](../../src/migrations/Migration20261018090100.ts#L3), [Migration20261018090200.ts:4](../../src/migrations/Migration20261018090200.ts#L4), [Migration20261018090300.ts:3](../../src/migrations/Migration20261018090300.ts#L3) | Migration classes | Add Synastry ownership, LifeMap leases, and outbox ownership. |

## Runtime flow

### Synastry reservation, preparation, and delivery

```mermaid
sequenceDiagram
    actor Caller
    participant API as SynastryService
    participant DB as PostgreSQL
    participant Relay as OutboxRelayTask
    participant Queue as SQS
    participant Job as SynastryReplyJob
    participant Core as Core REST and gRPC
    Caller->>API: POST synastry request
    API->>DB: Short transaction: shape lock, dedupe, spend, turn, outbox
    DB-->>API: Commit pending turn
    API-->>Caller: HTTP 202 hidden turn
    Relay->>DB: Short transaction: claim pending or expired rows
    Relay->>Queue: Dispatch synastry-reply on low lane
    Relay->>DB: Finalize only owned unexpired claim
    Queue->>Job: Deliver turn ID and execution signal
    Job->>DB: Short transaction: claim fixed 150-second generation lease
    Job->>Core: Resolve identity and create compatibility
    Core-->>Job: Compatibility and persisted partner B chart ID
    Job->>DB: Owned transaction: save preparation
    Job->>Core: Best-effort timeline using returned chart ID
    Job->>Core: Stream compatibility narrative with signal
    loop Coalesced text frames
        Job->>DB: Short owned transaction: persist replay frame
    end
    Job->>DB: Owned transaction: seal answer, DONE, notification intent
    Job-->>Queue: Complete delivery
```

The reservation transaction acquires a request-shape advisory lock, reuses a nonfailed matching turn, or spends one wallet turn and records the pending turn plus outbox command. It makes no Core call. Pending turns carry an empty compatibility ID until the worker prepares them. Status polling projects card/status fields; opening uses the full reveal path.

The worker has a 120-second job timeout and a **fixed 150-second generation lease**, without periodic renewal. A duplicate delivery encountering a live lease throws `JobLockBusyError` with `retryAfterSeconds = ceil(remaining lease milliseconds / 1000) + 1`. The SQS worker keeps the delivery and changes visibility to that delay, bounded to the SQS range. The retry delay is based on the remaining lease; it is not always 150 seconds.

Preparation, narrative RPCs, and notification dispatch happen outside transactions. Each mutation locks the turn and requires pending status, the exact random generation owner, an unexpired lease, and a nonaborted signal. Failure atomically refunds, writes the error frame, clears ownership, and records a failure outbox command. Success atomically saves the sealed answer, DONE frame, and notification intent. Cleanup can clear only the current worker's token.

The relay claims up to 100 rows in a short transaction, including expired `SENDING` rows and historical `SENDING` rows with no expiry. Its lease is 120 seconds. It dispatches in groups of 10, renews only its own unexpired claim before dispatch, and finalizes using status, owner, and expiry predicates. SQS publication is **at least once**: a successful send followed by a crash before `SENT` persistence causes redelivery. Generation ownership fences duplicate local writes; it does not provide upstream idempotency.

### LifeMap shared generation

```mermaid
sequenceDiagram
    actor Caller
    participant Map as LifeMapService
    participant Identity as CustomerChartResolverService
    participant Lease as LifeMapGenerationLeaseService
    participant DB as PostgreSQL
    participant Core as VedicGrpcClient
    Caller->>Map: Get or stream interpretation
    Map->>DB: Access, entitlement, and cache lookup
    Map->>Identity: Pin customer ID and chart ID on cache miss
    Map->>Map: Hash cache identity plus pinned chart ID
    Map->>Lease: Join local promise or request database lease
    Lease->>DB: Atomic insert or expired-lease takeover
    Lease->>DB: Recheck cache after claim
    Lease->>Core: DeepDive with pinned chart and lease signal
    Note over Lease,Core: No transaction during generation, renew 120-second lease every 40 seconds
    Core-->>Map: Text and completed answer
    Lease->>DB: Short transaction: lock lease, check owner and expiry
    Map->>DB: Read-lock BirthData, recheck chart, persist interpretation
    Lease->>DB: Delete only own lease
    Map-->>Caller: Completed interpretation or follower replay
```

Every request passes its own access and entitlement checks before it joins work. A valid cache hit returns immediately. After a miss, `getOrGenerate` pins the chart once and hashes the full cache identity plus `chartId`. A chart change therefore selects a different local flight and database lease. Same-process followers share one promise; an SSE follower receives the completed content through its own callback.

All six unscoped topics (`summary`, `health`, `career`, `finance`, `love`, and `spiritual`, requested without scope/date) use `userId + domain + all_time` for cache reads and both generation locks. The first request selects the engine mode and content language and snapshots the user's style/effective length. Every new LifeMap deep-dive, including AHA generation, uses the fixed `beginner-friendly` persona. The REST/SSE `personaId` input remains required and validated for client compatibility, but does not select the generation voice. Later Western/Vedic, language, voice, style, or length changes return the stored topic and its original metadata, including valid content generated with an older persona. There is no calendar expiry. Concurrent requests with different settings share the same generation; a later service instance reuses the persisted row. The mobile shell retains every topic's BLoC on a mode/language-only change, including topic switches and Home/Chart navigation. Scoped day/week/month/year requests retain their date and preference-specific identities with `beginner-friendly` as the persona axis.

Access checks run before cache access: Journal users remain blocked, and Free users can read only summary and their selected interest. A genuine first Free generation still uses brief length metadata. Previously generated valid content is reused after downgrade if the domain remains accessible. A blank row is not a valid cached result: repair retains its stored mode, language, style, and length metadata, with a request fallback for legacy missing language, and regenerates with `beginner-friendly`; style and length are not SDK request parameters. The repair updates the same row's content while preserving its unique cache key, including any legacy persona metadata, so it cannot collide with another historical voice variant. Newly inserted rows record `beginner-friendly`.

Existing topic variants are selected with deterministic newest-first ordering (`scopeDate`, `generatedAt`, then `id` descending), so no history rewrite or schema migration is needed. Birth-chart updates still invalidate derived readings, and the mobile shell reloads after birth-input changes or a Journal-to-Life-Map access upgrade. This unscoped reuse policy implements the latest product instruction; older SRS statements about immediate preference changes apply differently to these retained topics and are not rewritten here.

The database lease uses an atomic conditional `INSERT ... ON CONFLICT ... RETURNING` to claim a new key or replace an expired owner. A replica that loses the claim polls the interpretation cache every 250 ms and can claim after expiry. The owner rechecks the cache, starts generation outside a transaction, and renews its **120-second lease every 40 seconds**. Renewal failure or ownership loss aborts the provider signal.

Publication uses a short transaction: lock the lease, check owner and expiry, then read-lock the current owned `BirthData` row and compare its chart with the pinned chart. A mismatch rejects with `AI-001`/503 before publication. This serializes publication with chart updates; a reading published before a chart switch is subsequently invalidated. A stale owner cannot delete a successor's lease. Existing interpretation storage and cache identity columns remain unchanged.

## Logic and branches

### LifeMap cache-miss decisions

```mermaid
flowchart TD
    Start([Authorized request]) --> Cache{Valid cached result?}
    Cache -->|yes| Return[Return cached result]
    Cache -->|no| Pin[Pin chart and hash cache identity]
    Pin --> Local{Local promise exists?}
    Local -->|yes| Join[Await result and replay to follower]
    Local -->|no| Claim{Acquire database lease?}
    Claim -->|no| Poll[Poll cache or retry expired lease]
    Poll --> Claim
    Claim -->|yes| Recheck{Cache now populated?}
    Recheck -->|yes| Return
    Recheck -->|no| Generate[Generate and renew lease outside transaction]
    Generate --> Publish{Owner, expiry, and pinned chart still valid?}
    Publish -->|yes| Save[Publish in short transaction]
    Publish -->|no| Reject[Reject without publication]
```

### Conversation batching and durable output

`ConversationGenerateReplyJob` has a 110-second timeout and delegates ownership to the assistant message's conditional claim. It does not use the SQS unique-job transaction wrapper. `generate(id, signal)` forwards the execution signal to `VedicGrpcClient.chat`.

`resolveContext` builds `ChatRequest.message` from the current question, preceded by the conversation's transit context and the current message's quoted passage when present. Automatic journal and life-event memory is disabled on both first turns and follow-ups: generation does not query those records, even when `journalAiOptin` is true. The account preference remains stored. Core owns prior turns through its engine session, so an existing session can retain context sent before this change.

```mermaid
flowchart TD
    Read[Read provider event] --> Kind{Event kind?}
    Kind -->|reasoning| Ignore[Discard reasoning metadata]
    Ignore --> Read
    Kind -->|text| Buffer[Accumulate answer text]
    Buffer --> Due{1024 UTF-16 units or 100 ms reached?}
    Due -->|no| Read
    Due -->|yes| Write[Owned transaction: answer, lease, replay event]
    Write --> Owned{Current generating attempt?}
    Owned -->|yes| Read
    Owned -->|no| Close[Close provider iterator]
    Kind -->|done or error| Tail[Flush buffered tail first]
    Tail --> Finish[Complete or finalize failure under attempt fence]
```

The size threshold is **1,024 UTF-16 code units**, preserving surrogate pairs at chunk boundaries before encrypted UTF-8 persistence. The timer flushes during provider pauses; an elapsed-time check also handles a continuously ready stream. A short final batch is flushed before DONE, an error event, thrown provider failure, or truncated stream failure. Reasoning deltas are ignored and never persisted.

Each `appendTextDelta` transaction checks generating status and attempt ownership, appends answer text, renews the two-minute message lease, and writes the replay event atomically. Ownership loss closes the source iterator. Failure finalization cannot refund or fail an attempt already requeued by reconciliation. Abort prevents further durable writes and refunds, leaving lease reconciliation to recover interrupted work. The Conversation SSE reader has its own cancellation signal: closing that reader does not cancel durable worker generation.

## Transport cancellation and deadlines

[`package.json`](../../package.json) pins **`public-vedic-sdk@0.2.7`**, with the official npm tarball and integrity recorded in [`package-lock.json`](../../package-lock.json). The published SDK provides per-call `JyotishCallOptions.signal` and `deadline`, cancels the native RPC on abort or iterator teardown, and consumes the bounded Node readable stream rather than an unbounded flowing-event queue. It retains transport errors that arrive before the first iterator read. Cancellation affects one RPC and keeps the shared channel available.

The official SDK source is `ssh://git@gitlab.kaopiz.com:7999/ksopr/public-vedic-sdk.git` on `main`. Lifelight consumes the published `public-vedic-sdk@0.2.7` npm release directly. The transitional `0.2.4` patch, `patch-package` dependency, and its `postinstall` hook are removed; deployment uses the pinned dependency without an SDK patch step.

`VedicGrpcClient.withUnaryTimeout` uses the earlier of the configured deadline and an explicit caller deadline. It forwards both the native deadline and a linked abort signal; native gRPC deadline errors map to `VedicGrpcTimeoutError`. The configuration fallback for `VEDIC_GRPC_UNARY_TIMEOUT_MS` is 30,000 ms; `.env.example` explicitly suggests 10,000 ms. `withStreamIdleTimeout` bounds each pending `next()` wait with `VEDIC_GRPC_STREAM_IDLE_TIMEOUT_MS` (120,000 ms by default). It forwards a caller's absolute deadline when supplied and cancels/closes the iterator on timeout, abort, early return, or throw. The idle timeout is not a fixed total generation deadline.

The SQS worker creates an `AbortController` per handler execution. Its timeout aborts the signal before surfacing `JobTimeoutError`. Synastry and Conversation adapters forward this signal to generation and gRPC calls and check it before durable mutations. LifeMap uses the lease-owned signal for its shared provider call. REST preparation currently uses the REST client's configured fetch timeout rather than the SQS execution signal; worker ownership and abort checks prevent late preparation from publishing after execution has ended.

## Data and state

The migrations are additive: nullable Synastry generation-owner/expiry columns and a nonunique request-shape index; a new LifeMap coordination table; nullable outbox relay-owner/expiry columns and a status/lease index. They do not rewrite existing interpretation content. The Synastry and outbox migrations run outside a transaction for concurrent index creation.

```mermaid
erDiagram
    LIFE_MAP_GENERATION_LEASES {
        varchar64 key PK
        uuid owner
        timestamptz lease_until
    }
```

The lease table contains only coordination metadata: a SHA-256 key, random owner token, and expiry. It stores no source identity or generated content. Account-deletion disposition retains it as nontargetable metadata. Normal completion deletes an owned row; a future request can reuse an expired key. There is **no global expired-lease sweep**, so abandoned keys can remain until reused or explicitly maintained.

```mermaid
stateDiagram-v2
    [*] --> PENDING: atomic reservation and outbox
    PENDING --> PENDING: expired ownership reclaimed
    PENDING --> ANSWERED_SEALED: owned answer and DONE commit
    PENDING --> FAILED: owned failure and refund commit
    ANSWERED_SEALED --> ANSWERED_OPENED: authorized reveal
    ANSWERED_OPENED --> [*]
    FAILED --> [*]
```

## Rollout and recovery limits

Roll out in this order: **migrations → workers/relay → API**. The worker must understand empty compatibility sentinels before the API starts creating them. Old API replicas do not acquire the new request-shape lock; avoid overlapping old and new reservation behavior if deduplication across the rollout is required. Install dependencies from the updated lockfile before starting either API or workers so both use SDK `0.2.7`.

Core creation has no upstream idempotency key. If Core accepts `createCompatibility` and the worker crashes before persisting its returned ID, a retry can create another remote compatibility record. Core's returned `partnerBChartId` is reused for the timeline, avoiding a second chart creation. The timeline remains best effort: a crash after compatibility persistence and before timeline persistence leaves a gap, because retry skips preparation once `compatibilityId` is saved. Neither local ownership fencing nor the outbox removes these remote crash windows.

LifeMap's renewable lease and Synastry's fixed lease are different recovery mechanisms. A crashed LifeMap owner becomes replaceable on expiry; a new request triggers recovery. No background sweep generates missing LifeMap results. The outbox can also publish twice after a remote-send/local-commit crash. Consumers must continue using their durable claim and mutation fences.

## Verification evidence

Conversation memory removal was checked on 2026-10-22: the opted-in first-turn and follow-up regressions failed with journal/life-event content in the outbound message before the change, then passed after automatic memory assembly was removed. The focused Conversation suite passed 144 tests across eight suites, with one test skipped. Generation-service coverage was 92.93% statements, 80.21% branches, 96.77% functions, and 95.78% lines.

The six-topic retention regression was checked on 2026-10-22: 107 focused LifeMap/service-lease/controller tests passed. Coverage includes permanent reuse across settings and a fresh service instance for each domain, concurrent mixed mode/language requests, user/domain/scoped isolation, old lease-time and conflict winners, Free first-generation capping versus cached reuse, and blank-row repair under original metadata. The backend build passed on the widened implementation. The six-domain HTTP REST/SSE persistence regression is authored but not executed on this final state: its earlier launch stopped before assertions on missing local `QUOTA_ALIAS_HMAC_SECRET` configuration. Full backend coverage also stopped on that configuration and reported an unrelated Apple purchase fixture as expired. Commands and logs are recorded in the root `.ui-workspace/life-map-topic-cache/reports/backend-verification-20261022.md`.

Mobile's eight focused Home cases passed (all six topics, access upgrade, and birth rectification); eight deep-dive BLoC cases passed, and static analysis found no issues. The earlier broader Home screen suite passed 41 cases and retained one unrelated Life Cycles request-count failure. Device execution requires iPhone Developer Mode/trust and remains unverified. Inspected Vietnamese/Vedic captures show retained summary and career content; commands and capture limitations are recorded in the root `.ui-workspace/life-map-topic-cache/reports/mobile-verification-20261022-1556.md`.

Verification recorded on 2026-10-18 used local unit tests and disposable PostgreSQL databases, without production endpoints or live LLM calls.

| Scope | Recorded result |
|---|---|
| LifeMap and Conversation focused coverage | 218 passed, 4 skipped; 13 suites passed, 2 skipped. Changed-service coverage: 93.42% statements, 83.16% branches, 95.38% functions, 94.99% lines. |
| Lease disposition and related focused checks | 116 passed; 3 opt-in PostgreSQL tests skipped; 8 suites passed, 1 skipped. |
| Synastry and outbox unit suites | 205 tests passed across 15 suites. |
| Synastry and outbox PostgreSQL checks | 15 passed, including reservation concurrency/rollback, worker takeover, abort/retry, relay recovery, and migration preservation. |
| Synastry PostgreSQL e2e harness | 10 of 13 passed. Remaining fixture/behavior cases concern profile mode filtering and two Pro fixtures without required subscription lineage/paid entitlement funding. |
| LifeMap PostgreSQL checks | Verified four independent replicas electing one provider, no idle transaction during held generation, expired-lease takeover, stale-owner fencing, publication rollback/retry, migration up/down, and preservation of an existing sentinel row. |
| SDK `0.2.5` consumer checks | Five wrapper, cancellation, and benchmark suites: 48 tests passed. Logs: `/tmp/lifelight-sdk-025-consumer.log`, `/tmp/lifelight-sdk-025-upcoming-scripts-green.log`. |
| Published SDK artifact | All 19 `dist`/`proto` files matched official source commit `6b3f776` byte-for-byte; six native loopback cases passed. |
| Clean production install | `npm ci --omit=dev` installed 526 packages without SDK patch tooling; installed `0.2.5` helper, client, and declarations matched the official artifact. Delayed-read status 16 and 4 probes passed. Log: `/tmp/lifelight-sdk-025-clean-install.log`. |
| Final backend build | Passed. Log: `/tmp/lifelight-sdk-025-build.log`. |
| Final backend full coverage | 173 suites passed, 1 failed, 7 skipped; 2,200 tests passed, 1 failed, 67 skipped. The remaining failure is the existing Apple purchase fixture returning `expired` as time advances (`apple.adapter.spec.ts:311`). Coverage: 90.12% statements, 80.65% branches, 90.73% functions, 90.79% lines. |

The final full-suite result is not all green. Its captured log is `/tmp/lifelight-sdk-025-final-coverage.log` on the verification machine. Focused regressions also cover chart A/B invalidation during an in-flight generation, exact text reconstruction and surrogate pairs, timer/error-tail flushing, aborted execution, and ownership loss. Build, production TypeScript checking, and whitespace checks passed. Targeted lint retains one pre-existing `restrict-template-expressions` finding at `user-${index}` in `upcoming-performance-client.spec.ts`, alongside the previously noted unchanged Synastry source findings; the added SDK tests have no lint findings. Disposable test databases were removed after use.

The Lifelight root CodeGraph index was healthy when tracing these flows. Its callers/callees establish the LifeMap entry points and `generateDeepDive` → `VedicGrpcClient.deepDive` path; exact configuration, SDK dependency, transactions, and line anchors were confirmed against source.
