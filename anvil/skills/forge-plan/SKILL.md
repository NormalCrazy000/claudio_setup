---
name: forge-plan
description: >-
  Use when the user wants to build a whole plan written with the plan skill: every point in order with forge, on one branch, with one commit per point (e.g. "esegui il piano", "costruisci tutto il piano", "riprendi il piano", "build the whole plan").
---

# forge-plan

Build every point of a plan file, in order, on one branch: for each point run the
forge skill in a new subagent, bring its review to the user, then commit. You only
coordinate: don't write or fix code yourself. Never push.

## 1. Start

Find the plan: the file the user names, or the only one in `plan/` with points still
to build; if there are several, ask. The points are the headings
`## [ ] <n>. <point-short-name>: <Feature name>`, `[x]` when done. If the file doesn't
have this format, stop and say to update it with the plan skill.

Check `git status`: apart from the plan file, nothing may be uncommitted. Otherwise
stop and ask the user what to do with those changes: they may be a point left halfway.

The branch is `feature/<short-name>`, from the plan's title `# <short-name>: …`. If it
exists, switch to it and read the plan there: you are resuming. If not, create it from
the default branch. If git refuses to switch, stop and tell the user; force nothing.

Tell the user the branch and the points still to build, then start without waiting.

## 2. Each point

Take the first `[ ]` point and, one point at a time:

1. **Build.** Start a new subagent. Give it the whole text of the point, and tell it to
   run the `anvil:forge` skill on it on the current branch, to leave the plan file alone
   and out of the review, and, wherever forge waits for the user, to stop and return to
   you what it would have told them, complete.
2. **Review.** Show the user the fixes it lists, each with file, line, why and the fix,
   and wait: they can approve all, some or none. Send the answer to the same subagent,
   which goes on with forge from there. Do the same for the second review round. Never
   approve for the user.
   If the subagent can't start a reviewer of its own, have it return after building:
   start the reviewer yourself as forge's phase 2 says, and send it the findings.
3. **Commit.** When forge has finished and all tests pass, apart from those that already
   failed before the point, change the point's `[ ]` to `[x]` and commit the point's
   changes together with the plan file: one commit per point, with a message in the style
   of the repository's history that names the point. Look at what you are committing:
   leave out files that don't belong to the point, and tell the user.
4. Say in one line what was built and committed, and go to the next point.

## When to stop

Stop, without committing or going to the next point, when the subagent stops for a
problem, asks a question the point doesn't answer, or finds that the plan is wrong. Tell
the user what happened and what you recommend, and wait. Send their answer to the same
subagent; if the plan must change, first update the points not yet built, as the plan
skill says, and wait for approval.

If the subagent can no longer be reached, start a new one with the point, the
uncommitted changes and where forge had got to.

## 3. End

When every point is `[x]`, run all the tests once more and report: the branch, the
commit of each point, the fixes the user refused and any problem left. The user pushes
and opens the merge request; the merge-request skill writes its text.
