---
name: backend-lazy-loading-modules
description: Use when a NestJS module under backend/src/ is heavy to initialize (boots an engine, builds a large cache, opens a connection) but is only needed by a rarely-hit route, a cron job, a queue worker, or a serverless/webhook handler — and you want to defer its initialization until first use. Covers LazyModuleLoader, getting a provider from the loaded module ref, caching behavior, and the hard constraints (no controllers/middleware/global enhancers/lifecycle hooks in a lazy module).
metadata:
  type: technique
---

# Backend Lazy-Loading Modules

NestJS builds the **entire** module graph at startup by default — every provider
in every module imported by `AppModule` is instantiated before the app accepts
traffic. Lazy loading defers a module's instantiation until the first time you
ask for it, using `LazyModuleLoader` from `@nestjs/core`.

This is a **technique skill** with a judgment gate: the API is small, so the real
work is deciding _whether_ a module should be lazy and _where the trigger lives_.
Folder layout is owned by `backend-module-conventions`; this skill owns the
deferral mechanism and its constraints.

## When to Use

Lazy-load a module only when **both** are true:

- It is **expensive to initialize** — boots a PDF/render engine, builds a large
  in-memory cache, loads a model, opens a heavy connection, or pulls a big
  dependency, AND
- It is **rarely reached** — a seldom-hit endpoint, a `@nestjs/schedule` cron, an
  SQS queue worker (`@SqsJob` handler), a webhook handler, or a branch chosen at runtime by input.

The canonical case (from the NestJS docs): a worker / cron / lambda / webhook that
triggers **different** heavy services depending on its input arguments — you don't
want to pay every service's startup cost when each call uses only one.

### When NOT to Use

- The module is cheap to construct (most feature modules) → import it normally.
  Lazy loading adds indirection and a first-call latency spike for no benefit.
- The module exposes **HTTP routes, GraphQL resolvers, or WebSocket gateways**
  that must always be reachable → it must be eager (see constraints below).
- You're reaching for it to "speed up startup" generally → measure first; eager
  is the default for a reason. Defer the few genuinely heavy + rare modules, not
  everything.

## Core Mechanism

Inject `LazyModuleLoader` and `load()` the module behind a dynamic `import()`.
The dynamic import is what keeps the module out of the startup graph; `load()`
instantiates it on first call and **caches** it.

```ts
import { Injectable } from '@nestjs/common';
import { LazyModuleLoader } from '@nestjs/core';

@Injectable()
export class ReportsService {
  constructor(private readonly lazyModuleLoader: LazyModuleLoader) {}

  async export(dto: ExportReportDto): Promise<Buffer> {
    // Dynamic import → ReportingModule stays out of the startup graph.
    const { ReportingModule } = await import('../reporting/reporting.module');
    const moduleRef = await this.lazyModuleLoader.load(() => ReportingModule);

    // Pull the heavy provider out of the loaded module's injector.
    const reporting = moduleRef.get(ReportingService);
    return reporting.generate(dto);
  }
}
```

- **Provider access:** `moduleRef.get(Token)` resolves a singleton-scoped
  provider from the lazy module (and its imports). For a **request- or
  transient-scoped** provider use `await moduleRef.resolve(Token)` instead —
  `get()` throws for scoped providers.
- **Cached, instantiated once.** `load()` memoizes the module: the first call
  pays the full init cost; every later call is a fast cache lookup and reuses the
  same instance (the docs measure ~2.4ms first vs ~0.3ms after). It is **not**
  re-initialized per call.
- **`load()` is idempotent and safe to call on every request** — you don't need
  to cache the `moduleRef` yourself.

## Where the Trigger Lives (repo wiring)

The **trigger** (controller route, `@Cron` method, queue processor) lives in an
**eager** module that is registered in `AppModule` as usual. Only the **heavy
service layer** goes in the lazy module — and that lazy module is **not** added to
`AppModule.imports` (importing it eagerly defeats the purpose).

```
src/modules/reports/          # EAGER — registered in AppModule
  reports.module.ts
  controllers/reports.controller.ts   # POST /reports/export  → trigger
  services/reports.service.ts         # injects LazyModuleLoader, calls load()
src/modules/reporting/        # LAZY — NOT in AppModule.imports
  reporting.module.ts
  services/reporting.service.ts        # the expensive provider
```

A cron or worker trigger does the identical `import()` + `load()` + `get()` dance
from inside an eager `@Injectable()`:

```ts
@Cron(CronExpression.EVERY_DAY_AT_MIDNIGHT)
async nightlyReports(): Promise<void> {
  const { ReportingModule } = await import('../reporting/reporting.module');
  const moduleRef = await this.lazyModuleLoader.load(() => ReportingModule);
  await moduleRef.get(ReportingService).runNightly();
}
```

## Hard Constraints — what a lazy module CANNOT do

A lazy-loaded module registers **providers only**. The following are silently
ignored or misbehave, so they must NOT live in a lazy module:

| Feature in a lazy module                                                 | Behavior                                   |
| ------------------------------------------------------------------------ | ------------------------------------------ |
| `@Controller` routes                                                     | Not registered — endpoints will not exist  |
| GraphQL resolvers / WS gateways                                          | Not wired up                               |
| Middleware (`configure()`)                                               | Cannot be registered on-demand             |
| Global enhancers (`APP_GUARD`/`APP_INTERCEPTOR`/`APP_FILTER`/`APP_PIPE`) | Do not apply globally                      |
| `@Global()` registration                                                 | A lazy module cannot be made global        |
| Lifecycle hooks (`onModuleInit`, `onApplicationBootstrap`, …)            | **Not invoked** for lazy modules/providers |

The lifecycle-hook point is the easy one to get wrong: do **not** put the
engine/cache boot in `onModuleInit` and assume it runs — it won't. Initialize
eagerly-needed state in the provider **constructor** or a method the trigger calls
explicitly after `load()`.

## Common Mistakes

| Mistake                                                                   | Fix                                                                     |
| ------------------------------------------------------------------------- | ----------------------------------------------------------------------- |
| Adding the lazy module to `AppModule.imports`                             | Remove it — eager import instantiates it at startup, defeating laziness |
| Putting the trigger's `@Controller` inside the lazy module                | Routes won't register; keep the controller in an eager module           |
| Relying on `onModuleInit` in the lazy module to warm state                | Hooks don't fire — init in the constructor or an explicit method        |
| `moduleRef.get()` for a request/transient-scoped provider                 | Use `await moduleRef.resolve(Token)` for scoped providers               |
| `import('...')` with a non-dynamic / static path that the bundler inlines | Keep the `import()` dynamic so it stays out of the main chunk           |
| Lazy-loading a cheap module "to be safe"                                  | Only defer genuinely heavy + rarely-used modules; eager is the default  |
| Caching the `moduleRef` in a field manually                               | Unnecessary — `load()` already caches; just call it each time           |

## Cross-References

- Module folder layout, naming, `@common` alias, `AppModule` wiring →
  `backend-module-conventions`.
- Whether the heavy logic belongs in one service or several →
  `backend-service-responsibility`.
- Persistence/connections opened by the lazy service → `backend-database-access`.
- Specs for the lazy flow (trigger + provider behavior) →
  `backend-testing-conventions`.
