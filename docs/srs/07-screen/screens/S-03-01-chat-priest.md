---
type: screen
name: S-03-01-ask-the-priest
status: draft
dependencies:
  - ../../04-features/F06-the-priest-chat.md
  - ./S-03-02-letters-inbox.md
---

# S-03-01 — Ask The Priest

## Purpose

**Ask** — soạn **thư tâm sự** gửi The Priest (không phải chat realtime). Nội dung dài hơn một câu hỏi ngắn; user gửi rồi rời màn — AI trả lời lâu nên **không** stream tại chỗ. Khi có thư: **chuông** → [S-09-01](S-09-01-inapp-notifications.md) → item thư → [S-03-02 Letters](S-03-02-letters-inbox.md) (phong bì).

## Route / Screen ID

- Screen ID: `S-03-01`
- Tab bar label: **Ask**
- Auth: required

## Layout

1. **Header chung app:** Avatar → S-07-02 · **chuông** (badge unread → S-09-01) · badge gói (optional).
2. **Thân Ask:** form soạn thư tâm sự + danh sách thư **đang chờ** (pending).
3. **Không** có thread hội thoại realtime cuộn liên tục trên màn này.

## Controls

| Control | Loại | Ràng buộc / Hành vi |
|---|---|---|
| TextArea thư tâm sự | TextArea (đa dòng) | **≤500 ký tự**; bộ đếm `n/500`; Gửi disable khi rỗng hoặc >500 |
| Nút Gửi / Ask | Button | Validate → `POST /ask/turns` → **202 Accepted**; không chờ AI trên UI |
| Badge quota | Label | "Còn N lượt hôm nay" (Free 1 / Pro 3 / Lifetime 10) |
| Avatar | IconButton (header) | → S-07-02 Profile |
| Icon chuông | IconButton (header global) | Badge = `unread_inapp_count`; bấm → **S-09-01** |
| List "Đang chờ" | List | Các turn `status=pending` — "The Priest đang viết thư…" |
| CTA subscription | Button | Khi quota = 0 → S-06-01 |

## Microcopy

- Placeholder: *"Viết như một lá thư tâm sự — kể chuyện, tâm trạng, điều bạn muốn The Priest soi sáng…"*
- Helper: *"Tối đa 500 ký tự. Một thư = một lượt Ask."*
- Sau gửi: *"Đã gửi. Khi có thư trả lời, chuông sẽ báo."*

## Behaviors

- Gửi thành công → toast như trên · turn vào list Đang chờ.
- **Không** hiện câu trả lời trên S-03-01 khi AI xong — **N-ASK-05/06** → chuông/S-09-01 → đọc phong bì tại **S-03-02**.
- Xin quyền push OS lần đầu Ask (hoặc lần đầu có thư) nếu chưa cấp.
- Sai cấu trúc → VAL-001, **không trừ** lượt.
- Hết quota + hết subscription → S-06-01.
- Lỗi AI sau khi trừ → hoàn (UC-CHAT-W-03) + toast N-ASK-03; gỡ Đang chờ; **không** gửi N-ASK-05/06.
- Rate-limit → 429 / banner, không trừ lượt.
