---
name: forge
description: >-
  Use when the user wants to design and build a feature or change together, or to make a fix from a sentinel report (e.g. "nuova feature", "facciamo una feature", "let's build a feature", "fai la fix 3 di security-audit/…").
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

Commit messages, docs, code comments, the feature file and the merge request summary
can be read by attackers: never write in them a security problem that is still open,
or how to use it. Describe a fix as what changes ("validate the path parameter"), not
as the attack it stops. Tell the user about an open problem in chat only, and offer to
record it somewhere private (never in a tracked file).

## Commits

Commit on the feature branch without asking, in the project's commit style, and tell
the user what each commit holds. The user reviews the whole branch before the merge.

## Phases

Seven phases, in order: move to the next only when the current one is done. The user
can skip a phase whenever they ask; if a later phase needs what a skipped one would
have made (e.g. the feature file), work from what you have and say so.

Trivial requests: if the request is trivial, skip phases 1 and 2, say so in one line
and start from phase 3 with a short feature file; in phase 4 commit it together with
the feature. Trivial means all of these: there is only one reasonable way to do it, it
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

If something can't be tested, write how to check it instead. If the feature looks too
big to review in one go, suggest splitting it into parts (see "Split features").
Wait for approval; if the user asks for changes, update the file and ask again.

### 4. Implement

Start from the default branch (from the parent branch, for a part of a split
feature), up to date and with a clean working tree (otherwise ask; the untracked
feature files and a `security-audit/` report don't count). Create the branch
`feature/<short-name>` and commit the approved feature file first (for a trivial
request, together with the feature). Before writing code, run the existing tests and
tell the user which already fail; leave them alone. TDD: write all the tests in
"Verify", see them fail for the expected reason, write the minimum code to make them
pass, refactor, run all tests. If the user asks, skip TDD and record it under
"Decisions". Make one commit for the whole feature.

Comment the code as the project already does (doc comments in its format, in the
language of its comments), and add a short comment wherever the why isn't obvious:
a business rule, a workaround, a limit, a choice from "Decisions". Update the comments
your change made false.

If the plan changes (the feature is wrong, bigger than planned, or needs a decision
the file doesn't cover), go back to phase 3: ask, update the feature file, wait for
approval, then resume from the changed "Verify" items. Stop and tell the user, instead
of working around it, when a test fails for an unexpected reason, the tests can't be
run, or a problem is still there after two attempts.

### 5. Review

1. Project checks. Run the formatter, linter and static analysis the project already
   has on the files the branch changed. Fix what they report in the changed lines and
   commit; list the problems that were already there, without fixing them.
2. Dependencies and CI. If the branch added or updated dependencies (the project's,
   local development or CI ones), check that each is maintained, recent and without
   known vulnerabilities. If it changed the CI pipeline, check the changes for
   security. Report what you find; change a version only after the user's OK.
3. Clean-context review. Have the code reviewed by a subagent, which sees nothing of
   this session: give it the feature file, the branch diff and what to check. Ask it
   to check that the code does what the file says and follows its decisions, that
   every "Verify" item has its test (unless TDD was skipped), that nothing beyond the
   file was added, and to report bugs and security problems in the changed code, each
   with file, line and why. Without subagents, review it yourself from those sources
   only, and say so.

Check each finding of step 3 yourself and drop the wrong ones. If a fix needs a
decision, ask as in phase 1 and add it under "Decisions". Add the fixes under "Review"
in the feature file, wait for approval, then implement them in one commit. At most two
review rounds: the second gives the agent the first round's findings and the diff of
the fix commits, to check that each finding is closed and nothing broke. Then report
what is left.

### 6. Documentation

Update the documentation the project already has (never create a new docs folder):
change only what the feature made false, and add only what users need and the code
doesn't tell them (a new command, option, configuration, setup step). Follow its
structure and language. If nothing changes, say so in one line. Commit on the branch.

### 7. Merge request summary

After phase 6, tell the user the branch is ready and that you will write the summary
when they say it is ready to merge (they can still ask for changes). Then write in
chat a short Markdown summary, ready to paste, built from the feature file and the
branch's commits: title, what and why, decisions, what changed, how to test it, what
the review found and fixed, what is left open, and any phase or TDD that was skipped.

If the feature makes a fix from a `security-audit/` report, offer to mark that fix
done in the report with the line `- Done: branch feature/<short-name>` (the report
isn't tracked: no commit).

## Split features

When the user agrees to split a request, build it as smaller features, called parts,
gathered on one parent branch:

1. Parent file. Write `feature/<short-name>.md` like a feature file, but with "Parts"
   in place of "Changes" and "Verify": the parts in build order, each with its short
   name and one line on what it does. Each part must work and be reviewable on its
   own. Wait for approval, then create the parent branch `feature/<short-name>` as
   phase 4 says and commit the parent file on it.
2. Each part goes through phases 1 to 6. In phases 1 and 2 ask only what the parent
   file doesn't answer. Its feature file is `feature/<short-name>--<part>.md` and its
   branch `feature/<short-name>--<part>`, created from the up-to-date parent branch.
   In phase 5 the diff is the one against the parent branch. If the default branch
   has moved ahead of the parent branch, say so.
3. Instead of phase 7, show the part's commits and, after the user's OK, merge it
   into the parent branch with `git merge --no-ff`. If the merge isn't clean, stop
   and tell the user. Then offer to delete the part branch.
4. If a part shows the plan is wrong, update the parent file's "Parts", wait for
   approval and commit it on the parent branch.
5. After the last part, do phase 7 once for the parent branch, from the parent file,
   every part's feature file and all its commits.

The parts done are the `--no-ff` merges in the parent branch's history. When the user
resumes a split feature, read the parent file and that history, say which part comes
next and start it from phase 1.

## After the flow

A change to the same feature restarts from phase 3, then phases 4 and 6; if the
summary was already written, give it again updated.
