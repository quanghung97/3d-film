---
type: user-story
name: home-transit-news
status: draft
dependencies:
  - ../04-features/F10-home-layout-transit-news.md
  - ../04-features/F05-life-map-interpretation.md
---

> User story **độc lập** — map 1:1 với **F10** · BF-08 · [01-business-flow.md](../../biz-flow/01-business-flow.md).

# User Story — US-HOME-01: Bố cục Home — Summary, Transit news & tab lĩnh vực

**Version:** 1.0.0
**Author:** Phuongdt1
**Last Updated:** 2026-07-22
**Nguồn:** REQ-HOME-001/002, REQ-NEWS-001 · UC-USER-J-01, UC-USER-V-01, UC-LIFE-S/J-01 · [business rules](../15-usecase-rules.md) · [S-01-01](../07-screen/screens/S-01-01-home-journal.md), [S-01-02](../07-screen/screens/S-01-02-home-life-map.md)

> Case ngách: hero Summary **chỉ lần đầu** Life map Home · từ lần 2 hero = Transit news vĩnh viễn · **6 tab** cố định · Free khóa 4 tab lĩnh vực · Journal mode vẫn thấy Transit news.

## 1. Mô tả chung

**Là** user đã đăng nhập, **tôi muốn** thấy tổng quan lá số lần đầu vào Home Life map, rồi tin transit từ lần sau, cùng lối tắt sang các lĩnh vực luận giải, **để** nhanh chóng nắm giá trị cá nhân hóa và luôn có nội dung mới khi quay lại app.

- Life map Home (`S-01-02`): hero động + hàng tab **6 tab** (Summary + 5 lĩnh vực MVP).
- Lần đầu: hero = Summary; set `life_map_home_visited=true`.
- Từ lần 2: hero = Transit news; Summary lùi thành tab đầu hàng tab.
- Free: chỉ mở Summary + `selected_interest`; 4 tab lĩnh vực còn lại khóa → paywall.
- Journal Home (`S-01-01`): Transit news inline, không cần life map.

## 2. Màn hình

| Màn | Vai trò |
|---|---|
| S-01-02 — Home (Life map) | Hero Summary/Transit news + hàng tab lĩnh vực |
| S-01-01 — Home (Journal) | Transit news global; không có hero Summary/tab lĩnh vực |
| S-04-01 — Life map | Đích điều hướng khi bấm tab đã mở khóa |
| S-06-01 — Paywall | Free bấm tab khóa |

## 3. Mô tả màn hình chi tiết

| Control | Loại | Logic hiển thị / Ràng buộc |
|---|---|---|
| Hero section | Content | `life_map_home_visited=false` → Summary; `true` → Transit news (ẩn nếu empty) |
| Hàng tab lĩnh vực | ChipGroup | Luôn **6 tab** (Summary + 5 MVP); Free: icon khóa trên 4 tab ≠ Summary/interest |
| Transit news (Journal Home) | Content | GET /transit-news/latest; ẩn nếu 204/empty |

## 4. Sequence Diagram

```mermaid
sequenceDiagram
    actor U as User
    participant FE as Mobile App
    participant BE as Backend
    participant DB as DB

    U->>FE: Mở tab Home
    FE->>BE: GET /home/layout
    BE->>DB: USER.life_map_home_visited, access_mode, tier, selected_interest
    alt access_mode=life_map AND life_map_home_visited=false
        BE->>BE: GET /interpretations?domain=summary
        BE->>DB: SET life_map_home_visited=true
        BE-->>FE: hero=summary, tabs[6]
    else access_mode=life_map AND life_map_home_visited=true
        BE->>BE: GET /transit-news/latest
        BE-->>FE: hero=transit_news (+ summary as tab[0]), tabs[6]
    else access_mode=journal
        BE->>BE: GET /transit-news/latest
        BE-->>FE: transit_news inline (no domain tabs)
    end
    FE-->>U: Render Home

    U->>FE: Bấm tab lĩnh vực
    alt Free + tab khóa
        FE-->>U: → S-06-01 paywall
    else tab mở khóa
        FE-->>U: → S-04-01 (domain filter)
    end
```

## 5. Danh sách API liên quan

| API | Mô tả |
|---|---|
| `GET /home/layout` | Hero mode + danh sách 6 tab (lock state theo tier) |
| `GET /transit-news/latest` | Tin transit global mới nhất; 204 nếu chưa có |
| `GET /interpretations?domain=summary` | Nội dung hero Summary lần đầu |

## 6. Acceptance Criteria

### 6.1 Rule-based

| Mã rule | API | Tên rule | Mô tả rule cụ thể | Lỗi/Xử lý |
|---|---|---|---|---|
| R-01 | `GET /home/layout` | Hero lần đầu | Life map + `life_map_home_visited=false` → Summary | — |
| R-02 | `GET /home/layout` | Hero từ lần 2 | `life_map_home_visited=true` → Transit news | — |
| R-03 | `GET /transit-news/latest` | Empty state | Không có TRANSIT_NEWS → ẩn hero, không lỗi | 204 OK |
| R-04 | `GET /home/layout` | 6 tab cố định | Summary + 5 lĩnh vực MVP mọi tier | — |
| R-05 | Tab click | Free lock | Tab ≠ Summary/selected_interest → paywall | AUTH-003 |
| R-06 | Tab click | Paid unlock | Pro/Lifetime mọi tab → S-04-01 | — |
| R-07 | Journal Home | Transit news | `access_mode=journal` vẫn gọi /transit-news/latest | — |

### 6.2 Scenario-based

| ID | Given | When | Then |
|---|---|---|---|
| AC-S01 | Life map; `life_map_home_visited=false` | Vào Home | Hero = Summary; set visited=true |
| AC-S02 | Life map; `life_map_home_visited=true` | Vào Home | Hero = Transit news; Summary = tab[0] |
| AC-S03 | User Free | Xem hàng tab | **6 tab** hiển thị; chỉ Summary + `selected_interest` mở khóa |
| AC-S04 | User Free | Bấm tab khóa | → S-06-01; không mở S-04-01 |
| AC-S05 | User Pro/Lifetime | Xem hàng tab | **6 tab**, tất cả mở khóa |
| AC-S06 | Chưa có TRANSIT_NEWS | Hero Transit news | Ẩn hero; phần còn lại Home OK |
| AC-S07 | `access_mode=journal` | Vào Home | Transit news hiển thị (S-01-01) |

### 6.3 UC traceability

| ID | Given | When | Then |
|---|---|---|---|
| UC-USER-J-01 | AHA_MOMENT vừa viewed | Cập nhật `aha_consumed=true` | Idempotent; không reset khi cài lại app |
| UC-USER-V-01 | Onboarding có giờ sinh | Sinh aha moment Free 1 lần | Ghi AHA_MOMENT; gắn account |
| UC-LIFE-J-01 | Cron transit sự nghiệp/tài chính | Transit đổi theo biên **timezone thiết bị** | Cập nhật FR-12; có thể push N-CAREER-01 |
| UC-LIFE-S-01 | User mở màn Sự nghiệp & Tài chính | Hiển thị nội dung transit | Disclaimer tham khảo; Free/Pro đều xem được |
| UC-NOTI-J-01 | Sự kiện cần thông báo | Map N-* → push/in-app | Ghi NOTIFICATION log; push cảnh báo → Phase 2 |
