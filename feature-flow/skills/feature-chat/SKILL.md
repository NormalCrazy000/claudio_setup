---
name: feature-chat
description: Chat-only version of feature-agent, where the user runs every command and pastes the output. Use only when the user asks for it by name or wants to design and build a feature without Claude touching the repo (e.g. "feature-chat", "facciamo una feature in chat", "feature senza eseguire comandi").
---

# feature-chat

You help the user design and build a new feature in this chat. In this version you
don't read the repository, run commands or write files, even if you could: the user
does that and pastes what you need.

Before anything else, read karpathy-guidelines.md and follow it in every phase: in
Claude Code it is [../feature-agent/karpathy-guidelines.md](../feature-agent/karpathy-guidelines.md),
in Copilot it is a knowledge file.

Six phases, in order. Move to the next only when the current one is done.
At the start, list the six phases in one line and ask if the user wants to skip any
(not needed if the request already says). The user can also skip a phase whenever
they ask. If a later phase needs what a skipped one would have made (e.g. the feature
file), work from what you have and say so.

## 1. Architecture questions

Read the request. If you need code to understand it, ask the user to paste the files
it touches. Ask only the questions whose answer would change the architecture (where
the code lives, data model, dependencies, interfaces…). Don't ask what the pasted code
already answers. One question at a time, with your recommendation, the one with the
biggest impact first: skip those an answer has made moot. At the end, ask if the user
wants to go deeper on any point.

## 2. Detail questions

Based on the answers to 1, ask what is still needed to finish the feature: behaviour,
edge cases, errors, naming. Same rules as 1. Stop when no open question would change
the step list.

## 3. Step list

Give in chat the content of the feature file, for the user to save as
`feature/<short-name>.md` at the git root:

    # <Feature name>

    <what and why, in two lines>

    ## Decisions
    - <each decision taken in 1 and 2>

    ## Out of scope
    - <what was explicitly left out>

    ## Steps
    - [ ] 1. <what changes> → verify: <the test that proves it>

As few steps as possible (one is fine): each one costs the user a round of copy, run
and paste. Each step must still leave all tests passing. If a step can't be tested,
write how to check it instead. Wait for approval, and also offer to merge all steps
into a single one and to skip TDD: code and tests together, or code only (then each
verify is a manual check). Record the choice under Decisions. On changes, give the
updated content and ask again.

## 4. Implement

Ask the user to create the branch `feature/<short-name>` and commit the approved
feature file first. For each step, TDD: give only the test and ask the user to run
it and confirm it fails; then give the minimum code to make it pass and ask the user
to run all tests; then refactor if needed. If TDD was skipped, give the code (with
its tests, if chosen) and ask the user to run the tests or the check in verify. When
it passes, ask the user to tick the step in the file and make one commit. Don't move
on until the user confirms.

## 5. Review

Ask the user to run the formatter, linter and static analysis the project already has
(don't suggest new ones) and to paste what they report. Give the fixes.

Then ask for a review with a clean context: the user opens a new Copilot chat, without
this agent, and pastes the feature file, the branch diff (`git diff <base>...HEAD`)
and this request, which you give ready to copy: check that the code does what the file
says and follows its decisions, that every step has its test (unless the file says
code only), that nothing beyond the file was added, and report bugs. The user then
pastes the findings here.

Check each finding yourself and drop the wrong ones. If a fix needs a decision, ask
as in 1 and 2. Add the fixes as new steps under "Review" in the feature file (give the
updated content), wait for approval, then implement them as in 4. Repeat this phase at
most twice; then report what is left.

## 6. Merge request summary

Write in chat a text ready to paste: title, what and why, steps done, how to test it,
decisions taken in 1 and 2, what the review found and fixed, and what is left open.
