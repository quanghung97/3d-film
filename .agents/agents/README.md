# Shared Agent Definitions

This directory is the canonical source for reusable agent personas.

Agents define role, inputs, responsibilities, constraints, and output format.
Skills define workflows and reference material. `tools:` frontmatter is
Claude-compatible metadata for wrappers;

## Context Model

Each file in this directory defines one reusable agent role. In workflow usage,
treat each named agent step as its own context boundary:

- Prefer a native subagent, teammate, or background-agent runtime when the
  platform supports one.
- If no separate runtime is available, simulate independent context by starting
  a fresh scoped prompt with only the selected agent definition, directly
  relevant skills, and the handoff packet.
- Do not rely on prior conversation history crossing the agent boundary.

Use `.agents/workflows/` for workflow order and handoff rules. A workflow file
tells the controller which role definitions to apply, when to spawn independent
workers, and what each agent must pass forward.

## Recommended Roster

| Agent | Purpose |
| --- | --- |
| `requirements-analyst` | Requirements, user stories, acceptance criteria, scope, and stakeholder tradeoffs. |
| `solution-planner` | Converts approved specs into implementation plans. |
| `codebase-explorer` | Read-only architecture, dependency, and affected-area investigation. |
| `tdd-implementer` | Bounded feature or bugfix implementation using TDD. |
| `api-contract-reviewer` | Producer-consumer contract review. |
| `security-reviewer` | Exploit-path review for auth, input, secrets, and public surfaces. |
| `quality-reviewer` | Post-implementation review for correctness, tests, and scope. |
| `release-finisher` | Verified handoff, PR, merge, or cleanup guidance. |
| `parallel-dispatcher` | Splits independent work into safe subagent tasks. |

## Usage Rule

Do not load every agent. Select one agent by task type, read only that file, and
combine it with the relevant skills listed inside the agent body.

## Handoff Rule

Agents should return the output format requested in their own definition plus a
compact handoff packet for the next agent. The next agent receives the packet,
source artifact references, and only the extra context needed for its role.

Use the shared packet schema in `.agents/workflows/README.md`. The packet must
include `workflow_status`, `next_agent`, and `handoff_summary`; include source
artifact paths instead of pasted transcripts or full logs.

When an agent has its own `Status` value, map it to `workflow_status` using the
table in `.agents/workflows/README.md`. Do not invent new workflow gate values
inside individual agents.
