---
type: screen
name: S-06-01-paywall
status: draft
dependencies:
  - ../../04-features/F08-subscription-wallet.md
  - ../../04-features/F06-the-priest-chat.md
  - ../../09-permission-matrix.md
---

# S-06-01 — Paywall (gói Pro/Lifetime)

## Purpose

Màn so sánh gói, mua Pro/Lifetime, restore purchase — dùng chung nhiều flow khi user chạm **hard stop** (hết quota Ask hoặc re-rect).

## Route / Screen ID

- Screen ID: `S-06-01`
- Modal / full screen

## Controls

| Control | Mô tả |
|---|---|
| Bảng so sánh | Free / Pro / Lifetime — entitlement theo [09-permission-matrix.md](../../09-permission-matrix.md) |
| Pro Monthly | $4.99 — IAP auto-renew |
| Pro Yearly | $49.99 — IAP auto-renew |
| Lifetime | $299.99 — one-time IAP |
| Restore purchase | Khôi phục entitlement |

*(Style luận giải chọn tại onboarding B8a / **S-07-01 Settings** — không trên paywall.)*

**Không có:** tab ví, bundle pay-per-use, số dư header.

## Behaviors

- IAP verify fail → PAY-001
- Hết quota Ask → CTA nâng Pro/Lifetime hoặc copy "đợi reset 00:00" — **không** bán lượt lẻ
- Hết quota re-rect → CTA nâng Pro/Lifetime hoặc "đợi reset tháng"
- Không free trial
