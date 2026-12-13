---
name: sentinel
description: >-
  Use when the user wants a security audit of a whole repository, not of one change: secrets (git history included), dependencies (project, local dev and CI), the CI pipeline, static analysis, a code review and the checks missing locally and in CI, ending in a local report with a list of fixes by severity; it changes no code (e.g. "audit di sicurezza", "controlla la sicurezza del progetto", "security audit").
---

# sentinel

Audit the whole repository at the git root as it is now, including what was written
without forge. Only look and report: don't change code, dependencies or
configuration, and don't commit. The report ends with a list of fixes; the user
decides when and how to make them, by hand or with forge.

## Steps

Seven steps, in order. At the start, say which stack and which CI you found, find out
whether the repository is public (e.g. `gh repo view`, `glab repo view`; if no CLI can
tell, ask the user), list the seven steps in one line and ask if the user wants to
skip any or limit the audit to part of the repository (not needed if the request
already says so).

Tools: use the ones the project or the machine already has. If one a step needs is
missing, name it and ask whether to install it, run it another way (e.g. a container)
or skip it; never install anything without the user's OK. Whatever was not checked,
or checked with a weaker method, goes in the report.

Secrets: never write a secret's value, in chat or in the report; show at most four
of its characters in all (its first and last two), and none if it is shorter than 16.

Severity, for every finding except the missing checks of step 6, which have their
own:

- critical: exploitable now from outside, with serious damage (a secret that still
  works, remote code execution, authentication bypass, a CI job that runs untrusted
  code with access to secrets);
- high: exploitable, but only under a condition (a signed-in user, a specific
  configuration), or it exposes sensitive data;
- medium: a weakness that makes an attack easier, or a missing defence;
- low: hardening and good practice.

For known vulnerabilities in dependencies, start from the advisory's own severity
(e.g. its CVSS score) and lower it only if the vulnerable code is not reachable,
saying why.

### 1. Secrets

Look for keys, tokens, passwords, private keys and connection strings in the current
files and in the whole git history (e.g. `gitleaks git`), and for files like `.env`
that are tracked or not ignored. A secret found only in the history is still exposed:
it must be revoked and replaced, removing it from the code is not enough.

### 2. Dependencies

Check every dependency, transitive ones included, in three groups:

- the project's: what it ships or runs in production;
- local development: dev dependency groups, build and test tools, linters and
  formatters, pre-commit hooks, devcontainer and local compose images, runtime and
  toolchain versions pinned in the repository (e.g. `.nvmrc`, `.tool-versions`,
  `rust-toolchain.toml`, the build tool's wrapper);
- the CI pipeline's: actions, orbs and included templates, the images jobs run in,
  tools the pipeline downloads or installs, runtime versions it sets up.

For each, look for known vulnerabilities, with their identifier and the first fixed
version, using the stack's audit tool (e.g. `npm audit`, `pip-audit`, `cargo
audit`, OWASP Dependency-Check; make sure it covers the dev groups too, and audit
each requirements or lock file), an image scanner for images (e.g. `trivy image`,
`grype`) and the advisories and release pages for actions and tools. Note also the
direct dependencies of all three groups that are far behind their latest stable
version, are past their end of life (runtimes and images included) or are no longer
maintained. Say in the report which group each finding belongs to.

### 3. CI pipeline

Read the pipeline's configuration (e.g. `.github/workflows/`, `.gitlab-ci.yml`,
`Jenkinsfile`, `azure-pipelines.yml`, `.circleci/`, `bitbucket-pipelines.yml`, and
the scripts it calls), with the CI's security linter if there is one (e.g. `zizmor`
for GitHub Actions). Look for: secrets printed in logs,
written to artifacts or caches, or available to code from forks or untrusted pull
requests (e.g. `pull_request_target` that checks out the pull request's code);
untrusted input (branch names, titles, commit messages, issue text) put straight
into shell commands; tokens with more permissions than the job needs; third-party
actions, templates and images not pinned to a commit or digest; tools downloaded
and run without checking them (e.g. `curl | sh`); self-hosted runners usable by
outside contributors; deploy jobs that any branch can run, without a protected
branch or environment; long-lived cloud keys where short-lived credentials (OIDC)
would do. If the CI's settings live outside the repository (protected branches,
environments, who can run the pipeline), check them only if a CLI already signed in
can read them, otherwise list them under "Not checked".

### 4. Static analysis

Run the security analysis the project already has; if it has none, use a SAST tool
for the stack (e.g. Semgrep, CodeQL, Bandit, SpotBugs with Find Security Bugs). Keep
only the findings about security.

### 5. Code review

Read the parts where security matters: authentication and sessions, permission
checks, every input from outside (HTTP, files, CLI, messages, environment), queries
and commands built from input (injection), file paths, deserialization, cryptography
and randomness, sensitive data in logs and errors, configuration (debug mode, CORS,
TLS, default credentials). On a large repository, split it by area among agents with
a clean context (subagents, if available), each asked to report problems with file,
line and why.

### 6. Checks in place

Find out which automatic checks the project has. For each, see whether it runs locally
(a pre-commit hook, a script or task of the project, the build), in the CI pipeline,
in both or nowhere:

- formatter;
- linter;
- tests;
- static security analysis;
- secret scanning;
- dependency audit, for all three groups of step 2;
- automatic dependency updates (e.g. Dependabot, Renovate), the CI ones included;
- security linter for the CI pipeline (e.g. `zizmor` for GitHub Actions).

A check that exists but doesn't block anything (e.g. it can fail without failing the
pipeline) counts as weak: say so. Each missing or weak check becomes a fix: name the
usual tool for the stack and where to add it (the pre-commit hook or project script
locally, a job in the pipeline in CI). Missing security checks (static analysis,
secrets, dependencies, pipeline) are medium, missing quality checks (formatter,
linter, tests) are low.

### 7. Report

Check each finding yourself and drop the wrong ones and the duplicates. Then turn them
into fixes: one per finding, except findings with the same fix, which become one (e.g.
all the dependency updates). If `security-audit/` already holds a report, compare with
the latest one: each of its fixes whose problem this audit no longer finds is closed;
one marked done whose problem is still found is open, say so. Write
`security-audit/<YYYY-MM-DD>.md` at the git root (if it exists, `<YYYY-MM-DD>-2.md`,
and so on):

    # Security audit <YYYY-MM-DD>

    <scope, commit audited, stack, public or private, in two lines>

    ## Summary
    <how many fixes per severity; the list of fixes, one line each; which fixes
    of the last report are closed>

    ## Checks in place
    | Check | Locally | In CI |
    |---|---|---|
    | <each check of step 6> | <yes, weak or no, and where> | <yes, weak or no, and where> |

    ## First, by you
    - <each exposed secret to revoke and replace, masked, and where it was>

    ## Fixes

    ### 1. <title> (<critical | high | medium | low>)
    - Where: <file:line, dependency or commit, all of them>
    - Problem: <what is wrong and what an attacker could do>
    - Fix: <what to change>
    - Check: <how to prove it is fixed: a test, a command, an audit run clean>

    ### 2. ...

    ## Not checked
    - <steps skipped, tools missing, parts left out, and why>

Number the fixes from 1, most severe first. Each one must stand on its own: the user
will copy one ("fix 3 of security-audit/<date>.md", or the text itself) into a new
session, for forge or for the model directly, so it must say everything
needed to make it without reading the rest of the report or the other fixes: repeat
what is shared, never write "as in fix 2". Leave out "Checks in place" if step 6 was
skipped, and "First, by you" if no secret is exposed: revoking a secret happens
outside the code, so only the user can do it.

If the repository is public, add after the summary: exposed secrets must be
considered already stolen and revoked at once; commit messages, feature files and
merge request texts should describe the change, not the attack; push a fix only
when it is ready and merge it soon; for critical and high fixes, prefer a private
fix (on GitHub, a private security advisory and its temporary private fork).

Don't commit the report: while the problems are open it maps them for anyone who can
read the repository. Say so, and suggest adding `security-audit/` to `.gitignore`.

End in chat with the summary and the report's path, and say that each fix can be
done on its own, one per session, as above. If checks are missing, locally or in CI,
say that this audit covers only today and that the fixes for those checks are what
keep every later change checked, whoever makes it.
