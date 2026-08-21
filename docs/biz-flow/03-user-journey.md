---
type: user-journey
name: user-journey
status: draft
dependencies:
  - ../srs/01-overview.md
  - 04-onboarding-flow.md
---

> User journey **độc lập** (migrate từ user-journey-lifelight).

Version: 1.0.0
Title: User Journey — Lifelight MVP
Last Updated: 2026-07-02
Source: [01-business-flow.md](01-business-flow.md) · [02-user-flow.md](02-user-flow.md) · [permission-matrix](../srs/09-permission-matrix.md)

# User Journey — Việc user có thể làm với Lifelight

> Tổng hợp hành trình **lần đầu** (activation) và **một ngày / một tuần điển hình**. Phong cách tham khảo Mango. 3 hành trình persona chính: (A) chưa có giờ sinh, (B) có giờ sinh, (C) Free→Pro.

---

## 0. Lần đầu dùng app *(activation)*

→ [BF-00 Auth](01-business-flow.md) · [BF-01 Onboarding](01-business-flow.md)

| Bước | User làm | BF | Kết quả |
|:--|:--|:--|:--|
| 1 | Đăng ký/Đăng nhập (Apple/Google/email) | BF-00 | User cũ → Home; user mới → BF-01 |
| 2 | Xem carousel **giải thích tính năng** | BF-01 | Hiểu Journal, The Priest, Life map, Rectification… |
| 3 | Xem **giới thiệu gói** (Free vs Pro) | BF-01 | Có thể mua Pro luôn (2 style, chọn style sau) |
| 4 | Nhập tên + **giới tính** + **xu hướng tính dục** (tùy chọn) | BF-01 | Hồ sơ cơ bản |
| 5 | Nhập nơi sinh (autocomplete) | BF-01 | Timezone suy tự động |
| 6 | **Có biết chắc giờ sinh không?** | BF-01 | Không chắc → auto Journal mode |
| 7 | Nhập ngày (+ giờ) sinh | BF-01 | Giờ sinh quyết định nhánh mode |
| 8 | Chọn mối quan tâm ưu tiên | BF-01 | Nhắm aha moment Free |
| 8a | **Chọn style luận giải (6)** | BF-01 | Mặc định `beginner_friendly` |
| 8b | **Chọn độ dài (3)** | BF-01 | Free: chỉ `brief`; Pro: +balanced/deep |
| 9 | Chấp nhận T&C + disclaimer | BF-01 | Consent được lưu |
| 10a | *(có giờ sinh)* Vào Home Life map lần đầu | BF-08 | Hero Summary + 6 tab |
| 10b | *(không giờ sinh)* Vào **Journal mode** | BF-01 | Home có CTA rectification |
| 11 | Đặt **mã PIN journal 6 số** (bắt buộc) | BF-01 | Tab Journal được khóa |

**Khác biệt định vị:** bản thân đi trước — aha moment nói về **chính user**, không phải người khác.

---

## 1. Hành trình A — User chưa có giờ sinh chính xác

```mermaid
flowchart TB
    ON([Onboarding không giờ sinh]) --> JM[Journal mode]
    JM --> J[Ghi journal hằng ngày]
    JM --> RECT[Rectification từ Home]
    RECT --> OPT[Nhận nhiều phương án giờ sinh]
    OPT --> APP[Áp dụng phương án]
    APP --> LM([Life map mode mở khóa])
    APP -.đổi phương án miễn phí ≤2 ngày.-> APP
```

| # | User làm gì | Kết quả |
|:--|:--|:--|
| 1 | Ghi journal (mở bằng PIN) | Suy ngẫm trong khi chuẩn bị rectification |
| 2 | Bấm CTA Rectification | Lần đầu miễn phí |
| 3 | Nhập sự kiện đời sống + trả lời AI | AI trả nhiều phương án giờ sinh |
| 4 | Áp dụng 1 phương án | Mở Life map; journal cũ giữ nguyên |
| 5 | *(nếu muốn)* Đổi phương án khác | **Miễn phí trong 2 ngày** (ngày áp dụng đầu = ngày 0); sau đó phải rectify lại |

---

## 2. Hành trình B — User đã có giờ sinh chính xác

| # | User làm gì | Kết quả |
|:--|:--|:--|
| 1 | Hoàn thành onboarding có giờ sinh | Life map tính ngay |
| 2 | Xem aha moment Free (1 lần) | Luận giải sâu về mối quan tâm đã chọn |
| 3 | **Xem luận giải theo lĩnh vực** (sức khỏe, sự nghiệp...) | Full lĩnh vực; nội dung theo style |
| 4 | **Xem luận giải theo ngày/tuần/tháng/năm** | Chọn khung hoặc 1 ngày bất kỳ trên lịch |
| 5 | Ask The Priest (quota Free 1/ngày) | Gửi hỏi → nhận thư qua chuông |
| 6 | Ghi journal | Vòng lặp journal ↔ luận giải |

---

## 3. Hành trình C — Free → Pro (chuyển đổi)

```mermaid
flowchart LR
    F([Free]) --> HIT[Chạm value bị khóa:<br/>style sâu,<br/>quota Ask]
    HIT --> PW[Paywall so sánh gói]
    PW --> BUY[Mua Pro/Lifetime IAP]
    BUY --> PRO([Pro/Lifetime<br/>mở khóa tính năng])
    PRO -.hết hạn.-> F
```

| # | User làm gì | Kết quả |
|:--|:--|:--|
| 1 | Hết aha + hết quota Ask ngày, hoặc dùng hết 1 turn Synastry Free | Chạm giới hạn Free |
| 2 | Chạm value khóa (style sâu, quota, thêm người Synastry) | Mở paywall |
| 3 | Mua Pro (thường/Vệ đà **ngang giá**) hoặc Lifetime | Cấp entitlement ngay — pool Synastry 4 turn, cap 4 profile |
| 4 | Dùng Ask quota cao, luận giải style sâu, thêm người xem tương hợp | Giá trị Pro |
| 5 | Đổi tuỳ chọn luận giải (6 style × 3 độ dài) | Settings / B8a-B8b — apply ngay |
| 6 | Pro yearly renew / Lifetime tới mốc năm | Pool Synastry +4 (không trần); Pro monthly renew không cộng |
| 7 | *(nếu hết hạn)* Bị hạ Free | Giữ dữ liệu; khóa nội dung Synastry cũ + giới hạn profile về 1; mua lại → mở khóa ngay |

---

## 4. Một ngày / một tuần điển hình (giữ chân)

```mermaid
flowchart TB
    MORNING([Mở app]) --> HOME[Home — Summary / Transit news]
    HOME --> JOURNAL[Ghi journal - mở PIN]
    JOURNAL --> ASK[Ask The Priest]
    ASK --> REFLECT([Suy ngẫm - vòng lặp định vị])
```

| # | Touchpoint | User làm | Kết quả |
|:--|:--|:--|:--|
| 1 | Home | Mở app chủ động | Hero Summary/Transit news; chuông + entitlement snapshot |
| 2 | Journal | Mở bằng PIN → ghi entry | Gắn vào lịch (CALENDAR_DAY) |
| 3 | Ask / Letters | Gửi Ask → mở phong bì khi có thư | AI dùng memory 30 ngày |
| 4 | Synastry / Letters | *(tuỳ chọn, còn turn pool)* Xem tương hợp với người đã lưu → mở phong bì khi có thư | Tracking riêng, không đụng quota Ask |
| 5 | Lịch | Xem journal + sự kiện | Trục thời gian thống nhất |

> *Push cảnh báo (F09/BF-05) → Phase 2.*

---

## Change Log

| Date | Change | Requester | Approver | CR |
|---|---|---|---|---|
| 2026-08-03 | Thêm nhánh Synastry vào Hành trình C (Free→Pro) và mục "một ngày điển hình" | Phuongdt1 | Phuongdt1 | [CR-20260803-synastry-feature](../change-requests/CR-20260803-synastry-feature.md) |

