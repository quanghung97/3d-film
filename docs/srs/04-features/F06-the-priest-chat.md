---
type: feature
name: the-priest-chat
status: draft
priority: P0
wave: 1
prd_refs:
  - FR-06
  - FR-07
dependencies:
  - ../03-user-stories/06-the-priest-chat.md
user_stories:
  - ../03-user-stories/06-the-priest-chat.md
---

# F06 — The Priest — Ask (async) + Letters

## Overview

**Ask** The Priest — soạn **thư tâm sự** (≤**500** ký tự), không định vị **chat realtime** (latency AI cao). User gửi trên tab **Ask**; khi AI xong → **chuông** + **N-ASK-05/06**; mở **Letters** — trả lời **ẩn trong phong bì thư cổ** đến khi user mở.

1 thư hợp lệ + 1 trả lời = 1 lượt. Quota/ngày: Free 1 · Pro 3 · Lifetime 10 (reset 00:00 local). Hết quota → subscription. Memory RAG **30 ngày**.

**Màn:** [S-03-01 Ask](../07-screen/screens/S-03-01-chat-priest.md) · [S-03-02 Letters](../07-screen/screens/S-03-02-letters-inbox.md).


## Priority

| Thuộc tính | Giá trị |
|:--|:--|
| **Priority** | `P0` |
| **Wave** | 1 (PRD §12) |
| **PRD** | FR-06, FR-07 |
| **Phạm vi** | MVP §4.1 |

Ask + Letters (phong bì) — engagement hàng ngày §5 hành trình 4; **không** phải chat realtime.

**Roll-up UC trong feature:** Must 12 · Should 1 · Could 0 (Should/Could có thể defer sau wave feature).

## Requirements

### REQ-ASK-001 — Validate & gửi Ask · **Must**

#### Scenario: invalid-structure
GIVEN câu hỏi sai cấu trúc
WHEN POST /ask/turns
THEN 422 VAL-001 — **không trừ lượt**
AND message "Vui lòng hỏi nghiêm túc, đúng cấu trúc"

#### Scenario: valid-ask-async
GIVEN thư tâm sự ≤**500** ký tự, đúng cấu trúc
WHEN gửi và còn quota
THEN trừ quota, tạo ASK_TURN pending, **202 Accepted**
AND **không** chờ AI trên UI — user thấy "Đang chờ"
AND Ask tiếp theo cũng tính 1 lượt riêng

### REQ-ASK-001b — Letters & phong bì · **Must**

#### Scenario: sealed-on-answer
GIVEN turn pending
WHEN AI trả lời thành công
THEN status=answered, `envelope_opened_at=null`
AND badge chuông +1 (sealed_count)
AND gửi **N-ASK-05** (Push) + **N-ASK-06** (In-app) qua UC-NOTI-J-01
AND deep link Push → S-03-02 (không auto-open envelope)

#### Scenario: open-envelope
GIVEN turn answered sealed
WHEN POST /ask/turns/{id}/open
THEN set envelope_opened_at; trả answer; badge −1
AND **không** trừ thêm quota

### REQ-ASK-002 — Quota & subscription · **Must**

#### Scenario: quota-exhausted-out of MVP scope
GIVEN quota ngày = 0 và còn quota
WHEN gửi câu hỏi hợp lệ
THEN 
#### Scenario: no-quota-no-out of MVP scope
GIVEN hết quota và hết subscription
WHEN gửi
THEN QUOTA-001 → paywall modal (hiện giá/lượt)

### REQ-ASK-003 — Hoàn khi lỗi · **Must**

#### Scenario: ai-failure-refund
GIVEN đã trừ quota/subscription
WHEN AI/server lỗi
THEN hoàn tự động trong 24h, idempotent
AND toast N-ASK-03

### REQ-ASK-004 — An toàn · **Must**

#### Scenario: crisis-topic
GIVEN câu hỏi tự tử/bạo lực/y tế cấp cứu
WHEN xử lý
THEN trả lời chung + khuyên tìm chuyên gia — không luận giải chiêm tinh

#### Scenario: report-answer
GIVEN câu trả lời AI
WHEN POST /ask/turns/{id}/report
THEN ghi nhận phản hồi

## Requirements (sync từ usecase-rules v1.2.0 — 2026-07-22)

### REQ-ASK-01 — Gửi câu hỏi cho The Priest · `CRUD` · **Must** · ref UC-CHAT-C-01

#### Scenario: ask-c-01 (UC-CHAT-C-01)
GIVEN User đang ở phiên đăng nhập hợp lệ.
WHEN Backend validate độ dài và cấu trúc câu hỏi trước khi trừ lượt. Câu sai cấu trúc bị từ chối và KHÔNG trừ lượt (PRD FR-06.4).
THEN Nếu còn quota ngày: giảm quota (Free 1, Pro 3, Lifetime 10 theo ENTITLEMENT trong ERD) và tạo ASK_TURN với billed_by=free_quota, status=pending.
AND Nếu hết quota nhưng còn quota: ghi 1 AND Phát event QUESTION_SUBMITTED để The Priest xử lý (UC-CHAT-W-01).

### REQ-ASK-02 — Xem lại 1 lượt Ask · `CRUD` · **Should** · ref UC-CHAT-C-02

#### Scenario: ask-c-02 (UC-CHAT-C-02)
GIVEN user đã đăng nhập hợp lệ
WHEN READ ASK_TURN Answered — không trừ quota.
THEN READ ASK_TURN Answered — không trừ quota.

### REQ-ASK-01 — Reset quota Ask hằng ngày · `Job` · **Must** · ref UC-CHAT-J-01

#### Scenario: ask-j-01 (UC-CHAT-J-01)
GIVEN user đã đăng nhập hợp lệ
WHEN Reset `ask_quota_used_today=0`; quota limit theo plan: Free 1, Pro 3, Lifetime 10.
THEN Badge in-app N-ASK-04 (tùy chọn).

### REQ-ASK-02 — Nạp memory context 30 ngày · `Job` · **Must** · ref UC-CHAT-J-02

#### Scenario: ask-j-02 (UC-CHAT-J-02)
GIVEN user đã đăng nhập hợp lệ
WHEN Tổng hợp: Ask history + life events + journal (nếu UC-JOUR-V-01 opt-in).
THEN Lưu AI_MEMORY_CONTEXT snapshot; TTL 30 ngày.

### REQ-ASK-01 — Xem lịch sử Ask / Letters 30 ngày · `Search` · **Must** · ref UC-CHAT-S-01

#### Scenario: ask-s-01 (UC-CHAT-S-01)
GIVEN user đã đăng nhập hợp lệ
WHEN GET turns trong 30 ngày rolling; group theo ngày (header ngày).
THEN Turns cũ hơn 30 ngày **không trả** (hard window).

### REQ-ASK-01 — Trả lời theo ngữ cảnh account · `ValueAdd` · **Must** · ref UC-CHAT-V-01

#### Scenario: ask-v-01 (UC-CHAT-V-01)
GIVEN user đã đăng nhập hợp lệ
WHEN Prompt include memory 30 ngày; tự suy câu hỏi về **bản thân** vs hồ sơ phụ nếu user chỉ định.
THEN Không leak journal nếu chưa opt-in.

### REQ-ASK-02 — Tiếp tục Ask (out of MVP — hard stop) · `ValueAdd` · **Must** · ref UC-CHAT-V-02

#### Scenario: ask-v-02 (UC-CHAT-V-02)
GIVEN quota ngày = 0; balance ≥ chi phí 1 lượt (TBD).
WHEN Debit THEN Debit AND lỗi QUOTA-001 — hết quota

### REQ-ASK-01 — AI trả lời câu hỏi · `Workflow` · **Must** · ref UC-CHAT-W-01

#### Scenario: ask-w-01 (UC-CHAT-W-01)
GIVEN ASK_TURN đã trừ quota hoặc subscription.
WHEN Gọi LLM The Priest; 1 hỏi + 1 đáp = 1 lượt.
THEN Thành công: status=Answered, lưu answer text.
AND Lỗi: chuyển UC-CHAT-W-02 → UC-CHAT-W-03 hoàn.

### REQ-ASK-02 — Đánh dấu lỗi AI/server · `Workflow` · **Must** · ref UC-CHAT-W-02

#### Scenario: ask-w-02 (UC-CHAT-W-02)
GIVEN user đã đăng nhập hợp lệ
WHEN ASK_TURN Pending → Failed; phát event TURN_FAILED → kích hoạt UC-CHAT-W-03.
THEN ASK_TURN Pending → Failed; phát event TURN_FAILED → kích hoạt UC-CHAT-W-03.

### REQ-ASK-03 — Hoàn lượt quota khi lỗi AI · `Workflow` · **Must** · ref UC-CHAT-W-03

#### Scenario: ask-w-03 (UC-CHAT-W-03)
GIVEN ASK_TURN tồn tại ở trạng thái Failed.
WHEN Nếu billed_by=free_quota: cộng lại 1 vào quota ngày của user.
THEN Nếu billed_by=free_quota: ghi 1 AND Cập nhật ASK_TURN.status=refunded. Toàn bộ chạy trong 1 transaction để tránh hoàn kép.
AND Đảm bảo idempotent: một ASK_TURN chỉ được hoàn đúng một lần (khóa theo status).

### REQ-ASK-01 — Rate-limit chống lạm dụng · `Job` · **Must** · ref UC-SAFE-J-01

#### Scenario: safe-j-01 (UC-SAFE-J-01)
GIVEN user đã đăng nhập hợp lệ
WHEN Tạm chặn gửi Ask mới (429 hoặc banner); không trừ lượt cho request bị chặn.
THEN Window sliding (ví dụ >N câu/phút) — số N TBD với eng.

### REQ-ASK-01 — Xử lý câu hỏi khủng hoảng nhạy cảm · `ValueAdd` · **Must** · ref UC-SAFE-V-01

#### Scenario: safe-v-01 (UC-SAFE-V-01)
GIVEN user đã đăng nhập hợp lệ
WHEN Trả lời **chung**, không luận giải chi tiết; khuyên tìm chuyên gia / hotline.
THEN Vẫn có thể trừ lượt nếu câu hỏi đã pass validate cấu trúc — **hoặc** policy: không trừ (open — mặc định **trừ** như Ask thường trừ khi stakeholder đổi).
AND Ghi flag `crisis_safe_mode` trên ASK_TURN để audit.
