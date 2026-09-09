---
name: writing-prds
description: Use when a standalone Product Requirements Document is explicitly requested for a product/user-facing feature, or when no house SRS tier exists to capture product intent before implementation planning
---

# Writing PRDs

## Overview

A PRD captures product intent before implementation detail. It defines the problem, users, requirements, acceptance criteria, non-goals, and open questions that an implementation plan must preserve.

**Document size:** There is no word or line cap. Include all requirements, acceptance criteria, states, dependencies, and risks needed for accurate product decisions; organize detail instead of summarizing it away.

**Core principle:** Product requirements are the reference; implementation plans are the execution map.

**House methodology first:** In this workspace the SRS tier (`docs/specs/srs/`) is the primary home for product requirements, written by people in `docs/specs/srs/` as house features (REQ-IDs + GIVEN/WHEN/THEN). Prefer that. Write a standalone PRD only when the user explicitly asks for one, or when there is no SRS tier and the plan still needs a product reference — do not maintain two competing requirement formats for the same feature.

## When To Use

Use this skill when:

- the user explicitly asks for a PRD, or no house SRS tier exists and writing-plans still needs product requirements before decomposing work
- a feature changes user-facing behavior, workflows, permissions, pricing, onboarding, notifications, reporting, or integrations
- existing requirements are scattered across chat, specs, issues, or design notes
- a plan needs a stable reference artifact at `docs/specs/planning/[feature]/YYYY-MM-DD-prd.md`

Do not use for purely internal refactors, dependency bumps, mechanical docs cleanup, or tiny bugfixes unless product behavior changes. When the workspace has an SRS tier, prefer capturing requirements there (people-written in `docs/specs/srs/`) instead of a standalone PRD.

## Output Path

Save the PRD to:

```text
docs/specs/planning/[feature]/YYYY-MM-DD-prd.md
```

The implementation plan at `docs/specs/planning/[feature]/YYYY-MM-DD-plan.md` must link this PRD in its `References` section.

## Process

1. **Collect inputs**
   Read the approved design/spec, user request, relevant issues/docs, and current product behavior. If this is a multi-subrepo workspace, keep the owning subrepos and affected users in view.
   If current product behavior or business flows must be inferred from code, use MCP CodeGraph as reference context. Do not turn code structure into product requirements without stating the assumption.

2. **Clarify blocking ambiguity**
   If missing information changes scope, UX, permissions, data ownership, pricing, or success criteria, ask before writing the PRD. For minor gaps, state assumptions explicitly.

3. **Write the PRD**
   Use concrete, testable requirements. Avoid implementation tasks, file paths, code, and technology decisions unless they are product constraints.

4. **Self-review**
   Check that every requirement has acceptance criteria, non-goals limit scope, and open questions are either resolved or explicitly blocking implementation planning.

5. **Hand off to writing-plans**
   The implementation plan must map tasks back to PRD requirements and must not add product scope that the PRD did not authorize.

## PRD Template

```markdown
---
status: active   # active | superseded — lifecycle; set to superseded when a newer dated PRD replaces this one
---

# [Feature Name] Product Requirements Document

**Review:** Draft | Approved
**Owner:** [person/team or "User-provided"]
**Plan:** `docs/specs/planning/[feature]/YYYY-MM-DD-plan.md`

## Summary
[Describe the product change and why it matters, preserving the context needed to understand its scope.]

## Problem
[User/business problem, current pain, and why now.]

## Users
| User / Actor | Need | Current Limitation |
|--------------|------|--------------------|
| [user] | [need] | [limitation] |

## Goals
- [Measurable product outcome]

## Non-Goals
- [Explicitly out-of-scope item]

## Requirements
| ID | Requirement | Acceptance Criteria |
|----|-------------|---------------------|
| PRD-1 | [User-visible behavior] | [Observable pass/fail criteria] |

## User Flows
1. [Flow name]: [steps at product level, not implementation tasks]

## UX / Content Notes
[Copy, states, validation messages, accessibility, empty/loading/error states.]

## Data, Permissions, And Policy
[Data captured/shown, roles, privacy/security/compliance constraints.]

## Dependencies
[Other teams, APIs, platforms, migrations, rollout requirements.]

## Success Metrics
| Metric | Target | Source |
|--------|--------|--------|
| [metric] | [target] | [analytics/log/report] |

## Risks
- [Risk and mitigation]

## Open Questions
| Question | Owner | Blocks Planning? |
|----------|-------|------------------|
| [question] | [owner] | Yes/No |
```

## Common Mistakes

- Writing implementation tasks in the PRD. Put tasks in the plan.
- Skipping non-goals, which lets scope expand during planning.
- Using vague requirements like "improve UX" without acceptance criteria.
- Leaving blocking open questions unresolved and still proceeding to implementation planning.
- Adding plan scope that is not backed by a PRD requirement.
- Writing a standalone PRD when the SRS tier already covers the feature — maintain one requirement format, not two. Use the people-written SRS in `docs/specs/srs/` instead.
