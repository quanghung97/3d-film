---
type: user-story
name: onboarding-birth-data
status: draft
dependencies:
  - ../04-features/F02-onboarding-birth-data.md
  - ../04-features/F01-auth.md
---

> User story **độc lập** — map 1:1 với **F02** · BF-01 · Auth trước đó → [01-auth.md](01-auth.md) (BF-00).

# User Story — US-ONBD-01: Onboarding & dữ liệu sinh (phân nhánh mode)

**Version:** 1.0.0
**Author:** Phuongdt1
**Last Updated:** 2026-07-22
**Nguồn:** UC-USER-C-03, UC-BIRT-C-01/02, V-01 · [business rules](../15-usecase-rules.md) · [ERD USER/USER_ONBOARDING/BIRTH_DATA](../../design/04-database-spec.md)

> Case ngách: **không được skip** · dữ liệu sinh **immutable sau onboarding** · phân nhánh Journal vs Life map theo giờ sinh · aha moment 1 lần · consent bắt buộc.

## 1. Mô tả chung

**Là** user mới (đã đăng nhập), **tôi muốn** hoàn thành onboarding và nhập dữ liệu sinh, **để** vào đúng chế độ (Journal/Life map) và nhận aha moment.

- Không được skip onboarding (FR-02.3). Nhập tên (bắt buộc); **có thể** chọn giới tính và xu hướng tính dục (tùy chọn).
- Nhập nơi sinh (autocomplete → timezone), ngày/giờ sinh.
- Chọn mối quan tâm ưu tiên. **Chọn style (6) + độ dài (3)** — B8a/B8b. Chấp nhận T&C + disclaimer.
- Có giờ sinh → Life map + aha moment; không có → Journal mode.
- Dữ liệu sinh **không sửa** sau onboarding (FR-02.4).

## 2. Màn hình

| Màn | Vai trò |
|---|---|
| Onboarding carousel | Giới thiệu (không skip flow) |
| Nhập hồ sơ (B4) | Tên + giới tính + xu hướng tính dục (tùy chọn) |
| Nhập nơi/ngày/giờ sinh | Thu thập dữ liệu sinh |
| Chọn mối quan tâm | 1 ưu tiên |
| Style luận giải (B8a) | Radio 6 style — mặc định `beginner_friendly` |
| Độ dài luận giải (B8b) | Segmented brief/balanced/deep — Free 🔒 balanced/deep |
| T&C + disclaimer | Consent |

## 3. Mô tả màn hình chi tiết

| Control | Loại | Logic hiển thị / Ràng buộc |
|---|---|---|
| Tên hiển thị | TextInput | Bắt buộc |
| Giới tính | Dropdown | Nam / Nữ / Khác / Không muốn nêu — **tùy chọn** |
| Xu hướng tính dục | Dropdown | Dị tính / Đồng tính / Song tính / Queer / Khác / Không muốn nêu — **tùy chọn** |
| Ô nơi sinh | Autocomplete | Gợi ý thành phố; suy timezone tự động |
| Câu hỏi biết giờ sinh | Choice | "Có biết chắc giờ sinh?" — Không → auto Journal mode |
| Ngày sinh | DatePicker | Bắt buộc |
| Giờ sinh | TimePicker | Chỉ hiện khi chọn "Có" — quyết định nhánh mode |
| Chọn mối quan tâm | ChipGroup | Chọn ưu tiên nhất (danh sách khơi gợi) |
| Style luận giải (B8a) | Radio list | 6 style; mặc định `beginner_friendly` |
| Độ dài (B8b) | Segmented | brief/balanced/deep; Free 🔒 balanced/deep |
| Checkbox T&C | Checkbox | Bắt buộc tick để tiếp tục |
| Nút Tiếp tục | Button | Không có nút Skip toàn luồng |

## 4. Sequence Diagram

```mermaid
sequenceDiagram
    actor U as User mới
    participant FE as Mobile App
    participant BE as Backend
    participant DB as DB
    participant AS as Astrology Engine

    U->>FE: Nhập tên; (tùy chọn) giới tính, xu hướng tính dục
    U->>FE: Nhập nơi sinh
    FE->>BE: Autocomplete + suy timezone
    U->>FE: Nhập ngày (+giờ) sinh, chọn mối quan tâm, chọn style+độ dài, tick T&C
    FE->>BE: POST /onboarding/complete
    BE->>DB: USER (preferred_interpretation_style, preferred_interpretation_length), USER_ONBOARDING, BIRTH_DATA, INTEREST, CONSENT
    alt Có giờ sinh chính xác
        BE->>AS: Tính life map
        BE->>DB: access_mode=life_map, LIFE_MAP
        BE-->>FE: Vào Home + aha moment Free
    else Không giờ sinh
        BE->>DB: access_mode=journal
        BE-->>FE: Vào Journal mode (CTA rectification)
    end
```

## 5. Danh sách API liên quan

| API | Mô tả |
|---|---|
| `GET /places/autocomplete` | Gợi ý thành phố + timezone |
| `POST /onboarding/complete` | Lưu onboarding + dữ liệu sinh + consent, phân nhánh mode |
| `GET /birth-data` | Xem dữ liệu sinh (read-only) |

## 6. Acceptance Criteria

### 6.1 Rule-based

| Mã rule | API | Tên rule | Mô tả rule cụ thể | Lỗi thông báo/Xử lý |
|---|---|---|---|---|
| R-01 | `POST /onboarding/complete` | Không skip | Bắt buộc hoàn thành mọi bước | VAL-001 nếu thiếu bước |
| R-02 | `GET /places/autocomplete` | Suy timezone | Tự suy từ thành phố chọn | — |
| R-03 | `POST /onboarding/complete` | Consent bắt buộc | Phải tick T&C + disclaimer | VAL-001 nếu chưa tick |
| R-04 | `POST /onboarding/complete` | Phân nhánh mode | Có giờ sinh → life_map; không → journal | — |
| R-05 | `GET /birth-data` | Immutable | Không sửa dữ liệu sinh sau onboarding | AUTH-003 nếu cố sửa |
| R-06 | `POST /onboarding/complete` | Aha 1 lần | Chỉ phát aha moment 1 lần, gắn account | — |
| R-07 | `POST /onboarding/complete` | Hồ sơ tùy chọn | gender, sexual_orientation nullable; bỏ qua OK | VAL-001 nếu giá trị ngoài enum |

### 6.2 Scenario-based

| ID | Given | When | Then |
|---|---|---|---|
| AC-S01 | User mới | Cố skip onboarding | Không có đường skip; bị chặn |
| AC-S02 | Chọn "Có biết giờ sinh" + nhập đủ | Hoàn thành | Vào Life map + aha moment |
| AC-S03 | Chọn "Không chắc giờ sinh" | Tiếp tục | **Auto Journal mode**, chỉ nhập ngày sinh |
| AC-S04 | Chưa tick T&C | Bấm tiếp tục | Bị chặn |
| AC-S05 | Đã onboarding xong | Cố sửa dữ liệu sinh | Bị chặn (immutable) |
| AC-S06 | Đã nhận aha moment | Mở lại Home | Không phát aha lần 2 |
| AC-S07 | B4 — bỏ trống giới tính & xu hướng | Bấm tiếp tục | Cho phép; lưu null |
| AC-S08 | B4 — chọn Nam + Dị tính | Hoàn thành onboarding | USER.gender=male, sexual_orientation=heterosexual |
| AC-S09 | B4 — gửi giá trị enum lạ | POST complete | VAL-001 |
| AC-S10 | Ở màn giới thiệu gói | Bấm "Nâng cấp Pro" | Mua Pro qua IAP; paywall chỉ nói Pro 2 style |

### 6.3 UC traceability (sync từ usecase-rules v1.2.0 — MVP only, Phase 2 UC → docs-phase2)

| ID | Given | When | Then |
|---|---|---|---|
| UC-BIRT-C-01 | User đang trong luồng onboarding, chưa có BIRTH_DATA self. | Autocomplete thành phố → suy timezone tự động (FR-02.2). INSERT BIRTH_DATA (owner_user_id) với birth_date bắt buộc, birth_time tùy chọn (quyết định nhánh mode), birth_city + timezone. | Dữ liệu mã hóa khi lưu (NFR-01.1). Set time_verified=true nếu có giờ sinh chính xác; false nếu chưa (→ journal mode).; **Immutable sau onboarding:** không cho UPDATE birth_date/birth_time/birth_city sau khi hoàn thành onboarding (FR-02.4). Cách duy nhất đổi giờ sinh là qua rectification. |
| UC-BIRT-C-02 | user đã đăng nhập hợp lệ | READ BIRTH_DATA self — hiển thị ngày/giờ/nơi sinh, timezone (read-only). | **Không** có nút Sửa — immutable sau onboarding.; lỗi AUTH-003 — cố sửa qua API |
| UC-BIRT-V-01 | user đã đăng nhập hợp lệ | Gọi Astrology Engine (out of scope SRS) tính lá số; lưu LIFE_MAP snapshot. | Cần `time_verified=true`.; lỗi SRV-001 — engine lỗi |
| UC-USER-C-03 | User đã đăng nhập; đang trong luồng onboarding (chưa hoàn thành). | Ghi USER (display_name, **gender**, **sexual_orientation**, preferred_language) + USER_ONBOARDING (entry_mode, selected_interest, birth_time_known, tos_accepted, finance_disclaimer_shown, completed_at) và INSERT BIRTH_DATA + INTEREST + CONSENT trong 1 transaction. | Set USER.onboarding_completed=true. Không cho skip bất kỳ bước bắt buộc nào (PRD FR-02.3).; **Màn hỏi "có biết chắc giờ sinh không?":** nếu user chọn "không chắc" → birth_time_known=false → **auto journal_mode** (không nhập giờ sinh). Nếu "có" → nhập giờ → life_map_mode.; Phân nhánh access_mode: có giờ sinh chính xác → life_map_mode + tính LIFE_MAP + phát aha moment (một lần); không có → journal_mode. |
| UC-USER-J-01 | AHA_MOMENT record vừa được mark viewed. | Cập nhật `USER.aha_consumed=true` (idempotent). | Không cho phép reset về false qua cài lại app — chỉ đọc từ server theo account.; lỗi JOB-001 — lỗi ghi DB |
| UC-USER-V-01 | User đã hoàn thành onboarding với `birth_time_known=true` (hoặc rectification Applied). | Backend gọi engine + LLM sinh luận giải **về chính user**, nhắm mối quan tâm đã chọn; style theo tier Free (ngắn gọn, không thuật ngữ). | Ghi `AHA_MOMENT` (viewed_at, interest_id); set `aha_consumed=true` (UC-USER-J-01).; **Không reset** khi cài lại app / đổi máy — gắn account (FR-13.8). |
| UC-USER-W-01 | user đã đăng nhập hợp lệ | Set `access_mode=journal`; Home hiển thị CTA Rectification cố định. | Journal + Ask + lịch journal **mở**; Life map / luận giải chiêm tinh **khóa** (AUTH-003). |
| UC-USER-W-02 | user đã đăng nhập hợp lệ | Set `access_mode=life_map`; mở tab Life map, interpretation, alerts (Pro). | Chuyển **một chiều** trong MVP: không hạ về Journal sau khi đã unlock (journal entry cũ giữ nguyên).; lỗi SRV-001 — lỗi tính LIFE_MAP khi apply |