---
type: screen
name: S-04-01-life-map
status: draft
dependencies:
  - ../../04-features/F05-life-map-interpretation.md
---

# S-04-01 — Life map interpretation

## Purpose

Xem luận giải **5 lĩnh vực MVP** × khung thời gian, chọn ngày trên lịch. Domain `family` / `lifestyle` → [Phase 2](../../docs-phase2/srs/07-screen/ui-cut-domains-onboarding-rectify.md).

## Route / Screen ID

- Screen ID: `S-04-01`
- Tab: Life map

## Controls

| Control | Mô tả |
|---|---|
| Chip lĩnh vực | 5 lĩnh vực MVP: sức khỏe, sự nghiệp, tài chính, tình yêu/đối tác, tâm linh |
| Segmented TG | Ngày/Tuần/Tháng/Năm |
| DatePicker | Ngày bất kỳ [-1y, +2y] từ **hôm nay (device TZ)** |
| RichText | Nội dung theo style tier; transit/dasha theo **timezone thiết bị** |

## Behaviors

- Journal mode → block, CTA S-02-01
- Chọn ngày / khung TG: biên ngày và transit theo **timezone thiết bị** (FR-05b.7), không TZ nơi sinh
- Link sang S-08-01 (cảnh báo). *Lifestyle → Phase 2.*
