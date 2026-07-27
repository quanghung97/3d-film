---
name: backend-provider-scope
description: Use when a NestJS service under backend/src/ must be shared across modules, when the app fails to boot with "Nest can't resolve dependencies of X (?)", or when a stateful service (in-memory cache, counter, Map, pool, memoized table) acts as if writes vanish, values reset, or a runtime flag flip isn't seen elsewhere. Covers default singleton scope, the duplicate-providers trap, sharing via export/import or @Global, configure-once dynamic modules, and contagious REQUEST scope.
metadata:
  type: reference
---

# Backend Provider Scope

NestJS providers are **singletons by default**: a provider declared once is
instantiated once and the _same instance_ is shared everywhere it is injected.
That sharing only happens through the **module graph** — the owning module
`exports` the service and consumers `import` the owning module. Re-declaring the
same service in another module's `providers[]` registers a **second, separate
instance**, with its own private state.

This is a correctness rule, not a style preference: a duplicated stateful
provider compiles, lints, and boots clean, then silently splits its in-memory
state across instances. The symptom appears far from the cause.

## When to Use

- A service in one module needs to be injected by another module
- App fails to boot with `Nest can't resolve dependencies of <X> (?). Please make sure that the argument <Y> at index [N] is available in the <Module> context`
- A stateful service misbehaves with **no error**: writes don't show on reads, a
  cached/memoized value loads twice, a counter resets, a runtime flag flip isn't
  seen by other modules
- You're about to copy a service into a module's `providers[]` to "make it injectable"
- Wiring a dynamic module (`forRoot()` / `register()`) used by several modules

## The Core Rule

**Declare a provider in exactly ONE module. Share it by export + import.**

`providers[]` _registers and creates_ an instance in that module's injector.
`exports[]` _makes the already-created instance visible_ to importers.
`imports[]` _pulls in_ the exporting module and its exported instance.

So `imports`/`exports` share **one** instance; a second `providers[]` entry mints
**another** one. Visibility (`exports` / `@Global`) is independent of lifetime
(`scope`) — see the scope caveat below.

## The Trap (before → after)

```ts
// ❌ BEFORE — EmailDispatcherService listed in two modules' providers[].
// Boots fine. Each module gets its OWN instance with its own state.
@Module({ providers: [EmailDispatcherService] /* ... */ })
export class NotificationsModule {}

@Module({ providers: [UsersService, EmailDispatcherService] }) // second instance!
export class UsersModule {}
```

```ts
// ✅ AFTER — declared once, exported, imported. One shared instance.
@Module({
  providers: [EmailDispatcherService],
  exports: [EmailDispatcherService], // expose the one instance
})
export class NotificationsModule {}

@Module({
  imports: [NotificationsModule], // import, do NOT re-provide
  controllers: [UsersController],
  providers: [UsersService], // only what UsersModule OWNS
})
export class UsersModule {}
```

Resolution error `…(?)`? The fix is **`exports` on the owner + `imports` on the
consumer** — _never_ adding the service to the consumer's `providers[]`. That
"fix" stops the error by creating a duplicate instance, turning a loud boot error
into a silent state bug.

## How To Share One Instance (pick by reach)

| Reach                   | Wiring                                                                                                | Repo example                                                                   |
| ----------------------- | ----------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------ |
| One / a few consumers   | Owner lists service in `providers` **and** `exports`; each consumer `imports` the owner               | `backend-module-conventions` module wiring                                     |
| App-wide cross-cutting  | Owner is `@Global()`, provides + exports once; consumers inject directly                              | `SecurityModule` exports `HashService`/`TokenService` (`src/common/security/`) |
| Configured-once dynamic | `forRoot(opts)` called **exactly once** (in `AppModule`), module `@Global()` or imported where needed | `GlobalConfigModule` provides+exports `APP_CONFIG` once (`src/config/`)        |

**Dynamic-module trap:** calling `SomeModule.forRoot()` / `.register()` in _each_
consumer's `imports[]` re-runs the factory per call → one instance per registration.
Configure it **once** at the root and share via `@Global`/export, exactly like
`ConfigModule.forRoot()`.

## Injection Scope Caveat — visibility ≠ lifetime

`@Global()` and `exports` control **where a provider is visible**. The number of
instances is controlled **only** by `scope`:

| Scope                     | Instances                                            |
| ------------------------- | ---------------------------------------------------- |
| `Scope.DEFAULT` (default) | One per application — the singleton you usually want |
| `Scope.REQUEST`           | A fresh instance **per HTTP request**                |
| `Scope.TRANSIENT`         | A fresh instance **per injection site**              |

`Scope.REQUEST`/`TRANSIENT` is **contagious**: every service and controller that
injects a request-scoped provider is itself promoted to request scope, fragmenting
the object graph. A `@Global()`-exported service that is _also_ `scope: REQUEST` is
**not** a process-wide singleton — its global counter/cache will reset every
request. Keep state-holding services at default scope; pass per-request data
(tenant, user) as **method arguments** instead of promoting the service's scope.

## Rationalizations — and the reality

| Rationalization                                                             | Reality                                                                                                                                                        |
| --------------------------------------------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| "Just add it to this module's `providers[]` to silence the `(?)` error"     | That mints a second instance. Fix is `exports` on the owner + `imports` on the consumer.                                                                       |
| "Quickest path that builds / clean up the wiring next sprint"               | Export+import is the _same_ two lines and is already correct — nothing to clean up. The cheapest moment to wire it right is now.                               |
| "The codebase already lists this service in several modules' `providers[]`" | That existing pattern **is** the bug being propagated. Copying it adds another separate instance.                                                              |
| "Each module should be self-contained and declare what it needs"            | Declare the dependency with `imports: [OwnerModule]`. Duplicating the provider declares _how to build it_ in N places — that's duplication, not encapsulation. |
| "I'll add `@Global()` and it'll be shared"                                  | `@Global` only changes visibility. If the service is still listed in two `providers[]` (or `forRoot` called twice), you still get two instances.               |
| "It's just a small stateless helper"                                        | Still wasteful and confusing; the moment it gains a cache/field it becomes a silent correctness bug. Declare once anyway.                                      |

## Red Flags — STOP

- The same `@Injectable` class appears in `providers[]` of **2+ modules**
- Your reflex for `Nest can't resolve dependencies … (?)` is to add the missing
  service to the **current** module's `providers[]`
- A dynamic module's `.forRoot()` / `.register()` is called in **more than one** place
- A stateful service shows "writes don't appear on reads" / "value resets" / "flag
  flip not seen elsewhere" with **no error**
- You added `scope: Scope.REQUEST` to a service meant to hold **global** state

All mean: declare the provider once, `export` it, `import` the owning module —
and keep state-holding services at default scope.

## Common Mistakes

| Mistake                                                  | Fix                                                                     |
| -------------------------------------------------------- | ----------------------------------------------------------------------- |
| Add service to consumer's `providers[]` to resolve `(?)` | `exports` on owner + `imports` on consumer                              |
| Same stateful service in N modules' `providers[]`        | Declare once, export, import — one instance                             |
| `forRoot()`/`register()` called per consumer             | Configure once at root, share via `@Global`/export                      |
| `@Global()` + `exports` but still `scope: REQUEST`       | Visibility ≠ lifetime; drop the scope or pass per-request data as args  |
| Re-providing to make a module "self-contained"           | `imports: [OwnerModule]` declares the dependency without duplicating it |

## Cross-References

- Folder layout & the two-step module wiring ("export the service") →
  `backend-module-conventions`
- One exported facade injecting focused collaborators (not a god class) →
  `backend-service-responsibility`
- The `@Global()` `SecurityModule` shared-provider pattern → `backend-common-conventions`
- The `APP_CONFIG` token provided+exported once → `backend-config-conventions`
- Asserting a single shared instance in a test → `backend-testing-conventions`
