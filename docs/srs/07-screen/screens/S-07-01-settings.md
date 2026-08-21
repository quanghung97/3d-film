---
type: screen
name: S-07-01-settings
status: draft
dependencies:
  - ../../04-features/F01-auth.md
  - ../../04-features/F02-onboarding-birth-data.md
  - ../../04-features/F04-journal.md
  - ../../04-features/F05-life-map-interpretation.md
  - ../../04-features/F08-subscription-wallet.md
  - ../../02-glossary.md
  - ../../03-user-stories/01-auth.md
  - ../../03-user-stories/04-journal-pin.md
---

# S-07-01 — Settings (Cài đặt)

## Purpose

Màn cài đặt tài khoản & tuỳ chọn trải nghiệm: **style + độ dài luận giải**, gói subscription, ngôn ngữ, journal AI opt-in, **đổi PIN journal**, **đăng xuất**, **xóa tài khoản**.

## Route / Screen ID

| Thuộc tính | Giá trị |
|:--|:--|
| Screen ID | `S-07-01` |
| Auth | Required |
| Entry | Từ **S-07-02 Profile** (nút Cài đặt) · Quick link Home · deep link |
| Back | Pop về màn trước (Home / tab hiện tại) |

## Layout (thứ tự section)

1. Tuỳ chọn luận giải
2. Gói & ví
3. Nhật ký & quyền riêng tư
4. Tài khoản
5. *(Danger zone — cuối màn)*

---

## 1. Tuỳ chọn luận giải

### Style (6) — UC-USER-C-06

| Control | Loại | Hành vi |
|:--|:--|:--|
| Radio list 6 style | Card + tên UI + mô tả ngắn | Xem [glossary §Style luận giải (6)](../../02-glossary.md#style-luận-giải-6) |
| Preview snippet | Text (optional) | 1 câu mẫu theo style đang chọn |

**Behaviors:**
- Mọi gói chọn được cả 6 style; apply ngay Life map + chat.
- Chọn → `PATCH /users/me/preferences` `{ interpretation_style }`.
- Style `classic_jyotishi` → kích hoạt skin sen đèn (theme toàn app).

### Độ dài (3) — UC-USER-C-06

| Control | Loại | Hành vi |
|:--|:--|:--|
| Segmented control | 3 segment | Ngắn gọn (`brief`) · Cân bằng (`balanced`) · Sâu (`deep`) |
| Badge 🔒 | trên segment | `balanced`/`deep` khi user Free |

**Behaviors:**
- Chọn → `PATCH /users/me/preferences` `{ interpretation_length }` → apply ngay.
- Free chọn `balanced`/`deep` → hint Pro + giữ `brief` (hoặc mở S-06-01 paywall).

---

## 2. Gói & ví

| Control | Loại | Hành vi | UC |
|:--|:--|:--|:--|
| Trạng thái gói | Read-only row | Free / Pro / Lifetime + ngày hết hạn (nếu có) | UC-SUBS-C-02 |
| Nút Nâng cấp | Button | → S-06-01 paywall (Free hoặc Pro muốn Lifetime) | UC-SUBS-C-01 |
| Restore purchase | Text button | Khôi phục entitlement đã mua | UC-USER-W-03 |

---

## 3. Nhật ký & quyền riêng tư

| Control | Loại | Hành vi | UC |
|:--|:--|:--|:--|
| AI đọc journal | Toggle | `journal_ai_optin` — opt-in The Priest dùng journal 30 ngày (FR-07.2) | Consent |
| Ngôn ngữ | Picker / row | `preferred_language` | — |

**Behaviors:**
- Toggle AI journal → `PATCH /users/me/preferences` `{ journal_ai_optin }`; tắt → loại journal khỏi memory context lần refresh sau.

---

## 4. Tài khoản

### 4a. Đổi mã PIN journal — UC-JOUR-W-03

| Control | Loại | Hành vi |
|:--|:--|:--|
| Row "Đổi mã PIN nhật ký" | Navigation row | Mở sheet/modal đổi PIN |
| Ô PIN hiện tại | PinInput (6 số) | Bắt buộc; che ký tự |
| Ô PIN mới | PinInput (6 số) | Bắt buộc |
| Ô xác nhận PIN mới | PinInput (6 số) | Phải khớp PIN mới |
| Nút Lưu | Button primary | Gửi `PUT /journal/pin` |
| Link "Quên mã PIN?" | Text link | → luồng re-auth (§4a.1) |

**Tiền điều kiện:** `USER.journal_pin_hash` đã tồn tại (user đã đặt PIN lúc onboarding B11 hoặc lần đầu vào Journal).

**Behaviors:**
- Nhập đúng PIN cũ + PIN mới khớp xác nhận → ghi đè hash; toast thành công; đóng sheet.
- Sau đổi PIN: session journal hiện tại **vẫn unlocked** (không bắt nhập lại trong cùng session).
- Lỗi VAL-001: PIN cũ sai / PIN mới không khớp / không đủ 6 chữ số → chặn, không đổi.

**API:** `PUT /journal/pin` — body `{ current_pin, new_pin }` (server hash; không gửi plaintext qua log).

#### 4a.1 Quên PIN (không dùng UC-JOUR-W-03)

| Bước | Hành vi |
|:--|:--|
| 1 | User tap "Quên mã PIN?" |
| 2 | Re-auth đăng nhập account (OAuth/email theo provider đã liên kết) |
| 3 | Thành công → màn đặt PIN mới (2 lần xác nhận) |
| 4 | `POST /journal/pin/reset` sau re-auth → ghi đè `journal_pin_hash` |

- Re-auth thất bại → AUTH-001; không cho đặt PIN mới (FR-04.11).

### 4b. Đăng xuất — UC-USER-C-04

| Control | Loại | Hành vi |
|:--|:--|:--|
| Nút Đăng xuất | Button (secondary) | Xác nhận optional (1 dialog) |

**Behaviors:**
- Tap → dialog "Bạn có chắc muốn đăng xuất?" → Xác nhận.
- `POST /auth/logout` — revoke refresh token trên server.
- Client: xóa access/refresh token local; **xóa trạng thái unlock PIN journal** trên device.
- **Không** xóa dữ liệu server.
- Điều hướng → màn Welcome / auth (S-01-03 bước đăng nhập).

### 4c. Xóa tài khoản — UC-USER-C-05

| Control | Loại | Hành vi |
|:--|:--|:--|
| Nút Xóa tài khoản | Button (destructive) | Mở flow xác nhận 2 bước |

**Flow xác nhận (2 bước):**

| Bước | Nội dung |
|:--|:--|
| 1 | Dialog cảnh báo: xóa **vĩnh viễn** mọi dữ liệu (lá số, journal, chat, subscription, gói). **Không hoàn tiền.** Hủy auto-renew tại App Store/Google Play là trách nhiệm user. |
| 2 | Nhập xác nhận (gõ `DELETE` hoặc checkbox "Tôi hiểu không thể hoàn tác") + nút Xóa vĩnh viễn |

**Behaviors:**
- `DELETE /users/me` — hard delete toàn bộ dữ liệu cá nhân trong 1 transaction (GDPR/CCPA — NFR-04).
- Thu hồi phiên mọi thiết bị; clear local session.
- Thành công → màn Welcome / auth.
- Lỗi AUTH-001 (phiên hết hạn) → yêu cầu đăng nhập lại trước khi xóa.
- Lỗi SRV-001 → rollback; giữ tài khoản; cho thử lại.

---

## Sub-screens / Modals

| ID | Tên | Trigger |
|:--|:--|:--|
| S-07-01a | Sheet đổi PIN journal | Row "Đổi mã PIN nhật ký" |
| S-07-01b | Dialog đăng xuất | Nút Đăng xuất |
| S-07-01c | Flow xóa tài khoản (2 bước) | Nút Xóa tài khoản |
| S-07-01d | Re-auth quên PIN | Link "Quên mã PIN?" |

---

## API

| Method | Path | Mô tả |
|:--|:--|:--|
| GET | `/users/me/preferences` | Load prefs khi mở Settings |
| PATCH | `/users/me/preferences` | Style, length, language, journal AI opt-in |
| PUT | `/journal/pin` | Đổi PIN `{ current_pin, new_pin }` |
| POST | `/journal/pin/reset` | Quên PIN — sau re-auth |
| POST | `/auth/logout` | Revoke session |
| DELETE | `/users/me` | Hard delete account |

**Errors:** VAL-001, AUTH-001, AUTH-003, SRV-001 — xem [08-error-catalog.md](../../08-error-catalog.md).

---

## UC traceability

| UC | Chức năng trên màn |
|:--|:--|
| UC-USER-C-06 | Style + độ dài luận giải |
| UC-SUBS-C-02 | Xem trạng thái gói |
| UC-USER-W-03 | Restore purchase |
| UC-JOUR-W-03 | Đổi mã PIN journal |
| UC-USER-C-04 | Đăng xuất |
| UC-USER-C-05 | Xóa tài khoản |

---

## Events (analytics)

| Event | Trigger |
|:--|:--|
| `interpretation_style_change` | Đổi style |
| `interpretation_length_change` | Đổi độ dài |
| `settings_view` | Mở Settings |
| `logout` | Đăng xuất thành công |
| `account_delete_confirm` | Hoàn tất xóa tài khoản |
