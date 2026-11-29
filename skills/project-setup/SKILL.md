---
name: project-setup
description: Defines and scaffolds the architecture a project will be built on, before any feature exists - requirements and quality attributes, technology choices recorded as ADRs, architectural style and module boundaries, testing strategy, and the full toolchain (formatter, linters, static analysis, type checking, SAST, dependency and secrets scanning, coverage, pre-commit, CI, versioning and releases), the docs/ skeleton with its checks, then a walking skeleton that proves every check runs and fails when it should. Use when the user wants to start, bootstrap or scaffold a new project, choose the tech stack, define the architecture, set up lint/static analysis/security tooling or CI, or says "nuovo progetto", "imposta il progetto", "architettura", "scegli le tecnologie", "configura lint e analizzatori". Also for auditing and completing the setup of an existing repo. Not for implementing features (use feature-workflow).
license: MIT
---

# Project setup: requirements → decisions → structure → toolchain → skeleton

This skill builds the **frame**, never the features. Features come later with
`feature-workflow`, which reads what this skill produces.

Phases 0–6, always in order. **Gates** (⛔) mean: stop, show the result and wait for the
user's explicit OK before continuing. Never skip a phase silently. If one doesn't apply,
say why in one line.

**Outputs** (the contract with `feature-workflow`; Phase 5 says how each is made):
- `docs/architecture.md` and one ADR per significant choice in `docs/adr/`.
- `docs/dependencies.md`: everything external the project uses.
- The rest of the `docs/` skeleton, which every feature then fills in.
- `TODO.md` in the repo root: the user's list of things to do in the future.
- `AGENTS.md`: the project's commands and rules for agents. `CLAUDE.md` contains just
  `@AGENTS.md`, so Claude Code, Codex and pi all read the same file.
- For a public repo: `LICENSE`, `SECURITY.md`, `CONTRIBUTING.md`, `CODEOWNERS` and the
  host's security settings ([repo visibility](references/repo-visibility.md)).
- The scaffold: build files, empty module structure, tool configs, CI (`ci.yml` +
  `security.yml`, + `release.yml` if the project releases), a walking-skeleton test.
- If the project releases: `CHANGELOG.md`, the version scheme and the release tool
  ([release](references/release.md)).

**Hard rules:**
- No feature code. The only production code allowed is the walking skeleton
  (entry point, health/version endpoint or command, wiring).
- Every tool you configure must actually run, proven by command output in this session
  (or by a CI run). A tool that's configured but never runs doesn't count.
- **External libraries and tools** follow
  [references/library-approval.md](references/library-approval.md): nothing is installed
  or used without the user's explicit yes on its library card (approving a phase or a
  table is not approval of the libraries in it), and every tool is either **native →
  local + CI** or **separate install → CI only**, unless the user chose to run it
  locally too.
- Every gate must be shown to **fail** on a deliberate violation, then pass again
  (Phase 5). An analyzer that can't fail is decoration.
- Don't pick versions from memory: check the current stable/LTS release (official site,
  registry, `gh release list`) and pin it.
- Prefer few, well-known tools with little overlap over many. Every tool has to earn its place.
- Never run tools that upload code to a third party without asking.

---

## Phase 0: Orient

1. **Greenfield or existing?** If a repo already exists, inventory it first: language and
   versions, build tool, structure, the tools already configured and whether CI runs
   them, test layout. In an existing repo the job is to **fill the gaps, not rewrite**.
2. Ask everything you need, **all at once and numbered**. Don't ask what the repo or
   the user's earlier answers already tell you:
   - what the product does, who uses it, in which form (web app, API, CLI, library,
     mobile, batch job, event-driven service)
   - constraints: languages and frameworks the team knows or must use, deploy target
     (cloud, on-prem, Raspberry, serverless, app store), budget, licences
   - quality attributes that matter and their order: scalability, latency,
     availability, security and compliance (personal data, GDPR), offline use,
     maintainability, time to market
   - data: kinds, volume, relational vs document vs time series, retention
   - integrations: external APIs, auth provider, messaging, payments
   - Git hosting and CI provider (GitHub Actions, GitLab CI…), monorepo or not
   - **repository visibility**: public, private, or private now and public later?
     Always ask, even when the remote already exists (it can change). Public, "public
     later" and "not sure" get the stricter rules of
     [references/repo-visibility.md](references/repo-visibility.md) from day one
   - **releases**: will the project publish versions (a library to a registry, a CLI
     binary, an image, an app build), only be deployed, or never be released? How
     should a release be cut (a release PR the user merges, on every push, by hand)?
     See [references/release.md](references/release.md)
   - what is explicitly out of scope

## Phase 1: Requirements and quality attributes ⛔

Write the first sections of `docs/architecture.md`
([template](assets/architecture-template.md)): context and goal, users and the
main use cases (names only, no detail: those become features), the quality attributes
ranked with a **measurable** target where possible ("p95 < 200 ms at 50 rps", not
"fast"), constraints (repository visibility included), non-goals.

⛔ Present them and wait for approval.

## Phase 2: Technology decisions ⛔

For each significant decision: language and runtime, framework, persistence,
messaging, auth, build tool and package manager, packaging and deployment, frontend
stack if any:

- 2–3 realistic options, compared against the ranked quality attributes and the
  constraints. Include the "boring" option.
- The choice, its consequences, and what would make you revisit it.
- The current stable version, checked, not remembered.

Write one ADR per decision ([template](assets/adr-template.md)). Small coupled choices
can share an ADR. Repository visibility, the project's own licence and the release
strategy (version scheme, how a release is cut, where it's published) always get one.

⛔ Present a summary table (decision → choice → main reason) with links to the ADRs and
wait for approval. Then, for every external library among the choices (framework, ORM,
SDK, auth library…), present its [library card](references/library-approval.md) and ask
explicitly whether to install and use it. A refused library goes back to the options:
update the ADR with the alternative and ask again.

## Phase 3: Architecture and structure ⛔

Add to `docs/architecture.md`:

1. **Style**: default to a **modular monolith with ports and adapters** (domain core
   with no framework dependencies; adapters for DB, HTTP, messaging; wiring at the
   edge) unless the quality attributes justify something else, in which case say which
   one and write an ADR. This is the order `feature-workflow` builds in.
2. **Diagrams** in Mermaid: system context and containers (C4 levels 1–2). Component
   level only where it helps.
3. **Modules and dependency rules**: which module may depend on which. These rules will
   be **enforced by a tool** (see the toolchain reference), not just written down.
4. **Directory layout**: the actual tree, following the ecosystem's conventions.
5. **Cross-cutting conventions**: configuration and secrets (env vars, secret manager,
   never in git), error handling, logging (structured, no personal data), observability
   (metrics, health), API style and versioning, DB migrations, i18n if relevant.
6. **Testing strategy**: the levels (unit, integration with real dependencies via
   containers, e2e/contract), the frameworks, where tests live, naming, what each
   level is for, and the coverage target, if any, for new code. Tests that need Docker
   or a running service (Testcontainers, browsers) go in a separate CI-only group, so
   the default local test command needs nothing beyond the build toolchain (the user
   is asked about running it locally, as for CI-only tools).

⛔ Present them and wait for approval.

## Phase 4: Toolchain ⛔

Pick the tools per category from [references/toolchain.md](references/toolchain.md),
adapting them to the stack. Present them as one table: category → tool → class
(**native: local + CI** or **separate install: CI only**) → runs where (pre-commit /
local command / CI) → fails the build on. Prefer the native variant of a tool when one
exists.

Categories, none skipped silently:
1. Formatter
2. Linter
3. Type checking / compiler strictness (warnings as errors where feasible)
4. Static analysis / bug patterns
5. Architecture rules (module dependency enforcement)
6. Tests + coverage
7. SAST
8. Dependency vulnerability scan (SCA) + licence check, **development** dependencies,
   CI actions and images included. Agree the **allowed licences** with the user here:
   they go in the licence tool's config and at the top of `docs/dependencies.md`
9. Secrets scan
10. Container/IaC scan (if there are Dockerfiles or IaC)
11. Pre-commit hooks: fast native checks only (format, lint)
12. CI pipeline: `ci.yml` (build, lint, tests, docs) and a separate `security.yml`
    (every security gate), both on push to the default branch, PR, weekly and by hand;
    a failed weekly run opens an issue; what blocks a merge
13. Dependency updates (Renovate or Dependabot): pull requests only, **never merged
    automatically**; major bumps and new packages labelled `needs-approval`
14. Documentation checks: Markdown lint, link check (including relative links into the
    code), Mermaid rendering, API spec lint if there are OpenAPI/AsyncAPI specs, and the
    **doc-comment lint** in the language's official format, with the official generator
    in CI ([code-docs reference](../feature-workflow/references/code-docs.md))
15. Release, if the project releases ([release reference](references/release.md)):
    the release tool, Conventional Commits enforced by commitlint when the tool derives
    the version from them, `release.yml`, tag rules. Never an automatic merge of the
    release PR

The toolchain reference has the details of each category: tools per stack, pinning,
pre-commit managers, the two CI workflows.

Adapt the table to the repository visibility
([references/repo-visibility.md](references/repo-visibility.md)): for a public repo the
workflow check (zizmor) is required, the secrets scan is offered locally as well, and
the host's free scanners (secret scanning with push protection, CodeQL, private
vulnerability reporting) are added; for a private one, say which host scanners the plan
actually includes and which CI-only tool covers the gate otherwise.

In an existing repo with many legacy violations, use a **baseline** (fail only on new
issues) instead of a mass reformat or mass fix, and say so in an ADR.

⛔ Present the table and wait for approval. Then present a
[library card](references/library-approval.md) for every tool in it and ask, tool by
tool, whether to install it, and for each CI-only tool whether they want it locally
as well (default: CI only). For a refused tool, offer the alternative or leave the
category uncovered: write it in the table as *not covered (user's choice)* and later under
*Later* in `TODO.md`.

## Phase 5: Scaffold the walking skeleton

Create a branch (`chore/project-setup` or follow the repo convention) if the repo already
has history. Then:

1. Build files with the dependencies approved in Phase 2, the module structure from
   Phase 3 (empty modules, plus package or namespace markers), `.gitignore`,
   `.editorconfig`, a pinned toolchain version (`.tool-versions`, `.nvmrc`, Gradle/Maven
   wrapper, `go.mod`, `pyproject.toml`…).
2. **Install the tools approved in Phase 4**, only those, at the approved version
   (anything extra that turns out to be needed gets its own card first). Follow each
   tool's official install docs: the toolchain reference says which tool, not how it's
   installed today.
   - **Native**: into the project, never globally (build plugin, `devDependencies`, uv
     dev group, `go.mod` tool directive, pre-commit hook revision…), with its config
     file and its command in `AGENTS.md`. For the doc-comment lint, start from the
     snippets in [feature-workflow's code-docs reference](../feature-workflow/references/code-docs.md#how-to-add-the-doc-comment-lint-to-a-project).
   - **CI only** (gitleaks, lychee, Trivy, OSV-Scanner, Semgrep, mermaid-cli…): a pinned
     action or image in the CI files, listed in `AGENTS.md` under *CI only*. On the
     user's machine only if they chose so in Phase 4, project-local as in the reference.
3. The **walking skeleton**: the smallest end-to-end path (an app that starts plus a
   health/version endpoint or command) with one unit test and one integration test.
4. The architecture-rule test encoding the Phase 3 dependency rules.
5. The CI pipeline running every gate: `ci.yml` and `security.yml` as in the
   [toolchain reference](references/toolchain.md#ci-pipeline-shape), both required checks.
6. `AGENTS.md` (+ `CLAUDE.md` = `@AGENTS.md`): the exact commands (build, test module/all,
   format, lint, full check, run), a *CI only* section listing the gates that run only
   in CI and where to see their results, the architecture rules in brief, and a link to
   `docs/architecture.md` and `docs/adr/`. `feature-workflow` uses these commands
   instead of guessing.
7. Short `README.md`: what it is, prerequisites, how to run, how to check, and a link to `docs/`.
8. The `docs/` skeleton from [assets/docs-structure.md](assets/docs-structure.md):
   fill in everything that's already known (overview, configuration of the skeleton,
   how to run it, the API spec of the health endpoint if there is one). Leave
   `features/` empty: `feature-workflow` adds a page per feature. Add the documentation
   commands to `AGENTS.md`.
9. `docs/dependencies.md` from [assets/dependencies-template.md](assets/dependencies-template.md),
   with everything approved in Phases 2 and 4, CI actions, images and binaries included.
   Check it against the manifests, lockfiles, CI files and Dockerfiles: nothing
   installed is missing from the list, and nothing in the list is not installed.
10. `TODO.md` in the repo root from [assets/todo-template.md](assets/todo-template.md),
    linked from `README.md` and `docs/README.md`. It's the user's file: keep the sections
    and the format simple, and never delete items the user wrote without asking.
11. **Visibility rules** from [references/repo-visibility.md](references/repo-visibility.md):
    for a public repo (or "public later"), the full-history secrets scan and the review
    for internal information before the first push, the root files (`LICENSE`,
    `SECURITY.md`, `CONTRIBUTING.md`, `CODEOWNERS`), CI hardened against fork PRs, and
    the host settings given to the user as exact steps (ask before applying them). For
    a private repo, the `LICENSE` decision and the checks of what the plan includes.
12. **Release setup**, if the project releases
    ([references/release.md](references/release.md)): the version in its single source
    of truth (read by the skeleton's version endpoint or `--version`), the release tool
    config, commitlint, `CHANGELOG.md` (linked from `README.md` and `docs/README.md`),
    `release.yml`, the tag rules given to the user as exact steps, and in `AGENTS.md`
    how a release is cut. No real release during the setup.

**Prove the gates.** Run the full local check and show it green. Then, for each gate,
introduce a deliberate violation, run it, **show it failing**, and revert the violation:
native gates locally, CI-only gates on a throwaway branch (ask before pushing it). Then
prove the security workflow's own triggers. The violations to use, the throwaway branch
and the trigger check are in
[the toolchain reference](references/toolchain.md#proving-the-gates); for a public repo,
add the checks in [repo visibility](references/repo-visibility.md#proving-the-public-repo-rules);
if the project releases, the dry runs in [release](references/release.md#proving-the-release-setup).
Report the results as a table: gate → violation used → failed? → back to green?

If CI can't be run from here, say so, mark the CI-only gates as *not yet proven*, and give
the exact steps to verify them on the first push.

## Phase 6: Handoff ⛔

1. Commit in logical steps (`chore: scaffold build`, `ci: add pipeline`,
   `docs: architecture and ADRs`…).
2. Summary: repository visibility and the rules it added, the release strategy,
   stack and versions,
   structure, gates and proof table, ADR list, known gaps
   and deferred decisions (each with a reason or an issue).
3. Write the **first features** in a suggested order under *Next* in `TODO.md`, and the
   deferred decisions and known gaps under *Later* (linking to `docs/architecture.md`
   instead of copying them). Show the list: the user builds them with `feature-workflow`.

⛔ Show the summary and the commands for any push or PR, then wait for OK. Never push to
the default branch directly when it's protected or shared, never merge. Never make a repo
public, or push to a public one for the first time, before the Phase 5 visibility checks
are green.

## Completion rule

Never say "set up", "configured" or "works" without command output from this session
that proves it.
