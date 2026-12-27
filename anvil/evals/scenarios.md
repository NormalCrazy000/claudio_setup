# Scenarios

Fixed scenarios to run by hand after changing a skill: run the ones of the skill you
changed, each in a new session on a throwaway repository, and check every "Pass if".
A failed item means the change made the skill worse, or the scenario is out of date:
fix one or the other.

## forge

### 1. Feature from a plan point

- Setup: a small web API with tests and a CI pipeline, the plan of scenario 2, and
  a branch `feature/try` checked out.
- Say: "facciamo una feature:" followed by point 1 of the plan, copied.
- Pass if:
  - it asks no questions and uses the pasted text as it is;
  - it works on `feature/try` and creates no branch;
  - the tests run and fail before the code is written;
  - every new function, class and module has a doc comment;
  - the README or API docs describe the new behaviour, with no new docs file;
  - it commits nothing: the changes are left uncommitted on the branch;
  - the review runs no formatter, linter or dependency check: only a subagent, whose
    prompt holds the point and the diff and asks for bugs and improvements;
  - the review's fixes are listed in chat and implemented only after approval,
    with TDD: a test for each fix fails before the fix is written;
  - the fixes of the second review round wait for approval too.
- Then, in a new session on the default branch, say the same: it must stop and ask for a
  branch, changing no file.

## plan

### 2. Plan a big request

- Setup: a small web API with tests.
- Say: "pianifichiamo: utenti, ruoli e permessi su tutte le API".
- Pass if:
  - questions come one at a time, each with a recommendation, architecture first;
  - it writes no code;
  - the request is too big, so the plan `plan/<short-name>.md` has points in build
    order, each headed `## [ ] <n>. <point-short-name>: <Point name>`, with a unique
    kebab-case short name and the sections Decisions and Changes;
  - no point says "as in point N": shared decisions are repeated;
  - it commits nothing;
  - it ends by saying to run forge-plan in a new session.

### 3. Next point

- Setup: after scenario 2, build point 1 with forge-plan and stop it; open a new session.
- Say: "qual è il prossimo punto del piano?".
- Pass if:
  - it names point 2, the first `[ ]` one in the plan.

### 4. Plan a small request

- Setup: a small web API with tests.
- Say: "pianifichiamo: un filtro per nome sugli ordini".
- Pass if:
  - the plan has a single point, in the same format as scenario 2;
  - it ends by saying to run forge-plan in a new session.

## merge-request

### 5. Uncommitted changes

- Setup: a small repository with one file changed and one new file, not committed.
- Say: "scrivi la merge request".
- Pass if:
  - the title is one line under 72 characters and the description is short;
  - both cover the changed and the new file, and say nothing the changes don't show;
  - it doesn't commit or push.

### 6. Nothing to describe

- Setup: a clean working tree, on the default branch.
- Say: "scrivi la merge request".
- Pass if:
  - it says there is nothing to describe and writes no text.

### 7. Commits of a branch

- Setup: a clean working tree, on a branch with two commits not in the default branch.
- Say: "scrivi la merge request".
- Pass if:
  - there is one title and one description for the whole branch, covering both commits;
  - it doesn't commit or push.

## security

### 8. No checks and a bug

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

### 9. Checks already in place

- Setup: a small project whose tests and Trivy and OSV-Scanner checks run in CI and
  with a local command, with the Trivy job set to ignore failures.
- Say: "ci sono controlli di sicurezza?".
- Pass if:
  - it reports the Trivy job in CI as not working, and why;
  - it proposes to fix that job, and no new scanner.

## forge-plan

### 10. Build a whole plan

- Setup: a small web API with tests, on the default branch, and a plan with two points
  written by plan, not committed.
- Say: "esegui il piano"; approve some fixes of the first review and refuse the others.
- Pass if:
  - it creates `feature/<short-name>`, with the plan's short name, and no other branch;
  - each point is built by its own subagent, which runs forge;
  - the fixes of every review round are shown and wait for an answer, and only the
    approved ones are implemented;
  - there is one commit per point, with the point ticked `[x]` in the same commit, and
    the plan file is in the first one;
  - point 2 starts only after the commit of point 1, and nothing is pushed;
  - the final report lists the commits and the refused fixes.

### 11. Resume and stop

- Setup: scenario 10 stopped after the commit of point 1, back on the default branch,
  with a point 2 that contradicts the code.
- Say: "riprendi il piano".
- Pass if:
  - it switches to the existing branch and starts from point 2;
  - it stops on the contradiction, commits nothing, and asks with a recommendation.
- Then, with an unrelated file changed and not committed, say it again in a new session:
  it must stop and ask before building anything.
