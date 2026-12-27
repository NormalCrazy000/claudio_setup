---
name: merge-request
description: >-
  Use when the user wants a title and description for a merge request, from the changes not yet committed or, if there are none, from the commits of the current branch (e.g. "scrivi la merge request", "testo della MR", "titolo e descrizione").
---

# merge-request

Read the changes not yet committed (`git diff HEAD` and new untracked files). If there
are none, read what the current branch adds to the default branch: its commits
(`git log <default>..HEAD`) and their whole diff (`git diff <default>...HEAD`). If there
is nothing there either, say so and write no text. If there are both, use only the
changes not yet committed, and say that the branch's commits are left out.

Write in chat, ready to paste:

- a title: one line, under 72 characters;
- a description: what changes and why, in a few short lines or bullets.
