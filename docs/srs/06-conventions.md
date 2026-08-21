---
type: conventions
name: conventions
status: draft
dependencies: []
---

# Conventions — Lifelight MVP

## ID
- **REQ-\<DOMAIN\>-NNN** — requirement trong feature. DOMAIN: AUTH, ONBD, BIRTH, RECT, JOUR, INTP, CHAT, PROF, SYNA, ALERT, LIFE, SUBS, WALLET, NOTIF.
- **PRIN-NNN** — nguyên tắc constitution.
- **UC-\<OBJECT\>-\<GROUP\>-NN** — use case (giữ từ inventory nguồn để trace).
- **US-\<DOMAIN\>-NN** — user story.

## Feature ↔ User Story (1:1)

Số file trong `03-user-stories/` **trùng số feature**: `FN` ↔ `0N-<slug>.md`. F07 (Phase 2) → `docs-phase2/srs/03-user-stories/07-*.md`.

| Feature | User Story file |
|:--|:--|
| F01 Auth | [01-auth.md](03-user-stories/01-auth.md) |
| F02 Onboarding | [02-onboarding-birth-data.md](03-user-stories/02-onboarding-birth-data.md) |
| F03 Rectification | [03-rectification.md](03-user-stories/03-rectification.md) |
| F04 Journal | [04-journal-pin.md](03-user-stories/04-journal-pin.md) |
| F05 Life map | [05-life-map-interpretation.md](03-user-stories/05-life-map-interpretation.md) |
| F06 Ask (The Priest) | [06-the-priest-chat.md](03-user-stories/06-the-priest-chat.md) |
| F08 Subscription | [08-subscription-wallet.md](03-user-stories/08-subscription-wallet.md) |
| F09 Alerts | *(Phase 2)* [docs-phase2/09-alerts.md](../docs-phase2/srs/03-user-stories/09-alerts.md) |
| F10 Home | [10-home-transit-news.md](03-user-stories/10-home-transit-news.md) |
| F11 Synastry (bản rút gọn) | [11-synastry.md](03-user-stories/11-synastry.md) |

Mỗi `F*.md` có đúng **một** entry `user_stories` trỏ file tương ứng.

## Feature ↔ Business Flow (BF)

Business Flow (`biz-flow/01-business-flow.md`) và UI Flow (`biz-flow/02-user-flow.md`) dùng **cùng số BF**. BF-00 tách auth khỏi onboarding (2026-07-22).

| Feature | BF | Business / UI Flow |
|:--|:--|:--|
| F01 Auth | **BF-00** | Đăng ký / đăng nhập / session |
| F02 Onboarding | **BF-01** | Onboarding + phân nhánh mode + PIN *(sau BF-00)* |
| F03 Rectification | BF-02 | Rectification mở Life map |
| F04 Journal | BF-06 | Journal PIN + lịch |
| F05 Life map | BF-07 | Luận giải theo lĩnh vực & thời gian |
| F06 Ask | BF-03 | Ask The Priest + Letters (phong bì) — **không** chat realtime |
| F08 Subscription | BF-04 | Monetization & tier |
| F09 Alerts | **BF-05** | *(Phase 2 — không có trong MVP biz-flow)* Cảnh báo vận hạn |
| F10 Home | **BF-08** | Summary / Transit news / tab lĩnh vực |
| F11 Synastry (bản rút gọn) | **BF-09** | Synastry (profile nhẹ + pool turn) + Letters (phong bì) — mirror BF-03 |

**Ghi chú:** Số BF **không** trùng số F (BF-03 = F06 Ask). BF-07 (F05) ≠ F07 (Phase 2 multi-profile). BF-09 (F11 MVP) ≠ F11 (docs-phase2 Lifestyle) — hai namespace tách biệt, xem [01-overview.md](01-overview.md) §4.2 ghi chú naming. **BF-05 không ship MVP** — chỉ giữ số để map Phase 2.

Cross-cutting: BF-04 (paywall) được gọi từ BF-01/02/03/08. User Journey → [03-user-journey.md](../biz-flow/03-user-journey.md).

## Priority (feature & REQ)

- **Feature frontmatter:** `priority: P0|P1`, `wave: 1|2|3`, `prd_refs: [FR-xx]`. Ma trận: [04-features/00-priority-matrix.md](04-features/00-priority-matrix.md).
- **P0** — launch blocker theo PRD §12 (Journal-first / Life map unlock). **P1** — MVP §4.1 nhưng ship wave 3 (Pro value).
- **REQ header:** gắn `· **Must**`, `· **Should**`, hoặc `· **Could**` — roll-up từ UC inventory hoặc REQ gốc core.

## Naming
- Entity SCREAMING_SNAKE; attribute snake_case; PK `id` uuid; FK `<entity>_id`.
- State/role/table/endpoint giữ tiếng Anh; nội dung nghiệp vụ tiếng Việt.

## Trạng thái tài liệu
- `draft` → `approved`. Constitution không bao giờ `draft`.

## Phân tách srs vs design vs biz-flow
- `srs/` = WHAT/WHY (nghiệp vụ). `design/` = HOW (schema, API, architecture). `biz-flow/` = flow & diagram (BF, journey, UC diagram, site-map, state machines).
