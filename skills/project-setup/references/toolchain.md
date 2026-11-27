# Toolchain by ecosystem

Starting points, not mandates. Prefer what the repo or the team already uses. Check current
versions and whether the project is still maintained before adopting.

**Local or CI only.** A tool the stack's build tool or package manager installs and runs
(Maven/Gradle/sbt plugin, npm `devDependency` in a Node project, uv dev package in a
Python project, Go tool directive) runs locally and in CI. A tool that needs a separate
install (global binary, another runtime, Docker, a service) runs **only in CI**. Most of
the *Cross-cutting* tools below are CI only; prefer a native equivalent when it exists
(e.g. the Dependency-Check Maven/Gradle plugin, `npm audit`, pip-audit, govulncheck as a
Go tool). Rules: [library-approval.md](library-approval.md#where-it-runs-local--ci-or-ci-only).

## Contents
- JVM: Java
- JVM: Kotlin
- Scala
- TypeScript / JavaScript (incl. Svelte, React)
- Python
- Go
- Cross-cutting (any stack)
- CI pipeline shape

## JVM: Java

| Category | Tools |
|---|---|
| Build | Gradle (Kotlin DSL) + wrapper, or Maven + wrapper |
| Format | Spotless + google-java-format or palantir-java-format |
| Lint / bug patterns | Error Prone (+ NullAway), SpotBugs, PMD, Checkstyle (pick, don't stack all) |
| Security static | SpotBugs + Find Security Bugs, Semgrep |
| Architecture rules | ArchUnit |
| Tests / coverage | JUnit 5, AssertJ, Testcontainers / JaCoCo |
| SCA | OWASP Dependency-Check, OSV-Scanner |

## JVM: Kotlin

| Category | Tools |
|---|---|
| Format | ktlint or ktfmt (via Spotless or the Gradle plugin) |
| Lint / static | detekt (+ formatting rules if not using ktlint), compiler `allWarningsAsErrors` |
| Architecture rules | Konsist or ArchUnit |
| Tests / coverage | JUnit 5 or Kotest, MockK, Testcontainers / Kover |
| Android extras | Android Lint, Gradle version catalog |
| SCA | OSV-Scanner, OWASP Dependency-Check |

## Scala

| Category | Tools |
|---|---|
| Format | scalafmt |
| Lint / static | scalafix, WartRemover, `-Werror` and the recommended `-W` flags (sbt-tpolecat) |
| Tests / coverage | MUnit or ScalaTest, Testcontainers-scala / scoverage |
| SCA | sbt-dependency-check, OSV-Scanner |

## TypeScript / JavaScript

| Category | Tools |
|---|---|
| Package manager | pnpm or npm with lockfile, pinned Node via `.nvmrc` / `engines` |
| Format + lint | Prettier + ESLint (typescript-eslint), or Biome alone |
| Types | `tsc --noEmit` with `strict: true`. Svelte: `svelte-check`. |
| Framework lint | eslint-plugin-svelte, eslint-plugin-react-hooks, … |
| Dead code / deps | knip |
| Architecture rules | dependency-cruiser (or eslint-plugin-boundaries) |
| Tests / coverage | Vitest (+ Testing Library), Playwright for e2e / v8 coverage |
| SCA | `pnpm audit` / `npm audit`, OSV-Scanner |

## Python

| Category | Tools |
|---|---|
| Project / env | uv with `pyproject.toml` and lockfile, pinned Python |
| Format + lint | ruff format + ruff check (enable `S` rules for bandit-style checks) |
| Types | mypy `--strict` or pyright |
| Architecture rules | import-linter |
| Tests / coverage | pytest, testcontainers-python / pytest-cov |
| SCA | pip-audit, OSV-Scanner |

## Go

| Category | Tools |
|---|---|
| Format | gofmt (or gofumpt), goimports |
| Lint / static | go vet, golangci-lint (with staticcheck, gosec, errcheck, revive…) |
| Architecture rules | depguard via golangci-lint, `internal/` packages |
| Tests / coverage | `go test -race -cover`, testcontainers-go |
| SCA | govulncheck, OSV-Scanner |

## Cross-cutting (any stack)

| Category | Tools |
|---|---|
| SAST | Semgrep (local, rules in repo), CodeQL (GitHub). Sonar if the org already has it. |
| Secrets | gitleaks (pre-commit + CI), trufflehog |
| Containers / IaC | Trivy (images, filesystem, IaC), hadolint for Dockerfiles, Checkov |
| Dev dependencies + CI supply chain | Point the SCA at the whole lockfile, dev/test groups included (e.g. no `--omit=dev` / `--prod`; pip-audit on the locked dev group too). Pin CI actions to a commit SHA (zizmor or actionlint to check workflows), Docker images to a digest and scan them with Trivy, pre-commit hooks to a revision. |
| Licences | the ecosystem licence plugin, or OSV-Scanner / Trivy licence scanning, with an allowlist |
| Pre-commit | native to the stack only: husky + lint-staged (Node), pre-commit via uv (Python), a Gradle/Maven hook plugin or a plain `.git/hooks` script (JVM); fast native checks only |
| Dependency updates | Renovate or Dependabot (grouped, with automerge only for patch + green CI) |
| Editor consistency | `.editorconfig` |
| Commits (optional) | Conventional Commits + commitlint |
| SBOM (if required) | CycloneDX plugin for the ecosystem, Syft |
| Markdown lint | markdownlint-cli2 |
| Link check | lychee (`--offline` for relative links into docs and code; online links in a scheduled job) |
| Diagrams | Mermaid in Markdown, validated by rendering with mermaid-cli (`mmdc`) |
| API specs | Redocly CLI or Spectral (OpenAPI), AsyncAPI CLI (`asyncapi validate`) |
| API docs from code | Dokka (Kotlin), Javadoc, TypeDoc, pdoc/mkdocstrings (Python), `go doc` |

## CI pipeline shape

Two workflows, always separate:

**`ci.yml`** (build and quality), on every push and pull request, fast to slow, failing early:

1. Setup with cache (dependencies, build cache).
2. Format check + lint + type check + docs checks (parallel).
3. Unit tests + architecture-rule tests + coverage.
4. Integration tests (containers).
5. Build artefact / image (+ SBOM). Deploy stages only if they're in scope.

**`security.yml`** (every security gate, in one place), on every push and pull request
**and** on a weekly schedule, so new CVEs in old dependencies are noticed even when
nobody touches the code, plus a manual trigger. It doesn't rebuild or retest the
project. Triggers:

```yaml
on:
  push:
  pull_request:
  schedule:
    - cron: "0 6 * * 1"   # weekly, Monday 06:00 UTC
  workflow_dispatch:       # manual "Run workflow" button / `gh workflow run security.yml`
```

The schedule only runs from the default branch, and GitHub disables it on public repos
after 60 days without activity: say so in `AGENTS.md`, with how to check it
(`gh workflow list`, `gh run list --workflow security.yml --event schedule`).

Jobs in parallel:

- SAST (Semgrep, CodeQL…)
- SCA of runtime **and** development dependencies, plus licence check: the native
  scanner through the build tool (e.g. `./mvnw dependency-check:check`, `npm audit`) and/or
  the CI-only one (OSV-Scanner)
- secrets scan (gitleaks) over the history of the branch
- container/IaC scan (Trivy, hadolint, Checkov) if there are Dockerfiles or IaC
- workflow and action check (zizmor/actionlint: actions pinned to a SHA, least
  `permissions`)

On GitHub they are `.github/workflows/ci.yml` and `.github/workflows/security.yml`. On
other providers use the equivalent: for GitLab, `.gitlab/ci/security.yml` included from
`.gitlab-ci.yml`, with a weekly pipeline schedule.

Every job that's a gate, in both workflows, blocks the merge: make it a required check on
the default branch. A failure of the weekly run opens an issue or notifies the team, it
doesn't wait for the next push.
