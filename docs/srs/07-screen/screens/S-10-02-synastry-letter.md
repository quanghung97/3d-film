---
type: screen
name: S-10-02-synastry-letter
status: draft
dependencies:
  - ../../04-features/F11-synastry.md
  - ./S-10-01-synastry.md
---

# S-10-02 — Synastry letter (kết quả dạng thư)

## Purpose

Khung **dạng hộp thư** (mirror [S-03-02 Letters](S-03-02-letters-inbox.md)) dành riêng cho kết quả **Synastry** — mỗi luận giải tương hợp hoàn thành được **giấu trong phong bì thư cổ** (sealed) đến khi user mở. Free thấy nội dung **ẩn bớt** (teaser) thay vì hard block.

**Entry:** item "thư mới" trên **S-09-01** In-app notifications · deep link Push N-SYNA-05 · banner N-SYNA-06 — **không** phải đích mặc định của chuông header (chuông → S-09-01).

## Route / Screen ID

- Screen ID: `S-10-02`
- Entry: S-09-01 (item thư) · deep link push "Thư tương hợp mới từ The Priest"
- Auth: required

## Layout

1. **Khung dạng thread / ngày** (visual giống inbox thư, cùng ngôn ngữ hình ảnh với S-03-02) — tách riêng danh sách với Letters Ask (không gộp chung 1 list).
2. Mỗi item **Answered** (gắn loại tương hợp + tên người so sánh làm preview):
   - **Sealed:** card phong bì thư cổ (wax seal / envelope art) + preview ngắn (tên "Their chart", loại tương hợp, ngày gửi) — **không** lộ `result_text`.
   - **Opened (Pro/Lifetime hoặc Free):** phong bì đã mở + full nội dung.
   - **Opened (Free):** phong bì đã mở + nội dung **hiển thị một phần** (teaser, ví dụ 2-3 đoạn đầu) + CTA "Nâng cấp để xem đầy đủ".
   - **Locked (bị drop gói):** card mờ + CTA "Nâng cấp để mở lại" — **không** hiện nội dung dù đã từng mở.
3. Item **Pending** (nếu show ở đây): chip "đang luận giải…" hoặc chỉ nằm ở S-10-01.

## Controls

| Control | Loại | Ràng buộc / Hành vi |
|---|---|---|
| Badge chuông (header) | Badge | = `unread_inapp_count` trên **S-09-01** (gộp cả Ask + Synastry, nhưng pool tracking riêng) |
| List Synastry letters | List (group theo ngày) | Chỉ turn đã có kết quả (sealed/opened/locked) — không gồm pending |
| Envelope sealed | Card / Button | Tap → animation mở phong bì → `POST /synastry/{id}/open` → hiện result_text (đầy đủ hoặc teaser tùy tier); badge −1 |
| Envelope opened | Content | Rich text kết quả theo style × length user pref; Free: teaser + CTA nâng cấp |
| Card locked | Content (mờ) | Không hiện result_text; CTA "Nâng cấp để mở lại" |
| Empty state | — | "Chưa có thư tương hợp. Hãy xem Synastry." → CTA sang S-10-01 |

## Microcopy

- Preview sealed: *"Thư tương hợp — [Loại] với [Tên]"*
- Free teaser cắt: *"…Xem toàn bộ luận giải với Pro."*
- Locked: *"Gói của bạn đã hết hạn. Nâng cấp lại để mở khóa thư này."*

## Behaviors

- Mở phong bì **không** trừ turn (đã trừ lúc gửi).
- Badge chỉ đếm **sealed** (đã trả lời, chưa mở) — cộng chung với sealed Ask trên chuông header, nhưng pool/quota vẫn **tracking riêng** ở backend.
- **Khi AI generate xong** (turn → answered_sealed):
  1. Backend ghi NOTIFICATION + gọi UC-NOTI-J-01.
  2. **Push N-SYNA-05** (nếu OS cho phép) — tap → deep link **S-10-02**, focus thư đó (vẫn sealed).
  3. **In-app N-SYNA-06** — ghi 1 dòng vào **S-09-01** + tăng badge chuông; banner/pulse nếu app foreground; tap banner → S-10-02.
  4. Chuông trên mọi màn → mở **S-09-01**; user vào Synastry letters từ item thư.
- **Free:** nội dung mở phong bì hiển thị **một phần** — không phải AUTH-003 hard block như quy tắc Phase 2 cũ.
- **Drop Pro/Lifetime → Free:** mọi thư đã sealed/opened chuyển `content_locked=true` — hiển thị dạng **locked**, giữ nguyên `result_text` ở backend (không xóa).
- **Mua lại Pro/Lifetime:** mọi thư locked → mở khóa lại **ngay lập tức** (`content_locked=false`), không cần thao tác gì thêm.
- Không lộ `result_text` trên push.
