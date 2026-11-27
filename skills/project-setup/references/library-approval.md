# Library approval: describe, then ask

No external library is ever installed or used without the user's explicit **yes** for
that specific library. This covers everything that is downloaded from outside the repo:

- runtime dependencies (frameworks, SDKs, clients, utility libraries)
- dev dependencies (test frameworks, linters, formatters, analyzers, doc generators)
- build plugins (Gradle/Maven/sbt plugins, Vite/webpack plugins…)
- pre-commit hooks, CI actions, Docker images and standalone binaries (gitleaks, lychee, Trivy…)
- a **major** version bump of a dependency already present

Not covered: the language's standard library, and the build tool or package manager the
user already approved as a technology decision (those were decided in an ADR).

**Nothing is ever merged automatically**, by any skill or bot. Renovate/Dependabot only
open pull requests (automerge off); the user reviews and merges each one. A patch or
minor bump of an already approved dependency needs no card: the PR is the request. A
**major** bump or a **new** package needs the card and the yes like any other: the bot
labels those PRs `needs-approval`. Bot PRs don't need to touch `docs/dependencies.md`,
which lists no versions.

## Where it runs: local + CI, or CI only

The user's machine stays clean: nothing global, no Docker, no extra services just to run
a check. Every tool gets one of two classes, decided before the card is shown:

- **Native → local + CI.** The project's own build tool or package manager downloads,
  pins and runs it, with nothing to install on the machine beyond the toolchain already
  needed to build the project. Examples: a Maven/Gradle/sbt plugin (Spotless, Checkstyle,
  SpotBugs, OWASP Dependency-Check plugin, JaCoCo), an npm/pnpm `devDependency` in a
  Node project, a uv dev-group package in a Python project, a `go.mod` tool directive,
  a cargo component. It runs locally through the project's commands and in CI.
- **Separate install → CI only.** Anything that would need, on the user's machine, a
  global or system install, another language runtime the project doesn't already use
  (Node for a Java project, Python for a Go project…), a downloaded binary, a Docker
  image or a running service. Examples: gitleaks, Trivy, lychee, OSV-Scanner, Semgrep,
  hadolint, mermaid-cli (Chromium), markdownlint-cli2 outside a Node project. It runs
  **only in CI** by default, as a pinned action or image: not installed locally (unless
  the user opts in, see below), not added to pre-commit, and listed in `AGENTS.md` under
  *CI only* with where to read its results.

The same applies to libraries that are native but need Docker or a service at test time
(Testcontainers, an embedded browser): their tests go in a separate group (Maven profile,
Gradle task, test tag/marker) that runs in CI only, while the default local test command
stays free of Docker.

**Also locally? Ask.** For every CI-only tool (and every Docker-only test group), ask
the user a second, separate question after the install one: keep it **CI only**
(the default, and the recommended answer) or **also run it locally**. Say exactly what
the local option would put on their machine: the binary or image, its size, whether it
needs Docker or a background service, whether it's global. No answer, or an unclear one,
means CI only.

If the user says yes to local, install it in the least invasive way available, and
always pinned to the same version as CI:
1. project-local, without touching the system: a script in the repo (e.g.
   `scripts/tools/<tool>.sh`) that downloads the pinned release into a git-ignored
   `.tools/` directory and verifies its checksum, or a one-shot `docker run --rm` of the
   pinned image if the user already has Docker
2. a global install only if the user asks for it explicitly

Then add its local command to `AGENTS.md` (marked *optional, local by user's choice*),
and set *Runs* to `CI + local (user's choice)` in `docs/dependencies.md`. Removing it
later means deleting `.tools/<tool>` or the image: say how.

When both exist, prefer the native variant (e.g. the Dependency-Check Maven plugin over
the OSV-Scanner binary in a Maven project), so the check also runs locally. If the
native variant is much weaker, say so on the card and let the user choose.

## The library card

Before asking, present one card per library. Every field is checked now (registry,
official site, repository), not remembered. If a field can't be verified, say so.

```
### <name> <version to pin>
- What it is: <one or two sentences, in plain words>
- What it does here: <the concrete job in this project: runtime / dev / CI>
- Runs: <local + CI (native: through <build tool / package manager>)
  | CI only (needs <global install / runtime / binary / Docker / service>)>
- If also local (CI-only tools): <what it would install on the machine, size, Docker or
  service needed, how to remove it>
- Why this one: <the reason over the alternatives>
- Alternatives: <1–2 other libraries, plus "no library" (write it ourselves or skip it)
  and what that would cost>
- Licence: <SPDX id; flag copyleft (GPL/AGPL/LGPL) or unusual terms>
- Maintenance: <maintainer/organisation, last release date, release cadence,
  open security advisories>
- Footprint: <number of transitive dependencies, install size where it matters,
  native code or post-install scripts>
- Risks: <lock-in, telemetry or code uploaded to a third party, known issues,
  anything the user should know>
- Install: <the exact command or config change, e.g. `uv add --dev ruff==<v>`, or the
  pinned CI step for a CI-only tool>
```

## The question

- Ask **explicitly**, one decision per library: install it, don't install it, or use one
  of the alternatives. Use the harness's question tool if it has one (e.g.
  `AskUserQuestion`), otherwise a numbered list the user answers line by line.
  Several cards can be presented together, but each needs its own answer: approving a
  plan, a table or a phase is **not** approval of the libraries in it.
- For a CI-only tool, ask the second question too (see *Also locally?* above).
- Wait for the answer. No answer, or an unclear one, means **no**.
- **Yes**: install exactly the approved version, then record the choice (the ADR for a
  technology decision, the spec or MR for a feature dependency) and add its row to
  `docs/dependencies.md` ([template](../assets/dependencies-template.md)) in the same
  commit as the install. Removing or replacing a library removes or updates its row.
- **No**: don't install it. Propose the alternative or the no-library path, or record the
  gap (e.g. a missing gate in `TODO.md` under *Later*, or in the MR) and go on without it.
- A library that turns out to need **another** external library (a plugin's peer
  dependency, an extra CI action) gets its own card and question. Transitive dependencies
  pulled in automatically by the package manager don't, but their count goes in the
  *Footprint* field of the card.
