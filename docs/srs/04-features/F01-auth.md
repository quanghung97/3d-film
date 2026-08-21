---
type: feature
name: auth
status: draft
priority: P0
wave: 1
prd_refs:
  - FR-01
dependencies:
  - ../03-user-stories/01-auth.md
user_stories:
  - ../03-user-stories/01-auth.md
---

# F01 — Auth (OAuth)

## Overview

Cho phép **user mới** đăng ký/đăng nhập qua Apple, Google hoặc email trước khi vào onboarding. Không guest mode.


## Priority

| Thuộc tính | Giá trị |
|:--|:--|
| **Priority** | `P0` |
| **Wave** | 1 (PRD §12) |
| **PRD** | FR-01 |
| **Phạm vi** | MVP §4.1 |

Onboarding gắn tài khoản — PRD §4.1, hành trình 1–2.

**Roll-up UC trong feature:** Must 6 · Should 0 · Could 0 (Should/Could có thể defer sau wave feature).

## Requirements

### REQ-AUTH-001 — Social / email login · **Must**

#### Scenario: first-login-success
GIVEN app cold start không có session
WHEN user hoàn tất OAuth hoặc đăng ký email hợp lệ
THEN tạo USER mới hoặc khôi phục USER hiện có
AND trả access_token
AND điều hướng onboarding nếu `onboarding_completed=false`

#### Scenario: session-expired
GIVEN JWT hết hạn giữa onboarding
WHEN gọi API bảo vệ
THEN trả AUTH-001
AND lưu tạm bước đã nhập, yêu cầu đăng nhập lại

#### Scenario: oauth-provider-error
GIVEN provider trả lỗi
WHEN POST /auth/oauth
THEN AUTH-005 — không tạo account

## Requirements (sync từ usecase-rules v1.2.0 — 2026-07-22)

### REQ-AUTH-01 — Đăng ký tài khoản · `CRUD` · **Must** · ref UC-USER-C-01

#### Scenario: user-c-01 (UC-USER-C-01)
GIVEN Chưa có phiên đăng nhập hợp lệ.
WHEN Với Apple/Google: xác thực OAuth token với provider; với Email: validate định dạng email và policy mật khẩu.
THEN Tạo record USER mới; khởi tạo ENTITLEMENT defaults cho tài khoản; access_mode để trống tới khi hoàn thành onboarding.
AND Nếu email/định danh provider đã tồn tại → coi là đăng nhập, không tạo trùng USER.
AND Điều hướng sang luồng onboarding bắt buộc (UC-USER-C-03).

### REQ-AUTH-02 — Đăng nhập · `CRUD` · **Must** · ref UC-USER-C-02

#### Scenario: user-c-02 (UC-USER-C-02)
GIVEN account đã tồn tại (Apple/Google/email).
WHEN Xác thực OAuth hoặc email/password; phát JWT session.
THEN Load entitlement + entitlement snapshot + access_mode từ server (UC-SUBS-J-02).
AND User đã onboarding → Home; chưa onboarding → tiếp tục B1.
AND lỗi AUTH-005 — provider lỗi; AUTH-001

### REQ-AUTH-04 — Đăng xuất · `CRUD` · **Must** · ref UC-USER-C-04

#### Scenario: user-c-04 (UC-USER-C-04)
GIVEN user đã đăng nhập hợp lệ
WHEN Revoke JWT/refresh token; xóa session local (PIN unlock state trên device).
THEN Không xóa dữ liệu server.

### REQ-AUTH-05 — Xóa tài khoản · `CRUD` · **Must** · ref UC-USER-C-05

#### Scenario: user-c-05 (UC-USER-C-05)
GIVEN User đang ở phiên đăng nhập hợp lệ; đã xác nhận hành động không thể hoàn tác.
WHEN **HARD DELETE ngay toàn bộ dữ liệu cá nhân** trong 1 transaction: USER, USER_ONBOARDING, BIRTH_DATA (self + của PROFILE), PROFILE, JOURNAL_ENTRY, LIFE_EVENT, CALENDAR_DAY, ASK_SESSION/ASK_TURN, RECTIFICATION_SESSION, LIFE_MAP, INTERPRETATION, ALERT, SYNASTRY_TURN, AI_MEMORY_CONTEXT, CONSENT, SUBSCRIPTION/ENTITLEMENT. Không giữ lại gì gắn định danh user (đã chốt: hard delete, không grace period).
THEN **subscription còn hạn đều MẤT, không hoàn tiền** (đã chốt); việc hủy auto-renew ở store là trách nhiệm user theo policy Apple/Google.
AND Thu hồi phiên đăng nhập; đăng xuất khỏi mọi thiết bị.
