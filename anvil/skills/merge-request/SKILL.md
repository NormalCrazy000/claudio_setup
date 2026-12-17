---
name: merge-request
description: >-
  Use when the user wants a title and description for the changes not yet committed, to use for a merge request (e.g. "scrivi la merge request", "testo della MR", "titolo e descrizione").
---

# merge-request

Read the changes not yet committed (`git diff HEAD` and new untracked files) and
write in chat, ready to paste:

- a title: one line, under 72 characters;
- a description: what changes and why, in a few short lines or bullets.
