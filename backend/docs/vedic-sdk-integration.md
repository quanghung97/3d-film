# Vedic SDK Integration — lifelight/backend as a partner backend

`lifelight/backend` plays the same *role* toward **core-vedic** that core-vedic's
own `backend_demo` reference app plays internally: a **third-party partner
backend**. It never computes charts, interpretations, or astrology logic itself
— it authenticates with a partner API key and calls the core-vedic **backend**
(the "main backend") through the **`public-vedic-sdk`** client package, which is
already declared in [`package.json`](../package.json).

> **Access note.** `core-vedic/backend` and `core-vedic/backend_demo` source are
> **not published to lifelight developers** (confidentiality). The only
> core-vedic artifact lifelight has access to is the **published SDK
> package** — `public-vedic-sdk` (npm/git dependency, mirrored from
> `core-vedic`'s `sdk/` subtree to `ksopr/public-vedic-sdk.git`), including the
> README that ships inside the installed package
> (`node_modules/public-vedic-sdk/README.md`). Don't expect a local core-vedic
> checkout — this doc is self-contained and doesn't point at `backend_demo`
> source anywhere below.

This doc covers the architecture, a compatibility check of the SDK as currently
pinned, and a step-by-step guide so any dev can wire it up without surprises —
without relying on being able to read `backend_demo`.

---

## 1. Architecture

```
lifelight/backend                          core-vedic/backend (the "main backend")
┌─────────────────────────┐   gRPC (50051)  ┌──────────────────────────────────┐
│ VedicGrpcClient          │ ───────────────▶│ InterpretationChatService         │
│  wraps JyotishClient     │  Bearer          │  chat / deepDive / dailyGuidance  │
│  (from public-vedic-sdk) │  <PARTNER_API    │  compatibilityNarrative / …       │
│                          │   _KEY>          │  (streamed narratives, LLM)       │
│                          │                  │                                    │
│ VedicRestClient          │   REST (HTTP)    │  /api/v1/partner/customers        │
│  plain fetch() calls     │ ───────────────▶ │  /api/v1/partner/charts           │
│  (no SDK coverage here)  │  Bearer          │  /api/v1/partner/compatibility    │
│                          │   <same key>     │  /api/v1/partner/numerology       │
└─────────────────────────┘                  └──────────────────────────────────┘
```

Two protocols, one key:

- **gRPC** — the `public-vedic-sdk` package (`JyotishClient`) covers the
  `InterpretationChatService` streaming/unary RPCs (chat, deep-dive, compatibility
  narrative, daily guidance, mundane reading, rectification, cusp check,
  personalized calendar, upcoming transits, muhurta, personas). **The SDK ships only the wire
  contract + a typed client — no prompts, knowledge-base, or chart-compute logic
  ever leaves the main backend** (its IP-boundary invariant).
- **REST** — the SDK **does not** cover this. Creating a Customer/Chart/Compatibility
  pair and running Numerology are plain partner REST endpoints under
  `/api/v1/partner/*`, called with the same Bearer key. Every SDK narrative call
  that takes a `customerId` requires this bootstrap to have run first — see
  [§5 Identity bootstrap](#5-identity-bootstrap-customerid--chartid). Full
  endpoint-by-endpoint reference (all routes, request/response fields, auth,
  rate limiting, error envelope):
  **[docs/vedic-partner-rest-api.md](vedic-partner-rest-api.md)**.

Both channels authenticate with the **same partner API key** (`sk_live_…`), issued
once by an admin on the main backend, independent of lifelight's own end-user
`JWT_SECRET`/`JWT_REFRESH_SECRET`.

---

## 2. Compatibility check (as of 2026-10-22)

| Surface | Result | Notes |
|---|---|---|
| Dependency declared | ✅ | `public-vedic-sdk` is pinned in [`package.json`](../package.json) to npm version `0.2.7`, with matching resolution and integrity in `package-lock.json`. Upcoming-transit cards expose `chatQuestions: string[]` instead of `chatQuestion`. |
| Native transport lifecycle | ✅ included in release | Official `public-vedic-sdk@0.2.7` provides per-call `signal`/`deadline`, native gRPC cancellation, bounded stream consumption, and errors retained before the first stream read. Lifelight uses the published artifact directly; the transitional `0.2.4` patch, `patch-package` dependency, and its `postinstall` hook are removed. |
| Muhurta exact instants | ✅ additive | Optional response `sunriseAt`/`sunsetAt` and window `startAt`/`endAt` carry exact ISO instants with local offsets and milliseconds. The backend passes them through unchanged alongside legacy `HH:mm` labels; window starts are inclusive and ends exclusive. Older servers omit the fields. |
| Raw gRPC error details | ✅ additive | Optional `JyotishError.details` preserves raw gRPC details such as `UPCOMING_CURSOR_STALE` separately from the formatted `message`; `VedicGrpcClient` retains the original SDK error for ordinary upstream failures. |
| Official source | ✅ located | `ssh://git@gitlab.kaopiz.com:7999/ksopr/public-vedic-sdk.git`, branch `main`, is the official SDK source repository. Lifelight consumes `public-vedic-sdk@0.2.7` from npm. |
| Import name | ✅ | In lifelight/backend, use `import { JyotishClient } from 'public-vedic-sdk'`. The official source README uses this package name too. |
| Node.js | ✅ | SDK requires Node 18+; lifelight/backend runs Node 24. |
| NestJS | ✅ | Both lifelight/backend and core-vedic/backend_demo are on NestJS 11. |
| TypeScript | ✅ | SDK devDependency is `^5.8`; lifelight/backend is also `^5.8`. |
| Module format | ✅ | SDK is CommonJS (`main: dist/index.js`, ships its own `.d.ts`) — no `@types` package or ESM interop needed. |
| Transitive deps | ✅ no conflict | SDK bundles `@grpc/grpc-js` + `@grpc/proto-loader` as its **own** dependencies (not peers). lifelight/backend has no existing gRPC packages, so nothing to reconcile. |
| Semver stance | ⚠️ pre-1.0 | Package is `0.2.7`. Treat any re-pin as a manual compatibility check of the published artifact and its consumer behavior. |
| Source versus release | ✅ published release adopted | Lifecycle fixes and additive Muhurta/error fields are included in the published `0.2.7` artifact and its declarations. `package-lock.json` resolves the official npm tarball; no local SDK checkout or install-time patch is required. |

### Current implementation and deployment prerequisites

The clients are wired through [`VedicModule`](../src/modules/vedic/vedic.module.ts),
the environment variables exist in all three config touch-points, and
[`AppModule`](../src/app.module.ts) enables MikroORM. Customer/chart identity is
persisted on `BirthData` and resolved through `CustomerChartResolverService`.
Configure the target URLs and partner API key for each environment. Local
`.env.example` uses `APP_PORT=3000`; use distinct ports when running both services.

The [generation performance flow](architecture/vedic-integration-generation-performance.md)
documents the current Synastry reservation/outbox, LifeMap leases, Conversation
batching, transport cancellation, rollout order, and recovery limits.

---

## 3. Prerequisites

- core-vedic/backend running and reachable:
  - gRPC `InterpretationChatService` on `GRPC_HOST:GRPC_PORT` (default `0.0.0.0:50051`)
  - REST partner API under `{host}/api/v1/partner/*` (default `http://localhost:3000/api/v1`)
- A partner API key (`sk_live_…`) issued via `POST /developer-keys` on core-vedic/backend.
- `public-vedic-sdk` already installed (it's in `package.json` — just `npm install`).

---

## 4. Wiring it up

Split into two thin clients: one for gRPC, one for REST — don't mix the two
protocols in one class. Both live behind a feature module — see
[backend-module-conventions](../.agents/skills/backend-module-conventions/SKILL.md)
for the house folder layout before adding one.

### 4.1 gRPC client — wraps `JyotishClient`

The samples below illustrate the protocol split. The current implementation is
[`VedicGrpcClient`](../src/modules/vedic/services/vedic-grpc-client.service.ts),
constructed by `VedicModule`. It accepts per-call `JyotishCallOptions`: unary calls
use the earlier of the configured timeout and caller deadline; streams bound each
`next()` wait with an idle timeout. Abort and iterator teardown cancel the native
RPC through the SDK's native call lifecycle without closing the shared channel. See the
[runtime flow](architecture/vedic-integration-generation-performance.md#transport-cancellation-and-deadlines)
for configuration and SQS signal propagation.

```typescript
// src/modules/vedic/vedic-grpc.client.ts
import { Injectable, Logger, OnModuleInit } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { JyotishClient } from 'public-vedic-sdk'; // NOT '@hungtq/vedic-sdk' — see §2

@Injectable()
export class VedicGrpcClient implements OnModuleInit {
  private readonly logger = new Logger(VedicGrpcClient.name);
  private client!: JyotishClient;

  constructor(private readonly config: ConfigService) {}

  onModuleInit(): void {
    this.client = new JyotishClient(this.config.getOrThrow<string>('PARTNER_API_KEY'), {
      host: this.config.get<string>('GRPC_TARGET_HOST', 'localhost'),
      port: this.config.get<number>('GRPC_TARGET_PORT', 50051),
      useTls: this.config.get<boolean>('GRPC_USE_TLS', false),
    });
  }

  // Delegate the RPCs you actually need, e.g.:
  chat(request: Parameters<JyotishClient['chat']>[0]) {
    return this.client.chat(request);
  }
}
```

By default a transport failure on a streaming RPC **throws** `JyotishError` out
of the `for await…of` loop (see [§6](#6-error-handling)). If your controller
prefers a "never-throws" stream contract instead — a dropped connection becomes
a normal `error`-kind event rather than an exception — wrap the delegate in a
try/catch and yield a synthetic error event on failure:

```typescript
async *chat(request: Parameters<JyotishClient['chat']>[0]) {
  try {
    yield* this.client.chat(request);
  } catch (err) {
    this.logger.error(err);
    yield { kind: 'error', message: err instanceof Error ? err.message : 'transport failure' };
  }
}
```

Either approach is fine — pick one and apply it consistently across the RPCs
you wrap.

### 4.2 REST client — plain `fetch`, not covered by the SDK

Field-level detail (exact request/response shapes, every route including the
two below `sessions`/`panchanga`, auth/rate-limit/error-envelope behavior)
lives in **[docs/vedic-partner-rest-api.md](vedic-partner-rest-api.md)** —
what follows is the client-wiring shape, not the full endpoint list.

```typescript
// src/modules/vedic/vedic-rest.client.ts
import { Injectable, Logger, OnModuleInit } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';

@Injectable()
export class VedicRestClient implements OnModuleInit {
  private readonly logger = new Logger(VedicRestClient.name);
  private baseUrl!: string;
  private apiKey!: string;

  constructor(private readonly config: ConfigService) {}

  onModuleInit(): void {
    this.apiKey = this.config.getOrThrow<string>('PARTNER_API_KEY');
    this.baseUrl = this.config.get<string>('REST_TARGET_BASE_URL', 'http://localhost:3000/api/v1');
  }

  /** POST /partner/customers → { id } */
  async findOrCreateCustomer(dto: {
    name: string;
    gender?: string;
    sexualOrientation?: string;
  }): Promise<string> {
    const json = await this.post('/partner/customers', { ...dto, gender: dto.gender ?? 'other' });
    return (json as { id: string }).id;
  }

  /** POST /partner/charts → { id, result } — birth data + a persisted customerId. */
  async createChart(dto: {
    customerId: string;
    date: string;
    time: string;
    place: string;
    latitude?: number;
    longitude?: number;
    timezone?: string;
    gender: string;
    mode: 'vedic' | 'western';
  }): Promise<{ id: string; result: unknown }> {
    return (await this.post('/partner/charts', dto)) as { id: string; result: unknown };
  }

  /** POST /partner/compatibility → { id, result } — two persisted chart ids. */
  async createCompatibility(dto: {
    customerId: string;
    partnerA: { chartId: string };
    partnerB: { chartId: string };
    mode?: string;
  }): Promise<{ compatibilityId: string; result: unknown }> {
    const json = (await this.post('/partner/compatibility', dto)) as { id: string; result: unknown };
    return { compatibilityId: json.id, result: json.result };
  }

  /** POST /partner/numerology → stateless compute, no persistence. */
  async calculateNumerology(dto: {
    fullName: string;
    day: number;
    month: number;
    year: number;
    system?: 'vedic' | 'western';
  }): Promise<unknown> {
    return this.post('/partner/numerology', dto);
  }

  /** GET /partner/customers/:id — fail-closed existence check (404 → false,
   *  any other non-2xx throws) for healing a stale cached id, see §5. */
  async customerExists(id: string): Promise<boolean> {
    const res = await fetch(`${this.baseUrl}/partner/customers/${id}`, {
      method: 'GET',
      headers: { Authorization: `Bearer ${this.apiKey}` },
    });
    if (res.status === 404) return false;
    if (!res.ok) throw new Error(`${res.status} ${await res.text()}`);
    return true;
  }

  private async post(path: string, body: unknown): Promise<unknown> {
    const res = await fetch(`${this.baseUrl}${path}`, {
      method: 'POST',
      headers: { Authorization: `Bearer ${this.apiKey}`, 'Content-Type': 'application/json' },
      body: JSON.stringify(body),
    });
    if (!res.ok) throw new Error(`${res.status} ${await res.text()}`);
    return res.json();
  }
}
```

Endpoint paths and payload shapes above are the current known partner contract
— with no reference client to diff against going forward, confirm exact field
names against a real response in dev before depending on one, and prefer
`api-contract-management`'s verification-matrix approach if this surface
changes under you.

---

### 4.3 Pratyantardasha on demand

`VedicRestClient.computePratyantardasha()` calls
`POST /partner/dasha/pratyantardasha` with the server's partner API key.
`VedicDashaController` exposes the calculation at
`POST /api/v1/vedic/pratyantardasha`, guarded by the user's JWT. Send
`antarPlanet`, `antarStartDate`, `antarEndDate`, and optional `mode` using
an Antardasha already present in the user's cached chart result.

The core calculator returns nine tier-3 periods; Lifelight returns them in
the normal envelope at `data.pratyantardasas`. This uses the REST client
and its configured timeout. No chart recreation, database migration, or
gRPC/SDK contract change is required. See
[the endpoint contract](vedic-partner-rest-api.md#47-pratyantardasha--partnerdashapratyantardasha)
and [the runtime flow](../../docs/architecture/partner-pratyantardasha.md).

## 5. Identity bootstrap (`customerId` / `chartId`)

`chat`, `deepDive`, `dailyGuidance`, `personalizedCalendar`, `upcomingTransits`, and `muhurta` use a
`customerId` and the exact persisted `chartId`, **not raw birth data** — the main
backend resolves the subject from that chart. Before the first gRPC streaming call
for a subject, create that identity once via REST:

1. `POST /partner/customers` → `{ id: "cust-…" }`
2. `POST /partner/charts` (with the customer's birth data) → `{ id: "chart-…", result: {...} }`
3. For compatibility narratives: `POST /partner/compatibility` with two chart ids
   → `{ id: "compat-…", result: {...} }`

Lifelight caches the returned customer/chart ids on its `BirthData` entity.
Treat a cached id as untrusted: the main backend's data can be wiped
independently of lifelight's (different DB, different lifecycle), so before
using a cached `customerId` for a streaming call, verify it still exists
(`VedicRestClient.customerExists`, §4.2) and recreate it if it's gone — a
fail-closed "heal a stale cached id" pattern, not a fire-and-forget cache.

The current `CustomerChartResolverService.getOrHeal` used by personalized calendar and
Muhurta reads the owned `BirthData` row with only `ownerUserId`, `customerId`, and
`chartId` (plus the ORM primary key). It avoids loading the large `chartResult`
JSONB snapshot. A valid cached customer still goes through `customerExists` and
reuses the chart without a local write. If the customer is missing, the resolver
updates the same managed row and flushes; retaining `ownerUserId` lets the global
`NotificationPlanningSubscriber` invalidate planning and clear leases. The
snapshot and external API contract are unchanged.

---

## 6. Error handling

- **Streaming RPCs** (`chat`, `deepDive`, `compatibilityNarrative`, `dailyGuidance`,
  `mundaneReading`, `rectifyBirthTime`) **throw** a typed `JyotishError` on
  transport/auth failure — wrap `for await…of` in `try/catch`.
- **Unary RPCs** (`checkCusp`, `personalizedCalendar`, `upcomingTransits`, `muhurta`, `listPersonas`)
  **reject** their `Promise` the same way.
- There is a **second, non-throwing** failure channel: an in-stream `error`
  **event** (`event.kind === 'error'`) is a domain-level terminal failure (bad
  args, model down, session not found) — it does not throw. Handle both.

```typescript
import { JyotishAuthError, JyotishModelError } from 'public-vedic-sdk';

try {
  for await (const event of client.chat({ customerId, message })) {
    if (event.kind === 'error') { /* domain failure — doesn't throw */ }
  }
} catch (err) {
  if (err instanceof JyotishAuthError) {
    // key invalid/revoked — stop retrying, alert an operator
  } else if (err instanceof JyotishModelError) {
    // transient — model/provider unavailable, safe to retry with backoff
  }
  // else: JyotishInvalidArgumentError | JyotishSessionNotFoundError | JyotishInternalError
}
```

---

## 7. RPC reference

The published API reference (request/response shapes, RPCs,
personas, events, types) ships **inside the installed package**:

```
backend/node_modules/public-vedic-sdk/README.md
```

Use that file and the installed declarations for the published RPC contract,
including `JyotishCallOptions` behavior. Quick orientation:

| RPC | Kind | Session? | Needs |
|---|---|---|---|
| `chat` | stream | yes | `customerId` + `chartId` (1st turn) / `sessionId` (follow-up) |
| `deepDive` | stream | yes | same, plus `topic` |
| `compatibilityNarrative` | stream | no | `compatibilityId` |
| `dailyGuidance` | stream | no | `customerId` |
| `mundaneReading` | stream | no | `from`/`to` date range (no customer) |
| `rectifyBirthTime` | stream | yes | birth data or `sessionId` |
| `checkCusp` | unary | no | known birth time (LLM-free) |
| `personalizedCalendar` | unary | no | `customerId`, date range (LLM-free) |
| `upcomingTransits` | unary | no | `customerId` + `chartId`, horizon, request-bound `cursor` (LLM-free) |
| `muhurta` | unary | no | `customerId`, date, purpose, current lat/long (LLM-free) |
| `listPersonas` | unary | no | — |

---

## 8. Checklist before shipping a feature that calls core-vedic

- [ ] `GRPC_TARGET_HOST`/`GRPC_TARGET_PORT`/`GRPC_USE_TLS`/`PARTNER_API_KEY`/`REST_TARGET_BASE_URL`
      added through all 3 config touch-points, not read from `process.env` directly.
- [ ] Imports use `'public-vedic-sdk'`, never `'@hungtq/vedic-sdk'`.
- [ ] `customerId` (and `chartId`/`compatibilityId` where needed) is bootstrapped
      via REST **before** any streaming gRPC call.
- [ ] `sessionId` is cached and resent on follow-up turns for session-based RPCs
      (`chat`, `deepDive`, `rectifyBirthTime`) — omitting it starts a new session.
- [ ] Both failure channels handled: thrown `JyotishError` **and** in-stream
      `kind: 'error'` events.
- [ ] Local dev port collision checked (§2) if running core-vedic/backend and
      lifelight/backend on the same machine.
- [ ] If the SDK needs a newer core-vedic feature, verify the published package
      contains it before changing the pinned npm version. Verify the lockfile
      and consumer tests against that published artifact (§2).
