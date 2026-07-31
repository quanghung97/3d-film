---
name: backend-module-conventions
description: Use when adding or changing a NestJS feature module under backend/src/modules/ — creating an entity, service, controller, DTOs, wiring the module, or registering it in the app. Also covers list/search collection endpoints (always paginated by default) and the @common path alias. Covers the canonical folder layout, file/class naming, barrel exports.
metadata:
  type: reference
---

# Backend Module Conventions

NestJS feature modules under `src/modules/`. This skill defines the **folder
structure** and **example file skeletons** a new module should follow. It does
not prescribe a persistence/ORM choice — defer real persistence to
`database-schema-management`.

## When to Use

- Adding a new feature module (`company`, `employee`, `payroll`, …)
- Adding an entity, service, controller, or DTO to an existing module
- Wiring a module into the app
- Adding/changing a module-style package under `src/common/` (its own
  `*.module.ts`, e.g. `quota/`, `outbox/`) — these follow this same layout; see
  `backend-common-conventions`

## Canonical Folder Layout

Every feature module follows this structure:

```
src/modules/<feature>/
  <feature>.module.ts          # @Module — declares controllers/providers, exports the service
  controllers/<feature>.controller.ts
  services/<feature>.service.ts
  entities/<feature>.entity.ts
  dto/
    create-<feature>.dto.ts
    update-<feature>.dto.ts     # optional
    <feature>.dto.ts           # response DTO (plain class, no decorators)
    index.ts                   # barrel: export * from each dto
  constants/                   # optional — module-local consts (thresholds, limits)
    <topic>.constants.ts
    index.ts                   # barrel: export * from each file
  enums/                       # optional — module-local enums (status/type/category)
    <name>.enum.ts
    index.ts                   # barrel
  interfaces/                  # optional — service result / shared shape types
    <name>.interface.ts
    index.ts                   # barrel
  schedules/                   # optional — @Cron periodic sweeps (one class per schedule)
    <feature>.task.ts           # class <Feature>Task — registered in AppScheduleModule (see below)
```

- `constants/`, `enums/`, `interfaces/`, and `schedules/` are **optional** — add them only when
  the module has its own consts/enums/shared types. Keep a value module-local
  until a second module needs it; promote shared ones to `@common/constants` /
  `@common/enums`. See the scope decision and enum-vs-const rules in
  `backend-common-conventions`.

- Service result/shape `interface`s do **not** live inline in the service file.
  Put each in its own `interfaces/<name>.interface.ts`, re-export from
  `interfaces/index.ts`, and import via the barrel (`import type { OnboardingResult }
from '../interfaces'`). The service and its consumers (controllers) both import
  from `../interfaces`, never from the service file.

- File names are kebab-case with a role suffix: `*.module.ts`, `*.controller.ts`,
  `*.service.ts`, `*.entity.ts`, `*.dto.ts`, `*.interface.ts`.
- Classes are PascalCase.
- Route base is plural; class names are singular (`Company` entity →
  `CompanyController` → `@Controller('companies')`).

## Quick Reference

| Concern               | Convention                                                           |
| --------------------- | -------------------------------------------------------------------- |
| File naming           | kebab-case + role suffix (`*.service.ts`)                            |
| Class naming          | PascalCase                                                           |
| Route base            | `@Controller('plural')`, no leading slash                            |
| Entity base           | extend `BaseEntity` from `@common/entities` for common/audit fields  |
| Controller decorators | guards + optional `@CheckAbilities` + pipes + interceptors + Swagger |
| Module exports        | export the service so other modules can inject it                    |
| Create DTO            | `class-validator` decorators + `@ApiProperty`/`@ApiPropertyOptional` for Swagger |
| Response DTO          | plain class, no decorators; strip secrets before returning           |
| List (`@Get`) endpoint | always paginated — `PaginationQueryDto` in, `PaginatedResponseDto<T>` out (even when not requested) |
| Shared imports        | `@common/*` path alias                                               |

## Entity (skeleton)

An entity **extends `BaseEntity` from `@common/entities`** when it needs the
common fields, and declares only its own feature-specific fields. `BaseEntity`
provides `id`, `createdAt`, `updatedAt`, and the optional `deletedAt`,
`createdBy`, `updatedBy` audit/soft-delete fields — so don't redeclare those.
Extend it in the common case; skip it only for an entity that genuinely needs
none of those fields.

```ts
import { BaseEntity } from '@common/entities';

export class Company extends BaseEntity {
  taxCode!: string;

  name!: string;

  isActive: boolean = true;

  verifiedAt?: Date; // feature-specific nullable field — optional (`?`)
}
```

- The persistence/ORM layer (decorators, table mapping, primary-key generation,
  migrations) is owned by `database-schema-management` — keep the field shape
  here and add persistence there. The ORM base/mapping for `BaseEntity` is set
  up there too.
- A nullable field is declared optional with `?`.
- Don't conflate an entity `role`/`type` field with authorization — see the
  guard conventions in `backend-common-conventions`.

## Service (skeleton)

```ts
@Injectable()
export class CompanyService {
  constructor(/* inject what you need */) {}

  async create(dto: CreateCompanyDto): Promise<CompanyDto> {
    /* ... */
  }
  // findById / update / delete ...

  // ⬇️ A LIST endpoint is ALWAYS paginated by default — even if the user didn't
  // ask for pagination. Bind the @common PaginationQueryDto and return
  // PaginatedResponseDto. See "List endpoints — pagination is the default" below.
  async findAll(
    query: PaginationQueryDto,
  ): Promise<PaginatedResponseDto<CompanyDto>> {
    return paginate(this.em, Company, {}, query, {
      orderBy: { createdAt: 'DESC', id: 'ASC' },
    });
  }

  private toCompanyDto(entity: Company): CompanyDto {
    const { /* secrets, e.g. password */ ...dto } = entity as any;
    return dto;
  }
}
```

## List endpoints — pagination is the default

**Every endpoint that returns a collection (`@Get()` listing rows) is paginated by
default — always, even when the user never mentions pagination.** Do not build a
`findAll(): Promise<CompanyDto[]>` that returns a bare array; the user omitting
"pagination" from the request does not mean they want an unbounded `em.find()`.

The house standard lives in `@common`:

- Input: `PaginationQueryDto` (`page`/`limit`, validated, caps `limit` at
  `DEFAULT_PAGE_SIZE`/`MAX_PAGE_SIZE` in `@common/constants`) — bind it with
  `@Query()`.
- Output: `PaginatedResponseDto<T>` (`{ data, meta }` where `meta: PaginationMeta`
  carries `page`, `limit`, `total`, `totalPages`).
- Helper: `paginate(this.em, Entity, where, query, { orderBy })` builds it.

```ts
// ✅ controller — pagination is the default, not an opt-in
@Get()
findAll(@Query() query: PaginationQueryDto) {
  return this.companyService.findAll(query); // returns PaginatedResponseDto<CompanyDto>
}

// ❌ never — bare array, unbounded query, no metadata
@Get()
findAll(): Promise<CompanyDto[]> {
  return this.companyService.findAll();
}
```

Use **offset** (`PaginationQueryDto` + `paginate()`) for ordinary/admin lists; use
**keyset** (`CursorQueryDto` + `paginateByCursor()`) for infinite-scroll or very
large tables. Both return `PaginatedResponseDto<T>`. The query must always have a
deterministic `orderBy` (a unique/indexed column, usually `createdAt` + `id`) —
`paginate()` adds the `id` tiebreaker already; cursor paging requires it.

Only a non-row **aggregate** (e.g. `GROUP BY status` returning a handful of rows)
may skip pagination — see the boundedness rule in `backend-database-access` (Rule
3). When in doubt, paginate.

- Throw a NestJS built-in (`BadRequestException`, `NotFoundException`,
  `ForbiddenException`) for HTTP errors — see `backend-common-conventions` for
  why the custom domain exceptions are not HTTP-mapped.
- Convert entity → response DTO with a private `to<Entity>Dto` that strips
  sensitive fields (e.g. `password`).

## Controller (skeleton)

A route method typically carries a stack of cross-cutting decorators: guards
(authn/authz), an optional abilities check, pipes (validation/transform),
interceptors, plus Swagger docs. Apply only the ones the route needs.

```ts
@ApiTags('Company') // Swagger tag for grouping
@Controller('companies')
export class CompanyController {
  constructor(private readonly companyService: CompanyService) {}

  @Post()
  @UseGuards(JwtAuthGuard, AdminGuard) // optional
  @CheckAbilities({ action: Action.Create, subject: 'Company' }) // optional ABAC/RBAC
  @UsePipes(new ValidationPipe({ whitelist: true })) // optional
  @UseInterceptors(TransformInterceptor) // optional
  @ApiBearerAuth() // optional
  @ApiOperation({ summary: 'Create a company (Admin only)' }) // required
  @ApiResponse({ status: 201, description: 'Company created' }) // required
  create(@Body() dto: CreateCompanyDto): Promise<CompanyDto> {
    /* ... */
  }
}
```

- `@Controller('plural')` — plural route base, no leading slash. A global prefix
  is applied from `API_PREFIX`, so don't hardcode `/api/v1` in route paths.
- **Guards** — protect a route with `@UseGuards(...)` **and** `@ApiBearerAuth()`.
  Order matters: the auth guard populates `request.user`, later guards read it.
- **`@CheckAbilities` is optional** — a custom ABAC/RBAC decorator paired with a
  policies guard for fine-grained, per-subject permissions beyond the coarse
  `AdminGuard`/`EmployeeGuard`. Use it only where a module needs attribute- or
  resource-level authorization; many routes won't. If the abilities
  infrastructure isn't present, flag that you're introducing it rather than
  assuming it exists.
- **`@UsePipes`** — apply a `ValidationPipe` for DTO validation/transform when
  it isn't already applied globally.
- **`@UseInterceptors`** — for response shaping, logging, etc.
- **`@ApiResponse` / `@ApiOperation`** — document each route's status codes and
  summary.
- Authorization and guard details live in `backend-common-conventions`.

## DTOs

- **Create DTO** uses `class-validator` decorators (`@IsEmail`, `@IsString`,
  `@MinLength(6)`, `@IsOptional` for optional fields) plus a matching
  `@ApiProperty` (required field) or `@ApiPropertyOptional` (field with
  `@IsOptional`) from `@nestjs/swagger` so Swagger renders the request body
  schema and example without a separate `@ApiBody` on the controller. Add
  `example`/`description` on the decorator where it helps Swagger's generated
  example.

```ts
export class CreateCompanyDto {
  @ApiProperty({ example: 'Acme Co' })
  @IsString()
  name!: string;

  @ApiPropertyOptional({ example: '0123456789' })
  @IsOptional()
  @IsString()
  phone?: string;
}
```

- **Response DTO** is a plain class with typed fields, no decorators.
- An **Update DTO** (`update-<feature>.dto.ts`) is optional; add one when you
  need partial-update validation.
- Re-export every DTO from `dto/index.ts` (`export * from './create-...';`) and
  import via the barrel: `import { CreateCompanyDto, CompanyDto } from '../dto';`.
- Centralize secret stripping in the service's `to<Entity>Dto` — return the
  service DTO from the controller rather than stripping inline.

## Module Wiring (two steps — do not skip the second)

1. The module file declares its pieces and exports the service:

```ts
@Module({
  imports: [SecurityModule /* + any persistence registration */],
  controllers: [CompanyController],
  providers: [CompanyService],
  exports: [CompanyService],
})
export class CompanyModule {}
```

2. **Register it in `AppModule`.** A module that isn't added to
   `AppModule.imports` will not be routed (its endpoints 404). Add your module
   to that array.

## Three processes — register in the right entry module

This repo runs **three separate bootable processes**, each with its own entry
module. A class is only instantiated in the process whose entry module imports
its module (or lists it in `providers`). Get this wrong and the thing silently
never runs:

| Process | Entry | Entry module | Runs |
| ------- | ----- | ------------ | ---- |
| API     | `src/main.ts` (`npm run start` / `node dist/main`)            | `AppModule` (`src/app.module.ts`)        | HTTP controllers, HTTP-only services, `@OnEvent` reactions, `JobDispatcher.dispatch` (producer side) |
| Worker  | `src/worker.ts` (`npm run start:worker` / `node dist/worker.js`) | `WorkerModule` (`src/worker.module.ts`) | `@SqsJob` handlers (via `src/worker/jobs/job.module.ts` → `JobModule`). No HTTP. |
| Schedule | `src/schedule.ts` (`npm run start:schedule` / `node dist/schedule.js`) | `AppScheduleModule` (`src/schedule.module.ts`) | `@Cron` task classes (`*.task.ts`) |

- **A `@Cron` task class does NOT run just because it lives under a feature
  module.** `ScheduleModule.forRoot()` only discovers `@Cron` methods on
  providers that are actually instantiated — so the task class must be listed in
  `AppScheduleModule`'s `providers` (and the module holding its injected deps, e.g.
  `NotificationsModule`, in its `imports`). `AppModule` does **not** import
  `ScheduleModule` — so a task listed only in a feature module will never fire.
- **A `@SqsJob` handler runs only in the worker**, not the API. Put it in
  `JobModule` (`src/worker/jobs/`), which only `WorkerModule` imports.
- A task/handler's injected deps may live in a module the entry module otherwise
  doesn't import — register that module's schema with `MikroOrmModule.forFeature([...])`
  in the entry module so the dep finds its entities (see `AppScheduleModule` for
  the worked example: it registers `userSchema`, `notificationSettingSchema`,
  `subscriptionSchema` that its tasks query directly).

## Imports & path alias

- Use the `@common/*` alias for shared code. Prefer the alias over relative
  `../../../common` paths in new code.
- `@/*` and `@common/*` resolve under Jest — a `moduleNameMapper` is already configured in
  `package.json`, so specs can import aliased code directly. See `backend-testing-conventions`.

## Common Mistakes

| Mistake                                               | Fix                                                       |
| ----------------------------------------------------- | --------------------------------------------------------- |
| Forgetting to add the module to `AppModule.imports`   | Routes won't register (404)                               |
| Redeclaring `id`/`createdAt`/`updatedAt` on an entity | Extend `BaseEntity`; declare only feature-specific fields |
| List endpoint returning a bare `Entity[]` / unbounded `em.find()` | Always paginate — `PaginationQueryDto` in, `PaginatedResponseDto<T>` out, even if the user never asked for pagination |
| Returning the entity with secret fields               | Strip via a private `to<Entity>Dto`                       |
| Create DTO has no `@ApiProperty`/`@ApiPropertyOptional` | Swagger can't render the request body schema/example — add them alongside `class-validator` |
| Assuming `@CheckAbilities` infra exists               | It's optional ABAC/RBAC — flag it if you introduce it     |
| Relative `../../../common` imports in new code        | Use the `@common/*` alias                                 |
| Hardcoding `/api/v1` in a route                       | A global prefix is applied from `API_PREFIX`              |

## Cross-References

- Persistence, entities, schema, migrations → `database-schema-management`.
- Shared guards/decorators/exceptions used by the module → `backend-common-conventions`.
- Where a const/enum belongs (module-local vs `@common`) and enum-vs-const →
  `backend-common-conventions`.
- DTO validation depends on a global `ValidationPipe` → `backend-common-conventions`.
- Any change to the HTTP contract consumed by frontend/mobile →
  `api-contract-management` + the root planning flow (per backend `AGENTS.md`).
- Writing specs for the module → `backend-testing-conventions`.
 