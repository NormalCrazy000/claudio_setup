---
name: developing-test-first
description: Mandatory workflow for writing or changing production code - first write all the tests for the change and see them fail, then write the implementation, then make all tests pass, then make every quality check pass (lint, formatter, type checker, static analyzers). Use whenever implementing a feature, a roadmap step, a bug fix, or any behavior change in testable code, and when the user mentions TDD or test-first.
---

# Developing test-first

Four phases, each done **in one batch** for the whole unit of work (a roadmap step, a feature, a bug fix). Not a micro-cycle of one test at a time: all the tests, then all the code, then green tests, then green checks.

**Hard rules:**
- No production code before its tests exist and have been seen failing. If you wrote production code first, delete it and restart from Phase 1.
- Never edit, skip, or disable a test to make it pass.
- Never silence a check to make it pass (no `noqa`, `@SuppressWarnings`, `# type: ignore`, `eslint-disable`, rule changes in config, lower thresholds) unless the user explicitly approves that specific suppression.
- Never write `TODO`/`FIXME` comments in code. Use the `filing-todo-issues` skill instead.
- Use only the commands defined by the project (CLAUDE.md, README, build files). If a needed command is missing, ask.

Copy this checklist into your response and tick it as you go:

```
Test-first progress:
- [ ] 0. Behaviors and test cases listed; commands identified
- [ ] 1. All tests written, run, failing for the right reason
- [ ] 2. Implementation written
- [ ] 3. All tests passing (new + full suite)
- [ ] 4. Lint, formatter, type checker, analyzers passing
```

## Phase 0 — Prepare

1. If a roadmap exists (`ROADMAP-*.md`), take the current step and its "tests to write first" as input.
2. List the behaviors and the test cases: happy path, edge cases (empty, zero, one, many, limits, null/None), error paths; for bugs, a test that reproduces the bug exactly.
3. If the behavior is ambiguous, ask the user before writing tests.
4. Identify the exact commands for: tests, lint, format check, type check, other analyzers configured in the project (e.g. static analysis, security scanners). Write them down.

## Phase 1 — Write the tests (RED)

1. Write **every** test case from Phase 0 in one go, following the project's test style and [references/test-quality.md](references/test-quality.md).
2. Production code may only get what is needed to make tests compile/import: signatures and stubs that throw "not implemented". No logic.
3. Run the new tests. Every one must fail.
4. Check **why** each fails: it must be the missing behavior (assertion, "not implemented"), not a typo, import error, or broken fixture. Fix the test until it fails for the right reason.
5. A new test that passes immediately: either the behavior already exists (tell the user) or the test is weak (rewrite it).

Show the failing run summary before moving on.

## Phase 2 — Write the code

1. Write the complete implementation for the whole unit of work.
2. Only what the tests require. No extra features or unrelated changes; note ideas for later and offer to file them with `filing-todo-issues`.
3. Write clean code from the start (clear names, no duplication, no dead code): there is no separate refactor phase.

## Phase 3 — Tests pass

1. Run the new tests. Iterate on the **production code** until they all pass.
2. If a test turns out to be wrong, stop, explain why to the user, and change it only after they agree.
3. Run the **full** test suite. Any regression is fixed in the production code, not in the old tests.

## Phase 4 — Checks pass

1. Run, in this order: formatter (apply), lint, type checker, other analyzers.
2. Fix every reported issue in the code, including in tests. Pre-existing issues in untouched files: report them, do not fix them unless asked.
3. After fixes, rerun the full test suite **and** all checks. Repeat until everything is green in the same run.

## Report

- Tests added (names or count), RED summary, GREEN summary.
- Each check run with its result.
- Anything out of scope noticed (offer to open issues for it).

## When this workflow does not apply

Only these cases, and say explicitly that you are skipping it and why:
- No behavior change: docs, comments, formatting, renames (still run tests and checks).
- Configuration or dependency bumps (still run tests and checks).
- Throwaway spikes explicitly requested as such; they are never merged.
- Code that cannot be tested automatically: ask the user first. "Hard to test" is not a reason.
