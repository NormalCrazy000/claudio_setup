---
name: forge
description: >-
  Use when the user pastes a feature to build, usually written with the plan skill, to build it on the current branch with TDD and a clean-context review; for a whole plan file, use forge-plan (e.g. "nuova feature", "facciamo una feature", "let's build a feature").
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

### 1. Implement

Work on the current branch and never create one. If it is the default branch, stop and
ask the user to create a branch first. Before writing code, run the existing tests
and tell the user which already fail; leave them alone. TDD: write the tests that
prove the feature works, see them fail for the expected reason, write the minimum
code to make them pass, refactor, run all tests. Commit nothing: the user commits.

Comment the code as you write it, tests included. Give every new function, class and
module a doc comment, in the project's format and in the language of its comments
(English if it has none). Add a short comment wherever the why isn't obvious: a
business rule, a workaround, a limit, a choice from "Decisions". Update the comments
your change made false.

Update the project's docs (README, API docs, guides, changelog, example
configuration) that your change made false or incomplete, and document what the
feature adds for whoever uses it, in the style and language of those docs. Don't
create new docs files unless the feature asks for them.

Stop and tell the user, instead of working around it, when a test fails for an
unexpected reason, the tests can't be run, or a problem is still there after two
attempts.

### 2. Review

The project's own checks (formatter, linter, static analysis) run on their own, so
the review is only a reading of the new code with fresh eyes. Have it done by a
subagent, which sees nothing of this session: give it the request and the diff of the
changes not committed, and let it read the rest of the code for context. Ask it to
find, in the changed code only, bugs (including security problems) and improvements
worth making (simpler code, clearer names, missing tests, missing or false docs and
comments, code beyond what the request asks), each with file, line, why and the fix.
Without subagents, review it yourself from those sources only, and say so.

Check each finding yourself and drop the wrong ones and those against the coding
rules. List the fixes in chat, wait for approval, then implement them following the
rules of phase 1 (TDD, comments, docs, when to stop, no commit). At most two review
rounds: the second gives the subagent the first round's findings and the diff of the
whole change, to check that each finding is closed and nothing broke; its fixes wait
for approval too. Then report what is left.
