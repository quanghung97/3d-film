# UI/layout evidence workspace

Applies whenever adding or modifying UI or layout, including small visual edits,
components, screens, themes, typography, assets, and responsive behavior. It is not
limited to Figma work and does not apply to backend-only or documentation-only work.

- Before claiming completion, capture the affected rendered UI and save/copy it to
  `<workspace-root>/.ui-workspace/<feature-kebab-case>/app_screenshots/`. The workspace
  root is the directory containing the parent `AGENTS.md`, not the current subrepo.
  “Upload to .ui-workspace” means saving local evidence, not publishing externally.
- Use descriptive names:
  `<screen-or-component>--<state>--<device-or-viewport>--<locale>--<theme-or-mode>--<YYYYMMDD-HHmmss>.<ext>`.
  Example: `home-transit-orbit--ongoing-focus--iphone-14-pro-max--vi--western--20261008-153000.png`.
  Never use generic names such as `screenshot.png`, `final.png`, or `test.png`.
- Preserve existing evidence; use a fresh timestamp for each revision. Capture before
  and after when the previous state is available, naming the state `before-...` and
  `after-...`. Include affected states and a representative viewport; add narrow,
  large-text, or other layouts when the change affects them.
- Save a short verification note under the feature's `reports/` directory with
  descriptive naming, listing the changed UI, capture paths, viewport/device,
  locale/theme, checks actually run, and any blocked capture. Put Figma references,
  overlays and differences in the existing `figma_screenshots/` and `diff/` folders
  when applicable; do not fabricate comparison evidence for non-Figma work.
- Open and inspect a size-bounded version of each relevant screenshot. A screenshot
  obscured by a system dialog is blocked evidence, not a verified final UI capture.
  If rendering/capture is unavailable, report the prerequisite and keep visual
  verification explicitly unverified; tests alone do not satisfy this rule.
- Keep `.ui-workspace/` local and Git-ignored. Do not store credentials or sensitive
  user data in evidence; prefer controlled fixtures and redact when necessary.
  Respect the chat ingest limit: return paths and concise results, never dump the
  workspace or full-size image/log payloads into the conversation.
- The final handoff must include the feature workspace path and say which captures
  were inspected. This evidence supplements, never replaces, required behavior tests.
