# Agent Workflows

Workflow files are orchestration playbooks, not standalone agent definitions.

Use a workflow file when the task needs a repeatable sequence such as
requirements intake, planning, implementation, review, and release handoff. The
controller reads the relevant workflow file, then selects the named agent
definitions from `.agents/agents/` as each step becomes relevant.

## Context Rules

- Treat every named agent step as an independent agent context.
- If the platform supports subagents, teammates, or background agents, spawn the
  step in that runtime.
- If the platform cannot spawn a separate runtime, simulate the boundary by
  starting a fresh scoped prompt that includes only the selected agent
  definition, relevant skill references, and the handoff packet.
- Independent workers need explicit task context: owned files, constraints,
  source artifacts, and verification commands.
- Agents hand off automatically when `workflow_status` satisfies the next
  step's input requirements.
- Handoff is controller-mediated. Agents do not share transcripts with each
  other; the controller passes compact handoff packets between them.
- Parallel workers must have disjoint write scopes.

## Handoff Packet

Every workflow step returns a compact handoff packet:

- `from_agent`
- `status`
- `workflow_status`
- `source_artifacts`
- `decisions`
- `assumptions`
- `open_questions`
- `risks`
- `owned_scope`
- `verification`
- `next_agent`
- `handoff_summary`

`workflow_status` is the controller-facing gate. Use:

- `READY`: the next workflow step can start.
- `DONE`: the current step completed and no next agent is needed.
- `FINDINGS`: review found issues that must be routed to a fixer.
- `NO_FINDINGS`: review found no blocking issues.
- `NEEDS_CONTEXT`: the next step needs missing repo or source context.
- `NEEDS_CLARIFICATION`: user or product clarification is required.
- `BLOCKED`: the workflow cannot proceed without external input or state.

Map agent-specific `Status` values to `workflow_status` like this:

| Agent status | workflow_status | Default next action |
| --- | --- | --- |
| `READY_FOR_PLANNING`, `PLAN_READY`, `EVIDENCE_READY`, `PARALLEL_READY` | `READY` | Start `next_agent`. |
| `DONE`, `READY_FOR_HANDOFF`, `READY_FOR_PR` | `DONE` | Stop, or run release handoff if `next_agent` is named. |
| `NO_BLOCKING_FINDINGS`, `NO_CONTRACT_FINDINGS`, `NO_SECURITY_FINDINGS` | `NO_FINDINGS` | Continue to the next review or release step. |
| `FINDINGS`, `CONTRACT_FINDINGS`, `SECURITY_FINDINGS`, `DONE_WITH_CONCERNS` | `FINDINGS` | Route to the named fixer or follow-up reviewer. |
| `NEEDS_CONTEXT`, `NEEDS_REQUIREMENTS`, `SEQUENTIAL_REQUIRED`, `DEFER` | `NEEDS_CONTEXT` | Return to the controller for missing input, sequencing, or scope adjustment. |
| `NEEDS_CLARIFICATION` | `NEEDS_CLARIFICATION` | Stop and ask the user. |
| `BLOCKED` | `BLOCKED` | Stop and report the blocker. |

The controller passes only the relevant packet fields and source references to
the next agent. Do not pass full transcripts.

## Handoff Gates

- Continue automatically when the current agent returns `workflow_status:
  READY`, `workflow_status: DONE`, or `workflow_status: NO_FINDINGS` and
  `next_agent` is named.
- Route `workflow_status: FINDINGS` only to a named fixer or follow-up reviewer;
  do not continue to release from findings.
- Stop and ask the user when the current agent returns `NEEDS_CLARIFICATION`,
  `BLOCKED`, or open questions that block the next step.
- Route review findings back to the implementer only when they include a
  concrete required fix or test.
- Run `release-finisher` only after required verification and review gates have
  fresh evidence.

## Context Budget

- Pass references and summaries, not transcripts.
- Keep handoff packets focused on decisions, risks, changed files, and
  verification evidence.
- Do not make the next agent load the whole workflow, whole plan, full graph, or
  full diff unless that is explicitly required.
- Let the controller keep global workflow state; each agent receives only its
  step context.

## Platform Mapping

- Codex: invoking a workflow is delegation intent. Spawn subagents for workflow
  steps when multi-agent tools are available; otherwise run scoped prompts with
  explicit handoff packets.
- Claude Code: use `.agents/workflows/*.md` as playbooks. Native subagents and
  agent teams provide real separate context.
- Cursor: use workflow files through project rules, Custom Modes, or explicit
  foreground/background prompts. Background Agents provide separate remote
  execution context.
