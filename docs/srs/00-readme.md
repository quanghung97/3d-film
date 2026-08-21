---
type: readme
name: srs-readme
status: draft
dependencies: []
---

# SRS — Lifelight MVP

> Software Requirements Specification (WHAT/WHY). HOW nằm trong [`../design/`](../design/).  
> **Mọi file dưới đây đọc độc lập** — không cần mở `docs-ba/`.

## Cấu trúc

| File | Nội dung |
|---|---|
| [01-overview.md](01-overview.md) | **PRD MVP đầy đủ** (SoT — merge ex-17-prd) |
| [17-prd.md](17-prd.md) | Redirect → 01-overview |
| [02-glossary.md](02-glossary.md) | Thuật ngữ |
| [03-user-stories/](03-user-stories/) | 9 US MVP — **map 1:1** với F01–F06, F08–F10 (`0N-*.md` = `FN`) |
| [04-features/](04-features/) | F01–F06, F08–F10 + REQ scenarios |
| [biz-flow/](../biz-flow/) | Flow & diagram: BF, UI flow, journey, onboarding, UC diagram, site-map, state machines |
| [../doc-rework/docs-phase2/](../../doc-rework/docs-phase2/) | Phase 2 — F09 Cảnh báo, F07 Gia đình, F11 Lifestyle (20 UC) |
| [05-non-functional.md](05-non-functional.md) | NFR |
| [06-domains-mvp.md](06-domains-mvp.md) | 5 lĩnh vực Life map MVP (Phase 2: family/lifestyle) |
| [06-conventions.md](06-conventions.md) | Quy ước ID |
| [07-screen/](07-screen/) | Screen specs (chi tiết từng màn) |
| [08-error-catalog.md](08-error-catalog.md) | Mã lỗi chuẩn |
| [08b-error-message-catalog.md](08b-error-message-catalog.md) | Catalog message BA bổ sung |
| [09-permission-matrix.md](09-permission-matrix.md) | **Pricing + entitlements MVP** (PREFLIGHT #5, v1.1.0-mvp) |
| [10-notifications.md](10-notifications.md) | Notification + message (PREFLIGHT #6) |
| [10-event-tracking.md](10-event-tracking.md) | Event + Funnel KPI 5 sheet (PREFLIGHT #7) |
| | [13-usecase-list.md](13-usecase-list.md) | Epic / UC list |
| [15-usecase-rules.md](15-usecase-rules.md) | Business rules |

## Domain (REQ-ID)

`AUTH` · `ONBD` · `BIRTH` · `RECT` · `JOUR` · `INTP` · `CHAT` · `PROF` · `SYNA` · `ALERT` · `LIFE` · `SUBS` · `NOTIF`
