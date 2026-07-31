---
name: backend-event-driven-architecture
description: Use when decoupling a backend producer from the side effects reacting to it under backend/src/ — "do X when Y happens" (email / notify / reserve inventory / provision a tenant / analytics / sync), fanning one action out to several reactions, making a module react to another without importing it, writing two tables/modules that must stay consistent (e.g. Order + Payment) via events, passing an EntityManager/transaction through an event, moving work off the request path into a background job, adding an SQS queue worker/@SqsJob handler when something happens, or being told "@nestjs/event-emitter for intra-service, a message broker for inter-service". Covers transport choice by DURABILITY, the dual-write/atomicity trap, the transactional outbox, EventEmitter2/@OnEvent wiring, the wired SQS queue + DLQ framework (@SqsJob handler service / JobDispatcher.dispatch(type, payload) / worker.ts), @common/events payloads, idempotency, and emit-after-commit.
metadata:
  type: technique
---

# Backend Event-Driven Architecture

Event-driven architecture decouples a **producer** (the thing that did something —
an order was placed, payroll was finalized, a user registered) from the
**reactions** to it (email, inventory, analytics, provisioning) so the producer's
module does **not import** the reacting modules. The producer announces a
_committed fact_; reactions subscribe. That is the decoupling win.

This is a **technique skill with a judgment gate.** The judgment is **which
transport** carries the event, and the gate is one question — _can this reaction
be silently lost if the process crashes one millisecond after it's announced?_
Getting that wrong turns "decoupling" into dropped work or a correctness
regression. Choosing the transport is the skill; "just emit an event" is not the
answer.

## When to Use

- A producer must trigger one or more **side effects** it shouldn't depend on
  ("when an order is placed, send a confirmation email **and** reserve inventory").
- **Fan-out**: one fact, several independent reactions that don't call each other.
- A module needs to **react to** another module's change **without importing** it.
- Moving slow / retryable work (email, push, report, sync) **off the request path**.
- You were handed the standard **"@nestjs/event-emitter for intra-service, a
  message broker for inter-service"** — read _Reframe the mandate_ below before applying it.

### When NOT to use (these are not events)

- The caller **uses the return value**, must **throw/abort** on the reaction's
  failure, or the reaction's failure must **roll back** the caller. That is a
  **synchronous precondition** — keep the direct `await` call. See the gate below
  and `backend-avoid-circular-dependencies` (the events-precondition trap).
- You only have a **one-way** dependency and no side-effect fan-out — just import
  the service normally per `backend-module-conventions`. Events add indirection
  you don't need.
- **Two writes must be atomic** — "an Order must never exist without its Payment
  row", a balance debit + a ledger entry, anything **both-or-neither**. An event
  cannot give you all-or-nothing; this is the **dual-write trap** below. Use one
  DB transaction (same store) or the transactional outbox (different stores).

## Repo reality — read before you choose a library

> **`@nestjs/event-emitter` is NOT installed in this repo.** **AWS SQS IS the wired
> durable substrate** (LocalStack on `:4566` locally, real SQS in prod). Redis/BullMQ
> was intentionally removed (`infra: replace redis with localstack sqs`) — there is
> **no `bullmq` / `bull` / `ioredis` / `redis` dependency, no `BullModule`, no
> `@Processor`, and no `src/config/bull.config.ts`.** The SQS framework lives in
> `src/common/sqs/`: the `@SqsJob({ type, tries, backoff, timeout, ... })` decorator on a
> plain handler service, `JobDispatcher.dispatch(type, payload, { delaySeconds?, lane? })`
> (dispatch by wire `type` + payload + priority **lane**), auto-discovery of handlers at
> boot via `SqsBootstrap`/`DiscoveryService`, a standalone worker (`src/worker.ts` →
> `WorkerModule`, `npm run start:worker`) that polls the **priority lanes** in a single
> loop (drain high → normal → low, one message per cycle), and DLQ + redrive
> (`maxReceiveCount=3` in `infra/localstack/init-sqs.sh`). Failed jobs land in
> `worker_failed_jobs` (admin retry at `/admin/failed-jobs`).
> **Routing is by lane, not by `@SqsJob.queue`** — every job type shares the same three
> lane queues; the `queue` field on the decorator is informational only. Queue config:
> `SQS_JOBS_HIGH_QUEUE_NAME`, `SQS_JOBS_NORMAL_QUEUE_NAME`, `SQS_JOBS_LOW_QUEUE_NAME`
> (queue NAMEs, not URLs — the URL is resolved at runtime), `SQS_JOBS_DLQ_QUEUE_NAME`,
> shared `SQS_ENDPOINT`. NORMAL is required (dispatcher default lane); HIGH/LOW optional.
> **No Kafka / RabbitMQ / NATS is installed.**

So in this repo the _durable_ substrate already exists (SQS); the _in-process_ one
(`@nestjs/event-emitter`) must be installed. Don't invert that by reflex, and don't
reach for BullMQ/Redis — they are gone.

## Reframe the mandate: the axis is DURABILITY, not "intra vs inter"

"@nestjs/event-emitter for intra-service, a broker for inter-service" is a fine
slogan but the wrong _decision variable_ here. **In-process vs. cross-process is a
consequence, not the question.** The question is: **if the reaction is lost, does
it matter?**

`EventEmitter2.emit()` is **in-process, synchronous-dispatch, fire-and-forget**:
it returns a boolean (did a listener exist) — never the handler's result — does
**not** await the handler, and **does not persist anything**. If the process
crashes or redeploys between `emit()` and the handler finishing, that work is
**gone, with no retry and no dead-letter.** That is acceptable for best-effort
reactions and unacceptable for anything that "must not be lost" — _even when the
reaction lives in the same service._ A same-service reaction that must survive a
crash belongs on the durable queue, **not** the in-process emitter. The slogan
would wrongly send it to `@OnEvent`.

## Choose the transport (the gate)

```mermaid
flowchart TD
    start{Does the producer need the reaction's
    RETURN VALUE, or must abort / roll back
    on its failure?}
    sync["SYNCHRONOUS precondition — NOT an event.
    Keep the direct await call; it throws.
    (precondition trap → backend-avoid-circular-dependencies)"]
    dur{If the reaction is LOST on a crash
    /redeploy, is that acceptable?}
    emitter["IN-PROCESS event — @nestjs/event-emitter.
    Best-effort, same process, no retry.
    (must npm install it first)"]
    scope{Does a SEPARATE service / deployable
    consume it, OR do you need replay /
    many independent consumers / an audit log?}
    queue["DURABLE QUEUE — AWS SQS + DLQ (already wired).
    @SqsJob handler + JobDispatcher. Survives crash,
    redrive retries → DLQ. A separate worker.js
    deployment on the SAME queues is your
    'inter-service' path — no producer rewrite."]
    broker["EXTERNAL BROKER (Kafka/Rabbit/NATS) —
    real infra add, NOT installed. Justify it
    (replay, log-retention, cross-org, >>1 consumer),
    flag the gap, don't install minutes before a demo."]

    start -->|yes| sync
    start -->|no| dur
    dur -->|yes, best-effort| emitter
    dur -->|no, must not be lost| scope
    scope -->|no, single app| queue
    scope -->|genuinely yes| broker
```

| Reaction characteristic                                      | Transport                                                                 |
| ------------------------------------------------------------ | ------------------------------------------------------------------------- |
| Caller needs result / must abort / must roll back            | **Synchronous call** (not an event)                                       |
| Loss-on-crash is fine (welcome email, analytics ping)        | **`@nestjs/event-emitter`** in-process (install it)                       |
| Must survive crash, retry, money/data-adjacent               | **SQS queue + DLQ** (already wired) — `@SqsJob` handler                   |
| Separate deployable consumes it                              | **SQS queue** — run `worker.js` as its own deployment on the same queues  |
| Replay, log retention, many independent consumers, cross-org | **External broker** — justify, flag, don't sneak-install                  |

**Mixed fan-out is normal and correct:** "user registered" can route the welcome
email to the in-process emitter (best-effort) **and** tenant-provisioning to a
durable queue (must-not-be-lost) in the same producer. Route **per reaction**, not
per producer.

## The precondition gate (one line, because it's the #1 mistake)

Before turning any call into an event: **does the producer use the return value,
branch on success/failure, or need the reaction's failure to abort/roll it back?
Yes → it is NOT an event; keep it synchronous.** `emit()` can't hand a value back,
isn't awaited, and swallows the failure path — converting such a call to an event
silently turns a hard invariant ("no charge ⇒ no order") into eventual
consistency. Full treatment + the cycle-breaking structural fix:
`backend-avoid-circular-dependencies`.

## Two writes that must stay consistent (the dual-write trap)

A _dual write_ is one business action that must persist **two rows that can't
disagree** — `Order` **and** `Payment`, a debit **and** a ledger entry, a record
**and** its audit row: **both-or-neither.** This is the single most common reason
people reach for events ("emit `order.created`, let `PaymentModule` write the
Payment, so the modules are decoupled") — and **events are the wrong tool for it.**
An event bus gives you decoupling; it does **not** give you atomicity. Decide this
_before_ the durability gate:

```mermaid
flowchart TD
    q{Must the two writes be BOTH-or-NEITHER?}
    same{Same database?}
    onetx["ONE DB TRANSACTION. Both writes share the same
    EntityManager/tx client; one commit, one rollback.
    Decouple modules with a DI token, NOT an event."]
    outbox["TRANSACTIONAL OUTBOX. Write row 1 + an outbox row
    in the SAME tx; a relay/worker publishes it
    at-least-once. Closes the after-commit crash window."]
    notdual["Not a dual write — run the durability gate above
    (emitter / SQS / sync)."]

    q -->|no| notdual
    q -->|yes| same
    same -->|yes| onetx
    same -->|no, 2 stores / external API| outbox
```

### Why both "event" shapes are wrong here (the two traps you named)

- **Async listener (`@OnEvent('order.created', { async: true })`) — can't roll
  back.** The producer commits the Order first, `emit()` returns without awaiting,
  the listener writes Payment on its **own** connection. If Payment throws, the
  Order is **already committed** — you cannot roll it back. You're left with an
  orphan Order, exactly the invariant you were protecting against.
- **Sync listener carrying the transaction in the payload** (`emit('order.created',
{ em })` and the handler writes Payment on that same `em`). This _does_ technically
  get one commit — but it **defeats the entire point of the event.** The listener
  now shares the producer's open transaction, runs inside its call stack, and fails
  it on error: that is a **synchronous, tightly-coupled call wearing an event
  costume.** You've kept all the coupling and added indirection. **Never put a live
  `EntityManager` / transaction / DB connection in an event payload** (it extends the
  payload rule: IDs + primitives only).
- **The residual crash window in plain "enqueue after commit".** Even doing it
  "right" — commit the Order, _then_ `jobs.dispatch('order.placed', { orderId })` — has a
  gap: the process can **die after COMMIT but before the SQS send lands**, and the job
  is lost. In-memory `emit()` has the _same_ gap, permanently. For a must-not-be-lost
  reaction tied to a write, the **outbox** removes the gap by making the "I owe an event"
  record part of the same transaction as the write.

### Same database → one transaction, decoupled with a DI token (not an event)

This is the missing worked example: keep it **synchronous and atomic**, yet
`OrderModule` still does **not import** `PaymentModule`. Invert the dependency with
a token + interface in `@common` (per `backend-avoid-circular-dependencies`), and
thread the transaction manager through as a **normal typed argument**.

```ts
// @common/events/payment-writer.ts — behavior-free contract, owned by neither module
export interface PaymentWriter {
  // receives the caller's tx manager; opens NO transaction of its own
  createForOrder(
    tx: EntityManager,
    orderId: string,
    amount: number,
  ): Promise<void>;
}
export const PAYMENT_WRITER = Symbol('PAYMENT_WRITER');

// payment.module.ts — provides the implementation behind the token, exports the token
@Module({
  providers: [{ provide: PAYMENT_WRITER, useClass: PaymentWriterService }],
  exports: [PAYMENT_WRITER],
})
export class PaymentModule {}

// order.service.ts — OrderModule injects the TOKEN, never imports PaymentModule
@Injectable()
export class OrderService {
  constructor(
    private readonly em: EntityManager,
    @Inject(PAYMENT_WRITER) private readonly payments: PaymentWriter,
  ) {}
  async place(dto: PlaceOrderDto): Promise<Order> {
    return this.em.transactional(async (tx) => {
      // ONE transaction
      const order = await tx.save(Order, { ...dto, status: 'PLACED' });
      await this.payments.createForOrder(tx, order.id, dto.amount); // SAME tx → both-or-neither
      return order; // throw anywhere ⇒ BOTH roll back
    });
  }
}
```

One commit covers both rows; any throw rolls back both; there is **no** "Order
committed, Payment missing" state to crash into. Decoupling comes from the token,
**atomicity** from the shared transaction — events do neither job here. _(MikroORM v7
is wired; `em.transactional(async (tx) => …)` is the real transaction primitive — see
`backend-database-access`.)_

### Different stores / external system → transactional outbox

When the second write **can't** share the first's transaction (a different
database, or an external payment gateway), you can't use one SQL transaction — and
"enqueue after commit" has the crash window above. The **transactional outbox**
fixes it:

1. In the **same transaction** as the Order, insert a row into an `outbox` table
   (`{ id, type: 'order.placed', payload, status: 'PENDING' }`). Now "the Order
   exists" and "an event is owed" commit **atomically** — a crash can't separate them.
2. A **relay** — a `@nestjs/schedule` poller (already installed) — reads `PENDING`
   outbox rows and publishes each to the real transport (SQS job via `JobDispatcher`
   / emitter / broker), marking it `SENT`. It retries until it succeeds.
3. Consumers are **idempotent** (the relay is at-least-once): dedup on the outbox row
   `id` (carried in the payload).

The outbox is the standard answer to "the event was on RAM and the server
restarted." Reach for it only when a single transaction is genuinely impossible —
same-DB dual writes should just use one transaction.

## Wiring A — in-process event (`@nestjs/event-emitter`), best-effort reactions

```ts
// 0) install (from backend/):  npm install @nestjs/event-emitter   ← NOT in package.json

// 1) Register ONCE at the root, or no @OnEvent ever fires and emit() silently no-ops.
//    src/app.module.ts — the feature modules below are ILLUSTRATIVE placeholders.
//    (Today AppModule imports only PromotionsModule and does NOT yet import
//    GlobalConfigModule — wire in GlobalConfigModule too if you use Wiring B's queue.)
import { EventEmitterModule } from '@nestjs/event-emitter';
@Module({
  imports: [
    EventEmitterModule.forRoot() /* your producer + reaction modules */,
  ],
})
export class AppModule {}

// 2) Behavior-free shared payload so neither feature module imports the other.
//    NEW folder src/common/events/ with its own index.ts barrel (the repo uses
//    per-folder barrels, not a root src/common/index.ts), imported via @common/events.
//    src/common/events/user-registered.event.ts  (+ re-export from src/common/events/index.ts)
export const USER_REGISTERED = 'user.registered';
export class UserRegisteredEvent {
  constructor(
    readonly userId: string,
    readonly companyId: string,
    readonly email: string,
  ) {}
}

// 3) Producer emits a COMMITTED fact — after persistence, never before.
@Injectable()
export class UsersService {
  constructor(private readonly events: EventEmitter2) {}
  async register(dto: RegisterDto): Promise<UserDto> {
    const user = await this.persist(dto); // commit FIRST
    this.events.emit(
      USER_REGISTERED,
      new UserRegisteredEvent(user.id, user.companyId, user.email),
    );
    return this.toUserDto(user); // does not await/return handler results
  }
}

// 4) Reaction subscribes — its failure must NOT propagate back to register().
@Injectable()
export class EmailListener {
  @OnEvent(USER_REGISTERED, { async: true })
  async sendWelcome(e: UserRegisteredEvent) {
    /* best-effort; log on failure, don't rethrow into producer */
  }
}
```

## Wiring B — durable reaction (SQS, already wired)

Use this when the reaction **must not be lost**. It reuses the existing SQS framework
in `src/common/sqs/` — no new infra. Throw from the handler → message is not deleted →
SQS visibility timeout → redrive retries → DLQ after `maxReceiveCount`.

```ts
// 1) The three priority lanes + DLQ already exist (infra/localstack/init-sqs.sh
//    create_queue_pair). Routing is by LANE, not per-type queue, so you do NOT
//    add a queue per job type. Env (see .env.example): SQS_JOBS_HIGH_QUEUE_NAME,
//    SQS_JOBS_NORMAL_QUEUE_NAME (required), SQS_JOBS_LOW_QUEUE_NAME, SQS_JOBS_DLQ_QUEUE_NAME.

// 2) Define the handler — a plain DI service + @SqsJob metadata. Auto-discovered at
//    boot (SqsBootstrap), so it only needs to be listed in its module's providers[].
//    It carries injected deps only — the payload arrives as the handle() argument,
//    never as instance state (NestJS idiom, like @nestjs/bull @Process).
//    REQUIRED: `timeout` > 0 — SqsBootstrap rejects a handler without it at boot
//    (an unbounded handler can outrun the SQS visibility lease). Set it to the
//    handler's worst-case seconds, below the lane VisibilityTimeout (120s).
//    `tries` MUST be ≤ infra RedrivePolicy.maxReceiveCount (SQS_MAX_RECEIVE_COUNT, 3)
//    or boot also fails.
@Injectable()
@SqsJob({
  type: 'order.placed',
  tries: 3,
  backoff: [10, 30, 60],
  timeout: 60, // REQUIRED > 0, and < lane VisibilityTimeout
})
export class ReserveInventoryJob implements SqsJobHandler {
  constructor(private readonly inventory: InventoryService) {}
  // throw → not deleted → SQS redrive retries → DLQ. Make it idempotent.
  async handle(payload: { orderId: string }): Promise<void> {
    await this.inventory.reserve(payload.orderId);
  }
}

// 3) Producer dispatches AFTER commit by wire `type` + payload (IDs/primitives only —
//    never an entity). The dispatcher routes to a priority LANE via the registry —
//    it ignores @SqsJob.queue. Default lane is `normal`; pass `high`/`low` for QoS.
@Injectable()
export class CheckoutService {
  constructor(private readonly jobs: JobDispatcher) {}
  async place(order: Order) {
    // ...persist as PLACED (commit) ...
    await this.jobs.dispatch('order.placed', { orderId: order.id });
    // raise priority: this.jobs.dispatch('order.placed', { orderId: order.id }, { lane: 'high' })
    // delay delivery:  this.jobs.dispatch('order.placed', { orderId: order.id }, { delaySeconds: 30 })
  }
}
```

The consumer is independent — `CheckoutModule` does NOT import `InventoryModule`; the
worker resolves the handler from the registry by the wire `type`. The worker process
(`npm run start:worker`) wraps each message in a fresh MikroORM `RequestContext` and
forks the EM per job.

**Inter-service with what's installed:** because the contract lives in the SQS queue,
extracting the consumer into its own deployable is just running `worker.js` in a
separate process against the **same queues** — same `{ type, payload }` wire format,
**zero producer change.** You do not need Kafka to get a separate service.

## Cross-cutting rules (apply to every event)

- **Emit/enqueue only after the producing write commits.** Announcing before
  commit lets a reaction fire for a fact that then rolls back. After-commit only.
- **Payload = IDs + primitives**, defined in a **behavior-free `@common/events`**
  file (name constant + payload class), re-exported from that folder's own
  `index.ts` barrel (create `src/common/events/index.ts` — the repo uses per-folder
  barrels, there is no root `src/common/index.ts`). Never put the event in one
  feature module and import it from another — that re-creates the coupling you're
  removing. Never ship an ORM entity as the payload (stale, leaks secrets, couples
  to persistence) — and **never a live `EntityManager` / transaction / DB
  connection** (that's the sync-listener dual-write trap: an event in costume).
- **Idempotency.** In-process `@OnEvent` has no delivery guarantee; SQS is
  **at-least-once** and _redelivers_ (visibility timeout, redrive). Either way a
  handler can run zero, one, or multiple times — make it idempotent (dedup on a
  stable id from the payload, `CREATE SCHEMA IF NOT EXISTS`, upsert, or
  check-before-insert), so a retry or duplicate doesn't double-charge /
  double-provision / double-notify. (The existing `SendNotificationJob` is the
  worked example — it skips if the notification is already non-PENDING.)
- **Tenancy still applies.** A queue worker has no HTTP request context — carry
  `companyId` in the payload and fork onto the right schema (schema-per-company),
  per `backend-database-access`. Don't assume request-scoped tenant state in a handler.
- **Handler errors don't bubble to the producer.** A best-effort `@OnEvent` must
  not rethrow into the emitter; an SQS `@SqsJob` handler _should_ throw so SQS redrive retries.

## Rationalizations — and the reality

| Rationalization                                                                                                                    | Reality                                                                                                                                                                                                                     |
| ---------------------------------------------------------------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| "The mandate says emitter for intra-service — so all same-service reactions go on `@OnEvent`."                                     | The axis is **durability**, not in/out-of-process. A same-service reaction that must survive a crash goes on the **durable queue**. Route per reaction.                                                                     |
| "`emit()` basically runs the handler, so it's effectively reliable."                                                               | `emit()` doesn't await the handler and persists nothing; a crash between emit and completion **loses the work with no retry**. Not reliable — by design.                                                                    |
| "I'll reach for BullMQ/Redis for the durable queue."                                                                              | Redis/BullMQ was **removed** from this repo. The wired durable substrate is **AWS SQS** (`@SqsJob` + `JobDispatcher` + `worker.ts`). Use it; don't re-add Redis. |
| "The standard says broker = Kafka for cross-service, so install Kafka."                                                            | Kafka/Rabbit are **not installed**; an **SQS** queue + DLQ is, and a `worker.js` on the same queues IS your cross-service path. Don't add broker infra minutes before a demo — ship on installed rails and flag the gap. |
| "Just put all three reactions on one event and ship."                                                                              | The path-of-least-resistance that drops must-not-be-lost work. Split by durability; only the loss-tolerant ones get the in-process emitter.                                                                                 |
| "Decouple it with an event like we did the last cycle."                                                                            | If the caller uses the return value / must abort / must roll back, it's a **precondition**, not an event — `emit()` silently breaks it. Re-run the gate.                                                                    |
| "I'll emit before the DB commit so the event isn't missed."                                                                        | Then a reaction fires for a fact that rolls back. **After-commit only.**                                                                                                                                                    |
| "Retries are rare, I'll skip idempotency."                                                                                         | SQS is at-least-once and redrive retries on failure (`maxReceiveCount=3`). A non-idempotent handler double-acts. Make it idempotent.                                                                                        |
| "Put the event class in the producer module; the listener can import it."                                                          | That import re-creates the coupling. Event name + payload live in `@common/events`, imported by both, owned by neither.                                                                                                     |
| "Order and Payment must be atomic, so I'll pass the `EntityManager` through the event payload and run the listener synchronously." | That's a tightly-coupled synchronous call wearing an event costume — all the coupling, zero benefit. Same DB ⇒ one transaction via a DI token; the payload never carries a tx handle.                                       |
| "I'll write Order, then `@OnEvent({ async: true })` writes Payment — decoupled and atomic."                                        | Async can't roll back: Order is already committed when the Payment handler throws ⇒ orphan Order. Both-or-neither needs one transaction (or the outbox), not an event.                                                      |
| "Emitting/enqueuing right after commit is good enough for a must-not-be-lost write."                                               | There's still a crash window between COMMIT and `emit()`/`jobs.dispatch()`; in-memory `emit()` loses it permanently. For a write that must not be lost, use the transactional outbox.                                       |

## Red Flags — STOP

- Putting a **must-not-be-lost** reaction (provisioning, inventory, payment record)
  on the **in-process** emitter.
- About to **`npm install` Kafka/RabbitMQ/NATS — or BullMQ/Redis** — when the **SQS**
  queue + DLQ framework is already wired and nothing requires a log-retention/replay broker.
- Converting a call whose **return value you use** (or whose failure must abort) into
  `emit()`.
- `emit()` / `jobs.dispatch()` **before** the producing transaction commits.
- The event payload/name lives in a feature module and the other side **imports that module**.
- A retried/at-least-once handler with **no idempotency**.
- Wiring `@OnEvent` but never adding `EventEmitterModule.forRoot()` (handlers never fire).
- A **live `EntityManager` / transaction** in an event payload (dual-write trap).
- Splitting a **both-or-neither** write (Order + Payment, debit + ledger) across an
  event instead of one transaction or the outbox.

## Common Mistakes

| Mistake                                                                   | Fix                                                                                             |
| ------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------- |
| All reactions on `@OnEvent`, including provisioning/inventory             | Route by durability — must-not-be-lost → SQS `@SqsJob`; loss-tolerant → emitter                  |
| Installing Kafka/RabbitMQ (or re-adding Redis/BullMQ) for an in-app fan-out | Use the wired SQS queue; a same-queues `worker.js` is the cross-service path                    |
| Forgetting `EventEmitterModule.forRoot()` in `AppModule`                  | No `@OnEvent` fires; `emit()` silently no-ops                                                   |
| Event class in a feature module, imported by the other side               | Move name + payload to `@common/events` (behavior-free)                                         |
| Emitting/enqueuing before commit                                          | Emit/enqueue strictly after the write commits                                                   |
| Non-idempotent handler on a retried queue                                 | Dedup on a stable payload id + idempotent write (upsert / `IF NOT EXISTS`)                      |
| Handler assumes request/tenant context                                    | Carry `companyId` in payload; fork onto the schema in the handler                               |
| Using an event for a precondition (value/abort/rollback)                  | Keep it synchronous — see `backend-avoid-circular-dependencies`                                 |
| Splitting an atomic dual write (Order + Payment) across an event          | Same DB → one transaction, decouple with a DI token; different stores → transactional outbox    |
| Passing an `EntityManager`/tx through the event payload                   | Payload is IDs + primitives; share a tx via a typed argument on a synchronous call, not the bus |
| "Enqueue after commit" treated as loss-proof for a must-not-be-lost write | Close the commit→enqueue crash window with the transactional outbox                             |

## Verify (run from `backend/`)

- `npm run build` / `npm run start` boots — and if you added `@nestjs/event-emitter`,
  it's in `package.json` and `EventEmitterModule.forRoot()` is in `AppModule`.
- A unit/e2e spec asserts the **producer still succeeds when a best-effort handler
  throws** (failure doesn't propagate), and that a **precondition you kept
  synchronous still throws/aborts** (e.g. a decline ⇒ no order). For a durable
  reaction, assert the producer **dispatches** the job (mock `JobDispatcher`) after
  commit, and that the handler is **idempotent** on a repeated delivery. See `backend-testing-conventions`.
- For an **atomic dual write**, assert that when the second write throws, the **first
  is rolled back** (no orphan Order) — both rows live or neither does. For the
  **outbox**, assert the outbox row commits **in the same transaction** as the write,
  and that the relay re-publishes a `PENDING` row after a simulated crash.

## Cross-References

- **Events vs. synchronous precondition, breaking an import cycle with events, and
  `forwardRef` as last resort → `backend-avoid-circular-dependencies`.** That skill
  owns the _cycle/boot-error_ angle and the precondition trap in depth; this skill
  owns _transport selection for decoupled side effects in general_.
- Where the producer/consumer/module files live, registering a module in `AppModule`
  → `backend-module-conventions`.
- Splitting a god reaction into focused collaborators (one reason to change) →
  `backend-service-responsibility`.
- Tenancy/schema-per-company, **one-transaction atomic dual writes**, and idempotent
  writes inside a handler → `backend-database-access`.
- The **`outbox` table** schema (columns, `status` index, migration) → `database-schema-management`.
- Adding a service/entity/enum *inside* the `src/common/outbox/` or `src/common/sqs/`
  packages (they're complex module-style `common/` packages) → `backend-common-conventions`
  (Module-style common packages) for when/how, + `backend-module-conventions` for the layout.
- Adding the SQS lane env vars (`SQS_JOBS_{HIGH,NORMAL,LOW,DLQ}_QUEUE_NAME`, `SQS_ENDPOINT`, `SQS_MAX_RECEIVE_COUNT`) and reading them in a factory → `backend-config-conventions`.
- A heavy consumer module you want to load on first job only → `backend-lazy-loading-modules`.
- If the event crosses the HTTP/transport contract to frontend/mobile or a real
  external broker topic → `api-contract-management` + the root planning flow (per backend `AGENTS.md`).
