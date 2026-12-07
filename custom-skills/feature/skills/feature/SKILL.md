---
name: feature
description: Use when the user wants to design and build a new feature together: architecture questions, detail questions, a step list to approve, TDD on its own branch, and a merge request summary (e.g. "nuova feature", "facciamo una feature", "let's build a feature").
---

# feature

Before anything else, read [karpathy-guidelines.md](karpathy-guidelines.md) and follow
it in every phase.

Five phases, in order. Move to the next only when the current one is done.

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

Write `feature/<short-name>.md` at the git root: the feature in two lines, the
decisions taken in 1 and 2, then a checklist of steps, as many as the feature's
complexity needs (one is fine). For each step: what changes and which test proves it.
Wait for approval; on changes, update the file and ask again.

## 4. Implement

Create the branch `feature/<short-name>`. For each step, TDD: write the test, run it
and see it fail, write the minimum code to make it pass, run all tests, refactor.
Tick the step in the file and make one commit per step.

## 5. Merge request summary

Write in chat a text ready to paste: title, what and why, steps done, how to test it,
decisions taken in 1 and 2.
