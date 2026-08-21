---
type: usecase-from-object
name: usecase-from-object
status: draft
---

> UC inventory + diagram **độc lập** (migrate từ `UseCase/usecase-from-object-lifelight_20260702.md`).

# Use Case Inventory — Lifelight MVP

> **Phase 2 (20 UC):** [docs-phase2/srs/14-usecase-from-object-phase2.csv](../docs-phase2/srs/14-usecase-from-object-phase2.csv)

**Version:** 1.4.0
**Author:** Phuongdt1
**Last Updated:** 2026-08-03 (thêm F11 Synastry — [CR-20260803](../change-requests/CR-20260803-synastry-feature.md))
**Nguồn Data Object:** [erd-lifelight.md](../design/04-database-spec.md) (v1.7)

> **v1.4 (2026-08-03):** thêm F11 Synastry (bản rút gọn, 8 UC Must) vào MVP Wave 2 — pool turn dùng chung, profile nhẹ. **70 UC MVP** (+15 Phase 2 → [docs-phase2](../docs-phase2/00-readme.md)).
> **v1.3 (2026-07-22):** cắt F09/FR-10 khỏi MVP → Phase 2. ~~62 UC MVP (+20 Phase 2)~~ — số liệu superseded bởi v1.4.
**Nguồn PRD:** [01-overview.md](../srs/01-overview.md) (v2.2)
**Nguồn Actor:** [08-system-context.md](08-system-context.md)

> Sinh use case từ **Data Object**, mỗi object qua 5 dạng: CRUD · Workflow(State) · Search/Filter · Job/Batch · Value-Add(PRD). Group theo Actor. Xem CSV kèm để filter/paste Jira: [05-usecase-inventory.csv](05-usecase-inventory.csv).

## 1. Use Case Diagram (theo Actor & Epic)

```mermaid
graph LR
    U0(( User chưa đăng nhập ))
    U(( User đã đăng nhập ))
    UP(( User Pro/Lifetime ))
    AI(( The Priest - AI ))
    SYS(( System/Scheduler ))

    subgraph E1[Tài khoản & Onboarding]
        UC1[Đăng ký / Đăng nhập]
        UC2[Hoàn thành onboarding]
        UC3[Nhập dữ liệu sinh]
        UC4[Chọn mối quan tâm]
    end
    subgraph E2[Rectification]
        UC5[Bắt đầu rectification]
        UC6[Áp dụng phương án giờ sinh]
        UC7[Rectification lần 2+ trừ quota re-rect]
    end
    subgraph E2b[Luận giải Life map]
        UC5a[Xem theo lĩnh vực]
        UC5b[Xem theo ngày/tuần/tháng/năm]
        UC5c[Chọn ngày bất kỳ]
    end
    subgraph E3[Journal & Lịch]
        UC8[Tạo/Sửa/Xóa journal]
        UC9[Xem lịch]
        UC10[Opt-in AI đọc journal]
    end
    subgraph E4[Ask The Priest]
        UC11[Gửi câu hỏi]
        UC12[Trả lời + trừ quota]
        UC13[Hoàn khi lỗi]
        UC14[Nạp memory 30 ngày]
    end
    subgraph E5[Synastry - bản rút gọn]
        UC30[Tạo profile người khác - nhẹ]
        UC31[Xem/chọn profile đã lưu]
        UC32[Gửi yêu cầu synastry - trừ pool]
        UC33[AI trả lời synastry - async sealed]
        UC34[Mở phong bì kết quả]
        UC35[Top-up pool +4 - renew năm]
        UC36[Khóa/Mở khóa - drop, mua lại]
    end
    subgraph E7[Monetization]
        UC21[Mua Pro/Lifetime]
        UC22[Đổi style ngang giá]
        UC23[Drop gói khi hết hạn]
        UC24[Nâng Pro/Lifetime]
        UC25[Aha moment 1 lần]
    end

    U0 --> UC1
    U --> UC2 & UC3 & UC4
    U --> UC5 & UC6 & UC7
    U --> UC5a & UC5b & UC5c
    U --> UC8 & UC9 & UC10
    U --> UC11 & UC21 & UC24 & UC25
    U --> UC30 & UC31 & UC32 & UC34
    AI --> UC12 & UC33
    SYS --> UC13 & UC14 & UC23 & UC35 & UC36
    UP --> UC22
```

> *E6 Cảnh báo (F09/BF-05) · Multi-profile đầy đủ (F07, relation_tag/slot) → Phase 2.*

## 2. Bảng tổng (đếm UC theo object × group)

| Data Object | CRUD | Workflow | Search | Job | Value-Add | Tổng |
|---|:-:|:-:|:-:|:-:|:-:|:-:|
| USER / USER_ONBOARDING | 5 | 2 | 0 | 2 | 1 | 10 |
| BIRTH_DATA | 2 | 0 | 0 | 0 | 1 | 3 |
| INTERPRETATION (luận giải life map) | 0 | 0 | 3 | 1 | 1 | 5 |
| RECTIFICATION_SESSION | 2 | 4 | 0 | 0 | 1 | 7 |
| JOURNAL_ENTRY | 4 | 3 | 2 | 1 | 1 | 11 |
| ASK_TURN | 2 | 3 | 1 | 2 | 1 | 9 |
| SUBSCRIPTION / ENTITLEMENT | 2 | 4 | 0 | 2 | 0 | 8 |
| PROFILE (nhẹ, Synastry) | 1 | 0 | 1 | 0 | 0 | 2 |
| SYNASTRY_TURN | 2 | 3 | 0 | 1 | 0 | 6 |
| 
> *Multi-profile đầy đủ (F07, relation_tag/slot) / ALERT / LIFESTYLE → Phase 2 ([docs-phase2](../docs-phase2/00-readme.md)).*

## 3. Use Case theo object (tóm tắt)

*Chi tiết đầy đủ (Trigger, Pre/Post state, Business rules, Priority) nằm trong CSV. Dưới đây là bản đọc nhanh các object trọng tâm có nhiều case ngách.*

### 3.1. RECTIFICATION_SESSION
State machine: `Collecting → Processing → Proposed → Applied | Abandoned`.

| UC_ID | Group | Tên | Actor | Pre → Post |
|---|---|---|---|---|
| UC-RECT-C-01 | CRUD | Bắt đầu rectification | User | (none) → Collecting |
| UC-RECT-W-01 | Workflow | Gửi sự kiện → xử lý | User | Collecting → Processing |
| UC-RECT-W-02 | Workflow | Áp dụng phương án → mở Life map | User | Proposed → Applied |
| UC-RECT-W-03 | Workflow | Bỏ qua phương án | User | Proposed → Abandoned |
| UC-RECT-W-04 | Workflow | Đổi phương án khác (miễn phí ≤2 ngày từ ngày 0) | User | Applied → Applied |
| UC-RECT-C-02 | CRUD | Rectification lần 2+ (trừ quota re-rect) | User | (none) → Collecting |
| UC-RECT-V-01 | ValueAdd | AI hỏi-đáp suy giờ sinh | The Priest | n/a |

### 3.2. ASK_TURN
State machine: `Pending → Answered | Failed → Refunded`.

| UC_ID | Group | Tên | Actor | Pre → Post |
|---|---|---|---|---|
| UC-CHAT-C-01 | CRUD | Gửi câu hỏi | User | (none) → Pending |
| UC-CHAT-W-01 | Workflow | AI trả lời | The Priest | Pending → Answered |
| UC-CHAT-W-02 | Workflow | Đánh dấu lỗi | System | Pending → Failed |
| UC-CHAT-W-03 | Workflow | hoàn lượt quota | System | Failed → Refunded |
| UC-CHAT-S-01 | Search | Xem lịch sử Ask / Letters 30 ngày | User | unchanged |
| UC-CHAT-J-01 | Job | Reset quota 00:00 | System | n/a |
| UC-CHAT-J-02 | Job | Nạp memory context 30 ngày | System | n/a |
| UC-CHAT-V-01 | ValueAdd | Trả lời theo ngữ cảnh account | The Priest | n/a |

### 3.3. SUBSCRIPTION / ENTITLEMENT
State machine: `Free → Pro → Free(drop) | Lifetime`. Style luận giải tách `USER.preferred_interpretation_style` (UC-USER-C-06).

| UC_ID | Group | Tên | Actor | Pre → Post |
|---|---|---|---|---|
| UC-SUBS-C-01 | CRUD | Mua Pro (tháng/năm) | User | Free → Pro |
| UC-SUBS-C-02 | CRUD | Mua Lifetime | User | any → Lifetime |
| UC-USER-C-06 | CRUD | Đổi style luận giải (6) | User | pref update |
| UC-SUBS-W-01 | *(Deprecated)* | Đổi style Pro ↔ Vệ đà | — | → UC-USER-C-06 |
| UC-SUBS-W-02 | Workflow | Drop gói khi hết hạn | System | Pro* → Free |
| UC-SUBS-J-01 | Job | Verify receipt IAP | System | n/a |
| UC-SUBS-J-02 | Job | Giữ entitlement qua cài lại | System | n/a |

## 4. Bảng RACI gọn (Object × Actor × dạng UC)

| Object | User | User Pro/Lifetime | The Priest | System | Chuyên gia |
|---|:-:|:-:|:-:|:-:|:-:|
| RECTIFICATION_SESSION | C,W | — | V | — | — |
| JOURNAL_ENTRY | C,S | — | — | J | — |
| ASK_TURN | C,S | — | W,V | J,W | — |
| SUBSCRIPTION | C,W | W | — | W,J | — |
| PROFILE (nhẹ, Synastry) | C,S | — | — | — | — |
| SYNASTRY_TURN | C | C | W | W,J | — |

> *Multi-profile đầy đủ (F07) / ALERT / LIFESTYLE RACI → Phase 2.*

## 5. Traceability

- **Business rules chi tiết:** [15-usecase-rules.md](../srs/15-usecase-rules.md) — 62 UC MVP, trạng thái Draft.
- **Feature GWT:** [04-features/](../srs/04-features/) — mỗi feature có block `Requirements (sync từ usecase-rules v1.2.0)` map 1 scenario / UC.
- **User story refs:** cột `User_Story_Refs` trong [CSV](05-usecase-inventory.csv) — map US-ONBD/JOUR/CHAT/RECT/INTP/SUBS/PROF/HOME-01.

## 6. Câu hỏi cần làm rõ (gap)

- Re-rect / Ask / Synastry vượt hạn: hard cap theo [09-permission-matrix](../srs/09-permission-matrix.md) — không bán lượt lẻ trong MVP.
- LIFE_EVENT: có cho user tạo/sửa thủ công không, hay chỉ sinh từ rectification? (ảnh hưởng CRUD của object này)
- 3 open point Synastry (SYNASTRY_TURN tách entity, rule khóa profile mới nhất trước, Lifetime profile cap) — xem [CR-20260803](../change-requests/CR-20260803-synastry-feature.md) §5C.

---

## Change Log

| Date | Change | Requester | Approver | CR |
|---|---|---|---|---|
| 2026-08-03 | Thêm F11 Synastry vào use case diagram (subgraph E5), bảng tổng §2, RACI §4; cập nhật 62→70 UC MVP, Phase 2 20→15 UC | Phuongdt1 | Phuongdt1 | [CR-20260803-synastry-feature](../change-requests/CR-20260803-synastry-feature.md) |

