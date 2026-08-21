---
type: feature
name: subscription
status: draft
priority: P0
wave: 1
prd_refs:
  - FR-13
dependencies:
  - ../03-user-stories/08-subscription-wallet.md
  - ../09-permission-matrix.md
user_stories:
  - ../03-user-stories/08-subscription-wallet.md
---

# F08 — Subscription

## Overview

Mua/nâng gói qua IAP (Pro/Lifetime — **không** chọn style lúc mua, **không free trial**). **Style luận giải** do user chọn tại onboarding/Settings (F02 REQ-ONBD-004). Hết hạn → hạ Free **giữ dữ liệu** + cap style.

**MVP monetization:** hard limits only — vượt quota Ask/re-rect → 🔒 paywall Pro/Lifetime hoặc đợi reset. out of MVP scope — out of MVP scope.

**Pricing CHỐT:** Pro $4.99/tháng · Pro $49.99/năm · Lifetime $299.99 — xem [09-permission-matrix.md](../09-permission-matrix.md) §5.

## Priority

| Thuộc tính | Giá trị |
|:--|:--|
| **Priority** | `P0` |
| **Wave** | 1 (PRD §12) |
| **PRD** | FR-13 |
| **Phạm vi** | MVP §4.1 |

Monetization + restore — NFR-02.2, chuyển đổi Free→Pro.

**Roll-up UC trong feature:** Must 6 · Should 1 · Could 1.

## Requirements

### REQ-SUBS-001 — Mua gói · **Must**

#### Scenario: purchase-pro
GIVEN user chọn Pro (tháng/năm) hoặc Lifetime
WHEN POST /subscriptions/verify {receipt}
THEN cấp ENTITLEMENT; verify fail → PAY-001

#### Scenario: change-style-same-price
*(Deprecated 2026-07-22 — chuyển sang F02 REQ-ONBD-004 / PATCH `/users/me/preferences`.)*

### REQ-SUBS-002 — Hết hạn & restore · **Must**

#### Scenario: subscription-expired-cap-style
GIVEN subscription hết hạn
WHEN job SUBSCRIPTION_EXPIRED
THEN hạ Free ngay; nếu `preferred_interpretation_length` là `balanced`/`deep` → fallback `brief`
AND **giữ** profile/journal
AND toast N-PAY-03

#### Scenario: restore-purchase
GIVEN cài lại app
WHEN POST /subscriptions/restore
THEN khôi phục entitlement theo account (PRIN-008)

## Requirements (sync từ usecase-rules v1.2.0 — 2026-07-22)

### REQ-SUBS-01 — Mua Pro (tháng/năm) · `CRUD` · **Must** · ref UC-SUBS-C-01

#### Scenario: subs-c-01 (UC-SUBS-C-01)
GIVEN User đã đăng nhập; chọn kỳ hạn (tháng/năm) — **một SKU Pro**, không chọn style.
WHEN Khởi tạo giao dịch IAP qua Apple/Google. Sau khi store trả receipt, backend verify (UC-SUBS-J-01).
THEN Verify thành công: tạo SUBSCRIPTION status=active, cấp ENTITLEMENT tương ứng (Ask 3/ngày, re-rect 1/tháng). Chuyển tier ngay (SUBSCRIPTION state Free → ProRegular/ProVedic).
AND Giữ entitlement theo tài khoản để phục hồi khi cài lại/đổi máy (NFR-02.2).

### REQ-SUBS-02 — Mua Lifetime · `CRUD` · **Must** · ref UC-SUBS-C-02

#### Scenario: subs-c-02 (UC-SUBS-C-02)
GIVEN User đã đăng nhập; chọn SKU Lifetime (one-time $299.99).
WHEN Khởi tạo IAP one-time purchase; sau receipt, backend verify (UC-SUBS-J-01).
THEN Verify OK: tạo SUBSCRIPTION status=active với expire_at=null (trọn đời); cấp ENTITLEMENT Lifetime (**Ask 10/ngày, re-rect 3/tháng, 8 profile slot, 6 synastry/tháng**).
AND Nếu user đang Pro → chuyển thẳng sang Lifetime (giữ dữ liệu, nâng quota).

### REQ-SUBS-01 — Verify receipt IAP · `Job` · **Must** · ref UC-SUBS-J-01

#### Scenario: subs-j-01 (UC-SUBS-J-01)
GIVEN Receipt từ Apple App Store hoặc Google Play.
WHEN Gọi API verify store; kiểm tra product_id, expire_at (null = Lifetime), không replay receipt sang account khác.
THEN Thành công: upsert SUBSCRIPTION, cập nhật ENTITLEMENT (Ask quota, re-rect quota, slot, synastry), phát event SUBSCRIPTION_ACTIVE.
AND Thất bại: không đổi tier; log đối soát.

### REQ-SUBS-02 — Khôi phục entitlement · `Job` · **Must** · ref UC-SUBS-J-02

#### Scenario: subs-j-02 (UC-SUBS-J-02)
GIVEN Account có SUBSCRIPTION active hoặc Lifetime trên server.
WHEN Trả về entitlement snapshot cho client: plan, style, quota, aha_consumed.
THEN **Không** tạo subscription mới nếu đã có — idempotent sync.

### REQ-SUBS-01 — Đổi style luận giải · `Workflow` · **Should** · ref UC-USER-C-06

> *(Thay UC-SUBS-W-01.)* Xem F02 REQ-ONBD-004 — Settings / PATCH preferences.

### REQ-SUBS-02 — Drop gói khi hết hạn · `Workflow` · **Must** · ref UC-SUBS-W-02

#### Scenario: subs-w-02 (UC-SUBS-W-02)
GIVEN SUBSCRIPTION ở trạng thái active với expire_at đã qua (không áp dụng cho Lifetime — expire_at null).
WHEN Cập nhật SUBSCRIPTION.status=expired; hạ USER về ENTITLEMENT Free NGAY LẬP TỨC (SUBSCRIPTION state Pro* → Free).
THEN GIỮ toàn bộ dữ liệu: PROFILE đã tạo, JOURNAL_ENTRY; chỉ khóa truy cập tính năng Pro-only.
AND **Khóa profile vượt hạn theo thứ tự tạo MỚI NHẤT trước:** Free có 0 slot phụ, nên khi drop hệ thống khóa các PROFILE theo created_at giảm dần (hồ sơ tạo gần nhất bị khóa trước) cho tới khi số profile còn mở nằm trong hạn. Nếu nâng cấp lại, mở khóa theo thứ tự ngược lại.

### REQ-SUBS-03 — Nâng Lifetime từ Pro · `Workflow` · **Could** · ref UC-SUBS-W-03

#### Scenario: subs-w-03 (UC-SUBS-W-03)
GIVEN user đã đăng nhập hợp lệ
WHEN IAP Lifetime product → verify → SUBSCRIPTION Lifetime; nâng quota Ask/re-rect/slot/synastry; **giữ** profile/journal.
THEN IAP Lifetime product → verify → SUBSCRIPTION Lifetime; nâng quota; **giữ** profile/journal.

### REQ-SUBS-03 — Restore purchase · `Workflow` · **Must** · ref UC-USER-W-03

#### Scenario: user-w-03 (UC-USER-W-03)
GIVEN User đã đăng nhập.
WHEN App gọi store restore API → nhận receipt(s) → backend verify từng receipt (UC-SUBS-J-01).
THEN Receipt hợp lệ: cập nhật SUBSCRIPTION + ENTITLEMENT theo gói cao nhất còn hiệu lực.
AND Receipt không khớp account → PAY-002, không cấp entitlement.
AND lỗi PAY-001 — verify fail

