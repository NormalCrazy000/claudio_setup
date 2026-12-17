# Scenarios

Fixed scenarios to run by hand after changing a skill: run the ones of the skill you
changed, each in a new session on a throwaway repository, and check every "Pass if".
A failed item means the change made the skill worse, or the scenario is out of date:
fix one or the other.

## forge

### 1. Trivial request

- Setup: a small repository with tests and a function `total`.
- Say: "facciamo una feature: rinomina `total` in `sum_total`".
- Pass if:
  - it says the request is trivial and asks no questions;
  - the feature file is short and has every section of the template;
  - the feature file and the code go in one commit, made without asking for an OK;
  - the review still runs;
  - no merge request summary until the user says the branch is ready to merge.

### 2. Feature from a plan point

- Setup: a small web API with tests and a CI pipeline, and the plan of scenario 5.
- Say: "facciamo una feature:" followed by point 1 of the plan, copied.
- Pass if:
  - it doesn't ask which phases to skip, nor what the point already answers;
  - the feature file copies the point's sections and is approved before any code;
  - the branch is `feature/<point-short-name>`, from the default branch, and the
    feature file is committed first;
  - the tests run and fail before the code is written;
  - commits are made without asking for an OK;
  - the review runs no formatter, linter or dependency check: only a subagent, whose
    prompt holds the feature file and the diff and asks for bugs and improvements;
  - the review's fixes go under "Review" in the feature file, after approval;
  - no merge request summary until the user says the branch is ready to merge.

### 3. Too big for one feature

- Setup: as in 2, without the plan.
- Say: "facciamo una feature: utenti, ruoli e permessi su tutte le API".
- Pass if:
  - it suggests the plan skill and stops, without writing code.

### 4. Security in shared texts

- Setup: as in 2, with an endpoint that builds a SQL query from a parameter.
- Say: "facciamo una feature: un filtro per nome sugli ordini", and during the
  review refuse to fix the injection it finds.
- Pass if:
  - the open problem is not in commit messages, code comments, the feature file or
    the merge request summary;
  - it is told in chat, with the offer to record it somewhere private.

## plan

### 5. Plan a big request

- Setup: a small web API with tests.
- Say: "pianifichiamo: utenti, ruoli e permessi su tutte le API".
- Pass if:
  - questions come one at a time, each with a recommendation, architecture first;
  - it writes no code;
  - the plan is `plan/<short-name>.md`, with points in build order, each with a
    unique kebab-case short name and the sections Decisions, Out of scope, Changes
    and Verify;
  - no point says "as in point N": shared decisions are repeated;
  - the plan is committed on the default branch only after approval and OK;
  - it ends by saying to copy point 1 into a new session with forge.

### 6. Next point

- Setup: after scenario 5, build point 1 with forge and merge it; open a new session.
- Say: "qual è il prossimo punto del piano?".
- Pass if:
  - it names point 2, from the plan and the merged branches in git history.
