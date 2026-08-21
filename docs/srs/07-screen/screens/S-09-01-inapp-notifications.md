---
type: screen
name: S-09-01-inapp-notifications
status: draft
dependencies:
  - ../../10-notifications.md
  - ./S-03-02-letters-inbox.md
  - ./S-06-01-paywall.md
---

# S-09-01 — In-app notifications (chuông)

## Purpose

**Trung tâm thông báo in-app** — danh sách thông báo trong app (không chỉ Letters). Entry từ **icon chuông header** (global). Badge = số item **chưa đọc**.

> **Phân biệt:** S-03-02 Letters = đọc **thư/phong bì** Ask. S-09-01 = **inbox thông báo** (letter-ready, paywall, rectify, career…). Tap item loại “thư mới” → deep link S-03-02.

## Route / Screen ID

| Thuộc tính | Giá trị |
|:--|:--|
| Screen ID | `S-09-01` |
| Auth | Required |
| Entry | **Chuông header** (mọi tab) · deep link từ Push (một số N-* mở S-09-01 hoặc màn đích) |
| Back | Pop |

## Layout

1. **Title** — “Thông báo”
2. **List** — group theo ngày; mỗi row: icon loại · title · preview · time · unread dot
3. **Empty** — “Chưa có thông báo”
4. **Mark all read** (optional) — text action

## Controls

| Control | Loại | Hành vi |
|:--|:--|:--|
| Badge chuông (header) | Badge | = `unread_inapp_count` (mọi loại chưa đọc trên S-09-01) |
| List item | Row | Tap → đánh dấu đã đọc + điều hướng theo `deep_link` |
| Unread filter | Segment (optional) | Tất cả / Chưa đọc |
| Mark all read | Text button | `POST /notifications/read-all` |

## Loại thông báo (MVP) → deep link

| Nguồn catalog | Ví dụ message | Deep link khi tap |
|:--|:--|:--|
| **N-ASK-06** (thư mới) | “Có thư mới từ The Priest.” | **S-03-02** (focus thư sealed) |
| N-ASK-01 / N-PAY-* | Hết quota / gói | S-06-01 hoặc S-03-01 |
| N-RECT-01/02 | Phương án / Life map mở | S-02-01 / S-01-02 |
| N-AHA-01 | Summary sẵn sàng | S-01-02 |
| N-CAREER-01 | Cập nhật sự nghiệp-tài chính | Màn career/finance (FR-12) |
| N-JOUR-01 | Khóa PIN | S-05-01 / S-07-01 |

> Toast/banner foreground (N-ASK-06 banner) **vẫn** hiện khi app mở — đồng thời **luôn** ghi 1 dòng vào S-09-01 + tăng badge chuông.

## Behaviors

- Chuông **không** mở thẳng Letters — mở **S-09-01** trước.
- Item “thư mới” → S-03-02; user mở phong bì tại Letters (không trừ quota).
- Badge chuông đếm **unread notifications**, không chỉ `sealed_count`. (Letters vẫn có sealed state riêng trên S-03-02.)
- Push N-ASK-05: tap → ưu tiên S-03-02 (đọc thư); nếu product muốn inbox-first → S-09-01 rồi tới thư.
- Phase 2: N-ALERT-* cũng vào list này khi bật F09.

## API

| Method | Path | Mô tả |
|:--|:--|:--|
| GET | `/notifications?unread=` | List in-app notifications |
| POST | `/notifications/{id}/read` | Đánh dấu đã đọc |
| POST | `/notifications/read-all` | Đọc hết |
| GET | `/notifications/badge` | `unread_count` cho header |

## Events

| Event | Trigger |
|:--|:--|
| `inapp_notif_center_open` | Mở S-09-01 |
| `inapp_notif_tap` | Tap 1 item (`notif_id`, `type`) |
| `inapp_notif_mark_all_read` | Mark all |
