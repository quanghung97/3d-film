# Verify mobile skill and tooling changes

Use this workflow for changes limited to `.agents/skills/`, `.agents/rules/`, or their helper tooling. Application behavior changes still require [mobile test-first verification](testing.md).

## Before editing

- Read `AGENTS.md`, `rules.md`, and the affected skills and references. Edit canonical `.agents/` files only; `.claude/` is a generated mirror.
- For skill wording, use `writing-skills` when available: run a baseline retrieval/application or pressure scenario, record the actual failure, then rerun against revised instructions. Include time pressure, an existing shortcut, or missing infrastructure when testing discipline rules.
- For helper code, write a focused failing regression test reproducing the tool failure before implementation.
- Preserve unrelated workspace changes and never read files whose names contain `HUMAN`.

## Verify the affected surface

- Check frontmatter, local links, referenced paths/APIs, shell commands, examples, and consistency with the testing policy. Do not enforce a document word/line/token budget; correctness, completeness, and retrieval determine content length.
- Run affected helper test suites. For Figma tools from this mobile package root:

```bash
python3 -m unittest discover -s .agents/skills/figma-mcp/tests -p 'test_*.py'
```

- Validate changed Python helpers with the interpreter and shell scripts with `bash -n <script>`. Avoid leaving bytecode/build output in the repository.
- For Dart examples involving version-sensitive APIs, verify against the installed SDK/package source or analyze a temporary fixture. Do not claim examples compile based only on prose review.
- Check `git diff --check -- .agents AGENTS.md` and inspect the final scoped diff.
- Rerun the baseline scenarios and report remaining blockers honestly. A static link/phrase check does not substitute for a behavioral pressure test.
- For UI policy routing, include: a small animated indicator (scaled endpoints,
  not raw6/24), a Figma screen under deadline (ScreenUtil plus screen-owned
  sections, not one-viewport constants), an already-scaled token/MediaQuery inset
  (no double scaling), same-mounted metric changes, and a backend/docs-only case
  that must not trigger Flutter runtime work. Report static walkthroughs as static;
  do not claim an agent obeyed the policy unless an actual trial ran.

Do not require unrelated Flutter builds, native signing, Firebase access, or device launches to approve documentation-only changes. If a script generates runtime Dart/theme/assets, test the generated contract and applicable consuming widgets as well as the script.

## Evidence in the handoff

Report affected files, concrete corrected behavior, baseline and revised scenario outcomes, commands with actual results, and any unexecuted check with its reason. Keep evidence proportional to the change without omitting material limitations.
