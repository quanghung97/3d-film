# Commit messages

- Use `<type>(<scope>): <short description>` for every commit.
- Types include `feat`, `fix`, `refactor`, `perf`, `docs`, `test`, `build`, `ci`, `chore`, and `revert`; choose the type that describes the change.
- Scope identifies the owning area, such as `mobile`, `backend`, `frontend`, `infra`, or `docs`. Use `repo` for workspace-wide rules or changes spanning multiple areas.
- Keep the entire commit message to at most two lines. Prefer one concise subject line; do not add a long body.
- Do not append AI attribution, model names or versions, `Co-Authored-By` trailers, or “Generated with” signatures. Preserve the configured Git author; do not invent an AI author.
- Commit and push only when the user requests them. Stage only the intended changes, verify the scoped diff, and never force-push unless explicitly authorized.
