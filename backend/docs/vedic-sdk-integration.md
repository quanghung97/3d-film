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
│ GrpcVedicClient          │ ───────────────▶│ InterpretationChatService         │
│  wraps JyotishClient     │  Bearer          │  chat / deepDive / dailyGuidance  │
│  (from public-vedic-sdk) │  <PARTNER_API    │  compatibilityNarrative / …       │
│                          │   _KEY>          │  (streamed narratives, LLM)       │
│                          │                  │                                    │
│ PartnerRestClient        │   REST (HTTP)    │  /api/v1/partner/customers        │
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

## 2. Compatibility check (as of 2026-08-21)

| Surface | Result | Notes |
|---|---|---|
| Dependency declared | ✅ | `public-vedic-sdk` pinned in [`package.json`](../package.json) to npm version `0.2.0`, with matching resolution and integrity in `package-lock.json`. Upcoming-transit cards expose `chatQuestions: string[]` instead of `chatQuestion`. |
| Installed vs. source drift | ✅ up to date | `node_modules/public-vedic-sdk/{dist,proto}` diffed **byte-identical** against the current `core-vedic/sdk/{dist,proto}` HEAD. Only the README differs (package-name text, expected — see next row). |
| **Import name mismatch** | ⚠️ must know | The SDK's own README (and every code example in it) imports from **`@hungtq/vedic-sdk`** — that's the source repo's internal name. The bitbucket mirror we depend on republishes it as **`public-vedic-sdk`**, which is also the key npm installs it under. **In lifelight/backend, always `import { JyotishClient } from 'public-vedic-sdk'`**, not `@hungtq/vedic-sdk` — copying an example verbatim from the SDK README will fail to resolve. |
| Node.js | ✅ | SDK requires Node 18+; lifelight/backend runs Node 24. |
| NestJS | ✅ | Both lifelight/backend and core-vedic/backend_demo are on NestJS 11. |
| TypeScript | ✅ | SDK devDependency is `^5.8`; lifelight/backend is also `^5.8`. |
| Module format | ✅ | SDK is CommonJS (`main: dist/index.js`, ships its own `.d.ts`) — no `@types` package or ESM interop needed. |
| Transitive deps | ✅ no conflict | SDK bundles `@grpc/grpc-js` + `@grpc/proto-loader` as its **own** dependencies (not peers). lifelight/backend has no existing gRPC packages, so nothing to reconcile. |
| Semver stance | ⚠️ pre-1.0 | Package is `0.1.0`. Per the SDK's own "Versioning & compatibility" section, breaking changes bump the *major* — but at `0.x` that guarantee is informal (no registry, no changelog file was found in this checkout). Treat any re-pin as a **manual compatibility check**, not a safe auto-bump. |
| Publish mechanism | ❓ unverified | No publish/sync script for `ksopr/public-vedic-sdk.git` was found in the core-vedic source at the time this doc was written. **lifelight devs can't check this themselves** — `core-vedic/` isn't accessible from here. Confirm with the core-vedic team (ask, don't grep) how/when a new core-vedic SDK feature actually lands in `ksopr/public-vedic-sdk.git` before assuming it's available to pull. |

### Gaps to close before first use

None of these exist yet in lifelight/backend — they're required before any code
can call the SDK:

1. **Env vars** — `GRPC_TARGET_HOST`, `GRPC_TARGET_PORT`, `GRPC_USE_TLS`,
   `PARTNER_API_KEY`, `REST_TARGET_BASE_URL` are not in
   [`.env.example`](../.env.example) yet. Add them following the project's
   [backend-config-conventions](../.agents/skills/backend-config-conventions/SKILL.md)
   3-touch-point rule (`config.validation.ts`, `app.config.ts`, `.env.example`) —
   don't just read `process.env` directly in a client.
2. **Port collision (local dev)** — core-vedic/backend's own default `APP_PORT`
   is **3000**, and lifelight/backend's default `APP_PORT` is **also 3000**
   ([`.env.example`](../.env.example)). Running both locally at once needs one
   moved — e.g. set lifelight's `APP_PORT=3002` — and `REST_TARGET_BASE_URL`
   pointed at wherever core-vedic/backend actually listens.
3. **No partner API key yet** — must be issued by an admin account on
   core-vedic/backend via `POST /developer-keys` (admin-only, JWT auth *on
   core-vedic*, not on lifelight). The raw key (`sk_live_<48 hex>`) is shown
   **once** — store it like a password, only its hash is kept server-side.
4. **MikroORM datasource is scaffolded, not enabled** — lifelight/backend's own
   README notes `config/mikro-orm.config.ts` is currently a stub. The
   recommended pattern is caching `customerId`/`chartId` on your own
   `User`/`Profile` entity (see
   [§5](#5-identity-bootstrap-customerid--chartid)); that persistence pattern
   needs a live datasource first.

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

Cache the returned ids on your own `User`/`Profile` entity once MikroORM is
enabled. Treat a cached id as untrusted: the main backend's data can be wiped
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

The full, authoritative API reference (request/response shapes, all 10 RPCs,
personas, events, types) ships **inside the installed package**:

```
backend/node_modules/public-vedic-sdk/README.md
```

Treat that file as the living contract — don't duplicate it here long-term. Quick
orientation:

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
- [ ] If the SDK needs a newer core-vedic feature, confirm with the core-vedic
      team (via them, not by reading their repo — it isn't accessible from
      here) that `ksopr/public-vedic-sdk.git` has actually been republished
      before bumping the git tag in `package.json` (§2, publish mechanism is
      unverified).
