---
type: feature
name: life-map-interpretation
status: draft
priority: P0
wave: 2
prd_refs:
  - FR-05b
dependencies:
  - ../03-user-stories/05-life-map-interpretation.md
user_stories:
  - ../03-user-stories/05-life-map-interpretation.md
---

# F05 — Life Map — Luận giải theo lĩnh vực & thời gian

## Overview

User Life map mode xem luận giải theo `domain` (`summary` + **5 lĩnh vực MVP** — xem [06-domains-mvp.md](../06-domains-mvp.md)) × khung ngày/tuần/tháng/năm, chọn ngày bất kỳ trên lịch. Free chỉ xem `summary` + đúng 1 lĩnh vực (`selected_interest` cố định từ onboarding); Pro/Lifetime xem `summary` + đủ 5 lĩnh vực MVP. Domain `family` / `lifestyle` → Phase 2.


## Priority

| Thuộc tính | Giá trị |
|:--|:--|
| **Priority** | `P0` |
| **Wave** | 2 (PRD §12) |
| **PRD** | FR-05b |
| **Phạm vi** | MVP §4.1 |

PRD §12 lớp Life map unlock — giá trị cốt lõi sau rectification.

**Roll-up UC trong feature:** Must 3 · Should 2 · Could 0 (Should/Could có thể defer sau wave feature).

## Requirements

### REQ-INTP-001 — Chỉ Life map mode · **Must**

#### Scenario: journal-mode-blocked
GIVEN `access_mode=journal`
WHEN GET /interpretations
THEN AUTH-003 → CTA rectification

### REQ-INTP-002 — Lĩnh vực & khung thời gian · **Must**

#### Scenario: free-single-domain
GIVEN user Free (Life map mode)
WHEN chọn domain khác `summary` và khác `selected_interest` (kể cả bấm tab khóa trên Home — xem F10 REQ-HOME-002)
THEN AUTH-003 → paywall Pro

#### Scenario: free-selected-interest-access
GIVEN user Free (Life map mode)
WHEN chọn domain = `selected_interest` (chọn lúc onboarding)
THEN trả nội dung style Free — mọi khung thời gian (ngày/tuần/tháng/năm) đều full

#### Scenario: paid-full-domain-access
GIVEN user Pro/Lifetime
WHEN chọn bất kỳ lĩnh vực trong **5 domain MVP**
THEN trả nội dung (Pro sâu / Vệ đà thuật ngữ) — mọi khung thời gian đều full

#### Scenario: summary-domain-any-tier
GIVEN user Life map (mọi tier)
WHEN GET /interpretations?domain=summary
THEN trả tổng hợp ngắn **5 lĩnh vực MVP** cho hôm nay — không giới hạn tier (dùng làm hero Home, xem F10)

#### Scenario: date-range
GIVEN chọn ngày trên lịch
WHEN date ngoài [-1 năm, +2 năm]
THEN VAL-001

### REQ-INTP-003 — Nguồn nội dung · **Must**

#### Scenario: generate-from-dasha-transit
GIVEN chưa có cache INTERPRETATION
WHEN GET /interpretations?domain&scope&date
THEN sinh theo dasha/transit + `preferred_interpretation_style` + `preferred_interpretation_length` (cap Free: `brief`)
AND mốc transit / “hôm nay” / `scope_date` theo **timezone thiết bị**
AND lỗi AI → AI-001 fallback

## Requirements (sync từ usecase-rules v1.2.0 — 2026-07-22)

### REQ-INTP-01 — Cập nhật luận giải transit/dasha · `Job` · **Should** · ref UC-INTP-J-01

#### Scenario: intp-j-01 (UC-INTP-J-01)
GIVEN user đã đăng nhập hợp lệ
WHEN refresh INTERPRETATION cache khi dasha/transit đổi theo biên ngày **timezone thiết bị**
THEN refresh cache; không push trực tiếp trừ khi link alert

### REQ-INTP-01 — Xem luận giải theo lĩnh vực · `Search` · **Must** · ref UC-INTP-S-01

#### Scenario: intp-s-01 (UC-INTP-S-01)
GIVEN User đang ở life_map_mode (Journal mode bị chặn — PRD FR-05.2).
WHEN Backend truy vấn/sinh INTERPRETATION theo (domain đã chọn, time_scope hiện hành) từ LIFE_MAP.
THEN Render theo **style × length** (glossary); Free cap length `brief`. Pro/Lifetime: **5 lĩnh vực MVP**; Free: summary + `selected_interest` (FR-05b.4/5).

### REQ-INTP-02 — Xem luận giải theo khung thời gian · `Search` · **Must** · ref UC-INTP-S-02

#### Scenario: intp-s-02 (UC-INTP-S-02)
GIVEN User đang ở life_map_mode (Journal mode bị chặn xem luận giải — PRD FR-05.2).
WHEN Backend truy vấn/sinh INTERPRETATION theo (domain, time_scope, scope_date) từ LIFE_MAP, dùng source_cycle dasha/transit (PRD FR-05b.6).
THEN Render theo **style × length** user prefs; Pro/Lifetime: mọi khung × 5 domain MVP; Free: summary + 1 lĩnh vực (PRD FR-05b.4/5).
AND **Giới hạn khoảng thời gian chọn ngày: tối đa +2 năm tương lai và -1 năm quá khứ** tính từ **ngày hiện tại theo timezone thiết bị**. Ngoài khoảng này không cho chọn.
AND **Timezone tính transit / biên “hôm nay” / `scope_date` = timezone thiết bị** — không dùng timezone nơi sinh cho bước này.

### REQ-INTP-03 — Chọn ngày bất kỳ xem luận giải · `Search` · **Should** · ref UC-INTP-S-03

#### Scenario: intp-s-03 (UC-INTP-S-03)
GIVEN ngày trong **[-1 năm, +2 năm]** từ hôm nay (**device TZ**)
WHEN Chọn ngày bất kỳ xem luận giải
THEN hệ thống sinh/trả INTERPRETATION; transit/dasha gắn ngày theo **timezone thiết bị**

### REQ-INTP-01 — Sinh luận giải theo style × length · `ValueAdd` · **Must** · ref UC-INTP-V-01

#### Scenario: intp-v-01 (UC-INTP-V-01)
GIVEN user đã đăng nhập hợp lệ
WHEN Cùng engine data; **interpretation_style** + **interpretation_length** theo user prefs (glossary).
THEN Ghi INTERPRETATION record (domain, period, interpretation_style, interpretation_length, generated_at).
