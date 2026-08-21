---
type: screen
name: S-10-01-synastry
status: draft
dependencies:
  - ../../04-features/F11-synastry.md
  - ./S-10-02-synastry-letter.md
  - ./S-04-01-life-map.md
---

# S-10-01 — Synastry (split-view mặc định)

## Purpose

Màn mặc định của tab **Synastry**: split-view — **bản đồ sao rút gọn của bản thân** (trái, lấy sẵn từ Life map) và **"Their chart"** (phải — trống hoặc profile người khác đã chọn). User chọn/thêm người, chọn loại tương hợp (Love/Friendship/Partnership), gửi yêu cầu — trừ 1 turn trong **pool dùng chung toàn tài khoản**. Kết quả giao qua async + phong bì, đọc tại [S-10-02](S-10-02-synastry-letter.md).

## Route / Screen ID

- Screen ID: `S-10-01`
- Tab bar label: **Synastry**
- Auth: required

## Layout

1. **Header chung app:** Avatar → S-07-02 · chuông (badge unread → S-09-01) · badge gói (optional).
2. **Split-view:**
   - **Trái** — bản đồ sao rút gọn của bản thân user (read-only, cùng chart_data từ Life map).
   - **Phải** — "Their chart":
     - **Chưa có profile nào:** khung trống + CTA "Thêm người để xem tương hợp".
     - **Đã có ≥1 profile:** selector chọn profile đã lưu (chip/dropdown) + CTA "Thêm người mới" (disable khi đạt cap).
3. **ChipGroup loại tương hợp:** Love · Friendship · Partnership — hiện sau khi đã chọn/tạo profile.
4. **Badge pool:** "Còn N/cap lượt tương hợp" — nổi bật gần nút Gửi.
5. **Nút Gửi:** disable khi chưa chọn profile hoặc chưa chọn loại hoặc pool = 0.

## Controls

| Control | Loại | Ràng buộc / Hành vi |
|---|---|---|
| Chart bên trái (bản thân) | Chart preview | Read-only, tính sẵn từ Life map |
| Chart bên phải ("Their chart") | Chart preview / Empty state | Trống khi chưa có profile; hiện chart rút gọn khi đã chọn profile |
| CTA "Thêm người" | Button | Mở form nhập ngày-giờ-nơi sinh → `POST /synastry-profiles`; disable + tooltip khi đạt cap (Free 1, Pro/Lifetime 4) |
| Selector profile | List/Dropdown | Hiện khi đã có ≥1 profile — chọn "Their chart" cho lượt này |
| Form profile mới | Form (date, time, city autocomplete → tz) | Xác nhận & lưu — **không sửa/xóa** sau khi tạo |
| ChipGroup loại tương hợp | Segmented 3 lựa chọn | Love · Friendship · Partnership — bắt buộc chọn 1 |
| Badge pool | Label | "Còn N/cap lượt" (Free 1, Pro/Lifetime 4 — cộng dồn khi renew năm) |
| Nút Gửi | Button | `POST /synastry {profile_id, compatibility_type}` → 202; trừ 1 turn |
| Avatar | IconButton (header) | → S-07-02 Profile |
| Icon chuông | IconButton (header global) | Badge unread (gộp Ask + Synastry) → S-09-01 |
| List "Đang chờ" | List | Turn `status=pending` — "The Priest đang luận giải tương hợp…" |
| CTA subscription | Button | Khi pool = 0 hoặc đạt cap profile → S-06-01 |

## Microcopy

- Empty state phải: *"Thêm người để xem mức độ hòa hợp giữa hai bạn."*
- Helper pool: *"Mỗi lần xem tương hợp tốn 1 lượt — dùng chung cho mọi loại và mọi người."*
- Sau gửi: *"Đã gửi. Khi có thư trả lời, chuông sẽ báo."*
- Free đạt cap: *"Nâng cấp Pro để thêm người và xem nhiều tương hợp hơn."*

## Behaviors

- Journal mode → chặn, redirect CTA Rectification (kế thừa nguyên tắc F05).
- Gửi thành công → toast + turn vào list Đang chờ (mirror S-03-01).
- **Không** hiện kết quả trên S-10-01 khi AI xong — **N-SYNA-05/06** → chuông/S-09-01 → đọc phong bì tại **S-10-02**.
- Pool = 0 → paywall (S-06-01), QUOTA-001.
- Đạt cap profile → AUTH-003, CTA nâng cấp (nếu Free) hoặc thông báo giới hạn (nếu Pro/Lifetime).
- Lỗi AI sau khi trừ → hoàn turn vào pool (UC-SYNA-W-01) + toast N-SYNA-03; gỡ Đang chờ.
- User bị drop Pro/Lifetime với >1 profile: chỉ profile **tạo mới nhất** còn hiển thị active, các profile khác hiện dạng khóa (không chọn được) + CTA nâng cấp lại.
