# Toolchain by ecosystem

Starting points, not mandates. Prefer what the repo or the team already uses. Check current
versions and whether the project is still maintained before adopting.

Native tools run locally and in CI, the others only in CI
([rules](library-approval.md#where-it-runs-local--ci-or-ci-only)). Most *Cross-cutting*
tools are CI only: prefer a native equivalent when one exists.

## Contents
- JVM: Java
- JVM: Kotlin
- Scala
- TypeScript / JavaScript (incl. Svelte, React)
- Python
- Go
- Cross-cutting (any stack)
- CI pipeline shape
- Proving the gates

## JVM: Java

| Category | Tools |
|---|---|
| Build | Gradle (Kotlin DSL) + wrapper, or Maven + wrapper |
| Format | Spotless + google-java-format or palantir-java-format |
| Lint / bug patterns | Error Prone (+ NullAway), SpotBugs, PMD, Checkstyle (pick, don't stack all) |
| Security static | SpotBugs + Find Security Bugs, Semgrep |
| Architecture rules | ArchUnit |
| Tests / coverage | JUnit 5, AssertJ, Testcontainers / JaCoCo |
| SCA | OWASP Dependency-Check (Maven/Gradle plugin), OSV-Scanner |

## JVM: Kotlin

| Category | Tools |
|---|---|
| Format | ktlint or ktfmt (via Spotless or the Gradle plugin) |
| Lint / static | detekt (+ formatting rules if not using ktlint), compiler `allWarningsAsErrors` |
| Architecture rules | Konsist or ArchUnit |
| Tests / coverage | JUnit 5 or Kotest, MockK, Testcontainers / Kover |
| Android extras | Android Lint, Gradle version catalog |
| SCA | OWASP Dependency-Check (Gradle plugin), OSV-Scanner |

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
| SAST | Semgrep (rules in repo), CodeQL (GitHub). Sonar if the org already has it. |
| Secrets | gitleaks, trufflehog |
| Containers / IaC | Trivy (images, filesystem, IaC), hadolint for Dockerfiles, Checkov |
| Dev dependencies + CI supply chain | Point the SCA at the whole lockfile, dev/test groups included (e.g. no `--omit=dev` / `--prod`; pip-audit on the locked dev group too). Pin CI actions to a commit SHA (zizmor or actionlint to check workflows), Docker images to a digest and scan them with Trivy, pre-commit hooks to a revision. |
| Licences | the ecosystem licence plugin, or OSV-Scanner / Trivy licence scanning, with an allowlist |
| Pre-commit | native to the stack only: husky + lint-staged (Node), pre-commit via uv (Python), a Gradle/Maven hook plugin or a plain `.git/hooks` script (JVM); fast native checks only |
| Dependency updates | Renovate or Dependabot, grouped, automerge **off** (Renovate `automerge: false`; Dependabot never merges by itself): every PR waits for the user. Major bumps and new packages labelled `needs-approval` |
| Editor consistency | `.editorconfig` |
| Commits | Conventional Commits + commitlint: optional, **required** when the release tool derives the version from the commits ([release](release.md)) |
| Release | release-please or changesets (release PR the user merges), semantic-release (release on push, only if the user wants it), or a documented script ([release](release.md)) |
| SBOM (if required) | CycloneDX plugin for the ecosystem, Syft |
| Markdown lint | markdownlint-cli2 |
| Link check | lychee: `--offline` for relative links into docs and code in every run; online links only in the weekly run of `ci.yml` |
| Diagrams | Mermaid in Markdown, validated by rendering with mermaid-cli (`mmdc`) |
| API specs | Redocly CLI or Spectral (OpenAPI), AsyncAPI CLI (`asyncapi validate`) |
| API docs from code | Dokka (Kotlin), Javadoc, TypeDoc, pdoc/mkdocstrings (Python), `go doc` |

## CI pipeline shape

Two workflows, always separate (plus `release.yml` if the project releases, with its own
triggers: [release](release.md#the-release-workflow)).

Both use the same triggers, so a pull request runs each workflow once, not twice:

```yaml
on:
  push:
    branches: [main]       # the default branch; branches with a PR run via pull_request
  pull_request:
  schedule:
    - cron: "0 6 * * 1"   # weekly, Monday 06:00 UTC
  workflow_dispatch:       # manual "Run workflow" button / `gh workflow run <file>`
```

**`ci.yml`** (build and quality), fast to slow, failing early:

1. Setup with cache (dependencies, build cache).
2. Format check + lint + type check + docs checks (parallel).
3. Unit tests + architecture-rule tests + coverage.
4. Integration tests (containers).
5. Build artefact / image (+ SBOM). Deploy stages only if they're in scope.

On the weekly schedule `ci.yml` runs only the online link check (the other jobs have
`if: github.event_name != 'schedule'`), so external links that broke are noticed
without rebuilding the project.

**`security.yml`** (every security gate, in one place). Its weekly run notices new CVEs
in old dependencies even when nobody touches the code. It doesn't rebuild or retest the
project. Jobs in parallel:

- SAST (Semgrep, CodeQL…)
- SCA of runtime **and** development dependencies, plus licence check: the native
  scanner through the build tool (e.g. `./mvnw dependency-check:check`, `npm audit`) and/or
  the CI-only one (OSV-Scanner)
- secrets scan (gitleaks) over the history of the branch
- container/IaC scan (Trivy, hadolint, Checkov) if there are Dockerfiles or IaC
- workflow and action check (zizmor/actionlint: actions pinned to a SHA, least
  `permissions`)
- a last job, only on the schedule and only if another job failed, that opens an issue:

```yaml
  report:
    needs: [sast, sca, secrets]          # every other job of the workflow
    if: failure() && github.event_name == 'schedule'
    runs-on: ubuntu-latest
    permissions:
      issues: write
    steps:
      - run: gh issue create --repo "$GITHUB_REPOSITORY" --label security
          --title "Weekly security scan failed ($(date -u +%F))"
          --body "See $GITHUB_SERVER_URL/$GITHUB_REPOSITORY/actions/runs/$GITHUB_RUN_ID"
        env:
          GH_TOKEN: ${{ github.token }}
```

(`ci.yml` gets the same job for the weekly link check, with label `docs`. Create both
labels once during setup: `gh issue create` fails on a label that doesn't exist.)

Every job that's a gate, in both workflows, blocks the merge: make it a required check on
the default branch. The schedule only runs from the default branch, and GitHub disables
it on public repos after 60 days without activity: say so in `AGENTS.md`, with how to
check it (`gh workflow list`, `gh run list --workflow security.yml --event schedule`).

**GitLab.** The same two pipelines: `.gitlab-ci.yml` includes `.gitlab/ci/security.yml`,
and the jobs use `rules:` on `$CI_PIPELINE_SOURCE` (`push`, `merge_request_event`,
`schedule`, `web`) instead of `on:`. The weekly schedule is **not** in the YAML: it's
created in the project's *Build → Pipeline schedules* page, or with
`glab schedule create --cron "0 6 * * 1" --ref main --description weekly`; give the user
that step and check it with `glab schedule list`. The failure issue is created with
`glab issue create` and a project access token with the `api` scope.

## Proving the gates

Every gate is shown to fail on a deliberate violation, then to pass again once it's
reverted (project-setup, Phase 5).

**Violations to use**, one per gate:
- formatter: a badly formatted line
- linter / static analysis: an unused variable
- architecture rules: a domain → adapter import
- dependency scan: a dependency with a known CVE, once as a runtime and once as a
  **dev** dependency, to prove the scan covers both
- docs checks: a broken link in `docs/`, an invalid Mermaid block
- secrets scan: a random high-entropy value with no provider format (e.g.
  `api_key = "<32 random characters>"`, caught by gitleaks' generic rule), never a
  provider-shaped key such as an AWS one: the host's push protection would block the
  push or raise an alert

**Where**: native gates locally. CI-only gates on a CI run of a throwaway branch carrying
the violations (ask before pushing it), then delete that branch locally and on the
remote.

**The security workflow's own triggers**: once it's on the default branch, start it by
hand (`gh workflow run security.yml`, ask before running it) and show the run green,
then show it listed as active with its schedule (`gh workflow list`). The weekly run
itself can't be triggered on demand: the manual run proves the same jobs work.
