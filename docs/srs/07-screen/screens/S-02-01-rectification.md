---
type: screen
name: S-02-01-rectification
status: draft
dependencies:
  - ../../04-features/F03-rectification.md
---

# S-02-01 — Rectification session

## Purpose

Nhập sự kiện đời sống + Q&A AI → chọn phương án giờ sinh.

## Route / Screen ID

- Screen ID: `S-02-01`
- Entry: S-01-01 CTA

## Controls

| Control | Hành vi |
|---|---|
| Form sự kiện | Nhiều sự kiện + câu trả lời AI (bộ câu hỏi: [S-02-01a](./S-02-01a-rectification-questionnaire.md)) |
| Danh sách phương án | Nhiều `proposed_times` |
| Áp dụng | Mở Life map, ngày 0 |
| Đổi phương án | Miễn phí ≤2 ngày; ghi "còn N ngày" |

## Behaviors

- Questionnaire: **3–14 câu**; engine dò **≤ 4h** ⊂ range (chi tiết [S-02-01a](./S-02-01a-rectification-questionnaire.md)).
- Lần 2+ hết quota → S-06-01
- Áp dụng thành công → S-01-02 + toast N-RECT-02
