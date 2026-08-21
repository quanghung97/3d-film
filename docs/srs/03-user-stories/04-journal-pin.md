---
type: user-story
name: journal-pin
status: draft
dependencies:
  - ../04-features/F04-journal.md
---

> User story **độc lập** — đủ màn hình, sequence, API, AC (migrate từ US-JOUR-01-journal-va-khoa-pin.md).

# User Story — US-JOUR-01: Journal (tạo/sửa/xóa) & khóa PIN mỗi session

**Version:** 1.0.0
**Author:** Phuongdt1
**Last Updated:** 2026-07-02
**Nguồn:** UC-JOUR-C-01/02/03/04, S-01/02, W-01/02/03 · [business rules](../15-usecase-rules.md) · [state diagram §7](../../biz-flow/07-state-machines.md#7-journal_entry--khóa-pin--vòng-đời-entry)

> Case ngách: PIN **bắt buộc**, nhập **mỗi session**, **sai 3 lần khóa 3h**, quên PIN re-auth · timestamp tự động **không backdate** · **hard delete (không undo)** · journal chỉ thuộc chủ account · gắn CALENDAR_DAY.

## 1. Mô tả chung

**Là** user đã đăng nhập, **tôi muốn** ghi/sửa/xóa nhật ký text được bảo vệ bằng PIN, **để** riêng tư và đối chiếu với luận giải.

- PIN bắt buộc: đặt lần đầu, nhập mỗi session (FR-04.8/9). Sai 3 lần → khóa 3h (FR-04.10); quên PIN → re-auth đặt lại (FR-04.11).
- Text-only, timestamp tự động, không backdate (FR-04.1/2/3).
- Sửa/xóa entry cũ (FR-04.4); **xóa là hard delete, không undo**. Mới nhất trước (FR-04.5).

## 2. Màn hình

| Màn | Vai trò |
|---|---|
| Khóa PIN journal (S-05-01) | Đặt/nhập PIN mỗi session |
| S-07-01 — Settings (S-07-01a) | Đổi PIN journal |
| Danh sách journal | Entry mới nhất trước |
| Soạn/Sửa entry | Nhập text |
| Lịch | Journal/sự kiện/cảnh báo theo ngày |

## 3. Mô tả màn hình chi tiết

| Control | Loại | Logic hiển thị / Ràng buộc |
|---|---|---|
| Ô nhập PIN | PinInput | 6 chữ số; bắt buộc; che nội dung phía sau |
| Nút đặt PIN | Button | Chỉ hiện lần đầu (chưa có journal_pin_hash) |
| Danh sách entry | List | Sắp xếp desc theo timestamp; ẩn entry deleted |
| Ô soạn text | TextArea | Text-only; timestamp read-only tự gắn |
| Nút Sửa | Button | Chỉ entry chưa xóa; không cho đổi ngày |
| Nút Xóa | Button | Xác nhận trước (cảnh báo không hoàn tác); hard delete |
| Lịch | Calendar | Cờ has_journal/has_event/has_alert |

## 4. Sequence Diagram

```mermaid
sequenceDiagram
    actor U as User
    participant FE as Mobile App
    participant BE as Backend
    participant DB as DB

    U->>FE: Mở tab Journal (session mới)
    alt Chưa đặt PIN
        FE->>U: Yêu cầu đặt PIN
        U->>FE: Nhập PIN mới
        FE->>BE: PUT /journal/pin {hash}
    else Đã có PIN
        FE->>U: Yêu cầu nhập PIN
        U->>FE: Nhập PIN
        FE->>BE: POST /journal/unlock
        alt PIN đúng
            BE-->>FE: Unlocked (session)
        else Sai
            BE-->>FE: VAL-001 → thử lại
        end
    end
    U->>FE: Tạo entry
    FE->>BE: POST /journal/entries {body}
    BE->>DB: INSERT (timestamp=now, calendar_day)
    U->>FE: Xóa entry (xác nhận)
    FE->>BE: DELETE /journal/entries/{id}
    BE->>DB: HARD DELETE (xóa vĩnh viễn)
```

## 5. Danh sách API liên quan

| API | Mô tả |
|---|---|
| `PUT /journal/pin` | Đặt/đổi PIN (hash) |
| `POST /journal/unlock` | Mở khóa bằng PIN cho session |
| `POST /journal/entries` | Tạo entry (timestamp tự động) |
| `PUT /journal/entries/{id}` | Sửa body (không đổi ngày) |
| `DELETE /journal/entries/{id}` | Hard delete (vĩnh viễn) |
| `POST /journal/pin/reset` | Quên PIN: re-auth rồi đặt PIN mới |
| `GET /journal/entries` | Danh sách mới nhất trước |

## 6. Acceptance Criteria

### 6.1 Rule-based

| Mã rule | API | Tên rule | Mô tả rule cụ thể | Lỗi thông báo/Xử lý |
|---|---|---|---|---|
| R-01 | `POST /journal/unlock` | PIN bắt buộc mỗi session | Không nhớ mở khóa qua session; mỗi session nhập lại | VAL-001 sai PIN → giảm lượt thử |
| R-02 | `PUT /journal/pin` | Đặt PIN lần đầu | Bắt buộc trước khi dùng journal; lưu hash | — |
| R-03 | `POST /journal/unlock` | Khóa tạm sai 3 lần | Sai PIN 3 lần liên tiếp → khóa tab 3 tiếng | AUTH-004 — chặn nhập tới khi hết 3h |
| R-04 | `POST /journal/pin/reset` | Quên PIN | Re-auth đăng nhập account rồi đặt PIN mới | AUTH-001 nếu re-auth fail |
| R-05 | `POST /journal/entries` | Timestamp tự động | Gắn now, không cho backdate | VAL-001 nếu cố đổi ngày |
| R-06 | `PUT /journal/entries/{id}` | Sửa không đổi ngày | UPDATE body; giữ entry_timestamp | AUTH-003 nếu không phải chủ |
| R-07 | `DELETE /journal/entries/{id}` | Hard delete | Xóa vĩnh viễn, không undo; cần xác nhận | RES-001 nếu entry không còn |
| R-06 | `GET /journal/entries` | Chỉ chủ account | Journal chỉ thuộc owner, không gắn profile khác | AUTH-003 |
| R-07 | `POST /journal/entries` | Mã hóa lưu | body mã hóa at rest | — |

### 6.2 Scenario-based

| ID | Given | When | Then |
|---|---|---|---|
| AC-S01 | Lần đầu vào Journal | Mở tab | Bắt buộc đặt PIN mới |
| AC-S02 | Đã có PIN, session mới | Mở tab | Yêu cầu nhập PIN |
| AC-S03 | Nhập sai PIN 2 lần | Nhập sai lần 3 | Khóa tab Journal 3 tiếng |
| AC-S04 | Quên PIN | Chọn "Quên PIN?" | Re-auth đăng nhập → đặt PIN mới |
| AC-S05 | Đã mở khóa | Tạo entry | Lưu với timestamp hiện tại |
| AC-S06 | Có entry cũ | Sửa nội dung | Cập nhật body, ngày giữ nguyên |
| AC-S07 | Có entry | Xóa (xác nhận) | **Hard delete** — mất vĩnh viễn, không undo |
| AC-S08 | Ghi nhiều entry | Mở lịch | Ngày có entry hiện cờ has_journal |

### 6.3 UC traceability (sync từ usecase-rules v1.2.0 — MVP only, Phase 2 UC → docs-phase2)

| ID | Given | When | Then |
|---|---|---|---|
| UC-JOUR-C-01 | Tab Journal đã Unlocked bằng PIN trong session hiện tại. | INSERT JOURNAL_ENTRY với entry_timestamp = thời điểm hiện tại (server), gắn calendar_day_id theo ngày tạo. Body được mã hóa khi lưu (NFR-01.1). | Cập nhật cờ CALENDAR_DAY.has_journal = true cho ngày tương ứng (tạo CALENDAR_DAY nếu chưa có).; Nếu user đã opt-in AI đọc journal, entry đủ điều kiện đưa vào memory context ở lần refresh kế tiếp (FR-07.2). |
| UC-JOUR-C-02 | tab Journal đã unlock PIN session (UC-JOUR-W-02). | READ JOURNAL_ENTRY — decrypt body; chỉ owner được xem. | READ JOURNAL_ENTRY — decrypt body; chỉ owner được xem.; lỗi RES-001 — entry đã hard delete; AUTH-003 |
| UC-JOUR-C-03 | User là chủ tài khoản của entry (journal chỉ thuộc chủ account — PRD FR-04.7). | Backend UPDATE JOURNAL_ENTRY.body và updated_at. KHÔNG cho thay đổi entry_timestamp sang ngày khác — không backdate (PRD FR-04.3). Ngày gắn CALENDAR_DAY giữ nguyên. | Dữ liệu body được mã hóa khi lưu (NFR-01.1). |
| UC-JOUR-C-04 | User là chủ entry; tab Journal đã mở khóa PIN trong session. | Thực hiện HARD DELETE: xóa vĩnh viễn record JOURNAL_ENTRY khỏi DB. **Không có undo/khôi phục** — đã chốt: xóa entry là hard delete. | Cập nhật cờ CALENDAR_DAY.has_journal nếu không còn entry nào trong ngày.; Entry đã xóa loại khỏi memory context AI ở lần refresh kế tiếp. |
| UC-JOUR-J-01 | user đã đăng nhập hợp lệ | Encrypt `body` at rest trước commit; key theo mô hình app. | Encrypt `body` at rest trước commit; key theo mô hình app. |
| UC-JOUR-S-01 | user đã đăng nhập hợp lệ | LIST entries `owner_user_id=me`, sort `created_at DESC`. | MVP: không tag/search/filter. |
| UC-JOUR-S-02 | user đã đăng nhập hợp lệ | CALENDAR_DAY hiển thị marker `has_journal` + alerts + events trên cùng trục. | CALENDAR_DAY hiển thị marker `has_journal` + alerts + events trên cùng trục. |
| UC-JOUR-V-01 | `ai_journal_opt_in=true` (dialog N-LEGAL-02). | Include journal entries (30 ngày) trong RAG memory cho The Priest — **không** dùng nếu opt-out. | Include journal entries (30 ngày) trong RAG memory cho The Priest — **không** dùng nếu opt-out. |
| UC-JOUR-W-01 | USER.journal_pin_hash chưa tồn tại (no_pin). | Yêu cầu user nhập PIN **6 chữ số** (nhập 2 lần để xác nhận trùng khớp). Lưu **hash** của PIN vào USER.journal_pin_hash; không lưu plaintext. | Sau khi đặt xong, tab Journal chuyển sang trạng thái Locked; user phải nhập PIN để vào (UC-JOUR-W-02).; **Bắt buộc:** không cho dùng journal (tạo/xem/sửa/xóa) nếu chưa đặt PIN. |
| UC-JOUR-W-02 | User đã đặt PIN journal (journal_pin_hash tồn tại trên USER — bắt buộc theo PRD FR-04.8). | Backend/Client so khớp PIN nhập vào với journal_pin_hash. Không lưu PIN dạng plaintext; chỉ so hash. | Nhập đúng → chuyển tab sang Unlocked cho session hiện tại. Hệ thống KHÔNG ghi nhớ mở khóa qua session — mỗi session phải nhập lại (PRD FR-04.9).; Đếm số lần nhập sai liên tiếp: **sai 3 lần → khóa tab Journal trong 3 tiếng** (không cho nhập PIN tiếp tới khi hết thời gian khóa). Reset bộ đếm khi nhập đúng.; **Quên PIN:** user xác thực lại bằng đăng nhập account (re-auth), sau đó được **đặt PIN mới** (ghi đè journal_pin_hash). Không có kênh khôi phục PIN cũ. |
| UC-JOUR-W-03 | USER.journal_pin_hash đã tồn tại; user nhớ PIN hiện tại. | **Bắt buộc nhập đúng PIN cũ** trước, sau đó nhập PIN mới (2 lần xác nhận). Ghi đè USER.journal_pin_hash bằng hash PIN mới. | Trường hợp quên PIN cũ: không dùng use case này mà đi luồng re-auth đặt lại của UC-JOUR-W-02 (đăng nhập account rồi đặt PIN mới). |