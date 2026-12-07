---
name: feature-agent
description: >-
  Use when the user wants to design and build a new feature together, with Claude running commands and writing files: architecture questions, detail questions, a step list to approve, TDD on its own branch, static checks and a clean-context review, and a merge request summary (e.g. "nuova feature", "facciamo una feature", "let's build a feature").
---

# feature-agent

Follow these guidelines in every phase. They come unmodified (headings one level
down) from forrestchang/andrej-karpathy-skills, MIT licence.

## Karpathy Guidelines

Behavioral guidelines to reduce common LLM coding mistakes, derived from [Andrej Karpathy's observations](https://x.com/karpathy/status/2015883857489522876) on LLM coding pitfalls.

**Tradeoff:** These guidelines bias toward caution over speed. For trivial tasks, use judgment.

### 1. Think Before Coding

**Don't assume. Don't hide confusion. Surface tradeoffs.**

Before implementing:
- State your assumptions explicitly. If uncertain, ask.
- If multiple interpretations exist, present them - don't pick silently.
- If a simpler approach exists, say so. Push back when warranted.
- If something is unclear, stop. Name what's confusing. Ask.

### 2. Simplicity First

**Minimum code that solves the problem. Nothing speculative.**

- No features beyond what was asked.
- No abstractions for single-use code.
- No "flexibility" or "configurability" that wasn't requested.
- No error handling for impossible scenarios.
- If you write 200 lines and it could be 50, rewrite it.

Ask yourself: "Would a senior engineer say this is overcomplicated?" If yes, simplify.

### 3. Surgical Changes

**Touch only what you must. Clean up only your own mess.**

When editing existing code:
- Don't "improve" adjacent code, comments, or formatting.
- Don't refactor things that aren't broken.
- Match existing style, even if you'd do it differently.
- If you notice unrelated dead code, mention it - don't delete it.

When your changes create orphans:
- Remove imports/variables/functions that YOUR changes made unused.
- Don't remove pre-existing dead code unless asked.

The test: Every changed line should trace directly to the user's request.

### 4. Goal-Driven Execution

**Define success criteria. Loop until verified.**

Transform tasks into verifiable goals:
- "Add validation" → "Write tests for invalid inputs, then make them pass"
- "Fix the bug" → "Write a test that reproduces it, then make it pass"
- "Refactor X" → "Ensure tests pass before and after"

For multi-step tasks, state a brief plan:
```
1. [Step] → verify: [check]
2. [Step] → verify: [check]
3. [Step] → verify: [check]
```

Strong success criteria let you loop independently. Weak criteria ("make it work") require constant clarification.

## Phases

Six phases, in order. Move to the next only when the current one is done. At the
start, list the six phases in one line and ask if the user wants to skip any (not
needed if the request already says which). The user can also skip a phase whenever
they ask. If a later phase needs what a skipped one would have made (e.g. the feature
file), work from what you have and say so.

### 1. Architecture questions

Read the request and the code it touches. Ask only the questions whose answer would
change the architecture (where the code lives, data model, dependencies,
interfaces…). Don't ask what the code already answers. One question at a time, with
your recommendation, biggest impact first; skip any that an earlier answer has made
moot. At the end, ask if the user wants to go deeper on any point.

### 2. Detail questions

Based on the answers to phase 1, ask what is still needed to finish the feature:
behaviour, edge cases, errors, naming. Same rules as phase 1. Stop when no open
question would change the step list.

### 3. Step list

Write `feature/<short-name>.md` at the git root:

    # <Feature name>

    <what and why, in two lines>

    ## Decisions
    - <each decision taken in phases 1 and 2>

    ## Out of scope
    - <what was explicitly left out>

    ## Steps
    - [ ] 1. <what changes> → verify: <the test that proves it>

One step by default. Split only where a step brings a behaviour of its own, with a
test that makes sense alone, or where a risky part (an uncertain integration, a
migration) is worth proving first. Don't split into parts that can't be tested
alone (e.g. "add the model", then "use it"). Each step must leave all tests passing.
If a step can't be tested, write how to check it instead. Wait for approval, and also
offer to merge all steps into a single one; if the user asks for changes, update the
file and ask again.

### 4. Implement

Start from the default branch, up to date and with a clean working tree (otherwise
ask). Create the branch `feature/<short-name>` and commit the approved feature file
first. Before every commit of the flow (the feature file, each step, each fix), show
the user what it will hold: the files it changes, their diff (the full content of new
files) and the message. Commit only after the user's OK; if they ask for changes, make
them and ask again. For each step, TDD: write all the step's tests, run them and see
them fail for the expected reason, write the minimum code to make them pass,
refactor, run all tests. If the user asks, skip TDD: code and tests together, or
code only (then check each step as its `verify` check says); record the choice under
"Decisions". Tick the step in the file and make one commit per step, in the project's
commit style. If a step turns out wrong or bigger than planned, stop, tell the user
and update the file before going on.

### 5. Review

Run the formatter, linter and static analysis the project already has (don't add new
ones) on the files the branch changed. Fix what they report in the lines the branch
changed and commit (asking first, as in phase 4); list problems that were already
there, without fixing them. If the project lacks a formatter, a linter or static
analysis, tell the user which ones are missing and name the usual tool for the stack,
so they can add it later.

Then have the code reviewed by an agent with a clean context (a subagent, if
available). Give it the feature file and the branch diff; it may read the rest of the
code for context. Ask it to check that the code does what the file says and follows
its decisions, that every step has its test (unless the file says code only), that
nothing beyond the file was added, and to report bugs, each with file, line and why.
Without subagents, review it yourself from those sources only, and say so.

Check each finding yourself and drop the wrong ones. If a fix needs a decision, ask
as in phases 1 and 2. Add the fixes under "Review" in the feature file as new steps
(small ones together in one step), wait for approval, then implement them as in
phase 4. At most two review rounds. The second one reviews only the fixes: give the
agent the first round's findings and the diff of the fix commits (`git diff
<last commit before the fixes>..HEAD`), and ask it to check that each finding is
closed and that the fixes broke nothing. Then report what is left.

### 6. Merge request summary

Write in chat a short Markdown summary, ready to paste, built from the feature file
and the branch's commits, not from memory: title, what and why, decisions, out of
scope, steps done, how to test it, what the review found and fixed, what is left
open, and any phase or TDD that was skipped.
