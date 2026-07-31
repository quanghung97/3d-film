---
name: backend-database-access
description: Use when a backend service reads or writes the database — fetching a relation/list, building a report or aggregate, adding a list/search endpoint, a read-modify-write update, or choosing ORM vs raw SQL. Covers killing N+1 queries, ORM-first then raw, bounded results, column projection, index-awareness, and atomic writes.
metadata:
  type: technique
---

# Backend Database Access

How a NestJS service should talk to the database: **no N+1**, **ORM first / raw SQL
last**, every query **bounded, projected, index-aware**, every multi-step write **atomic**.
This is a discipline skill — the rules are checks you run before committing a query, not
suggestions. Persistence wiring (entities, migrations, schema) is owned by
`database-schema-management`; this skill owns the _query shape_.

> **ORM: MikroORM v7** (`@mikro-orm/postgresql`) is wired. Entities use the class-less
> `EntitySchema` builder (see `BaseEntity` + `baseEntitySchema` in
> `src/common/entities/base.entity.ts`); a service injects `EntityManager`
> (`constructor(private readonly em: EntityManager) {}`) and queries through `this.em`
> (`em.find`, `em.findOne`, `em.findAndCount`, `em.findByCursor`, `em.transactional`,
> `em.createQueryBuilder`). The examples below use the real v7 API. The _principles_ are
> what's mandatory; adapt the exact options to the call site.

## When to Use

- Fetching a parent and its children/relations (company→employees, order→customer)
- Any `find`/`list`/`search` that returns more than one row
- A report or aggregate (SUM/COUNT/GROUP BY)
- A read-then-write (debit a balance, increment a counter, toggle a status)
- Deciding between an ORM call and raw SQL
- Reviewing a service method that loops over rows

## The Five Rules (run as a checklist before committing any query)

```
1. N+1?        No query inside a loop/.map() over rows. One round trip for the set.
2. ORM first?  Used the ORM/relations. Raw SQL only with a written reason.
3. Bounded?    The result set has a known upper bound — pagination/LIMIT, or an
               aggregate whose row count is naturally small. No unbounded row scan.
4. Projected?  Selecting the columns you need, not SELECT * for a wide read.
5. Atomic?     Read-modify-write and multi-row writes run in one transaction.
```

If you can't tick all five, the query isn't done. Index-awareness (rule 3½) rides along
with rule 3: name the column the `WHERE`/`JOIN`/`ORDER BY` hits and confirm it's indexed.

---

## Rule 1 — Kill N+1

**The trap:** load a list, then issue one more query _per row_. N rows ⇒ N+1 queries.
This is the single most common backend performance bug.

```ts
// ❌ N+1 — one query per order
const orders = await this.em.find(Order, {});
for (const o of orders) {
  o.customer = await this.em.findOne(Customer, { id: o.customerId }); // query inside the loop
}
```

Two ways out, **in order of preference**:

```ts
// ✅ A. Eager-load the relation in ONE query (best when you have a declared relation)
const orders = await this.em.find(Order, {}, { populate: ['customer'] });

// ✅ B. Batch-load + in-memory join (when there is no relation, or across modules)
const orders = await this.em.find(Order, {});
const ids = [...new Set(orders.map((o) => o.customerId))];
const customers = await this.em.find(Customer, { id: { $in: ids } }); // ONE query, IN (...)
const byId = new Map(customers.map((c) => [c.id, c])); // O(1) lookup
const result = orders.map((o) => ({ ...o, customer: byId.get(o.customerId) }));
```

`.map()` over **already-fetched rows** is fine — that's in-memory, not N+1. The rule is:
**no `await <query>` inside a loop over rows.**

| Smell                                                  | Fix                                                                     |
| ------------------------------------------------------ | ----------------------------------------------------------------------- |
| `await this.em.x` inside `for`/`forEach`/`map`/`while` | Eager-load via `populate`, or batch with `{ id: { $in: ids } }` + `Map` |
| Counting children with a query per parent              | One `GROUP BY` aggregate, or count in memory from the populated set     |
| `Promise.all(rows.map(r => this.em.find(...)))`        | Still N+1 — N parallel queries hammer the pool. Batch into one.         |

## Rule 2 — ORM first, raw SQL last

Default to the ORM (relations, query builder, repository methods). It's type-safe,
parameterized (no injection), and portable across the schema-per-tenant setup.

**Reach for raw SQL ONLY when** the ORM genuinely can't express it _and you write the
reason in a comment_: a window function, recursive CTE, a complex GROUP BY the query
builder mangles, or a measured hot path where the ORM's generated SQL is the proven
bottleneck. "It's faster to write raw" is **not** a reason.

```ts
// ✅ ORM query builder for an aggregate — preferred
const rows = await this.em
  .createQueryBuilder(Employee, 'e')
  .select([
    'e.department_id AS departmentId',
    'SUM(e.salary) AS total',
    'COUNT(e.id) AS headcount',
  ])
  .where({ companyId })
  .groupBy('e.department_id')
  .execute(); // raw rows

// ⚠️ Raw SQL — allowed, but say WHY and ALWAYS parameterize
// REASON: window function (running total) the query builder can't express.
// MikroORM v7 has no getKnex()/knex.raw() (v7 dropped Knex for Kysely internally) —
// run raw SQL through em.getConnection().execute(sql, params), placeholders are `?`
// (NOT `$1`-style) regardless of the underlying Postgres driver.
const rows = await this.em.getConnection().execute<{ departmentId: string; total: number }[]>(
  `SELECT department_id AS "departmentId", SUM(salary) OVER (PARTITION BY department_id) AS total
   FROM employees WHERE company_id = ?`,
  [companyId], // ← parameter, never string-concat user input
);
```

**Never** build SQL with string concatenation of caller input — parameterize every value.
**Placeholder syntax:** MikroORM v7 raw queries always use `?` (positional, in order),
never `$1`/`$2`. `em.getConnection().execute()`'s platform layer (`formatQuery`) rewrites
each `?` into the correctly quoted/escaped literal before dispatch — writing `$1` is a
silent no-op (Postgres sees a literal `$1` string, not a bind param) and will not error at
the ORM layer, so it's easy to miss in review.

## Rule 3 — Bound the result set (and watch the index)

A `find()` with no limit loads the whole table. Fine for 10 rows, a memory/latency
incident at 10 million. **The rule is about result cardinality, not endpoint type:**

- **Row-returning lists/searches** (one row per record) — always paginate. This repo
  ships a pagination core in `@common`: `PaginationQueryDto` (offset, validated, caps
  `limit` at 100) + the `paginate()` helper, and `CursorQueryDto` + `paginateByCursor()`
  for keyset/infinite-scroll. Both return `PaginatedResponseDto<T>` (`@common/dto`).
- **Aggregates with a naturally small result** (`GROUP BY department`, `GROUP BY status`)
  are already bounded by the grouping key — they don't need page params. But if the
  grouping key is itself unbounded (group by `user_id`, by day over all history),
  paginate or constrain the range.

The test is: _can this query's row count grow without bound as data grows?_ If yes, bound it.

```ts
// ✅ offset — house helper wraps em.findAndCount + builds the meta envelope
async findAll(query: PaginationQueryDto): Promise<PaginatedResponseDto<AuditLog>> {
  return paginate(this.em, AuditLog, {}, query, {
    orderBy: { createdAt: 'DESC', id: 'ASC' }, // deterministic — required for stable paging
  });
}

// ✅ keyset — for infinite-scroll / large tables; orderBy is REQUIRED by MikroORM
async feed(query: CursorQueryDto): Promise<PaginatedResponseDto<AuditLog>> {
  return paginateByCursor(this.em, AuditLog, {}, query, {
    orderBy: { createdAt: 'DESC', id: 'ASC' },
  });
}
```

- **Order must be deterministic** (a unique/indexed column, usually `createdAt` + `id`),
  or pages overlap/skip rows. The `paginate()` default already adds the `id` tiebreaker.
- **Index the columns you filter and sort on.** Before committing, name them: "filters on
  `company_id`, orders by `created_at` — both indexed." If an index is missing, that's a
  `database-schema-management` change — flag it, don't silently ship a table scan.
- **Keyset over OFFSET for deep/large lists.** `OFFSET 100000` still scans 100k rows;
  cursor pagination (`em.findByCursor`, via `paginateByCursor`) jumps straight there. Use
  keyset for infinite-scroll / very large tables; offset is fine for small admin lists.

## Rule 4 — Project only the columns you need

For a wide table or a hot read, fetching every column (and hydrating full entities) wastes
IO and memory. Select the fields the response actually uses.

```ts
// ❌ loads every column of a wide row just to show a name
const users = await this.em.find(User, {});
// ✅ project — `fields` selects only the listed columns
const users = await this.em.find(User, {}, { fields: ['id', 'email'] });
```

Trimming fields **in the DTO after** a `SELECT *` still paid to fetch and hydrate them —
project at the **query** level for wide/hot reads. (For a narrow table this matters little;
don't contort a simple read for it.)

## Rule 5 — Make multi-step writes atomic

A read-modify-write under concurrency loses updates; a multi-row write that half-fails
corrupts data. Both need a transaction — or, better, a set-based write.

```ts
// ❌ lost update — two requests read 100, both write 90
const acct = await this.em.findOne(Account, { id });
acct.balance -= 10;
await this.em.flush();

// ✅ set-based, atomic in one statement — no read needed
await this.em.nativeUpdate(Account, { id }, { balance: raw('balance - 10') });

// ✅ when you truly need read+multiple writes, one transaction
await this.em.transactional(async (tx) => {
  await tx.nativeUpdate(
    Account,
    { id: fromId },
    { balance: raw('balance - ?', [amount]) },
  );
  await tx.nativeUpdate(
    Account,
    { id: toId },
    { balance: raw('balance + ?', [amount]) },
  );
}); // both commit or both roll back
```

Prefer a **set-based `UPDATE … SET x = x - :n`** over read-then-write whenever the new
value is a function of the old. Use an explicit transaction when several rows/tables must
change together.

## Rule 6 — Fork the EntityManager outside HTTP request context

The injected `EntityManager` is only safely scoped **per HTTP request** (via MikroORM's
request-context middleware). A `@Cron` task, an SQS/queue consumer, or anything else that
runs **outside** an HTTP request has no such context — calling `this.em.find(...)` (or any
other query) directly on the injected EM throws:

```
ValidationError: Using global EntityManager instance methods for context specific actions
is disallowed. If you need to work with the global instance's identity map, use
`allowGlobalContext` configuration option or `fork()` instead.
```

**Fix:** fork a contextual EM at the top of the handler/tick and query through the fork —
never the raw injected `this.em`.

```ts
@Injectable()
export class ReminderTask {
  constructor(private readonly em: EntityManager) {}

  @Cron('* * * * *')
  async tick(): Promise<void> {
    // Fork a contextual EM for this tick, exactly as the HTTP middleware does per request.
    const em = this.em.fork();

    const settings = await em.find(NotificationSetting, { enabled: true }); // ✅ through the fork
    // ...
  }
}
```

This applies to **every** entry point that isn't an HTTP request: `@Cron` tasks (see
`AppScheduleModule` / `backend/src/schedule.ts`, a standalone `ApplicationContext` with no
request middleware at all), SQS/queue job handlers, and any other background/worker code.
`em.transactional(...)` forks internally, so a handler whose only DB access is wrapped in
`em.transactional` is already safe — but a bare `em.find`/`em.findOne`/etc. outside a
transaction still needs an explicit `this.em.fork()` first. Reaching for
`allowGlobalContext` instead of forking is a global config escape hatch that defeats
per-tick isolation — don't use it.

```
❌ this.em.find(...)                         // bare injected EM outside a request → throws
✅ const em = this.em.fork(); em.find(...)   // forked EM, safe anywhere
✅ this.em.transactional(async (tx) => ...)  // forks internally, safe anywhere
```

---

## Quick Reference

| Situation                         | Do                                               | Avoid                                    |
| --------------------------------- | ------------------------------------------------ | ---------------------------------------- |
| Parent + children                 | eager-load via `populate` in one query           | a query per parent (N+1)                 |
| Join across modules (no relation) | batch `{ id: { $in: ids } }` + `Map` lookup      | `find` inside the loop                   |
| Aggregate / report                | one `GROUP BY` in the DB                         | load all rows, sum in JS                 |
| Any list endpoint                 | `paginate()` (offset) + deterministic order      | unbounded `em.find()`                    |
| Deep/large / infinite-scroll      | `paginateByCursor()` (`em.findByCursor`)         | huge `OFFSET`                            |
| Wide/hot read                     | `fields:` only needed columns                    | full hydrate then trim DTO               |
| Filter/sort column                | confirm it's indexed; flag if not                | silent full-table scan                   |
| Counter / balance change          | set-based `nativeUpdate` with `raw()`            | read → mutate → `flush`                  |
| Multi-row write                   | one `em.transactional(...)`                      | separate un-wrapped flushes              |
| ORM can't express it              | raw SQL **with a reason comment**, parameterized | raw SQL by default; string-concat values |
| `@Cron` task / queue worker DB access | `const em = this.em.fork()`, query through `em` | bare `this.em.find(...)` outside a request |

## Common Mistakes

| Mistake                                                    | Fix                                                             |
| ---------------------------------------------------------- | --------------------------------------------------------------- |
| Query inside `for`/`map`/`Promise.all` over rows           | Eager-load or batch into one query                              |
| Reaching for raw SQL because it's quicker to type          | ORM first; raw only with a written reason                       |
| `em.find()` with no `limit` on a list endpoint             | Use `paginate()` / `paginateByCursor()` (caps at 100)           |
| Pagination with no `orderBy`                               | Add a deterministic order or pages drift (cursor _requires_ it) |
| Filtering on an unindexed column                           | Confirm/add the index via `database-schema-management`          |
| Full hydrate then dropping fields in the DTO               | Project columns with `fields:` in the query                     |
| `findOne` → mutate → `flush` for a counter                 | Set-based `nativeUpdate`, or wrap in `em.transactional`         |
| "Premature optimization" used to skip pagination/atomicity | Bounded + atomic are correctness, not optimization              |
| Bare `this.em.find/findOne/...` in a `@Cron` task or queue worker | `this.em.fork()` first, query through the fork (or wrap in `em.transactional`) |

## Cross-References

- Entities, columns, **indexes**, migrations, the ORM choice → `database-schema-management`.
- Where this method lives (service skeleton, DTOs, `to<Entity>Dto`) → `backend-module-conventions`.
- Shared `PaginationQueryDto` / `CursorQueryDto` / `PaginatedResponseDto` / `paginate*` helpers / `@common` alias → `backend-common-conventions`.
- Multi-tenant `schema`/`companyId` scoping of queries → `database-schema-management` + the
  `TenantContext` type in `@common/types`.
- A query change that alters the response shape consumers see → `api-contract-management`.
- Verifying the query (asserting one round trip, `EXPLAIN`) → `backend-testing-conventions`.
