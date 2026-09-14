---
name: test-driven-development
description: Use when adding or fixing meaningful testable behavior; use existing tests for behavior-preserving refactors and appropriate validation for mechanical edits.
---

# Test Behavior Before Changing It

For meaningful testable features and bug fixes:
1. Write or extend the smallest test for the expected behavior. Reuse an existing failing test if it already reproduces the issue.
2. Run it and confirm the intended behavioral failure, not a setup/import error.
3. Implement the minimal fix and rerun the focused tests.
4. Refactor only if needed, then rerun affected checks.

Choose tests by risk and affected boundaries. Cover applicable failure cases, authorization, duplicate processing, money, and data integrity. Use integration tests when correctness depends on component interaction; use unit/widget tests for isolated logic/state. Follow the owning subrepo's specific testing policy.

For behavior-preserving refactors, establish and retain existing passing tests. For docs, formatting, generated output, or low-impact configuration, use relevant structural/generation/config checks; do not manufacture a failing test or request permission to use appropriate validation.

If implementation already exists, keep it and add a regression test. When practical, demonstrate that the test catches the original fault using an isolated comparison or temporary, safely restored change. Do not delete work to recreate a test-first history, and do not overwrite unrelated user changes.

Assert observable behavior; avoid tests that merely duplicate the implementation. Reuse fixtures and mock external boundaries where appropriate. Read `references/testing-anti-patterns.md` if test design or mocking presents a specific problem.

A blocked test is not a passing test. Report the limitation and alternative evidence. After focused checks pass, broaden only for affected shared behavior, required repository checks, or unresolved risk. Reuse results while relevant code and dependencies are unchanged.
