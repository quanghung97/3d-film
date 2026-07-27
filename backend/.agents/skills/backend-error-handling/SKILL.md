---
name: backend-error-handling
description: Use when a backend service or controller needs to signal or shape an error — returning a 4xx/5xx, an "if not found / invalid / conflict" branch, try/catch around a controller, formatting an error JSON body, mapping a domain exception to a status, or wiring/registering a NestJS exception filter. Covers throwing HttpExceptions from services, never formatting errors in controllers, and the global + custom ExceptionFilter setup.
metadata:
  type: technique
---

# Backend Error Handling

Errors travel **one way**: a service **throws**, the controller **does nothing**,
and a NestJS **exception filter** turns the throw into the HTTP response. There is
exactly one place that builds an error body — the global filter — so every route
returns the same shape and no stack trace ever reaches a client.

This is a **discipline skill**: the rules below are the contract, not a style
preference. `backend-common-conventions` owns _which class_ to throw (built-in vs
domain `Error`); this skill owns _the end-to-end flow_ — throw → propagate →
filter → response — and how the filters are built and registered.

## When to Use

- A service method has an "if not found / invalid input / conflict / forbidden" branch
- You are about to write `try { … } catch` in a **controller**, or `res.status().json()`
- You need a uniform error JSON body, or a 500 that hides internals
- A domain error (`BusinessException`, `TenantException`, `ValidationException`) must
  become a real HTTP status
- Adding or registering an `ExceptionFilter` (global or per-type)

## The Three Rules

1. **Services throw, never return errors.** Signal failure by `throw`ing an
   exception — never return `null`, `{ error }`, `{ success: false }`, a tuple, or
   an HTTP-shaped object to mean "it failed". The caller (and the filter) rely on
   the throw. A method's return type is the _success_ type only.

2. **Controllers never shape errors.** No `try/catch` to build a response, no
   `res.status(...).json(...)`, no manual `{ statusCode, message }`. The controller
   `await`s the service and returns the success DTO. Any throw flows past it to the
   filter. (A `try/catch` is allowed only to _re-throw_ a translated exception, e.g.
   wrapping a third-party error in an `HttpException` — never to emit a response.)

3. **One filter builds every error body.** The global `AllExceptionsFilter` is the
   single sink. Adding a new error type means teaching the filter (or adding a
   focused `@Catch(SpecificError)` filter), not formatting in a controller.

## What a service throws

Per `backend-common-conventions`: throw a **NestJS built-in** to get an HTTP status
directly — `NotFoundException` (404), `BadRequestException` (400),
`ConflictException` (409), `ForbiddenException` (403), `UnauthorizedException` (401).
The `@common/exceptions` domain errors extend plain `Error` and carry **no** status;
they are mapped to a status **by the filter** (below).

```ts
// service — throws for failure, returns the success DTO only
async deactivate(id: string): Promise<CompanyDto> {
  if (!id?.trim()) throw new BadRequestException('Company id must not be empty');
  const company = await this.em.findOne(Company, { id });
  if (!company) throw new NotFoundException(`Company ${id} not found`);
  if (!company.isActive) throw new ConflictException(`Company ${id} already inactive`);
  company.isActive = false;
  await this.em.flush();
  return this.toCompanyDto(company);
}
```

```ts
// controller — thin: await + return. No try/catch, no res.*, no error shaping.
@Patch(':id/deactivate')
deactivate(@Param('id') id: string): Promise<CompanyDto> {
  return this.companyService.deactivate(id);
}
```

## The global filter — catch ALL, map domain errors, hide 500 internals

The repo ships `AllExceptionsFilter` as `@Catch(HttpException)` **only** and **does
not register it**. As-is it ignores domain errors and any unexpected throw, which
leak as a default 500 with a stack. Fix both: widen `@Catch()` to catch everything,
map the domain exceptions, and scrub unanticipated errors to a clean 500.

```ts
// src/common/filters/index.ts
import {
  ExceptionFilter,
  Catch,
  ArgumentsHost,
  HttpException,
  HttpStatus,
  Logger,
} from '@nestjs/common';
import { Response } from 'express';
import {
  BusinessException,
  TenantException,
  ValidationException,
} from '@common/exceptions';

@Catch() // no argument = catch EVERYTHING, not just HttpException
export class AllExceptionsFilter implements ExceptionFilter {
  private readonly logger = new Logger(AllExceptionsFilter.name);

  catch(exception: unknown, host: ArgumentsHost) {
    const res = host.switchToHttp().getResponse<Response>();
    const { status, message } = this.resolve(exception);
    if (status >= HttpStatus.INTERNAL_SERVER_ERROR) {
      this.logger.error(
        exception instanceof Error ? exception.stack : String(exception),
      );
    }
    res
      .status(status)
      .json({
        statusCode: status,
        message,
        timestamp: new Date().toISOString(),
      });
  }

  private resolve(e: unknown): { status: number; message: unknown } {
    if (e instanceof HttpException)
      return { status: e.getStatus(), message: e.getResponse() };
    if (e instanceof BusinessException)
      return { status: HttpStatus.CONFLICT, message: e.message }; // 409
    if (e instanceof TenantException)
      return { status: HttpStatus.FORBIDDEN, message: e.message }; // 403
    if (e instanceof ValidationException)
      return { status: HttpStatus.BAD_REQUEST, message: e.message }; // 400
    return {
      status: HttpStatus.INTERNAL_SERVER_ERROR,
      message: 'Internal server error',
    }; // scrub
  }
}
```

The 500 branch returns a fixed string and logs the real error **server-side only** —
the stack never reaches the client, and because the throw is handled by the filter
the process stays alive (it is not an `unhandledRejection`).

## Registering the filter — use APP_FILTER (pick one way)

Register **once**, globally, via the `APP_FILTER` provider in `AppModule` — **not**
`app.useGlobalFilters(new …())` in `main.ts`. `APP_FILTER` constructs the filter
through DI, so it can inject `Logger` / config / other providers; the `main.ts` form
cannot. Choose this one way and don't mix the two.

```ts
// src/app.module.ts
import { APP_FILTER } from '@nestjs/core';
import { AllExceptionsFilter } from '@common/filters';

@Module({
  providers: [{ provide: APP_FILTER, useClass: AllExceptionsFilter }],
})
export class AppModule {}
```

## Custom filter for a specific error type

When one error type needs bespoke handling (extra headers, a different body, a
metric), add a **focused** filter instead of an `if` branch — Nest applies the
most specific `@Catch` match. Keep the catch-all `AllExceptionsFilter` as the
backstop; register both via `APP_FILTER`.

```ts
@Catch(TenantException)
export class TenantExceptionFilter implements ExceptionFilter {
  catch(exception: TenantException, host: ArgumentsHost) {
    const res = host.switchToHttp().getResponse<Response>();
    res.status(HttpStatus.FORBIDDEN).json({
      statusCode: HttpStatus.FORBIDDEN,
      error: 'TENANT_FORBIDDEN',
      message: exception.message,
      timestamp: new Date().toISOString(),
    });
  }
}
// providers: [{ provide: APP_FILTER, useClass: TenantExceptionFilter }, { provide: APP_FILTER, useClass: AllExceptionsFilter }]
```

## Rationalizations — and the reality

| Rationalization                                                                   | Reality                                                                                                                                              |
| --------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------- |
| "I'll return `null` / `{ error }` and let the controller turn it into a response" | The controller then has to _know_ failure shapes and format them — that IS manual error formatting. Throw; the filter handles it.                    |
| "A quick `try/catch` in the controller is clearer"                                | It duplicates the filter, drifts the body shape per route, and risks leaking internals. The controller stays thin; the filter is the one place.      |
| "`res.status(409).json(...)` is the same thing"                                   | It bypasses the filter, so this route's body diverges from every other and won't get the 500-scrubbing/logging. Throw a `ConflictException` instead. |
| "Throwing `BusinessException` already gives 409"                                  | No — it extends plain `Error`, so without the filter mapping it's an unhandled 500 with a stack. Map it in the filter.                               |
| "I'll register the filter with `useGlobalFilters` in main.ts"                     | Works, but can't inject `Logger`/providers and competes with the `APP_FILTER` convention. Use `APP_FILTER` in `AppModule`.                           |
| "Sending the error/stack helps the client debug"                                  | It leaks internals and is inconsistent. Log server-side; return a generic 500 body.                                                                  |

## Red Flags — STOP

- `res.status(...)` / `res.json(...)` / `reply.send(...)` inside a controller
- `try/catch` in a controller that builds a response instead of re-throwing
- A service returning `null` / `false` / `{ error }` / `{ success: false }` to mean failure
- Building `{ statusCode, message }` anywhere other than a filter
- A `@Catch(HttpException)`-only global filter (domain + unexpected errors leak)
- The filter defined but never registered (`APP_FILTER` / `useGlobalFilters` absent)
- A raw stack trace or DB/ORM message in a client response body

## Common Mistakes

| Mistake                                                       | Fix                                                                         |
| ------------------------------------------------------------- | --------------------------------------------------------------------------- |
| Controller `try/catch` → `res.status().json()`                | Remove it; service throws, filter formats                                   |
| Service returns `null` for "not found"                        | `throw new NotFoundException(...)`                                          |
| `BusinessException` expected to be 409 with no filter mapping | Map it in `AllExceptionsFilter.resolve()`                                   |
| `@Catch(HttpException)` global filter                         | `@Catch()` (catch-all) + domain mapping + 500 scrub                         |
| Filter written but unregistered                               | Add `{ provide: APP_FILTER, useClass: AllExceptionsFilter }` to `AppModule` |
| Unexpected error returns a stack to the client                | Generic 500 body; `logger.error(stack)` server-side                         |

## Cross-References

- The catalog code → translated message mapping, the `errors`/`notifications` JSON namespaces, `en`/`vi` files, language resolution → `backend-i18n-conventions`.
- Which class to throw (built-in vs domain `Error`), the `@common` alias, filters folder → `backend-common-conventions`.
- Where the throw belongs (service responsibility, orchestration) → `backend-service-responsibility`.
- Controller/service/module folder layout & wiring → `backend-module-conventions`.
- Asserting thrown exceptions in specs (`overrideProvider`, `rejects.toThrow`) → `backend-testing-conventions`.
- Error responses that change the public API contract (new status codes/bodies) → `api-contract-management`.
