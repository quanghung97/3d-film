---
type: feature
name: onboarding-birth-data
status: draft
priority: P0
wave: 1
prd_refs:
  - FR-01
  - FR-02
  - FR-05
dependencies:
  - ../03-user-stories/02-onboarding-birth-data.md
  - ../../biz-flow/04-onboarding-flow.md
user_stories:
  - ../03-user-stories/02-onboarding-birth-data.md
---

# F02 — Onboarding & Dữ liệu sinh

## Overview

User mới hoàn tất onboarding **13 bước** (B8a style + **B8b độ dài**), nhập hồ sơ cơ bản, dữ liệu sinh, chọn mối quan tâm, **tuỳ chọn luận giải**, consent — phân nhánh **Journal mode** hoặc **Life map mode**. Dữ liệu sinh **immutable** sau onboarding.


## Priority

| Thuộc tính | Giá trị |
|:--|:--|
| **Priority** | `P0` |
| **Wave** | 1 (PRD §12) |
| **PRD** | FR-01, FR-02, FR-05 |
| **Phạm vi** | MVP §4.1 |

Journal mode fallback, dữ liệu sinh — PRD §12 lớp Journal-first.

**Roll-up UC trong feature:** Must 6 · Should 0 · Could 0 (Should/Could có thể defer sau wave feature).

## Requirements

### REQ-ONBD-001 — Không skip onboarding · **Must**

#### Scenario: no-skip
GIVEN user mới đăng nhập
WHEN cố bỏ qua bước bắt buộc
THEN VAL-001 — không có nút Skip toàn luồng

### REQ-BIRTH-001 — Thu thập & phân nhánh mode · **Must**

#### Scenario: life-map-with-birth-time
GIVEN user chọn "Có biết chắc giờ sinh" và nhập đủ nơi/ngày/giờ
WHEN POST /onboarding/complete
THEN `access_mode=life_map`, tính LIFE_MAP
AND lần đầu vào Home hiển thị hero **Summary** (F10, `life_map_home_visited=false`)

#### Scenario: journal-without-birth-time
GIVEN user chọn "Không chắc giờ sinh"
WHEN hoàn thành onboarding
THEN `access_mode=journal` — chỉ nhập ngày sinh
AND Home hiển thị CTA rectification

#### Scenario: birth-data-immutable
GIVEN đã hoàn thành onboarding
WHEN cố sửa BIRTH_DATA qua API
THEN AUTH-003 — chặn (FR-02.4)

### REQ-ONBD-003 — Hồ sơ cơ bản (giới tính & xu hướng tính dục) · **Should**

#### Scenario: optional-profile-fields
GIVEN user ở bước nhập hồ sơ (B4)
WHEN chọn giới tính và/hoặc xu hướng tính dục hoặc bỏ qua cả hai
THEN lưu `USER.gender` và `USER.sexual_orientation` (nullable)
AND không chặn tiếp tục nếu để trống

#### Scenario: invalid-profile-enum
GIVEN giá trị không thuộc danh sách cho phép
WHEN POST /onboarding/complete
THEN VAL-001 — chặn, nhắc chọn lại

**Giá trị cho phép:**
- `gender`: `male` · `female` · `other` · `prefer_not_to_say`
- `sexual_orientation`: `heterosexual` · `homosexual` · `bisexual` · `queer` · `other` · `prefer_not_to_say`

**UI (tiếng Việt):** Giới tính — Nam / Nữ / Khác / Không muốn nêu. Xu hướng tính dục — Dị tính / Đồng tính / Song tính / Queer / Khác / Không muốn nêu.

### REQ-ONBD-004 — Chọn style luận giải (B8a) · **Must**

#### Scenario: pick-interpretation-style-onboarding
GIVEN user ở bước B8a sau khi chọn mối quan tâm
WHEN chọn một trong **6** `interpretation_style` (hoặc giữ mặc định `beginner_friendly`)
THEN lưu `USER.preferred_interpretation_style`
AND **mọi gói** (Free/Pro) chọn được cả 6 style

### REQ-ONBD-005 — Chọn độ dài luận giải (B8b) · **Must**

#### Scenario: pick-interpretation-length-onboarding
GIVEN user vừa chọn style ở B8a
WHEN chọn một trong 3 `interpretation_length` (`brief` · `balanced` · `deep`)
THEN lưu `USER.preferred_interpretation_length`
AND cap gói: Free chỉ `brief`; chọn `balanced`/`deep` khi Free → 🔒 hint Pro + giữ `brief`
AND mặc định: Free → `brief`; Pro/Lifetime → `balanced`

#### Scenario: change-preferences-in-settings
GIVEN user đã onboarding
WHEN PATCH `/users/me/preferences` {interpretation_style?, interpretation_length?}
THEN apply ngay cho Life map + chat; không IAP

**Style (6):** `digital_soulmate` · `beginner_friendly` · `poetic_storyteller` · `classic_jyotishi` · `practical_coach` · `warm_friend` — xem [02-glossary.md](../02-glossary.md#style-luận-giải-6).

**Độ dài (3):** `brief` · `balanced` · `deep` — xem [02-glossary.md](../02-glossary.md#độ-dài-luận-giải-3).

### REQ-ONBD-002 — Consent bắt buộc · **Must**

#### Scenario: tc-required
GIVEN chưa tick T&C + disclaimer
WHEN bấm Tiếp tục
THEN VAL-001

## Requirements (sync từ usecase-rules v1.2.0 — 2026-07-22)

### REQ-ONBD-01 — Nhập dữ liệu sinh · `CRUD` · **Must** · ref UC-BIRT-C-01

#### Scenario: birt-c-01 (UC-BIRT-C-01)
GIVEN User đang trong luồng onboarding, chưa có BIRTH_DATA self.
WHEN Autocomplete thành phố → suy timezone tự động (FR-02.2). INSERT BIRTH_DATA (owner_user_id) với birth_date bắt buộc, birth_time tùy chọn (quyết định nhánh mode), birth_city + timezone.
THEN Dữ liệu mã hóa khi lưu (NFR-01.1). Set time_verified=true nếu có giờ sinh chính xác; false nếu chưa (→ journal mode).
AND **Immutable sau onboarding:** không cho UPDATE birth_date/birth_time/birth_city sau khi hoàn thành onboarding (FR-02.4). Cách duy nhất đổi giờ sinh là qua rectification.

### REQ-ONBD-02 — Xem dữ liệu sinh · `CRUD` · **Must** · ref UC-BIRT-C-02

#### Scenario: birt-c-02 (UC-BIRT-C-02)
GIVEN user đã đăng nhập hợp lệ
WHEN READ BIRTH_DATA self — hiển thị ngày/giờ/nơi sinh, timezone (read-only).
THEN **Không** có nút Sửa — immutable sau onboarding.
AND lỗi AUTH-003 — cố sửa qua API

### REQ-ONBD-01 — Tính life map · `ValueAdd` · **Must** · ref UC-BIRT-V-01

#### Scenario: birt-v-01 (UC-BIRT-V-01)
GIVEN user đã đăng nhập hợp lệ
WHEN Gọi Astrology Engine (out of scope SRS) tính lá số; lưu LIFE_MAP snapshot.
THEN Cần `time_verified=true`.
AND lỗi SRV-001 — engine lỗi

### REQ-ONBD-03 — Hoàn thành onboarding · `CRUD` · **Must** · ref UC-USER-C-03

#### Scenario: user-c-03 (UC-USER-C-03)
GIVEN User đã đăng nhập; đang trong luồng onboarding (chưa hoàn thành).
WHEN Ghi USER (display_name, **gender**, **sexual_orientation**, **preferred_interpretation_style**, **preferred_interpretation_length**, preferred_language) + USER_ONBOARDING (entry_mode, selected_interest, birth_time_known, tos_accepted, finance_disclaimer_shown, completed_at) và INSERT BIRTH_DATA + INTEREST + CONSENT trong 1 transaction.
THEN Set USER.onboarding_completed=true. Không cho skip bất kỳ bước bắt buộc nào (PRD FR-02.3).
AND **Màn hỏi "có biết chắc giờ sinh không?":** nếu user chọn "không chắc" → birth_time_known=false → **auto journal_mode** (không nhập giờ sinh). Nếu "có" → nhập giờ → life_map_mode.
AND Phân nhánh access_mode: có giờ sinh chính xác → life_map_mode + tính LIFE_MAP + phát aha moment (một lần); không có → journal_mode.

### REQ-ONBD-01 — Vào Journal mode · `Workflow` · **Must** · ref UC-USER-W-01

#### Scenario: user-w-01 (UC-USER-W-01)
GIVEN user đã đăng nhập hợp lệ
WHEN Set `access_mode=journal`; Home hiển thị CTA Rectification cố định.
THEN Journal + Ask + lịch journal **mở**; Life map / luận giải chiêm tinh **khóa** (AUTH-003).

### REQ-ONBD-02 — Vào Life map mode · `Workflow` · **Must** · ref UC-USER-W-02

#### Scenario: user-w-02 (UC-USER-W-02)
GIVEN user đã đăng nhập hợp lệ
WHEN Set `access_mode=life_map`; mở tab Life map, interpretation, alerts (Pro).
THEN Chuyển **một chiều** trong MVP: không hạ về Journal sau khi đã unlock (journal entry cũ giữ nguyên).
AND lỗi SRV-001 — lỗi tính LIFE_MAP khi apply
