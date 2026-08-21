---
type: screen
name: S-01-02-home-life-map
status: draft
dependencies:
  - ../../04-features/F05-life-map-interpretation.md
  - ../../04-features/F10-home-layout-transit-news.md
---

# S-01-02 — Home (Life map mode)

## Purpose

Màn chính sau rectification hoặc onboarding có giờ sinh: hero động (Summary lần đầu → Transit news từ lần 2) + hàng tab lĩnh vực, entry Life map.

## Route / Screen ID

- Screen ID: `S-01-02`
- Tab: Home
- Auth: required

## Controls

| Control | Loại | Hành vi |
|---|---|---|
| Hero section | Content (render inline) | Lần đầu: `Summary` (tổng quan lá số hôm nay). Từ lần 2: `Transit news` (tin global mới nhất) |
| Hàng tab lĩnh vực | ChipGroup (shortcut, **6 tab cố định**) | Luôn hiển thị **6 tab** (Summary + 5 lĩnh vực MVP) cho mọi tier. Free: chỉ tab Summary + `selected_interest` mở khóa, **4 tab còn lại** hiện icon khóa. Từ lần 2, tab `Summary` xuất hiện ở đầu hàng (thay hero) |
| Header — Avatar | IconButton | → **S-07-02 Profile** |
| Header — Chuông | IconButton + badge | Badge = unread in-app notis; bấm → **S-09-01** |

## Behaviors

- Lần đầu vào Home (`life_map_home_visited=false`): hero = Summary; hệ thống set `life_map_home_visited=true` ngay sau khi render.
- Từ lần vào thứ 2 (vĩnh viễn): hero = Transit news; Summary lùi thành tab đầu hàng tab lĩnh vực.
- Hàng tab lĩnh vực **luôn hiện đủ 6 tab** (Summary + 5 MVP) bất kể tier — không ẩn bớt tab theo Free.
- Free bấm tab đã mở khóa (Summary hoặc `selected_interest`) → điều hướng S-04-01, lọc sẵn theo lĩnh vực (tab Summary → S-04-01 dạng tổng quan, không lọc).
- Free bấm tab khóa (**4 tab** lĩnh vực còn lại) → điều hướng S-06-01 paywall, không mở S-04-01 (AUTH-003).
- Pro/Lifetime bấm bất kỳ tab nào (kể cả tab Summary khi đã lùi xuống) → điều hướng S-04-01, lọc sẵn theo lĩnh vực tương ứng.
- Free không đổi được lĩnh vực mở khóa — cố định theo `selected_interest` chọn lúc onboarding.
- Cảnh báo mới → Phase 2 (S-08-01).
- Thư Ask mới → **N-ASK-05** Push + **N-ASK-06** In-app (ghi vào S-09-01 + badge chuông); không auto-navigate / không auto-mở phong bì. Tap chuông → S-09-01; tap item thư → S-03-02.
- Transit news trống (chưa có entry) → ẩn hero, không chặn phần còn lại của Home.
