---
type: permission-matrix
name: permission-matrix
status: draft
dependencies:
  - 01-overview.md
---

# Permission Matrix — Lifelight MVP

> Tài liệu bắt buộc PREFLIGHT #5 — **có cột paywall**. File **độc lập** (migrate từ permission-matrix-lifelight). **MVP:** hard limits only — không pay-per-use.

**Version:** 1.1.0-mvp
**Author:** Phuongdt1
**Last Updated:** 2026-07-23
**Description:** Ma trận phân quyền theo **actor/gói × tính năng**, kèm **cột Paywall** (điều kiện khóa/mở & điểm bán). Suy ra từ [01-overview.md](01-overview.md) (FR-01→FR-14) và ENTITLEMENT trong [erd-lifelight.md](../design/04-database-spec.md).

> **Tài liệu bắt buộc #5 của PREFLIGHT GATE** (`ba-doc-migrate`): permission matrix phải **có cột paywall**. File này là **source of truth** cho pricing + entitlements MVP.

---

## 1. Định nghĩa Actor / Gói (trục cột)

| Ký hiệu | Actor / Gói | Mô tả |
|---|---|---|
| **U0** | User **chưa đăng nhập** | Chưa đăng nhập; chỉ đăng ký/đăng nhập được, không có chức năng nào khác |
| **J** | User đã đăng nhập — Free, Journal mode | Đã có account, **chưa xác minh giờ sinh** (FR-05) |
| **F** | User đã đăng nhập — Free, Life map mode | Đã xác minh giờ sinh, gói Free (FR-01/13) |
| **P** | User đã đăng nhập — Pro | Gói trả phí định kỳ (FR-13) |
| **L** | User đã đăng nhập — Lifetime | Mua trọn đời; **entitlement CAO HƠN Pro**: Ask 10/ngày, 8 profile slot (Phase 2) — **Synastry: bằng Pro** (pool 4 turn, 4 profile) |

> **Style luận giải** tách khỏi gói subscription — user chọn **`preferred_interpretation_style`** (6) và **`preferred_interpretation_length`** (3) tại onboarding B8a/B8b và Settings. **Gói chỉ cap độ dài** — xem §3.

**Ký hiệu ô:** ✅ Có · ❌ Không · 🔒 Khóa (hard stop → paywall gói hoặc đợi reset) · 🔢 Có kèm giới hạn số.

---

## 2. Ma trận quyền × Paywall

> **Chú thích cột (role):** **Chưa đăng nhập** = U0 · **Free · Journal mode** = J · **Free · Life map** = F · **Pro** = P · **Lifetime** = L. Chi tiết ở §1.

| # | Tính năng / Section | Chưa đăng nhập | Free · Journal mode | Free · Life map | Pro | Lifetime | **Paywall (điều kiện khóa & điểm bán)** | FR |
|---|---|:-:|:-:|:-:|:-:|:-:|---|---|
| 1 | Đăng ký / đăng nhập | ✅ | ✅ | ✅ | ✅ | ✅ | — | FR-01.1 |
| 2 | Onboarding (không skip) | ❌ | ✅ | ✅ | ✅ | ✅ | Chỉ sau khi đăng nhập | FR-02.3 |
| 3 | Nhập dữ liệu sinh (autocomplete + tz) | ❌ | ✅ | ✅ | ✅ | ✅ | Chỉ sau khi đăng nhập | FR-02.1/2 |
| 4 | Sửa dữ liệu sinh sau onboarding | ❌ | ❌ | ❌ | ❌ | ❌ | Không cho ai — **immutable** sau onboarding | FR-02.4 |
| 4a | Xóa tài khoản | ❌ | ✅ | ✅ | ✅ | ✅ | Xóa account + dữ liệu; cần xác nhận (GDPR/CCPA) | NFR-04 |
| 4b | Restore purchase (khôi phục gói) | ❌ | ✅ | ✅ | ✅ | ✅ | Khôi phục entitlement qua IAP khi cài lại/đổi máy | NFR-02.2 |
| 5 | Journal: tạo/sửa/xóa entry | ❌ | ✅ | ✅ | ✅ | ✅ | Không paywall — free ở mọi mode có account (FR-01.4) | FR-04 |
| 5a | Khóa journal bằng PIN (bắt buộc, mỗi session) | ❌ | ✅ | ✅ | ✅ | ✅ | Bắt buộc đặt PIN lần đầu; nhập mỗi session (FR-04.8/9) | FR-04.8/9 |
| 6 | Màn lịch (calendar) journal/sự kiện | ❌ | ✅ | ✅ | ✅ | ✅ | — | FR-04, FR-10.8 |
| 7 | Rectification lần đầu | ❌ | ✅ | ✅ | ✅ | ✅ | **Miễn phí vĩnh viễn lần đầu** | FR-03.5 |
| 8 | Rectification lần 2+ (re-rect) | ❌ | 🔒 | 🔒 | 🔢1/tháng | 🔢3/tháng | 🔒 Hết quota re-rect → paywall Pro/Lifetime hoặc đợi reset tháng | FR-03.6 |
| 8b | Đổi phương án giờ sinh (chọn lại) | ❌ | ✅/🔒 | ✅/🔒 | ✅/🔒 | ✅/🔒 | **Miễn phí** trong 2 ngày từ ngày 0; ngoài cửa sổ → tiêu 1 lượt re-rect (row 8) | FR-03.8/9 |
| 9 | Mở khóa Life map | ❌ | 🔒→ | ✅ | ✅ | ✅ | Mở bằng **xác minh giờ sinh / rectification Applied** (không phải tiền) | FR-01, FR-05 |
| 10 | Luận giải life map / chiêm tinh | ❌ | ❌ | ✅ | ✅ | ✅ | J bị khóa tới khi mở Life map (FR-05.2) | FR-05, FR-06 |
| 10b | Xem luận giải theo lĩnh vực (5 MVP) | ❌ | ❌ | 🔒1 | ✅ | ✅ | Free: summary + 1 lĩnh vực đã chọn; Pro: 5 lĩnh vực | FR-05b.1/4/5 |
| 10c | Xem luận giải theo ngày/tuần/tháng/năm + chọn ngày | ❌ | ❌ | ✅ | ✅ | ✅ | **Free full khung thời gian** (chọn ngày trong -1 năm đến +2 năm) — không khóa theo gói | FR-05b.2/3/4 |
| 11 | Aha moment Free (1 lần) | ❌ | ❌ | ✅ | ✅ | ✅ | Một lần, gắn account, không reset cài lại | FR-13.8 |
| 12 | Ask The Priest — quota/ngày | ❌ | 🔢1 | 🔢1 | 🔢3 | 🔢10 | 🔒 Hết quota → paywall Pro/Lifetime hoặc đợi reset 00:00 local | FR-06.7/8/10 |
| 13 | Ask: thư tâm sự ≤500 ký tự, đúng cấu trúc | ❌ | ✅ | ✅ | ✅ | ✅ | Sai cấu trúc bị từ chối, **không trừ lượt** | FR-06.1/4 |
| 14 | Lịch sử Ask / Letters 30 ngày | ❌ | 🔢 | 🔢 | 🔢 | 🔢 | Giữ 30 ngày, chia theo ngày | FR-06.6 |
| 15 | AI đọc journal (cá nhân hóa) | ❌ | 🔒 | ✅opt-in | ✅opt-in | ✅opt-in | Cần **opt-in rõ ràng** (không phải paywall) | FR-07.2 |
| 16 | Multi-profile đầy đủ (hồ sơ phụ, relation_tag, slot mua thêm) | ❌ | ❌ | ❌ | 🔢5 | 🔢8 | 🔒 **Phase 2** | FR-08.1 |
| 17 | Mua thêm profile slot | ❌ | ❌ | ❌ | ❌ | ❌ | 🔒 **Phase 2** | FR-08.6/7 |
| 18 | Synastry profile (nhẹ, tái sử dụng) — số profile tạo được | ❌ | ❌ | 🔢1 | 🔢4 | 🔢4 | 🔒 Free đạt cap 1 → paywall Pro (mở thêm 3 profile) | FR-09.1 |
| 19 | Synastry (văn bản, không %) — pool turn dùng chung | ❌ | ❌ | 🔢1 (ẩn bớt nội dung) | 🔢4 (pool) | 🔢4 (pool) | 🔒 Hết pool → paywall Pro/Lifetime hoặc đợi top-up renew năm | FR-09.2/5/6 |
| 20 | Cảnh báo vận hạn/sức khỏe | ❌ | ❌ | ❌ | ❌ | ❌ | 🔒 **Phase 2** (F09); Pro-only; ≤2 push/tuần | FR-10.1/3 |
| 21 | Cảnh báo cho hồ sơ người thân | ❌ | ❌ | ❌ | ❌ | ❌ | 🔒 **Phase 2** (multi-profile) | FR-10.2 |
| 22 | Xem chi tiết cảnh báo | ❌ | ❌ | ❌ | ❌ | ❌ | 🔒 **Phase 2** — miễn phí, không tốn quota Ask | FR-10.6 |
| 23 | Tắt cảnh báo vận hạn/sức khỏe | ❌ | ❌ | ❌ | ❌ | ❌ | Phase 2 **không cho tắt** (khi bật F09) | FR-10.7 |
| 24 | Lifestyle — gợi ý chung | ❌ | ❌ | ❌ | ❌ | ❌ | 🔒 **Phase 2** | FR-11.2 |
| 25 | Lifestyle — cá nhân hóa từ life map | ❌ | ❌ | ❌ | ❌ | ❌ | 🔒 **Phase 2** | FR-11.3 |
| 26 | Màn Sự nghiệp & Tài chính (gộp) | ❌ | ❌ | ✅ | ✅ | ✅ | Life map user xem được; disclaimer tài chính (FR-12) | FR-12 |
| 27 | *(reserved)* | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ Không ship trong MVP | — |
| 28 | Mua Pro (tháng/năm) | ❌ | ✅ | ✅ | — | — | **Điểm bán chính** Free→Pro | FR-13.4 |
| 29 | Mua Lifetime (tách theo style) | ❌ | ✅ | ✅ | ✅ | — | Lifetime = quota cao hơn Pro ở chat 10/ngày, slot 8 (Phase 2); **Synastry = ngang Pro** (pool 4 turn) | FR-13.4/5 |
| 30 | Tuỳ chọn luận giải (6 style + 3 độ dài) | ❌ | ✅ | ✅ | ✅ | ✅ | Free: mọi style, chỉ `brief`; Pro: +`balanced`/`deep` | FR-05b.5, FR-13.5 |
| 31 | Report câu trả lời AI | ❌ | 🔢 | 🔢 | 🔢 | 🔢 | Chỉ khi có quyền chat | FR-07.3 |

---

## 3. Tuỳ chọn luận giải — style (6) × độ dài (3)

User chọn tại onboarding **B8a** (style) + **B8b** (độ dài) và **Settings (S-07-01)**. Không gắn gói Pro lúc mua.

### Style — mọi gói dùng được cả 6

| Style | Free | Pro/Lifetime |
|:--|:-:|:-:|
| `digital_soulmate` | ✅ | ✅ |
| `beginner_friendly` | ✅ | ✅ |
| `poetic_storyteller` | ✅ | ✅ |
| `classic_jyotishi` | ✅ | ✅ (+ skin sen đèn) |
| `practical_coach` | ✅ | ✅ |
| `warm_friend` | ✅ | ✅ |

### Độ dài — cap theo gói

| Độ dài | Free | Pro/Lifetime |
|:--|:-:|:-:|
| `brief` | ✅ *(default Free)* | ✅ |
| `balanced` | 🔒 | ✅ *(default Pro)* |
| `deep` | 🔒 | ✅ |

Đổi tuỳ chọn: **apply ngay**, không IAP — `PATCH /users/me/preferences`.

*(Legacy: `brief_plain` … gộp style+độ dài — **deprecated** 2026-07-22.)*

---

## 4. Bảng giới hạn số (Entitlement quota) — nguồn số

Truy vết trực tiếp từ ENTITLEMENT (ERD §3.5) và FR:

| Quota | Free · Journal mode | Free · Life map | Pro | Lifetime | Vượt hạn | FR |
|---|:-:|:-:|:-:|:-:|---|---|
| Ask lượt/ngày | 1 | 1 | 3 | **10** | 🔒 hard stop → paywall gói hoặc đợi reset ngày | FR-06.7/8/10 |
| Reset quota Ask | 00:00 local | 00:00 local | 00:00 local | 00:00 local | — | FR-06.9 |
| Re-rect lượt/tháng | 0 | 0 | 1 | **3** | 🔒 hard stop → paywall gói hoặc đợi reset tháng | FR-03.6 |
| Reset quota re-rect | — | — | 00:00 ngày 1 tháng (local) | 00:00 ngày 1 tháng (local) | — | FR-03.6 |
| Profile slot (multi-profile đầy đủ) | 0 | 0 | 5 | **8** | 🔒 Phase 2 | FR-08.1/7 |
| Synastry — profile nhẹ (tái sử dụng) | 0 | 1 | 4 | 4 | 🔒 hard stop → paywall Pro (mở thêm profile) | FR-09.1 |
| Synastry — pool turn (dùng chung, mọi loại) | 0 | 1 (nội dung ẩn bớt) | 4 | 4 | 🔒 hard stop → paywall hoặc đợi top-up renew năm; Pro/Lifetime yearly +4 (không trần) | FR-09.2/4/5/6 |
| Push cảnh báo/tuần | 0 | 0 | 0 | 0 | 0 | Phase 2 (FR-10.3: ≤2 khi bật F09) |
| Rectification miễn phí | 1 (lần đầu, vĩnh viễn) | 1 | 1 | 1 | — | FR-03.5 |

---

## 5. Pricing

> Nguồn COGS: [`estimate.md`](../../estimate.md) — avg **20,908 in / 2,360 out**/turn · model **DeepSeek V4 Flash**.  
> **Đơn vị lượt (unified):** 1 lượt LLM = **$0.002307** — **Ask ≡ Rectify ≡ Luận giải ≡ Synastry**.  
> **SKU chốt (giữ):** Pro **$4.99** · năm **$49.99** · Lifetime **$299.99** · **không free trial**.  
> Giá cover **tổng lượt** mọi tính năng; mục tiêu lãi 80% đạt khi util thực **≲ ~83%** full capacity (xem §5.2).

### 5.0 Capacity lượt / tháng (100% entitlement)

| Lượt/tháng | Free | Pro | Lifetime | Ghi chú |
|:--|:-:|:-:|:-:|:--|
| Ask | 30 | **90** | **300** | daily × 30 |
| Re-rect | 0 | **1** | **3** | 1 entitlement = 1 lượt |
| Luận giải (interp)* | 30 | **150** | **300** | *Giả định pricing: Free 1/ngày; Pro 5/ngày; LT 10/ngày* |
| Synastry | 1 *(1 lần, cả đời — không renew)* | **4** *(pool, +4/yearly renew)* | **4** *(pool, +4/mốc năm)* | Pool dùng chung, không cap tháng |
| Aha 1 lần | 1 | 0 | 0 | Free only |
| **Tổng** | **62** | **~245** | **~611** | Synastry Pro/Lifetime cộng dồn theo năm, không phải hằng tháng — số tổng ở đây tính tại thời điểm mua, chưa gồm top-up |

### 5.1 SKU IAP (chốt giữ)

| Product ID (gợi ý) | Giá (USD) | Kỳ | Trial |
|:--|---:|:--|:-:|
| `lifelight_pro_monthly` | **$4.99** | 1 tháng | ❌ |
| `lifelight_pro_yearly` | **$49.99** | 1 năm (≈ $4.17/tháng) | ❌ |
| `lifelight_lifetime` | **$299.99** | Trọn đời | ❌ |

| | Free | Pro | Lifetime |
|:--|:-:|:-:|:-:|
| Giá | $0 | **$4.99**/tháng | **$299.99** một lần |
| Ask/ngày | 1 | 3 | 10 |
| Interp (pricing cap) | 1/ngày | 5/ngày | 10/ngày |
| Re-rect/tháng | 0 | 1 | 3 |
| Synastry (pool turn, dùng chung) | 1 lần *(cả đời)* | 4 *(+4/yearly renew)* | 4 *(+4/mốc năm)* |
| Synastry — profile cap | 1 | 4 | 4 |

### 5.2 Unit economics @ giá giữ (IAP 30%, buffer ×1.5, CPT $0.002307)

**Pro $4.99** — net = **$3.49**/tháng · COGS full 243 lượt = **$0.84**

| Util full-feature | COGS | Margin | vs mục tiêu 80% |
|:-:|---:|---:|:--|
| 30% | $0.25 | **93%** | ✅ |
| 50% | $0.42 | **88%** | ✅ |
| 70% | $0.59 | **83%** | ✅ |
| **~83%** | **$0.70** | **80%** | ✅ biên |
| 100% | $0.84 | **76%** | ❌ dưới mục tiêu |

```text
Max util để ≥80% margin @ $4.99 ≈ 83% full ≈ 202 lượt/tháng
COGS trần (20% net) = $0.70/tháng
1 Pro @ util giữ 80% cover ≈ 13 Free (61 lượt + buffer)
```

| So sánh | COGS | Margin @ $4.99 |
|:--|---:|---:|
| Chỉ Ask (90 lượt) | $0.31 | **91%** |
| Full feature (243 lượt) | $0.84 | **76%** |

**Pro năm $49.99** @ 100% util cả năm: net $34.99 · COGS ~$10.09 · margin **~71%**.

**Lifetime $299.99** (net $210) — amortize full LT 609 lượt/tháng:

| Kỳ amortize | COGS tích lũy | Margin |
|:-:|---:|---:|
| 12 tháng | $25 | **88%** |
| 18 tháng | $38 | **82%** |
| **~20 tháng** | **$42** | **~80%** |
| 24 tháng | $51 | **76%** |
| 36 tháng | $76 | **64%** |

→ Lifetime $299.99 đạt ≥80% nếu user full-util **≲ ~20 tháng**, hoặc util trung bình thấp hơn trên kỳ dài hơn.

**Kết luận giữ giá:** chấp nhận margin **~76% ở worst-case 100% util**; vận hành an toàn khi DAU/util thực **≲ 70–83%** capacity. Không bán lượt lẻ (MVP hard stop).

---

## 6. Quy tắc chuyển gói ảnh hưởng quyền

- **Free → Pro (tăng gói):** mở khóa mục 16–25 ngay sau IAP verified (FR-13.4). Xem state machine SUBSCRIPTION §6.1 ERD.
- **Pro/Lifetime hết hạn → Free (drop gói):** hạ Free **ngay lập tức** — mất quyền Pro-only, nhưng **giữ dữ liệu** (profile đã tạo, journal) (FR-13.7). Slot/profile không bị xóa, chỉ bị khóa truy cập tính năng Pro.
- **Đổi tuỳ chọn luận giải:** apply ngay qua Settings — **không đổi entitlement** (FR-13.5). Drop Pro → Free: cap **độ dài** về `brief` (giữ style user đã chọn).
- **Lifetime > Pro về quota:** Ask 10/ngày (vs 3), re-rect 3/tháng (vs 1), 8 profile slot multi-profile Phase 2 (vs 5). **Synastry: Lifetime = Pro** (pool 4 turn, 4 profile — ngang nhau, đã chốt qua CR-20260803).
- **Synastry — drop Pro/Lifetime → Free:** hạ Free ngay, **khóa nội dung** synastry đã có (ẩn, giữ dữ liệu) + giới hạn truy cập profile về 1 (khóa profile tạo mới nhất trước). **Mua lại Pro/Lifetime → mở khóa lại toàn bộ ngay lập tức** (nội dung + mọi profile).
- **Synastry — top-up pool:** chỉ khi Pro **yearly renew** hoặc Lifetime tới **mốc năm** (tính từ ngày mua) → cộng dồn **+4** vào turn còn lại, không có trần. Pro **monthly renew** không top-up.

> **Ghi chú nguồn:** Lifetime quota (2026-07-02). **SKU giữ $4.99 / $49.99 / $299.99** — unit economics full-feature §5.2 (2026-07-23). Synastry pool model (2026-08-03 — [CR-20260803](../change-requests/CR-20260803-synastry-feature.md)).

---

## 7. Hạng mục mở (chờ chốt)

- Hard-cap **luận giải** trên UI theo bảng §5.0 (hiện giả định pricing).
- Giới hạn profile slot mua thêm (Phase 2 — multi-profile đầy đủ).
- Đo turn LLM thật / 1 session rectify → chỉnh `rect` trong §5.0.
- Lifetime profile cap Synastry giả định **bằng Pro (4)** — chưa xác nhận riêng biệt (xem CR-20260803 §5C).
- Rule khóa profile khi Free downgrade còn nhiều hơn 1 profile — áp dụng "khóa mới nhất trước" (xem CR-20260803 §5C).

---

## Change Log

| Date | Change | Requester | Approver | CR |
|---|---|---|---|---|
| 2026-08-03 | Thêm Synastry (bản rút gọn) vào MVP: pool turn dùng chung (Free 1/Pro,Lifetime 4), profile cap (Free 1/Pro,Lifetime 4), top-up yearly-only +4; sửa §1, §2 rows 16-19, §4, §5.0/5.1, §6 | Phuongdt1 | Phuongdt1 | [CR-20260803-synastry-feature](../change-requests/CR-20260803-synastry-feature.md) |
