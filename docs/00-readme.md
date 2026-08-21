# Lifelight — Doc MVP

**Package tự chứa.** Mirror đầy đủ cấu trúc `doc-rework/` (`srs/` · `biz-flow/` · `design/`) với monetization **hard limit only** — không bán lượt lẻ.

## Source of truth

| Chủ đề | File |
|:--|:--|
| **Pricing + entitlement** | [`srs/09-permission-matrix.md`](srs/09-permission-matrix.md) §4–§5 |
| SKU chốt | Pro **$4.99**/tháng · **$49.99**/năm · Lifetime **$299.99** · không free trial |
| LLM | DeepSeek V4 Flash · target margin ≥ 80% |

## Cấu trúc

| Path | Vai trò |
|:--|:--|
| [03-constitution.md](03-constitution.md) | Nguyên tắc bất biến |
| [srs/](srs/) | SRS: PRD, US, features, screens, permission+pricing, notif, events, UC rules |
| [biz-flow/](biz-flow/) | Business/UI flow, journey, onboarding, UC inventory, site-map, state machines |
| [design/](design/) | Architecture, ERD (không schema ví), API, deployment |

Phase 2 (alerts, multi-profile đầy đủ, lifestyle) vẫn deferred — xem `doc-rework/docs-phase2/` khi cần. **Synastry (bản rút gọn, F11)** đã vào **MVP Wave 2** — xem [srs/04-features/F11-synastry.md](srs/04-features/F11-synastry.md); multi-profile đầy đủ (relation_tag, slot mua thêm) vẫn Phase 2.

## Đọc theo vai trò

| Ai | Bắt đầu từ |
|:--|:--|
| Dev / QA | [srs/00-readme.md](srs/00-readme.md) → F01–F06, F08–F10 |
| Product | [srs/01-overview.md](srs/01-overview.md) + [srs/09-permission-matrix.md](srs/09-permission-matrix.md) |
| Backend | [design/04-database-spec.md](design/04-database-spec.md) + [design/api/01-core-api.md](design/api/01-core-api.md) |
| Analytics | [srs/10-event-tracking.md](srs/10-event-tracking.md) |
| Flow | [biz-flow/00-readme.md](biz-flow/00-readme.md) |

## Nguyên tắc

- Implement MVP theo `doc-mvp` — ưu tiên hơn `doc-rework` khi lệch.
- Hết Ask/ngày, re-rect/tháng, hoặc pool synastry → **hard stop** (paywall gói hoặc đợi renew năm).
- Link nội bộ chỉ trong `doc-mvp/`.

## Change Log

| Date | Change | Requester | Approver | CR |
|---|---|---|---|---|
| 2026-08-03 | Bỏ "synastry" khỏi danh sách Phase 2 deferred — Synastry (bản rút gọn) chuyển vào MVP Wave 2 | Phuongdt1 | Phuongdt1 | [CR-20260803-synastry-feature](change-requests/CR-20260803-synastry-feature.md) |
