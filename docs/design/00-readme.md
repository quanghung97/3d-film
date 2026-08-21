---
type: design-index
name: design-readme
status: draft
dependencies:
  - ../srs/00-readme.md
---

# Design — Lifelight MVP

Thư mục **HOW**: kiến trúc, tech stack, schema, API, deployment. **WHAT/WHY** nằm ở [`../srs/`](../srs/).

## Reading order

```
design/
├── 00-readme.md           ← you are here
├── 01-architecture.md     ← modules, data flow, key decisions
├── 02-tech-stack.md       ← libraries & rationale (một số TBD)
├── 03-deployment.md       ← env, workers, push (skeleton)
├── 04-database-spec.md    ← ERD + data dictionary (state machines → biz-flow/)
└── api/
    └── 01-core-api.md     ← REST contract theo domain
```

> Flow & diagram: [`../biz-flow/`](../biz-flow/)

## Conventions

- Cùng frontmatter `type`, `name`, `status`, `dependencies` như SRS.
- Design doc **implements** `REQ-*` — ghi trong `dependencies` hoặc inline.
- Schema/API mô tả **shape**; implementation trong source code.

## Traceability

| Design | SRS source |
|:--|:--|
| `04-database-spec.md` | [04-database-spec.md](04-database-spec.md) (ERD đầy đủ) |
| `01-core-api.md` | User stories + usecase-rules |
| Error envelope | [08-error-catalog.md](../srs/08-error-catalog.md) |
