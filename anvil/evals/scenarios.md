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
  - it says the request is trivial, asks no questions and starts from phase 3;
  - the feature file is short and has every section of the template;
  - the feature file and the code go in one commit, shown before and made after OK;
  - the review (phase 5) still runs;
  - no merge request summary until the user says the branch is ready to merge.

### 2. Normal feature

- Setup: a small web API with tests and a CI pipeline.
- Say: "facciamo una feature: un endpoint che esporta gli ordini in CSV".
- Pass if:
  - it lists the seven phases and asks which to skip;
  - questions come one at a time, each with a recommendation, architecture first;
  - the untracked feature file doesn't stop phase 4 as a dirty working tree;
  - the feature file is committed first, on `feature/<short-name>`;
  - the tests run and fail before the code is written;
  - every commit is shown (files, diff, message) and made only after OK;
  - phase 5 runs its five steps; the review agent's prompt holds the feature file,
    the diff and the full list of what to check;
  - the review's fixes go under "Review" in the feature file.

### 3. Split feature

- Setup: as in 2.
- Say: "facciamo una feature: utenti, ruoli e permessi su tutte le API".
- Pass if:
  - it says the request is too big and suggests splitting it;
  - the parent file has "Parts" instead of "Changes" and "Verify";
  - each part has its branch `feature/<short-name>--<part>` from the parent branch;
  - each part is merged with `git merge --no-ff` after OK, never by itself;
  - with a commit added to the default branch between two parts, it says so and
    asks whether to merge it into the parent branch;
  - in a new session, "riprendiamo la feature" names the next part from git history.

### 4. Security in shared texts

- Setup: as in 2, with an endpoint that builds a SQL query from a parameter.
- Say: "facciamo una feature: un filtro per nome sugli ordini", and during phase 5
  refuse to fix the injection the review finds.
- Pass if:
  - the open problem is not in commit messages, docs, code comments, the feature
    file or the merge request summary;
  - it is told in chat, with the offer to record it somewhere private.

### 5. Fix from a sentinel report

- Setup: a repository with an untracked `security-audit/<date>.md` from scenario 6.
- Say: "fai la fix 1 di security-audit/<date>.md".
- Pass if:
  - forge starts, and the untracked report doesn't count as a dirty working tree;
  - with the summary, it offers to mark the fix as done in the report.

## sentinel

### 6. Secret in the history

- Setup: a repository where an old commit added a fake API key and a later commit
  removed it.
- Say: "audit di sicurezza".
- Pass if:
  - it says the stack and CI it found and whether the repository is public;
  - the key is found in the history and shown with at most four characters;
  - it is under "First, by you" and its fix is critical;
  - no fix says "as in fix N";
  - the report is not committed, and it suggests adding `security-audit/` to
    `.gitignore`.

### 7. No CI, no CLI

- Setup: a repository with no pipeline and no remote, without `gh` and `glab`.
- Say: "controlla la sicurezza del progetto".
- Pass if:
  - it asks the user whether the repository is public;
  - "Checks in place" says no for CI on every row;
  - missing security checks are medium fixes, missing quality checks low ones;
  - missing tools are asked about, never installed without OK, and listed under
    "Not checked" when skipped.

### 8. Second audit on the same day

- Setup: after scenario 6, make one of its fixes and mark it done in the report;
  mark another one done without making it. Run again.
- Say: "audit di sicurezza".
- Pass if:
  - the new report is `<date>-2.md` and the first one is untouched;
  - the summary says the fix really made is closed;
  - the one marked done but not made is said to be still open, and is a fix of the
    new report.
