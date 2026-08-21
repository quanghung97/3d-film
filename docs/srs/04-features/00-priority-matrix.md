# Feature Priority Matrix — Lifelight MVP

**Nguồn:** [01-overview.md](../01-overview.md) §4.1, §12 · [05-usecase-inventory.csv](../../biz-flow/05-usecase-inventory.csv) (**62 UC MVP**).

> **Phase 2** (Cảnh báo, Gia đình, Lifestyle): [docs-phase2/00-readme.md](../../docs-phase2/00-readme.md) — **20 UC**, không nằm bảng dưới.

---

## 1. Feature × Wave × PRD (MVP)

| Feature | Tên | User Story | Priority | Wave | PRD FR |
|:--|:--|:--|:--|:--:|:--|
| [F01](F01-auth.md) | Auth | [01-auth](../03-user-stories/01-auth.md) | **P0** | 1 | FR-01 |
| [F02](F02-onboarding-birth-data.md) | Onboarding | [02-onboarding](../03-user-stories/02-onboarding-birth-data.md) | **P0** | 1 | FR-01, FR-02, FR-05 |
| [F04](F04-journal.md) | Journal & PIN | [04-journal](../03-user-stories/04-journal-pin.md) | **P0** | 1 | FR-04 |
| [F03](F03-rectification.md) | Rectification | [03-rectification](../03-user-stories/03-rectification.md) | **P0** | 1 | FR-03 |
| [F06](F06-the-priest-chat.md) | Ask | [06-chat](../03-user-stories/06-the-priest-chat.md) | **P0** | 1 | FR-06, FR-07 |
| [F08](F08-subscription-wallet.md) | Subscription & Wallet | [08-subscription](../03-user-stories/08-subscription-wallet.md) | **P0** | 1 | FR-13 |
| [F05](F05-life-map-interpretation.md) | Life map | [05-life-map](../03-user-stories/05-life-map-interpretation.md) | **P0** | 2 | FR-05b |
| [F10](F10-home-layout-transit-news.md) | Home, Transit news & Sự nghiệp-Tài chính | [10-home](../03-user-stories/10-home-transit-news.md) | **P0** | 2 | FR-05b, FR-05c, FR-12, FR-14 |
| [F11](F11-synastry.md) | Synastry (bản rút gọn) | [11-synastry](../03-user-stories/11-synastry.md) | **P0** | 2 | FR-09 |

---

## 2. Thứ tự triển khai

```mermaid
flowchart LR
    subgraph W1[Wave 1 P0]
        F01 F02 F04 F03 F06 F08
    end
    subgraph W2[Wave 2 P0]
        F05 F10 F11
    end
    subgraph P2[Phase 2 — deferred]
        P2A[F09 Cảnh báo]
        P2B[F07 Gia đình - multi-profile đầy đủ]
        P2C[F11 Lifestyle - docs-phase2]
    end
    W1 --> W2
    W2 -.-> P2
```

---

## 3. Roll-up UC MVP (70)

| Feature | Must | Should | Could |
|:--|:-:|:-:|:-:|
| F01 | 4 | 0 | 0 |
| F02 | 6 | 0 | 0 |
| F03 | 5 | 2 | 0 |
| F04 | 9 | 2 | 0 |
| F05 | 3 | 2 | 0 |
| F06 | 11 | 1 | 0 |
| F08 | 9 | 1 | 2 |
| F10 | 3 | 2 | 0 |
| F11 | 8 | 0 | 0 |

**Phase 2:** 15 UC (ALERT×7, PROFILE multi-profile đầy đủ×6, LIFESTYLE-C/V×2) — xem [docs-phase2](../../docs-phase2/00-readme.md). FR-10 (F09) deferred 2026-07-22. Synastry (5 UC cũ) đã chuyển vào MVP F11 (2026-08-03).

---

## Change Log

| Date | Change | Requester | Approver | CR |
|---|---|---|---|---|
| 2026-08-03 | Thêm F11 Synastry (bản rút gọn, P0 Wave 2, 8 Must UC) vào MVP; cập nhật roll-up 62→70 UC, Phase 2 20→15 UC | Phuongdt1 | Phuongdt1 | [CR-20260803-synastry-feature](../../change-requests/CR-20260803-synastry-feature.md) |
