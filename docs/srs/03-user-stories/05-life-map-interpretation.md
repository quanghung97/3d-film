---
type: user-story
name: life-map-interpretation
status: draft
dependencies:
  - ../04-features/F05-life-map-interpretation.md
---

> User story **độc lập** — đủ màn hình, sequence, API, AC (migrate từ US-INTP-01-xem-luan-giai-life-map.md).

# User Story — US-INTP-01: Xem luận giải Life map (theo lĩnh vực & thời gian)

**Version:** 1.0.0
**Author:** Phuongdt1
**Last Updated:** 2026-07-02
**Nguồn:** UC-INTP-S-01/02/03, V-01, J-01 · [business rules](../15-usecase-rules.md) · [ERD INTERPRETATION](../../design/04-database-spec.md)

> Case ngách: Journal mode bị chặn · **Free: Summary + 1 lĩnh vực đã chọn** · Pro: 5 lĩnh vực MVP · chọn ngày bất kỳ · link cảnh báo. *(Gia đình / phong thủy-lifestyle → Phase 2.)*

## 1. Mô tả chung

**Là** user Life map mode, **tôi muốn** xem luận giải theo lĩnh vực (sức khỏe, sự nghiệp, tài chính, tình yêu/đối tác, tâm linh) và theo ngày/tuần/tháng/năm, **để** hiểu vận trình theo thời gian.

- Free xem `summary` + **1 lĩnh vực** (`selected_interest`); Pro/Lifetime xem đủ **5 lĩnh vực MVP** — khác nhau ở **style/độ sâu** (FR-05b).
- Chọn ngày bất kỳ trên lịch (FR-05b.3); biên ngày / transit theo **timezone thiết bị** (FR-05b.7).

## 2. Màn hình

| Màn | Vai trò |
|---|---|
| Life map | Chip lĩnh vực + segmented khung TG + nội dung |
| Lịch | Chọn ngày bất kỳ |

## 3. Mô tả màn hình chi tiết

| Control | Loại | Logic hiển thị / Ràng buộc |
|---|---|---|
| Chip lĩnh vực | ChipGroup | **5 lĩnh vực MVP**; Free chỉ mở `selected_interest` (+ Summary qua Home) |
| Segmented khung TG | SegmentedControl | Ngày/Tuần/Tháng/Năm |
| Nút chọn ngày | DatePicker | [-1y, +2y] từ **hôm nay (device TZ)**; transit/dasha theo **timezone thiết bị** |
| Nội dung luận giải | RichText | Theo **style × length** (glossary) |
| Link cảnh báo | Link | Điều hướng S-08-01 |

## 4. Sequence Diagram

```mermaid
sequenceDiagram
    actor U as User (Life map)
    participant FE as Mobile App
    participant BE as Backend
    participant AI as The Priest
    participant DB as DB

    U->>FE: Chọn lĩnh vực + khung TG (+ ngày)
    FE->>BE: GET /interpretations?domain&scope&date
    alt Journal mode
        BE-->>FE: 403 AUTH-003 → CTA rectification
    else Life map
        BE->>DB: Tìm INTERPRETATION đã cache
        alt Chưa có / cần refresh
            BE->>AI: Sinh theo (domain,scope,date,interpretation_style) + dasha/transit
            AI-->>BE: content
            BE->>DB: lưu INTERPRETATION
        end
        BE-->>FE: content theo preferred_interpretation_style
    end
    FE-->>U: Hiển thị luận giải
```

## 5. Danh sách API liên quan

| API | Mô tả |
|---|---|
| `GET /interpretations?domain=&scope=&date=` | Lấy/sinh luận giải theo lĩnh vực × khung × ngày |
| `GET /interpretations/domains` | Danh sách lĩnh vực |

## 6. Acceptance Criteria

### 6.1 Rule-based

| Mã rule | API | Tên rule | Mô tả rule cụ thể | Lỗi thông báo/Xử lý |
|---|---|---|---|---|
| R-01 | `GET /interpretations` | Chỉ Life map | Journal mode không xem được | AUTH-003 → CTA rectification |
| R-02 | `GET /interpretations` | Lĩnh vực MVP | Free: 1 lĩnh vực + summary; Pro: 5 lĩnh vực | AUTH-003 nếu domain Phase 2 hoặc tab khóa |
| R-03 | `GET /interpretations` | Full khung TG | Ngày/tuần/tháng/năm + chọn ngày trong **[-1 năm, +2 năm] (device TZ)** | VAL-001 nếu ngoài khoảng |
| R-04 | `GET /interpretations` | Prefs user | 6 style (mọi gói) × 3 độ dài (Free: chỉ `brief`) | — |
| R-05 | `GET /interpretations` | Nguồn chu kỳ | Dựa dasha/transit; biên ngày theo **device TZ** (FR-05b.7) | AI-001 lỗi sinh → fallback |

### 6.2 Scenario-based

| ID | Given | When | Then |
|---|---|---|---|
| AC-S01 | User Free, style `beginner_friendly`, length `brief` | Chọn lĩnh vực "sự nghiệp" | Xem được theo prefs |
| AC-S02 | User Pro, style `classic_jyotishi`, length `deep` | Cùng lĩnh vực/khung | Jyotish sâu + skin sen đèn |
| AC-S03 | User Life map | Chọn khung "Tháng" | Luận giải tháng hiện tại |
| AC-S04 | User Life map | Chọn 1 ngày trong [-1 năm, +2 năm] (device TZ) | Luận giải cho ngày đó; ngoài khoảng thì ngày bị disable |
| AC-S05 | User Journal mode | Mở màn luận giải | Bị chặn, hiện CTA rectification |
| AC-S06 | Lỗi engine sinh | Xem luận giải | Hiện fallback, cho thử lại |

### 6.3 UC traceability (sync từ usecase-rules v1.2.0 — MVP only, Phase 2 UC → docs-phase2)

| ID | Given | When | Then |
|---|---|---|---|
| UC-INTP-J-01 | user đã đăng nhập hợp lệ | refresh INTERPRETATION khi dasha/transit đổi theo biên **timezone thiết bị** | refresh cache; không push trực tiếp trừ khi link alert |
| UC-INTP-S-01 | User đang ở life_map_mode (Journal mode bị chặn — PRD FR-05.2). | Backend truy vấn/sinh INTERPRETATION theo (domain đã chọn, time_scope hiện hành) từ LIFE_MAP. | Render theo `preferred_interpretation_style` (cap gói). Pro: 5 domain MVP; Free: summary + selected_interest. |
| UC-INTP-S-02 | User đang ở life_map_mode (Journal mode bị chặn xem luận giải — PRD FR-05.2). | Backend truy vấn/sinh INTERPRETATION theo (domain, time_scope, scope_date) từ LIFE_MAP, dùng source_cycle dasha/transit (PRD FR-05b.6). | Render theo user pref; Pro: mọi khung × 5 domain; Free: summary + 1 lĩnh vực.; **Giới hạn chọn ngày: [-1 năm, +2 năm] từ hôm nay (device TZ)**; transit theo **timezone thiết bị** (FR-05b.7). |
| UC-INTP-S-03 | ngày trong **[-1 năm, +2 năm]** từ hôm nay (**device TZ**). | Chọn ngày bất kỳ xem luận giải | Sinh/trả INTERPRETATION; transit/dasha gắn ngày theo **timezone thiết bị** |
| UC-INTP-V-01 | user đã đăng nhập hợp lệ | Cùng engine; style + length theo user prefs. | Ghi INTERPRETATION (domain, period, interpretation_style, interpretation_length, generated_at). |