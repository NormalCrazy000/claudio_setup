---
name: plan
description: >-
  Use when the user wants to design a feature or a big request before building it: questions one at a time, then a plan file whose points each become a feature to build, all together with forge-plan or one at a time with forge (e.g. "pianifichiamo", "facciamo un piano", "progettiamo la feature", "let's plan this feature").
---

# plan

Design a request with the user and write a plan file: the points to build in order,
each a small feature, or a single point if the request is small. The forge-plan skill
then builds the whole plan, running forge on each point. Only design and write the plan: write no code.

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

Write `plan/<short-name>.md` at the git root. The forge-plan skill reads it, so keep
exactly this structure, always with points, even if there is only one:

    # <short-name>: <Feature name>

    <what and why, in two lines>

    ## [ ] 1. <point-short-name>: <Point name>

    <what and why, in two lines>

    ### Decisions
    - <each decision>

    ### Changes
    - <what changes, where>

    ## [ ] 2. <point-short-name>: <Point name>
    …

The short names are in kebab case. forge-plan uses the plan's one for the branch
`feature/<short-name>`, and changes `[ ]` to `[x]` when a point is built and committed.
Use no other `##` heading.

Use one point if the feature is small enough to review in one go; only if it is too big,
split it into points in build order. Each point must:

- be small enough to review in one go, and work on its own once the points before it
  are built;
- stand on its own: forge gets it alone, in a clean context, and can't ask, so it must
  say everything needed to build it. Repeat the decisions it shares with other points,
  never write "as in point 2";
- have a short name unique in the plan.

Wait for approval; if the user asks for changes, update the file and ask again.
Commit nothing: forge-plan commits the plan file with the first point.

End by telling the user to run forge-plan in a new session to build the whole plan, or
to copy a single point into forge to build it by hand. When the user asks which point
comes next, it is the first `[ ]` one, on the branch `feature/<short-name>` if it exists.

## Changing the plan

If building shows the plan is wrong (a later point must change, a point is missing or
no longer needed), update the points not yet built and wait for approval. Never change
the `[x]` ones.
