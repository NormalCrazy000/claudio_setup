---
name: planning-tasks
description: Turns a requirement into an approved roadmap document before any code is written - reads the relevant code, asks the user targeted questions about how the task should be done, then writes a ROADMAP markdown file with decisions, scope, ordered steps, tests to write per step, risks and definition of done. Use when the user gives a requirement, feature request, bug report, issue (including an ISSUE-N.md file), or asks to plan, design, analyze, or prepare a roadmap for a task.
---

# Planning tasks

Input: a requirement (text from the user, an issue link, or an `ISSUE-N.md` file created by `issue-branches`).
Output: one roadmap file, approved by the user.

**Hard rules:**
- This skill never writes or modifies production code or tests. The only file it creates is the roadmap.
- Never write the roadmap before the user has answered the questions in step 2.
- Never ask what you can find out by reading the code or the project docs.

Copy this checklist into your response and tick it as you go:

```
Planning progress:
- [ ] 1. Requirement and code explored
- [ ] 2. Questions asked and answered
- [ ] 3. Roadmap written
- [ ] 4. Roadmap approved
```

## 1. Explore (read-only)

1. Restate the requirement in 2-3 sentences. If it comes from an issue, read its description and comments.
2. Read the project instructions (CLAUDE.md, AGENTS.md, README, CONTRIBUTING) to learn the commands and conventions.
3. Find and read the code the task touches, its callers, and its tests. Look for existing utilities to reuse.
4. For bugs: locate the probable cause in the code. Mark what you **verified** in the code vs. what is a **hypothesis**.

## 2. Ask the questions

Ask in **one round**, using the agent's question tool if available (e.g. AskUserQuestion), otherwise a numbered list. Only questions whose answer changes the roadmap. Typical topics:

- **Scope**: what is included and what is explicitly out.
- **Behavior**: expected results on edge cases and errors.
- **Approach**: when there are real alternatives (e.g. new module vs extending an existing one), present them with a recommendation.
- **Constraints**: backward compatibility, API/data format changes, performance, dependencies allowed.
- **Acceptance**: how the user will judge the task as done.

For each question offer concrete options and mark the recommended one. If an answer opens a new important doubt, ask a short follow-up round; do not exceed two rounds.

## 3. Write the roadmap

**Location**: if an `ISSUE-N.md` exists in the repo root, write `ROADMAP-N.md` next to it. Otherwise write `ROADMAP-<slug>.md` in the repo root (slug = short kebab-case of the task). If the user indicated another path, use that.

Always in English. Use this template:

```markdown
# Roadmap: <task title>

- **Source:** <issue link / ISSUE-N.md / "user request">
- **Date:** <YYYY-MM-DD> · **Base:** <branch> @ <short sha>

## Goal
What changes for the user/system, in 2-3 sentences.

## Decisions
Answers from the user, as decisions: "We will ... because ...".

## Scope
- **In:** ...
- **Out:** ...

## Relevant code
- `path/to/file.ext:LINE` — why it matters (Verified / Hypothesis)

## Steps
### Step 1 — <title>
- **Files:** `path/a`, `path/b`
- **Tests to write first:** behaviors to cover, edge cases, error cases.
- **Implementation:** what to change, in prose (no code).
- **Done when:** tests pass + checks pass.

### Step 2 — ...

## Risks
Breaking changes, migrations, data, performance, security. "None" is valid.

## Definition of done
- [ ] All steps done with the `developing-test-first` workflow
- [ ] Full test suite, lint, formatter, type check and analyzers passing
- [ ] <acceptance criteria from the user>
```

Rules for steps:
- Ordered so each step leaves the code building and tests passing.
- Each step is small enough for one reviewable commit.
- Each step lists the tests to write first: they are the input for `developing-test-first`.

## 4. Approval

Show the roadmap path and a short summary, then stop and wait. Apply the user's changes to the file and show it again until approved.

Do not commit the roadmap unless the user asks. When approved, tell the user that implementation proceeds step by step with the `developing-test-first` skill.
