---
type: user-story
name: auth
status: draft
dependencies:
  - ../04-features/F01-auth.md
---

> User story **độc lập** — map 1:1 với **F01** · BF-00 · [01-business-flow.md](../../biz-flow/01-business-flow.md).

# User Story — US-AUTH-01: Đăng ký, đăng nhập & quản lý tài khoản

**Version:** 1.0.0
**Author:** Phuongdt1
**Last Updated:** 2026-07-22
**Nguồn:** UC-USER-C-01/02/04/05 · [business rules](../15-usecase-rules.md) · [ERD USER](../../design/04-database-spec.md)

> Case ngách: không guest mode · OAuth Apple/Google + email · session JWT · đăng xuất không xóa server data · xóa tài khoản hard delete GDPR.

## 1. Mô tả chung

**Là** user (mới hoặc quay lại), **tôi muốn** đăng ký/đăng nhập và quản lý phiên tài khoản, **để** dữ liệu gắn account trước khi vào onboarding hoặc tiếp tục dùng app.

- Đăng ký qua Apple, Google hoặc email — **không** guest mode (FR-01.1).
- User mới → onboarding bắt buộc (`onboarding_completed=false`).
- User cũ → load entitlement + `access_mode` → Home hoặc tiếp onboarding.
- Đăng xuất: revoke session local/server; **không** xóa dữ liệu server.
- Xóa tài khoản: hard delete toàn bộ dữ liệu cá nhân (GDPR/CCPA).

## 2. Màn hình

| Màn | Vai trò |
|---|---|
| S-01-03 — Auth (bước đầu onboarding) | Apple / Google / email sign-in |
| S-07-01 — Settings | Đăng xuất, xóa tài khoản |

## 3. Mô tả màn hình chi tiết

| Control | Loại | Logic hiển thị / Ràng buộc |
|---|---|---|
| Nút Sign in with Apple | Button | OAuth flow native |
| Nút Sign in with Google | Button | OAuth flow native |
| Email + mật khẩu | Form | Register hoặc login email |
| Nút Đăng xuất | Button | Confirm optional; clear local session + PIN unlock state |
| Nút Xóa tài khoản | Button | Dialog xác nhận không hoàn tác → hard delete |

## 4. Sequence Diagram

```mermaid
sequenceDiagram
    actor U as User
    participant FE as Mobile App
    participant PR as OAuth Provider
    participant BE as Backend
    participant DB as DB

    U->>FE: Chọn Apple/Google/email
    alt OAuth
        FE->>PR: Native OAuth
        PR-->>FE: id_token
        FE->>BE: POST /auth/oauth
    else Email register/login
        FE->>BE: POST /auth/email/register hoặc /login
    end
    alt Tài khoản mới
        BE->>DB: INSERT USER,         BE-->>FE: tokens + is_new_user=true
        FE-->>U: → Onboarding (F02)
    else Tài khoản cũ
        BE->>DB: Load entitlement, access_mode
        BE-->>FE: tokens + is_new_user=false
        alt onboarding_completed
            FE-->>U: → Home
        else
            FE-->>U: → Tiếp onboarding
        end
    end
```

## 5. Danh sách API liên quan

| API | Mô tả |
|---|---|
| `POST /auth/oauth` | Apple/Google login — tạo hoặc khôi phục USER |
| `POST /auth/email/register` | Đăng ký email |
| `POST /auth/email/login` | Đăng nhập email |
| `POST /auth/logout` | Revoke refresh token |
| `DELETE /users/me` | Hard delete account + toàn bộ dữ liệu |

## 6. Acceptance Criteria

### 6.1 Rule-based

| Mã rule | API | Tên rule | Mô tả rule cụ thể | Lỗi thông báo/Xử lý |
|---|---|---|---|---|
| R-01 | `POST /auth/*` | Không guest | Bắt buộc auth trước mọi luồng | — |
| R-02 | `POST /auth/oauth` | Provider hợp lệ | Verify id_token với Apple/Google | AUTH-005 |
| R-03 | `POST /auth/email/*` | Validate email/password | Policy mật khẩu | VAL-001 |
| R-04 | `POST /auth/*` | Không trùng USER | Provider/email đã tồn tại → login | — |
| R-05 | Protected API | Session hợp lệ | JWT hết hạn → yêu cầu login lại | AUTH-001 |
| R-06 | `POST /auth/logout` | Không xóa server | Chỉ revoke session | — |
| R-07 | `DELETE /users/me` | Hard delete | Xóa toàn bộ dữ liệu cá nhân 1 transaction | — |

### 6.2 Scenario-based

| ID | Given | When | Then |
|---|---|---|---|
| AC-S01 | User mới | Sign in Apple lần đầu | Tạo USER + wallet; vào onboarding |
| AC-S02 | User đã có account Google | Sign in Google | Login; load entitlement; vào Home nếu đã onboarding |
| AC-S03 | Provider lỗi | OAuth fail | AUTH-005; không tạo account |
| AC-S04 | JWT hết hạn giữa onboarding | Gọi API | AUTH-001; lưu tạm bước local; login lại |
| AC-S05 | User đăng nhập | Bấm Đăng xuất | Session clear; dữ liệu server giữ nguyên |
| AC-S06 | User xác nhận xóa | DELETE account | Hard delete; logout mọi thiết bị |

### 6.3 UC traceability (sync từ usecase-rules v1.2.0)

| ID | Given | When | Then |
|---|---|---|---|
| UC-USER-C-01 | Chưa có phiên đăng nhập hợp lệ. | Với Apple/Google: xác thực OAuth token với provider; với Email: validate định dạng email và policy mật khẩu. | Tạo record USER mới; khởi tạo ENTITLEMENT defaults; access_mode để trống tới khi hoàn thành onboarding.; Nếu email/định danh provider đã tồn tại → coi là đăng nhập, không tạo trùng USER.; Điều hướng sang luồng onboarding bắt buộc (UC-USER-C-03). |
| UC-USER-C-02 | account đã tồn tại (Apple/Google/email). | Xác thực OAuth hoặc email/password; phát JWT session. | Load entitlement + entitlement snapshot + access_mode từ server (UC-SUBS-J-02).; User đã onboarding → Home; chưa onboarding → tiếp tục onboarding.; lỗi AUTH-005 — provider lỗi; AUTH-001 |
| UC-USER-C-04 | user đã đăng nhập hợp lệ | Revoke JWT/refresh token; xóa session local (PIN unlock state trên device). | Không xóa dữ liệu server. |
| UC-USER-C-05 | User đang ở phiên đăng nhập hợp lệ; đã xác nhận hành động không thể hoàn tác. | **HARD DELETE ngay toàn bộ dữ liệu cá nhân** trong 1 transaction. | subscription + subscription mất, không hoàn tiền.; Thu hồi phiên; đăng xuất mọi thiết bị. |
