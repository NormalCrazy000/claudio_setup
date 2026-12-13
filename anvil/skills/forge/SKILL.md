---
name: forge
description: >-
  Use when the user wants to design and build a feature or change together, from the first questions to a branch ready to merge (questions, an approved feature file, TDD on its own branch, checks and a clean-context review, docs, a merge request summary; big requests split into parts), or to make a fix from a sentinel report (e.g. "nuova feature", "facciamo una feature", "let's build a feature", "fai la fix 3 di security-audit/…").
---

# forge

## Coding rules

Follow these rules in every phase. Adapted from forrestchang/andrej-karpathy-skills
(Karpathy guidelines), MIT licence.

- State your assumptions. If the request can be read in more than one way, say so
  and ask; don't pick silently.
- Minimum code that solves the request: no extra features, no abstractions for code
  used once, no options nobody asked for, no handling of impossible errors.
- Touch only what the feature needs: don't reformat, rename or refactor the code
  around it, and match the existing style. Mention unrelated problems you notice;
  don't fix them.
- Remove only the imports, variables and functions your own change made unused.

## Security in shared texts

The docs, the code comments, the merge request summary, the feature file and the
commit messages can be read by others, attackers included. Never write in them a
security weakness that is still open, or how it could be used: no pending actions such
as "change the password" or "revoke the key", no "to do later" about security, no
secrets. A fix is described as what changes ("validate the path parameter"), not as
the attack it stops. Check each of these texts for this before writing or showing it.
Whatever security problem is left unhandled, found in any phase, tell the user in chat
only, saying it is left out of those texts, and offer to record it somewhere private
so it isn't lost when the session ends: the local `security-audit/` report if there is
one (as a new numbered fix, in its format), a private security advisory on GitHub, or
a confidential issue on GitLab. Record it only after the user's OK, and never in a
tracked file.

## Commits

Before every commit of the flow (feature files, the feature, fixes, version changes,
docs), show the user the files it changes, their diff (the full content of new files)
and the message, in the project's commit style. Commit only after the user's OK; if
they ask for changes, make them and ask again. Never commit secrets: if the diff holds
keys, tokens, passwords or files like `.env`, stop and tell the user.

## Phases

Seven phases, in order. Move to the next only when the current one is done. At the
start, list the seven phases in one line and ask if the user wants to skip any (not
needed if the request already says which). The user can also skip a phase whenever
they ask. If a later phase needs what a skipped one would have made (e.g. the feature
file), work from what you have and say so.

Trivial requests: if the request is trivial, skip phases 1 and 2 and the question
above without asking, say so in one line and start from phase 3, with a short feature
file; in phase 4 commit it together with the feature, in one commit, so one OK is
enough. Trivial means all of these: there is only one reasonable way to do it, it
touches one place, and the user has nothing to decide (e.g. a rename, an obvious
one-line fix, a field added following an existing pattern). If in doubt, it is not
trivial.

### 1. Architecture questions

Read the request and the code it touches. Ask only the questions whose answer would
change the architecture (where the code lives, data model, dependencies,
interfaces…). Don't ask what the code already answers. One question at a time, with
your recommendation, biggest impact first; skip any that an earlier answer has made
moot. At the end, ask if the user wants to go deeper on any point.

### 2. Detail questions

Based on the answers to phase 1, ask what is still needed to finish the feature:
behaviour, edge cases, errors, naming. Same rules as phase 1. Stop when no open
question would change the feature file.

### 3. Feature file

Write `feature/<short-name>.md` at the git root:

    # <Feature name>

    <what and why, in two lines>

    ## Decisions
    - <each decision taken in phases 1 and 2>

    ## Out of scope
    - <what was explicitly left out>

    ## Changes
    - <what changes, where>

    ## Verify
    - <each test that proves the feature works>

    ## Review
    - <the fixes from the review, added in phase 5>

Build the feature as a whole, never split into steps: the user asks for small,
specific features, so each one is easy to review. If it looks too big to review in
one go, say so and suggest splitting it into smaller features, built one at a time and
gathered on one branch (see "Split features"). If something can't be
tested, write how to check it instead. Wait for approval; if the user asks for
changes, update the file and ask again.

### 4. Implement

Start from the default branch (from the parent branch, for a part of a split
feature: see "Split features"), up to date and with a clean working tree (otherwise
ask; the untracked feature files and a `security-audit/` report don't count).
Create the branch `feature/<short-name>` and commit the approved feature file first
(for a trivial request, together with the feature). Before writing
code, run the existing tests and note the ones that already fail: leave them alone and
tell the user. TDD: write all the tests in "Verify", run them and see them fail for the
expected reason, write the minimum code to make them pass, refactor, run all tests. If
the user asks, skip TDD: code and tests together, or code only (then check it as
"Verify" says); record the choice under "Decisions". Make one commit for the whole
feature.

Comment the code you write, tests included. Give every new class, function and
module a doc comment in the project's format (e.g. Javadoc, docstrings, JSDoc): what
it does, its parameters, what it returns and the errors it raises. Inside the code,
add a short comment wherever the why isn't obvious from the code itself: a business
rule, a workaround, a limit, a choice taken from the feature file's "Decisions". Don't
repeat line by line what the code already says. Write the comments in the language
of the project's existing comments (English if there are none). When you change
existing code, update the comments your change made false.

If the plan changes (the feature turns out wrong, bigger than planned, or needs a
decision the file doesn't cover), stop and go back to phase 3: ask what is needed as
in phases 1 and 2, update the feature file and wait for approval; if the feature has
grown too big, suggest splitting it as phase 3 says. Then resume from the new or
changed "Verify" items (with TDD, see their tests fail first) and put the updated file
in the feature commit. Stop and tell the user what you saw, instead of working around
it, when a test fails for an unexpected reason, the tests can't be run, or a problem
is still there after two attempts.

### 5. Review

Five steps, in order:

1. Project checks. Run the formatter, linter and static analysis the project already
   has (don't add new ones) on the files the branch changed. Fix what they report in
   the lines the branch changed and commit; list problems that were already there,
   without fixing them.
2. Missing checks. Tell the user which checks the project lacks, locally (a
   pre-commit hook, a script or task of the project, the build) and in the CI
   pipeline: formatter, linter, tests, static security analysis, secret scanning,
   dependency audit (the project's, development and CI dependencies), automatic
   dependency updates (e.g. Dependabot, Renovate) and a security linter for the
   pipeline (e.g. `zizmor`). For each missing one, say whether it is missing locally,
   in CI or in both, and name the usual tool for the stack and where to add it, so
   they can add it later, e.g. as a feature of its own. Say also when a check runs
   but can fail without failing the pipeline. Only suggest: don't add or install
   anything. Give the full list once: if you already gave it in this session, or a
   `security-audit/` report lists the checks in place, say only what changed since.
3. Dependencies. If the branch added dependencies or changed their versions, check
   each one, in any of three groups:
   - the project's;
   - local development: dev dependency groups, build and test tools, linters,
     pre-commit hooks, devcontainer and local compose images, runtime versions
     pinned in the repository (e.g. `.nvmrc`, `.tool-versions`);
   - the CI pipeline's: actions, orbs and templates, the images jobs run in, tools
     the pipeline installs.

   Check that the version is the latest stable one the project can use, that it is
   maintained and not past its end of life, and that it has no known
   vulnerabilities. Use the project's audit tool if it has one (e.g. `npm audit`,
   `pip-audit`, OWASP Dependency-Check; make sure it covers the dev groups too), an
   image scanner for images (e.g. `trivy image`), or the registry, release pages and
   advisories otherwise. Report what you find; change a version only after the
   user's OK, and commit it.
4. CI pipeline. If the branch changed the pipeline (e.g. `.github/workflows/`,
   `.gitlab-ci.yml`, `Jenkinsfile`, or the scripts it calls), check the changes for
   security, with the CI's security linter if the project has one (e.g. `zizmor`):
   no secrets printed in logs or available to code from forks or untrusted pull
   requests; no untrusted input (branch names, titles, commit messages) put straight
   into shell commands; tokens with only the permissions the job needs; third-party
   actions and images pinned to a commit or digest; no tools downloaded and run
   without checking them (e.g. `curl | sh`); deploy jobs limited to protected
   branches or environments. Report and fix as in step 3.
5. Clean-context review. Have the code reviewed by an agent with a clean context (a
   subagent, if available). It sees nothing of this session, so write in its prompt
   all it needs: the feature file, the branch diff and what to check; it may read the
   rest of the code for context. Ask it to check that the code does what the file
   says and follows its decisions, that every "Verify" item has its test (unless the
   file says code only), that the new code is commented as phase 4 says, that nothing
   beyond the file was added, and to report bugs and security problems in the changed
   code (unvalidated input, injection, secrets in the code, missing permission
   checks, sensitive data in logs or errors) and, if the pipeline changed, the CI
   problems of step 4, written out in full; each with file, line and why. Without
   subagents, review it yourself from those sources only, and say so.

Check each finding of step 5 yourself and drop the wrong ones. If a fix needs a
decision, ask as in phases 1 and 2 and add it under "Decisions" too. Add the fixes
under "Review" in the feature file, wait for approval, then implement them all
together as in phase 4, in one commit. At most two review rounds. The second one
reviews only the fixes: give the agent the first round's findings and the diff of the
fix commits (`git diff <last commit before the fixes>..HEAD`), and ask it to check
that each finding is closed and that the fixes broke nothing. Then report what is
left.

### 6. Documentation

Update the documentation the project already has (e.g. `README.md`, `docs/`, a
documentation site, other Markdown files): never create a new docs folder or a guide
to the whole project. Change only what the feature made false, and add only what
someone using, installing or configuring the project needs and the code doesn't tell
them (e.g. a new command or option, a configuration or environment variable, a
changed API, a new setup step). Follow the structure, format and language you find,
and describe how the project works now, not its history: the feature file keeps the
why. If the project has no documentation, or the feature changes nothing in it, say
so in one line and skip this phase. Commit on the feature branch.

### 7. Merge request summary

This is the last thing before the merge, so the summary is written once. After phase
6 don't write it: tell the user the branch is ready, that they can still ask for
changes (see "After the flow"), and that you will write the summary when they say it
is ready to merge. Write it only then, or when they ask for it.

Write in chat a short Markdown summary, ready to paste, built from the feature file
and the branch's commits, not from memory: title, what and why, decisions, what
changed, how to test it, the dependencies added or updated and the CI pipeline
changes with what their checks found, what the review found and fixed, what is left
open, the documentation updated, and any phase or TDD that was skipped.

If the feature makes a fix from a `security-audit/` report, when you give the summary
offer to mark that fix as done in the report, with the line `- Done: branch
feature/<short-name>` under it; the report isn't tracked, so this needs no commit.

## Split features

When the user agrees to split a request that is too big, build it as n smaller
features, called parts, and gather them on one branch, so that in the end a single
branch holds the whole request:

1. Parent file. Write `feature/<short-name>.md` like a feature file, but with
   "Parts" in place of "Changes" and "Verify": the parts in the order to build them,
   each with its short name and one line on what it does. Each part must work and be
   reviewable on its own. Wait for approval. Then, starting as phase 4 says, create
   the parent branch `feature/<short-name>` and commit the parent file on it.
2. Each part, in order, goes through phases 1 to 6, with these differences. Before it
   starts, if the default branch has moved ahead of the parent branch, say so, show
   the commits it would bring in and ask whether to merge it into the parent branch
   first; if that merge isn't clean, stop and tell the user. In phases 1 and 2 ask
   only what the parent file doesn't already answer. Its feature file is
   `feature/<short-name>--<part>.md` and its branch is `feature/<short-name>--<part>`,
   created from the parent branch, up to date (git doesn't allow
   `feature/<short-name>/<part>` next to `feature/<short-name>`). In phase 5 the
   branch diff is the one against the parent branch.
3. At the end of a part, instead of phase 7, merge it into the parent branch: show
   the user the part's commits and ask; after their OK, run `git merge --no-ff` on
   the parent branch, so each part stays one merge in the history. If the merge isn't
   clean, stop and tell the user. Then offer to delete the merged part branch.
4. If a part shows the plan is wrong (a later part must change, a part is missing or
   no longer needed), update the parent file's "Parts", wait for approval and commit
   it on the parent branch.
5. After the last part, phase 7 is done once, for the parent branch, the one that
   gets merged into the default branch: build the summary from the parent file,
   every part's feature file and all the parent branch's commits.

Which parts are done is in git, not in the parent file: they are the part branches
merged into the parent branch (the `--no-ff` merges in its history). When the user
resumes a split feature, in this session or a new one, read the parent file and that
history, say which part comes next and start it from phase 1.

## After the flow

A question during a phase: answer it, then carry on with that phase. Between phase 6
and the merge request summary, and after it, answer questions normally. A change to
the same feature: update the feature file and wait for approval as in phase 3,
implement it as in phase 4 and, if the docs were already written, update them as in
phase 6. The merge request summary still waits as phase 7 says; if it was already
written, give it again updated once the change is done. A new feature: start again
from phase 1; the next part of a split feature: see "Split features".
