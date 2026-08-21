---
type: state-diagram
name: state-machines
status: draft
dependencies:
  - ../design/04-database-spec.md
  - ../srs/15-usecase-rules.md
---

# State Diagrams — Lifelight MVP

**Version:** 1.1.0
**Author:** Phuongdt1
**Last Updated:** 2026-08-03 (Synastry MVP — [CR-20260803](../change-requests/CR-20260803-synastry-feature.md))
**Description:** Máy trạng thái cho mọi object có vòng đời (state + transition + trigger + điều kiện). Tách từ [04-database-spec.md](../design/04-database-spec.md); bổ sung JOURNAL_ENTRY (khóa PIN); bổ sung §4b SYNASTRY_TURN (mirror ASK_TURN) và sửa §5 PROFILE cho model nhẹ. Tài liệu bắt buộc #4 của PREFLIGHT GATE.

> Cú pháp: `Actor Hành động [Điều kiện]`. Mọi trạng thái (trừ Start/End) có ≥1 mũi tên vào và ra.

---

## 1. USER.access_mode — Journal ↔ Life map

```mermaid
stateDiagram-v2
    [*] --> Onboarding : User Tạo tài khoản [Bắt đầu onboarding]
    Onboarding --> LifeMapMode : User Nhập giờ sinh chính xác [Life map computed]
    Onboarding --> JournalMode : User Chưa có giờ sinh [Fallback]
    JournalMode --> JournalMode : User Ghi journal / chuẩn bị rectification
    JournalMode --> LifeMapMode : User Áp dụng phương án rectification [RECTIFICATION Applied]
    LifeMapMode --> LifeMapMode : User Dùng chiêm tinh / Ask / journal
    LifeMapMode --> [*]
```

| From | To | Actor | Action | Condition |
|---|---|---|---|---|
| Onboarding | LifeMapMode | User | Onboarding có giờ sinh | Giờ sinh chính xác (Hành trình B) |
| Onboarding | JournalMode | User | Onboarding không giờ sinh | Fallback (FR-01.2, FR-05) |
| JournalMode | LifeMapMode | User | Áp dụng rectification | RECTIFICATION Applied (FR-03/05.4); một chiều trong MVP |

## 2. SUBSCRIPTION — Free→Pro, drop (style tách USER pref)

```mermaid
stateDiagram-v2
    [*] --> Free : Hệ thống Khởi tạo [Tài khoản mới]
    Free --> Pro : User Mua Pro [IAP verified]
    Pro --> Free : Hệ thống Hạ cấp [Hết hạn - drop]
    Free --> Lifetime : User Mua Lifetime [IAP verified]
    Pro --> Lifetime : User Nâng Lifetime [IAP verified]
    Lifetime --> [*]
    Free --> [*]
```

| From | To | Actor | Action | Condition |
|---|---|---|---|---|
| Free | Pro | User | Mua Pro | IAP verified — tăng gói (FR-13.4) |
| Pro | Free | Hệ thống | Hạ cấp | Hết hạn — drop ngay, giữ dữ liệu; cap style nếu cần (FR-13.7) |
| Free/Pro | Lifetime | User | Mua/nâng Lifetime | IAP verified (FR-13.4) |

> **Đổi style luận giải** không thay đổi SUBSCRIPTION — cập nhật `USER.preferred_interpretation_style` (UC-USER-C-06).

## 3. RECTIFICATION_SESSION

```mermaid
stateDiagram-v2
    [*] --> Collecting : User Bắt đầu [Từ Home]
    Collecting --> Processing : User Gửi [Đã nhập sự kiện + Q&A]
    Processing --> Proposed : Hệ thống Trả về [Nhiều phương án]
    Proposed --> Applied : User Áp dụng [Mở life map, set ngày 0]
    Proposed --> Abandoned : User Bỏ qua [Không áp dụng]
    Applied --> Applied : User Đổi phương án khác [Miễn phí - trong 2 ngày từ ngày 0]
    Applied --> [*]
    Abandoned --> [*]
```

| From | To | Actor | Action | Condition |
|---|---|---|---|---|
| [*] | Collecting | User | Bắt đầu | Từ Home; lần 2+ trừ quota re-rect (FR-03.6) |
| Proposed | Applied | User | Áp dụng phương án | Mở khóa life map; set `first_applied_at`=ngày 0, `free_swap_until`=hết ngày 2 |
| Applied | Applied | User | Đổi phương án khác | **Miễn phí** nếu `today <= free_swap_until` (2 ngày); ngoài cửa sổ → phải rectify lại tiêu quota re-rect (FR-03.8/9) |
| Proposed | Abandoned | User | Bỏ qua | Tùy chọn (FR-03.4) |

## 4. ASK_TURN — thư tâm sự / trừ-hoàn / phong bì

```mermaid
stateDiagram-v2
    [*] --> Pending : User Ask thư tâm sự [<=500, đúng cấu trúc]
    Pending --> AnsweredSealed : AI Trả lời [envelope sealed]
    Pending --> Failed : Hệ thống Lỗi [AI/server]
    Failed --> Refunded : Hệ thống Hoàn
    AnsweredSealed --> AnsweredOpened : User Mở phong bì [S-03-02]
    AnsweredOpened --> [*]
    Refunded --> [*]
```

| From | To | Actor | Action | Condition |
|---|---|---|---|---|
| [*] | Pending | User | Ask (S-03-01) | Đã trừ quota/subscription; 202 async |
| Pending | AnsweredSealed | The Priest | Trả lời nền | `envelope_opened_at=null`; badge +1 |
| AnsweredSealed | AnsweredOpened | User | Mở phong bì | `POST .../open`; không trừ quota |
| Pending | Failed | Hệ thống | Báo lỗi | Sau khi đã trừ |
| Failed | Refunded | Hệ thống | Hoàn tự động | FR-06.11; không vào Letters sealed |

## 4b. SYNASTRY_TURN — tương hợp / trừ pool / phong bì · **MVP (F11)**

> Mirror `ASK_TURN` §4 — async + sealed envelope, **tracking riêng** (không trừ quota Ask). Xem [CR-20260803](../change-requests/CR-20260803-synastry-feature.md).

```mermaid
stateDiagram-v2
    [*] --> Pending : User Gửi yêu cầu synastry [Chọn profile + loại tương hợp, còn turn trong pool]
    Pending --> AnsweredSealed : AI Trả lời [envelope sealed]
    Pending --> Failed : Hệ thống Lỗi [AI/server]
    Failed --> Refunded : Hệ thống Hoàn turn vào pool
    AnsweredSealed --> AnsweredOpened : User Mở phong bì [S-10-02]
    AnsweredSealed --> AnsweredLocked : Hệ thống Khóa nội dung [Drop Pro/Lifetime → Free]
    AnsweredOpened --> AnsweredLocked : Hệ thống Khóa nội dung [Drop Pro/Lifetime → Free]
    AnsweredLocked --> AnsweredOpened : Hệ thống Mở khóa lại [Mua lại Pro/Lifetime]
    AnsweredOpened --> [*]
    Refunded --> [*]
```

| From | To | Actor | Action | Condition |
|---|---|---|---|---|
| [*] | Pending | User | Gửi synastry (S-10-01) | Đã chọn profile + 1 trong 3 loại (Love/Friendship/Partnership); trừ 1 turn trong pool (FR-09.2/3) |
| Pending | AnsweredSealed | The Priest | Trả lời nền | `envelope_opened_at=null`; badge riêng (không gộp badge Ask); N-SYNA-* |
| AnsweredSealed | AnsweredOpened | User | Mở phong bì | `POST /synastry/{id}/open`; không trừ thêm turn; Free: nội dung ẩn bớt (FR-09.6) |
| Pending | Failed | Hệ thống | Báo lỗi | Sau khi đã trừ turn |
| Failed | Refunded | Hệ thống | Hoàn turn | Cộng lại 1 turn vào pool, idempotent (mirror FR-06.11) |
| AnsweredSealed/Opened | AnsweredLocked | Hệ thống | Khóa nội dung | Pro/Lifetime hết hạn → hạ Free ngay (FR-09.8); giữ `result_text`, chỉ ẩn khi render (`content_locked=true`) |
| AnsweredLocked | AnsweredOpened | Hệ thống | Mở khóa lại | Mua lại Pro/Lifetime → mở khóa **toàn bộ** ngay lập tức (FR-09.8) |

## 5. PROFILE (Synastry, bản nhẹ — MVP)

> **Đổi theo CR-20260803:** bản nhẹ phục vụ riêng Synastry MVP — không còn slot Pro5/Lifetime8, không bắt buộc `relation_tag`. Multi-profile **đầy đủ** (relation_tag bắt buộc, slot mua thêm) vẫn theo state machine cũ này ở Phase 2 → [docs-phase2](../docs-phase2/00-readme.md).

```mermaid
stateDiagram-v2
    [*] --> Draft : User Nhập [Đủ ngày-giờ-nơi sinh]
    Draft --> Active : User Xác nhận [Xác nhận dữ liệu trước khi lưu]
    Active --> Locked : Hệ thống Khóa truy cập [Drop Pro/Lifetime, vượt cap Free 1]
    Locked --> Active : Hệ thống Mở khóa lại [Mua lại Pro/Lifetime]
    Active --> [*] : (Không cho xóa/sửa)
```

| From | To | Actor | Action | Condition |
|---|---|---|---|---|
| [*] | Draft | User | Tạo profile người khác | Còn cap (Free 1, Pro/Lifetime 4) — FR-09.1 |
| Draft | Active | User | Xác nhận & lưu | Sau xác nhận; profile tái sử dụng nhiều lần, không thu hồi cap đã dùng |
| Active | Locked | Hệ thống | Khóa truy cập | Pro/Lifetime hết hạn → hạ Free ngay, cap còn 1 → khóa profile **tạo mới nhất trước** nếu đang có >1 (FR-09.8) |
| Locked | Active | Hệ thống | Mở khóa lại | Mua lại Pro/Lifetime → mở khóa toàn bộ ngay lập tức |

> **ALERT (F09)** — state machine deferred Phase 2 → [docs-phase2](../docs-phase2/00-readme.md).

## 6. JOURNAL_ENTRY — khóa PIN & vòng đời entry

> Kết hợp trạng thái **khóa tab Journal** (PIN mỗi session) và vòng đời từng entry.

```mermaid
stateDiagram-v2
    [*] --> NoPin : User Vào Journal lần đầu
    NoPin --> Locked : User Đặt mã PIN [Bắt buộc - FR04.8]
    Locked --> Unlocked : User Nhập PIN đúng [Mỗi session - FR04.9]
    Locked --> TempBlocked : Hệ thống Khóa tạm [Sai PIN 3 lần liên tiếp]
    TempBlocked --> Locked : Hệ thống Mở lại [Hết 3 tiếng]
    TempBlocked --> Locked : User Đặt lại PIN [Re-auth đăng nhập account]
    Unlocked --> Locked : Hệ thống Khóa lại [Kết thúc session]
    Unlocked --> Unlocked : User Tạo/Sửa/Xóa entry
```

| From | To | Actor | Action | Condition |
|---|---|---|---|---|
| NoPin | Locked | User | Đặt mã PIN | Bắt buộc lần đầu vào tab Journal (FR-04.8) |
| Locked | Unlocked | User | Nhập PIN đúng | Bắt buộc mỗi session; không nhớ qua session (FR-04.9) |
| Locked | TempBlocked | Hệ thống | Khóa tạm | **Sai PIN 3 lần liên tiếp → khóa 3 tiếng** |
| TempBlocked | Locked | Hệ thống / User | Hết 3h HOẶC re-auth đặt lại PIN | Quên PIN: đăng nhập account rồi đặt PIN mới |
| Unlocked | Locked | Hệ thống | Khóa lại | Kết thúc/thoát session |

**Vòng đời entry (trong Unlocked):** `created → (updated)* → HARD deleted`. Xóa là **hard delete, không undo**. Không backdate sang ngày khác (FR-04.3).

---

## Change Log

| Date | Change | Requester | Approver | CR |
|---|---|---|---|---|
| 2026-08-03 | Thêm state machine §4b SYNASTRY_TURN (mirror ASK_TURN, pool + sealed envelope + lock/unlock); sửa §5 PROFILE cho model nhẹ Synastry (cap 1/4, lock/unlock thay vì slot cố định) | Phuongdt1 | Phuongdt1 | [CR-20260803-synastry-feature](../change-requests/CR-20260803-synastry-feature.md) |
