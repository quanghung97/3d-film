---
type: feature
name: synastry
status: draft
priority: P0
wave: 2
prd_refs:
  - FR-09
dependencies:
  - ../03-user-stories/11-synastry.md
  - ./F06-the-priest-chat.md
  - ./F08-subscription-wallet.md
user_stories:
  - ../03-user-stories/11-synastry.md
---

# F11 — Synastry (bản rút gọn)

## Overview

**Synastry** — so sánh lá số bản thân với người khác theo 3 loại tương hợp: **Love / Friendship / Partnership**. Kết quả là **văn bản chi tiết, không điểm %** — giao qua cơ chế **async + phong bì sealed** (mirror F06 Ask), **tracking riêng** không trừ quota Ask.

Khác với multi-profile đầy đủ (F07, Phase 2 — relation_tag bắt buộc, slot Pro5/Lifetime8, mua thêm slot), Synastry MVP dùng **profile nhẹ** (chỉ ngày-giờ-nơi sinh, tái sử dụng nhiều lần, không cho xóa/sửa) và **pool turn dùng chung toàn tài khoản** thay vì quota theo profile/tháng.

**Màn:** [S-10-01 Synastry split-view](../07-screen/screens/S-10-01-synastry.md) · [S-10-02 Synastry letter](../07-screen/screens/S-10-02-synastry-letter.md).

**Nguồn:** [CR-20260803-synastry-feature](../../change-requests/CR-20260803-synastry-feature.md).

## Priority

| Thuộc tính | Giá trị |
|:--|:--|
| **Priority** | `P0` |
| **Wave** | 2 (PRD §12) |
| **PRD** | FR-09 |
| **Phạm vi** | MVP §4.1 |

**Roll-up UC trong feature:** Must 8 · Should 0 · Could 0.

## Requirements

### REQ-SYNA-001 — Tạo & quản lý profile nhẹ · **Must** · ref UC-SYPR-C-01, UC-SYPR-S-01

#### Scenario: create-profile
GIVEN user đã đăng nhập, còn cap profile (Free 1, Pro/Lifetime 4)
WHEN POST /synastry-profiles với đủ ngày-giờ-nơi sinh
THEN tạo PROFILE status=active; profile tái sử dụng được nhiều lần cho mọi loại tương hợp
AND profile **không cho xóa/sửa** sau khi tạo (kế thừa FR-08.5)

#### Scenario: profile-cap-exceeded
GIVEN user đã đạt cap profile theo gói
WHEN POST /synastry-profiles
THEN 403 AUTH-003 → CTA nâng cấp gói (nếu Free) hoặc thông báo đã đạt giới hạn (nếu Pro/Lifetime)

#### Scenario: list-profiles
GIVEN user đã có ≥1 profile
WHEN GET /synastry-profiles
THEN trả danh sách profile đã lưu — hiển thị selector ở S-10-01

### REQ-SYNA-002 — Gửi yêu cầu synastry (trừ pool) · **Must** · ref UC-SYNA-C-01

#### Scenario: send-synastry-valid
GIVEN user đã chọn 1 profile + 1 trong 3 loại tương hợp (Love/Friendship/Partnership), còn turn trong pool
WHEN POST /synastry {profile_id, compatibility_type}
THEN trừ 1 turn trong pool, tạo SYNASTRY_TURN pending, **202 Accepted**
AND **không** trừ quota Ask; không chờ AI trên UI

#### Scenario: send-synastry-no-type
GIVEN chưa chọn loại tương hợp
WHEN POST /synastry
THEN 422 VAL-001 — không trừ turn

#### Scenario: send-synastry-pool-exhausted
GIVEN pool turn = 0
WHEN POST /synastry
THEN 402 QUOTA-001 → paywall (N-SYNA-01)

### REQ-SYNA-003 — Pool dùng chung toàn tài khoản · **Must** · ref UC-SYNA-C-01

#### Scenario: pool-shared-across-profiles-and-types
GIVEN user Pro/Lifetime có 4 turn trong pool
WHEN gửi 3 turn cho 3 loại tương hợp với profile B + 1 turn Love với profile C
THEN mọi tổ hợp hợp lệ — pool không giới hạn theo profile hay theo loại riêng lẻ

### REQ-SYNA-004 — Letters & phong bì synastry · **Must** · ref UC-SYNA-W-01, UC-SYNA-C-02

#### Scenario: sealed-on-answer
GIVEN turn pending
WHEN AI trả lời thành công
THEN status=answered_sealed, `envelope_opened_at=null`
AND gửi **N-SYNA-05** (Push) + **N-SYNA-06** (In-app); badge riêng biệt với Ask trên S-09-01

#### Scenario: open-envelope
GIVEN turn answered_sealed
WHEN POST /synastry/{id}/open
THEN set envelope_opened_at; trả result_text; không trừ thêm turn
AND Free: nội dung `result_text` **hiển thị một phần** (teaser) + CTA nâng cấp để xem đầy đủ — **không** phải hard block AUTH-003

### REQ-SYNA-005 — Hoàn khi lỗi · **Must** · ref UC-SYNA-W-01

#### Scenario: ai-failure-refund
GIVEN đã trừ turn trong pool
WHEN AI/server lỗi
THEN status=failed → refunded, cộng lại 1 turn vào pool tự động, idempotent
AND toast N-SYNA-03

### REQ-SYNA-006 — Top-up pool theo renewal năm · **Must** · ref UC-SYNA-J-01

#### Scenario: yearly-topup
GIVEN user Pro tới mốc **yearly renew**, hoặc Lifetime tới **mốc năm** kể từ ngày mua
WHEN job renewal chạy
THEN cộng dồn **+4** vào turn còn lại trong pool, **không giới hạn trần tích lũy**
AND gửi N-SYNA-07

#### Scenario: monthly-no-topup
GIVEN user Pro renew **hằng tháng**
WHEN job renewal chạy
THEN **không** cộng thêm turn vào pool

### REQ-SYNA-007 — Drop gói: khóa nội dung & profile · **Must** · ref UC-SYNA-W-02

#### Scenario: drop-lock
GIVEN user Pro/Lifetime hết hạn
WHEN job drop chạy
THEN hạ Free ngay; mọi SYNASTRY_TURN đã answered chuyển `content_locked=true` (ẩn nội dung, giữ `result_text`)
AND profile vượt cap Free (1) chuyển `status=locked` — khóa profile **tạo mới nhất trước**
AND gửi N-SYNA-08 (cùng lúc N-PAY-03)

### REQ-SYNA-008 — Mua lại: mở khóa toàn bộ · **Must** · ref UC-SYNA-W-03

#### Scenario: repurchase-unlock
GIVEN user vừa mua lại Pro/Lifetime sau khi bị drop
WHEN IAP verified
THEN mọi SYNASTRY_TURN `content_locked=false`; mọi PROFILE `status=active` — mở khóa **ngay lập tức**, không cần thao tác thêm từ user

## Open points (chưa chốt — xem CR §5C)

- `SYNASTRY_TURN` là entity tách riêng hay mở rộng `ASK_TURN` ở mức implementation — CR quyết định tách riêng để tracking pool độc lập.
- Lifetime `synastry_profile_cap` giả định = Pro (4) — cần xác nhận riêng.
