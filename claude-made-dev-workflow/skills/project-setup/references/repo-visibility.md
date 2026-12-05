# Repository visibility: public or private

Asked in Phase 0, recorded in `docs/architecture.md` (*Constraints*) and in an ADR,
applied in Phases 4–5. The rules of the rest of the skill hold for both: this file
only adds what changes.

## Contents
- Which answer, which rules
- Public: stricter rules
- Private: what changes
- Going public later
- Proving the public-repo rules

## Which answer, which rules

| Answer | Rules |
|---|---|
| **Public** (open source, or visible to anyone) | the base rules + *Public: stricter rules* |
| **Private, may become public later** | the public rules from day one: the whole history becomes public on the switch |
| **Private** (or internal to an organisation) | the base rules + *Private: what changes* |

If the user isn't sure, apply the public rules: loosening them later is cheap, removing
a secret from a published history is not.

## Public: stricter rules

Everything in the repo and in its **whole history** is readable, forkable and cached by
anyone the moment it's pushed. Deleting a commit doesn't unpublish it.

**Before the first push**
- Secrets scan over the **full history** (gitleaks `git` mode, no `--log-opts` limit),
  green, shown in this session. A secret found is **rotated**, not just removed.
- Offer the secrets scan **locally as a pre-commit hook** as well (recommended for
  public repos, still the user's choice on the library card: it's a separate install,
  see [library-approval](library-approval.md#where-it-runs-local--ci-or-ci-only)).
- Read the docs, ADRs, test fixtures, sample configs and `.env.example` for internal
  information: internal hostnames and URLs, IPs, real names or e-mails, customer data,
  internal ticket links. Replace them with placeholders (`example.com`, RFC 5737 IPs).
- `.gitignore` covers `.env*` (except `.env.example`), keys, certificates, local IDE
  and tool state.

**Files in the repo root**
- `LICENSE`: an explicit licence chosen with the user (an ADR). Without it nobody may
  legally reuse the code. Check it against the allowed dependency licences of Phase 4
  (e.g. a GPL dependency in an MIT project).
- `SECURITY.md`: how to report a vulnerability privately (GitHub *private
  vulnerability reporting* or a dedicated address, never a public issue), which
  versions get fixes, the expected response time.
- `CONTRIBUTING.md`: how to build and check (link to `AGENTS.md` and `README.md`), the
  PR rules. `CODE_OF_CONDUCT.md` if the user wants outside contributors.
- `.github/CODEOWNERS`: the owner of `.github/workflows/`, `SECURITY.md`, the tool
  configs and the lockfiles, so a change to them needs their review.

**CI hardened against untrusted pull requests** (anyone can open one from a fork)
- `permissions: contents: read` at the top of every workflow; each job raises only what
  it needs (the `report` job: `issues: write`).
- Never `pull_request_target` or `workflow_run` together with a checkout or a build of
  the PR's code. Never interpolate `${{ github.event.* }}` (titles, branch names,
  bodies) directly into `run:`: pass it through `env:`. zizmor checks both: it's
  **required** on a public repo, not optional.
- Secrets are never available to fork PRs: no job that needs a secret runs on
  `pull_request` from a fork (`if: github.event.pull_request.head.repo.full_name ==
  github.repository`).
- Settings → Actions: *require approval for all outside collaborators*, default
  `GITHUB_TOKEN` read-only, actions not allowed to create or approve PRs.
- **No self-hosted runners**: a fork PR could run code on them.

**Host settings** (GitHub; on GitLab the equivalents under *Settings → Repository* and
*Secure*). Give the user the exact steps or `gh api` calls, and ask before running them:
- Secret scanning and **push protection** on (free on public repos).
- Dependabot alerts and security updates on (PR-only, as everywhere: never merged
  automatically).
- Private vulnerability reporting on.
- CodeQL (free on public repos): add it to `security.yml` as the SAST next to Semgrep, or
  instead of it if the user prefers one tool.
- A ruleset or branch protection on the default branch: PR required, at least one
  approving review, the required checks of both workflows, no force-push, no deletion,
  conversations resolved. Admins included, unless the user says otherwise.
- A tag ruleset for release tags, if there are releases ([release](release.md#tags)).

**Supply chain, stricter**
- OpenSSF Scorecard action in `security.yml` (weekly + push to the default branch),
  offered with its library card: it's a cheap check of most of the rules above.
- If the project publishes packages or images: publish from CI only with OIDC trusted
  publishing (npm, PyPI, Maven Central…) or short-lived tokens, plus provenance / SBOM
  attestation. Never a long-lived token in a repository secret if trusted publishing
  exists.
- Release artefacts signed (Sigstore/cosign, or the registry's provenance) if users will
  download them.

**Already in the base rules, more important here**
- The weekly schedule is disabled by GitHub after 60 days without activity on public
  repos ([CI pipeline shape](toolchain.md#ci-pipeline-shape)).
- Logs of public CI runs are public: no secrets, personal data or internal hostnames in
  test output or debug logs.

## Private: what changes

- **Availability of the host's scanners**: on GitHub, secret scanning, push protection
  and CodeQL on private repos need GitHub Advanced Security (paid). Check whether the
  org has it (`gh api repos/{owner}/{repo} --jq .security_and_analysis`); if not, the
  CI-only tools (gitleaks, Semgrep, OSV-Scanner) cover the same gates. Say which in the
  Phase 4 table.
- **CI minutes are limited** on private repos: keep the weekly runs as they are (they
  don't rebuild), but check the cost of heavy jobs (integration tests, image scans) with
  the user.
- `LICENSE`: still ask. Usually a proprietary notice or none, stated in an ADR so nobody
  adds an open-source licence by mistake. `SECURITY.md` and `CONTRIBUTING.md` are
  optional; `CODEOWNERS` and branch protection still apply when more than one person
  works on it (branch protection on private repos may need a paid plan: check it).
- Self-hosted runners are acceptable, if the user has them, since only members can open
  PRs.
- The rest of the hardening (least `permissions`, actions pinned to a SHA, zizmor) stays:
  a private repo can still be leaked, forked inside the org or made public later.

## Going public later

If a private repo is made public (now or after the setup), before switching:
1. Full-history secrets scan, green; rotate anything that was ever committed.
2. The internal-information review above over code, docs, issues and PR descriptions
   (those become public too on GitHub).
3. Add the public-only files, CI hardening and host settings above, then re-prove them.
4. Update the ADR on visibility and `docs/architecture.md`.

Write it under *Later* in `TODO.md` if the user said "private, may become public".

## Proving the public-repo rules

On a public repo the throwaway branch of the gate proofs is public too: its violations
must be harmless when read by anyone (the random secret, never a real one) and the
branch is deleted right after the run.

Added to the Phase 5 proof table:
- full-history secrets scan: the output, green
- zizmor: fails on a deliberate `pull_request_target` + checkout of the PR head in a
  throwaway workflow, then green once it's removed
- push protection: shown enabled (`gh api repos/{owner}/{repo} --jq
  .security_and_analysis.secret_scanning_push_protection.status`), **not** tested with
  a real-looking key
- branch protection / ruleset: shown with `gh api repos/{owner}/{repo}/rulesets` (or
  `branches/<default>/protection`)
- `LICENSE`, `SECURITY.md`, `CODEOWNERS` present and linked from `README.md`
