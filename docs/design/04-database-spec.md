---
type: database-spec
name: database-spec
status: draft
dependencies:
  - 01-architecture.md
  - ../srs/01-overview.md
---

# 04 — Database Spec (ERD đầy đủ)

> File **độc lập** — chứa toàn bộ ERD + data dictionary + cardinality (migrate từ erd-lifelight). Không cần mở docs-ba để đọc schema.

# ERD — Lifelight MVP

**Version:** 1.8.0
**Author:** Phuongdt1
**Last Updated:** 2026-08-03 (MVP: Synastry bản rút gọn — [CR-20260803](../change-requests/CR-20260803-synastry-feature.md))
**Description:** Entity-Relationship Diagram, Data Dictionary, Cardinality List và State Diagram cho Lifelight MVP. (v1.1: bổ sung USER_ONBOARDING, THE_PRIEST_AGENT + AI_MEMORY_CONTEXT, CALENDAR_DAY + LIFE_EVENT; làm giàu USER. v1.2: thêm state machine chuyển mode Journal→Life map và làm rõ Free→Pro. v1.3: Pro thường ≡ Pro Vệ đà ngang giá; Lifetime quota cao hơn Pro. v1.4: RECTIFICATION đổi phương án miễn phí trong cửa sổ 2 ngày từ ngày 0. v1.5: thêm INTERPRETATION — luận giải Life map theo lĩnh vực × ngày/tuần/tháng/năm, Free full khác ở style. v1.6: JOURNAL_ENTRY chuyển HARD delete (bỏ deleted_at); rule elicit — PIN khóa 3h, hoàn chat 24h, drop khóa profile mới nhất trước. v1.7: bổ sung Synastry MVP — `PROFILE` chuyển thành **profile nhẹ tái sử dụng** (cap Free 1/Pro,Lifetime 4, relation_tag optional); `SYNASTRY_REQUEST` → **`SYNASTRY_TURN`** (pool turn dùng chung, async + sealed envelope, mirror ASK_TURN); `ENTITLEMENT` đổi `synastry_monthly_quota` → `synastry_turn_pool` + `synastry_profile_cap`.) Suy ra từ [01-overview.md](../srs/01-overview.md) (FR-01→FR-15), map theo `erd-template.md` của skill `ba-erd-gen`.

> **Nguồn:** PRD v2.0. Mọi entity/attribute/quan hệ bên dưới đều truy vết được về FR trong PRD (ghi ở cột mô tả). Không có trường nào "tự bịa" — trường nào PRD chưa nói rõ được đánh dấu ở **§7 Hạng mục mở**.

---

## 1. Overview

ERD này bao phủ toàn bộ miền nghiệp vụ MVP của Lifelight:

- **Tài khoản & dữ liệu sinh** (FR-01, FR-02): `USER`, `USER_ONBOARDING`, `BIRTH_DATA`, `INTEREST`, `CONSENT`.
- **Chế độ truy cập & life map** (FR-01, FR-05): trạng thái mode nằm trên `USER` + `LIFE_MAP`.
- **Calendar & sự kiện đời sống** (FR-04, FR-07, FR-10, FR-15): `CALENDAR_DAY`, `LIFE_EVENT` — trục ngày chung để journal, cảnh báo và sự kiện cùng gắn vào.
- **Rectification** (FR-03): `RECTIFICATION_SESSION`, `RECTIFICATION_EVENT`.
- **Journal** (FR-04, FR-05): `JOURNAL_ENTRY` (gắn vào `CALENDAR_DAY`).
- **AI guide The Priest** (FR-06, FR-07): `THE_PRIEST_AGENT`, `AI_MEMORY_CONTEXT`, `ASK_SESSION`, `ASK_TURN` (Ask async + `envelope_opened_at` phong bì), `ASK_REPORT`.
- **Synastry profile nhẹ & turn** (FR-09, MVP): `PROFILE` (nhẹ, tái sử dụng), `SYNASTRY_TURN` (pool + async sealed).
- **Multi-profile đầy đủ** (FR-08, Phase 2 — không schema hóa trong MVP; xem docs-phase2).
- **Cảnh báo & lịch** (FR-10): `ALERT`, `ALERT_SCHEDULE`.
- **Lifestyle / Sự nghiệp-Tài chính** (FR-11, FR-12): `LIFESTYLE_SUGGESTION`.
- **Monetization** (FR-06, FR-13): `PACKAGE`, `SUBSCRIPTION`, `ENTITLEMENT`, `IAP_RECEIPT`, `AHA_MOMENT`. *(Wallet/pay-per-use tables not shipped in MVP.)*
- **Thông báo / consent / pháp lý** (FR-14): `CONSENT`, `NOTIFICATION`.

Các entity có **vòng đời trạng thái** (xem [07-state-machines.md](../biz-flow/07-state-machines.md)): **`USER.access_mode`** (Journal↔Life map), `SUBSCRIPTION` (Free→Pro / drop / tăng gói), `RECTIFICATION_SESSION`, `ASK_TURN`, `PROFILE`, `ALERT`, `JOURNAL_ENTRY`.

> **Cập nhật v1.1 (theo feedback):** bổ sung `USER_ONBOARDING` (lưu thông tin onboarding), `THE_PRIEST_AGENT` + `AI_MEMORY_CONTEXT` (object cho AI guide The Priest & memory RAG 30 ngày), và trục lịch `CALENDAR_DAY` + `LIFE_EVENT` để journal / sự kiện / cảnh báo cùng map vào calendar. USER được làm giàu thêm các trường hồ sơ onboarding.
>
> **Cập nhật v1.2 (theo feedback):** bổ sung **state machine §6.0 chuyển mode Journal → Life map**; làm rõ **§6.1 Free → Pro** (tăng gói), **đổi style Pro thường ↔ Pro Vệ đà ngang cấp — apply ngay** (không phải tăng/hạ), và drop Pro → Free khi hết hạn.

---

## 2. Entity-Relationship Diagram (ERD)

> [!NOTE]
> Sơ đồ dùng Mermaid.js. Xem trên GitHub/Notion để render biểu đồ.

```mermaid
erDiagram
    USER ||--|| USER_ONBOARDING : "completes"
    USER ||--o| BIRTH_DATA : "has (self)"
    USER ||--o| LIFE_MAP : "unlocks"
    USER ||--o{ INTEREST : "selects one"
    USER ||--o{ CONSENT : "grants"
    USER ||--o{ CALENDAR_DAY : "owns day"
    USER ||--o{ JOURNAL_ENTRY : "writes"
    USER ||--o{ LIFE_EVENT : "records"
    USER ||--|| AI_MEMORY_CONTEXT : "has memory"
    USER ||--o{ RECTIFICATION_SESSION : "runs"
    USER ||--o{ ASK_SESSION : "opens"
    THE_PRIEST_AGENT ||--o{ ASK_TURN : "answers"
    THE_PRIEST_AGENT ||--o{ AI_MEMORY_CONTEXT : "reads"
    AI_MEMORY_CONTEXT ||--o{ ASK_TURN : "sources"
    AI_MEMORY_CONTEXT ||--o{ JOURNAL_ENTRY : "sources (opt-in)"
    AI_MEMORY_CONTEXT ||--o{ LIFE_EVENT : "sources"
    CALENDAR_DAY ||--o{ JOURNAL_ENTRY : "groups"
    CALENDAR_DAY ||--o{ LIFE_EVENT : "groups"
    CALENDAR_DAY ||--o{ ALERT_SCHEDULE : "groups"
    USER ||--o{ PROFILE : "owns"
    USER ||--o{ ALERT : "receives"
    USER ||--o{ NOTIFICATION : "receives"
    USER ||--o{ LIFESTYLE_SUGGESTION : "sees"
    USER ||--o{ SUBSCRIPTION : "buys"
    USER ||--o| AHA_MOMENT : "gets once"

    BIRTH_DATA ||--o| LIFE_MAP : "computes"
    LIFE_MAP ||--o{ INTERPRETATION : "yields"
    USER ||--o{ INTERPRETATION : "views"
    CALENDAR_DAY ||--o{ INTERPRETATION : "for day"

    RECTIFICATION_SESSION ||--o{ RECTIFICATION_EVENT : "collects"

    ASK_SESSION ||--o{ ASK_TURN : "contains"
    ASK_TURN ||--o| ASK_REPORT : "may be reported"

    PROFILE ||--o| BIRTH_DATA : "has (other)"
    PROFILE ||--o{ SYNASTRY_TURN : "target of"
    USER ||--o{ SYNASTRY_TURN : "requests"
    PROFILE ||--o{ ALERT : "subject of"

    PACKAGE ||--o{ SUBSCRIPTION : "sold as"
    SUBSCRIPTION ||--|| ENTITLEMENT : "grants"
    SUBSCRIPTION ||--o| IAP_RECEIPT : "verified by"


    ALERT ||--o{ ALERT_SCHEDULE : "scheduled in"
    ALERT ||--o| NOTIFICATION : "pushes"

    USER {
        uuid id PK
        string email
        string auth_provider "apple | google | email (FR-01.1)"
        string password_hash "chỉ khi auth=email; policy chuẩn chung ≥8 ký tự hoa+thường+số"
        string display_name "nhập lúc onboarding"
        string gender "nullable — male|female|other|prefer_not_to_say"
        string sexual_orientation "nullable — heterosexual|homosexual|bisexual|queer|other|prefer_not_to_say"
        enum preferred_interpretation_style "digital_soulmate|beginner_friendly|poetic_storyteller|classic_jyotishi|practical_coach|warm_friend (FR-05b.5) — default beginner_friendly"
        enum preferred_interpretation_length "brief|balanced|deep (FR-05b.5) — default brief (Free) / balanced (Pro)"
        string preferred_language "i18n global (Mục 2)"
        enum access_mode "journal | life_map (FR-01)"
        boolean onboarding_completed "không được skip (FR-02.3)"
        boolean journal_ai_optin "opt-in AI đọc journal (FR-05/07)"
        string journal_pin_hash "hash PIN 6 số khóa journal - bắt buộc (FR-04.8)"
        boolean aha_consumed "aha một lần, gắn account (FR-13.8)"
        datetime last_active_at
        datetime created_at
        datetime updated_at
    }
    USER_ONBOARDING {
        uuid id PK
        uuid user_id FK
        enum entry_mode "journal | life_map (Hành trình 1/2)"
        enum selected_interest "1 of 7 (FR-02.5)"
        boolean birth_time_known "quyết định nhánh (FR-01)"
        boolean tos_accepted "FR-14.1"
        boolean finance_disclaimer_shown "FR-14.2"
        datetime completed_at
    }
    BIRTH_DATA {
        uuid id PK
        uuid owner_user_id FK "nullable if profile-owned"
        uuid owner_profile_id FK "nullable if self"
        date birth_date
        time birth_time
        string birth_city
        string timezone "derived (FR-02.2)"
        boolean time_verified "FR-01"
        datetime created_at
    }
    INTEREST {
        uuid id PK
        uuid user_id FK
        enum interest_key "1 of 7 (FR-02.5)"
        datetime created_at
    }
    LIFE_MAP {
        uuid id PK
        uuid user_id FK
        uuid birth_data_id FK
        json chart_data
        datetime computed_at
    }
    INTERPRETATION {
        uuid id PK
        uuid user_id FK
        uuid life_map_id FK
        enum domain "health | career | finance | love | family | lifestyle | spiritual (FR-05b.1; UI MVP: 5 đầu + spiritual — family/lifestyle Phase 2)"
        enum time_scope "day | week | month | year (FR-05b.2)"
        date scope_date "tham chiếu ngày/tuần/tháng/năm; biên tính theo **device TZ** (FR-05b.3/7)"
        enum interpretation_style "digital_soulmate|beginner_friendly|poetic_storyteller|classic_jyotishi|practical_coach|warm_friend (FR-05b.5)"
        enum interpretation_length "brief|balanced|deep (FR-05b.5)"
        text content "cùng dữ liệu, khác render theo style × length"
        json source_cycle "dasha/transit nền (FR-05b.6)"
        datetime generated_at
    }
    CONSENT {
        uuid id PK
        uuid user_id FK
        enum consent_type "tos | third_party | ai_journal | finance_disclaimer (FR-14)"
        boolean granted
        datetime granted_at
    }
    CALENDAR_DAY {
        uuid id PK
        uuid user_id FK
        date day "1 dòng / user / ngày"
        boolean has_journal
        boolean has_event
        boolean has_alert
    }
    JOURNAL_ENTRY {
        uuid id PK
        uuid user_id FK
        uuid calendar_day_id FK "gắn vào ngày tạo (FR-04.2)"
        text body "text only, encrypted (FR-04.1)"
        datetime entry_timestamp "auto, no backdate sang ngày khác (FR-04.2/3)"
        datetime updated_at
    }
    LIFE_EVENT {
        uuid id PK
        uuid user_id FK
        uuid calendar_day_id FK
        enum source "rectification | manual | derived"
        text description
        date event_date
        boolean ai_memory_eligible "dùng làm memory 30 ngày (FR-07.1)"
        datetime created_at
    }
    THE_PRIEST_AGENT {
        uuid id PK
        enum interpretation_style "digital_soulmate|beginner_friendly|poetic_storyteller|classic_jyotishi|practical_coach|warm_friend"
        string persona_name "The Priest"
        text system_prompt_ref "cấu hình luận giải theo style"
        boolean crisis_safe_mode "trả lời chung, hướng chuyên gia (FR-07.5)"
    }
    AI_MEMORY_CONTEXT {
        uuid id PK
        uuid user_id FK
        int window_days "tối đa 30 (FR-07.1, NFR-05.1)"
        boolean include_journal "chỉ khi opt-in (FR-07.2)"
        json cached_context "Ask + journal + life_event gần nhất"
        datetime refreshed_at
    }
    RECTIFICATION_SESSION {
        uuid id PK
        uuid user_id FK
        enum status "collecting | processing | proposed | applied | abandoned"
        boolean is_first "first free (FR-03.5)"
        int re_rect_quota_used "0 if first free (FR-03.6)"
        json time_range_limit "range giới hạn từ screening (FR-03.10)"
        json search_window "cửa sổ ≤4h ⊂ time_range_limit (FR-03.10)"
        int question_count "3–14 câu đã hỏi (FR-03.11)"
        json proposed_times "multiple options trong search_window (FR-03.3)"
        uuid selected_time_id "phương án đang áp dụng"
        datetime first_applied_at "= ngày 0 (FR-03.8)"
        date free_swap_until "hết ngày 2 theo lịch device TZ (FR-03.8/9)"
        datetime created_at
    }
    RECTIFICATION_EVENT {
        uuid id PK
        uuid session_id FK
        text event_text
        date event_date
    }
    ASK_SESSION {
        uuid id PK
        uuid user_id FK
        date session_date "grouped by day (FR-06.6)"
    }
    ASK_TURN {
        uuid id PK
        uuid session_id FK
        uuid agent_id FK "The Priest theo tier"
        uuid memory_context_id FK "ngữ cảnh dùng khi trả lời (FR-07.1)"
        string question "<=500 chars — thư tâm sự Ask (FR-06.1)"
        text answer
        enum status "pending | answered | failed | refunded (FR-06.11)"
        enum billed_by "free_quota (MVP hard limits only)"
        int re_rect_quota_used
        datetime envelope_opened_at "null = sealed letter; set khi user mở phong bì (S-03-02)"
        datetime created_at
        datetime answered_at
    }
    ASK_REPORT {
        uuid id PK
        uuid chat_turn_id FK
        text reason "FR-07.3"
        datetime created_at
    }
    PROFILE {
        uuid id PK
        uuid user_id FK
        string display_name
        enum relation_tag "optional, không bắt buộc ở bản nhẹ MVP (FR-09.1) — Phase 2 multi-profile mới bắt buộc (FR-08.3)"
        enum status "active | locked (locked khi drop Pro/Lifetime vượt cap — FR-09.8); không cho xóa/sửa"
        datetime created_at
    }
    SYNASTRY_TURN {
        uuid id PK
        uuid user_id FK
        uuid profile_id FK "person B/C/D... so sánh"
        enum compatibility_type "love | friendship | partnership (FR-09.3)"
        text result_text "detailed text, no % (FR-09.5); Free: nội dung ẩn bớt (FR-09.6)"
        enum status "pending | answered_sealed | answered_opened | failed | refunded (mirror ASK_TURN §4 state machine)"
        enum billed_by "synastry_turn_pool (FR-09.2) — tracking riêng, không trừ ASK quota"
        datetime envelope_opened_at "null = sealed; set khi user mở phong bì (S-10-02)"
        boolean content_locked "true khi bị khóa do drop Pro/Lifetime (FR-09.8); không xóa result_text"
        datetime created_at
        datetime answered_at
    }
    ALERT {
        uuid id PK
        uuid user_id FK
        uuid profile_id FK "nullable = self (FR-10.2)"
        enum type "fortune | health (FR-10.1)"
        string summary "push shows summary only (FR-10.4)"
        text detail "free to view (FR-10.6)"
        datetime event_at
        enum status "scheduled | pushed | viewed"
    }
    ALERT_SCHEDULE {
        uuid id PK
        uuid alert_id FK
        uuid calendar_day_id FK "gắn vào lịch chung (FR-10.8)"
        date scheduled_date "calendar of upcoming (FR-10.8)"
    }
    LIFESTYLE_SUGGESTION {
        uuid id PK
        uuid user_id FK
        enum tier "generic (free) | personalized (pro) (FR-11.2/3)"
        text content "expert-approved (FR-11.6)"
        uuid linked_alert_id FK "nullable (FR-11.5)"
    }
    PACKAGE {
        uuid id PK
        enum kind "pro_monthly | pro_yearly | lifetime (FR-13.4)"
        enum style "pro_regular | pro_vedic - NGANG GIÁ (FR-13.5)"
        decimal price "pro_regular == pro_vedic cùng kind"
        string currency
    }
    SUBSCRIPTION {
        uuid id PK
        uuid user_id FK
        uuid package_id FK
        enum status "active | expired | downgraded (FR-13.7)"
        datetime start_at
        datetime expire_at "null for lifetime"
        datetime created_at
    }
    ENTITLEMENT {
        uuid id PK
        uuid subscription_id FK
        enum tier "free | pro_regular | pro_vedic | lifetime"
        int profile_slots "0 free / 5 pro / 8 lifetime — multi-profile đầy đủ (FR-08.1, Phase 2)"
        int chat_daily_quota "1 free / 3 pro / 10 lifetime (FR-06.7/8)"
        int synastry_turn_pool "1 free (lifetime, không renew) / 4 pro / 4 lifetime — cộng dồn +4/yearly renew hoặc Lifetime mốc năm, không trần (FR-09.2/4)"
        int synastry_profile_cap "1 free / 4 pro / 4 lifetime (FR-09.1)"
        int rectification_monthly_quota "0 free / 1 pro / 3 lifetime (FR-03.6)"
        datetime updated_at
    }
    IAP_RECEIPT {
        uuid id PK
        uuid user_id FK
        enum product_type "subscription | lifetime | subscription | lifetime (FR-13.4)"
        string store "apple | google"
        string receipt_token
        datetime verified_at
    }
    AHA_MOMENT {
        uuid id PK
        uuid user_id FK
        text content "one-time, self-focused (FR-13.8)"
        datetime issued_at
    }
    NOTIFICATION {
        uuid id PK
        uuid user_id FK
        enum channel "push | in_app"
        enum category "alert | career_finance | system (FR-10/12/14)"
        string message
        datetime sent_at
    }
```

---

## 3. Data Dictionary

*Chỉ mô tả các thực thể trọng tâm; các bảng con (RECTIFICATION_EVENT, ASK_REPORT, ALERT_SCHEDULE, NOTIFICATION) đã đủ rõ trong khối ERD ở §2.*

### 3.1. USER
- **Mô tả:** Chủ tài khoản. Giữ hồ sơ cơ bản (nhập lúc onboarding), trạng thái chế độ truy cập và các cờ opt-in/aha/onboarding. Bám FR-01, FR-02.
- **Attributes:**

| Attribute | Data Type | Key | Required | Description |
| :--- | :--- | :--- | :--- | :--- |
| `id` | uuid | PK | Yes | Định danh tài khoản |
| `email` | string | | Yes | Đăng nhập (FR-01.1) |
| `auth_provider` | string | | Yes | apple / google / email |
| `display_name` | string | | Yes | Tên hiển thị nhập lúc onboarding |
| `gender` | string | | No | Tùy chọn khi onboarding: `male` · `female` · `other` · `prefer_not_to_say` |
| `sexual_orientation` | string | | No | Tùy chọn khi onboarding: `heterosexual` · `homosexual` · `bisexual` · `queer` · `other` · `prefer_not_to_say` |
| `preferred_language` | string | | Yes | App global đa ngôn ngữ (Mục 2) |
| `access_mode` | enum | | Yes | `journal_mode` / `life_map_mode` (FR-01.2/3) |
| `onboarding_completed` | boolean | | Yes | User không được skip onboarding (FR-02.3) |
| `journal_ai_optin` | boolean | | Yes | Cho AI đọc journal — mặc định false (FR-05.5, FR-07.2) |
| `password_hash` | string | | No | Chỉ khi `auth_provider=email`. Policy chuẩn chung: ≥8 ký tự gồm hoa+thường+số |
| `journal_pin_hash` | string | | Yes | Hash mã PIN **6 chữ số** khóa journal — **bắt buộc** đặt lần đầu (FR-04.8); nhập mỗi session (FR-04.9) |
| `aha_consumed` | boolean | | Yes | Đã dùng aha moment một lần chưa (FR-13.8) |
| `last_active_at` | datetime | | No | Phục vụ DAU/MAU (Mục 3.1) |
| `created_at` / `updated_at` | datetime | | Yes | Audit |

### 3.1b. USER_ONBOARDING
- **Mô tả:** Chụp lại các lựa chọn của user trong luồng onboarding (nhánh mode, mối quan tâm, consent hiển thị). Tách khỏi USER để giữ USER gọn và lưu vết quá trình onboarding. Bám FR-02, FR-14.
- **Attributes:**

| Attribute | Data Type | Key | Required | Description |
| :--- | :--- | :--- | :--- | :--- |
| `id` | uuid | PK | Yes | |
| `user_id` | uuid | FK | Yes | 1:1 với USER |
| `entry_mode` | enum | | Yes | `journal` / `life_map` — nhánh sau onboarding (Hành trình 1/2) |
| `selected_interest` | enum | | Yes | Đúng 1 trong 7 mối quan tâm (FR-02.5) |
| `birth_time_known` | boolean | | Yes | Có giờ sinh chính xác không → quyết định nhánh (FR-01) |
| `tos_accepted` | boolean | | Yes | Chấp nhận T&C + disclaimer (FR-14.1) |
| `finance_disclaimer_shown` | boolean | | Yes | Đã hiển thị disclaimer tài chính (FR-14.2) |
| `completed_at` | datetime | | Yes | Mốc hoàn thành onboarding |

### 3.1c. THE_PRIEST_AGENT & AI_MEMORY_CONTEXT (The Priest)
- **THE_PRIEST_AGENT:** cấu hình AI guide theo **(interpretation_style × interpretation_length)** — glossary; có `crisis_safe_mode` (FR-07.5). Mỗi ASK_TURN trỏ tới agent tương ứng prefs user (sau cap độ dài theo gói).
- **AI_MEMORY_CONTEXT:** kho ngữ cảnh RAG per-user, cửa sổ tối đa **30 ngày** (FR-07.1, NFR-05.1), tổng hợp từ ASK_TURN + LIFE_EVENT + JOURNAL_ENTRY (**journal chỉ khi `include_journal = true` / opt-in** — FR-07.2). ASK_TURN lưu `memory_context_id` đã dùng để trả lời (truy vết ngữ cảnh).

### 3.1d. CALENDAR_DAY & LIFE_EVENT (trục lịch)
- **CALENDAR_DAY:** một dòng cho mỗi (user × ngày), là **trục chung** để journal, sự kiện và cảnh báo cùng gắn theo ngày → phục vụ màn lịch (FR-10.8) và ghim timeline tương lai (FR-15.1). Các cờ `has_journal/has_event/has_alert` để render nhanh dấu trên lịch.
- **LIFE_EVENT:** sự kiện đời sống của user. `source`: `rectification` (nhập lúc rectification — FR-03.2), `manual`, hoặc `derived`. `ai_memory_eligible` đánh dấu sự kiện được AI dùng làm memory (FR-07.1). JOURNAL_ENTRY **không backdate** sang ngày sự kiện khác (FR-04.3) — muốn ghi ngày khác thì tạo LIFE_EVENT, không sửa timestamp journal.

### 3.1e. INTERPRETATION (luận giải Life map theo lĩnh vực & thời gian)
- **Mô tả:** một mảnh luận giải cho tổ hợp **(lĩnh vực × khung thời gian × style × length)**. Ví dụ: "sự nghiệp — tháng này — `practical_coach` × `balanced`".
- **domain:** health/career/finance/love/family/lifestyle/spiritual (FR-05b.1).
- **time_scope:** `day | week | month | year`; `scope_date` chọn ngày bất kỳ (FR-05b.3); biên ngày theo **device TZ** (FR-05b.7).
- **interpretation_style:** cách trình bày (6 style — glossary). Từ `USER.preferred_interpretation_style`.
- **interpretation_length:** độ dài nội dung (3 — glossary). Từ `USER.preferred_interpretation_length` sau cap gói (Free → `brief`).
- **source_cycle:** dữ liệu dasha/transit nền dùng để sinh luận giải (FR-05b.6); có thể liên kết ALERT / LIFESTYLE_SUGGESTION.

### 3.2. BIRTH_DATA
- **Mô tả:** Dữ liệu sinh của user chính hoặc của một PROFILE. `time_verified` quyết định mở khóa life map. Bám FR-01/02, FR-08.2.
- **Attributes:**

| Attribute | Data Type | Key | Required | Description |
| :--- | :--- | :--- | :--- | :--- |
| `id` | uuid | PK | Yes | |
| `owner_user_id` | uuid | FK | No | Có giá trị nếu là dữ liệu sinh của user chính |
| `owner_profile_id` | uuid | FK | No | Có giá trị nếu thuộc PROFILE (loại trừ lẫn nhau với trên) |
| `birth_date` | date | | Yes | |
| `birth_time` | time | | No | Bắt buộc với profile (FR-08.2); user có thể chưa có → journal mode |
| `birth_city` | string | | Yes | Nhập qua autocomplete (FR-02.1) |
| `timezone` | string | | Yes | Suy tự động (FR-02.2) |
| `time_verified` | boolean | | Yes | Cờ mở khóa chiêm tinh (FR-01) |

> **Ràng buộc:** đúng một trong `owner_user_id` / `owner_profile_id` khác null (XOR). Dữ liệu sinh user chính **không sửa sau onboarding** (FR-02.4).

### 3.3. SUBSCRIPTION
- **Mô tả:** Lần mua một PACKAGE. Vòng đời quyết định tier hiện hành; hết hạn → hạ Free ngay (FR-13.7). Xem [state machine SUBSCRIPTION](../biz-flow/07-state-machines.md#2-subscription--freepro-đổi-style-drop).
- **Attributes:**

| Attribute | Data Type | Key | Required | Description |
| :--- | :--- | :--- | :--- | :--- |
| `id` | uuid | PK | Yes | |
| `user_id` | uuid | FK | Yes | |
| `package_id` | uuid | FK | Yes | Trỏ tới PACKAGE (style + kỳ hạn) |
| `status` | enum | | Yes | `active` / `expired` / `downgraded` |
| `expire_at` | datetime | | No | Null cho lifetime |

### 3.4. Wallet / pay-per-use (not in MVP schema)

> Wallet / pay-per-use ledger tables **not shipped in MVP** — quota enforced via `ENTITLEMENT` hard caps only.


### 3.5. ENTITLEMENT
- **Mô tả:** Quyền lợi cụ thể suy ra từ SUBSCRIPTION đang active (hoặc Free mặc định). Là nguồn số cho permission matrix (Wave 1).
- **Số theo tier (đã chốt 2026-07-02; Synastry cập nhật 2026-08-03 theo CR-20260803):**

| Quota | Free | Pro (thường/Vệ đà) | Lifetime | FR |
|---|:-:|:-:|:-:|---|
| `chat_daily_quota` | 1 | 3 | **10** | FR-06.7/8 |
| `profile_slots` (multi-profile đầy đủ, Phase 2) | 0 | 5 | **8** | FR-08.1 |
| `synastry_turn_pool` (dùng chung, không theo tháng) | 1 *(1 lần, cả đời)* | 4 *(+4/yearly renew)* | 4 *(+4/mốc năm, = Pro)* | FR-09.2/4 |
| `synastry_profile_cap` | 1 | 4 | 4 *(= Pro)* | FR-09.1 |
| `rectification_monthly_quota` | 0 | 1 | **3** | FR-03.6 |

> **Pro thường ≡ Pro Vệ đà** — ngang giá & ngang entitlement, chỉ khác style nội dung. **Lifetime cao hơn Pro** ở chat/profile_slots/rectification, nhưng **Lifetime = Pro** ở Synastry (turn pool & profile cap) — đã chốt qua CR-20260803.

---

## 4. Relationships Specification (Cardinality List)

| Entity A | Relation | Entity B | Cardinality | Business Rule / Nguồn |
| :--- | :--- | :--- | :--- | :--- |
| USER | completes | USER_ONBOARDING | 1 : 1 | Mỗi user một bản ghi onboarding; không được skip (FR-02.3) |
| USER | has self | BIRTH_DATA | 1 : 0..1 | User có tối đa 1 dữ liệu sinh của chính mình; có thể chưa có → journal mode (FR-01) |
| USER | unlocks | LIFE_MAP | 1 : 0..1 | Chỉ tính khi `time_verified = true` (FR-01) |
| LIFE_MAP | yields | INTERPRETATION | 1 : N | Luận giải theo lĩnh vực × khung thời gian (FR-05b) |
| USER | views | INTERPRETATION | 1 : N | Free full lĩnh vực/khung; khác ở style (FR-05b.4/5) |
| CALENDAR_DAY | for day | INTERPRETATION | 1 : N | Luận giải gắn ngày khi xem theo ngày / chọn ngày bất kỳ (FR-05b.3) |
| USER | selects | INTEREST | 1 : 1 | Chọn đúng 1 trong 7 mối quan tâm (FR-02.5) |
| USER | grants | CONSENT | 1 : N | Nhiều loại consent: ToS, bên thứ ba, AI journal, finance (FR-14) |
| USER | owns day | CALENDAR_DAY | 1 : N | Trục lịch chung; 1 dòng / user / ngày (FR-10.8) |
| CALENDAR_DAY | groups | JOURNAL_ENTRY | 1 : N | Journal gắn vào ngày tạo (FR-04.2) |
| CALENDAR_DAY | groups | LIFE_EVENT | 1 : N | Sự kiện đời sống gắn theo ngày |
| CALENDAR_DAY | groups | ALERT_SCHEDULE | 1 : N | Cảnh báo cũng hiển thị trên cùng lịch (FR-10.8) |
| USER | writes | JOURNAL_ENTRY | 1 : N | Journal chỉ thuộc chủ tài khoản (FR-04.7) |
| USER | records | LIFE_EVENT | 1 : N | Nguồn sự kiện cho memory 30 ngày (FR-07.1) |
| USER | has memory | AI_MEMORY_CONTEXT | 1 : 1 | Kho ngữ cảnh RAG per-user, cửa sổ ≤30 ngày (FR-07.1) |
| THE_PRIEST_AGENT | answers | ASK_TURN | 1 : N | Agent theo tier trả lời các lượt Ask (FR-06) |
| AI_MEMORY_CONTEXT | sources | JOURNAL_ENTRY / LIFE_EVENT / ASK_TURN | 1 : N | Chỉ gồm journal khi opt-in (FR-07.2) |
| USER | runs | RECTIFICATION_SESSION | 1 : N | Lần đầu free vĩnh viễn; re-rect hard cap theo tháng (FR-03.5/6) |
| RECTIFICATION_SESSION | collects | RECTIFICATION_EVENT | 1 : N | Nhiều sự kiện đời sống nhập vào (FR-03.2) |
| USER | opens | ASK_SESSION | 1 : N | |
| ASK_SESSION | contains | ASK_TURN | 1 : N | 1 hỏi hợp lệ + 1 trả lời = 1 lượt (FR-06.2) |
| ASK_TURN | reported by | ASK_REPORT | 1 : 0..1 | Cho phép report câu trả lời (FR-07.3) |
| USER | owns | PROFILE | 1 : 0..4 | Profile nhẹ Synastry: Free 1, Pro/Lifetime 4 (FR-09.1); multi-profile đầy đủ 5/8 slot → Phase 2 (FR-08.1/7) |
| PROFILE | has other | BIRTH_DATA | 1 : 1 | Mỗi profile bắt buộc đủ ngày-giờ-nơi sinh (FR-09.1) |
| USER | requests | SYNASTRY_TURN | 1 : N | Pool dùng chung: Free 1 (cả đời), Pro/Lifetime 4 (+4/yearly renew, không trần) (FR-09.2/4) |
| PROFILE | target of | SYNASTRY_TURN | 1 : N | Synastry cho 3 loại tương hợp: Love/Friendship/Partnership (FR-09.3) |
| USER | receives | ALERT | 1 : N | Pro nhận cảnh báo chủ động (FR-10.1) |
| PROFILE | subject of | ALERT | 1 : N | Cảnh báo áp dụng cả hồ sơ người thân (FR-10.2) |
| ALERT | scheduled in | ALERT_SCHEDULE | 1 : N | Lịch các mốc sắp tới (FR-10.8) |
| ALERT | pushes | NOTIFICATION | 1 : 0..1 | Push tóm tắt, mở màn cảnh báo riêng (FR-10.4/5) |
| PACKAGE | sold as | SUBSCRIPTION | 1 : N | Gói lifetime tách theo style; Pro thường & Pro Vệ đà **ngang giá** (FR-13.5) |
| SUBSCRIPTION | grants | ENTITLEMENT | 1 : 1 | Quyền lợi suy từ gói active |
| SUBSCRIPTION | verified by | IAP_RECEIPT | 1 : 0..1 | IAP cho subscription/lifetime (FR-13, mobile req) |
| USER | sees | LIFESTYLE_SUGGESTION | 1 : N | Free generic / Pro personalized (FR-11) |
| USER | gets once | AHA_MOMENT | 1 : 0..1 | Một lần, gắn tài khoản, không reset khi cài lại (FR-13.8) |

---

## 5. Metadata / Notes

- **Naming:** entity SCREAMING_SNAKE, attribute snake_case; PK `id` uuid; FK `<entity>_id`.
- **Audit fields:** `created_at` / `updated_at` cho mọi entity chính.
- **Xóa dữ liệu:** `JOURNAL_ENTRY` dùng **HARD DELETE** (xóa vĩnh viễn, không undo — đã chốt). PROFILE **không** cho xóa/sửa (kế thừa FR-08.5) — khi drop Pro/Lifetime chỉ **khóa truy cập** (`status=locked`), không xóa. USER xóa tài khoản → hard delete dữ liệu cá nhân (GDPR/CCPA).
- **Mã hóa:** `BIRTH_DATA`, `JOURNAL_ENTRY` mã hóa khi lưu cloud (NFR-01.1).
- **Lưu trữ:** ASK_TURN giữ ngữ cảnh 30 ngày (NFR-05.1); JOURNAL_ENTRY giữ đến khi user xóa (NFR-05.2); SYNASTRY_TURN giữ vĩnh viễn kể cả khi `content_locked=true` (không xóa, chỉ ẩn khi render).
- **Không lưu lịch sử version giờ sinh** cho user xem (FR-03.7) → RECTIFICATION_SESSION chỉ giữ `proposed_times` của phiên, không versioning `BIRTH_DATA`.

---

## 6. State Diagram

> **Đã tách sang** [`biz-flow/07-state-machines.md`](../biz-flow/07-state-machines.md) — máy trạng thái đầy đủ (USER.access_mode, SUBSCRIPTION, RECTIFICATION_SESSION, ASK_TURN, PROFILE, ALERT, JOURNAL_ENTRY). Tài liệu bắt buộc PREFLIGHT #4.

Các entity có vòng đời: **`USER.access_mode`**, `SUBSCRIPTION`, `RECTIFICATION_SESSION`, `ASK_TURN`, `PROFILE`, `ALERT`, `JOURNAL_ENTRY` — xem [07-state-machines.md](../biz-flow/07-state-machines.md).

---

## 7. Hạng mục mở (cần stakeholder xác nhận)

Các điểm PRD §11 để mở — **chưa đưa số cụ thể vào ERD, chờ chốt:**

1. ~~Số sự kiện tối thiểu cho rectification~~ → **đã chốt:** `question_count` **3–14**; engine `search_window` **≤4h** ⊂ `time_range_limit` (FR-03.10/11).
2. Định dạng & độ chính xác nhập `birth_time`.
3. Dạng hiển thị / cấu trúc `LIFE_MAP.chart_data` (json còn để mở).
4. Pay-per-use pricing deferred — out of MVP scope.
5. Profile slot / synastry overage pricing — Phase 2 (multi-profile đầy đủ).
6. `SYNASTRY_TURN` là entity tách riêng (đã chốt trong CR-20260803 §5C — quyết định implement) hay có thể gộp `ASK_TURN` ở mức code — cần xác nhận final trước khi backend hiện thực.
7. Rule khóa profile khi Free downgrade còn >1 profile — áp dụng "khóa mới nhất trước", cần xác nhận trước rectification chi tiết.
8. Lifetime `synastry_profile_cap` giả định = Pro (4) — chưa xác nhận riêng biệt.

---

## Change Log

| Date | Change | Requester | Approver | CR |
|---|---|---|---|---|
| 2026-08-03 | Đổi `PROFILE` thành bản nhẹ tái sử dụng (Synastry MVP); thay `SYNASTRY_REQUEST` bằng `SYNASTRY_TURN` (pool + async sealed, mirror ASK_TURN); `ENTITLEMENT` đổi `synastry_monthly_quota` → `synastry_turn_pool` + `synastry_profile_cap` | Phuongdt1 | Phuongdt1 | [CR-20260803-synastry-feature](../change-requests/CR-20260803-synastry-feature.md) |
