---
name: backend-rate-limiting
description: Use when adding or changing request rate limiting / throttling on the backend — limiting requests per client, stricter limits on auth endpoints (login/register/refresh), relaxed limits on read/GET endpoints, sharing limits across instances in a clustered/multi-replica deployment, or wiring @nestjs/throttler with Redis storage, the ThrottlerGuard, @Throttle, or @SkipThrottle.
metadata:
  type: reference
---

# Backend Rate Limiting

Request rate limiting uses **`@nestjs/throttler`** with a **Redis** storage
backend so counters are shared across every replica (a single in-memory limiter
per instance lets `N` replicas serve `N×` the intended rate). The global
`ThrottlerGuard` enforces a baseline limit on every route; individual routes
tighten it (auth) or relax it (reads) with the `@Throttle` / `@SkipThrottle`
decorators.

This skill owns **how throttling is wired in this repo**. It defers:

- _env var validation/typing_ → `backend-config-conventions` (the 3 touch-points).
- _where a guard file lives & how it is registered_ → `backend-common-conventions`.
- _which class a service throws_ → throttling returns `429` via the guard; you
  do not throw it yourself.

## When to Use

- "Limit request rates per client" / "add throttling" / "prevent brute-force"
- Stricter limits on **auth** routes (login, register, refresh, forgot/reset password, OTP)
- More relaxed limits (or none) on **read / GET** endpoints
- Limits must hold across a **clustered / multi-replica / horizontally-scaled** deploy
- Wiring `@nestjs/throttler`, choosing its storage, or overriding its client tracker

## Packages — exact, version-matched

```bash
npm install @nestjs/throttler @nest-lab/throttler-storage-redis
```

| Package                             | Version  | Why this one                                                                                                             |
| ----------------------------------- | -------- | ------------------------------------------------------------------------------------------------------------------------ |
| `@nestjs/throttler`                 | `^6.5.0` | The core module/guard/decorators. v6 supports NestJS 11 (this repo) and the **named-throttler array** API used below.    |
| `@nest-lab/throttler-storage-redis` | `^1.2.0` | The **maintained** Redis storage for throttler **v6+**. Peer-requires `@nestjs/throttler >=6.0.0` and `ioredis >=5.0.0`. |

- **Do NOT use `nestjs-throttler-storage-redis`** (the kkoomen package) — it is
  **deprecated** and targets the v4-era throttler. Using it against v6 mismatches
  the `ThrottlerStorage` interface.
- **`ioredis` is already installed** (transitive dep of `@nestjs/bullmq` →
  `ioredis@5`). Do not add a second Redis client library; reuse `ioredis`.

## Redis connection — reuse, don't open a new socket per process

The repo already centralizes Redis credentials (`REDIS_HOST`, `REDIS_PORT`,
`REDIS_PASSWORD`, `REDIS_DB`) — validated in `config.validation.ts`, typed in
`app.config.ts` (`redis` block), and consumed by `cache.config.ts` /
`bull.config.ts`. The throttler storage must read the **same** config through
`getEnvVar`, exactly like `cacheConfigFactory`. Create one `ioredis` client for
throttling in the factory:

```ts
// src/config/throttler.config.ts
import { ThrottlerModuleOptions, seconds } from '@nestjs/throttler';
import { ThrottlerStorageRedisService } from '@nest-lab/throttler-storage-redis';
import { ConfigService } from '@nestjs/config';
import Redis from 'ioredis';
import { getEnvVar } from '../common/helpers';

export const throttlerConfigFactory = (
  configService: ConfigService<Record<string, unknown>>,
): ThrottlerModuleOptions => {
  const redis = new Redis({
    host: getEnvVar(configService, 'REDIS_HOST', 'localhost'),
    port: getEnvVar(configService, 'REDIS_PORT', 6379),
    password: getEnvVar<string | undefined>(
      configService,
      'REDIS_PASSWORD',
      undefined,
    ),
    db: getEnvVar(configService, 'REDIS_DB', 0),
    keyPrefix: 'throttle:', // keep throttle keys out of the cache/bull keyspace
  });

  return {
    throttlers: [
      {
        name: 'default',
        ttl: seconds(getEnvVar(configService, 'RATE_LIMIT_WINDOW_S', 60)),
        limit: getEnvVar(configService, 'RATE_LIMIT_MAX_REQUESTS', 100),
      },
    ],
    storage: new ThrottlerStorageRedisService(redis),
  };
};
```

## Env vars — reconcile with what already exists, then validate

`.env.example` **already** declares a `# Rate limiting` block:

```
RATE_LIMIT_WINDOW_MS=60000
RATE_LIMIT_MAX_REQUESTS=100
```

But these keys are **NOT** in `config.validation.ts` or `app.config.ts` — i.e.
they are read-but-never-validated, the exact bug `backend-config-conventions`
forbids. **Do not invent a parallel `THROTTLE_TTL` set.** Reuse these and finish
the 3 touch-points (per `backend-config-conventions`):

1. **`config.validation.ts`** — add the fields to `EnvironmentVariables`:
   ```ts
   // Rate limiting
   @IsNumber() @IsOptional() RATE_LIMIT_WINDOW_S: number = 60;     // window in seconds
   @IsNumber() @IsOptional() RATE_LIMIT_MAX_REQUESTS: number = 100; // default per-window
   @IsNumber() @IsOptional() RATE_LIMIT_AUTH_MAX: number = 5;       // auth per-window
   ```
2. **`app.config.ts`** — add a `rateLimit` block to `AppConfig` and build it in
   `appConfigFactory` with `getEnvVar`.
3. **`.env.example`** — replace the unvalidated `RATE_LIMIT_WINDOW_MS` with the
   seconds-based keys above (throttler's `ttl` is ms internally, but `seconds()`
   keeps the env human-readable). Document each under the `# Rate limiting` section.

> `@nestjs/throttler` `ttl` is **milliseconds**. Always wrap a seconds value in
> `seconds(n)` (or `minutes(n)`) — never pass a bare number you think is seconds.

## Per-client tracking — key by user, fall back to IP

Out of the box `ThrottlerGuard.getTracker` keys by **IP**. Behind a load
balancer every client looks like the LB, and authenticated users sharing a NAT
collide. Subclass the guard (place it per `backend-common-conventions` in
`src/common/security/guards/`, re-export from the guards barrel):

```ts
// src/common/security/guards/throttler-behind-proxy.guard.ts
import { Injectable, ExecutionContext } from '@nestjs/common';
import { ThrottlerGuard } from '@nestjs/throttler';

@Injectable()
export class AppThrottlerGuard extends ThrottlerGuard {
  protected getTracker(req: Record<string, any>): Promise<string> {
    // Authenticated → per-user; anonymous (login/register) → per-IP.
    const userId = req.user?.id as string | undefined;
    const ip = (req.ips?.length ? req.ips[0] : req.ip) as string;
    return Promise.resolve(userId ?? ip);
  }
}
```

> **`trust proxy` is required** for `req.ip`/`req.ips` to be the real client
> behind a proxy. In `main.ts`: `app.set('trust proxy', 1)` (or your hop count).
> Without it, every request shares the proxy's IP and the limiter is useless.
> Confirm the value against the actual deployment topology (`infra/`).

## Register globally in GlobalConfigModule

Throttling is cross-cutting and the module already owns Redis + `ConfigService`.
Register the module async (mirroring `CacheModule.registerAsync`) and bind the
custom guard once as an `APP_GUARD` in **`src/config/global-config.module.ts`**:

```ts
import { APP_GUARD } from '@nestjs/core';
import { ThrottlerModule } from '@nestjs/throttler';
import { throttlerConfigFactory } from './throttler.config';
import { AppThrottlerGuard } from '../common/security/guards';

// imports: [...]
ThrottlerModule.forRootAsync({
  useFactory: throttlerConfigFactory,
  inject: [ConfigService],
}),

// providers: [...]
{ provide: APP_GUARD, useClass: AppThrottlerGuard },
```

A global `APP_GUARD` applies the `default` throttler to **every** route — so the
baseline limit is on by default and you only annotate the exceptions.

## Stricter auth, relaxed reads — per-route overrides

Prefer **one global `default` throttler + per-route `@Throttle` overrides** over
defining several named global throttlers. Reason: in throttler v6 **every named
throttler in the array applies to every route** unless you `@SkipThrottle({ name: true })`
the ones you don't want — multiple global names means a `@SkipThrottle` on nearly
every handler. One default + targeted overrides stays surgical.

**Auth — stricter** (override the default down):

```ts
import { Throttle, seconds } from '@nestjs/throttler';

@Throttle({ default: { limit: 5, ttl: seconds(60) } }) // 5 / minute / client
@Post('login')
login(@Body() dto: LoginDto) { /* ... */ }
```

Apply the same to `register`, `refresh`, `forgot-password`, `reset-password`,
OTP verify. Put it at the **controller** level when the whole controller is auth.

**Reads — relaxed** (override up, or skip):

```ts
@Throttle({ default: { limit: 300, ttl: seconds(60) } }) // looser for a read-heavy controller
@Get()
findAll() { /* ... */ }

// truly cheap/public read, no limit:
@SkipThrottle()
@Get('health')
health() { /* ... */ }
```

There is **no built-in "by HTTP verb" rule** — throttler can't auto-relax all
GETs. Relaxation is explicit per controller/route. Decorate at the **controller**
level where a whole controller shares a limit; per-method only for outliers.

## Quick Reference

| Concern                     | Decision                                                                                         |
| --------------------------- | ------------------------------------------------------------------------------------------------ |
| Core package                | `@nestjs/throttler@^6.5.0`                                                                       |
| Redis storage               | `@nest-lab/throttler-storage-redis@^1.2.0` (NOT the deprecated `nestjs-throttler-storage-redis`) |
| Redis client                | reuse `ioredis` (already via bullmq)                                                             |
| Where registered            | `ThrottlerModule.forRootAsync` + `APP_GUARD` in `global-config.module.ts`                        |
| Config factory              | `src/config/throttler.config.ts`, reads `getEnvVar`, mirrors `cache.config.ts`                   |
| Env vars                    | reuse/validate `RATE_LIMIT_*` via the 3 touch-points (`backend-config-conventions`)              |
| `ttl` unit                  | **milliseconds** — always wrap with `seconds()` / `minutes()`                                    |
| Per-client key              | subclass guard, override `getTracker` → user id ?? IP; needs `trust proxy`                       |
| Custom guard location       | `src/common/security/guards/` + barrel (`backend-common-conventions`)                            |
| Auth routes                 | `@Throttle({ default: { limit: 5, ttl: seconds(60) } })` (stricter)                              |
| Read routes                 | `@Throttle({ default: { limit: 300, ttl: seconds(60) } })` or `@SkipThrottle()`                  |
| Default vs named throttlers | one global `default` + per-route overrides (named globals apply everywhere)                      |
| Over-limit response         | guard returns `429 Too Many Requests` — never thrown by you                                      |

## Common Mistakes

- **In-memory storage in a cluster.** Omitting `storage` uses per-instance memory;
  `N` replicas → `N×` the real limit. Always set the Redis storage.
- **Using `nestjs-throttler-storage-redis`** (deprecated, v4-era) with v6 — the
  storage interface mismatches. Use `@nest-lab/throttler-storage-redis`.
- **Adding a new Redis client lib** (`redis`, `node-redis`). `ioredis` is already
  present via bullmq and is what `@nest-lab` expects — reuse it.
- **Passing seconds where `ttl` wants ms.** `ttl: 60` means 60 **ms**. Use
  `seconds(60)`.
- **Inventing `THROTTLE_*` env vars** while `RATE_LIMIT_*` already sits
  unvalidated in `.env.example`. Reconcile and validate the existing names.
- **Skipping `trust proxy`.** Per-client/IP tracking is meaningless behind a LB
  without it.
- **Defining many named global throttlers** then `@SkipThrottle`-ing them on most
  routes. One `default` + per-route `@Throttle` is simpler.
- **Trying to `try/catch` a 429 in the controller.** The guard short-circuits
  before the handler; there is nothing to catch. Tune the limit, don't wrap it.
- **Throttling read routes you meant to relax by forgetting they inherit the
  global default.** A GET with no decorator still gets the `default` limit; relax
  it explicitly with `@Throttle` (higher) or `@SkipThrottle`.

## Verify

After wiring (run from `backend/`):

```bash
npm run build                 # types: ThrottlerModuleOptions, storage, guard subclass compile
npm run lint
# manual: hit an auth route past its limit → 429 with Retry-After;
# with two app instances pointed at one Redis, the limit is shared (not doubled).
```
