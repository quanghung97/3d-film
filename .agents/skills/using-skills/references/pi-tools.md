# Pi Tool Mapping

Skills use Claude Code tool names. When you encounter these in a skill, use your platform equivalent:

| Skill references | Pi equivalent |
| --- | --- |
| `Read` (file reading) | `read` |
| `Write` (file creation) | `write` |
| `Edit` (file editing) | `edit` |
| `Bash` (run commands) | `bash` |
| `Grep` (search file content) | `grep` when active; otherwise `bash` with `rg`/`grep` |
| `Glob` (search files by name) | `find` or `bash` with shell globs |
| `Skill` tool (invoke a skill) | Pi native skills: load the relevant `SKILL.md` with `read`, or let the human use `/skill:name` |
| `Task` tool (dispatch subagent) | Use an installed subagent tool such as `subagent` from `pi-subagents` if available (see [Subagents](#subagents)) |
| `TodoWrite` (task tracking) | Use an installed todo/task tool if available, otherwise track tasks in the plan or `TODO.md` |

## Skills

Pi discovers skills from configured skill directories and installed Pi packages, exposed through a package's `pi.skills` manifest entry. Pi does not expose Claude Code's `Skill` tool, but the agent should still follow the skills rule: when a skill applies, load and follow it before responding.

## Subagents

Pi core does not ship a standard subagent tool. The `pi-subagents` package is a strong optional companion and provides a `subagent` tool with single-agent, chain, parallel, async, forked-context, and resume/status workflows. If no subagent tool is available, do not fabricate `Task` calls; execute sequentially in the current session or explain that the optional subagent capability is not installed.

## Task lists

Pi core does not ship a standard task-list tool. If a todo/task extension is installed, use its documented tool. Otherwise use plan files, checklists in Markdown, or a repo-local `TODO.md` for task tracking. When a skill refers to `TodoWrite`, treat that as the task-tracking action above.
