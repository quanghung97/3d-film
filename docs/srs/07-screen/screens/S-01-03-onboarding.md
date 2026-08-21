---
type: screen
name: S-01-03-onboarding
status: draft
dependencies:
  - ../../04-features/F01-auth.md
  - ../../04-features/F02-onboarding-birth-data.md
  - ../../../biz-flow/04-onboarding-flow.md
---

# S-01-03 — Onboarding (13 bước)

## Purpose

Luồng user mới: auth → carousel → gói → dữ liệu sinh → **style + độ dài luận giải** → mode → PIN.

## Route / Screen ID

- Screen ID: `S-01-03`
- Flow: modal/stack — không skip (FR-02.3)

## Controls (trích)

| Control | Ràng buộc |
|---|---|
| Tên hiển thị | Bắt buộc |
| Giới tính | Nam/Nữ/Khác/Không muốn nêu — tùy chọn |
| Xu hướng tính dục | Dị/Đồng/Song tính/Queer/Khác/Không muốn nêu — tùy chọn |
| Autocomplete nơi sinh | Suy timezone |
| "Có biết giờ sinh?" | Không → Journal |
| Chip mối quan tâm | Chọn 1/5 lĩnh vực MVP |
| Style luận giải (B8a) | Radio **6 style** — mặc định `beginner_friendly` |
| Độ dài luận giải (B8b) | Segmented **brief/balanced/deep** — Free 🔒 balanced/deep |
| T&C checkbox | Bắt buộc |

## Behaviors

- Hoàn thành → S-01-01 hoặc S-01-02
- Mua Pro ở B3 → S-06-01 (tùy chọn)
