---
name: backend-i18n-conventions
description: Use when adding or changing any user-facing text the backend sends — a new error/validation code and its message, a push-notification title/body, a new locale or translation key, or reading the request language. Covers the key-only rule (never store/return free text), the errors + notifications namespaces, the en/vi parallel-file layout, language resolution precedence, and the add-a-new-key checklist.
metadata:
  type: reference
---

# Backend i18n Conventions

User-facing strings are **keyed, never inlined**. Backend code throws or enqueues a
**key** (plus optional interpolation `args`); the only place a human string is
produced is at the edge — the global exception filter (errors) or the notification
processor (push). Translations live in `src/i18n/<lang>/<namespace>.json`, loaded by
[i18n.module.ts](../../../src/i18n/i18n.module.ts) via `nestjs-i18n`.

**The core rule:** if a string will ever reach a user, it is a key in a JSON file
under `src/i18n/`, present in **every** language. No free-text message in a service,
DTO, entity, controller, or thrown exception.

## When to Use

- Adding/changing an error or validation code (`AUTH-*`, `PAY-*`, `VAL-*`, …) and its message
- Adding a push notification, or changing a notification title/body
- Adding a new locale, or a new translation namespace/key
- Reading the caller's language, or wiring a new language source
- Reviewing a diff that hard-codes a user-visible English string

## Layout

```
src/i18n/
  en/                    # fallbackLanguage — MUST contain every key
    errors.json          # namespace: errors.<CODE>      (flat, code → message)
    notifications.json   # namespace: notifications.<type>.{title,body}  (nested)
  vi/
    errors.json
    notifications.json
```

- **Languages** = the `Language` enum ([language.enum.ts](../../../src/common/enums/language.enum.ts)): `en`, `vi`. Stored/sent as the lowercase ISO-639-1 value.
- **`en` is the fallback** (`fallbackLanguage: 'en'`). Every key MUST exist in `en`; a key missing in `en` has no safety net.
- **One namespace per file.** The filename (`errors`, `notifications`) is the key prefix: `errors.PAY-001`, `notifications.practice_reminder.title`.
- Add a language → add a sibling folder with **all** namespaces, and add the value to the `Language` enum.

## The two consumption paths

### 1. Errors — throw a code, the filter translates

Never put a message on the exception. Throw an `AppException` (or a domain subclass)
carrying the **catalog code** + optional `args`; the global
[AllExceptionsFilter](../../../src/common/filters/index.ts) resolves `errors.${code}`
in the caller's language and emits the `{ error, code }` envelope.

```ts
// service — code only, no English string anywhere
throw new AppException('PAY-005', 404);
throw new AppException('VB-005', 500, { filename });   // args interpolate into the message
```

The filter handles a **missing key** for you: it logs `warn("Missing i18n key: errors.<code>")`
and falls back to `errors.SRV-001`. That fallback is a safety net, not a license to
skip the key — a code with no `en` entry ships a generic "Internal server error" to
the user. See `backend-error-handling` for the throw→filter flow itself.

**Validation codes** are the same `errors` namespace, reached differently: a
`class-validator` message string of the form `VAL-\d+` is extracted by
[validation-exception.factory.ts](../../../src/common/pipes/validation-exception.factory.ts)
into `AppException('VAL-00X', 400)`. So the constraint message **is** the code:

```ts
@MaxLength(100, { message: 'VAL-003' })   // becomes errors.VAL-003, not literal text
title!: string;
```

### 2. Notifications — snapshot keys, translate in the worker

The scheduler enqueues **keys**, never resolved text
([reminder.scheduler.ts](../../../src/modules/notifications/schedulers/reminder.scheduler.ts)):

```ts
titleKey: `notifications.${setting.type}.title`,
bodyKey:  `notifications.${setting.type}.body`,
```

The processor loads the recipient's `user.language` (default `'en'`) and translates
at send time ([notification.processor.ts](../../../src/modules/notifications/processors/notification.processor.ts)).
So a new notification `type` needs `notifications.<type>.title` **and** `.body` in
every language file.

## Language resolution (precedence)

Resolved by the filter and the custom
[UserLanguageResolver](../../../src/common/i18n/user-language.resolver.ts), in order:

1. **`req.user.language`** — the authenticated user's stored language (wins; resolved after guards populate `req.user`).
2. **`Accept-Language`** header — `AcceptLanguageResolver`, for unauthenticated/public routes.
3. **`en`** — `fallbackLanguage`.

An unrecognized value (not in the `Language` enum) is ignored, falling through to the
next source. Don't read the header or `req.user.language` by hand in a service — pass
nothing and let the resolver/filter decide, or inject `I18nService` and pass `{ lang }`
only when you already hold a validated language (as the notification processor does).

## Adding a new key — checklist

1. Pick the namespace: an error/validation message → `errors`; a push string → `notifications`.
2. Add the key to **`en/<namespace>.json` first** (the fallback), then to **every other** language file with the **same key**.
3. Keep the two files in **lockstep**: same key set, and the translations must mean the same thing — `vi` is a translation of `en`, not a different value. (A drift example currently in-repo: `errors.VAL-003` says "100 characters" in `en` but "500 ký tự" in `vi` — that is a bug, not a pattern to copy.)
4. Reference it by key only: `throw new AppException('<CODE>', status)`, `{ message: '<VAL-CODE>' }`, or `notifications.<type>.{title,body}`. No literal user string in TS.
5. If the message interpolates, use `args` + a `{placeholder}` in the JSON, and pass the same `args` at the throw/enqueue site.
6. New error code → also record it in the error catalog the controllers document (`@ApiResponse` descriptions reference codes like `AUTH-005`).

## Red Flags — STOP

- A user-facing English (or Vietnamese) string literal in a service, DTO `message`, entity, or controller
- `throw new SomeException('Account already exists')` — free text instead of a code
- A key added to `en/` but not `vi/` (or vice-versa) — fallback masks it until a `vi` user hits it
- Resolving text in the scheduler/service and enqueuing the **string** instead of the **key**
- Reading `Accept-Language` / `req.user.language` manually to branch text in a service
- `vi` and `en` values for the same key that don't mean the same thing

## Common Mistakes

| Mistake                                                      | Fix                                                                                  |
| ----------------------------------------------------------- | ------------------------------------------------------------------------------------ |
| `throw new BadRequestException('Title too long')`           | Add `errors.VAL-00X`; throw the code (`{ message: 'VAL-00X' }` on the constraint)     |
| New code added only to `en/errors.json`                     | Add the identical key to `vi/errors.json` (and every locale)                          |
| Notification text resolved in the scheduler                 | Enqueue `notifications.<type>.title`/`.body`; translate in the processor             |
| Hard-coded `'vi'`/`'en'` when sending                        | Use `user.language`; let the resolver/fallback handle absence                         |
| Interpolated message built with string concat               | `{placeholder}` in JSON + `args` passed to `translate` / the `AppException`           |
| Trusting the `SRV-001` fallback instead of adding the key    | Fallback = generic 500 text to the user; always add the real key                      |

## Cross-References

- The throw → propagate → filter → response flow, and the `{ error, code }` envelope → `backend-error-handling`.
- DTO constraints and the global `ValidationPipe` that surfaces `VAL-*` → `backend-input-validation`.
- The `Language` enum / `@common/enums`, const-vs-enum, shared building blocks → `backend-common-conventions`.
- Queue/processor wiring for notifications → `backend-event-driven-architecture`.
- A new error code or message that changes the public API contract → `api-contract-management`.
