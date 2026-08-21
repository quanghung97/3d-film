---
type: product-overview
name: product-overview
status: draft
---

> Product overview / actors **độc lập** (migrate từ `Analysis/ba-product-overview-gen.md`).

# Tổng quan sản phẩm: Lifelight MVP

**Version:** 1.0.0
**Author:** Phuongdt1
**Last Updated:** 2026-07-02
**Description:** Mô hình bối cảnh (System Context) của Lifelight — actor, ứng dụng, hệ thống tích hợp và mô hình giao tiếp. Suy ra từ [01-overview.md](../srs/01-overview.md) (Mục 2, 4, 8; FR-01/13/14) và [04-database-spec.md](../design/04-database-spec.md).

> **Nguồn:** PRD v2.0. Lifelight MVP là app mobile iOS + Android (FR-08 mobile req). Không có back-office/web portal trong phạm vi MVP; các vai trò vận hành (chuyên gia Jyotish duyệt nội dung, admin) là **actor gián tiếp** tác động qua nội dung/cấu hình, không phải app riêng trong MVP.

> **Phase 2 (2026-07-22, cập nhật 2026-08-03):** FR-08/10/11 deferred (Gia đình multi-profile đầy đủ, Cảnh báo F09, Lifestyle) — xem [docs-phase2/00-readme.md](../docs-phase2/00-readme.md). **FR-09 Synastry (bản rút gọn, F11)** đã chuyển vào **MVP Wave 2** — xem [CR-20260803](../change-requests/CR-20260803-synastry-feature.md).

## 1. Đối tượng sử dụng & Ứng dụng tương tác

| Đối tượng (User/Actor) | Ứng dụng (Interface/App) | Mục đích chính |
|-------------------------|--------------------------|----------------|
| **User chưa đăng nhập** | Mobile App (iOS/Android) | Chỉ đăng ký / đăng nhập — không có chức năng nào khác |
| **User mới (đã đăng nhập)** | Mobile App (iOS/Android) | Onboarding, nhập dữ liệu sinh, chọn mối quan tâm ưu tiên (danh sách từ khơi gợi) (FR-01/02) |
| **User Journal mode** | Mobile App | Ghi journal + chạy rectification khi chưa xác minh giờ sinh (FR-05) |
| **User Life map mode (Free)** | Mobile App | Xem luận giải theo lĩnh vực & ngày/tuần/tháng/năm, aha moment 1 lần, Ask quota Free (FR-05b/06/13) |
| **User Pro** | Mobile App | Life map + Ask quota cao hơn; mở 3 style Pro; Synastry pool 4 turn + 4 profile (FR-05b/06/09/13) |
| **User Lifetime** | Mobile App | Như Pro, mua trọn đời, quota cao hơn ở Ask/re-rect; **Synastry ngang Pro** (FR-13.4, FR-09) |
| **The Priest (AI guide)** | Dịch vụ nội bộ (LLM) | Trả lời **Ask** (async) + luận giải theo **`preferred_interpretation_style`** (FR-06/07) |
| **Chuyên gia Jyotish** | (Ngoài app — duyệt nội dung) | Duyệt nội dung lifestyle *(Phase 2, FR-11.6)* — actor gián tiếp |
| **Hệ thống (Scheduler/Job)** | Dịch vụ nội bộ | Reset quota 00:00 local; *(sinh cảnh báo transit → Phase 2, FR-10)* (FR-06.9) |

> **Tuỳ chọn luận giải:** 6 style + 3 độ dài — onboarding B8a/B8b + Settings — xem [permission matrix](../srs/09-permission-matrix.md) §3.

## 2. Hệ thống tích hợp (External Systems)

| Nhóm hệ thống | Tên hệ thống cụ thể | Mục đích tích hợp |
|---------------|---------------------|-------------------|
| **In-App Purchase** | Apple App Store, Google Play Billing | Mua subscription, lifetime, bundle (out of MVP); giữ entitlement theo tài khoản (FR-13, mobile req) |
| **LLM Provider** | (Chưa chốt — ngoài phạm vi PRD) | Engine cho The Priest: Ask/Letters, luận giải đa bề mặt (FR-06/07; PRD §4.3) |
| **Astrology Engine** | Ephemeris / Vedic calc (đã tồn tại ngoài PRD) | Tính life map, rectification, transit (Giả định §11); *cảnh báo transit → Phase 2* |
| **Push Notification** | APNs (Apple), FCM (Google) | **N-ASK-05** thư Ask sẵn sàng, **N-SYNA-05** thư tương hợp sẵn sàng (MVP); thông báo hệ thống; *push cảnh báo vận hạn (FR-10) → Phase 2* |
| **Location / Timezone** | Dịch vụ autocomplete thành phố + timezone | Nhập nơi sinh, suy timezone tự động (FR-02.1/2) |
| **Content Source** | Nguồn nội dung lifestyle *(Phase 2)* | Nội dung yoga/lifestyle để AI dùng (FR-11.6) |

## 3. Mô hình giao tiếp hệ thống

- **Người dùng:** dùng Mobile App (iOS/Android). Luồng: onboarding → Journal mode hoặc Life map mode → journal, Ask/Letters, Synastry/Letters (tuỳ chọn), monetization. Không có chế độ offline (PRD §4.3). *Cảnh báo (F09) → Phase 2.*
- **Ứng dụng:** một **Mobile App dùng chung** cho mọi tier; khác biệt tier ẩn bên trong qua **Entitlement** (RBAC theo gói), không tách app.
- **Hệ thống Backend:** trung tâm xử lý — auth/account, dữ liệu sinh + journal (mã hóa), quota/entitlement, ví subscription + transaction, điều phối gọi Astrology Engine và LLM, ghi memory context 30 ngày cho The Priest.
- **Tích hợp:** Backend gọi Astrology Engine (life map/rectification/transit), LLM (The Priest), Push (APNs/FCM), verify receipt IAP (Apple/Google), lookup city/timezone.

## 4. Sơ đồ bối cảnh sản phẩm (System Context)

```mermaid
graph TB
    subgraph Users
        U0[User chưa đăng nhập]
        U1[User Journal mode]
        U2[User Life map - Free]
        U3[User Pro / Lifetime]
    end

    subgraph Apps
        A1[Mobile App iOS/Android]
    end

    subgraph Core_System
        BE[Backend API]
        DB[(Encrypted DB<br/>birth data, journal)]
        MEM[AI Memory Context<br/>30 ngày]
        JOB[Scheduler / Jobs<br/>transit, quota reset]
    end

    subgraph External_Systems
        subgraph IAP
            P1[Apple App Store]
            P2[Google Play Billing]
        end
        subgraph AI_Astro
            L1[LLM Provider - The Priest]
            E1[Astrology / Ephemeris Engine]
        end
        subgraph Messaging
            N1[APNs]
            N2[FCM]
        end
        subgraph Utility
            G1[City / Timezone lookup]
            C1[Lifestyle content - expert approved]
        end
    end

    U0 --> A1
    U1 --> A1
    U2 --> A1
    U3 --> A1
    A1 --> BE
    BE --> DB
    BE --> MEM
    JOB --> BE
    BE --> IAP
    BE --> L1
    BE --> E1
    BE --> Messaging
    BE --> G1
    C1 --> BE
    MEM --> L1
```

---

## Change Log

| Date | Change | Requester | Approver | CR |
|---|---|---|---|---|
| 2026-08-03 | Bỏ Synastry khỏi liệt kê Phase 2; thêm ghi chú Synastry pool/profile cho User Pro/Lifetime; thêm N-SYNA-05 vào Push Notification | Phuongdt1 | Phuongdt1 | [CR-20260803-synastry-feature](../change-requests/CR-20260803-synastry-feature.md) |

