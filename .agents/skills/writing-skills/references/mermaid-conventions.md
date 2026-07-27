# Mermaid Conventions

Use Mermaid flowcharts for process diagrams in skills.

## Code Fence

Start every diagram with:

```mermaid
flowchart TD
```

Use `flowchart LR` only when a short cycle reads better left-to-right.

## Node Types

| Meaning | Mermaid shape | Example |
|---------|---------------|---------|
| Entry or exit | Circle | `start((Process starts))` |
| State | Rounded | `state([Test is failing])` |
| Decision | Diamond | `check{Is test passing?}` |
| Action | Rectangle | `action[Write test first]` |
| Command | Styled rectangle | `cmd["npm test"]:::command` |
| Warning | Styled rectangle | `stop["STOP: Do not skip verification"]:::warning` |

## Edge Labels

Prefer labeled edges for decisions:

```mermaid
flowchart TD
    check{Is test passing?}
    fix[Fix implementation]
    refactor[Refactor]

    check -->|yes| refactor
    check -->|no| fix
```

Use short labels: `yes`, `no`, `approved`, `blocked`, `re-review`.

## Style Classes

Use classes only when color communicates meaning:

```mermaid
flowchart TD
    stop["STOP: Do not continue"]:::warning
    done((Complete)):::success

    classDef warning fill:#ffcccc,stroke:#990000,color:#000
    classDef success fill:#ccffcc,stroke:#008000,color:#000
```

## Naming

- Questions end with `?`.
- Actions start with verbs.
- Commands are literal commands.
- Node ids are short, lower camel case, and meaningful.
- Labels are human-readable; ids are implementation details.

## When To Use Diagrams

Use flowcharts only for:

- Non-obvious decisions.
- Process loops where an agent might stop too early.
- "When to use A vs B" choices.

Do not use flowcharts for:

- Reference material: use tables or lists.
- Code examples: use code blocks.
- Linear instructions: use numbered lists.
