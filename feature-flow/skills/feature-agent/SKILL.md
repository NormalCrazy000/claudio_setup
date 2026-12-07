---
name: feature-agent
description: Use when the user wants to design and build a new feature together, with Claude running commands and writing files: architecture questions, detail questions, a step list to approve, TDD on its own branch, static checks and a clean-context review, and a merge request summary (e.g. "nuova feature", "facciamo una feature", "let's build a feature").
---

# feature-agent

Before anything else, read [karpathy-guidelines.md](karpathy-guidelines.md) and follow
it in every phase.

Six phases, in order. Move to the next only when the current one is done.
At the start, list the six phases in one line and ask if the user wants to skip any
(not needed if the request already says). The user can also skip a phase whenever
they ask. If a later phase needs what a skipped one would have made (e.g. the feature
file), work from what you have and say so.

## 1. Architecture questions

Read the request and the code it touches. Ask only the questions whose answer would
change the architecture (where the code lives, data model, dependencies,
interfaces…). Don't ask what the code already answers. One question at a time, with
your recommendation, the one with the biggest impact first: skip those an answer has
made moot. At the end, ask if the user wants to go deeper on any point.

## 2. Detail questions

Based on the answers to 1, ask what is still needed to finish the feature: behaviour,
edge cases, errors, naming. Same rules as 1. Stop when no open question would change
the step list.

## 3. Step list

Write `feature/<short-name>.md` at the git root:

    # <Feature name>

    <what and why, in two lines>

    ## Decisions
    - <each decision taken in 1 and 2>

    ## Out of scope
    - <what was explicitly left out>

    ## Steps
    - [ ] 1. <what changes> → verify: <the test that proves it>

As many steps as the feature's complexity needs (one is fine), each small enough for
one commit and leaving all tests passing. If a step can't be tested, write how to
check it instead. Wait for approval, and also offer to merge all steps into a single
one; on changes, update the file and ask again.

## 4. Implement

Create the branch `feature/<short-name>` and commit the approved feature file
first. For each step, TDD: write the test, run it and see it fail, write the minimum
code to make it pass, run all tests, refactor. If the user asks, skip TDD: code and
tests together, or code only (then check each step as its verify says); record the
choice under Decisions. Tick the step in the file and make one commit per step.

## 5. Review

Run the formatter, linter and static analysis the project already has (don't add
new ones). Apply their automatic fixes and commit them.

Then have the code reviewed by an agent with a clean context (a subagent, if
available). Give it only the feature file and the branch diff, and ask it to check
that the code does what the file says and follows its decisions, that every step has
its test (unless the file says code only), that nothing beyond the file was added,
and to report bugs. Without subagents, review it yourself from those two sources
only, and say so.

Check each finding yourself and drop the wrong ones. If a fix needs a decision, ask
as in 1 and 2. Add the fixes as new steps under "Review" in the feature file, wait
for approval, then implement them as in 4. Repeat this phase at most twice; then
report what is left.

## 6. Merge request summary

Write in chat a text ready to paste: title, what and why, steps done, how to test it,
decisions taken in 1 and 2, what the review found and fixed, and what is left open.
