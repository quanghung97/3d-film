---
type: feature
name: rectification
status: draft
priority: P0
wave: 1
prd_refs:
  - FR-03
dependencies:
  - ../03-user-stories/03-rectification.md
user_stories:
  - ../03-user-stories/03-rectification.md
---

# F03 — Rectification & Đổi phương án

## Overview

User Journal mode chạy rectification (nhập sự kiện + Q&A AI) để tìm giờ sinh, mở khóa Life map. Lần đầu miễn phí; lần 2+ trừ quota re-rect. Cửa sổ **đổi phương án miễn phí 2 ngày** sau khi áp dụng.

**Ràng buộc engine (chốt):**
- Dò giờ trong **cửa sổ ≤ 4 tiếng**, nằm trong **range thời gian giới hạn** (screening / khoảng giờ user nhớ) — không quét 24h.
- Hỏi đáp: **min 3 · max 14 câu**/phiên (form + Q&A động).


## Priority

| Thuộc tính | Giá trị |
|:--|:--|
| **Priority** | `P0` |
| **Wave** | 1 (PRD §12) |
| **PRD** | FR-03 |
| **Phạm vi** | MVP §4.1 |

Rectification consumer hạng nhất — mở khóa Life map.

**Roll-up UC trong feature:** Must 6 · Should 2 · Could 0 (Should/Could có thể defer sau wave feature).

## Requirements

### REQ-RECT-001 — Tạo phiên rectification · **Must**

#### Scenario: first-session-free
GIVEN user chưa từng rectify
WHEN POST /rectification/sessions
THEN không trừ quota re-rect

#### Scenario: repeat-session-out of MVP scope
GIVEN đã rectify trước đó
WHEN tạo phiên mới
THEN trừ quota re-rect; thiếu → QUOTA-001 paywall

### REQ-RECT-002 — Áp dụng phương án · **Must**

#### Scenario: apply-unlocks-life-map
GIVEN AI trả `proposed_times[]`
WHEN POST /rectification/{id}/apply
THEN `time_verified=true`, `access_mode=life_map`
AND `first_applied_at` = ngày 0, `free_swap_until` = +2 ngày
AND journal cũ **giữ nguyên**

### REQ-RECT-003 — Đổi phương án trong cửa sổ · **Should**

#### Scenario: free-swap-within-window
GIVEN `today <= free_swap_until`
WHEN POST /rectification/{id}/swap
THEN đổi `selected_time` miễn phí, tính lại LIFE_MAP

#### Scenario: swap-outside-window
GIVEN ngoài cửa sổ 2 ngày
WHEN đổi phương án
THEN 402 — CTA rectify lại (trừ quota re-rect)

## Requirements (sync từ usecase-rules v1.2.0 — 2026-07-22)

### REQ-RECT-01 — Bắt đầu rectification · `CRUD` · **Must** · ref UC-RECT-C-01

#### Scenario: rect-c-01 (UC-RECT-C-01)
GIVEN User đã đăng nhập. Nếu là **lần đầu**: miễn phí. Nếu **lần 2+**: cần còn quota re-rect (xử lý ở UC-RECT-C-02 trước khi tạo phiên).
WHEN Tạo RECTIFICATION_SESSION status=collecting, is_first theo lịch sử user. Chưa trừ gì ở bước này với lần đầu.
THEN Điều hướng sang màn nhập sự kiện + Q&A (UC-RECT-W-01).

### REQ-RECT-02 — Bắt đầu rectification lần 2+ · `CRUD` · **Must** · ref UC-RECT-C-02

#### Scenario: rect-c-02 (UC-RECT-C-02)
GIVEN đã dùng miễn phí lần 1; còn quota re-rect tháng
WHEN Kiểm tra ENTITLEMENT.rectification_monthly_quota; trừ 1 lượt **trước** tạo session Collecting.
THEN Thiếu số dư → QUOTA-001 paywall, không tạo session.

### REQ-RECT-01 — AI hỏi-đáp suy giờ sinh · `ValueAdd` · **Must** · ref UC-RECT-V-01

#### Scenario: rect-v-01 (UC-RECT-V-01)
GIVEN user đã đăng nhập hợp lệ; session đã thu thập **từ 3 đến 14 câu** trả lời
WHEN LLM + engine phân tích sự kiện đời sống → trả **nhiều phương án** giờ sinh (Proposed)
THEN mỗi `proposed_time` nằm trong **search window ≤ 4 giờ**, và window đó ⊂ **range giới hạn** từ screening (buổi sinh / khoảng giờ đã nhớ / ± quanh giờ nghi Case 2)
AND **Không** dò ngoài range đã giới hạn (không quét cả ngày 00:00–24:00 trừ khi range user = cả ngày và vẫn cắt thành cửa sổ ≤4h)
AND **Không lưu lịch sử version** giờ cũ — chỉ phương án đang chọn trên BIRTH_DATA

### REQ-RECT-05 — Giới hạn số câu hỏi phiên · **Must**

#### Scenario: question-count-bounds
GIVEN RECTIFICATION_SESSION đang Collecting / Q&A động
WHEN đếm tổng câu đã hỏi (form cố định + câu The Priest hỏi thêm)
THEN **tối thiểu 3** trước khi cho submit chạy engine; **tối đa 14** — đạt 14 → không hỏi thêm, chuyển Processing / trả proposed_times
AND UI disable submit nếu < 3; ẩn/khóa ô Q&A động nếu đã = 14

### REQ-RECT-01 — Gửi sự kiện và chạy rectification · `Workflow` · **Must** · ref UC-RECT-W-01

#### Scenario: rect-w-01 (UC-RECT-W-01)
GIVEN RECTIFICATION_SESSION ở trạng thái Collecting; user đã trả lời **≥ 3 câu** và **≤ 14 câu**; đã có range thời gian giới hạn (từ 0.1/0.2 hoặc giờ nghi)
WHEN Ghi các RECTIFICATION_EVENT (và LIFE_EVENT với source=rectification, ai_memory_eligible=true) gắn vào session
THEN Chuyển session sang Processing; phát event RECT_PROCESSING; engine dò trong **cửa sổ ≤ 4h** ⊂ range đã giới hạn → UC-RECT-V-01
AND Không lưu lịch sử version giờ sinh cho user xem (PRD FR-03.7)

### REQ-RECT-02 — Áp dụng phương án giờ sinh · `Workflow` · **Must** · ref UC-RECT-W-02

#### Scenario: rect-w-02 (UC-RECT-W-02)
GIVEN RECTIFICATION_SESSION ở trạng thái Proposed với danh sách proposed_times.
WHEN Cập nhật BIRTH_DATA.birth_time và time_verified=true; RECTIFICATION_SESSION.status=applied, selected_time_id = phương án được chọn.
THEN Set first_applied_at = thời điểm hiện tại (ngày 0) và free_swap_until = hết ngày thứ 2 theo lịch (PRD FR-03.8).
AND Chuyển USER.access_mode từ journal_mode sang life_map_mode; tính LIFE_MAP. Entry journal trước đó giữ nguyên (PRD FR-05.4).

### REQ-RECT-03 — Bỏ qua phương án rectification · `Workflow` · **Should** · ref UC-RECT-W-03

#### Scenario: rect-w-03 (UC-RECT-W-03)
GIVEN user đã đăng nhập hợp lệ
WHEN Session Proposed→Abandoned; **không** đổi BIRTH_DATA; giữ Journal mode nếu chưa unlock.
THEN **Không hoàn** quota re-rect nếu đã trừ lần 2+ (user chủ động bỏ).

### REQ-RECT-04 — Đổi sang phương án giờ sinh khác · `Workflow` · **Should** · ref UC-RECT-W-04

#### Scenario: rect-w-04 (UC-RECT-W-04)
GIVEN RECTIFICATION_SESSION ở trạng thái Applied, còn danh sách proposed_times.
WHEN Kiểm tra cửa sổ miễn phí: nếu ngày hiện tại <= free_swap_until (trong 2 ngày kể từ ngày 0), cho đổi selected_time_id sang phương án khác MIỄN PHÍ, cập nhật BIRTH_DATA.birth_time và tính lại LIFE_MAP, KHÔNG trừ quota re-rect.
THEN **Cửa sổ 2 ngày tính theo timezone THIẾT BỊ của user** (ngày lịch địa phương trên máy), không theo timezone nơi sinh.
AND Nếu ngoài cửa sổ 2 ngày: không cho đổi trực tiếp; yêu cầu chạy rectification lại (UC-RECT-C-02) và tiêu quota re-rect như lần 2+ (PRD FR-03.9).
