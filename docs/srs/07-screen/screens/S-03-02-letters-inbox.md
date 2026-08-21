---
type: screen
name: S-03-02-letters-inbox
status: draft
dependencies:
  - ../../04-features/F06-the-priest-chat.md
  - ./S-03-01-chat-priest.md
---

# S-03-02 — Letters inbox (chuông)

## Purpose

Khung **dạng hộp thư** (danh sách theo thời gian / ngày) nhưng mỗi câu trả lời hoàn thành được **giấu trong phong bì thư cổ** (sealed). User mở phong bì mới đọc nội dung.

**Entry:** item “thư mới” trên **S-09-01** In-app notifications · deep link Push N-ASK-05 · banner N-ASK-06 — **không** phải đích mặc định của chuông header (chuông → S-09-01).

## Route / Screen ID

- Screen ID: `S-03-02`
- Entry: S-09-01 (item thư) · deep link push "Thư mới từ The Priest"
- Auth: required

## Layout

1. **Khung dạng thread / ngày** (visual giống inbox thư) — **không** phải realtime messaging.
2. Mỗi item **Answered**:
   - **Sealed:** card phong bì thư cổ (wax seal / envelope art) + preview ngắn (ngày gửi Ask, domain gợi ý nếu có) — **không** lộ `answer` text.
   - **Opened:** phong bì đã mở + full câu trả lời + nút Report.
3. Item **Pending** (nếu show ở đây): không phải phong bì — chip "đang viết…" hoặc chỉ nằm ở S-03-01.

## Controls

| Control | Loại | Ràng buộc / Hành vi |
|---|---|---|
| Badge chuông (header) | Badge | = `unread_inapp_count` trên **S-09-01** (không chỉ sealed Letters) |
| List Letters | List (group theo ngày, cửa sổ 30 ngày) | Chỉ turn đã có answer (hoặc kèm pending tùy product — mặc định **chỉ sealed/opened**) |
| Envelope sealed | Card / Button | Tap → animation mở phong bì → `POST /ask/turns/{id}/open` → hiện answer; badge −1 |
| Envelope opened | Content | Rich text answer theo style × length user pref; Report |
| Report | IconButton | Trên mỗi thư đã mở (FR-07.3) |
| Empty state | — | "Chưa có thư. Hãy Ask The Priest." → CTA sang S-03-01 |

## Behaviors

- Mở phong bì **không** trừ quota (đã trừ lúc Ask).
- Badge chỉ đếm **sealed** (đã trả lời, chưa mở) — không đếm pending.
- **Khi AI generate xong** (turn → answered sealed):
  1. Backend ghi NOTIFICATION + gọi UC-NOTI-J-01.
  2. **Push N-ASK-05** (nếu OS cho phép) — tap → deep link **S-03-02**, focus thư đó (vẫn sealed).
  3. **In-app N-ASK-06** — ghi 1 dòng vào **S-09-01** + tăng badge chuông; banner/pulse nếu app foreground; tap banner → S-03-02 (hoặc S-09-01 tùy product).
  4. Chuông trên mọi màn → mở **S-09-01**; user vào Letters từ item thư.
- Lịch sử 30 ngày (FR-06.6); turn cũ hơn không trả.
- Visual: **vintage envelope** — sealed vs opened rõ ràng; tránh nhìn như bubble Ask realtime.
