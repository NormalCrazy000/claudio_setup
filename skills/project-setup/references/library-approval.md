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

## The library card

Before asking, present one card per library. Every field is checked now (registry,
official site, repository), not remembered. If a field can't be verified, say so.

```
### <name> <version to pin>
- What it is: <one or two sentences, in plain words>
- What it does here: <the concrete job in this project, and where it runs:
  runtime / dev only / CI only>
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
- Install: <the exact command or config change, e.g. `uv add --dev ruff==<v>`>
```

## The question

- Ask **explicitly**, one decision per library: install it, don't install it, or use one
  of the alternatives. Use the harness's question tool if it has one (e.g.
  `AskUserQuestion`), otherwise a numbered list the user answers line by line.
  Several cards can be presented together, but each needs its own answer: approving a
  plan, a table or a phase is **not** approval of the libraries in it.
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
