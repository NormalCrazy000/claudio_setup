# anvil

Three skills that work together, and `audit` and `security`, which work on their own.

`plan` designs a request with the user: architecture questions, then detail questions (one at a time, with a
recommendation), and writes `plan/<name>.md`, approved and left for you to commit, with the
feature's decisions and what changes; only if it is too big, a list of points in
build order, each a small feature that stands on its own.

`forge` builds one feature, usually a point copied from the plan into a new session,
in two phases: TDD on the branch `feature/<name>` (the whole feature in one go), then
a review of the new code by a subagent with a clean context, looking for bugs and
improvements to fix (the project's own checks are left to the project).

`merge-request` reads the changes not yet committed and writes a title and
description to paste in the merge request.

`audit` checks the project's dependencies, transitive ones included, for known
vulnerabilities, with a scanner (the project's own, one already installed, or one it
proposes to install) or by hand on OSV data, and reports in chat which version to install: one
checked to have no known vulnerabilities itself, with its release date and a warning
if it has been out for less than 7 days. It changes no project file.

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
| [`forge`](skills/forge/SKILL.md) | Claude Code (skill in the plugin) | Claude: creates the branch, writes files, runs tests, reviews with a subagent; you commit |
| [`copilot/INSTRUCTIONS.md`](copilot/INSTRUCTIONS.md) | Microsoft 365 Copilot Chat (agent instructions, not in the plugin) | the user: the agent gives each changed file whole or the exact block to replace |

## Install on Claude Code

From a local clone of this repo:

```
/plugin marketplace add ./anvil
/plugin install anvil@anvil
```

To design a request, say e.g. "pianifichiamo", or call `/anvil:plan`. To build a
feature or a point of the plan, say e.g. "facciamo una feature", or call
`/anvil:forge`. To get the merge request text, say e.g. "scrivi la merge
request", or call `/anvil:merge-request`. To check the dependencies, say e.g.
"verifica le vulnerabilità", or call `/anvil:audit`. To check the whole project, say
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
