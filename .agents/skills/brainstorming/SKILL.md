---
name: brainstorming
description: Use when creative work, new or changed product features, UI or workflow changes, new or changed components, or observable behavior changes need design decisions
---

# Brainstorming Ideas Into Designs

Help turn ideas into fully formed designs and specs through natural collaborative dialogue.

Start by understanding the current project context, then ask questions one at a time to refine the idea. In existing codebases, this includes using relevant topology and CodeGraph context before design questions when architecture, ownership, dependencies, or affected areas matter. Once you understand what you're building, present the design and get user approval.

A written SRS or requirements document for a feature is still a design input, not an implementation plan. Use this skill to normalize the SRS into an approved design artifact before `writing-plans`, unless the user explicitly says the SRS is already approved and implementation-ready.

<HARD-GATE>
For work this skill applies to, `DO NOT` invoke any implementation skill, write any code, scaffold any project, or take any implementation action until you have presented a design and the user has approved it.

This gate does not apply to trivial mechanical edits, direct bug fixes with clear expected behavior, config-only changes, or explicit user requests to skip design. Route those through systematic-debugging, test-driven-development, executing-plans, or verification-before-completion as appropriate.
</HARD-GATE>

## Anti-Pattern: "This Is Too Simple To Need A Design"

Do not skip design for work that changes product behavior, user workflow, UI, architecture, or scope. "Simple" feature work is where unexamined assumptions cause the most wasted work. The design can be short, but it must be presented and approved before implementation.

For truly mechanical tasks, state assumptions briefly and use the appropriate execution or verification workflow instead of forcing a brainstorm artifact.

**Scale design depth to the actual decisions and risks.** A single screen can require detailed states, error handling, accessibility, and acceptance criteria. Preserve all information needed for accurate design and implementation, regardless of section length. Use the `writing-plans` Plan Tiers to organize the work, not to impose a word budget; avoid unrelated architecture detail.

## Checklist

You MUST create a task for each of these items and complete them in order:

1. **Explore project context** — check files, docs, recent commits, source SRS/requirements when provided, and relevant CodeGraph context when available. When the workspace uses `docs/specs/`, skim any existing `docs/specs/00-constitution.md` and `docs/specs/srs/` so the design respects existing `PRIN-NNN` and `REQ-ID`s
2. **Offer visual companion** (if topic will involve visual questions) — this is its own message, not combined with a clarifying question. See the Visual Companion section below.
3. **Ask clarifying questions** — one at a time, understand purpose/constraints/success criteria
4. **Propose 2-3 approaches** — with trade-offs and your recommendation
5. **Present design** — in sections scaled to their complexity, get user approval after each section
6. **Write brainstorm doc** — save to `docs/specs/planning/[feature]/[detail]-YYYY-MM-DD-brainstorm.md` (`[detail]` is the specific sub-topic, e.g. `restore-purchase` under a `paywall` feature folder; reuse `[feature]` as `[detail]` when the feature name is already specific enough)
7. **Spec self-review** — quick inline check for placeholders, contradictions, ambiguity, scope (see below)
8. **User reviews written spec** — ask user to review the spec file before proceeding
9. **Check house spec coverage** — for feature/behaviour work, confirm the relevant house SRS/Design specs in `docs/specs/srs/` and `docs/specs/design/` (written by people) cover the approved design. Flag any gaps (missing `REQ-ID`, uncovered behaviour) and ask the user to capture them; do not author or edit those specs yourself
10. **Transition to implementation** — invoke writing-plans skill to create implementation plan

## Process Flow

```mermaid
flowchart TD
    context[Explore project context]
    visual{Visual questions ahead?}
    companion["Offer Visual Companion<br/>(own message, no other content)"]
    questions[Ask clarifying questions]
    approaches[Propose 2-3 approaches]
    design[Present design sections]
    approved{User approves design?}
    spec[Write design doc]
    review["Spec self-review<br/>(fix inline)"]
    userReview{User reviews spec?}
    coverage["Check house SRS/Design coverage<br/>(people-written); flag gaps to user"]
    plan((Invoke writing-plans skill))

    context --> visual
    visual -->|yes| companion
    visual -->|no| questions
    companion --> questions
    questions --> approaches
    approaches --> design
    design --> approved
    approved -->|no, revise| design
    approved -->|yes| spec
    spec --> review
    review --> userReview
    userReview -->|changes requested| spec
    userReview -->|approved| coverage
    coverage --> plan
```

**The terminal state is invoking writing-plans.** The only intermediate step between an approved brainstorm and writing-plans is checking that the people-written house SRS/Design specs in `docs/specs/` cover the design (flagging gaps to the user). Do NOT author or edit those specs, and do NOT invoke frontend-design, mcp-builder, or any other implementation skill.

## The Process

**Understanding the idea:**

- Check out the current project state first (files, docs, recent commits)
- For SRS-driven work, read the SRS first, then classify it as either feature/behavior change, pure contract maintenance, docs-only, or bug/debugging. Feature/behavior change stays in brainstorming even when the SRS is detailed.
- Treat the SRS as source input. Preserve its requirements, but surface gaps, conflicts, scope boundaries, and assumptions before proposing design.
- If the work touches existing architecture, ownership, dependencies, domain flows, or affected areas, use MCP CodeGraph for targeted context before asking design questions. Use the smallest owning subrepo index unless the request is explicitly cross-layer.
- Before asking detailed questions, assess scope: if the request describes multiple independent subsystems (e.g., "build a platform with chat, file storage, billing, and analytics"), flag this immediately. Don't spend questions refining details of a project that needs to be decomposed first.
- If the project is too large for a single spec, help the user decompose into sub-projects: what are the independent pieces, how do they relate, what order should they be built? Then brainstorm the first sub-project through the normal design flow. Each sub-project gets its own spec → plan → implementation cycle.
- For appropriately-scoped projects, ask questions one at a time to refine the idea
- Prefer multiple choice questions when possible, but open-ended is fine too
- Only one question per message - if a topic needs more exploration, break it into multiple questions
- Focus on understanding: purpose, constraints, success criteria

**Exploring approaches:**

- Propose 2-3 different approaches with trade-offs
- Present options conversationally with your recommendation and reasoning
- Lead with your recommended option and explain why

**Presenting the design:**

- Once you believe you understand what you're building, present the design
- Scale each section to its complexity with no word or line cap; preserve the requirements, state transitions, tradeoffs, and verification detail needed for correctness
- Ask after each section whether it looks right so far
- Cover: architecture, components, data flow, error handling, testing
- Be ready to go back and clarify if something doesn't make sense

**Design for isolation and clarity:**

- Break the system into smaller units that each have one clear purpose, communicate through well-defined interfaces, and can be understood and tested independently
- For each unit, you should be able to answer: what does it do, how do you use it, and what does it depend on?
- Can someone understand what a unit does without reading its internals? Can you change the internals without breaking consumers? If not, the boundaries need work.
- Smaller, well-bounded units are also easier for you to work with - you reason better about code you can hold in context at once, and your edits are more reliable when files are focused. When a file grows large, that's often a signal that it's doing too much.

**Working in existing codebases:**

- Explore the current structure before proposing changes. Follow existing patterns.
- Prefer existing graph context over broad file reading when it can identify layers, connected components, or affected areas quickly. Confirm graph-derived assumptions against source before turning them into requirements.
- Where existing code has problems that affect the work (e.g., a file that's grown too large, unclear boundaries, tangled responsibilities), include targeted improvements as part of the design - the way a good developer improves code they're working in.
- Don't propose unrelated refactoring. Stay focused on what serves the current goal.

## After the Design

**Documentation:**

- Write the validated design (brainstorm artifact) to `docs/specs/planning/[feature]/[detail]-YYYY-MM-DD-brainstorm.md`
  - Open the file with YAML frontmatter `status: active` (`active | superseded`); when a later brainstorm supersedes this one, set the old file to `status: superseded` so references resolve to the active design.
  - (User preferences for spec location override this default)
- Use elements-of-style:writing-clearly-and-concisely skill if available
- Do not commit the design document unless the user explicitly requested commits or the repo workflow requires it

**Spec Self-Review:**
After writing the spec document, look at it with fresh eyes:

1. **Placeholder scan:** Any "TBD", "TODO", incomplete sections, or vague requirements? Fix them.
2. **Internal consistency:** Do any sections contradict each other? Does the architecture match the feature descriptions?
3. **Scope check:** Is this focused enough for a single implementation plan, or does it need decomposition?
4. **Ambiguity check:** Could any requirement be interpreted two different ways? If so, pick one and make it explicit.

Fix any issues inline. No need to re-review — just fix and move on.

**User Review Gate:**
After the spec review loop passes, ask the user to review the written spec before proceeding:

> "Spec written to `<path>`. Please review it and let me know if you want to make any changes before we start writing out the implementation plan."

Wait for the user's response. If they request changes, make them and re-run the spec review loop. Only proceed once the user approves.

**Implementation:**

- For feature/behaviour work, confirm the people-written house SRS/Design specs in `docs/specs/srs/` and `docs/specs/design/` cover the approved design so requirements are traceable from the plan. If a requirement has no `REQ-ID` yet, ask the user to capture it (frontmatter, REQ-IDs, GIVEN/WHEN/THEN); do not author or edit those specs yourself.
- Then invoke the writing-plans skill to create a detailed implementation plan.
- Do NOT invoke any other implementation skill.

## Key Principles

- **One question at a time** - Don't overwhelm with multiple questions
- **Multiple choice preferred** - Easier to answer than open-ended when possible
- **YAGNI ruthlessly** - Remove unnecessary features from all designs
- **Explore alternatives** - Always propose 2-3 approaches before settling
- **Incremental validation** - Present design, get approval before moving on
- **Be flexible** - Go back and clarify when something doesn't make sense

## Visual Companion

A browser-based companion for showing mockups, diagrams, and visual options during brainstorming. Available as a tool — not a mode. Accepting the companion means it's available for questions that benefit from visual treatment; it does NOT mean every question goes through the browser.

**Offering the companion:** When you anticipate that upcoming questions will involve visual content (mockups, layouts, diagrams), offer it once for consent:

> "Some of what we're working on might be easier to explain if I can show it to you in a web browser. I can put together mockups, diagrams, comparisons, and other visuals as we go. This feature is still new and can be token-intensive. Want to try it? (Requires opening a local URL)"

**This offer MUST be its own message.** Do not combine it with clarifying questions, context summaries, or any other content. The message should contain ONLY the offer above and nothing else. Wait for the user's response before continuing. If they decline, proceed with text-only brainstorming.

**Per-question decision:** Even after the user accepts, decide FOR EACH QUESTION whether to use the browser or the terminal. The test: **would the user understand this better by seeing it than reading it?**

- **Use the browser** for content that IS visual — mockups, wireframes, layout comparisons, architecture diagrams, side-by-side visual designs
- **Use the terminal** for content that is text — requirements questions, conceptual choices, tradeoff lists, A/B/C/D text options, scope decisions

A question about a UI topic is not automatically a visual question. "What does personality mean in this context?" is a conceptual question — use the terminal. "Which wizard layout works better?" is a visual question — use the browser.

If they agree to the companion, read the detailed guide before proceeding:
`references/visual-companion.md`
