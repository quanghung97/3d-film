---
id: DOC-EVENT-LIFELIGHT-SRS
type: event-tracking
status: draft
dependencies:
  - 01-overview.md
  - 10-notifications.md
---

# Event Tracking & Funnel KPIs — Lifelight MVP

> Tài liệu bắt buộc PREFLIGHT #7. File **độc lập** — đủ 5 sheet (migrate từ event-tracking-plan-lifelight).

**Version:** 1.0.0  
**Last Updated:** 2026-07-22  
**Nguồn:** [13-usecase-list.md](13-usecase-list.md) · [03-user-journey.md](../biz-flow/03-user-journey.md) · [03-user-stories/](03-user-stories/) · [01-overview.md](01-overview.md) §5/§12

> **PREFLIGHT GATE #7** — đủ 5 sheet; Funnel KPI có formula tham chiếu Sheet 1; target = `track` khi PRD chưa chốt số (không bịa baseline).

---

> **Phase 2 events:** `profile_*`, `synastry_*`, `lifestyle_view` — xem [docs-phase2/00-readme.md](../docs-phase2/00-readme.md). `career_finance_view` → MVP (FR-12).

## Sheet 1 — Event Tracking

| # | Event name | Trigger | Key parameters | UC / Feature | Loại |
|:-:|:--|:--|:--|:--|:--|
| 1 | `sign_up` | Đăng ký thành công | `method` (apple/google/email) | 1.1 | log_event |
| 2 | `login` | Đăng nhập thành công | `method` | 1.2 | log_event |
| 3 | `onboarding_step_complete` | Hoàn thành từng bước onboarding | `step_name`, `has_birth_time` (bool) | 2.1–2.6 · [[US-ONBD-01]] | log_event |
| 4 | `onboarding_complete` | Kết thúc onboarding → Home | `mode` (journal/life_map), `interest` | 2.1 · Journey §0 | log_event |
| 5 | `consent_accepted` | Tick T&C + disclaimer | `consent_version` | 2.6 · FR-14 | log_event |
| 6 | `aha_moment_viewed` | Xem aha moment Free (1 lần) | `interest`, `account_id` | 9.7 · FR-13.8 | log_event |
| 7 | `journal_pin_set` | Đặt PIN 6 số lần đầu | — | 4.7 · [[US-JOUR-01]] | log_event |
| 8 | `journal_unlock` | Mở khóa journal bằng PIN | `success` (bool), `fail_count` | 4.8 | log_event |
| 9 | `journal_locked_3h` | Sai PIN 3 lần → khóa 3h | — | 4.8 · AUTH-004 | log_event |
| 10 | `journal_entry_create` | Tạo entry | `entry_id` | 4.1 | log_event |
| 11 | `journal_entry_update` | Sửa entry | `entry_id` | 4.3 | log_event |
| 12 | `journal_entry_delete` | Xóa entry (hard) | `entry_id` | 4.4 | log_event |
| 13 | `ai_journal_opt_in_change` | Bật/tắt AI đọc journal | `opt_in` (bool) | 4.6 · FR-07.2 | log_event |
| 14 | `rectification_start` | Bắt đầu rectify từ Home | `attempt` (1 / 2+), `billed_by` (quota_only) | 3.1/3.7 · [[US-RECT-01]] | log_event |
| 15 | `rectification_options_ready` | AI trả phương án giờ sinh | `option_count`, `session_id` | 3.3 | log_event |
| 16 | `rectification_apply` | Áp dụng phương án → Life map | `session_id`, `free_swap_until` | 3.4 | log_event |
| 17 | `rectification_swap` | Đổi phương án trong cửa sổ 2 ngày | `session_id`, `within_window` (bool) | 3.5 | log_event |
| 18 | `life_map_unlock` | Mode chuyển Journal → Life map | `source` (onboarding_time / rectify) | 1.4 · Journey A/B | log_event |
| 19 | `interpretation_view` | Xem luận giải Life map | `domain`, `period` (day/week/month/year), `style` (free/pro/veda) | 3b.* · [[US-INTP-01]] | log_event |
| 20 | `ask_question_submit` | Gửi câu hỏi The Priest | `length`, `structure_ok` (bool) | 5.1 · [[US-CHAT-01]] | log_event |
| 21 | `ask_question_rejected` | Từ chối sai cấu trúc — **không trừ** | `reason` | 5.3 | log_event |
| 22 | `ask_answer_received` | AI generate xong 1 lượt (sealed letter) | `billed_by` (quota_only), `latency_ms`, `turn_id` | 5.2 · N-ASK-05/06 | log_event |
| 22b | `ask_letter_push_sent` | Gửi push thư sẵn sàng | `turn_id`, `channel` (push) | N-ASK-05 | log_event |
| 22c | `ask_letter_inapp_shown` | Hiện in-app / cập nhật badge chuông | `turn_id`, `sealed_count` | N-ASK-06 | log_event |
| 22d | `ask_envelope_opened` | User mở phong bì | `turn_id` | S-03-02 | log_event |
| 23 | `ask_quota_exhausted` | Hết quota ngày | `plan` (free/pro/lifetime), `quota` | 5.4 · N-ASK-01 | log_event |
| 24 | `ask_quota_exhausted_paywall` | Mở paywall khi hết Ask quota | `plan`, `quota` | 5.4 · S-06-01 | log_event |
| 25 | `ask_refund` | hoàn lượt quota do lỗi AI | `ref_turn_id`, `refund_type` | 5.5 · AI-001 | log_event |
| 26 | `ask_report` | User report câu trả lời | `turn_id` | 5.7 | log_event |
| 27 | `profile_add` | Thêm hồ sơ phụ | `slot_used`, `slot_limit`, `relation_tag` | 6.1 · [[US-PROF-01]] | log_event |
| 28 | `profile_slot_purchase` | Mua thêm slot bằng subscription | `amount`, `balance_after` | 6.4 | log_event |
| 29 | `synastry_request` | Yêu cầu synastry | `within_quota` (bool) | 6.5 | log_event |
| 30 | `synastry_purchase_extra` | Mua thêm synastry vượt hạn | `amount` | 6.6 | log_event |
| 31 | `alert_generated` | System sinh ALERT theo transit | `alert_type`, `target` (self/profile) | 7.1 | log_event |
| 32 | `alert_push_sent` | Gửi push cảnh báo | `week_count` (≤2) | 7.2 · N-ALERT-01 | log_event |
| 33 | `alert_detail_view` | Mở chi tiết cảnh báo | `alert_id` | 7.3 | log_event |
| 34 | `lifestyle_view` | Xem gợi ý lifestyle | `personalized` (bool) | 8.1/8.2 | log_event |
| 35 | `career_finance_view` | Mở màn Sự nghiệp & Tài chính | — | 8.3 | log_event |
| 36 | `paywall_view` | Mở paywall | `reason` (pro_feature / quota_exhausted / onboarding) | Epic 9 | log_event |
| 37 | `subscription_purchase` | Mua Pro/Lifetime thành công | `product_id`, `plan`, `style` | 9.1/9.2 · purchase | purchase |
| 38 | `interpretation_style_change` | Đổi style luận giải | `from_style`, `to_style`, `source` | F02 · Settings | log_event |
| 39 | `interpretation_length_change` | Đổi độ dài luận giải | `from_length`, `to_length`, `source` | F02 · Settings | log_event |
| 39 | `subscription_drop` | Hết hạn → hạ Free | `previous_plan` | 9.4 · N-PAY-03 | log_event |
| 42 | `iap_verify_fail` | Verify receipt thất bại | `product_id`, `error_code` | 9.8 · PAY-001 | log_event |
| 43 | `account_delete` | Xóa tài khoản xác nhận | — | 1.6 | log_event |
| 44 | `restore_purchase` | Restore IAP thành công | `plans_restored` | 1.7 | log_event |

---

## Sheet 2 — Funnel KPIs

> Target: PRD chưa chốt số → ghi **`track`**. Formula chỉ dùng event Sheet 1.

| Stage | KPI | Formula | Target |
|:--|:--|:--|:--|
| **Activation** | Onboarding completion rate | `onboarding_complete` / `sign_up` (cùng cohort) | track |
| **Activation** | % vào Life map ngay (có giờ sinh) | `onboarding_complete` where `mode=life_map` / `onboarding_complete` | track |
| **Activation** | Aha moment view rate (Life map) | `aha_moment_viewed` / `onboarding_complete` where `mode=life_map` | track |
| **Activation** | PIN set rate | `journal_pin_set` / `onboarding_complete` | track |
| **Engagement** | Journal D1 create | users với `journal_entry_create` trong 1 ngày sau onboarding / `onboarding_complete` | track |
| **Engagement** | Rectification start rate (Journal mode) | `rectification_start` / users `mode=journal` | track |
| **Engagement** | Life map unlock rate (từ Journal) | `life_map_unlock` where `source=rectify` / `rectification_start` | track |
| **Engagement** | Ask questions / DAU | `ask_question_submit` / DAU | track |
| **Engagement** | Ask answer success rate | `ask_answer_received` / `ask_question_submit` where `structure_ok=true` | track |
| **Engagement** | Interpretation views / Life map DAU | `interpretation_view` / Life-map DAU | track |
| **Monetization** | Paywall → purchase (Pro) | `subscription_purchase` / `paywall_view` where `reason=pro_feature` | track |
| **Monetization** | Free→Pro conversion (30d) | `subscription_purchase` trong 30 ngày / `sign_up` | track |
| **Monetization** | Quota hit → out of MVP scope continue | `ask_quota_exhausted_paywall` / `ask_quota_exhausted` | track |
| **Monetization** | out of MVP scope topup rate | `—` (removed) / users từng `QUOTA`/`paywall_view` out of MVP scope | track |
| **Monetization** | IAP verify fail rate | `iap_verify_fail` / (`subscription_purchase` + `—` (removed) attempts) | track |
| **Retention** | D7 retention | users active D7 / `sign_up` | track |
| **Retention** | Subscription drop rate | `subscription_drop` / active paid users trong kỳ | track |
| **Retention** | Ask refund rate (quality) | `ask_refund` / `ask_answer_received` | track |

---

## Sheet 3 — User Properties

| Property | Giá trị ví dụ | Thời điểm set / update |
|:--|:--|:--|
| `user_id` | UUID account | `sign_up` |
| `auth_method` | apple / google / email | `sign_up` / `login` |
| `plan` | free / pro / lifetime | `subscription_purchase`, `subscription_drop`, `restore_purchase` |
| `interpretation_style` | digital_soulmate / beginner_friendly / poetic_storyteller / classic_jyotishi / practical_coach / warm_friend | `interpretation_view`, `interpretation_style_change`, `chat_turn` |
| `interpretation_length` | brief / balanced / deep | `interpretation_view`, `interpretation_length_change`, `chat_turn` |
| `app_mode` | journal / life_map | `onboarding_complete`, `life_map_unlock` |
| `has_birth_time` | true / false | `onboarding_complete` |
| `primary_interest` | string (nhóm mối quan tâm) | `onboarding_complete` |
| `aha_moment_consumed` | true / false | `aha_moment_viewed` |
| `entitlement_snapshot` | number | mỗi `removed` |
| `chat_quota_daily` | 1 / 3 / 10 (theo plan) | đầu ngày + đổi plan |
| `ask_quota_used_today` | number | mỗi `ask_answer_received` |
| `profile_slot_used` | number | `profile_add` / `profile_slot_purchase` |
| `profile_slot_limit` | 0 / 5 / 8 | theo plan |
| `ai_journal_opt_in` | true / false | `ai_journal_opt_in_change` |
| `consent_version` | string | `consent_accepted` |
| `free_swap_until` | date \| null | `rectification_apply` |

---

## Sheet 4 — Epic ↔ Event map

| Epic | Event chính (Sheet 1) | Phủ? |
|:--|:--|:--|
| 1 Tài khoản & Truy cập | `sign_up`, `login`, `account_delete`, `restore_purchase`, `life_map_unlock` | ✅ |
| 2 Onboarding & Dữ liệu sinh | `onboarding_step_complete`, `onboarding_complete`, `consent_accepted`, `aha_moment_viewed` | ✅ |
| 3 Rectification | `rectification_*`, `life_map_unlock` | ✅ |
| 3b Luận giải Life map | `interpretation_view` | ✅ |
| 4 Journal & Lịch | `journal_*`, `ai_journal_opt_in_change` | ✅ |
| 5 The Priest | `chat_*` | ✅ |
| 6 Multi-profile & Synastry | `profile_*`, `synastry_*` | Phase 2 |
| 7 Cảnh báo & Lịch | `alert_*` | ✅ |
| 8 Lifestyle | `lifestyle_view` | Phase 2 |
| 8b Sự nghiệp-Tài chính | `career_finance_view` | ✅ |
| 9 Monetization | `paywall_view`, `subscription_*`, `removed`, `iap_verify_fail` | ✅ |
| 10 Consent & An toàn | `consent_accepted`, `ask_report`, `ai_journal_opt_in_change` | ✅ |

**Case ngách (Wave 4) có event:**

| Case | Event |
|:--|:--|
| Hết quota Ask | `ask_quota_exhausted` |
| nâng Pro/Lifetime hoặc đợi reset ngày | `ask_quota_exhausted_paywall` / `—` (removed) |
| Hoàn khi lỗi AI | `ask_refund` |
| Drop gói | `subscription_drop` |
| Tăng gói Free→Pro | `subscription_purchase` |
| Lỗi thanh toán | `iap_verify_fail` |
| Rectify lần 2+ trừ quota re-rect | `rectification_start` (`attempt≥2`) + `—` (removed) |
| Đổi phương án ≤2 ngày | `rectification_swap` |

---

## Sheet 5 — Implementation Checklist

| # | Task | Owner | Status |
|:-:|:--|:--|:--|
| 1 | Đăng ký schema event + params trên analytics (Amplitude/Firebase/…) | Dev | pending |
| 2 | Instrument mobile: Sheet 1 events #1–44 | Dev | pending |
| 3 | Set/update user properties Sheet 3 tại đúng trigger | Dev | pending |
| 4 | Map `subscription_purchase` / `—` (removed) → revenue events (IAP) | Dev | pending |
| 5 | Dashboard Funnel KPI Sheet 2 (cohort activation → monetization) | Product | pending |
| 6 | QA: DebugView / test device — happy path onboarding → aha / journal PIN | QA | pending |
| 7 | QA: quota hit → out of MVP scope → refund AI | QA | pending |
| 8 | QA: purchase Pro + drop gói + restore | QA | pending |
| 9 | QA: verify `iap_verify_fail` không nâng gói nhầm | QA | pending |
| 10 | Review target số (thay `track`) sau 2–4 tuần soft launch | Product | pending |

---

## Gate checklist (Wave 6)

| Tiêu chí | Kết quả |
|:--|:--|
| Đủ 5 sheet | ✅ |
| Funnel KPI formula → event Sheet 1 | ✅ |
| Target có giá trị (`track` hoặc số) | ✅ (`track`) |
| Epic ↔ Event phủ Epic 1–10 | ✅ |
| Case ngách quota/drop/refund/IAP có event | ✅ |
| `id: DOC-EVENT-LIFELIGHT` | ✅ |
