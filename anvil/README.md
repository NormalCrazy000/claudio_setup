# anvil

A skill to design and build a feature together. The agent version has seven phases:
architecture questions, detail questions (one at a time, with a recommendation), a
feature file saved in `feature/<name>.md` to approve, TDD on the branch
`feature/<name>` (the whole feature in one go, no steps), a review (formatter, lint,
static analysis, a check of the versions of new dependencies, the project's, the
local development ones and the CI pipeline's, a security check of CI pipeline
changes, then a review with a clean context against the feature file, security
included), the
project's existing documentation updated (only what the feature made false or users
need to know; no new docs folder), and a
merge request text to paste, written only when the branch is ready to merge. A request
too big to review in one go can be split into parts, each built with the whole flow
on its own branch and merged into one parent branch `feature/<name>`, which in the end
holds the whole request and gets a single merge request text. The Copilot version is simpler, for weaker models: the same
questions, then a short plan to approve and the complete code in one answer. Both
include the same short coding rules, adapted from the Karpathy guidelines, for every
phase.

The plugin also has `sentinel`, for what was built without the flow: it audits
the whole repository (secrets in the files and in the git history, every dependency
of the project, of local development and of the CI pipeline, the CI pipeline's
security, static security analysis, a review of the sensitive code, the automatic checks
missing locally and in CI) and writes a report in
`security-audit/<date>.md`, kept out of git, with the findings by severity and a list
of fixes, most severe first, each ready to make by hand or to give to
`forge`. It changes nothing, and it has no Copilot version.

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

Say e.g. "facciamo una feature", or call `/anvil:forge`. For an audit,
say e.g. "audit di sicurezza", or call `/anvil:sentinel`.

## Install on Microsoft 365 Copilot Chat

1. Create an agent (e.g. "Feature") → Edit → Configure.
2. Instructions: paste the whole content of [`copilot/INSTRUCTIONS.md`](copilot/INSTRUCTIONS.md).

## Testing a change

[`evals/scenarios.md`](evals/scenarios.md) lists fixed scenarios for both skills,
each with what to say and what must happen: run the ones of the skill you changed, on
a throwaway repository.

## Licence

MIT. The coding rules in both versions are adapted from the Karpathy guidelines in
[forrestchang/andrej-karpathy-skills](https://github.com/forrestchang/andrej-karpathy-skills),
MIT: licence in [`karpathy-guidelines-LICENSE.txt`](karpathy-guidelines-LICENSE.txt).
