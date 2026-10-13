# Vedic Partner REST API — Endpoint Reference

This documents the `/api/v1/partner/*` REST surface on **core-vedic/backend**
that `VedicRestClient` (see
[vedic-sdk-integration.md §4.2](vedic-sdk-integration.md#42-rest-client--plain-fetch-not-covered-by-the-sdk))
calls — the part of the integration the **`public-vedic-sdk`** package does
**not** cover (it only wraps the gRPC `InterpretationChatService`).

> **Access note.** Same as [vedic-sdk-integration.md](vedic-sdk-integration.md):
> `core-vedic/backend` source is **not published to lifelight developers**.
> This file is therefore the authoritative reference for that REST surface —
> not a copy of something you can also go read yourself. If a call behaves
> differently than documented here, ask the core-vedic team; there's no source
> to diff against from lifelight's side.

---

## 1. Auth & common behavior

- Every route requires `Authorization: Bearer <PARTNER_API_KEY>` — same key
  used for the gRPC side (see vedic-sdk-integration.md §1). Missing header,
  wrong scheme, or an invalid/revoked key all collapse to the same generic
  **401** — the reason is never revealed to the caller.
- **Rate limiting** is per-key, not a fixed global number: each partner API
  key has its own `rateLimitPerMinute` set by a core-vedic admin when the key
  was issued. Exceeding it returns **429** with catalog code `QUOTA-001`. The
  actual limit for lifelight's key isn't visible from this repo — ask the
  core-vedic team if you need to know it (e.g. before load-testing).
- **Ownership scoping**: every record (customer/chart/compatibility) is
  scoped to the calling key. A `:id` that exists but was created by a
  *different* partner key returns **404**, same as an id that doesn't exist at
  all — it never leaks existence across keys.

## 2. Error envelope

Every non-2xx response — validation, auth, not-found, rate limit, server
error — shares **one shape**, emitted by core-vedic's global exception filter:

```json
{
  "error": "Human-readable, localized message",
  "code": "CATALOG-CODE",
  "details": [
    { "field": "gender", "constraints": { "isEnum": "gender must be one of the following values: male, female, other" } }
  ]
}
```

- `details` is present **only** on validation failures (400) — one entry per
  invalid field, mirroring `class-validator`'s constraint names.
- `code` is a stable machine code from core-vedic's internal error catalog.
  Treat it as opaque beyond recognizing `QUOTA-001` (rate limit) — don't build
  branching logic on other codes unless core-vedic documents them.
- The HTTP status is still the primary signal: `400` validation, `401` auth,
  `404` not found / not owned by this key, `429` rate limited, `5xx` server.

## 3. Shared enums

| Enum | Values |
|---|---|
| `PersonGender` (`gender`) | `male` \| `female` \| `other` |
| `SexualOrientation` (`sexualOrientation`) | `gay` \| `lesbian` \| `bisexual` \| `pansexual` \| `asexual` \| `other` — **only accepted when `gender` is `other`**; sending it with any other gender fails validation. |

## 4. Endpoints

Base path: `{REST_TARGET_BASE_URL}/partner` (e.g.
`http://localhost:3000/api/v1/partner`).

### 4.1 Customers — `/partner/customers`

| Method | Path | Body / Query | Notes |
|---|---|---|---|
| `POST` | `/partner/customers` | `CreateCustomerDto`: `name` (required), `gender` (required enum), `email?`, `phone?`, `note?`, `sexualOrientation?` | Find-or-create, scoped to the calling key. `201`. |
| `GET` | `/partner/customers` | — | List all customers created by the calling key. `200`. |
| `GET` | `/partner/customers/:id` | — | `200` / `404` if not found or not owned by this key. |
| `PATCH` | `/partner/customers/:id` | `UpdateCustomerDto` — same fields as create, all optional | `200` / `404`. |
| `DELETE` | `/partner/customers/:id` | — | Soft-delete. `200` / `404`. |

Response shape (`CustomerDto`): `id`, `name`, `email?`, `phone?`, `note?`,
`gender?`, `sexualOrientation?`, `createdAt`. `chartCount`/`sessionCount`/
`sessionStats`/`compatibilityCount` are populated only where the endpoint
explicitly returns list/summary data — treat them as absent unless present.

### 4.2 Charts — `/partner/charts`

| Method | Path | Body / Query | Notes |
|---|---|---|---|
| `POST` | `/partner/charts` | `CreateChartDto` (below) | Computes **and persists** a chart. `201` / `400` if `customerId` missing / `404` if `customerId` not found or not owned by this key. |
| `GET` | `/partner/charts?customerId=` | `customerId` (required query param) | List charts for that customer. `200` / `404`. |
| `GET` | `/partner/charts/:id` | — | `200` / `404`. |

`CreateChartDto` fields:

| Field | Type | Required | Notes |
|---|---|---|---|
| `customerId` | string | ✅ | Must belong to the calling key. |
| `date` | `YYYY-MM-DD` | ✅ | Local to `place`. |
| `time` | `HH:MM:SS` | ✅ | Local to `place`. |
| `place` | string | ✅ | Free text, for display only. |
| `latitude` | number | ✅ | Caller resolves coordinates client-side — core-vedic no longer geocodes place names. |
| `longitude` | number | ✅ | Same. |
| `timezone` | IANA tz string | optional | Derived from coordinates if omitted. |
| `gender` | `PersonGender` | ✅ | Chart subject's gender. |
| `sexualOrientation` | `SexualOrientation` | optional | Only valid when `gender: 'other'`. |
| `name` | string | optional | Label for the saved chart. |
| `mode` | `'vedic' \| 'western'` | ✅ | Explicitly selects nakshatra/pada vs. lunar-mansion fields in the result; there is no implicit Vedic default. |
| `outputMode` | `'compact' \| 'full' \| 'partner'` | optional | Shapes how much of the computed result comes back. |
| `dashaBefore` / `dashaAfter` | integer ≥ 0 | optional | Dasha periods to include before/after birth. |
| `varga` | comma-separated `VargaKey[]` | optional | Defaults to D9 only. |

### 4.3 Compatibility — `/partner/compatibility`

| Method | Path | Body / Query | Notes |
|---|---|---|---|
| `POST` | `/partner/compatibility` | `CreateCompatibilityDto` (below) | Computes **and persists**. `201` / `400` if `customerId` missing / `404` if `customerId` or a chart id isn't found/owned. |
| `POST` | `/partner/compatibility/dasha-timeline` | `CreateDashaTimelineDto` | **Ephemeral, not persisted** — plain compute-and-return, chart-id-only. `201` / `404`. |
| `GET` | `/partner/compatibility?customerId=` | `customerId` (required) | List for that customer. `200` / `404`. |
| `GET` | `/partner/compatibility/:id` | — | `200` / `404`. |

`CreateCompatibilityDto`: `customerId` (required), `name?`, `mode?`
(`'vedic' | 'western'`), `partnerA` / `partnerB` — each **either** a
`{ chartId }` referencing an already-persisted chart, **or** inline birth data
(`date`/`time`/`place`/`latitude`/`longitude`/`timezone?`/`gender`/
`sexualOrientation?`) — the two are mutually exclusive per partner and the API
rejects mixing them within one partner object.

`CreateDashaTimelineDto`: `partnerAChartId` + `partnerBChartId` (required,
must already be persisted charts — no inline birth data here), `mode?`,
`windowPreset` (required, `'1y' | '3y' | '7y'`), `anchorDate?` (`YYYY-MM-DD`,
defaults to today if omitted).

> **Not covered by REST**: compatibility **narrative** generation
> (`compatibilityNarrative`) is gRPC-only, via the SDK — there is no
> `/partner/compatibility/:id/narrative` route. See
> [vedic-sdk-integration.md §7](vedic-sdk-integration.md#7-rpc-reference).

### 4.4 Numerology — `/partner/numerology`

| Method | Path | Body | Notes |
|---|---|---|---|
| `POST` | `/partner/numerology` | `CalculateNumerologyDto` | Stateless compute-and-return — **no persistence, no customerId**. `201`. |

`CalculateNumerologyDto`: `fullName` (required, **Latin letters/spaces/
hyphens/apostrophes only** — non-Latin input like Vietnamese diacritics is
rejected, not transliterated), `day` (1–31), `month` (1–12), `year`
(1900–2100), `system?` (`'vedic' | 'western'`, defaults to `vedic`).

### 4.5 Interpretation history (read-only) — `/partner/interpretation`

Not part of the original SDK-vs-REST split documented in
vedic-sdk-integration.md — this surfaces **past** gRPC chat/deep-dive session
history over REST, for building a UI history list without re-streaming.

| Method | Path | Query | Notes |
|---|---|---|---|
| `GET` | `/partner/interpretation/sessions?customerId=` | `customerId` (required) | List interpretation sessions for that customer. `200` / `400` if missing / `404` if not owned. |
| `GET` | `/partner/interpretation/sessions/:sessionId/turns` | — | List turns (messages) for a session. `200` / `400` if missing / `404` if not owned. |

### 4.6 Panchanga (read-only, no customer/ownership scoping) — `/partner/panchanga`

Precomputed astronomical events/aspect-cycle lookups — no `customerId`
involved, just a time-range + timezone query. Paginated (`page` from 1,
`limit` default **20**, max **100**).

| Method | Path | Query | Notes |
|---|---|---|---|
| `GET` | `/partner/panchanga/events` | `from`, `to` (ISO 8601, required), `timezone?`, `planets?`, `excludePlanets?`, `eventTypes?` (comma-separated), `page?`, `limit?` | `200`. |
| `GET` | `/partner/panchanga/aspects` | Same shape plus `aspectingPlanets?`/`aspectedPlanets?`/`aspectTypes?`; **`to` − `from` is capped at 180 days** (`VAL-005` validation error beyond that) | `200`. Pagination is per deduped aspect cycle, not per raw row. |

Only read/query routes are partner-exposed — triggering a precompute scan is
admin/developer-only, not on this surface.

### 4.7 Pratyantardasha — `/partner/dasha/pratyantardasha`

`POST` computes the nine sub minor periods inside a known Antardasha window.
Authentication and per-key rate limiting follow §1. This calculation is
stateless and returns `201`; it does not need a customer ID or chart ID.

```json
{
  "antarPlanet": "Mercury",
  "antarStartDate": "2026-05-09",
  "antarEndDate": "2028-08-14",
  "mode": "western"
}
```

- `antarPlanet`, `antarStartDate`, and `antarEndDate` are required. Take them
  from the parent period's `planet`, `startDate`, and `endDate` fields.
- Planets: Sun, Moon, Mars, Mercury, Jupiter, Venus, Saturn, Rahu, Ketu,
  North Node, South Node. Both node aliases are accepted in either mode.
- Dates accept `YYYY-MM-DD` or ISO datetimes. The end must be strictly after
  the start. Invalid/missing/unknown fields return `400` / `VAL-001`.
- `mode` is optional: `vedic` by default; `western` returns North Node /
  South Node. Date boundaries remain unchanged by mode.

Response type:

```typescript
interface PratyantardashaResult {
  pratyantardasas: Array<{
    planet: string;
    startDate: string; // YYYY-MM-DD
    endDate: string;   // YYYY-MM-DD
  }>;
}
```

The array contains nine chronologically contiguous entries in the existing
Dasha order, starting with the parent planet and ending at its end date.
Date precision follows the existing engine's calendar-day output.

Lifelight calls this with `VedicRestClient.computePratyantardasha()` and
exposes `POST /api/v1/vedic/pratyantardasha` to authenticated users. That
first-party route accepts the same body, uses the server's partner key, and
returns `200` with periods at `data.pratyantardasas` in the normal API
envelope. Partner validation/quota failures retain HTTP `400`/`429`; timeouts
return `504`, and other upstream failures return `502`.

An existing chart supplies the parent at
`dasha.vimshottariDasha.mahadashas[].antardasas[]` (Vedic) or
`period.planetaryPeriods.majorPeriods[].subPeriods[]` (Western). Tier 3 is
obtained on demand, so existing chart snapshots can use this endpoint without
being recreated. Deploy the core route before the Lifelight consumer.

### 4.8 Vedic tips — `/partner/vedic-tips`

`GET` returns the shared editorial catalog, authenticated and throttled as in
§1. Send `Accept-Language: vi` or `en`; the existing Core locale resolver falls
back to English. There is no customer/chart parameter or persistence mutation.

```typescript
interface VedicTipsResponse {
  tips: Array<{ id: string; text: string }>;
}
```

The catalog contains twelve tips with stable IDs and order shared by VI/EN.
Core's partner contract records the source references. LifeLight calls
`VedicRestClient.getVedicTips(language)`, shares a catalog fetch per locale in
the weekly batch, and rotates deterministically by local calendar week. A
failed/invalid catalog does not consume the user's weekly marker; retry remains
possible until that scheduled local day ends. Tapping the tip opens Home.

Deploy this Core route before enabling the LifeLight catalog consumer. REST
continues to use `REST_TARGET_BASE_URL` and `PARTNER_API_KEY`; the gRPC SDK does
not provide this endpoint.

## 5. Keeping this in sync

There is no generated OpenAPI client or contract test lifelight can run
against core-vedic to catch drift here automatically. If core-vedic changes
this surface, lifelight only finds out by a REST call failing unexpectedly —
treat any new 400/404 on a previously-working call as a signal to check with
the core-vedic team before assuming it's a bug on lifelight's side.
