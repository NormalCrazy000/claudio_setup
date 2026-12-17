---
name: plan
description: >-
  Use when the user wants to design a feature or a big request before building it: questions one at a time, then a plan file whose points each become a feature to build with forge (e.g. "pianifichiamo", "facciamo un piano", "progettiamo la feature", "let's plan this feature").
---

# plan

Design a request with the user and write a plan file: the feature, or, only if it
is too big to review in one go, the points to build in order, each a small feature.
The user copies the feature, or one point at a time, into a new session with the
forge skill. Only design and write the plan: write no code.

The plan file can be read by attackers: never write in them a security
problem that is still open; tell the user in chat only.

## 1. Architecture questions

Read the request and the code it touches. Ask only the questions whose answer would
change the architecture (where the code lives, data model, dependencies,
interfaces…). Don't ask what the code already answers. One question at a time, with
your recommendation, biggest impact first; skip any that an earlier answer has made
moot. At the end, ask if the user wants to go deeper on any point.

## 2. Detail questions

Based on the answers to phase 1, ask what is still needed to build every point:
behaviour, edge cases, errors, naming, and, if it is too big, how to split it. Same
rules as phase 1. Stop when no open question would change the plan.

## 3. Plan file

Write `plan/<short-name>.md` at the git root:

    # <short-name>: <Feature name>

    <what and why, in two lines>

    ## Decisions
    - <each decision>

    ## Changes
    - <what changes, where>

forge uses the short name, in kebab case, for the branch `feature/<short-name>`.

Only if the feature is too big to review in one go, split it into points in build
order instead: after the title and the two lines, one `## <n>. <point-short-name>:
<Feature name>` section per point, each with the two lines and the sections above as
`###`. Each point must:

- be small enough to review in one go, and work on its own once the points before it
  are merged;
- stand on its own: the user copies it alone into a new session, so it must say
  everything needed to build it. Repeat the decisions it shares with other points,
  never write "as in point 2";
- have a short name, in kebab case, unique in the plan, used for the branch
  `feature/<point-short-name>`.

Wait for approval; if the user asks for changes, update the file and ask again.
Commit nothing: the user commits.

End by telling the user to copy the plan into a new session with forge; with points,
copy point 1, and each next point once the one before it is merged. The points done
are the merged branches `feature/<point-short-name>`: when the user asks which comes
next, read the plan and the git history.

## Changing the plan

If building shows the plan is wrong (a later point must change, a point is missing or
no longer needed), update the points not yet built and wait for approval.
