---
name: api-contract-management
description: Use when changes affect contracts between producers and consumers, including REST, OpenAPI, Swagger, GraphQL, gRPC, protobuf, webhooks, events, generated clients, SDKs, or backend/frontend/mobile integration boundaries
---

# API Contract Management

## Overview

API changes are producer-consumer changes. A backend test passing does not prove frontend, mobile, SDK, webhook, or event consumers still understand the contract.

**Core principle:** Identify the contract source of truth, preserve compatibility unless a breaking change is explicit, then verify both producer and consumers.

**House methodology:** When the workspace uses `docs/specs/` (structure in `docs/README.md`), the living API contract spec under `docs/specs/design/api/` is a source of truth alongside the code/OpenAPI/schema. This skill keeps `docs/specs/design/api/` updated in lockstep with the implemented contract, following the house conventions and recording the `REQ-ID`s each endpoint implements. (Storage-layer schema lives in `docs/specs/design/database/` and is owned by [database-schema-management](../database-schema-management/SKILL.md); a feature can touch both.)

**Planning integration:** Keep small compatibility analyses inline in the plan. For substantial changes needing a separate maintained reference, save the contract analysis as `docs/specs/planning/[feature]/[detail]-YYYY-MM-DD-api-contract.md`. The implementation plan at `docs/specs/planning/[feature]/[detail]-YYYY-MM-DD-plan.md` must link this file as a reference.

**Code graph context (only for unresolved relationships; reuse an already checked root index):** Use MCP CodeGraph to locate endpoint, schema, generated-client, and consumer relationships quickly. Check `codegraph_status` if not already checked for this task, use `codegraph_explore` for the producer-consumer flow, and use callers/callees or `codegraph_impact` for affected consumers. Confirm only stale or decision-critical findings against the actual source files before writing compatibility decisions, especially when CodeGraph reports stale index data.

## When To Use

Use for changes involving:

- REST routes, request/response DTOs, status codes, headers, auth, pagination, errors, or versioning
- OpenAPI/Swagger specs, GraphQL schemas/resolvers, gRPC/protobuf definitions, webhooks, queues, or event payloads
- Generated clients, SDKs, typed API layers, mocks, fixtures, contract tests, or shared schema packages
- Any backend change that frontend/mobile/third-party clients consume

## Process

1. **Find the source of truth**
   Determine whether the contract is code-first, spec-first, schema-first, or generated. Examples: OpenAPI file, Swagger annotations, GraphQL schema, `.proto`, shared TypeScript types, event schema. In this workspace also check the living API design spec at `docs/specs/design/api/`, which states the intended contract and the `REQ-ID`s it implements.

2. **Classify compatibility**

   | Change                         | Compatibility                   |
   | ------------------------------ | ------------------------------- |
   | Add optional response field    | Usually non-breaking            |
   | Add required request field     | Breaking                        |
   | Rename/remove field            | Breaking                        |
   | Change type/format/nullability | Usually breaking                |
   | Add enum value                 | Risky for strict clients        |
   | Change status/error shape      | Breaking for UI/mobile handling |

   If breaking, require an explicit migration plan: version, deprecate, dual-read/write, feature flag, or coordinated release.

3. **Update all surfaces**
   Update producer code, contract source, generated artifacts, consumer clients, tests, fixtures, docs, and infra config that depends on ports/routes/env.

4. **Build contract verification matrix**

   | Surface           | Required Check                                   |
   | ----------------- | ------------------------------------------------ |
   | Producer          | Handler/resolver/RPC tests and schema generation |
   | Contract artifact | Diff generated OpenAPI/GraphQL/protobuf output   |
   | Consumer          | Frontend/mobile/client tests for changed calls   |
   | Integration       | Smoke test against local stack or contract test  |
   | Docs              | Examples match actual request/response shape     |

5. **Write the plan reference artifact**
   When a separate reference is needed, save a focused contract reference at `docs/specs/planning/[feature]/[detail]-YYYY-MM-DD-api-contract.md`:

   ```markdown
   ---
   status: active   # active | superseded — set to superseded when a newer dated contract replaces this one
   ---

   # [Feature Name] API Contract Reference

   **Plan:** `docs/specs/planning/[feature]/[detail]-YYYY-MM-DD-plan.md`
   **Compatibility:** Backward compatible | Breaking | Risky additive

   ## Source Of Truth

   [Contract file, schema, annotation, proto, generated type, or code-first source]

   ## Contract Surfaces

   | Surface              | Producer          | Consumers                  | Required Updates        |
   | -------------------- | ----------------- | -------------------------- | ----------------------- |
   | [route/schema/event] | [backend/service] | [frontend/mobile/sdk/etc.] | [files/artifacts/tests] |

   ## Compatibility Notes

   [Breaking-change decision, migration/versioning/deprecation plan, or why additive change is safe]

   ## Verification Matrix

   | Surface           | Required Check            | Plan Task |
   | ----------------- | ------------------------- | --------- |
   | Producer          | [test/generation command] | [Task N]  |
   | Contract artifact | [diff/generation command] | [Task N]  |
   | Consumer          | [client/UI/mobile test]   | [Task N]  |
   | Integration       | [contract/smoke test]     | [Task N]  |
   | Docs              | [example/doc check]       | [Task N]  |
   ```

   Keep implementation detail in the plan; keep producer-consumer contract decisions, surfaces, and verification requirements here.

6. **Report contract risk**
   State whether the change is backward compatible, which consumers were checked, and any consumer that could not be verified.

## Quick Reference

| Symptom                | Check                                           |
| ---------------------- | ----------------------------------------------- |
| Backend DTO changed    | Find frontend/mobile/generated client usage     |
| Error response changed | Verify UI/mobile error handling                 |
| Auth/header changed    | Verify clients send and refresh credentials     |
| Schema generated       | Review generated diff, not only source diff     |
| Event/webhook changed  | Verify subscribers and replay/backfill behavior |

## Common Mistakes

- Treating OpenAPI/Swagger as documentation only instead of a contract.
- Updating backend responses without updating generated clients.
- Assuming additive enum/status-code changes are always safe.
- Verifying producer tests but skipping consumers.
- Shipping a breaking change without versioning or a coordinated rollout.
