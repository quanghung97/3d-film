---
type: feature
name: home-layout-transit-news
status: draft
priority: P0
wave: 2
prd_refs:
  - FR-05b
  - FR-05c
  - FR-12
dependencies:
  - ./F05-life-map-interpretation.md
  - ./F02-onboarding-birth-data.md
  - ./F08-subscription-wallet.md
user_stories:
  - ../03-user-stories/10-home-transit-news.md
---

# F10 — Bố cục Home & Transit news

> Business / UI Flow: **BF-08** — [01-business-flow.md](../../biz-flow/01-business-flow.md) · [02-user-flow.md](../../biz-flow/02-user-flow.md).

## Overview

Home Life map mode (`S-01-02`) gồm **hero** (Summary hoặc Transit news) + **hàng tab lĩnh vực** bên dưới (điều hướng sang S-04-01). Hàng tab: **6 tab** (Summary + 5 lĩnh vực MVP — xem [06-domains-mvp.md](../06-domains-mvp.md)). Lần đầu vào Home: hero là `Summary`. Từ lần vào thứ 2: hero = `Transit news`, Summary lùi thành tab đầu. Free chỉ mở khóa `selected_interest`; 4 tab còn lại khóa → paywall.


## Priority

| Thuộc tính | Giá trị |
|:--|:--|
| **Priority** | `P0` |
| **Wave** | 2 (PRD §12) |
| **PRD** | FR-05b, FR-05c |
| **Phạm vi** | MVP §4.1 |

Summary hero + Transit news — tiêu chí aha/Summary §3.

**Roll-up UC trong feature:** Must 2 · Should 0 · Could 0 (Should/Could có thể defer sau wave feature).

## Requirements

### REQ-HOME-001 — Hero theo số lần vào Home · **Must**

#### Scenario: first-visit-summary
GIVEN `USER.life_map_home_visited = false` và `access_mode=life_map`
WHEN vào Home
THEN hero hiển thị `Summary` (GET /interpretations?domain=summary)
AND hệ thống set `life_map_home_visited = true`

#### Scenario: second-visit-onward-transit-news
GIVEN `USER.life_map_home_visited = true`
WHEN vào Home
THEN hero hiển thị `Transit news` (GET /transit-news/latest)
AND `Summary` lùi thành tab đầu tiên trong hàng tab lĩnh vực

### REQ-HOME-002 — Hàng tab lĩnh vực (6 tab MVP, khóa theo tier) · **Must**

#### Scenario: all-tiers-see-full-tabs
GIVEN user Life map mode bất kỳ tier (Free/Pro/Lifetime)
WHEN render hàng tab
THEN hiển thị đủ **6 tab** (Summary + 5 lĩnh vực MVP) — số lượng tab không đổi theo tier; **không** hiện chip gia đình / phong thủy-lifestyle

#### Scenario: free-locked-tabs
GIVEN user Free
WHEN bấm tab lĩnh vực khác `USER_ONBOARDING.selected_interest` (và khác Summary)
THEN tab hiện trạng thái khóa (icon lock) → điều hướng S-06-01 paywall thay vì S-04-01 (AUTH-003, theo REQ-INTP-002 của F05)

#### Scenario: free-unlocked-tab
GIVEN user Free
WHEN bấm tab Summary hoặc tab = `selected_interest`
THEN mở S-04-01 lọc theo lĩnh vực tương ứng (Summary → dạng tổng quan không lọc)

#### Scenario: paid-tab-is-shortcut
GIVEN user Pro/Lifetime bấm 1 tab bất kỳ (kể cả tab Summary sau khi lùi xuống)
WHEN điều hướng
THEN mở S-04-01 lọc sẵn theo lĩnh vực tương ứng (tab Summary → S-04-01 dạng tổng quan không lọc)

### REQ-NEWS-001 — Transit news (global) · **Must**

> **Timezone:** “hôm nay” / lịch publish phía client hiển thị theo **timezone thiết bị**. Nội dung TRANSIT_NEWS (editorial global) có thể theo UTC/`published_at` server — **cá nhân hóa transit trên Life map / career** (F05, UC-LIFE-J-01) dùng **device TZ**.

#### Scenario: latest-entry
GIVEN nhiều bản ghi TRANSIT_NEWS
WHEN GET /transit-news/latest
THEN trả bản ghi có `published_at` mới nhất — cùng nội dung cho mọi user

#### Scenario: new-entry-updates-home-only
GIVEN content team/cron insert TRANSIT_NEWS mới
WHEN entry mới có `published_at` mới hơn bản hiện tại
THEN chỉ cập nhật lại hiển thị hero/tab Transit news trên Home
AND không kích hoạt sinh lại INTERPRETATION nào khác

#### Scenario: empty-state
GIVEN chưa có bản ghi TRANSIT_NEWS nào
WHEN GET /transit-news/latest
THEN trả empty-state (không lỗi) — Home ẩn hero Transit news, không chặn luồng khác

#### Scenario: journal-mode-sees-news
GIVEN `access_mode=journal`
WHEN vào Home
THEN vẫn hiển thị Transit news (không cần life map)

## Requirements (sync từ usecase-rules v1.2.0 — 2026-07-22)

### REQ-HOME-01 — Reset trạng thái aha đã dùng · `Job` · **Must** · ref UC-USER-J-01

#### Scenario: user-j-01 (UC-USER-J-01)
GIVEN AHA_MOMENT record vừa được mark viewed.
WHEN Cập nhật `USER.aha_consumed=true` (idempotent).
THEN Không cho phép reset về false qua cài lại app — chỉ đọc từ server theo account.
AND lỗi JOB-001 — lỗi ghi DB

### REQ-HOME-01 — Nhận aha moment Free 1 lần · `ValueAdd` · **Must** · ref UC-USER-V-01

#### Scenario: user-v-01 (UC-USER-V-01)
GIVEN User đã hoàn thành onboarding với `birth_time_known=true` (hoặc rectification Applied).
WHEN Backend gọi engine + LLM sinh luận giải **về chính user**, nhắm mối quan tâm đã chọn; style theo tier Free (ngắn gọn, không thuật ngữ).
THEN Ghi `AHA_MOMENT` (viewed_at, interest_id); set `aha_consumed=true` (UC-USER-J-01).
AND **Không reset** khi cài lại app / đổi máy — gắn account (FR-13.8).
### REQ-HOME-01 — Xem màn Sự nghiệp-Tài chính · `Search` · **Should** · ref UC-LIFE-S-01

#### Scenario: life-s-01 (UC-LIFE-S-01)
GIVEN User mở màn Sự nghiệp & Tài chính (FR-12.1)
WHEN Backend trả nội dung cập nhật theo transit
THEN Hiển thị disclaimer tham khảo (FR-12)
AND Life map user Free/Pro đều xem được màn

### REQ-HOME-01 — Đẩy cập nhật theo transit · `Job` · **Should** · ref UC-LIFE-J-01

#### Scenario: life-j-01 (UC-LIFE-J-01)
GIVEN Cron kiểm tra transit sự nghiệp/tài chính
WHEN Điều kiện transit đổi theo biên ngày **timezone thiết bị** của user
THEN Cập nhật nội dung màn FR-12; có thể kích hoạt push N-CAREER-01
