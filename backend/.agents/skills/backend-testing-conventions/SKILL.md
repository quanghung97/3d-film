---
name: backend-testing-conventions
description: Use when writing or running backend tests — unit specs for services/controllers, e2e specs, mocking NestJS providers, asserting exceptions, or running jest. Covers where tests live (the test/ folder), file naming, @nestjs/testing setup, overrideGuard, and run commands.
metadata:
  type: reference
---

# Backend Testing Conventions

Jest + `@nestjs/testing` + supertest.

## When to Use

- Writing a unit spec for a service or controller
- Writing an e2e spec for HTTP endpoints
- Mocking providers or asserting exceptions

## The Rule

**Every test file must begin with `// @ts-nocheck` as the very first line.**

This applies to all files matching `*.spec.ts`, `*.test.ts`, and `*.e2e-spec.ts`.
Add it before any imports or describe blocks — no exceptions.

```ts
// @ts-nocheck
import { Test } from '@nestjs/testing';
// ...
```

**Write tests in the `test/` folder, mirroring the module layout.** Keep test code
out of `src/`. The `test/` tree mirrors `src/modules/<feature>/` so a spec sits at the
same relative path as the code it covers — see `backend-module-conventions` for the
source layout being mirrored.

```
test/modules/<feature>/
  controllers/<feature>.controller.spec.ts   # unit — npm run test
  services/<feature>.service.spec.ts          # unit — npm run test
  <feature>.e2e-spec.ts                        # e2e  — npm run test:e2e
```

| Scope              | File path                                                      | Run             |
| ------------------ | -------------------------------------------------------------- | --------------- |
| Unit / integration | `test/modules/<feature>/{controllers,services}/<name>.spec.ts` | `npm run test`     |
| E2E                | `test/modules/<feature>/<name>.e2e-spec.ts`                    | `npm run test:e2e` |

The frameworks are already devDependencies — no new packages needed.

### Jest config (already wired)

Unit discovery of `test/` relies on the `jest` block in `package.json`: `roots` includes
`<rootDir>/../test` (so `npm run test` scans `test/`, not just `src/`), and `moduleNameMapper`
resolves `@/*` and `@common/*` under ts-jest. Both are already configured — write specs
using the `@/` alias freely. The e2e suite uses `test/jest-e2e.json` (`rootDir: "."`) and
matches only `*.e2e-spec.ts`, so the two suites never overlap.

## Unit Spec Pattern (`@nestjs/testing`)

Build a testing module and **override real dependencies with mocks** via the DI
token. Don't `jest.mock()` deep libs — mock the injected service.

This spec lives at `test/modules/company/services/company.service.spec.ts` — mirroring
`src/modules/company/services/company.service.ts` — and imports the service via the `@/`
alias (resolved by `moduleNameMapper`, see above):

```ts
import { Test } from '@nestjs/testing';
import { BadRequestException } from '@nestjs/common';
import { CompanyService } from '@/modules/company/services/company.service';

describe('CompanyService', () => {
  let service: CompanyService;

  beforeEach(async () => {
    const moduleRef = await Test.createTestingModule({
      providers: [
        CompanyService,
        // { provide: SomeDependency, useValue: { method: jest.fn() } },
      ],
    }).compile();
    service = moduleRef.get(CompanyService);
  });

  it('rejects a duplicate', async () => {
    await expect(service.create(/* duplicate */)).rejects.toBeInstanceOf(
      BadRequestException,
    );
  });
});
```

- Assert NestJS exceptions with `rejects.toBeInstanceOf(BadRequestException)`.
- Verify sensitive fields are stripped from returned DTOs.

## Controller Spec

Mock the service entirely and assert delegation:
`{ provide: CompanyService, useValue: { create: jest.fn() } }`.

For guarded routes, **override the guard** so you don't need a real JWT:

```ts
Test.createTestingModule({
  controllers: [CompanyController],
  providers: [{ provide: CompanyService, useValue: mock }],
})
  .overrideGuard(JwtAuthGuard)
  .useValue({ canActivate: () => true })
  .overrideGuard(AdminGuard)
  .useValue({ canActivate: () => true })
  .compile();
```

## E2E Spec

`Test.createTestingModule(...).compile()`, `createNestApplication()`,
`await app.init()`, drive with `supertest`, and `await app.close()` afterwards.
Import style is the default `import request from 'supertest'`.

## Run Commands (from `backend/`)

| Command           | Purpose        |
| ----------------- | -------------- |
| `npm run test`       | all unit specs |
| `npm run test:watch` | watch mode     |
| `npm run test:cov`   | coverage       |
| `npm run test:e2e`   | e2e suite      |

Verifying tests pass is a completion gate — see `verification-before-completion`.

## Coverage Threshold (80%)

`npm run test:cov` enforces a **global 80% minimum** on branches, functions, lines,
and statements via the `coverageThreshold` block in `package.json`'s `jest`
config. Jest exits non-zero when any metric drops below 80%, so this is a hard
gate locally and in CI — not a guideline.

Bootstrap and declaration-only files are excluded from the denominator (they hold
no testable logic), so the percentage reflects real code:

| Excluded from coverage | Why                                  |
| ---------------------- | ------------------------------------ |
| `main.ts`              | App bootstrap, no branching logic    |
| `*.module.ts`          | DI wiring, exercised by e2e/boot     |
| `*.dto.ts`             | class-validator decorators, no logic |
| `*.entity.ts`          | Data shape declarations              |

When you add a service/controller/guard with real logic, write its spec so the
gate stays green. Check locally before claiming done:

```
npm run test:cov   # must exit 0; reports a table + any files under 80%
```

Don't lower the threshold or widen the exclusion list to make a red bar pass —
write the missing test instead.

## Common Mistakes

| Mistake                                                        | Fix                                                                     |
| -------------------------------------------------------------- | ----------------------------------------------------------------------- |
| Missing `// @ts-nocheck` at top of file                        | Add it as the very first line of every test file                        |
| Putting specs in `src/`                                        | Write them in `test/`                                                   |
| Flat `test/<name>.spec.ts` instead of mirroring `src/modules/` | Place at `test/modules/<feature>/{controllers,services}/<name>.spec.ts` |
| `jest.mock(...)` to fake a dependency                          | Override the injected provider via DI token                             |
| Needing a real JWT for guarded routes                          | `overrideGuard(...).useValue({ canActivate: () => true })`              |
| `import * as request from 'supertest'`                         | Use the default `import request from 'supertest'`                       |

## Cross-References

- Module structure under test → `backend-module-conventions`.
- Shared mocks (guards, services) → `backend-common-conventions`.
- TDD discipline (red-green) → `test-driven-development`.
- Claiming tests pass → `verification-before-completion`.
