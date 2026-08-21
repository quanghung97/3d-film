---
type: user-story
name: subscription-wallet
status: draft
dependencies:
  - ../04-features/F08-subscription-wallet.md
---

> User story **độc lập** — đủ màn hình, sequence, API, AC (migrate từ US-SUBS-01-mua-va-chuyen-goi.md).

# User Story — US-SUBS-01: Mua & chuyển gói (Free→Pro, drop, restore)

**Version:** 1.1.0
**Author:** Phuongdt1
**Last Updated:** 2026-07-22
**Nguồn:** UC-SUBS-C-01/02, W-02/03, J-01/02 · [business rules](../15-usecase-rules.md) · [ERD §6.1](../../design/04-database-spec.md) · [permission matrix](../09-permission-matrix.md)

> Case ngách: tăng gói Free→Pro · drop hết hạn **giữ dữ liệu** · Lifetime quota cao hơn · verify receipt fail · restore purchase. **Style luận giải** tách sang [Settings](S-07-01) — UC-USER-C-06.

## 1. Mô tả chung

**Là** user đã đăng nhập, **tôi muốn** mua/nâng gói và được khôi phục khi cài lại máy, **để** dùng các tính năng Pro và giữ quyền lợi đã mua.

- Free → Pro (tháng/năm) hoặc Lifetime qua IAP (FR-13.4) — **một SKU Pro**, không chọn style lúc mua.
- Hết hạn → hạ Free **ngay**, **giữ dữ liệu**; cap **độ dài** về `brief` (FR-13.7).
- Lifetime: Ask 10/ngày. *(Profile slot & synastry quota → Phase 2, FR-08/09.)*
- Đổi style luận giải: **Settings** hoặc onboarding B8a — xem US tương ứng UC-USER-C-06.

## 2. Màn hình

| Màn | Vai trò |
|---|---|
| Paywall / So sánh gói | Free vs Pro vs Lifetime |
| Settings (S-07-01) | Trạng thái gói, restore purchase, đổi style (UC-USER-C-06) |

## 3. Mô tả màn hình chi tiết

| Control | Loại | Logic hiển thị / Ràng buộc |
|---|---|---|
| Bảng so sánh gói | Table | Free / Pro / Lifetime; Lifetime ghi quota cao hơn |
| Nút Mua | Button | Kích hoạt IAP; loading khi verify |
| Nút Restore purchase | Button | Khôi phục entitlement theo account |
| Banner trạng thái | Label | "Đang Pro tới dd/mm" / "Đã hạ Free" |

## 4. Sequence Diagram

```mermaid
sequenceDiagram
    actor U as User
    participant FE as Mobile App
    participant ST as IAP Store
    participant BE as Backend
    participant DB as DB

    U->>FE: Chọn gói, bấm Mua
    FE->>ST: Khởi tạo giao dịch IAP
    ST-->>FE: Receipt
    FE->>BE: POST /subscriptions/verify {receipt}
    BE->>ST: Verify receipt
    alt Verify OK
        BE->>DB: SUBSCRIPTION(active) + ENTITLEMENT theo tier
        BE-->>FE: 200 (đã cấp entitlement)
        FE-->>U: Mở khóa tính năng Pro ngay
    else Verify fail
        BE-->>FE: 402 PAY-001 (giữ Free)
    else Receipt lệch account
        BE-->>FE: 409 PAY-002 (chặn, log đối soát)
    end

    Note over BE,DB: Job SUBSCRIPTION_EXPIRED
    BE->>DB: status=expired → ENTITLEMENT Free, GIỮ profile/journal
```

## 5. Danh sách API liên quan

| API | Mô tả |
|---|---|
| `POST /subscriptions/verify` | Verify receipt, cấp/đổi entitlement |
| `POST /subscriptions/restore` | Restore purchase theo account |
| `GET /entitlement` | Trạng thái gói + quota hiện tại |
| `PATCH /users/me/preferences` | Đổi style luận giải (UC-USER-C-06 — không qua subscription) |

## 6. Acceptance Criteria

### 6.1 Rule-based

| Mã rule | API | Tên rule | Mô tả rule cụ thể | Lỗi thông báo/Xử lý nếu không thỏa |
|---|---|---|---|---|
| R-01 | `POST /subscriptions/verify` | Verify bắt buộc | Chỉ cấp entitlement sau khi verify receipt OK | PAY-001 — giữ Free, báo lỗi |
| R-02 | `POST /subscriptions/verify` | Chống gian lận | Receipt phải khớp account | PAY-002 — chặn, log đối soát |
| R-03 | `POST /subscriptions/verify` | Cấp entitlement đúng tier | Pro: Ask 3/slot 5/syn 2; Lifetime: Ask 10/slot 8/syn 6 | — |
| R-04 | (job) | Drop giữ dữ liệu | Hết hạn → Free ngay; cap length về `brief` nếu cần | JOB-001 — retry, không hạ nhầm |
| R-05 | `POST /subscriptions/restore` | Restore theo account | Khôi phục entitlement khi cài lại/đổi máy | PAY-001 nếu không có giao dịch hợp lệ |

### 6.2 Scenario-based

| ID | Given | When | Then |
|---|---|---|---|
| AC-S01 | User Free | Mua Pro tháng, verify OK | Lên Pro ngay, mở khóa 3 style Pro + quota cao hơn |
| AC-S02 | User Free | Mua Lifetime, verify OK | Entitlement Lifetime; quota Ask 10/ngày |
| AC-S03 | User mua | Verify receipt fail | Không đổi gói, vẫn Free, báo lỗi |
| AC-S04 | User Pro có 6 profile | Gói hết hạn | Hạ Free ngay; profile vẫn còn nhưng khóa theo thứ tự tạo mới nhất trước |
| AC-S05 | User Lifetime | Xem quota | Ask 10/ngày *(profile/synastry slot → Phase 2)* |
| AC-S06 | User cài lại app | Bấm Restore purchase | Entitlement khôi phục theo account |
| AC-S07 | User Pro, length `deep` | Gói hết hạn | Hạ Free; length fallback `brief`; style giữ nguyên |

### 6.3 UC traceability (sync từ usecase-rules v1.2.0 — MVP only, Phase 2 UC → docs-phase2)

| ID | Given | When | Then |
|---|---|---|---|
| UC-SUBS-C-01 | User đã đăng nhập; chọn kỳ hạn (tháng/năm). | Khởi tạo giao dịch IAP qua Apple/Google. Sau receipt, backend verify (UC-SUBS-J-01). | Verify OK: SUBSCRIPTION active + ENTITLEMENT Pro (Ask 3/ngày, 5 profile slot, 2 synastry/tháng). Mở khóa 3 style Pro. |
| UC-SUBS-C-02 | User đã đăng nhập. | IAP one-time Lifetime; verify (UC-SUBS-J-01). | SUBSCRIPTION active, expire_at=null; ENTITLEMENT Lifetime (Ask 10/ngày, 8 slot, 6 syn/tháng). |
| UC-SUBS-J-01 | Receipt từ Apple/Google. | Verify product_id, expire_at, chống replay. | Upsert SUBSCRIPTION + ENTITLEMENT; event SUBSCRIPTION_ACTIVE. |
| UC-SUBS-J-02 | Account có subscription trên server. | Sync entitlement snapshot. | Idempotent — không tạo subscription trùng. |
| UC-SUBS-W-02 | SUBSCRIPTION active, expire_at đã qua. | Job hết hạn. | status=expired; hạ Free ngay; giữ dữ liệu; cap style nếu cần. |
| UC-SUBS-W-03 | User đang Pro. | Mua Lifetime. | Chuyển Lifetime, nâng quota, giữ dữ liệu. |

> UC-SUBS-W-01 *(deprecated)* → thay bằng **UC-USER-C-06** (Settings / PATCH preferences).
