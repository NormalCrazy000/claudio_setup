---
name: plan
description: >-
  Use when the user wants to design a feature or a big request before building it: questions one at a time, then a plan file whose points each become a feature to build with forge (e.g. "pianifichiamo", "facciamo un piano", "progettiamo la feature", "let's plan this feature").
---

# plan

Design a request with the user and write a plan file: a list of points, each a small
feature the user will copy, one at a time and in order, into a new session with the
forge skill. Only design and write the plan: write no code.

The plan file and its commit can be read by attackers: never write in them a security
problem that is still open; tell the user in chat only.

## 1. Architecture questions

Read the request and the code it touches. Ask only the questions whose answer would
change the architecture (where the code lives, data model, dependencies,
interfaces…). Don't ask what the code already answers. One question at a time, with
your recommendation, biggest impact first; skip any that an earlier answer has made
moot. At the end, ask if the user wants to go deeper on any point.

## 2. Detail questions

Based on the answers to phase 1, ask what is still needed to build every point:
behaviour, edge cases, errors, naming, and how to split the request. Same rules as
phase 1. Stop when no open question would change the plan.

## 3. Plan file

Write `plan/<short-name>.md` at the git root:

    # <Request name>

    <what and why, in two lines>

    ## 1. <point-short-name>: <Feature name>

    <what and why, in two lines>

    ### Decisions
    - <each decision this point needs>

    ### Out of scope
    - <what this point leaves out>

    ### Changes
    - <what changes, where>

    ### Verify
    - <each test that proves this point works>

    ## 2. ...

Split the request into points in build order. Each point must:

- be small enough to review in one go, and work on its own once the points before it
  are merged (a small request is one point);
- stand on its own: the user copies it alone into a new session, so it must say
  everything needed to build it. Repeat the decisions it shares with other points,
  never write "as in point 2";
- have a short name, in kebab case, unique in the plan: forge uses it for the
  feature file and the branch `feature/<point-short-name>`.

If something can't be tested, write how to check it instead. Wait for approval; if
the user asks for changes, update the file and ask again. Then show the commit
message and, after the user's OK, commit the plan on the default branch.

End by telling the user to copy point 1 into a new session with forge, and each next
point once the one before it is merged. The points done are the merged branches
`feature/<point-short-name>`: when the user asks which comes next, read the plan and
the git history.

## Changing the plan

If a point shows the plan is wrong (a later point must change, a point is missing or
no longer needed), update the points not yet built, wait for approval and commit the
plan again.
