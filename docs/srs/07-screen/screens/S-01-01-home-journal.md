---
type: screen
name: S-01-01-home-journal
status: draft
dependencies:
  - ../../04-features/F02-onboarding-birth-data.md
  - ../../04-features/F03-rectification.md
  - ../../04-features/F10-home-layout-transit-news.md
---

# S-01-01 — Home (Journal mode)

## Purpose

Màn chính khi `access_mode=journal`: journal-first, CTA rectification cố định, kèm Transit news (global).

## Route / Screen ID

- Screen ID: `S-01-01`
- Tab: Home
- Auth: required

## Controls (trích)

| Control | Hành vi |
|---|---|
| Transit news | Render inline; tin global mới nhất theo `published_at` (F10); ẩn nếu chưa có entry |
| CTA Rectification | Luôn hiện; "lần đầu miễn phí" |
| Quick links | Journal, Ask, Cài đặt (→ S-07-01) |
| Header — Avatar | → **S-07-02 Profile** |
| Header — Chuông | Badge unread → **S-09-01** In-app notifications |
| Banner mode | Giải thích Journal mode vs Life map |

## Behaviors

- Bấm Rectification → S-02-01
- Không truy cập Life map interpretation (redirect CTA)
- Transit news hiển thị độc lập với `access_mode` — không cần life map
