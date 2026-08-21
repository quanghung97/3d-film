---
type: feature
name: journal
status: draft
priority: P0
wave: 1
prd_refs:
  - FR-04
dependencies:
  - ../03-user-stories/04-journal-pin.md
user_stories:
  - ../03-user-stories/04-journal-pin.md
---

# F04 — Journal & Khóa PIN

## Overview

User ghi nhật ký text riêng tư, bảo vệ bằng PIN 6 số mỗi session. Text-only, timestamp tự động, không backdate. Hard delete không undo.


## Priority

| Thuộc tính | Giá trị |
|:--|:--|
| **Priority** | `P0` |
| **Wave** | 1 (PRD §12) |
| **PRD** | FR-04 |
| **Phạm vi** | MVP §4.1 |

Trụ B journal — Journal mode entry.

**Roll-up UC trong feature:** Must 9 · Should 2 · Could 0 (Should/Could có thể defer sau wave feature).

## Requirements

### REQ-JOUR-001 — PIN session lock · **Must**

#### Scenario: unlock-success
GIVEN session mới, đã có journal_pin_hash
WHEN POST /journal/unlock với PIN đúng
THEN mở khóa tab Journal cho session

#### Scenario: pin-lockout
GIVEN sai PIN 3 lần liên tiếp
WHEN lần thử thứ 3 fail
THEN AUTH-004 — khóa journal 3 tiếng

#### Scenario: forgot-pin-reauth
GIVEN quên PIN
WHEN POST /journal/pin/reset sau re-auth
THEN cho đặt PIN mới

### REQ-JOUR-002 — CRUD entry · **Must**

#### Scenario: create-entry
GIVEN journal đã unlock
WHEN POST /journal/entries {body}
THEN timestamp=now, gắn CALENDAR_DAY; không cho backdate

#### Scenario: hard-delete
GIVEN user xác nhận xóa
WHEN DELETE /journal/entries/{id}
THEN hard delete vĩnh viễn — không undo

### REQ-JOUR-003 — AI opt-in · **Must**

#### Scenario: ai-read-opt-in
GIVEN lần đầu bật AI đọc journal
WHEN user enable
THEN hiển thị N-JOUR consent; mặc định **tắt**

## Requirements (sync từ usecase-rules v1.2.0 — 2026-07-22)

### REQ-JOUR-01 — Tạo journal entry · `CRUD` · **Must** · ref UC-JOUR-C-01

#### Scenario: jour-c-01 (UC-JOUR-C-01)
GIVEN Tab Journal đã Unlocked bằng PIN trong session hiện tại.
WHEN INSERT JOURNAL_ENTRY với entry_timestamp = thời điểm hiện tại (server), gắn calendar_day_id theo ngày tạo. Body được mã hóa khi lưu (NFR-01.1).
THEN Cập nhật cờ CALENDAR_DAY.has_journal = true cho ngày tương ứng (tạo CALENDAR_DAY nếu chưa có).
AND Nếu user đã opt-in AI đọc journal, entry đủ điều kiện đưa vào memory context ở lần refresh kế tiếp (FR-07.2).

### REQ-JOUR-02 — Xem chi tiết journal · `CRUD` · **Must** · ref UC-JOUR-C-02

#### Scenario: jour-c-02 (UC-JOUR-C-02)
GIVEN tab Journal đã unlock PIN session (UC-JOUR-W-02).
WHEN READ JOURNAL_ENTRY — decrypt body; chỉ owner được xem.
THEN READ JOURNAL_ENTRY — decrypt body; chỉ owner được xem.
AND lỗi RES-001 — entry đã hard delete; AUTH-003

### REQ-JOUR-03 — Sửa journal entry · `CRUD` · **Must** · ref UC-JOUR-C-03

#### Scenario: jour-c-03 (UC-JOUR-C-03)
GIVEN User là chủ tài khoản của entry (journal chỉ thuộc chủ account — PRD FR-04.7).
WHEN Backend UPDATE JOURNAL_ENTRY.body và updated_at. KHÔNG cho thay đổi entry_timestamp sang ngày khác — không backdate (PRD FR-04.3). Ngày gắn CALENDAR_DAY giữ nguyên.
THEN Dữ liệu body được mã hóa khi lưu (NFR-01.1).

### REQ-JOUR-04 — Xóa journal entry · `CRUD` · **Must** · ref UC-JOUR-C-04

#### Scenario: jour-c-04 (UC-JOUR-C-04)
GIVEN User là chủ entry; tab Journal đã mở khóa PIN trong session.
WHEN Thực hiện HARD DELETE: xóa vĩnh viễn record JOURNAL_ENTRY khỏi DB. **Không có undo/khôi phục** — đã chốt: xóa entry là hard delete.
THEN Cập nhật cờ CALENDAR_DAY.has_journal nếu không còn entry nào trong ngày.
AND Entry đã xóa loại khỏi memory context AI ở lần refresh kế tiếp.

### REQ-JOUR-01 — Mã hóa journal khi lưu · `Job` · **Must** · ref UC-JOUR-J-01

#### Scenario: jour-j-01 (UC-JOUR-J-01)
GIVEN user đã đăng nhập hợp lệ
WHEN Encrypt `body` at rest trước commit; key theo mô hình app.
THEN Encrypt `body` at rest trước commit; key theo mô hình app.

### REQ-JOUR-01 — Xem danh sách journal · `Search` · **Must** · ref UC-JOUR-S-01

#### Scenario: jour-s-01 (UC-JOUR-S-01)
GIVEN user đã đăng nhập hợp lệ
WHEN LIST entries `owner_user_id=me`, sort `created_at DESC`.
THEN MVP: không tag/search/filter.

### REQ-JOUR-02 — Xem journal theo lịch · `Search` · **Should** · ref UC-JOUR-S-02

#### Scenario: jour-s-02 (UC-JOUR-S-02)
GIVEN user đã đăng nhập hợp lệ
WHEN CALENDAR_DAY hiển thị marker `has_journal` + alerts + events trên cùng trục.
THEN CALENDAR_DAY hiển thị marker `has_journal` + alerts + events trên cùng trục.

### REQ-JOUR-01 — Dùng journal cá nhân hóa AI · `ValueAdd` · **Must** · ref UC-JOUR-V-01

#### Scenario: jour-v-01 (UC-JOUR-V-01)
GIVEN `ai_journal_opt_in=true` (dialog N-LEGAL-02).
WHEN Include journal entries (30 ngày) trong RAG memory cho The Priest — **không** dùng nếu opt-out.
THEN Include journal entries (30 ngày) trong RAG memory cho The Priest — **không** dùng nếu opt-out.

### REQ-JOUR-01 — Đặt mã PIN khóa journal (bắt buộc) · `Workflow` · **Must** · ref UC-JOUR-W-01

#### Scenario: jour-w-01 (UC-JOUR-W-01)
GIVEN USER.journal_pin_hash chưa tồn tại (no_pin).
WHEN Yêu cầu user nhập PIN **6 chữ số** (nhập 2 lần để xác nhận trùng khớp). Lưu **hash** của PIN vào USER.journal_pin_hash; không lưu plaintext.
THEN Sau khi đặt xong, tab Journal chuyển sang trạng thái Locked; user phải nhập PIN để vào (UC-JOUR-W-02).
AND **Bắt buộc:** không cho dùng journal (tạo/xem/sửa/xóa) nếu chưa đặt PIN.

### REQ-JOUR-02 — Mở khóa journal bằng PIN (mỗi session) · `Workflow` · **Must** · ref UC-JOUR-W-02

#### Scenario: jour-w-02 (UC-JOUR-W-02)
GIVEN User đã đặt PIN journal (journal_pin_hash tồn tại trên USER — bắt buộc theo PRD FR-04.8).
WHEN Backend/Client so khớp PIN nhập vào với journal_pin_hash. Không lưu PIN dạng plaintext; chỉ so hash.
THEN Nhập đúng → chuyển tab sang Unlocked cho session hiện tại. Hệ thống KHÔNG ghi nhớ mở khóa qua session — mỗi session phải nhập lại (PRD FR-04.9).
AND Đếm số lần nhập sai liên tiếp: **sai 3 lần → khóa tab Journal trong 3 tiếng** (không cho nhập PIN tiếp tới khi hết thời gian khóa). Reset bộ đếm khi nhập đúng.
AND **Quên PIN:** user xác thực lại bằng đăng nhập account (re-auth), sau đó được **đặt PIN mới** (ghi đè journal_pin_hash). Không có kênh khôi phục PIN cũ.

### REQ-JOUR-03 — Đổi mã PIN journal · `Workflow` · **Should** · ref UC-JOUR-W-03

#### Scenario: jour-w-03 (UC-JOUR-W-03)
GIVEN USER.journal_pin_hash đã tồn tại; user nhớ PIN hiện tại.
WHEN **Bắt buộc nhập đúng PIN cũ** trước, sau đó nhập PIN mới (2 lần xác nhận). Ghi đè USER.journal_pin_hash bằng hash PIN mới.
THEN Trường hợp quên PIN cũ: không dùng use case này mà đi luồng re-auth đặt lại của UC-JOUR-W-02 (đăng nhập account rồi đặt PIN mới).
