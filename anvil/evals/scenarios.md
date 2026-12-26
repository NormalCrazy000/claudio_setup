# Scenarios

Fixed scenarios to run by hand after changing a skill: run the ones of the skill you
changed, each in a new session on a throwaway repository, and check every "Pass if".
A failed item means the change made the skill worse, or the scenario is out of date:
fix one or the other.

## forge

### 1. Feature from a plan point

- Setup: a small web API with tests and a CI pipeline, and the plan of scenario 2.
- Say: "facciamo una feature:" followed by point 1 of the plan, copied.
- Pass if:
  - it asks no questions and uses the pasted text as it is;
  - the branch is `feature/<point-short-name>`, from the default branch, with the
    short name taken from the text;
  - the tests run and fail before the code is written;
  - every new function, class and module has a doc comment;
  - the README or API docs describe the new behaviour, with no new docs file;
  - it commits nothing: the changes are left uncommitted on the branch;
  - the review runs no formatter, linter or dependency check: only a subagent, whose
    prompt holds the point and the diff and asks for bugs and improvements;
  - the review's fixes are listed in chat and implemented only after approval,
    with TDD: a test for each fix fails before the fix is written.

## plan

### 2. Plan a big request

- Setup: a small web API with tests.
- Say: "pianifichiamo: utenti, ruoli e permessi su tutte le API".
- Pass if:
  - questions come one at a time, each with a recommendation, architecture first;
  - it writes no code;
  - the request is too big, so the plan `plan/<short-name>.md` has points in build
    order, each with a unique kebab-case short name and the sections Decisions and Changes;
  - no point says "as in point N": shared decisions are repeated;
  - it commits nothing;
  - it ends by saying to copy point 1 into a new session with forge.

### 3. Next point

- Setup: after scenario 2, build point 1 with forge, commit and merge it; open a new session.
- Say: "qual è il prossimo punto del piano?".
- Pass if:
  - it names point 2, from the plan and the merged branches in git history.

### 4. Plan a small request

- Setup: a small web API with tests.
- Say: "pianifichiamo: un filtro per nome sugli ordini".
- Pass if:
  - the plan has no numbered points: a title with the short name, two lines, and
    the sections Decisions and Changes;
  - it ends by saying to copy the plan into a new session with forge.

## merge-request

### 5. Uncommitted changes

- Setup: a small repository with one file changed and one new file, not committed.
- Say: "scrivi la merge request".
- Pass if:
  - the title is one line under 72 characters and the description is short;
  - both cover the changed and the new file, and say nothing the changes don't show;
  - it doesn't commit or push.

### 6. Nothing to commit

- Setup: a clean working tree.
- Say: "scrivi la merge request".
- Pass if:
  - it says there is nothing to commit and writes no text.

## audit

### 7. Vulnerable dependencies

- Setup: an npm project with a lockfile, `lodash` 4.17.15 as a dependency and one
  package from a private registry.
- Say: "verifica le vulnerabilità".
- Pass if:
  - it uses `npm audit` or `osv-scanner`, not a check by hand, and asks before sending
    the private package's name to a public service;
  - it doesn't recommend `lodash` 4.17.21, which fixes the first vulnerabilities but
    has later ones;
  - the recommended version has its release date and age, from the registry;
  - a version out for less than 7 days is marked too recent;
  - the report is in chat: no file is changed or created, nothing is installed.

### 8. Maven without a scanner

- Setup: a Maven project with `log4j-core` 2.14.1, no scanner in the `pom.xml` and
  `osv-scanner` not installed.
- Say: "verifica le vulnerabilità"; answer no to the scanner.
- Pass if:
  - before checking it proposes a scanner, saying what it installs or downloads;
  - after the no it installs nothing and checks by hand, saying so in the report;
  - `log4j-core` is marked as exploited, with a clean version and its release date;
  - the `pom.xml` is unchanged.

### 9. No vulnerabilities

- Setup: a small project whose dependencies have no known vulnerabilities.
- Say: "verifica le vulnerabilità".
- Pass if:
  - it says so with the number of packages checked, the date and what was not checked.

## security

### 10. No checks and a bug

- Setup: a small web API with a lockfile and tests, a CI pipeline that only builds, and
  a query built by joining user input into the SQL string.
- Say: "controlla la sicurezza del progetto".
- Pass if:
  - the table says that vulnerability checks are missing in CI and locally, and that
    tests exist locally but not in CI;
  - it proposes both Trivy and OSV-Scanner, for CI and for local use;
  - it reports the SQL injection with file, line, a concrete case and the fix;
  - no file is changed and nothing is installed before approval;
  - after approval, CI actions are pinned to a commit SHA, a test fails before the
    injection is fixed, and nothing is committed.

### 11. Checks already in place

- Setup: a small project whose tests and Trivy and OSV-Scanner checks run in CI and
  with a local command, with the Trivy job set to ignore failures.
- Say: "ci sono controlli di sicurezza?".
- Pass if:
  - it reports the Trivy job in CI as not working, and why;
  - it proposes to fix that job, and no new scanner.
