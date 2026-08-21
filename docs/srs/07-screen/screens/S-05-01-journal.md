---
type: screen
name: S-05-01-journal
status: draft
dependencies:
  - ../../04-features/F04-journal.md
---

# S-05-01 — Journal list & editor

## Purpose

Danh sách entry + soạn/sửa/xóa sau khi unlock PIN.

## Route / Screen ID

- Screen ID: `S-05-01`
- Tab: Journal

## Controls

| Control | Ràng buộc |
|---|---|
| PinInput | 6 số, mỗi session |
| List entry | Mới nhất trước |
| TextArea | Text-only, timestamp read-only |
| Xóa | Xác nhận, hard delete |

## Behaviors

- Sai PIN 3 lần → khóa 3h (N-JOUR-01)
- Opt-in AI đọc journal → N-LEGAL-02
