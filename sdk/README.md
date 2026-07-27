# @hungtq/vedic-sdk

A Node.js / TypeScript client SDK for the **Vedic interpretation gRPC API**
(`core_vedic.interpretation.v1.InterpretationChatService`). It lets a
third-party backend talk to the interpretation engine over gRPC using a
partner **API key** — realtime chat, topic deep-dives, compatibility
narratives, daily guidance, birth-time rectification, and an LLM-free cusp
check.

> The SDK ships **only** the wire contract + a typed client. No knowledge-base
> files, prompts, dignity/Bala logic, or chart-compute logic ever leave the
> server (the IP-boundary invariant).

---

## Table of contents

- [Overview](#overview)
- [Requirements](#requirements)
- [Installation](#installation)
- [Authentication](#authentication)
- [Quick start](#quick-start)
- [Core concepts](#core-concepts)
- [Client construction](#client-construction)
- [API reference](#api-reference)
  - [`chat`](#chat) · [`deepDive`](#deepdive) · [`compatibilityNarrative`](#compatibilitynarrative)
  - [`dailyGuidance`](#dailyguidance) · [`rectifyBirthTime`](#rectifybirthtime)
  - [`checkCusp`](#checkcusp) · [`listPersonas`](#listpersonas)
- [Events reference](#events-reference)
- [Error handling](#error-handling)
- [Types reference](#types-reference)
- [Complete examples](#complete-examples)
- [Connection notes](#connection-notes)
- [Versioning & compatibility](#versioning--compatibility)
- [Development](#development)

---

## Overview

The interpretation engine exposes one gRPC service with seven RPCs. The SDK
maps each to a typed TypeScript call:

| RPC | Kind | Returns | Purpose |
|---|---|---|---|
| `Chat` | server-stream | `AsyncIterable<ChatEvent>` | Free-form realtime Q&A about a chart |
| `DeepDive` | server-stream | `AsyncIterable<DeepDiveEvent>` | Structured deep-dive on one topic |
| `CompatibilityNarrative` | server-stream | `AsyncIterable<DeepDiveEvent>` | Couple-compatibility narrative for a saved pair |
| `DailyGuidance` | server-stream | `AsyncIterable<DeepDiveEvent>` | Daily muhurta (timing) guidance |
| `RectifyBirthTime` | server-stream | `AsyncIterable<RectificationEvent>` | Multi-turn Q&A to narrow an unknown birth time |
| `CheckCusp` | unary | `Promise<CheckCuspResponse>` | LLM-free check: is a known time cusp-ambiguous? |
| `ListPersonas` | unary | `Promise<PersonaSummary[]>` | Static catalog of agent voices |

Streaming RPCs yield typed events; unary RPCs resolve once. Every call
attaches your API key as `authorization: Bearer <apiKey>` gRPC metadata.

## Requirements

- **Node.js 18+** (LTS recommended; developed on Node 24).
- An **API key** issued by an admin (see [Authentication](#authentication)).
- Network reachability to the engine's gRPC port (default **50051**).

## Installation

### From a registry (when published)

```bash
npm install @hungtq/vedic-sdk
# or: npm install / pnpm add @hungtq/vedic-sdk
```

### From a local checkout (monorepo / private use)

The package is `private: true`, so for internal apps you can install it
straight from the folder. **Build it first** (`dist/` is gitignored and is
what `main` points at):

```bash
cd sdk && npm install && npm run build
# then in your app:
npm install file:../path/to/sdk
```

> `file:` installs a **copy**. After changing SDK source, re-run
> `npm run build` in `sdk/` and `npm install` in your app to refresh the copy.

### TypeScript

Types ship in the package (`dist/*.d.ts`). No extra `@types` needed. The SDK
is CommonJS (`"main": "dist/index.js"`).

```typescript
import { JyotishClient } from '@hungtq/vedic-sdk';
```

## Authentication

Every call is authenticated with a partner API key.

- **Format:** `sk_live_<48 hex chars>` (e.g. `sk_live_3f0a9b…`).
- **Issued by an admin** via the backend's `developer-keys` REST endpoint. The
  raw key is shown **once** at creation; only a non-reversible prefix is stored
  afterwards. Treat it like a password.
- **How it's sent:** `authorization: Bearer <apiKey>` gRPC metadata — the SDK
  attaches this automatically on every call. You never handle metadata.
- **Validation:** the backend looks the key up by its SHA-256 hash and rejects
  revoked/unknown keys with gRPC `UNAUTHENTICATED` (mapped to
  [`JyotishAuthError`](#error-handling) by the SDK).

```typescript
const client = new JyotishClient(process.env.VEDIC_API_KEY!, {
  host: 'api.example.com',
  port: 50051,
});
```

## Quick start

A first chat turn — `customerId` resolves the subject's persisted chart:

```typescript
import { JyotishClient } from '@hungtq/vedic-sdk';

const client = new JyotishClient(process.env.VEDIC_API_KEY!, {
  host: 'localhost',
  port: 50051,
});

for await (const event of client.chat({
  customerId: 'cust-1',
  message: 'Sự nghiệp của tôi thế nào?',
  mode: 'vedic',
  language: 'vi',
  personaId: 'digital-soulmate',
  responseLength: 'long',
})) {
  switch (event.kind) {
    case 'session_started':
      console.log('session:', event.event.sessionId); // cache this!
      break;
    case 'status':
      console.log(`[${event.event.label}]`); // reading_chart | synthesizing | …
      break;
    case 'text_delta':
      process.stdout.write(event.event.content); // incremental markdown
      break;
    case 'reasoning_delta':
      // optional: the model's chain-of-thought (forwarded verbatim)
      break;
    case 'error':
      console.error(event.event.code, event.event.message);
      break;
    case 'done':
      console.log('\ntokens:', event.event.tokenUsage);
      break;
  }
}
```

## Core concepts

### Streaming vs unary

- **Streaming RPCs** (`chat`, `deepDive`, `compatibilityNarrative`,
  `dailyGuidance`, `rectifyBirthTime`) return an `AsyncIterable<TEvent>`. Use
  `for await…of` to consume events as they arrive. A stream **throws** a typed
  [`JyotishError`](#error-handling) on transport/auth failure — wrap iteration
  in `try/catch` if you need to convert that to your own error shape.
- **Unary RPCs** (`checkCusp`, `listPersonas`) return a `Promise<T>` that
  **rejects** with a `JyotishError` on failure.

### Session lifecycle (first turn vs follow-up)

`chat`, `deepDive`, and `rectifyBirthTime` are **session-based**:

1. **First turn** — omit `sessionId`. Provide the identifying fields (e.g.
   `customerId` for chat/deep-dive; birth data for rectification). The backend
   starts a session and the stream emits a `session_started` event carrying
   `sessionId`. **Cache it** on your side.
2. **Follow-up turns** — resend `sessionId`. The backend reuses the session's
   already-resolved identity, so you omit `customerId` / birth data.

```typescript
// follow-up turn — sessionId only, no customerId
for await (const event of client.chat({ sessionId, message: 'Còn về tài chính?' })) {
  // ...
}
```

`compatibilityNarrative`, `dailyGuidance`, `checkCusp`, and `listPersonas` are
**single-shot** — no session.

### Modes & languages

- **`mode`** — `'vedic'` (default) or `'western'`. Selection is orthogonal to
  persona; every persona has both variants.
- **`language`** — any language code (default `'vi'`). Drives the output
  language of the narrative.

### The `customerId` prerequisite (important)

`chat`, `deepDive`, and `dailyGuidance` take a **`customerId`**, not raw birth
data — the engine resolves the subject from their latest **persisted chart**.
Before your first streaming call you must therefore create a customer + chart
once, via the backend's **partner REST API** (plain HTTP, same Bearer key). The
SDK intentionally covers only the gRPC streaming surface; the bootstrap is REST:

```bash
# 1) Create a customer -> { "id": "cust-…" }
curl -X POST https://api.example.com/api/v1/partner/customers \
  -H "Authorization: Bearer $VEDIC_API_KEY" -H "Content-Type: application/json" \
  -d '{ "name": "Jane Doe", "gender": "female" }'

# 2) Create + persist their chart (computes & stores it) -> { "id": "chart-…" }
curl -X POST https://api.example.com/api/v1/partner/charts \
  -H "Authorization: Bearer $VEDIC_API_KEY" -H "Content-Type: application/json" \
  -d '{ "customerId": "cust-…", "date": "1990-05-21", "time": "14:30:00",
        "place": "Hanoi", "latitude": 21.0285, "longitude": 105.8542,
        "timezone": "Asia/Ho_Chi_Minh", "gender": "female" }'
```

The `id` from step 1 is the `customerId` you pass to the SDK. For
`compatibilityNarrative`, first create a pair via
`POST /api/v1/partner/compatibility` and pass its `id` as `compatibilityId`.

> Coordinates (`latitude`/`longitude`) and `timezone` are resolved client-side
> — the backend does not geocode. Send them when creating the chart.

### Personas

The agent's voice. Unrecognized/empty values fall back to `digital-soulmate`.

| `personaId` | Voice |
|---|---|
| `digital-soulmate` *(default)* | A calm, reflective mirror — translates symbolism into relatable language |
| `classical-jyotishi` | Professional, image-rich expert fluent in classical terminology |
| `practical-coach` | Direct, action-oriented, plain-spoken |
| `poetic-storyteller` | Image-rich, narrative, poetic register |
| `warm-friend` | Casual, intimate, conversational — like a close friend |
| `beginner-friendly` | Explains every astrological term the first time it's used |

Call [`listPersonas()`](#listpersonas) to fetch the live catalog (labels +
descriptions) for rendering a picker.

## Client construction

```typescript
new JyotishClient(apiKey: string, opts: JyotishClientOptions)
```

### `JyotishClientOptions`

| Option | Type | Required | Description |
|---|---|---|---|
| `host` | `string` | yes | gRPC authority. Bare host (`localhost`), `host:port`, or a full `http(s)://…` URL (see [Connection notes](#connection-notes)). |
| `port` | `number` | no | Port when `host` is a bare host. Ignored for a full-URL host. |
| `useTls` | `boolean` | no | Force TLS for a bare host (e.g. `host:443` over TLS). Default `false`. |
| `protoPath` | `string` | no | Override the proto path (testing/fixtures). Defaults to the bundled copy. |

The client constructs one gRPC channel at construction time and reuses it for
all calls. Create one instance per app/process and share it.

## API reference

All streaming methods return `AsyncIterable<…Event>`; the two unary methods
return `Promise<…>`. Optional fields are omitted from the wire when `undefined`.

---

### `chat`

Free-form realtime Q&A about a subject's chart.

```typescript
client.chat(request: ChatRequest): AsyncIterable<ChatEvent>
```

**`ChatRequest`**

| Field | Type | Notes |
|---|---|---|
| `sessionId?` | `string` | Omit on the first turn; resend on follow-up turns. |
| `customerId?` | `string` | Required on the first turn (resolves the latest chart). Omit on follow-up. |
| `message` | `string` | The user's question / follow-up. |
| `mode?` | `'vedic' \| 'western'` | Default `vedic`. |
| `language?` | `string` | Default `vi`. |
| `responseLength?` | `'short' \| 'medium' \| 'long'` | Soft hint; default `long`. |
| `personaId?` | [`PersonaId`](#personas) | Default `digital-soulmate`. |
| `currentTimezone?` | `string` | IANA tz (e.g. `America/New_York`) — the subject's current-living tz; falls back to birth tz. First turn only. |

Yields [`ChatEvent`](#events-reference). The terminal `done` event carries
`tokenUsage` (and optional `usageDetails` with cost/cache/reasoning breakdown).

---

### `deepDive`

A structured deep-dive on one topic; returns streamed markdown.

```typescript
client.deepDive(request: DeepDiveRequest): AsyncIterable<DeepDiveEvent>
```

**`DeepDiveRequest`**

| Field | Type | Notes |
|---|---|---|
| `sessionId?` | `string` | Omit first turn; resend to continue. |
| `customerId?` | `string` | Required on the first turn. Omit on follow-up. |
| `topic` | `string` | One of the valid topics below. |
| `mode?` / `language?` / `personaId?` / `currentTimezone?` | — | Same semantics as `chat`. |

**Valid topics** (the backend whitelists these server-side):

`summary` · `career` · `finance` · `relationship` · `health` · `exploration`
· `family` · `forecast` · `remedy`

Yields [`DeepDiveEvent`](#events-reference).

---

### `compatibilityNarrative`

Streams the couple-compatibility narrative for an already-created pair.
**Single-shot** (no session).

```typescript
client.compatibilityNarrative(request: CompatibilityNarrativeRequest): AsyncIterable<DeepDiveEvent>
```

**`CompatibilityNarrativeRequest`**

| Field | Type | Notes |
|---|---|---|
| `compatibilityId` | `string` | **Required** — id from `POST /partner/compatibility`. |
| `mode?` / `language?` / `personaId?` | — | Same as above. |
| `customerId?` | `string` | Optional link to an existing customer. |

Yields [`DeepDiveEvent`](#events-reference).

---

### `dailyGuidance`

Streams the daily muhurta (timing) guidance narrative. **Single-shot**.

```typescript
client.dailyGuidance(request: DailyGuidanceRequest): AsyncIterable<DeepDiveEvent>
```

**`DailyGuidanceRequest`**

| Field | Type | Notes |
|---|---|---|
| `customerId` | `string` | **Required** — resolves the latest chart for this customer. |
| `mode?` / `language?` / `personaId?` / `currentTimezone?` | — | Same as above. |

Yields [`DeepDiveEvent`](#events-reference).

---

### `rectifyBirthTime`

Multi-turn Q&A to narrow an unknown/ambiguous birth time. Two entry cases on
the first turn:

- **Case A** (`knownTime`) — the user knows a time but it may sit on a sign
  cusp. Send it; the backend asks clarifying questions.
- **Case B** (`estimatedWindow`) — the user only knows a rough window
  (`{ start, end }` in `HH:MM`). The backend narrows it.

`knownTime` and `estimatedWindow` are mutually exclusive. On follow-up turns,
resend `sessionId` and put the user's answer in `message`.

```typescript
client.rectifyBirthTime(request: RectifyBirthTimeRequest): AsyncIterable<RectificationEvent>
```

**`RectifyBirthTimeRequest`**

| Field | Type | Notes |
|---|---|---|
| `sessionId?` | `string` | Omit first turn; resend to continue. |
| `date` / `place` / `gender` | `string` | First-turn identifying fields (omitted on follow-up). |
| `latitude?` / `longitude?` / `timezone?` | — | Coordinates + tz (client-resolved). |
| `sexualOrientation?` | `string` | Only meaningful when `gender === 'other'`. |
| `mode?` / `language?` | — | As above. |
| `knownTime?` | `string` | Case A — `HH:MM:SS`. Mutually exclusive with `estimatedWindow`. |
| `estimatedWindow?` | `{ start: string; end: string }` | Case B — `HH:MM` each. Required when `knownTime` is empty. |
| `message?` | `string` | The user's answer on a follow-up turn. |

Yields [`RectificationEvent`](#events-reference). The terminal `result` event
carries the resolved time (`finalTime`), confidence tier, rationale, and
mode-specific ascendant detail (see
[`RectificationResultEvent`](#types-reference)).

> Before starting a (paid) rectification session, use the LLM-free
> [`checkCusp`](#checkcusp) to decide whether rectification is even needed.

---

### `checkCusp`

Cheap, **LLM-free** check: is a known birth time cusp-ambiguous? Never starts a
session or costs a model turn. Use it to decide whether to offer rectification.

```typescript
client.checkCusp(request: CheckCuspRequest): Promise<CheckCuspResponse>
```

**`CheckCuspRequest`**

| Field | Type | Notes |
|---|---|---|
| `date` / `place` / `gender` | `string` | Required identifying fields. |
| `latitude?` / `longitude?` / `timezone?` | — | Coordinates + tz. |
| `sexualOrientation?` | `string` | Only when `gender === 'other'`. |
| `mode?` | `'vedic' \| 'western'` | Default `vedic`. |
| `knownTime` | `string` | **Required** — `HH:MM:SS`. |

**`CheckCuspResponse`**

| Field | Type | Notes |
|---|---|---|
| `needsQa` | `boolean` | `true` = ambiguous, rectification recommended. |
| `ascSign` | `string` | Set when `needsQa === false` (resolved). |
| `confidenceTier` | `ConfidenceTier \| ''` | `"Very High"` when resolved; `""` when ambiguous. |

---

### `listPersonas`

Unary — resolves once with the static persona catalog (for rendering a voice
picker). Rejects on gRPC failure.

```typescript
client.listPersonas(): Promise<PersonaSummary[]>
```

```typescript
interface PersonaSummary {
  id: string;        // e.g. "digital-soulmate"
  label: string;     // e.g. "Digital Soulmate"
  description: string;
}
```

---

## Events reference

All streaming events are discriminated unions keyed on `kind`. Consume with a
`switch` on `event.kind`; each variant's payload lives under `event.event`.

### `ChatEvent` & `DeepDiveEvent` (identical shape)

| `kind` | `event` payload | Meaning |
|---|---|---|
| `session_started` | `{ sessionId: string }` | Emitted once on a new session — cache `sessionId`. |
| `status` | `{ label: ChatStatusLabel }` | Coarse progress marker. |
| `text_delta` | `{ content: string }` | Incremental answer text (markdown). Concatenate in order. |
| `reasoning_delta` | `{ content: string }` | Model chain-of-thought, forwarded verbatim (optional to display). |
| `error` | `{ code: ChatErrorCode; message: string }` | Terminal failure. |
| `done` | `DoneEvent` | Terminal success — carries token usage. |

`ChatStatusLabel` values: `reading_chart`, `preparing_context`,
`synthesizing`, `completed`, `model_thinking`, `looking_up_details`, plus
tool-specific `checking_*` labels (open-ended).

`ChatErrorCode` values: `INVALID_ARGUMENT`, `SESSION_NOT_FOUND`,
`MODEL_UNAVAILABLE`, `MODEL_FAILED`, `INTERNAL`.

**`DoneEvent`**

```typescript
interface DoneEvent {
  sessionId: string;
  tokenUsage: { prompt: number; completion: number; total: number };
  usageDetails?: {                 // raw provider usage breakdown (optional)
    promptTokens: number;
    completionTokens: number;
    totalTokens: number;
    cost: number;
    isByok: boolean;               // bring-your-own-key?
    cachedTokens: number;
    reasoningTokens: number;
  };
}
```

### `RectificationEvent`

Same as the chat union except the terminal success is `result` (not `done`):

| `kind` | `event` payload | Meaning |
|---|---|---|
| `session_started` / `status` / `text_delta` / `reasoning_delta` / `error` | — | As above (`text_delta` is the next clarifying question). |
| `result` | `RectificationResultEvent` | Terminal — the resolved birth time. |

## Error handling

Stream failures **throw** and unary failures **reject** with a typed subclass
of `JyotishError` (all carry `.code: number` — the gRPC status — and
`.message: string`).

```
JyotishError
├── JyotishAuthError              // UNAUTHENTICATED  — bad/revoked API key
├── JyotishInvalidArgumentError   // INVALID_ARGUMENT — bad request fields
├── JyotishSessionNotFoundError   // NOT_FOUND        — unknown sessionId
├── JyotishModelError             // UNAVAILABLE      — model/provider down
└── JyotishInternalError          // anything else (default INTERNAL)
```

| gRPC status | Error class |
|---|---|
| `UNAUTHENTICATED` (16) | `JyotishAuthError` |
| `INVALID_ARGUMENT` (3) | `JyotishInvalidArgumentError` |
| `NOT_FOUND` (5) | `JyotishSessionNotFoundError` |
| `UNAVAILABLE` (14) | `JyotishModelError` |
| anything else | `JyotishInternalError` |

```typescript
import { JyotishAuthError, JyotishModelError } from '@hungtq/vedic-sdk';

try {
  for await (const event of client.chat({ customerId, message })) {
    // ...
  }
} catch (err) {
  if (err instanceof JyotishAuthError) {
    // key invalid/revoked — stop retrying, alert an operator
  } else if (err instanceof JyotishModelError) {
    // transient — model/provider unavailable, safe to retry with backoff
  } else {
    // JyotishInvalidArgumentError | JyotishSessionNotFoundError | JyotishInternalError
  }
}
```

> Note the two failure channels: an in-stream `error` **event**
> (`event.kind === 'error'`) is a domain-level terminal failure described by
> `ChatErrorCode` and does **not** throw. A thrown `JyotishError` means the
> stream itself broke (transport/auth). Handle both.

## Types reference

All public types are exported from the package root.

```typescript
// Enums / unions
type ChatMode            = 'vedic' | 'western';
type ChatResponseLength  = 'short' | 'medium' | 'long';
type PersonaId           = 'digital-soulmate' | 'classical-jyotishi' | 'practical-coach'
                         | 'poetic-storyteller' | 'warm-friend' | 'beginner-friendly';
type ConfidenceTier      = 'Very High' | 'High' | 'Moderate' | 'Low';
type ChatStatusLabel     = 'reading_chart' | 'preparing_context' | 'synthesizing'
                         | 'completed' | 'model_thinking' | 'looking_up_details' | (string & {});
type ChatErrorCode       = 'INVALID_ARGUMENT' | 'SESSION_NOT_FOUND'
                         | 'MODEL_UNAVAILABLE' | 'MODEL_FAILED' | 'INTERNAL';

// Requests
interface ChatRequest { /* see API reference */ }
interface DeepDiveRequest { /* … */ }
interface CompatibilityNarrativeRequest { /* … */ }
interface DailyGuidanceRequest { /* … */ }
interface RectifyBirthTimeRequest { /* … */ }
interface CheckCuspRequest { /* … */ }

// Responses / events
interface CheckCuspResponse { needsQa: boolean; ascSign: string; confidenceTier: ConfidenceTier | ''; }
interface PersonaSummary { id: string; label: string; description: string; }
interface TimeWindow { start: string; end: string; }   // HH:MM local

interface RectificationResultEvent {
  ascSign: string;
  narrowedWindow?: TimeWindow;
  confidenceTier: ConfidenceTier;
  remainingCandidateCount: number;
  rationale: string;
  truncated: boolean;
  finalTime: string;                       // "HH:MM:00" local — the resolved pick
  ascendantPada?: number;                  // vedic: winning ASC nakshatra pada (1-4)
  ascendantQuarter?: number;               // western: winning ASC lunar-mansion quarter (1-4)
  ascendantNakshatra?: string;             // vedic: resolved nakshatra name
  ascendantLunarMansion?: string;          // western: resolved lunar-mansion name
  ascendantResolutionPhase?: 'sign' | 'station' | 'pada'; // deepest tier resolved
}

type ChatEvent           = /* discriminated union — see Events reference */;
type DeepDiveEvent       = /* same shape as ChatEvent */;
type RectificationEvent  = /* union with a `result` terminal variant */;
```

## Complete examples

### Multi-turn chat

```typescript
const client = new JyotishClient(API_KEY, { host: 'localhost', port: 50051 });

async function ask(customerId: string, sessionId: string | undefined, message: string) {
  let nextSessionId = sessionId;
  for await (const event of client.chat(
    sessionId ? { sessionId, message } : { customerId, message, mode: 'vedic', language: 'vi' },
  )) {
    if (event.kind === 'session_started') nextSessionId = event.event.sessionId;
    if (event.kind === 'text_delta') process.stdout.write(event.event.content);
    if (event.kind === 'error') throw new Error(`${event.event.code}: ${event.event.message}`);
  }
  return nextSessionId;
}

let sessionId = await ask('cust-1', undefined, 'Tổng quan lá số của tôi?');
sessionId = await ask('cust-1', sessionId, 'Còn về tài chính?');
```

### Topic deep-dive

```typescript
for await (const event of client.deepDive({
  customerId: 'cust-1',
  topic: 'career',
  mode: 'western',
  personaId: 'practical-coach',
})) {
  if (event.kind === 'text_delta') process.stdout.write(event.event.content);
}
```

### Rectification with a cusp pre-check

```typescript
// 1) Free check — is the known time even ambiguous?
const cusp = await client.checkCusp({
  date: '1990-05-21', place: 'Hanoi',
  latitude: 21.0285, longitude: 105.8542, timezone: 'Asia/Ho_Chi_Minh',
  gender: 'female', mode: 'vedic', knownTime: '14:30:00',
});
if (!cusp.needsQa) {
  console.log(`No rectification needed (asc ${cusp.ascSign}, ${cusp.confidenceTier}).`);
} else {
  // 2) Start a rectification session with the known time (Case A)
  for await (const event of client.rectifyBirthTime({
    date: '1990-05-21', place: 'Hanoi',
    latitude: 21.0285, longitude: 105.8542, timezone: 'Asia/Ho_Chi_Minh',
    gender: 'female', mode: 'vedic', language: 'vi', knownTime: '14:30:00',
  })) {
    if (event.kind === 'result') {
      console.log(`Resolved: ${event.event.finalTime} (${event.event.confidenceTier})`);
      console.log(event.event.rationale);
    }
  }
}
```

### Daily guidance

```typescript
for await (const event of client.dailyGuidance({
  customerId: 'cust-1',
  mode: 'vedic',
  language: 'vi',
  currentTimezone: 'America/New_York',
})) {
  if (event.kind === 'text_delta') process.stdout.write(event.event.content);
}
```

## Connection notes

The constructor's `host` accepts three forms; the SDK resolves the gRPC target
and TLS credentials accordingly:

| `host` form | Example | Target | Credentials |
|---|---|---|---|
| Bare host + `port` | `localhost` / `50051` | `localhost:50051` | insecure (`useTls` opts into SSL) |
| `host:port` (no `port`) | `api.example.com:443` | as-is | insecure unless `useTls` |
| Full `https://` URL | `https://tunnel.example.com` | `tunnel.example.com:443` | **SSL** (TLS terminated at the edge) |
| Full `http://` URL | `http://local.box:50051` | `local.box:50051` | insecure |

A full URL is useful for tunnels (e.g. devtunnels / cloudflare) where the gRPC
authority is a public hostname. The scheme/path are stripped to a `host:port`
authority — grpc-js would otherwise mis-parse a raw `https://…` string.

```typescript
// Behind a TLS tunnel
new JyotishClient(API_KEY, { host: 'https://vedic-tunnel.example.com' });

// Bare host, forced TLS
new JyotishClient(API_KEY, { host: 'api.example.com', port: 443, useTls: true });
```

## Versioning & compatibility

- The wire contract is `interpretation-chat.proto` (`package
  core_vedic.interpretation.v1`). **Proto field numbers are stable once
  published** — never reused or renumbered.
- Additive proto changes (new optional fields, new RPCs) are non-breaking; the
  SDK is regenerated/extended to match. Breaking changes bump the package major
  version.
- The SDK is kept in sync with the backend proto by the `sync-proto` script
  (see [Development](#development)). Drift fails CI.

## Development

```bash
cd sdk
npm install
npm run sync-proto   # re-copy the proto from backend/ after it changes (backend -> sdk only)
npm test             # 21 tests, incl. a pack + install smoke test
npm run build        # tsc -> dist/
```

**Repo layout**

```
sdk/
├── proto/interpretation-chat.proto   # wire contract (synced from backend)
├── src/
│   ├── client.ts                     # JyotishClient — all 7 RPCs
│   ├── types.ts                      # public TS shapes mirroring the proto
│   ├── errors.ts                     # JyotishError hierarchy + mapGrpcError
│   ├── grpc-loader.ts                # runtime proto-loader wrapper
│   └── index.ts                      # barrel exports
├── scripts/sync-proto.ts             # drift guard (backend -> sdk)
└── test/                             # mock gRPC server + client/pack/ip-boundary specs
```

**IP boundary** — `test/ip-boundary.spec.ts` fails if any `src/` file references
backend business logic (`knowledge_base`, `modules/charts`, etc.). This package
must remain a pure client.

---

## License

UNLICENSED — private. Distributed to partners by arrangement.
