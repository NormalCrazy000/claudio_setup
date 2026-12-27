# anvil

Four skills that work together, and `security`, which works on its own.

`plan` designs a request with the user: architecture questions, then detail questions (one at a time, with a
recommendation), and writes `plan/<name>.md`, for you to approve: a list of points in
build order, each a small feature that stands on its own, with its decisions and what
changes. A small request is a plan with one point.

`forge-plan` builds the whole plan on the branch `feature/<name>`, which it creates: for
each point it runs `forge` in a subagent with a clean context, shows you the fixes of
each review round to approve or refuse, then ticks the point in the plan and commits it.
If it is interrupted, run it again: it starts from the first point not ticked. It never
pushes.

`forge` builds one feature, usually a point of the plan, on the current branch (not the
default one: create a branch first if you use it by hand), in two phases: TDD (the whole feature in one go), then
a review of the new code by a subagent with a clean context, looking for bugs and
improvements to fix (the project's own checks are left to the project).

`merge-request` reads the changes not yet committed or, if there are none (e.g. after
`forge-plan`), the commits of the current branch, and writes a title and description to
paste in the merge request.

`security` checks that vulnerability checks and tests run both in CI and locally,
proposes Trivy and Google's OSV-Scanner where they are missing, and reads the project's
code looking for bugs and security problems. It reports in chat and applies only what
you approve.

The Copilot version is simpler, for weaker models: the questions of `plan`
for one feature, then a short plan to approve and the complete code in one answer. Both
include the same short coding rules, adapted from the Karpathy guidelines, for every
phase.

Two versions of the same flow:

| Version | For | Who runs commands |
|---|---|---|
| [`forge`](skills/forge/SKILL.md) | Claude Code (skill in the plugin) | Claude: writes files, runs tests, reviews with a subagent; you create the branch and commit, or `forge-plan` does |
| [`copilot/INSTRUCTIONS.md`](copilot/INSTRUCTIONS.md) | Microsoft 365 Copilot Chat (agent instructions, not in the plugin) | the user: the agent gives each changed file whole or the exact block to replace |

## Install on Claude Code

From a local clone of this repo:

```
/plugin marketplace add ./anvil
/plugin install anvil@anvil
```

To design a request, say e.g. "pianifichiamo", or call `/anvil:plan`. To build the
whole plan, say e.g. "esegui il piano", or call `/anvil:forge-plan`. To build one
feature or one point, say e.g. "facciamo una feature", or call
`/anvil:forge`. To get the merge request text, say e.g. "scrivi la merge
request", or call `/anvil:merge-request`. To check the whole project, say
e.g. "controlla la sicurezza del progetto", or call `/anvil:security`.

## Install on Microsoft 365 Copilot Chat

1. Create an agent (e.g. "Feature") → Edit → Configure.
2. Instructions: paste the whole content of [`copilot/INSTRUCTIONS.md`](copilot/INSTRUCTIONS.md).

## Testing a change

[`evals/scenarios.md`](evals/scenarios.md) lists fixed scenarios for each skill,
each with what to say and what must happen: run the ones of the skill you changed, on
a throwaway repository.

## Licence

MIT. The coding rules in both versions are adapted from the Karpathy guidelines in
[forrestchang/andrej-karpathy-skills](https://github.com/forrestchang/andrej-karpathy-skills),
MIT: licence in [`karpathy-guidelines-LICENSE.txt`](karpathy-guidelines-LICENSE.txt).
