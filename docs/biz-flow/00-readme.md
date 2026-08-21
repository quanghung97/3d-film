---
type: readme
name: biz-flow-readme
status: draft
dependencies:
  - ../srs/00-readme.md
  - ../srs/06-conventions.md
---

# Biz Flow & Diagrams — Lifelight MVP

Thư mục tập trung **flow nghiệp vụ, UI flow, journey, diagram** — tách khỏi SRS chi tiết và design kỹ thuật.

## Reading order

| File | Nội dung | PREFLIGHT |
|:--|:--|:--|
| [01-business-flow.md](01-business-flow.md) | BF-00–BF-08 MVP (BPMN Mermaid); BF-05/F09 → Phase 2 | — |
| [02-user-flow.md](02-user-flow.md) | UI flow theo BF | — |
| [03-user-journey.md](03-user-journey.md) | Persona journeys (A/B/C + activation) | #2 |
| [04-onboarding-flow.md](04-onboarding-flow.md) | Onboarding 13 bước + microcopy | #1 |
| [05-usecase-inventory.md](05-usecase-inventory.md) + [CSV](05-usecase-inventory.csv) | 62 UC MVP + diagram | #3 |
| [06-site-map.md](06-site-map.md) | Navigation tree + screen inventory | — |
| [07-state-machines.md](07-state-machines.md) | State diagrams entity lifecycle | #4 |
| [08-system-context.md](08-system-context.md) | Actors & system context | — |

## Traceability

| Layer | Quy ước |
|:--|:--|
| Feature ↔ BF | [06-conventions.md](../srs/06-conventions.md) § Feature ↔ Business Flow |
| Feature ↔ US | `FN` ↔ `srs/03-user-stories/0N-*.md` |
| BF ↔ UI | Cùng số BF trong `01-business-flow` và `02-user-flow` |
| UC ↔ Screen | `06-site-map.md` mục 12 + `05-usecase-inventory.csv` |

## Liên kết SRS / Design

- **WHAT/WHY:** [`../srs/`](../srs/)
- **HOW (ERD, API):** [`../design/`](../design/)
- **Phase 2 UC:** [`../docs-phase2/`](../docs-phase2/)
