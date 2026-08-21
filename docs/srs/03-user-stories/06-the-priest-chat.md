---
type: user-story
name: the-priest-ask
status: draft
dependencies:
  - ../04-features/F06-the-priest-chat.md
---

> User story **độc lập** — Ask async + Letters (phong bì). ID UC giữ `UC-CHAT-*` để trace.

# User Story — US-CHAT-01: Ask The Priest (quota, subscription, thư phong bì)

**Version:** 1.1.0
**Author:** Phuongdt1
**Last Updated:** 2026-07-22
**Nguồn:** [usecase-from-object CSV](../../biz-flow/05-usecase-inventory.csv) · [business rules](../15-usecase-rules.md) · [ERD](../../design/04-database-spec.md) · [state diagram §4](../../biz-flow/07-state-machines.md#4-chat_turn--ask--thư-phong-bì)

## 1. Mô tả chung

**Là** user đã đăng nhập, **tôi muốn** viết **thư tâm sự** (Ask, ≤500 ký tự) gửi The Priest và nhận luận giải khi sẵn sàng, **để** được hướng dẫn mà không phải ngồi chờ như chat realtime.

Vì latency AI cao, sản phẩm **không định vị chat realtime**:

1. **Tab Ask (S-03-01):** soạn thư tâm sự → nhận *đã gửi* ngay; turn `pending`.
2. **Chuông header:** badge = số thư **đã hoàn thành nhưng chưa mở** (sealed) — kèm Push/In-app **N-ASK-05/06**.
3. **Letters (S-03-02):** khung dạng hộp thư theo ngày; mỗi trả lời **ẩn trong phong bì thư cổ** — bấm mở mới đọc.

Một thư Ask hợp lệ + một trả lời = **1 lượt** (FR-06.2). Quota: Free 1 / Pro 3 / Lifetime 10, reset 00:00 local. Hết quota → **subscription**. Lỗi AI → **hoàn tự động**.

## 2. Màn hình

| Màn | Vai trò |
|---|---|
| S-03-01 Ask | Form soạn thư tâm sự + list đang chờ |
| S-03-02 Letters | Inbox phong bì (từ chuông header) |
| S-06-01 Paywall gói (S-06-01) | Hết quota / hết subscription |

## 3. Mô tả control

| Control | Loại | Logic |
|---|---|---|
| TextArea thư tâm sự | TextArea đa dòng | ≤**500** ký tự; placeholder thư tâm sự; Gửi disable khi rỗng/>500 |
| Nút Ask / Gửi | Button | `POST /ask/turns` → 202; không block chờ AI |
| Badge quota | Label | Còn N lượt hôm nay |
| Icon chuông + badge | Header global | Badge = sealed answers; → S-03-02 |
| List Đang chờ | List | `pending` trên S-03-01 |
| Phong bì sealed | Card | Ẩn `answer`; tap → open |
| Phong bì opened | Content | Hiện answer + Report |
| CTA subscription | Button | Quota = 0, còn balance |

## 4. Sequence Diagram

```mermaid
sequenceDiagram
    actor U as User
    participant FE as Mobile App
    participant BE as Backend
    participant AI as The Priest (LLM)
    participant DB as DB

    U->>FE: Ask — soạn thư tâm sự (≤500) + Gửi (S-03-01)
    FE->>BE: POST /ask/turns {question}
    BE->>BE: Validate cấu trúc
    alt Sai cấu trúc
        BE-->>FE: 422 VAL-001 (không trừ)
    else Hợp lệ
        alt Còn quota
            BE->>DB: −quota, ASK_TURN(pending, free_quota)
        else Hết quota, còn quota
            BE->>DB:         else Hết cả hai
            BE-->>FE: 402 QUOTA-001 → paywall
        end
        BE-->>FE: 202 {turn_id, status:pending}
        FE-->>U: Toast đã gửi · hiện Đang chờ
        BE->>AI: Async + memory 30 ngày
        alt AI OK
            AI-->>BE: answer
            BE->>DB: status=answered, envelope_opened_at=null
            BE->>BE: UC-NOTI-J-01 → N-ASK-05 Push + N-ASK-06 In-app
            BE-->>FE: badge chuông +1 (sealed)
            Note over FE,U: Push / banner báo thư mới; tap → S-03-02
            U->>FE: Bấm chuông hoặc deep link push → S-03-02
            U->>FE: Mở phong bì
            FE->>BE: POST /ask/turns/{id}/open
            BE->>DB: envelope_opened_at=now
            BE-->>FE: {answer}; badge −1
            FE-->>U: Hiện nội dung thư
        else AI lỗi
            BE->>DB: failed → refund → refunded
            BE-->>FE: toast đã hoàn; gỡ Đang chờ
        end
    end
```

## 5. API

| API | Mô tả |
|---|---|
| `POST /ask/turns` | Gửi Ask — trừ quota/subscription — **202** pending (alias path `/ask/turns` chấp nhận) |
| `GET /ask/turns?status=pending` | List đang chờ (S-03-01) |
| `GET /ask/inbox?days=30` | Letters sealed/opened, group theo ngày |
| `POST /ask/turns/{id}/open` | Mở phong bì — set `envelope_opened_at`; trả `answer` |
| `GET /ask/badge` | `{ sealed_count }` cho chuông header |
| `POST /ask/turns/{id}/report` | Report câu trả lời |
| `GET /wallet` | entitlement snapshot |

## 6. Acceptance Criteria

### 6.1 Rule-based

| Mã | API | Rule | Lỗi / xử lý |
|---|---|---|---|
| R-01 | `POST /ask/turns` | ≤500 ký tự | VAL-001 |
| R-02 | `POST /ask/turns` | Sai cấu trúc → không trừ | VAL-001 |
| R-03 | `POST /ask/turns` | Còn quota → trừ ngày | — |
| R-04 | `POST /ask/turns` | Hết quota → subscription | QUOTA-001 → paywall |
| R-05 | async W-01 | Lỗi AI → hoàn ≤24h, idempotent | AI-001 + N-ASK-03 |
| R-06 | `POST .../open` | Chỉ turn `answered`; mở 1 lần | RES-002 nếu đã mở |
| R-07 | badge | Chỉ đếm answered + sealed | — |
| R-08 | inbox | Cửa sổ 30 ngày | — |
| R-09 | UX | Không stream trả lời trên S-03-01 | Product: Ask ≠ chat realtime |
| R-10 | N-ASK-05/06 | Answered sealed → Push + In-app + badge | Deep link S-03-02; không lộ answer |

### 6.2 Scenario-based

| ID | Given | When | Then |
|---|---|---|---|
| AC-S01 | Free còn 1 lượt | Ask hợp lệ | 202 pending; quota 0; Đang chờ |
| AC-S02 | AI trả lời xong | User ở Home / background | **N-ASK-05** Push (nếu có quyền) + **N-ASK-06** In-app; badge chuông +1; **không** auto-mở thư |
| AC-S02b | User tap N-ASK-05 | — | Mở S-03-02, thư vẫn sealed |
| AC-S03 | Có 2 sealed | Mở 1 phong bì | Hiện answer; badge −1 |
| AC-S04 | Sai cấu trúc | Gửi | Từ chối, không trừ |
| AC-S05 | AI lỗi sau trừ | Job hoàn | refunded; toast; không tạo sealed |
| AC-S06 | Hết quota + hết subscription | Ask | Paywall, không tạo turn |
| AC-S07 | Qua 00:00 local | Mở Ask | Quota reset |

### 6.3 UC traceability (UC-CHAT-* — hành vi Ask/Letters)

| ID | Ghi chú UX |
|---|---|
| UC-CHAT-C-01 | Gửi Ask → pending (async) |
| UC-CHAT-C-02 | Đọc 1 thư đã mở / mở phong bì — không trừ quota |
| UC-CHAT-W-01 | AI trả lời nền → answered + sealed |
| UC-CHAT-W-02 / W-03 | Failed → hoàn |
| UC-CHAT-S-01 | Inbox 30 ngày (Letters) |
| UC-CHAT-V-01 / V-02 | Memory / subscription |
| UC-CHAT-J-01 / J-02 | Reset quota / memory |
| UC-SAFE-* | Crisis + rate-limit trên Ask |
