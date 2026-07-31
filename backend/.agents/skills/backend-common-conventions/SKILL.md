---
name: backend-common-conventions
description: Use when adding or changing shared cross-cutting backend building blocks in src/common/ — decorators, guards, exceptions, filters, interceptors, pipes, middleware, shared DTOs/types/constants/enums, the SecurityModule, or a self-contained module-style package under common/ that has its own *.module.ts (e.g. quota/outbox/firebase/feature-flags/sqs/security); also when deciding where a const or enum belongs (shared vs module-local) or whether to model a fixed value-set as an enum vs a const. Covers the folder layout, barrel exports, the @common alias, how guards/exceptions are structured, how to add a new guard, and that module-style common packages follow the same conventions as feature modules.
metadata:
  type: reference
---

# Backend Common Conventions

`src/common/` holds cross-cutting code shared by all feature modules. It has two
kinds of sub-folder:

- **Flat barrel folders** (`constants/`, `decorators/`, `dto/`, `enums/`,
  `exceptions/`, `filters/`, `interceptors/`, `middleware/`, `pipes/`, `types/`,
  `utils/`, …) — a single `index.ts` barrel re-exporting members.
- **Module-style packages** (`quota/`, `outbox/`, `firebase/`, `feature-flags/`,
  `sqs/`, `security/`) — self-contained NestJS packages with their own
  `*.module.ts`. These follow the **same conventions as feature modules** (see
  the [Module-style common packages](#module-style-common-packages) section).

Import shared code through the **`@common/*`** path alias.

## When to Use

- Adding a decorator, guard, exception, filter, interceptor, pipe, or middleware
- Adding a shared DTO / type / constant
- Wiring security primitives (`SecurityModule`)
- Adding or changing a module-style package under `common/` (its own `*.module.ts`)

## Layout & Import Rule

```
src/common/
  constants/      decorators/   dto/        entities/
  enums/          exceptions/   filters/    helpers/
  interceptors/   middleware/   pipes/      types/
  utils/
  security/
    guards/  services/  strategies/  security.module.ts
```

- Each folder has an `index.ts` barrel. Add a new file, then
  `export * from './my-thing'` in that barrel.
- Import via the alias: `import { CurrentUser } from '@common/decorators'`,
  `import { JwtAuthGuard, AdminGuard } from '@common/security/guards'`.
- Prefer `@common/...` over relative `../../common` paths in new code.

## Exceptions — HTTP vs domain

To return a real HTTP status from a service, throw a **NestJS built-in**
(`NotFoundException`, `BadRequestException`, `ForbiddenException`) — these extend
`HttpException` and map to the correct status automatically.

The `common/exceptions` domain errors (`BusinessException`, `TenantException`,
`ValidationException`) extend plain **`Error`** for domain signaling — they do
**not** carry an HTTP status on their own. If you add one to that file, match the
neighbors (extend `Error`). If you need a reusable domain exception that yields
an HTTP status, extend `HttpException` (or a built-in) and say so — don't
silently mix conventions.

## Guards & how to register a new one

Existing guards live in `security/guards/` (`JwtAuthGuard`, `AdminGuard`,
`EmployeeGuard`). They authorize on **`user.type`** (`'admin'` / `'employee'`),
set by the JWT strategy. Guards are applied **per-route** with `@UseGuards(...)`.

To add a reusable guard (e.g. `RolesGuard` + `@Roles()`):

1. Decorator → `common/decorators/roles.decorator.ts`:
   `export const ROLES_KEY = 'roles'; export const Roles = (...r: string[]) => SetMetadata(ROLES_KEY, r);`
   then re-export from `common/decorators/index.ts`.
2. Guard → `common/security/guards/roles.guard.ts`, `implements CanActivate`,
   inject `Reflector`, read `ROLES_KEY` with `reflector.getAllAndOverride`. Match
   the existing error style (`UnauthorizedException` when no user,
   `ForbiddenException` when not permitted). Re-export from the guards barrel.
3. **Decide the source field deliberately.** Existing guards read `user.type`. If
   your roles come from another field, ensure the JWT payload carries it — don't
   assume `user.role` exists at guard time.
4. Make it injectable everywhere: add the guard to `SecurityModule` providers +
   exports so any module can `@UseGuards(JwtAuthGuard, RolesGuard)` without
   re-providing it. (`Reflector` is auto-available from `@nestjs/core`.)

## Decorators

- Param decorators use `createParamDecorator` and are re-exported from the
  `decorators/` barrel.
- Keep **one** definition per decorator, re-exported from the barrel — don't add
  a second inline copy of an existing decorator.

## Shared DTOs / types / constants / enums

- `common/dto`: response envelopes are **plain classes**, no decorators —
  `ResponseDto<T>` and `PaginatedResponseDto<T>` (+ `PaginationMeta` / `CursorMeta`).
  **Input** query DTOs are the exception: `PaginationQueryDto` and `CursorQueryDto`
  carry `class-validator` + `@Type` decorators so `@Query()` binds and validates them
  (see `backend-input-validation`). The pagination helpers that consume these live in
  `common/helpers` (`paginate`, `paginateByCursor`). (`PaginationDto` is legacy
  constructor-based and not `@Query`-bindable — use `PaginationQueryDto`.)
- `common/types`: `type` aliases.
- `common/constants`: `UPPER_SNAKE` exported consts (e.g. `MAX_PAGE_SIZE`). Reuse
  these instead of magic numbers.
- `common/enums`: shared `enum` declarations, one per `*.enum.ts` file, re-exported
  from the `enums/` barrel. Import via `@common/enums`.

## Where does a const/enum belong? (scope decision)

Decide by **how many modules use it** — not by its data type:

| Used by                                                 | Put it in                                     | Import via                           |
| ------------------------------------------------------- | --------------------------------------------- | ------------------------------------ |
| ≥2 modules, or cross-cutting code (guards/filters/etc.) | `common/constants` or `common/enums`          | `@common/constants`, `@common/enums` |
| Exactly one module                                      | that module's `constants/` or `enums/` folder | `../constants`, `../enums`           |
| A DI token tied to an interface                         | next to that interface in its module          | relative import                      |

**Start module-local; promote to `common/` only when a second module needs it.**
Pushing everything into `common/` early creates a god-barrel and risks circular
deps. See module-local layout in `backend-module-conventions`.

## enum vs const — which to use

- **`enum`** for a **fixed set of named values** (a status, type, category, role).
  Preferred here because it plugs straight into `@IsEnum()` (class-validator DTOs),
  MikroORM native enum columns, and Swagger `@ApiProperty({ enum: ... })`.
  Member names `UPPER_SNAKE_CASE`, string values `lowercase`:
  `enum UserType { ADMIN = 'admin', EMPLOYEE = 'employee' }`.
- **`const`** (`UPPER_SNAKE`) for a **single scalar** — a threshold, default, or
  limit (`MAX_GOALS = 3`, `DEFAULT_PAGE_SIZE = 20`).
- Avoid `as const` + union for business value-sets — `enum` fits the Nest/ORM/Swagger
  stack better. Replace magic string literals (e.g. `'admin'`/`'employee'`) with the
  shared enum rather than repeating the raw string in guards and services.

## SecurityModule

`@Global()`. Registers `PassportModule` + `JwtModule`, provides `HashService`,
`TokenService`, the JWT strategy, and exports them. Feature modules still import
`SecurityModule` explicitly to get those providers. Add new globally-shared
security providers here.

## Module-style common packages

Some `common/` sub-folders are **not** flat barrels — they are self-contained
NestJS packages with their own `*.module.ts` (`quota/`, `outbox/`, `firebase/`,
`feature-flags/`, `sqs/`, `security/`). A package like this is a module that
happens to live under `common/` because it is cross-cutting; it is **not** exempt
from module conventions.

### When to make it a module-style package (not a flat barrel)

Decide by **complexity**, not by folder name. A cross-cutting concern earns its
own `*.module.ts` package once it grows past a single file:

| The concern is…                                                                 | Shape it as…                                        | Example                          |
| ------------------------------------------------------------------------------- | --------------------------------------------------- | -------------------------------- |
| A single decorator / pipe / filter / type / const with no DI, no state          | A file in the matching **flat barrel** folder       | `filters/`, `decorators/`        |
| One `@Injectable` service (± its module) with providers to wire                 | A **small module-style** package (module + service) | `firebase/`, `feature-flags/`    |
| Multiple collaborating services, and/or its own entities / enums / interfaces / helpers | A **full module-style** package with sub-folders    | `outbox/`, `sqs/`                |

If a concern has several services, persists its own entities, or defines its own
enums/interfaces — **it is complex; build it like `outbox/` or `sqs/`** (full
`services/ entities/ enums/ interfaces/ …` layout per `backend-module-conventions`),
not as a pile of loose files in a barrel. Start small (a single service package
like `firebase/`) and grow into the full layout as it gains entities/enums/more
services — don't pre-build sub-folders you don't yet need.

**Follow `backend-module-conventions` for these**, adapted only for location:

- Same **folder layout** — `services/`, `entities/`, `constants/`, `enums/`,
  `interfaces/`, each with its own `index.ts` barrel; same **kebab-case + role
  suffix** file naming (`*.module.ts`, `*.service.ts`, `*.entity.ts`) and
  PascalCase classes.
- Same **module wiring** — the `*.module.ts` declares providers and `exports` the
  services other code injects. If it's meant to be app-wide, mark it `@Global()`
  (as `QuotaModule`/`SecurityModule` do) and register it once; otherwise import it
  where needed. Don't leave a package that nothing imports.
- Same **barrel + alias** rules — re-export the public surface from the package's
  `index.ts` and import via `@common/<package>` (e.g.
  `import { QuotaService } from '@common/quota'`), not deep relative paths.
- **Don't flatten a module-style package into loose barrel files**, and don't grow
  a flat barrel folder into a de-facto module without giving it a real
  `*.module.ts`. Match the closest existing sibling (`quota/`, `outbox/`).

Entities, schema, and migrations inside these packages are still owned by
`database-schema-management`; DTO validation still follows `backend-input-validation`.

## Common Mistakes

| Mistake                                                     | Fix                                                                                |
| ----------------------------------------------------------- | ---------------------------------------------------------------------------------- |
| Expecting `common/exceptions` errors to return HTTP 404/400 | They extend plain `Error`; throw a NestJS `HttpException` subclass for HTTP status |
| Assuming `user.role` is on `request.user`                   | The strategy sets `user.type`; add to the payload if you need another field        |
| Adding a 2nd inline copy of a param decorator               | Keep one `*.decorator.ts`, re-export from the barrel                               |
| Repeating a magic string (`'admin'`) across files           | Model it as a shared `enum` in `common/enums` and reference that                   |
| Dumping a single-module const/enum into `common/`           | Keep it module-local; promote only when a 2nd module needs it                      |
| Building a module-style package (`quota/`-like) as loose barrel files | Give it a `*.module.ts` and follow `backend-module-conventions` layout/wiring |
| Relative `../../common` imports in new code                 | Use the `@common/*` alias                                                          |

## Cross-References

- Using these primitives inside a feature module → `backend-module-conventions`.
- Layout/wiring rules for module-style `common/` packages → `backend-module-conventions`.
- Aliases break under Jest without `moduleNameMapper` → `backend-testing-conventions`.
- Auth/permission changes touching the public contract → `api-contract-management`.
 