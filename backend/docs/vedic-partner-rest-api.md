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
| `POST` | `/partner/charts/:id/signatures/refresh` | — | Recompose and persist signatures from the saved chart facts, preserving ID/mode and the partner-safe result. `200` / `404` if missing or not owned by this key. |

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

Partner chart results also expose optional `meaning: { en: string, vi: string }`
on each major and sub-period. Vedic paths are
`dasha.vimshottariDasha.mahadashas[].meaning` and
`mahadashas[].antardasas[].meaning`; Western paths are
`period.planetaryPeriods.majorPeriods[].meaning` and
`majorPeriods[].subPeriods[].meaning`. Core supplies short Markdown paragraphs
with bold emphasis from the period lord's actual natal placement, sign, house
rulership and supported condition. Missing natal evidence leaves the field
absent. Both languages are returned together; preserve the Markdown verbatim.
Core enriches partner create/read/refresh responses, including older saved
charts, without changing dates or the existing period hierarchy. Lifelight's
`POST /home/lifemap/chart` reads the saved `birth_data.chart_result`
while `chart_result_expires_at` is in the future and `chart_result_language`
matches the selected content language. Lifelight keeps only the selected key
in each period meaning: `{ vi: "..." }` or `{ en: "..." }`. Its optional JSON
body accepts `language: "en" | "vi"` and `mode: "vedic" | "western"`.
Omitted language uses the saved account language, then English; omitted mode
uses the owned chart's mode. An explicit mode must match that chart or the
request returns `400 / VAL-001` before saving, including when the stored
snapshot is missing and Core supplies the chart. Content selection ignores
headers and the JWT's cached language.
A missing snapshot, null legacy expiry/language, elapsed expiry or language
mismatch fetches Core and atomically replaces the projection and language label
with a new seven-day expiry. Consent, rectification and explicit chart sync
stamp that same expiry. A changed chart/customer reference rejects a late
response; a concurrent fresh saved snapshot wins. A failed Core read leaves
the stored snapshot and expiry unchanged.

App request example (HTTP 200, for an owned Western chart):

```http
POST /api/v1/home/lifemap/chart
Authorization: Bearer <user-jwt>
Content-Type: application/json

{"language":"vi","mode":"western"}
```

Both body fields are optional. Unknown properties, including caller-supplied
`chartId`, `customerId` or owner IDs, return `400 / VAL-001` through the existing
validation pipe. The retained `GET /home/lifemap/chart` route supports existing
mobile clients and selects the saved account language only; it has no content
language or mode override.

New chart results contain `result.signatures`: **2–5** ordered, Core-owned natal
insights with matching Priest questions. Each item has `id`, `kind`
(`house_cluster`, `ascendant`, `ascendant_segment`, `relationship_pattern`, or
`house_influence`),
`evidence`, and `content.en` / `content.vi`, each containing `{ insight, question }`.
Evidence records the actual house/sign, chart bodies, controlling planets and
their conditions. Fresh identity cards combine ascendant, mansion and pada;
`ascendant_segment` remains accepted for older cards. Optional `energyCount`
and `specialAspects: [{ planet, fromHouse, houseCount, strength }]` preserve
Core's house-energy evidence. `planets` always contains literal occupants.
The mirrored contract is
[`PartnerChartSignature`](../src/modules/vedic/interfaces/chart-signature.interface.ts).

Core adds one energy unit per distinct influencing planet for exactly Mars 8,
Saturn 10, Jupiter 9, and Rahu / North Node -9 (backward). If any house reaches
three units, concentrations use that tier; otherwise they use two occupants or
one occupant plus a selected aspect. It combines personality evidence into one
identity card, keeps one work card across houses 6/10 and one partner card for
house 7, and selects at most four distinct house topics plus identity. If only
identity survives, a `house_influence` card uses an actual identity-controller
placement outside house 1 or a computed special influence to maintain two.
If all selected aspects converge on house 1, the second topic uses an influencing
planet's actual external placement, with truthful evidence for that source house.
Questions use everyday first-person language about the same factors within
500 characters. New/refreshed insights have no character cap and contain at
most five strengths and five challenges. They prioritize the primary sign/pada
meaning and special influences, followed by residents and the main controller
(identity puts its main controller before residents), then secondary controllers,
general mansion meaning and sign caution. Both `insight` and `question` contain only
everyday interpretations, without planet/sign names, numbered houses,
mansion/pada labels or technical ruler, aspect or condition terms. Core keeps
the underlying facts in `evidence` and turns conditions into practical modifiers
scoped to their own meaning. It uses the actual chart facts for each mode and
language. Lifelight preserves all selection, copy, kinds and evidence verbatim.

`insight` is Markdown with one `##` topic title and two short lists:
`**Strengths**` (1–5 bullets) and `**Challenges**` (1–5 bullets). Vietnamese
uses `Điểm mạnh` / `Thử thách`. Each bullet highlights its main keywords with
`**...**`. Each resident meaning has its own bullet unless already covered by
a controller. Core drops only complete lower-priority bullets after a section
fills, without padding to five or truncating characters, and preserves all evidence. It reserves the question's factor and attaches one practical
condition to each visible controller interpretation. Preserve these strings
and render Markdown at the display boundary. `question` remains plain chat text.
Existing snapshots may retain older formats or selection of bullets; explicit sync
obtains the current wording through Core's same-ID refresh endpoint.

Core generates both languages when computing the chart and retains signatures
in partner output and saved results. Lifelight stores the complete result in
`birth_data.chart_result` as one JSONB snapshot, including both signature
languages and signature evidence. Period meanings retain only the selected
language. Onboarding commits this snapshot with consent; rectification
and explicit sync replace it atomically. It selects Core's copy verbatim for
the selected language (body `language` on chart query/sync, otherwise the
account language, then English) and exposes an app-facing item as
`{ id, kind, evidence, insight, question }`:

| Lifelight surface | Response addition |
|---|---|
| `PATCH /onboarding`, `checkpoint: "consent"` | The existing raw auth session gains `signatures`. Known birth time produces the new chart's localized cards; journal onboarding returns `[]`. |
| `POST /home/lifemap/chart` | HTTP 200 `{ chartResult, signatures }`; optional JSON body `{ language, mode }` selects content language and validates the owned chart mode. Missing charts return `{ chartResult: null, signatures: [] }`. |
| `GET /home/lifemap/chart` | Compatibility read with the same response; uses the saved account language and chart mode. Headers do not override content selection. |
| `POST /home/lifemap/chart/sync` | JWT-protected explicit refresh; optional JSON body `{ language, mode }`, with bodyless requests retained. HTTP 200 returns the saved `{ chartResult, signatures }`. Language defaults to the saved account preference; mode defaults to the chart and must match when supplied. |

For example, `POST /api/v1/home/lifemap/chart/sync` accepts the same
`{"language":"vi","mode":"western"}` body as the read-through query. It
always refreshes Core's snapshot and rejects a conflicting mode before saving.

Legacy results without `signatures` yield `[]` on ordinary reads. Explicit sync
uses `POST /partner/charts/:id/signatures/refresh` with the user's saved chart
ID and an empty body. Core verifies ownership, regenerates from saved natal
facts, persists only the signature field and returns HTTP 200 with the same
partner-safe chart envelope. It refreshes old nonempty wording as well as absent
cards, preserving the ID, mode, birth data and placements. There is no
recreation, astronomical recalculation or bulk backfill. Deploy Core's additive
refresh route before the updated Lifelight client.

Core calls finish before the database lock is acquired. A transaction then locks
the user's birth row and checks that its chart/customer references still match;
changed references return `409 / RES-002` without overwriting a newer chart.
Missing references return `404 / RES-001`. Core REST failures, including an
unavailable refresh endpoint, return `503 / AI-001`. A mismatched response ID
or result outside the 2–5-signature contract also returns `503 / AI-001`. All
these failures preserve the prior local snapshot; complete local birth fields
are not required to refresh an existing Core chart.

Future backend features can reuse `BirthData.chartResult.signatures` directly;
there is no second signature column or locale-specific stored duplicate.

For future mobile integration, send a selected signature's `question` as
`message` to the existing `POST /conversations` endpoint, together with its
required `clientMessageId`, `mode`, `readingVoice`, and `language`. Questions fit
the existing 500-character limit. First-turn generation resolves the signed-in
user's saved customer/chart IDs; no client-provided chart ID or signature route
is needed. This change supplies the backend payload; displaying and tapping the
cards remains a later mobile task. See
[Chart signatures flow](../../docs/architecture/chart-signatures.md).

### 4.3 Compatibility — `/partner/compatibility`

| Method | Path | Body / Query | Notes |
|---|---|---|---|
| `POST` | `/partner/compatibility` | `CreateCompatibilityDto` (below) | Computes **and persists**. `201` / `400` if `customerId` missing / `404` if `customerId` or a chart id isn't found/owned. |
| `POST` | `/partner/compatibility/dasha-timeline` | `CreateDashaTimelineDto` | **Ephemeral, not persisted** — plain compute-and-return, chart-id-only. `201` / `404`. |
| `GET` | `/partner/compatibility?customerId=` | `customerId` (required) | List for that customer. `200` / `404`. |
| `GET` | `/partner/compatibility/:id` | — | `200` / `404`. |

`CreateCompatibilityDto`: `customerId` (required), `name?`, `mode?`
(`'vedic' | 'western'`), `language?` (content locale), `partnerA` / `partnerB` — each **either** a
`{ chartId }` referencing an already-persisted chart, **or** inline birth data
(`date`/`time`/`place`/`latitude`/`longitude`/`timezone?`/`gender`/
`sexualOrientation?`) — the two are mutually exclusive per partner and the API
rejects mixing them within one partner object.

Compatibility scores retain canonical `factor`, `vedicFactor`, `detail`, and
numeric scores. The response adds optional localized `factorLabel` and
`detailLabel` plus a `presentation` catalog for panel headings and astrological
names. Core persists canonical calculation data and adds the requested display
language at its response edge. Lifelight forwards the queued reading language
(account language or English fallback) to this request and stores the returned
structured result with the turn. Mobile decodes the explicit `vedicFactor`, or
canonical Vedic `factor` when `vedicFactor` is missing/null, using its existing
factor enum and ARB labels. It renders `detailLabel ?? detail`. Saved readings without display fields
remain readable; this change does not backfill their original language.

`CreateDashaTimelineDto`: `partnerAChartId` + `partnerBChartId` (required,
must already be persisted charts — no inline birth data here), `mode?`,
`windowPreset` (required, `'1y' | '3y' | '7y'`), `anchorDate?` (`YYYY-MM-DD`,
defaults to today if omitted), and `language?` (content locale string).

Core normalizes regional language values to their supported base (`vi-VN` → `vi`)
and falls back to English for missing/unsupported values. Supported bases are
`vi`, `en`, `es`, `zh`, `fr`, `de`, `pt`, `ja`, `ko`, `ru`, `it`, `ar`, `hi`,
`th`, `id`, `nl`, `pl`, and `tr`. Both modes retain the existing Vedic scoring;
Western changes the displayed terminology.

Every newly computed timeline point includes `meaning: string`: a localized
explanation of the actual supporting and opposing astrological contributors.
It is separate from `events[].detail` and should be rendered before event
details. Lifelight forwards the authenticated content language when submitting
a new Synastry turn and preserves the returned meaning in the existing timeline
JSONB snapshot. Full-access responses include it; sealed/locked responses retain
their existing content restrictions. Mobile treats missing/null meanings in old
saved readings as absent and hides blank paragraphs. Existing turn reuse and saved
reading content are unchanged; this integration does not backfill old readings.

> **Not covered by REST**: compatibility **narrative** generation
> (`compatibilityNarrative`) is gRPC-only, via the SDK — there is no
> `/partner/compatibility/:id/narrative` route. See
> [vedic-sdk-integration.md §7](vedic-sdk-integration.md#7-rpc-reference).

### 4.4 Numerology — `/partner/numerology`

| Method | Path | Body | Notes |
|---|---|---|---|
| `POST` | `/partner/numerology` | `CalculateNumerologyDto` | Stateless compute-and-return — **no persistence, no customerId**. `201`. |

Body: integer `day` (1–31), `month` (1–12), `year` (1900–2100), optional
`fullName`, `mode` (`'vedic' | 'western'`, default `vedic`), and `language`
(`'en' | 'vi'`, default `en`). Send content language in the **body**;
`Accept-Language` does not select Numerology content. `system` is no longer
accepted on either surface; request and response use `mode`.

Core accepts Latin letters, spaces, hyphens and apostrophes in `fullName`.
Omitting the name, passing null or a blank string returns no `name` group.
Lifelight's `VedicRestClient.calculateNumerology()` uses the existing
`REST_TARGET_BASE_URL`, `PARTNER_API_KEY` and `VEDIC_REST_TIMEOUT_MS`; it does
not require a customer/chart ID or create a stored report.

Lifelight exposes **`POST /api/v1/vedic/numerology`** with an end-user JWT,
returning HTTP **200** in its standard `{ success, message, data }` envelope.
The controller sends the server's partner key upstream, not the user's token.
It trims names, removes Vietnamese accents and maps `Đ/đ` to `D/d` before
calling Core; remaining unsupported characters return `400 / VAL-001`.
For example, `Đặng Thị Hồng` becomes `Dang Thi Hong`. A missing/null mode or
language uses the defaults above, independently of profile/header language.

```sh
curl "$LIFELIGHT_BASE_URL/api/v1/vedic/numerology" \
  -H "Authorization: Bearer $USER_JWT" \
  -H 'Content-Type: application/json' \
  -d '{"day":23,"month":8,"year":1989,"mode":"vedic","language":"vi"}'
```

`data` has `mode`, `language`, `birth`, `life`, `weekday`, and optional `name`.
The complete response contract lives in
[`numerology.interface.ts`](../src/modules/vedic/interfaces/numerology.interface.ts).
Each group includes localized `title`, `planetLabel` and ordered `sections`;
weekday also includes `weekdayLabel`. A section has stable `id`, localized
`title`, and exactly one content form: `paragraphs: string[]`, `items: string[]`,
or `metrics: { id, label, value }[]`. Render the returned sections in order and
only render a name group when present. Canonical IDs, numbers, `planet` and
`weekday` are preserved unchanged. Legacy descriptive fields remain available.

Invalid body/unknown fields return `400 / VAL-001`; upstream partner limits
return `429 / QUOTA-001`. Partner authentication and other upstream failures
return `502 / SRV-001`; timeout returns `504 / SRV-001`. Error text uses
Lifelight's normal i18n behavior. The body language only selects reading content.
See [the runtime flow](../../docs/architecture/partner-numerology.md).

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
Authentication and per-key rate limiting follow §1. It returns `201` and writes
no persistent state. Optional `chartId` adds personalized meanings by reading
a chart owned by the calling partner key; omitting it retains the original
calculation-only response.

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
- `mode` is optional: with `chartId`, omission uses the saved chart's mode,
  and an explicit conflicting mode returns `400` / `VAL-001`. Without
  `chartId`, the stateless calculation defaults to `vedic`. `western` returns
  North Node / South Node. Date boundaries remain unchanged by mode.
- `chartId` is an optional UUID on the Core partner API. Core checks ownership
  before reading natal facts; an unavailable or foreign chart returns `404`.
  It is supplied by Lifelight's backend for the authenticated account, and is
  not accepted in the public Lifelight request body.

With `chartId`, Core requires the canonical `antarPlanet` and both boundary
instants to match a saved Antardasha exactly, under Vedic
`dasha.vimshottariDasha.mahadashas[].antardasas[]` or Western
`period.planetaryPeriods.majorPeriods[].subPeriods[]`. A wrong lord, changed
bound, subrange, off-hour instant or missing saved period tree returns
`400 / VAL-001` before calculation or Praty meaning generation. Equivalent date/ISO
representations are accepted: `2026-05-09`, `2026-05-09T00:00:00Z` and
`2026-05-09T07:00:00+07:00` identify the same instant. Core uses the saved child
lord/dates and its verified major lord. The chartless calculation-only path
continues to accept a positive supplied window.

Response type:

```typescript
interface PratyantardashaResult {
  pratyantardasas: Array<{
    planet: string;
    startDate: string; // YYYY-MM-DD
    endDate: string;   // YYYY-MM-DD
    meaning?: { en: string; vi: string }; // Core-owned Markdown
  }>;
}
```

The array contains nine chronologically contiguous entries in the existing
Dasha order, starting with the parent planet and ending at its end date.
Date precision follows the existing engine's calendar-day output. Personalized
Praty meanings name the current lord, the verified Antardasha lord and the
enclosing major-period lord in both languages. Natal house/sign, ruled houses
and conditions still come from the current period lord in that person's chart;
missing natal placement leaves `meaning` absent.

Lifelight calls this with `VedicRestClient.computePratyantardasha()` and
exposes `POST /api/v1/vedic/pratyantardasha` to authenticated users. That
first-party route requires `antarPlanet`, `antarStartDate` and `antarEndDate`,
and accepts optional `language: "en" | "vi"` and `mode: "vedic" | "western"`
in the JSON body. It resolves `BirthData.chartId` with the signed-in
user's ownership filter, uses the server's partner key, and
returns `200` with periods at `data.pratyantardasas` in the normal API
envelope. Core returns bilingual Markdown; Lifelight stores and returns only
`meaning: { en?: string; vi?: string }` with the single selected language key,
interpreted within its parent Antardasha. Body language selects the projection;
omission uses the saved account language, then English. Content headers are
ignored. Omitted mode uses the owned chart mode when available; the legacy
calculation-only path without a chart defaults to `vedic`. A conflicting
explicit mode returns `400 / VAL-001` before a cache write. Unknown body properties and
client-supplied chart/customer/owner IDs also return `400 / VAL-001`.

```json
{
  "antarPlanet": "Mercury",
  "antarStartDate": "2026-05-09",
  "antarEndDate": "2028-08-14",
  "language": "vi",
  "mode": "western"
}
```

Body language is a Lifelight projection input; Core still returns bilingual
meanings. The selected result is persisted in
`notification_period_caches` for seven days. Fresh requests in the same
language read this DB cache; a miss, expiry or
language mismatch calls Core and saves before returning. Locale is stored in
`notification_period_caches.language` rather than added to the persistent key.
A successful switch replaces the same parent-window record and removes the
account's other-language period-cache rows. In-flight requests are separated
by requested language. Failed fetches preserve the previous projection.
Personalized keys include the account, owned chart, chart snapshot expiry,
mode and parent window, so changing/syncing a chart selects a new cache entry.
Cache contract version 4 invalidates older personalized results, ensuring the
next query reaches Core's saved-parent validation before caching a new result.
Signature content remains bilingual; only period meanings use this projection.
Owned entries have a cascading user FK and participate in account erasure.
Active-account and source checks prevent obsolete responses being saved.
Accounts with no saved chart retain the original calculation-only request and
response, reused through null-owner shared cache entries.
Partner validation/quota failures retain HTTP `400`/`429`; timeouts
return `504`, and other upstream failures return `502`.

An existing chart supplies the parent at
`dasha.vimshottariDasha.mahadashas[].antardasas[]` (Vedic) or
`period.planetaryPeriods.majorPeriods[].subPeriods[]` (Western). Tier 3 is
obtained on demand, so existing chart snapshots can use this endpoint without
being recreated. Deploy the core route before the Lifelight consumer.

### 4.8 Vedic tips with mode-specific terminology — `/partner/vedic-tips`

`GET` returns the shared editorial catalog, authenticated and throttled as in
§1. Send `Accept-Language: vi` or `en`; the existing Core locale resolver falls
back to English. Optional query `mode=vedic|western` selects the terminology;
omitting it preserves the Vedic catalog for existing callers. Invalid or repeated
modes return `400` / `VAL-001`. There is no customer/chart parameter or persistence
mutation.

```typescript
interface VedicTipsResponse {
  tips: Array<{ id: string; text: string }>;
}
```

Both modes contain the same twelve Vedic facts, stable IDs and order shared by
VI/EN. Western wording translates Sanskrit terms into accessible meanings while
preserving the sidereal zodiac, lunar mansions and life-period system; it does
not use an independent Western knowledge set.
Core's partner contract records the source references. LifeLight calls
`VedicRestClient.getVedicTips(language, mode)` using the user's saved
`conversationMode` (default `western`), shares a catalog fetch per mode/locale in
the weekly batch, and rotates deterministically by local calendar week. A
failed/invalid catalog does not consume the user's weekly marker; retry remains
possible until that scheduled local day ends, and a failed Western catalog does
not block Vedic recipients. The intent captures the mode in its delivery context;
dispatch and the worker cancel a stale tip after the profile mode changes.
The existing `vedic-tip` notification type and Home tap action remain compatible.

Deploy the mode-aware Core route before this LifeLight scheduler change: older
Core releases ignore the new query and only serve Sanskrit terminology. REST
continues to use `REST_TARGET_BASE_URL` and `PARTNER_API_KEY`; the gRPC SDK does
not provide this endpoint.

### 4.9 Basic info — `/partner/basic-info/*`

Four independent introductory catalogs are available for both `vedic` and
`western` modes. Astara maintains local catalogs in all 18 app languages. These
endpoints read no customer/chart and return no enrichment or generated interpretation.

**LifeLight ownership (2026-10-20):** the app routes below now read bundled
backend i18n datasets through `VedicBasicInfoService`, not Core REST or the SDK.
The core routes remain listed for upstream reference only; `VedicRestClient`
no longer contains basic-info forwarding methods.

| GET core reference route (prefix `/api/v1`) | GET local LifeLight route (prefix `/api/v1`) | IDs and complete count |
| --- | --- | --- |
| `/partner/basic-info/houses` | `/vedic/basic-info/houses` | Integers 1–12; 12 houses |
| `/partner/basic-info/signs` | `/vedic/basic-info/signs` | Integers 1–12, Aries → Pisces; 12 signs |
| `/partner/basic-info/planets` | `/vedic/basic-info/planets` | `sun`, `moon`, `mars`, `mercury`, `jupiter`, `venus`, `saturn`, `rahu`, `ketu`; 9 planets |
| `/partner/basic-info/mansions` | `/vedic/basic-info/mansions` | Integers 1–27, Ashwini → Revati; 27 mansions |

All four require `mode=vedic|western`. Omit `ids` for the whole catalog, or
send CSV (`ids=4,1,4`), repeated keys (`ids=4&ids=1&ids=4`), or a mixture.
The response removes duplicate IDs and preserves first appearance order, so
these examples return `[4,1]`. A selected mansion always includes all four
segments in order 1–4. No pagination is needed for these finite catalogs.
Empty filters, invalid tokens/types, fractional/scientific numeric tokens,
unknown/out-of-range IDs, missing/invalid/repeated mode and unknown query
fields return `400`; no invalid ID is silently skipped. ID whitespace is trimmed.

Core accepts the partner Bearer key and `Accept-Language`; English is the
fallback, with `vi`/`vi-VN` resolving to Vietnamese. LifeLight requires an
end-user JWT, validates before local catalog lookup, and selects a valid stored
user language first (any supported app locale), then the resolved request
language, then `en`.
The singleton `VedicBasicInfoService` caches complete source catalogs by
`mode:language` (36 entries maximum). House, sign, planet and mansion reads
share each source; filters never replace it. Fresh items/segment arrays are
built per response. No partner key, SDK, network call or Core fallback is used.

```typescript
interface BasicInfoCatalog<T extends BasicInfoItem = BasicInfoItem> {
  mode: 'vedic' | 'western';
  language: 'en' | 'vi' | 'de' | 'es' | 'fr' | 'hi' | 'ja' | 'ko' | 'nl'
    | 'pl' | 'pt' | 'ru' | 'th' | 'tr' | 'zh' | 'it' | 'ar' | 'id';
  items: T[];
}
interface BasicInfoItem {
  id: number | string;
  name: string;
  meaning: string;
}
interface BasicInfoMansion extends BasicInfoItem {
  id: number;
  segments: Array<{ number: 1 | 2 | 3 | 4; meaning: string }>;
}
```

Core returns the catalog directly with `200`. LifeLight's existing interceptor
wraps it exactly once in `{ success: true, message: 'OK', data: catalog }`.
Each item contains only the fields above; ID types remain numeric for houses,
signs and mansions, and strings for planets. IDs are stable across modes and
languages. Western names for `rahu`/`ketu` are North Node/South Node, translated
as Nút Bắc/Nút Nam. All 27 mansion names retain their canonical Sanskrit spelling
in both modes and every locale, with a translated symbolic meaning in parentheses.
Mansion 1 is `Ashwini (Healing & Renewal)` in English and
`Ashwini (Chữa lành & Đổi mới)` in Vietnamese; its stable ID remains `1`.

Example core call for Western node meanings:

```sh
curl -G "$REST_TARGET_BASE_URL/partner/basic-info/planets" \
  -H "Authorization: Bearer $PARTNER_API_KEY" \
  -H 'Accept-Language: en' \
  --data-urlencode 'mode=western' \
  --data-urlencode 'ids=rahu,ketu,rahu'
```

Example app call and observed response (user language unset or Vietnamese):

```sh
curl -G "$LIFELIGHT_BASE_URL/api/v1/vedic/basic-info/mansions" \
  -H "Authorization: Bearer $USER_JWT" \
  -H 'Accept-Language: vi' \
  --data-urlencode 'mode=vedic' \
  --data-urlencode 'ids=1'
```

```json
{
  "success": true,
  "message": "OK",
  "data": {
    "mode": "vedic",
    "language": "vi",
    "items": [
      {
        "id": 1,
        "name": "Ashwini",
        "meaning": "Ashwini tượng trưng cho khởi đầu nhanh, sự ứng biến và mong muốn khôi phục sức sống. Chủ đề cơ bản là chủ động giúp ích mà vẫn giữ sự chú tâm, tránh quá vội vàng.",
        "segments": [
          {
            "number": 1,
            "meaning": "Pada 1: Sự chủ động nhanh tạo đà cho khởi đầu mới. Lắng nghe trước khi hành động giúp nhiệt huyết trở thành hỗ trợ hữu ích."
          },
          {
            "number": 2,
            "meaning": "Pada 2: Nhịp độ vững vàng tạo nền đáng tin cậy cho nỗ lực mới. Sự kiên nhẫn giúp khởi đầu nhiều hứa hẹn phát triển thành giá trị thực tế."
          },
          {
            "number": 3,
            "meaning": "Pada 3: Sự tò mò giúp tìm ra cách tiếp cận hữu ích. Giao tiếp rõ ràng biến ý tưởng nhanh thành các bước người khác có thể cùng thực hiện."
          },
          {
            "number": 4,
            "meaning": "Pada 4: Sự quan tâm khiến khởi đầu mới trở nên an tâm hơn. Nhận biết cảm xúc giúp tinh thần chủ động đáp ứng nhu cầu của những người liên quan."
          }
        ]
      }
    ]
  }
}
```

LifeLight's global filter preserves its error envelope
`{ success: false, message, data: null, error: { code, fields: {} } }`.
Local validation is `400`/`VAL-001`; missing/invalid app JWT is
`401`/`AUTH-001`; an unexpected internal error reaches the global
`500`/`SRV-001` filter. The local routes no longer produce Core partner-quota,
network or timeout errors (`502`/`504`). Existing app-wide throttling is unchanged.

LifeLight content lives in
`backend/src/i18n/{en,vi}/basic-info-{vedic,western}.json`, copied unchanged
from the four supplied `docs/basic-info-{mode}-{language}.json` datasets:
60 main meanings and 108 segment meanings per mode/locale. Nest's existing
i18n asset rule packages them into `dist/i18n`; runtime does not read `docs/`
or the old `knowledge` namespaces. The source cache lasts until backend process
restart, so deploy/restart LifeLight after updating these files. Core deployment,
new environment configuration and DB migrations are not needed for these routes.
See [Life Map basic-info runtime flow](../../docs/architecture/lifemap-chart-detail-flow.md#backend-local-basic-info-catalogs).

### 4.10 Film sky ephemeris — `/partner/ephemeris/sky`

The app sends `POST /api/v1/vedic/sky-ephemeris` with its Bearer JWT. The Astara
gateway uses its configured partner key to call `POST /api/v1/partner/ephemeris/sky`.
Both routes require the same JSON body.

| Field | Rule |
| --- | --- |
| `atUtcMs` | Integer Unix milliseconds, from `1800-01-02T00:00:00.000Z` through `2399-12-31T23:59:59.999Z` inclusive |
| `includeTimeline` | Boolean. Use `false` for one exact sample or `true` for six-hour samples up to 14 days either side of the exact instant |

The batch includes the requested instant and any clipped range endpoint. It
contains at most 113 samples. Core returns an HTTP 200 object with
`frame: "geocentric-ecliptic"`, `zodiac: "lahiri"` and `samples` in ascending UTC
order. Each sample contains `utcMs` and twelve `bodies` entries with `planet`,
`longitudeDeg`, `latitudeDeg`, `distanceAu` and `longitudeSpeedDegPerDay`.
Body codes are `Sun`, `Moon`, `Mercury`, `Venus`, `Mars`, `Jupiter`, `Saturn`,
`Uranus`, `Neptune`, `Pluto`, `Rahu` and `Ketu`. Rahu is the mean lunar node.
Ketu is opposite Rahu.

Astara wraps success in `{ success: true, message: "OK", data }`. Invalid input
returns 400 and invalid app authentication returns 401. Astara relays partner
quota exhaustion as 429, ephemeris unavailability or capacity exhaustion as 503,
and a Core REST timeout as 504. After a 503, Film keeps the last loaded samples
and offers a retry. Other upstream HTTP failures map to 502. [Film runtime flow](../../docs/architecture/film-tab-webview.md#sky-time-and-positions)

### 4.11 Film Upcoming Events

The app calls `GET /api/v1/home/upcoming-transits?atUtcMs=<integer>&language=vi`
with its Bearer JWT. The UTC range matches Sky. Film uses Vietnamese for `vi`
and English for other interface locales. The response envelope contains:

| Field | Contents |
| --- | --- |
| `asOf` | ISO UTC instant matching the requested millisecond |
| `sky` | One geocentric Lahiri sample with `utcMs` and `bodies` |
| `cards` | Up to 20 Rework cards with `id`, `masterTitle`, `sortAtUtc`, ordered `topics`, and optional `timing`, `milestones`, `eventType`, `house` and `scene` |
| `empty` | `true` when there are no Rework cards, including when the account has no saved chart |

Astara resolves the caller's saved chart and requests Core's 30-day Upcoming
window with a 14-day lookback anchored to the chosen instant. The Core
`asOfUtc` and exact Sky sample must match the requested time. A mismatch
returns 503 so Film can retry without losing its previous deck. A request
without `atUtcMs` uses the existing Home response and cache.

Film serves cards with a master title and at least one topic. Its topics use
the Home topic schema and follow Core's order.

`timing` is Core's lifecycle at the requested instant and uses the same values
as Home: `just_happened`, `ongoing`, and `future`. Older gateways omit it.

`milestones` uses the Home detail shape with `entryAtUtc`, `exactAtUtc`,
`exitAtUtc`, and `earlierMilestoneMissing`. Each date is a UTC timestamp or
`null` when Core has no record. Older gateways can omit the object. Film
leaves missing detail dates blank and uses `scene` for playback timestamps.

`eventType` is the Core Rework event code. `house` is the natal house used by
the Story topics. `scene` uses canonical body IDs and recorded UTC milestones.
An ingress can include `fromSign` and `toSign`. Moon phases and eclipses include
the Sun and Moon, with `eclipseSubtype` when recorded. Combustion can include
the Sun and Core's `combustDirectOrbDeg` and `combustRetrogradeOrbDeg` limits.
A directed Rahu → Mars aspect at reverse house 9 has a signed `targetAngleDeg`
of `-240`. The source Story remains readable whenever a scene is unavailable.

The Astara backend pins `public-vedic-sdk@0.3.2` from the npm registry. The build
installs it through `npm ci` using the tarball and integrity recorded in the lockfile.

## 5. Keeping this in sync

There is no generated OpenAPI client or contract test lifelight can run
against core-vedic to catch drift here automatically. If core-vedic changes
this surface, lifelight only finds out by a REST call failing unexpectedly —
treat any new 400/404 on a previously-working call as a signal to check with
the core-vedic team before assuming it's a bug on lifelight's side.
