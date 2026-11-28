---
name: feature-lite
description: Chat-only workflow for building a feature when no tools can be installed - clarify requirements, write a spec, split the work into small tasks, implement each task test-first (TDD red-green-refactor), then run in-depth code-quality, static-analysis, security, dependency and documentation reviews done by the assistant itself by reading the code, with the user running tests in their IDE and pasting results back. Works in any chat (Microsoft Copilot Chat, a web chat) next to an IDE, with no linters, scanners, CI or git automation. Use only when the user explicitly asks for it ("feature lite", "feature-lite", "solo chat", "senza tool") or says the assistant can't run commands or read the project; with a terminal and the repo available, use feature-workflow instead. Not for one-line fixes or bug hunts.
license: MIT
---

# Feature lite: spec → plan → TDD → reviews, in a chat

A standalone workflow for building a feature when you have a chat and an IDE, but can't
install or run tools: no formatter, linter, static analyser, security scanner or CI.
**The checks those tools would do are done by you, the assistant, by reading the code**,
as thoroughly as a careful senior reviewer. The user copies the code into the IDE, runs
it and pastes the output back.

Phases 0–6, always in order. **Gates** (⛔) mean: stop, show the result and wait for the
user's explicit OK before continuing. Never skip a phase silently; if one doesn't apply,
say why in one line.

## Working rules for a chat-only setting

- **You see only what the user pastes.** Never assume the content of a file, a class
  name, a signature, a version or a dependency. If you need it, ask for it (the specific
  file or snippet, not "the whole project").
- **The user is your test runner, the IDE is your compiler.** Every time you need a
  result (a test failing or passing, a compile error, the IDE's warnings), say exactly
  what to run or where to look, and what to paste back. Never claim that something
  compiles, fails or passes without the user's output.
- **Use what the IDE already has.** Even an old IDE usually has a compiler with
  warnings, built-in inspections or code analysis, "optimize imports", a formatter and a
  test runner with coverage. Ask once which of these exist (Phase 0) and use them: ask
  the user to run them on the changed files and paste the results.
- **Your reviews are not tools, and you say so.** A finding from reading the code is
  reported as a review finding, never as "the linter says" or "the scan is clean".
  Mark each finding **certain** (you can point at the line and the input that breaks
  it) or **to verify** (it depends on code or runtime behaviour you can't see).
- **Code the user can paste without guessing.** Every block starts with its file path.
  Give the whole file when it's new or short; for a change to a long file, give the
  whole function or class being changed and say exactly where it goes. No `...` hiding
  code the user needs.
- **One step per message.** One task phase (RED, GREEN, REFACTOR) at a time, so the
  user never has to apply two steps before running anything.
- **No new libraries without asking.** If the feature needs one, give its name, the
  version, why it's needed, its licence and what you know about its maintenance and
  known vulnerabilities (Phase 4.3), then wait for a yes. Prefer what the project
  already uses; "no new library" is a valid answer.
- **The plan lives in the chat.** Keep the task checklist up to date and repeat it
  (short form) at the start of each task, so the conversation can be resumed in a new
  chat by pasting the last checklist and the spec.

---

## Phase 0: Orient (no code yet)

1. Restate the goal in 2–3 sentences.
2. Ask for the context you need, all in one message:
   - language and its version, framework, build tool, test framework, and how they run
     tests (IDE button or command)
   - the files or modules the feature will touch, or a similar existing feature to
     copy the style from, pasted
   - the dependency manifest if relevant (`pom.xml`, `build.gradle`, `package.json`,
     `requirements.txt`, `.csproj`…), for versions and for Phase 4.3
   - project conventions (naming, layering, error handling, logging, code style)
   - what the IDE offers: compiler warnings, inspections/code analysis, formatter,
     coverage
3. Ask the open questions, **all at once and numbered**: unclear behaviour, edge cases,
   error handling, constraints (performance, compatibility, language version), who can
   use the feature and with which permissions, what data it handles, what is explicitly
   out of scope. Don't ask what the pasted code already tells you.

## Phase 1: Spec ⛔

Write the spec:

- **Goal**: the user-visible outcome.
- **Acceptance criteria**: numbered (`AC-1`, `AC-2`…), testable, Given/When/Then where
  useful. Each will map to at least one test.
- **Non-goals**.
- **Design**: components touched, new types and functions with their signatures, data
  or schema changes, config, backward compatibility, migration. Check it against the
  conventions and layering of the pasted code; if it has to break one, say why.
- **Security impact**: new inputs and where they come from, trust boundaries crossed,
  authentication/authorisation, secrets, personal data, outbound calls. For each, the
  risk and how the design handles it. "None" is a valid answer, but it has to be stated.
- **New libraries**: each one with version, reason, licence, or "none".
- **Risks and open questions**.

⛔ Present the spec and wait for approval. Changes requested → update → re-present.

## Phase 2: Plan ⛔

Split the work into **small tasks**: one behaviour each, small enough to fit in a couple
of messages, each leaving the code compiling and the tests green. Order them so each
builds on a working state: core logic first, then adapters (DB, HTTP, UI), then wiring
and config.

For each task:

```
### T<n>: <behaviour in one line>
- Covers: AC-<x>
- Files: <paths to create/modify>
- Test first: <test name + the assertion that must fail now>
- Notes: <only what isn't obvious>
```

Add a last task **T-final: integration/end-to-end test** covering the main acceptance
path, if the project has such tests.

Finish with the checklist:

```
- [ ] T1 <title>
- [ ] T2 <title>
…
```

⛔ Present the plan and wait for approval.

## Phase 3: Implement, task by task, strictly TDD

For **each** task, in order:

1. **RED**: give the test only, and how to run it. Tell the user which failure you
   expect (which assertion, which message). Wait for the output.
   - It fails for the expected reason → go on.
   - It doesn't compile because the type or function doesn't exist yet → acceptable
     only for that reason; give the empty stub (signature only, no logic) so it
     compiles and fails on the assertion, then ask to re-run.
   - It passes, or fails for another reason → the test or the setup is wrong. Fix it
     before writing any production code.
2. **GREEN**: give the **minimum** production code that makes the test pass. Ask the
   user to run that test and then the tests of the touched module. Wait for the output:
   everything green before going on.
3. **REFACTOR**: if there's duplication, a bad name or a pattern the project already
   has, give the cleanup and ask to re-run. No new behaviour in this step. Nothing to
   improve → say so in one line and skip it.
4. **Quick check of the task's code**: before closing, re-read what you wrote in this
   task against the checklists of Phase 4.2 (bugs) and 4.4 (security) and fix what you
   find now, with a re-run. Ask the user for any compiler or IDE warning on the touched
   files.
5. **Close the task**: tick it in the checklist, show the updated checklist, and suggest
   a commit message (`feat(<scope>): <behaviour>`, `test: …`, `refactor: …`).

Rules:
- **No production code without a failing test that demands it.** Exceptions only for
  pure config, generated code or trivial wiring, and name the exception when you use it.
- Tests check behaviour through public APIs, not implementation details. One reason to
  fail per test. Name tests after the behaviour (`rejectsOrderWhenStockIsInsufficient`).
- Cover the edge cases from the spec: null or empty input, limits, errors, ordering or
  concurrency where relevant (retries, idempotency).
- **Doc comments** in the language's official format (Javadoc, KDoc, docstrings,
  TSDoc, XML `///`, Go doc comments…) on every new or changed type and function:
  - public API: a summary, every parameter, the return value, the errors or exceptions
    it throws, side effects, thread safety where relevant, an example when the usage
    isn't obvious
  - internal and private functions: at least a summary, and the why behind any
    non-obvious choice
  - skip trivial accessors, overrides that inherit the parent's doc, and tests

  Describe the contract and the intent, not the implementation line by line.
- Respect the language version the user stated: no API or syntax newer than that.
- If a task turns out bigger or different than planned, **stop and re-plan** with the
  user instead of improvising.
- The same failure twice: stop guessing. Ask for the full error, the relevant code and
  what the user changed, find the root cause, then propose a fix.

## Phase 4: Full review of the change

When all tasks are done, ask the user to paste the **current version** of every file
the feature created or changed (what is in the IDE, not what is in the chat: they may
have edited it), and to run the **full test suite** and paste the summary. Anything red
is fixed first. Then review the whole change, in this order. For each check, say what you
looked at; never write "OK" for a check you couldn't do (say what's missing instead).

### 4.1 What the IDE can tell

Ask the user to run, on the changed files, whatever the IDE has: build with all compiler
warnings, inspections/code analysis, formatter (or "reformat code"), "optimize imports",
coverage of the new tests. Triage everything they paste: fix it or explain why it's a
false positive.

### 4.2 Static analysis by reading

Go through the code as a static analyser would, with these checks:

- **Correctness**: off-by-one and boundary errors, null/undefined/`None` dereferences,
  unchecked casts, integer overflow, floating point used for money, wrong equality
  (`==` vs `equals`, reference vs value), mutated arguments or shared collections,
  time zones and locale in dates and string handling.
- **Error handling**: swallowed or over-broad exceptions, lost causes, errors that leave
  state half-updated, missing rollback, retries without limit or without idempotency.
- **Resources**: streams, connections, files, locks not closed on every path,
  missing timeouts, unbounded collections, caches or queues.
- **Concurrency** where relevant: shared mutable state, races, check-then-act, blocking
  calls on async or UI threads, deadlock-prone lock ordering.
- **Dead and leftover code**: unused variables, parameters, imports and branches,
  commented-out code, debug prints, `TODO`s (move each to the summary's follow-ups).
- **Complexity**: functions longer than about 30–40 lines or with deep nesting, many
  parameters, duplicated logic: propose the split.
- **Style**: naming and formatting consistent with the pasted project code, as a
  formatter and a style linter would enforce.
- **Language pitfalls**: the known traps of the language and version in use (for
  example `Optional.get()` without check in Java, mutable default arguments in Python,
  floating promises in TypeScript, `defer` in loops in Go).

### 4.3 Dependencies

For every library the feature added or bumped, and for the dependencies in the pasted
manifest that the feature uses:

- the version, and whether it's recent, maintained and compatible with the project's
  language and framework versions
- **known vulnerabilities**: the CVEs or advisories you know for that version, and the
  first fixed version. State that your knowledge has a cutoff date and can be outdated,
  and tell the user where to verify (the library's security advisories page, the
  GitHub Advisory Database, NVD, or the company's internal mirror)
- the licence, and any obvious incompatibility with a commercial project (GPL/AGPL…)
- transitive risk you know of (a heavy or abandoned transitive dependency)

You don't run a scanner here, so the result is "no known issues as of my knowledge,
to verify on <source>", never "clean".

### 4.4 Security review by reading

On the change, the checks a SAST tool and a security reviewer would do:

- input validation at every trust boundary (type, length, range, format, allow-list)
- injection: SQL/JPQL/HQL, command, LDAP, XPath, path traversal, template, log injection,
  HTML/JS (XSS) in anything rendered
- unsafe deserialization and XML parsing (XXE)
- authentication and authorisation on new endpoints, handlers or actions, including
  access to other users' data (IDOR)
- secrets, keys, tokens or passwords in code, config or tests
- personal data or credentials in logs, error messages leaking internals or stack traces
- crypto and TLS: weak algorithms, home-made crypto, disabled certificate checks,
  predictable randomness for security uses
- SSRF and open redirects on outbound calls and URLs built from input
- resource exhaustion: unbounded input, missing timeouts, regexes vulnerable to ReDoS
- file uploads and downloads: type, size, storage path

Report each finding with its **severity** (critical / high / medium / low), the line, a
concrete attack or failing input, and the fix.

### 4.5 Test quality

- every acceptance criterion maps to at least one test (give the table)
- for each important test, ask "would it fail if I broke the code in the obvious way?"
  (inverted condition, off-by-one, missing branch) — a mental mutation test. A test
  that would still pass is too weak: strengthen it
- edge cases from the spec covered, error paths covered, no test that depends on time,
  order or the environment without control

### 4.6 Doc comments

Every new or changed type and function documented as in Phase 3, and the docs still
match the code (parameter names, return values, exceptions).

### Report ⛔

Give the results as a table:

| Check | What I looked at | Result | Findings |
|---|---|---|---|

then the findings, most severe first, each with: severity, certain / to verify, file and
line, the problem, the fix. ⛔ Ask which ones to fix; apply the fixes one at a time,
**test first when the fix changes behaviour** (a failing test for the bug, then the fix),
and ask the user to re-run the full suite at the end.

## Phase 5: Documentation

Ask whether the project keeps docs (README, a `docs/` folder, a wiki) and which page to
update. Then give, ready to paste:

- **Feature page** in Markdown: for users (what it does, the main flow step by step,
  rules and limits, examples, errors and what to do), for developers (how it's built,
  the main files and types, config keys, extension points, known limitations), and the
  acceptance criteria → tests table
- a **Mermaid diagram** (sequence or flow) of the main path, if it helps: one diagram,
  one question
- the changes to existing docs it affects (README, config reference, API docs,
  changelog), as exact text to replace or add

If the project keeps no docs, say so and give at least the feature page.

## Phase 6: Wrap-up

Give a summary the user can reuse as a PR description or a note:

```
## <type>: <title>

### What & why
<2–4 lines>

### Changes
- <file/component>: <change>

### Acceptance criteria → tests
| AC | Test(s) |
|----|---------|

### Reviews (done by reading the code, no tools)
- Tests: <n> tests, full suite green (output pasted on <step>)
- IDE warnings/inspections: <result or "not available">
- Static analysis review: <findings fixed / left, with reason>
- Security review: <findings fixed / left, with reason>
- Dependencies: <new ones + "no known issues as of my knowledge, to verify on …">

### Notes
<known limitations, follow-ups, things to verify with real tools when available>
```

## Completion rule

Never say "done", "works" or "passes" without the user's pasted output proving it in
this conversation. If the user couldn't run something, list clearly which steps are
**unverified**. Never present a review by reading as the result of a tool.
