---
type: user-story
name: rectification
status: draft
dependencies:
  - ../04-features/F03-rectification.md
---

> User story **độc lập** — đủ màn hình, sequence, API, AC (migrate từ US-RECT-01-rectification-va-doi-phuong-an.md).

# User Story — US-RECT-01: Rectification & đổi phương án giờ sinh (cửa sổ 2 ngày)

**Version:** 1.0.0
**Author:** Phuongdt1
**Last Updated:** 2026-07-02
**Nguồn:** UC-RECT-C-01/02, W-01/02/03/04, V-01 · [business rules](../15-usecase-rules.md) · [ERD](../../design/04-database-spec.md) · [state diagram §3](../../biz-flow/07-state-machines.md#3-rectification_session)

> Case ngách: lần đầu free / lần 2+ trừ quota re-rect · áp dụng set ngày 0 · **đổi phương án miễn phí ≤2 ngày** · ngoài cửa sổ phải rectify lại · giữ nguyên journal cũ.

## 1. Mô tả chung

**Là** user Journal mode (chưa xác minh giờ sinh), **tôi muốn** chạy rectification để tìm giờ sinh và mở khóa Life map, **để** dùng luận giải chiêm tinh. Sau khi áp dụng, tôi được **đổi phương án miễn phí trong 2 ngày**.

- Lần đầu miễn phí; lần 2+ trừ quota re-rect (FR-03.5/6).
- Engine dò trong **cửa sổ ≤ 4h** ⊂ range giới hạn; phiên hỏi **3–14 câu** (FR-03.10/11).
- Áp dụng phương án → mở Life map, **ngày 0** = ngày áp dụng đầu.
- Đổi phương án miễn phí đến hết ngày 2; ngoài cửa sổ phải rectify lại (FR-03.8/9).

## 2. Màn hình

| Màn | Vai trò |
|---|---|
| Home (Journal mode) | CTA Rectification |
| Nhập sự kiện & Q&A | Thu thập input cho AI |
| Kết quả phương án | Danh sách phương án giờ sinh, Áp dụng/Đổi/Bỏ qua |

## 3. Mô tả màn hình chi tiết

| Control | Loại | Logic hiển thị / Ràng buộc |
|---|---|---|
| CTA Rectification | Button | Cố định ở Home khi Journal mode; ghi rõ "lần đầu miễn phí" |
| Form sự kiện đời sống | Form | Screening → range giới hạn; ≥3 / ≤14 câu; engine dò ≤4h |
| Danh sách phương án | List | `proposed_times[]` nằm trong cửa sổ ≤4h ⊂ range |
| Nút Áp dụng | Button | Set ngày 0, mở Life map |
| Nút Đổi phương án | Button | Chỉ enable trong cửa sổ 2 ngày; ghi "miễn phí, còn N ngày" |
| CTA rectify lại | Button | Hiện khi ngoài cửa sổ; cảnh báo tiêu quota re-rect |

## 4. Sequence Diagram

```mermaid
sequenceDiagram
    actor U as User
    participant FE as Mobile App
    participant BE as Backend
    participant AI as The Priest
    participant DB as DB

    U->>FE: Bấm Rectification
    alt Lần 2+
        FE->>BE: Kiểm tra subscription
        BE-->>FE: Đủ / Thiếu (paywall)
    end
    U->>FE: Nhập sự kiện + Q&A
    FE->>BE: POST /rectification/sessions
    BE->>AI: Xử lý → phương án
    AI-->>BE: proposed_times[]
    BE-->>FE: Danh sách phương án
    U->>FE: Áp dụng phương án X
    FE->>BE: POST /rectification/{id}/apply
    BE->>DB: birth_time=X, time_verified=true, first_applied_at=ngày0, free_swap_until=+2d
    BE->>DB: access_mode=life_map, tính LIFE_MAP
    BE-->>FE: Mở Life map (journal cũ giữ nguyên)

    opt Đổi phương án
        U->>FE: Bấm Đổi phương án Y
        FE->>BE: POST /rectification/{id}/swap
        alt today <= free_swap_until
            BE->>DB: selected_time=Y, tính lại LIFE_MAP (miễn phí)
        else Ngoài 2 ngày
            BE-->>FE: 402 → CTA rectify lại (trừ quota re-rect)
        end
    end
```

## 5. Danh sách API liên quan

| API | Mô tả |
|---|---|
| `POST /rectification/sessions` | Tạo phiên, nhập sự kiện, gọi AI, trả phương án |
| `POST /rectification/{id}/apply` | Áp dụng phương án, set ngày 0, mở Life map |
| `POST /rectification/{id}/swap` | Đổi phương án (miễn phí trong cửa sổ / chặn ngoài) |

## 6. Acceptance Criteria

### 6.1 Rule-based

| Mã rule | API | Tên rule | Mô tả rule cụ thể | Lỗi thông báo/Xử lý |
|---|---|---|---|---|
| R-01 | `POST /rectification/sessions` | Lần đầu miễn phí | Lần rectification đầu không trừ quota re-rect | — |
| R-02 | `POST /rectification/sessions` | Lần 2+ trừ quota re-rect | trừ quota re-rect trước khi chạy | QUOTA-001 nếu không đủ → paywall |
| R-03 | `POST /rectification/{id}/apply` | Set ngày 0 | Áp dụng → first_applied_at=now, free_swap_until=hết ngày 2 | RES-002 nếu không ở Proposed |
| R-04 | `POST /rectification/{id}/apply` | Mở Life map, giữ journal | access_mode→life_map, journal cũ giữ nguyên | SRV-001 lỗi tính life map → giữ Proposed |
| R-05 | `POST /rectification/{id}/swap` | Đổi miễn phí trong 2 ngày | today ≤ free_swap_until (theo **timezone thiết bị**) → đổi, không trừ quota re-rect | — |
| R-06 | `POST /rectification/{id}/swap` | Ngoài cửa sổ phải rectify lại | today > free_swap_until → chặn đổi trực tiếp | 402 → CTA rectify lại |
| R-07 | `POST /rectification/{id}/apply` | Không lưu version giờ sinh | Không cho user xem lịch sử version (FR-03.7) | — |
| R-08 | `POST /rectification/sessions` | Cửa sổ dò ≤4h ⊂ range | Mỗi `proposed_time` ∈ search window ≤4h ⊂ range screening | VAL-001 nếu thiếu range |
| R-09 | Form / Q&A | Bounds số câu | Submit chỉ khi **≥3**; không hỏi thêm khi **=14** | Disable / khóa Q&A |

### 6.2 Scenario-based

| ID | Given | When | Then |
|---|---|---|---|
| AC-S01 | User Journal mode, lần đầu | Chạy rectification (≥3 câu, có range) | Miễn phí; `proposed_times` trong ≤4h ⊂ range |
| AC-S02 | User đã rectify 1 lần, đủ subscription | Chạy lần 2 | trừ quota re-rect rồi chạy |
| AC-S03 | Ở màn kết quả | Áp dụng phương án | Mở Life map, journal cũ còn nguyên, ngày 0 được set |
| AC-S04 | Đã áp dụng, trong 2 ngày | Đổi sang phương án khác | Miễn phí, life map tính lại |
| AC-S05 | Đã áp dụng, sang ngày thứ 3 | Bấm đổi phương án | Bị chặn, hiện CTA rectify lại (tiêu quota re-rect) |
| AC-S06 | Ngoài cửa sổ, hết quota re-rect | Muốn rectify lại | Mở paywall gói |
| AC-S07 | Collecting, mới trả lời 2 câu | Bấm Gửi | Disable — chưa đủ 3 câu |
| AC-S08 | Đã hỏi đủ 14 câu | The Priest muốn hỏi thêm | Khóa Q&A; cho submit / Processing |

### 6.3 UC traceability (sync từ usecase-rules v1.2.0 — MVP only, Phase 2 UC → docs-phase2)

| ID | Given | When | Then |
|---|---|---|---|
| UC-RECT-C-01 | User đã đăng nhập. Nếu là **lần đầu**: miễn phí. Nếu **lần 2+**: cần còn quota re-rect (xử lý ở UC-RECT-C-02 trước khi tạo phiên). | Tạo RECTIFICATION_SESSION status=collecting, is_first theo lịch sử user. Chưa trừ gì ở bước này với lần đầu. | Điều hướng sang màn nhập sự kiện + Q&A (UC-RECT-W-01). |
| UC-RECT-C-02 | đã dùng miễn phí lần 1; còn quota re-rect tháng | Kiểm tra ENTITLEMENT; trừ 1 lượt **trước** tạo session Collecting | Thiếu → QUOTA-001 paywall, không tạo session |
| UC-RECT-V-01 | user đã đăng nhập; session **3–14 câu** + range giới hạn | LLM + engine → `proposed_times[]` trong **≤4h** ⊂ range | **Không lưu lịch sử version** giờ cũ — chỉ phương án đang chọn trên BIRTH_DATA |
| UC-RECT-W-01 | RECTIFICATION_SESSION Collecting; **≥3 ≤14 câu**; đã có range | Ghi RECTIFICATION_EVENT / LIFE_EVENT | Processing; engine dò **≤4h** ⊂ range → UC-RECT-V-01; Không lưu version (FR-03.7) |
| UC-RECT-W-02 | RECTIFICATION_SESSION ở trạng thái Proposed với danh sách proposed_times. | Cập nhật BIRTH_DATA.birth_time và time_verified=true; RECTIFICATION_SESSION.status=applied, selected_time_id = phương án được chọn. | Set first_applied_at = thời điểm hiện tại (ngày 0) và free_swap_until = hết ngày thứ 2 theo lịch (PRD FR-03.8).; Chuyển USER.access_mode từ journal_mode sang life_map_mode; tính LIFE_MAP. Entry journal trước đó giữ nguyên (PRD FR-05.4). |
| UC-RECT-W-03 | user đã đăng nhập hợp lệ | Session Proposed→Abandoned; **không** đổi BIRTH_DATA; giữ Journal mode nếu chưa unlock. | **Không hoàn** subscription nếu đã trừ lần 2+ (user chủ động bỏ). |
| UC-RECT-W-04 | RECTIFICATION_SESSION ở trạng thái Applied, còn danh sách proposed_times. | Kiểm tra cửa sổ miễn phí: nếu ngày hiện tại <= free_swap_until (trong 2 ngày kể từ ngày 0), cho đổi selected_time_id sang phương án khác MIỄN PHÍ, cập nhật BIRTH_DATA.birth_time và tính lại LIFE_MAP, KHÔNG trừ quota re-rect. | **Cửa sổ 2 ngày tính theo timezone THIẾT BỊ của user** (ngày lịch địa phương trên máy), không theo timezone nơi sinh.; Nếu ngoài cửa sổ 2 ngày: không cho đổi trực tiếp; yêu cầu chạy rectification lại (UC-RECT-C-02) và tiêu quota re-rect như lần 2+ (PRD FR-03.9). |
