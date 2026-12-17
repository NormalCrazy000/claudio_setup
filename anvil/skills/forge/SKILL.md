---
name: forge
description: >-
  Use when the user wants to build a feature or change together, from the feature file to a branch ready to merge, often from a point of a plan file written with the plan skill (e.g. "nuova feature", "facciamo una feature", "let's build a feature").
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

## Phases

Four phases, in order: move to the next only when the current one is done. The user
can skip a phase whenever they ask.

The request is usually a point copied from a plan file written with the plan skill,
already complete; or a request of the user's. Read it and the code it touches. Ask
only what the request leaves open and would change the code: one question at a time,
with your recommendation; don't ask what the request or the code already answers. If
the request needs design work (more than one reasonable architecture, or many
decisions), suggest the plan skill instead and stop.

Trivial requests: a request with only one reasonable way to do it, that touches one
place (e.g. a rename, an obvious one-line fix, a field added following an existing
pattern), gets a short feature file, committed together with the feature in phase 2.
If in doubt, it is not trivial.

### 1. Feature file

Write `feature/<short-name>.md` at the git root:

    # <Feature name>

    <what and why, in two lines>

    ## Decisions
    - <each decision, from the request or your questions>

    ## Out of scope
    - <what was explicitly left out>

    ## Changes
    - <what changes, where>

    ## Verify
    - <each test that proves the feature works>

    ## Review
    - <the fixes from the review, added in phase 3>

For a point of a plan, use its short name and copy its sections as they are. If something can't be tested,
write how to check it instead. If the feature looks too big to review in one go,
suggest the plan skill to split it, and stop. Wait for approval; if the user asks for
changes, update the file and ask again.

### 2. Implement

Start from the default branch. Create the branch `feature/<short-name>` and commit the
approved feature file first (for a trivial request, together with the feature). Before
writing code, run the existing tests and tell the user which already fail; leave them
alone. TDD: write all the tests in "Verify", see them fail for the expected reason,
write the minimum code to make them pass, refactor, run all tests. Make one commit for
the whole feature.

Comment the code as the project already does (doc comments in its format, in the
language of its comments), and add a short comment wherever the why isn't obvious:
a business rule, a workaround, a limit, a choice from "Decisions". Update the comments
your change made false.

If the work turns out different (the feature is wrong, bigger than planned, or needs a decision
the file doesn't cover), go back to phase 1: ask, update the feature file, wait for
approval, then resume from the changed "Verify" items. Stop and tell the user, instead
of working around it, when a test fails for an unexpected reason, the tests can't be
run, or a problem is still there after two attempts.

### 3. Review

The project's own checks (formatter, linter, static analysis) run on their own, so
the review is only a reading of the new code with fresh eyes. Have it done by a
subagent, which sees nothing of this session: give it the feature file and the branch
diff, and let it read the rest of the code for context. Ask it to find, in the changed
code only, bugs (including security problems) and improvements worth making (simpler
code, clearer names, missing tests for the "Verify" items, code beyond what the
feature file asks), each with file, line, why and the fix. Without subagents, review
it yourself from those sources only, and say so.

Check each finding yourself and drop the wrong ones and those against the coding
rules. If a fix needs a decision, ask and add it under "Decisions". Add
the fixes under "Review" in the feature file, wait for approval, then implement them
in one commit. At most two review rounds: the second gives the subagent the first
round's findings and the diff of the fix commit, to check that each finding is closed
and nothing broke. Then report what is left.

### 4. Merge request summary

After phase 3, tell the user the branch is ready and that you will write the summary
when they say it is ready to merge (they can still ask for changes). Then write in
chat a short Markdown summary, ready to paste, built from the feature file and the
branch's commits: title, what and why, decisions, what changed, how to test it, what
the review found and fixed, what is left open, and any phase or TDD that was skipped.

## After the flow

A change to the same feature restarts from phase 1, then phases 2 and 3; if the
summary was already written, give it again updated.
