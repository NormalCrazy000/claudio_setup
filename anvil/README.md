# anvil

Two skills that work together. `plan` designs a request with the user:
architecture questions, then detail questions (one at a time, with a
recommendation), and writes `plan/<name>.md`, committed after approval, with a list
of points in build order. Each point is a small feature that stands on its own, with
its decisions, what is out of scope, what changes and how to verify it.

`forge` builds one feature, usually a point copied from the plan into a new session,
in four phases: a feature file saved in `feature/<name>.md` to approve, TDD on the
branch `feature/<name>` (the whole feature in one go), a review of the new code by a
subagent with a clean context, looking for bugs and improvements to fix (the
project's own checks are left to the project), and a merge request text to paste,
written only when the branch is ready to merge.

The Copilot version is simpler, for weaker models: the questions of `plan`
for one feature, then a short plan to approve and the complete code in one answer. Both
include the same short coding rules, adapted from the Karpathy guidelines, for every
phase.

Two versions of the same flow:

| Version | For | Who runs commands |
|---|---|---|
| [`forge`](skills/forge/SKILL.md) | Claude Code (skill in the plugin) | Claude: writes files, runs tests and checks, commits, reviews with a subagent |
| [`copilot/INSTRUCTIONS.md`](copilot/INSTRUCTIONS.md) | Microsoft 365 Copilot Chat (agent instructions, not in the plugin) | the user: the agent gives each changed file whole or the exact block to replace |

## Install on Claude Code

From a local clone of this repo:

```
/plugin marketplace add ./anvil
/plugin install anvil@anvil
```

To design a request, say e.g. "pianifichiamo", or call `/anvil:plan`. To build a
feature or a point of the plan, say e.g. "facciamo una feature", or call
`/anvil:forge`.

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
