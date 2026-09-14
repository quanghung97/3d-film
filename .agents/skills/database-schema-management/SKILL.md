---
name: database-schema-management
description: Use when changes affect the persistence layer — database tables, columns, data types, nullability, constraints (FK/unique/check), indexes, migrations, backfills, ORM schema (e.g. MikroORM/Drizzle/Prisma), or data integrity
---

# Database Schema Management

## Artifact scope

Keep a small schema analysis inline in the implementation plan. Use the separate reference artifact below for substantial migration/rollout decisions or a requested deliverable. This affects documentation size only: compatibility, constraints, backfill safety, and migration verification remain necessary.

## Overview

A schema change is a data change. An ORM type-checking does not prove the migration applies cleanly, rolls back, preserves existing rows, or keeps the spec, queries, and constraints in sync.

**Core principle:** The schema spec leads the migration. Keep the living database spec, the ORM schema, and the migration consistent; never ship a migration whose forward/rollback path and data impact you have not classified.

**House methodology:** When the workspace uses `docs/specs/` (structure in `docs/README.md`), the living database spec under `docs/specs/design/database/` is a source of truth alongside the ORM schema (`src/db/schema/*.ts`) and migrations. This skill keeps `docs/specs/design/database/` updated in lockstep with the implemented schema. Follow the house conventions: PostgreSQL type names (`uuid`, `text`, `varchar(N)`, `boolean`, `integer`, `bigint`, `timestamptz`, `jsonb`, `bytea` — never `string`/`int`/`Date`), `snake_case` plural tables and `snake_case` columns, PK `id uuid`, timestamps `created_at`/`updated_at timestamptz`, and a `dependencies` link to the `srs/04-features/<feature>.md` the schema implements. One file per concern (related table group); split when a file exceeds ~400 lines. Each table keeps Purpose, schema table, Indexes (with reasons), and Constraints.

**Naming & type conventions (check every entity/migration against this table — not just new ones you write):**

| Element                              | Rule                                                                 | Example |
| ------------------------------------- | --------------------------------------------------------------------- | ------- |
| Table name                            | `snake_case`, **plural**                                              | `tableName: 'users'`, not `'user'` |
| Column name (`fieldName`)             | `snake_case`, singular, matches the entity property                   | `userId` → `fieldName: 'user_id'` |
| Primary key                           | `id`, `type: 'uuid'`, `defaultRaw: 'gen_random_uuid()'`                | via `BaseEntity`/`baseEntitySchema` |
| Foreign-key-like column (`*Id`)       | `type: 'uuid'` — same type as the PK it points to, never `'string'`   | `userId: { type: 'uuid', fieldName: 'user_id' }` |
| Timestamps                            | `createdAt`/`updatedAt`, PG type `timestamptz`, via `BaseEntity`       | not `Date`/`timestamp` |
| Named unique/index constraint         | `<plural_table>_<column(s)>_unique` / `<plural_table>_<column(s)>_index` | `users_email_index` |

Grep for drift before calling a schema task done: `grep -rn "tableName:" src --include="*.entity.ts"` (every value plural) and `grep -rn "Id: { type: 'string'" src --include="*.entity.ts"` (should be empty — FK-like columns must be `'uuid'`).

**Boundary vs api-contract-management:** This skill owns the storage layer (tables, columns, constraints, indexes, migrations, data integrity). [api-contract-management](../api-contract-management/SKILL.md) owns the producer-consumer integration surface (REST/GraphQL/gRPC/events/generated clients). A feature can touch both — run each for its own surface and link both artifacts from the plan.

**Planning integration:** For substantial migrations needing a separate reference, save the schema analysis as `docs/specs/planning/[feature]/YYYY-MM-DD-database.md`. The implementation plan at `docs/specs/planning/[feature]/YYYY-MM-DD-plan.md` must link this file as a reference.

**Code graph context (only for unresolved relationships; reuse an already checked root index):** Use MCP CodeGraph to locate table definitions, ORM models, repositories/queries, and migration files quickly. Check `codegraph_status` if not already checked for this task, use `codegraph_explore` for the schema-to-query flow, and use callers/callees or `codegraph_impact` for code affected by a column/table change. Confirm only stale or decision-critical findings against the actual source before writing migration decisions.

## When To Use

Use for changes involving:

- Adding, renaming, or dropping a table or column
- Changing a column type, length, nullability, or default
- Adding or changing primary keys, foreign keys, unique or check constraints
- Adding, changing, or removing indexes
- Writing or editing a migration (forward and rollback), backfill, or data transformation — migration files must be **generated via the project's npm script** (e.g. `db:migration:create`); do not write migration files by hand
- Changing the ORM schema (`src/db/schema/*.ts`) or anything the living `docs/specs/design/database/` spec describes

## Process

1. **Find the source of truth**
   Locate the living database spec under `docs/specs/design/database/`, the ORM schema (`src/db/schema/*.ts`), and the existing migrations. The spec states the intended schema and the `REQ-ID`s it implements; the migrations are the applied history. Reconcile all three before changing anything.

2. **Classify migration compatibility**

   | Change                              | Compatibility                                   |
   | ----------------------------------- | ----------------------------------------------- |
   | Add nullable column / new table     | Safe additive                                   |
   | Add column NOT NULL without default | Breaking on tables with rows                     |
   | Add column NOT NULL with default    | Usually safe (mind large-table rewrite/lock)     |
   | Drop or rename column/table         | Breaking — use expand-contract                   |
   | Change type/length/nullability      | Usually breaking; may need cast + backfill       |
   | Add/change constraint (FK/unique/check) | Breaking if existing rows violate it         |
   | Add index on a large table          | Locking unless created concurrently/online       |
   | Backfill / data transform           | Needs batching, idempotency, and a downtime note |

   If breaking, require an explicit plan: expand-contract (add new → backfill → switch reads/writes → drop old), batched backfill, concurrent index build, or a coordinated release with downtime stated.

3. **Update all surfaces**
   Update the living spec in `docs/specs/design/database/`, the ORM schema, the forward migration AND its rollback, seed data and test fixtures, affected queries/repositories, and any docs. The spec change comes first.

4. **Build the schema verification matrix**

   | Surface           | Required Check                                            |
   | ----------------- | -------------------------------------------------------- |
   | Migration up/down | Apply forward then rollback on a clean database           |
   | ORM schema        | Build/typecheck; schema matches the living spec           |
   | Data integrity    | Constraint/FK/unique/check tests; existing rows preserved |
   | Query/perf        | Affected queries run; intended index is actually used     |
   | Spec/docs         | `docs/specs/design/database/` updated to match applied schema  |

5. **Write the plan reference artifact**
   When a separate migration reference is needed, save a focused schema reference at `docs/specs/planning/[feature]/YYYY-MM-DD-database.md`:

   ```markdown
   ---
   status: active   # active | superseded — set to superseded when a newer dated schema reference replaces this one
   ---

   # [Feature Name] Database Schema Reference

   **Plan:** `docs/specs/planning/[feature]/YYYY-MM-DD-plan.md`
   **Living spec:** `docs/specs/design/database/NN-<name>.md`
   **Compatibility:** Safe additive | Breaking | Needs backfill / expand-contract

   ## Tables Touched

   | Table   | Change                | Columns / Types        | Constraints / Indexes      | REQ-ID |
   | ------- | --------------------- | ---------------------- | -------------------------- | ------ |
   | [table] | [add/alter/drop/...]  | [column : pg-type]     | [FK/unique/check/index]    | [REQ-] |

   ## Migration Plan

   [Forward steps + rollback. For breaking changes: expand-contract sequence,
   backfill batching/idempotency, index build strategy, lock/downtime notes.]

   ## Verification Matrix

   | Surface           | Required Check                          | Plan Task |
   | ----------------- | --------------------------------------- | --------- |
   | Migration up/down | [apply + rollback command]              | [Task N]  |
   | ORM schema        | [build/typecheck command]               | [Task N]  |
   | Data integrity    | [constraint/FK/unique test]             | [Task N]  |
   | Query/perf        | [query + EXPLAIN/index check]           | [Task N]  |
   | Spec/docs         | [design/database/ diff]                 | [Task N]  |
   ```

   Keep implementation detail in the plan; keep schema decisions, table-level changes, migration strategy, and verification requirements here.

6. **Report data risk**
   State whether the change is safe-additive or breaking, whether a backfill or downtime is required, whether rollback was tested, and any data that could not be verified.

## Quick Reference

| Symptom                          | Check                                                   |
| -------------------------------- | ------------------------------------------------------- |
| New required column              | Provide default or backfill before NOT NULL             |
| Column renamed/removed           | Use expand-contract; do not rename in place             |
| Type changed                     | Plan cast + backfill; verify existing rows convert      |
| New constraint added             | Check existing rows satisfy it before enabling          |
| New index on large table         | Build concurrently/online to avoid locking              |
| ORM schema edited                | Update `docs/specs/design/database/` and write the migration |

## Common Mistakes

- Writing a forward migration with no tested rollback.
- Adding a NOT NULL column without a default on a table that already has rows.
- Renaming or dropping a column in place instead of expand-contract.
- Editing the ORM schema but leaving `docs/specs/design/database/` stale.
- Adding an index without recording why it exists.
- Backfilling in one statement instead of batches, locking the table.
- Treating an ORM typecheck as proof the migration applies and preserves data.
- Writing migration files by hand instead of generating them with the project's npm script (`db:migration:create`).
- Singular `tableName` (e.g. `'user'` instead of `'users'`) — the naming rule is easy to miss because it's stated once in prose; **grep it explicitly** (see Naming & type conventions above) instead of eyeballing a new entity in isolation.
- FK-like `*Id` column typed `'string'` instead of `'uuid'` — silently accepted by MikroORM/Postgres (both cast fine) so it never surfaces as an error, only as a future integrity/index-type mismatch once a real FK constraint is added.
- Adding a cross-table `*Id` column without at least an index (or an explicit note why not) — every existing FK-like column in this codebase has one; skipping it turns lookups into seq scans.
