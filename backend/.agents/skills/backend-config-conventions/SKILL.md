---
name: backend-config-conventions
description: Use when adding or changing backend configuration or environment variables — a new env var, a new config area (storage, mail, third-party API), defaults, or reading config in a service/factory. Covers the rule that every env var must be validated, the three touch-points, the getEnvVar helper, and the APP_CONFIG token.
metadata:
  type: reference
---

# Backend Config Conventions

Configuration lives in `src/config/`. The core rule: **every env var must be
validated at startup**. Validation uses a `class-validator` `EnvironmentVariables`
class plus a typed `AppConfig` interface and factory.

## When to Use

- Adding an env var or a new config area (storage, mail, a third-party API…)
- Choosing a default or making config fail-fast at startup
- Reading config inside a service/factory

## The Rule

An env var only "exists" for the app when it is **validated**. Adding a key to
the typed config without a validator means it is read but never checked — that's
the bug this convention prevents. Validate first, then type it, then document it.

## Adding a Config Value — the 3 touch-points

To add env-driven config, edit **all three**. Missing one is the usual bug.

1. **`config.validation.ts`** — add the field to `EnvironmentVariables` with a
   `class-validator` decorator. This is the startup gate.
2. **`app.config.ts`** — add the field to the `AppConfig` interface **and** build
   it in `appConfigFactory` using the `getEnvVar` helper.
3. **`.env.example`** — document the var under the right `## section` with a
   placeholder/default and an inline comment.

### 1. Validation (`config.validation.ts`)

`EnvironmentVariables` is validated at startup; a failure throws a config
validation error and the app refuses to boot.

```ts
// Storage
@IsString()
STORAGE_BUCKET: string = '';        // required: no @IsOptional, empty-string default

@IsString()
@IsOptional()
STORAGE_REGION: string = 'ap-southeast-1';
```

- **Required var** → decorator only, no `@IsOptional`, with an empty-string/zero
  default. It still passes class-validator but signals "must be set".
- **Optional var** → add `@IsOptional()` and a real default.
- Decorators in use: `@IsString`, `@IsNumber`, `@IsBoolean`, `@IsEnum`,
  `@IsOptional`. Implicit conversion is enabled, so numeric/boolean env strings
  (`"3000"` → `3000`) validate correctly.
- This is **class-validator + class-transformer**, NOT Joi. Match it.

### 2. Typed config (`app.config.ts`)

Add to the `AppConfig` interface (group related keys in a nested object) and
build it in `appConfigFactory` with the shared **`getEnvVar`** helper — never
read `process.env` directly:

```ts
const getEnvVar = <T = unknown>(
  configService: ConfigService<Record<string, unknown>>,
  key: string,
  defaultValue: T,
): T => configService.get<T>(key) ?? defaultValue;
```

```ts
// in AppConfig interface
storage: {
  endpoint: string;
  bucket: string;
  region: string;
};

// in appConfigFactory return
storage: {
  endpoint: getEnvVar(configService, 'STORAGE_ENDPOINT', ''),
  bucket: getEnvVar(configService, 'STORAGE_BUCKET', ''),
  region: getEnvVar(configService, 'STORAGE_REGION', 'ap-southeast-1'),
},
```

### 3. `.env.example`

Add the var under the matching `## section` with a default value and a short
inline comment, matching the existing grouped style. Keep `.env.example` in sync
with the validated keys — treat it as documentation, not as the source of truth.

## Quick Reference

| Need                            | Where                                               | Pattern                                         |
| ------------------------------- | --------------------------------------------------- | ----------------------------------------------- |
| New env var                     | all 3 files above                                   | validation + interface/factory + `.env.example` |
| Read a value in a factory       | `getEnvVar(configService, KEY, default)`            | never `process.env.X`                           |
| Inject whole config object      | `@Inject('APP_CONFIG') config: AppConfig`           | string token                                    |
| Read one value in a service     | `configService.get<T>('KEY', default)`              | —                                               |
| New infra factory (cache/queue) | `*.config.ts` exporting a `xxxConfigFactory`        | takes `ConfigService`                           |
| Fail-fast on missing required   | declare in `EnvironmentVariables` w/o `@IsOptional` | —                                               |

## Naming

- Env vars: `SCREAMING_SNAKE_CASE`, grouped by area with a consistent prefix
  (`DATABASE_*`, `REDIS_*`, `JWT_*`, `STORAGE_*`).
- `AppConfig` keys: camelCase, nested per area.

## Infra factory configs

Infra integrations (cache, queue, …) use a dedicated `*.config.ts` exporting a
factory that takes `ConfigService` and returns the lib's options object. For a
brand-new infra integration follow this factory shape rather than inlining
options in the module.

## Common Mistakes

| Mistake                         | Fix                                                                             |
| ------------------------------- | ------------------------------------------------------------------------------- |
| Adding to `app.config.ts` only  | Also add to `config.validation.ts` (else it isn't validated) and `.env.example` |
| Using Joi or `registerAs`       | This repo uses a flat `AppConfig` + class-validator                             |
| `process.env.X` in a factory    | Use `getEnvVar(configService, 'X', default)`                                    |
| Making everything `@IsOptional` | Required secrets/ids: omit `@IsOptional`, empty-string default (fail-fast)      |

## Cross-References

- New env var that frontend/mobile or deployment depends on (ports, URLs, keys) →
  `api-contract-management` + the root planning flow (backend `AGENTS.md`).
- DB-related config → `database-schema-management`.
- Newly-required env vars can break the test boot → `backend-testing-conventions`.
