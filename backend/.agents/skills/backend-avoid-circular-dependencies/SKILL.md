---
name: backend-avoid-circular-dependencies
description: Use when two NestJS modules/services under backend/src/ depend on each other and Nest fails to boot with a circular dependency error ("Nest cannot create the … instance", "A circular dependency between modules", an injected dependency resolved as undefined), when you are about to reach for forwardRef(), or when a service needs to call back into a service that already calls it. Covers diagnosing the cycle's shape, the extract-a-third-module fix, the event-decoupling fix and its precondition trap, and why forwardRef is a last resort.
metadata:
  type: technique
---

# Backend — Avoid Circular Dependencies

A circular dependency is when Module A imports Module B and Module B imports
Module A (directly, or transitively through a chain). Nest builds the module
graph at boot; a cycle has no valid construction order, so it crashes:

```
Nest cannot create the PricingModule instance.
The module at index [0] of the PricingModule "imports" array is undefined.
... A circular dependency between modules ...
```

(A provider-level cycle instead injects one side as `undefined`, surfacing later
as a `Cannot read properties of undefined` when the field is first used.)

NestJS can paper over this with `forwardRef()` — but **a cycle is a design
signal, not a wiring nuisance.** It means a responsibility sits on the wrong side
of a module boundary, or two modules are coupled in a direction that should be
one-way. This is a **technique skill with a judgment gate**: the work is
diagnosing the _shape_ of the cross-call, then applying the structural fix.
`forwardRef()` is the escape hatch you almost never need.

## When to Use

- Nest crashes at boot with a circular-dependency / "module … is undefined" error.
- An injected service is `undefined` at first use even though it's provided.
- You're adding a method and the service you need to call **already calls you**.
- You typed `forwardRef(() => …)` — stop and read this first.
- Two feature modules under `src/modules/` have started importing each other.

### When NOT to use

- Only **one** module imports the other (a normal one-way dependency) — that is
  not a cycle; import it normally per `backend-module-conventions`.
- The "cycle" is purely a TypeScript `import type` for a type/interface — that is
  erased at compile time and does not create a runtime DI edge.

## Step 1 — Diagnose the shape before touching code

Find the **back-edge**: the single import that closes the loop (often only one of
the two directions is the real problem). Then classify what the _caller actually
needs from the callee_ on that edge. The fix follows from the shape:

```mermaid
flowchart TD
    cycle{What does the back-edge call NEED from the other side?}
    shared{"A shared primitive / lookup /
    narrow write both sides use?"}
    value{"A return value, OR must throw/abort
    the caller on failure, OR the failure
    must roll back the caller?"}
    notify{"Only NOTIFIES a fact already
    committed — fire-and-forget,
    no return value, no rollback?"}

    extract["Option 1 — EXTRACT to a third\nlower-level module both depend on.\nDAG restored."]
    sync["Keep it SYNCHRONOUS.\nUsually only ONE edge is truly two-way:\nextract the NARROW slice the reverse edge\nneeds into a leaf (→ Option 1). One-way DAG."]
    events["Option 2 — EVENTS.\nEmitter has no back-edge; both\nmodules drop the import of each other."]
    fwd["forwardRef — LAST RESORT.\nOnly if genuinely irreducible AND\nyou cannot restructure. Almost never."]

    cycle --> shared
    shared -->|yes| extract
    shared -->|no| value
    value -->|yes| sync
    value -->|no| notify
    notify -->|yes| events
    notify -->|no| fwd
```

## Option 1 — Extract shared logic to a third module (the default fix)

**Most cycles are two modules fighting over one shared thing on the wrong side of
a boundary.** If `A.f()` calls into `B` and `B.g()` calls into `A`, look at what
`B` actually needs from `A`: it's usually one small primitive (a lookup, a
calculation, a single narrow write), not the whole service. Pull that primitive
into a new, **dependency-free leaf module** that _both_ depend on. The graph
becomes a DAG and there is nothing left for `forwardRef` to patch.

```
Before (cycle):   PricingModule  ⇄  PromotionsModule

After (DAG):      RateModule         # leaf — owns basePrice(); imports nothing
                    ↑        ↑
            PricingModule   PromotionsModule
                    └────────→ PromotionsModule   # Pricing also uses Promotions
```

```ts
// rate/rate.module.ts — leaf, depends on nothing
@Module({ providers: [RateService], exports: [RateService] })
export class RateModule {}

// promotions/promotions.module.ts — imports RateModule, NOT PricingModule
@Module({
  imports: [RateModule],
  providers: [PromotionsService],
  exports: [PromotionsService],
})
export class PromotionsModule {}

// pricing/pricing.module.ts — imports both; no back-edge from Promotions
@Module({
  imports: [RateModule, PromotionsModule],
  providers: [PricingService],
  exports: [PricingService],
})
export class PricingModule {}
```

This is the repo-idiomatic fix. It is the same move `backend-service-responsibility`
already applies: `HashService` and `TokenService` are separate focused providers
in `src/common/security/services/` precisely so callers depend on the narrow
primitive, not a god service. **Split by reason-to-change**, then depend downward.

**Shortcut for cross-cutting primitives:** if the extracted thing is genuinely
shared infrastructure (hashing, tokens, a clock), it may belong in an existing
`@Global()` module instead of a new feature module. `SecurityModule` is `@Global()`
and exports `HashService`/`TokenService`, so any module injects them **without an
`imports:` edge at all** — no edge, no cycle. See `backend-common-conventions`.

## Option 2 — Use events for decoupled, fire-and-forget notification

When the back-edge only **notifies the other side of a fact already committed** —
no return value, the caller does not branch on the result, and a failure on the
other side must not roll the caller back — replace the direct call with a domain
event. The emitter has no module edge, so **both modules drop the import of each
other** and the cycle is structurally gone.

`@nestjs/event-emitter` is **NOT installed in this repo.** Wiring it is three
touch-points:

```ts
// 1) install:  npm install @nestjs/event-emitter   (from backend/)

// 2) app.module.ts — register ONCE at the root, or no @OnEvent handler ever fires
import { EventEmitterModule } from '@nestjs/event-emitter';
@Module({
  imports: [EventEmitterModule.forRoot(), OrdersModule, InventoryModule],
})
export class AppModule {}

// 3) emit on one side, @OnEvent on the other — neither module imports the other
@Injectable()
export class OrdersService {
  constructor(private readonly events: EventEmitter2) {}
  async place(order: PlaceOrderDto) {
    /* persist as PLACED */
    this.events.emit('order.placed', new OrderPlacedEvent(order)); // announce a committed fact
  }
}

@Injectable()
export class InventoryService {
  @OnEvent('order.placed')
  async reserve(evt: OrderPlacedEvent) {
    /* react; failure here does NOT undo the order */
  }
}
```

Put the event name constants and payload classes in a shared, behavior-free file
(e.g. `@common/events/`) so neither module imports the other to get them.

## The events trap — do NOT use events for a synchronous precondition

This is the dangerous mistake, and "we broke the last cycle with events, just do
the same here" is how it happens. **`emit()` returns a boolean (whether a listener
existed) — never the handler's return value — and the emitter does not await the
handler.** So if the caller needs _any_ of these, events are the WRONG tool:

- it uses a **return value** from the call (`const { authCode } = await pay.authorize()`),
- it must **throw / abort** the request on failure (a decline must return HTTP 402
  and create **no** order),
- the callee's failure must **roll back** the caller (no successful charge ⇒ no order).

Converting such a call into `emit('order.placed')` silently turns a hard invariant
into eventual consistency: the order is created first and charged "later/maybe",
the auth code can't come back, and a decline is swallowed. That's a correctness
regression dressed up as decoupling.

For a precondition, **keep the call synchronous** and break the cycle by
direction instead: usually only ONE edge is truly two-way. `place() → authorize()`
must stay a blocking call; the reverse `settle() → markSettled(orderId)` needs only
a _narrow write_ on the order, not the whole `OrderService`. Extract that narrow
write into a leaf (`OrderWriteService`) both sides depend on (→ Option 1). Result:
`OrderModule → PaymentModule → OrderWriteModule` (+ `OrderModule → OrderWriteModule`)
— a one-way DAG, `authorize()` still blocks and still throws 402.

**Litmus:** Does the caller use the return value, branch on success/failure, or
need the callee's failure to abort it? **Yes → not events.**

## forwardRef — last resort, almost never the answer here

`forwardRef(() => OtherModule)` / `@Inject(forwardRef(() => OtherService))` makes
Nest defer resolution so it boots. It does **not** remove the cycle — it hides the
edge from the DI graph. Costs:

- The two modules stay mutually, tightly coupled; every future cross-call adds
  another `forwardRef`.
- Fragile to construction order — a forward-referenced provider can still be
  `undefined` if read in a constructor instead of a method.
- Breaks isolated unit testing (you can't instantiate one side without the other).
- "We'll clean it up later" rarely happens; the band-aid becomes load-bearing.

There are **zero `forwardRef` usages in this repo today** — keep it that way unless
two providers are genuinely, irreducibly co-dependent **and** you have ruled out
extraction and events. Even then, prefer restructuring the module boundary.

## Rationalizations — and the reality

| Rationalization                                                      | Reality                                                                                                                                                                                        |
| -------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| "The NestJS docs literally show `forwardRef` for exactly this."      | The docs show it as an escape hatch, not an endorsement of the cyclic design. The cause is a misplaced responsibility — fix that.                                                              |
| "Just `forwardRef` both sides and ship — we'll clean it up later."   | Same edit size as extracting the leaf, but it preserves the cycle permanently. "Later" doesn't come. Deliver the structural fix; it boots just as fast.                                        |
| "It's a SEV-1 / release in 30 min — no time to refactor boundaries." | Extracting one leaf provider or dropping to events is a small, mechanical change with binary verification (`nest start` boots or it doesn't) — lower risk than a deferred-resolution landmine. |
| "We killed the last cycle with events, just do the same."            | Events fit fire-and-forget notifications only. If this edge returns a value, must throw, or must roll back the caller, events silently drop the failure path. Re-run the litmus.               |
| "A third module is over-engineering for two services."               | The third module is a dependency-free leaf holding the primitive both already share — it removes coupling, it doesn't add it.                                                                  |
| "Both services really do need each other."                           | Look at the back-edge: it almost always needs one narrow slice, not the whole service. Extract the slice; the cycle dissolves.                                                                 |
| "forwardRef is a two-line change, extraction is more files."         | Roughly the same diff, and only extraction removes the architectural defect. Two lines that entrench a cycle is the expensive option.                                                          |

## Red Flags — STOP

- You typed `forwardRef(() => …)`.
- "Just make Nest start, I don't care how."
- "Wrap both sides in forwardRef and ship" (especially under authority/time pressure).
- Replacing a call whose **return value you use** with an emitted event.
- Emitting an event whose failure **must** abort or roll back the caller.
- Adding `imports: [OtherFeatureModule]` to a module that the other already imports.

All mean: stop, diagnose the back-edge's shape, apply Option 1 or 2 — not `forwardRef`.

## Common Mistakes

| Mistake                                                                          | Fix                                                                                                       |
| -------------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------- |
| Reaching for `forwardRef` first                                                  | Diagnose shape; extract a leaf (Option 1) or use events (Option 2). `forwardRef` is last resort.          |
| Using events for an `authorize()`-style precondition                             | Keep it synchronous; break the cycle by extracting the reverse edge's narrow write into a leaf.           |
| Forgetting `EventEmitterModule.forRoot()` in `AppModule`                         | No `@OnEvent` handler fires without it — `emit()` silently no-ops.                                        |
| Assuming `@nestjs/event-emitter` is available                                    | It is **not** installed — `npm install @nestjs/event-emitter` first.                                         |
| Putting event name/payload in one feature module and importing it from the other | Re-creates the edge. Keep event constants/payloads in a behavior-free shared file (`@common/events/`).    |
| Extracting the _whole_ service into the "leaf"                                   | Extract only the shared primitive / narrow slice the back-edge needs — keep the leaf dependency-free.     |
| `forwardRef`-ing a dependency read in a **constructor**                          | Forward refs can still be `undefined` at construction — read it in a method, or better, remove the cycle. |

## Verify

After the fix, prove the cycle is gone and behavior is intact (run from `backend/`):

- `npm run start` (or `npm run build`) boots with **no** circular-dependency error.
- A `Test.createTestingModule({ imports: [AppModule] }).compile()` spec compiles
  without the cycle error — and, for a precondition you kept synchronous, asserts
  the failure path still throws (e.g. a declined card makes `place()` throw 402 and
  creates no order). See `backend-testing-conventions`.

## Cross-References

- Folder layout, module wiring, registering the new leaf module in `AppModule` →
  `backend-module-conventions`.
- "Split by reason-to-change", extracting a focused collaborator vs. a god service →
  `backend-service-responsibility`.
- The `@Global()` `SecurityModule` and shared cross-cutting providers you can inject
  without an `imports:` edge, plus the `@common/*` alias → `backend-common-conventions`.
- Bootstrapping a `TestingModule` to assert no cycle and that a kept-synchronous
  precondition still throws → `backend-testing-conventions`.
- A cross-call that crosses the HTTP contract to frontend/mobile (not in-process) →
  `api-contract-management` + the root planning flow (per backend `AGENTS.md`).
