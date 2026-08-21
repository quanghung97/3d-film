---
type: reference
name: domains-mvp
status: draft
---

# Domain lĩnh vực — MVP vs Phase 2

> UI Life map / Home / onboarding chỉ expose **5 domain MVP**. `family` và `lifestyle` → [docs-phase2](../docs-phase2/srs/07-screen/ui-cut-domains-onboarding-rectify.md).

## MVP (5 + Summary)

| Enum | Nhãn UI |
|:--|:--|
| `health` | Sức khỏe |
| `career` | Sự nghiệp |
| `finance` | Tài chính |
| `love` | Tình yêu / đối tác |
| `spiritual` | Tâm linh |
| `summary` | Tổng quan (tab Summary, không phải chip S-04-01) |

## Phase 2 (UI ẩn)

| Enum | Nhãn UI |
|:--|:--|
| `family` | Gia đình |
| `lifestyle` | Phong thủy / Lifestyle |

**Home tab bar MVP:** Summary + 5 chip = **6 tab**. Free khóa 4 tab (6 − Summary − `selected_interest`).
