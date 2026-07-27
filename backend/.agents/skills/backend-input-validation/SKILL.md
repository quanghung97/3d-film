---
name: backend-input-validation
description: Use when a backend route accepts any external input — request bodies (@Body), query strings (@Query), or route params (@Param) — or when wiring/relying on the global ValidationPipe. Covers writing class-validator DTOs, binding whole-object DTOs so query/param are validated, the canonical global pipe options, and the @common/pipes no-op ValidationPipe trap. Applies even to small/urgent endpoints.
metadata:
  type: reference
---

# Backend Input Validation

**Never trust incoming data.** Every request body, query parameter, and route
param crossing into a controller must be validated by `class-validator`
decorators on a DTO **before** the handler runs. Validation is part of "working"
— a route that reaches the service with unvalidated input is not done, however
small or urgent.

`class-validator@^0.15` and `class-transformer@^0.5` are already dependencies —
adding validation needs **no new packages**.

## When to Use

- Adding/changing any route with `@Body()`, `@Query()`, or `@Param()`
- A handler passes request data into a service (`service.x(body)`)
- Wiring or relying on the application's global `ValidationPipe`
- A "quick"/"minimal"/hotfix endpoint — pressure does **not** waive validation

## The Two Things That Must Both Be True

Decorated DTOs do nothing on their own; the global pipe does nothing without
decorated DTOs. **Both** are required, or validation silently does nothing.

1. **A real global `ValidationPipe` is wired** in `src/main.ts`.
2. **Every input is bound to a decorated DTO class** — including query and param.

## ⚠️ Repo Trap: the no-op `ValidationPipe`

`src/common/pipes/index.ts` exports a class **named `ValidationPipe`** whose
`transform(value) { return value; }` validates **nothing**:

```ts
// src/common/pipes/index.ts — DO NOT wire this as the global pipe
export class ValidationPipe implements PipeTransform {
  transform(value: any) {
    return value;
  } // returns input untouched
}
```

It shares the name of the real pipe, so `new ValidationPipe()` after a careless
`import { ValidationPipe } from '@common/pipes'` compiles and runs but accepts
every malformed payload — DTO decorators become dead code.

**Always import the real pipe from `@nestjs/common`:**

```ts
import { ValidationPipe } from '@nestjs/common'; // the REAL one
```

Treat the no-op as pre-existing dead code: flag it, don't delete it unprompted
(surgical-changes rule).

## Step 1 — Wire the global pipe (once, in `main.ts`)

`src/main.ts` currently wires **no** pipe (`grep` for `useGlobalPipes`/`APP_PIPE`
returns nothing), so until this exists **all DTO decorators are inert.** Add this
inside `bootstrap()` after `NestFactory.create`:

```ts
import { ValidationPipe } from '@nestjs/common';

app.useGlobalPipes(
  new ValidationPipe({
    whitelist: true, // strip properties with no decorator
    forbidNonWhitelisted: true, // 400 on unknown properties
    transform: true, // instantiate the DTO class + coerce types
    transformOptions: { enableImplicitConversion: true }, // matches config.validation.ts
  }),
);
```

These four options are the canonical set — use them as written. `transform: true`

- `enableImplicitConversion: true` mirrors the existing
  `src/config/config.validation.ts` style and coerces `?page=2` → `number` so
  numeric constraints judge real numbers. (`APP_PIPE` in `AppModule` is an
  equivalent alternative; prefer `useGlobalPipes` to match the imperative
  bootstrap.)

## Step 2 — Write decorated input DTOs

Input DTOs use `class-validator` decorators. (Response DTOs like
`department-payroll.dto.ts` are plain classes with bare `!` fields and **no**
decorators — don't copy that style for input.) Do **not** put `@ApiProperty` on
the validation surface as a substitute — Swagger annotations are optional docs,
not validators.

```ts
// dto/create-transfer.dto.ts
import {
  IsString,
  IsNotEmpty,
  IsNumber,
  IsPositive,
  IsOptional,
  MaxLength,
} from 'class-validator';

export class CreateTransferDto {
  @IsString()
  @IsNotEmpty()
  fromAccountId!: string;

  @IsString()
  @IsNotEmpty()
  toAccountId!: string;

  @IsNumber({ maxDecimalPlaces: 2 })
  @IsPositive()
  amount!: number;

  @IsString()
  @IsOptional()
  @MaxLength(500)
  note?: string;
}
```

- Optional fields: `@IsOptional()` + `?`.
- Route-id params: `@IsString() @IsNotEmpty()` (`BaseEntity.id` is a `string`);
  use `@IsUUID()` only once you've confirmed ids are UUIDs.
- Re-export from `dto/index.ts` and import via the barrel (per
  `backend-module-conventions`).

## Step 3 — Bind the whole object (this is how query/param get validated)

The pipe validates a parameter **only when it's bound to a decorated DTO class.**
Bind the whole object — `@Query() dto`, `@Param() dto` — not individual
primitives. `@Query('page') page: number` is **not** class-validated.

```ts
@Get()
findAll(@Query() query: ListEmployeesQueryDto) { /* query is validated */ }

@Get(':id')
findOne(@Param() { id }: EmployeeIdParamDto) { /* id is validated */ }

@Post()
transfer(@Body() body: CreateTransferDto) { /* body is validated */ }
```

A query DTO with coercible fields:

```ts
// dto/list-employees-query.dto.ts
import { IsEnum, IsInt, IsOptional, Max, Min } from 'class-validator';

export enum EmployeeStatus {
  Active = 'active',
  Inactive = 'inactive',
}

export class ListEmployeesQueryDto {
  @IsInt()
  @Min(1)
  @IsOptional()
  page: number = 1;

  @IsInt()
  @Min(1)
  @Max(100)
  @IsOptional()
  limit: number = 20;

  @IsEnum(EmployeeStatus)
  @IsOptional()
  status?: EmployeeStatus;
}
```

With the global pipe's `enableImplicitConversion`, string query values coerce to
`number`/`enum` — no per-field `@Transform` needed.

## Quick Reference

| Concern         | Rule                                                                                          |
| --------------- | --------------------------------------------------------------------------------------------- |
| Global pipe     | `app.useGlobalPipes(new ValidationPipe({...}))` in `main.ts`, imported from `@nestjs/common`  |
| Pipe options    | `whitelist`, `forbidNonWhitelisted`, `transform`, `transformOptions.enableImplicitConversion` |
| Input DTO       | `class-validator` decorators; one DTO per input shape                                         |
| Response DTO    | plain class, **no** decorators — not a validation model                                       |
| Body            | `@Body() dto: CreateXDto`                                                                     |
| Query           | `@Query() dto: XQueryDto` — whole object, never `@Query('field')`                             |
| Param           | `@Param() dto: XParamDto` — whole object                                                      |
| New deps        | none — `class-validator`/`class-transformer` already installed                                |
| `@common/pipes` | no-op decoy; never wire it as the global pipe                                                 |

## Common Mistakes

| Mistake                                                         | Fix                                                   |
| --------------------------------------------------------------- | ----------------------------------------------------- |
| `import { ValidationPipe } from '@common/pipes'` then wiring it | No-op — import the real one from `@nestjs/common`     |
| Decorated DTOs but no global pipe in `main.ts`                  | Decorators are inert; wire the pipe (Step 1)          |
| `@Query('page') page: number`                                   | Not validated; bind whole DTO `@Query() dto`          |
| `@Param('id') id: string` and trusting it                       | Bind `@Param() paramDto` with `@IsString()/@IsUUID()` |
| Skipping validation because it's "just a hotfix"                | Unvalidated input reaching a service is not "working" |
| `@ApiProperty` instead of `@IsString` etc.                      | Swagger ≠ validation; use `class-validator`           |
| Copying the response-DTO (no-decorator) style for input         | Input DTOs must carry `class-validator` decorators    |

## Red Flags — STOP

- About to call `service.x(body)` where `body` isn't a decorated DTO bound via `@Body()/@Query()/@Param()`
- Wiring a pipe imported from anywhere other than `@nestjs/common`
- "It's a small/urgent endpoint, validation can wait"
- Validating only the body and trusting query/route params

**All of these mean: stop and add real DTO validation before the handler runs.**

## Cross-References

- Module/controller/DTO layout, barrels, `@common/*` alias → `backend-module-conventions`
- Shared pipes/decorators/guards in `src/common/`, the global `ValidationPipe`
  expectation → `backend-common-conventions`
- Throwing the right HTTP error (`BadRequestException`) on bad input →
  `backend-error-handling`
- Specs that assert 400 on invalid input → `backend-testing-conventions`
- New/changed request shape consumed by frontend/mobile → `api-contract-management`
  - the root planning flow (per backend `AGENTS.md`)
