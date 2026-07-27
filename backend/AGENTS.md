# Backend Agent Instructions

Scope: applies to work under `backend/`.

Before planning or editing:

- Read `../AGENTS.md`, then this file.
- **Actually load the relevant skill before writing any code — reading its name/description in a list is NOT loading it, and does not count as evidence.** Open the skill content (Claude Code: `Skill` tool; Codex: read `.agents/skills/<name>/SKILL.md`). Skills live at `.claude/skills/` (synced mirror, Claude Code) and `.agents/skills/` (canonical, Codex). Edit skills only in canonical `.agents/skills/`.
- **Hard gate:** for every file you create/edit under `backend/src/`, the owning convention skill (see the mapping below) must have been loaded in this session first. If you are about to write a service/controller/module/entity/DTO and have not loaded `backend-module-conventions`, stop and load it.
- Cross-check new code against an existing sibling under `backend/src/modules/` (e.g. `users/`, `auth/`) — they are the worked reference for the house layout.
- For delegated/subagent work, the prompt and final report must list this `AGENTS.md` file plus the backend skills inspected/used, or explicitly state that no backend skill applies.
- Do not accept backend subagent work that omits this local instruction/local skill evidence.
- Run commands from `backend/` unless root orchestration is explicitly required.
- **Before running any backend command**, read `backend/package.json` `scripts` section to use the correct npm script (e.g. `db:migration:up`, `db:migration:create`, `test`, `lint`). Do not guess or reconstruct commands manually.

Which skill to load (load BEFORE touching the matching files):

| You are touching…                                                                      | Load this skill first                                                                            |
| -------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------ |
| a feature module: `*.module.ts`, `controllers/`, `services/`, `dto/`, folder layout    | `backend-module-conventions`                                                                     |
| an entity, schema, table, migration, persistence/ORM mapping                           | `backend-module-conventions` (entity shape) + root `database-schema-management` (ORM/migrations) |
| a request body/query/param DTO or the global `ValidationPipe`                          | `backend-input-validation`                                                                       |
| shared `src/common/` building blocks; deciding const-vs-enum or module-local-vs-shared | `backend-common-conventions`                                                                     |
| env vars / config (`config.validation.ts`, `app.config.ts`, a new env var)             | `backend-config-conventions`                                                                     |
| DB reads/writes, list/search/report queries, N+1 risks                                 | `backend-database-access`                                                                        |
| throwing/shaping HTTP errors, exception filters                                        | `backend-error-handling`                                                                         |
| user-facing text: error/validation messages, push titles/bodies, locales, `Accept-Language` | `backend-i18n-conventions`                                                                   |
| "do X when Y happens", queues/BullMQ, decoupling producers from side effects           | `backend-event-driven-architecture`                                                              |
| deciding whether logic goes in one service or several; growing a service               | `backend-service-responsibility`                                                                 |
| request throttling / rate limiting                                                     | `backend-rate-limiting`                                                                          |
| two modules depend on each other / `forwardRef` / undefined injected dep               | `backend-avoid-circular-dependencies`                                                            |
| provider scope (request/transient/singleton) decisions                                 | `backend-provider-scope`                                                                         |
| tests/specs                                                                            | `backend-testing-conventions`                                                                    |

Before claiming a backend change is done: confirm (and state) which skills above you loaded, and that the new code matches a sibling module's layout. "I read the skill list" is not acceptable evidence — name the skills you actually opened.

Planning rules:

- Use `[BE]` tasks for backend work.
- If API contracts, schemas, auth, ports, env vars, generated clients, or frontend/mobile consumers are affected, use the root planning flow and `api-contract-management` before implementation.
- Include exact backend verification commands in every plan.
