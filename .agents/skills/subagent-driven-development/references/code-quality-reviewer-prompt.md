# Code Quality Reviewer Prompt Template

Use this template when dispatching a code quality reviewer subagent.

**Purpose:** Verify implementation is well-built (clean, tested, maintainable)

**Only dispatch after spec compliance review passes.**

```
Subagent (general-purpose):
  Use template at requesting-code-review/references/code-reviewer.md

  DESCRIPTION: [task summary, from implementer's report]
  PLAN_OR_REQUIREMENTS: Task N from [plan-file]
  BASE_SHA: [commit before task]
  HEAD_SHA: [current commit]
```

**In addition to standard code quality concerns, the reviewer should check:**
- Does each file have one clear responsibility with a well-defined interface?
- Are units decomposed so they can be understood and tested independently?
- Is the implementation following the file structure from the plan?
- Did this implementation create new files that are already large, or significantly grow existing files? (Don't flag pre-existing file sizes — focus on what this change contributed.)

- If the change touches a subrepo, did the implementer report the nearest `AGENTS.md` and relevant local `.agents/skills` used? If missing, flag it as an Important process/quality issue.
- If reviewing inside a subrepo, read the nearest `AGENTS.md`, inspect that subrepo's `.agents/skills`, and load any relevant local review/code-quality skills before approving.

**Code reviewer returns:** Strengths, Issues (Critical/Important/Minor), Assessment
