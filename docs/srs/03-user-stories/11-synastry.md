---
type: user-story
name: synastry
status: draft
dependencies:
  - ../04-features/F11-synastry.md
---

> User story **độc lập** — Synastry bản rút gọn (profile nhẹ + pool turn + Letters phong bì). ID UC: `UC-SYPR-*` (profile), `UC-SYNA-*` (turn/pool) để trace.

# User Story — US-SYNA-01: Synastry (profile nhẹ, pool turn, thư phong bì)

**Version:** 1.0.0
**Author:** Phuongdt1
**Last Updated:** 2026-08-03
**Nguồn:** [CR-20260803-synastry-feature](../../change-requests/CR-20260803-synastry-feature.md) · [F11-synastry.md](../04-features/F11-synastry.md) · [ERD](../../design/04-database-spec.md) · [state diagram §4b/§5](../../biz-flow/07-state-machines.md#4b-synastry_turn--tương-hợp--trừ-pool--phong-bì--mvp-f11)

## 1. Mô tả chung

**Là** user đã đăng nhập, **tôi muốn** nhập ngày-giờ-nơi sinh của một người khác, chọn loại tương hợp (Love/Friendship/Partnership) và nhận luận giải khi sẵn sàng, **để** hiểu mức độ hòa hợp giữa tôi và người đó mà không phải chờ như chat realtime.

Model quota là **pool turn dùng chung toàn tài khoản** — không theo profile, không theo loại tương hợp:

1. **Tab Synastry (S-10-01):** split-view — bản đồ sao rút gọn bản thân (trái) + "Their chart" (phải, trống hoặc chọn profile đã lưu). Chọn/thêm người → chọn loại → Gửi → turn `pending`.
2. **Chuông header:** badge sealed synastry — Push/In-app **N-SYNA-05/06** (tracking riêng với badge Ask).
3. **Letters (S-10-02):** kết quả **ẩn trong phong bì thư cổ** — bấm mở mới đọc; Free thấy nội dung ẩn bớt (teaser).

Quota: **Free 1 turn (cả đời, không renew)**, **Pro 4 turn, Lifetime 4 turn** (ngang Pro) — dùng chung cho mọi tổ hợp profile × loại. Top-up **+4** chỉ khi Pro **yearly renew** hoặc Lifetime **mốc năm** (không có ở Pro renew tháng). Drop gói → khóa nội dung + profile (giữ dữ liệu); mua lại → mở khóa ngay.

## 2. Màn hình

| Màn | Vai trò |
|---|---|
| S-10-01 Synastry | Split-view mặc định + form/selector profile + chọn loại tương hợp |
| S-10-02 Synastry letter | Inbox phong bì kết quả (từ chuông header) |
| S-06-01 Paywall gói | Hết pool turn / hết profile cap / hết subscription |

## 3. Mô tả control

| Control | Loại | Logic |
|---|---|---|
| Split-view trái (bản thân) | Chart preview | Lấy sẵn từ Life map (chỉ đọc) |
| Split-view phải ("Their chart") | Selector / Form | Chọn profile đã lưu hoặc CTA thêm mới (disable khi đạt cap) |
| Form profile mới | Form ngày-giờ-nơi sinh | Xác nhận → lưu, tái sử dụng nhiều lần, không sửa/xóa sau khi tạo |
| ChipGroup loại tương hợp | Segmented 3 lựa chọn | Love · Friendship · Partnership — bắt buộc chọn trước khi gửi |
| Badge pool | Label | Còn N/cap turn hôm nay (ví dụ "3/4 lượt") |
| Nút Gửi | Button | `POST /synastry` → 202; trừ 1 turn; không block chờ AI |
| Icon chuông + badge | Header global | Badge sealed (Ask + Synastry gộp hiển thị, tracking pool riêng) → S-09-01 |
| Phong bì sealed | Card | Ẩn `result_text`; tap → open |
| Phong bì opened | Content | Hiện result_text (Free: ẩn bớt + CTA nâng cấp) |
| Card khóa (locked) | Content | Khi bị drop gói — mờ + CTA "Nâng cấp để mở lại" |

## 4. Sequence Diagram

```mermaid
sequenceDiagram
    actor U as User
    participant FE as Mobile App
    participant BE as Backend
    participant AI as The Priest (LLM)
    participant DB as DB

    U->>FE: Chọn/thêm profile + loại tương hợp + Gửi (S-10-01)
    FE->>BE: POST /synastry {profile_id, compatibility_type}
    BE->>BE: Validate đã chọn loại
    alt Chưa chọn loại
        BE-->>FE: 422 VAL-001 (không trừ)
    else Hợp lệ
        alt Còn turn trong pool
            BE->>DB: −1 turn pool, SYNASTRY_TURN(pending)
        else Hết turn
            BE-->>FE: 402 QUOTA-001 → paywall (N-SYNA-01)
        end
        BE-->>FE: 202 {turn_id, status:pending}
        FE-->>U: Toast đã gửi · hiện Đang chờ
        BE->>AI: Async — luận giải tương hợp theo style × length
        alt AI OK
            AI-->>BE: result_text
            BE->>DB: status=answered_sealed, envelope_opened_at=null
            BE->>BE: UC-NOTI-J-01 → N-SYNA-05 Push + N-SYNA-06 In-app
            BE-->>FE: badge chuông +1 (sealed, riêng pool Synastry)
            Note over FE,U: Push / banner báo thư mới; tap → S-10-02
            U->>FE: Bấm chuông hoặc deep link push → S-10-02
            U->>FE: Mở phong bì
            FE->>BE: POST /synastry/{id}/open
            BE->>DB: envelope_opened_at=now
            BE-->>FE: {result_text}; Free: nội dung ẩn bớt; badge −1
            FE-->>U: Hiện nội dung thư (hoặc teaser nếu Free)
        else AI lỗi
            BE->>DB: failed → refund vào pool → refunded
            BE-->>FE: toast N-SYNA-03 đã hoàn; gỡ Đang chờ
        end
    end
```

## 5. API

| API | Mô tả |
|---|---|
| `POST /synastry-profiles` | Tạo profile nhẹ — validate cap theo gói |
| `GET /synastry-profiles` | List profile đã lưu (S-10-01) |
| `POST /synastry` | Gửi yêu cầu — trừ 1 turn pool — **202** pending |
| `GET /synastry?days=30` | Letters sealed/opened, group theo ngày |
| `POST /synastry/{id}/open` | Mở phong bì — set `envelope_opened_at`; trả `result_text` |
| `GET /synastry/pool` | `{ turn_remaining, turn_cap, profile_used, profile_cap }` — badge |

## 6. Acceptance Criteria

### 6.1 Rule-based

| Mã | API | Rule | Lỗi / xử lý |
|---|---|---|---|
| R-01 | `POST /synastry-profiles` | Đủ ngày-giờ-nơi sinh | VAL-001 |
| R-02 | `POST /synastry-profiles` | Cap profile: Free 1, Pro/Lifetime 4 | AUTH-003 |
| R-03 | `POST /synastry` | Bắt buộc chọn 1 trong 3 loại tương hợp | VAL-001 |
| R-04 | `POST /synastry` | Còn turn trong pool → trừ 1 | — |
| R-05 | `POST /synastry` | Hết turn trong pool → paywall | QUOTA-001 |
| R-06 | async W-01 | Lỗi AI → hoàn turn vào pool, idempotent | AI-001 + N-SYNA-03 |
| R-07 | `POST .../open` | Chỉ turn `answered_sealed`; mở 1 lần | RES-002 nếu đã mở |
| R-08 | UX | Free: nội dung mở phong bì hiển thị **một phần** (teaser), không hard block | — |
| R-09 | Job renewal | Pro yearly / Lifetime mốc năm → +4 pool, không trần | N-SYNA-07 |
| R-10 | Job renewal | Pro **monthly** renew → **không** top-up | — |
| R-11 | Job drop | Drop Pro/Lifetime → khóa content + profile (mới nhất trước) | N-SYNA-08 |
| R-12 | Job repurchase | Mua lại → mở khóa toàn bộ ngay | N-PAY-02 |
| R-13 | tracking | Pool/badge Synastry **riêng biệt** với quota/badge Ask | — |

### 6.2 Scenario-based

| ID | Given | When | Then |
|---|---|---|---|
| AC-S01 | Free chưa có profile | Tạo profile đầu tiên | 200; profile active; còn 1 turn pool |
| AC-S02 | Free đã có 1 profile | Tạo profile thứ 2 | 403 AUTH-003 → paywall Pro |
| AC-S03 | Pro/Lifetime còn turn | Gửi 3 loại cho 1 người + 1 loại người khác | Cả 4 request hợp lệ (pool dùng chung, không theo profile/loại) |
| AC-S04 | AI trả lời xong | User ở Home / background | N-SYNA-05 Push + N-SYNA-06 In-app; badge +1; không auto-mở |
| AC-S05 | Có 1 sealed | Mở phong bì | Hiện result_text; badge −1; Free thấy teaser |
| AC-S06 | AI lỗi sau trừ | Job hoàn | refunded; turn cộng lại vào pool; toast N-SYNA-03 |
| AC-S07 | Hết turn pool | Gửi synastry | Paywall, không tạo turn |
| AC-S08 | Pro tới mốc yearly renew | Job renewal | Pool +4, không trần; N-SYNA-07 |
| AC-S09 | Pro renew tháng (không phải yearly) | Job renewal | Pool **không** đổi |
| AC-S10 | Pro drop → Free, có 3 profile | Job drop | Giữ 1 profile (tạo mới nhất), khóa 2 profile còn lại + khóa content mọi turn |
| AC-S11 | User vừa mua lại Pro | IAP verified | Mọi profile + content mở khóa ngay lập tức |

### 6.3 UC traceability

| ID | Ghi chú UX |
|---|---|
| UC-SYPR-C-01 | Tạo profile người khác (nhẹ, tái sử dụng) |
| UC-SYPR-S-01 | Xem/chọn profile đã lưu |
| UC-SYNA-C-01 | Gửi yêu cầu synastry → pending (async) |
| UC-SYNA-W-01 | AI trả lời nền → answered_sealed |
| UC-SYNA-C-02 | Mở phong bì kết quả synastry — không trừ turn |
| UC-SYNA-J-01 | Top-up +4 khi Pro yearly renew / Lifetime mốc năm |
| UC-SYNA-W-02 | Drop gói → khóa nội dung + profile |
| UC-SYNA-W-03 | Mua lại → mở khóa toàn bộ |
