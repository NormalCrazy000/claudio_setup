# feature-flow

A skill to design and build a feature together. The agent version has six phases:
architecture questions, detail questions (one at a time, with a recommendation), a
feature file saved in `feature/<name>.md` to approve, TDD on the branch
`feature/<name>` (the whole feature in one go, no steps), a review (formatter, lint,
static analysis, then a review with a clean context against the feature file), and a
merge request text to paste. The chat version is simpler, for weaker models: the same
questions, then a short plan to approve and the complete code in one answer. Both
include the same short coding rules, adapted from the Karpathy guidelines, for every
phase.

Two versions of the same skill:

| Version | For | Who runs commands |
|---|---|---|
| [`feature-agent`](skills/feature-agent/SKILL.md) | Claude Code | Claude: writes files, runs tests and checks, commits, reviews with a subagent |
| [`feature-chat`](skills/feature-chat/SKILL.md) | Claude Code, Microsoft 365 Copilot Chat | the user, on their own: Claude never asks them to run, paste or commit anything, and gives each changed file whole or the exact block to replace |

## Install on Claude Code

From a local clone of this repo:

```
/plugin marketplace add ./feature-flow
/plugin install feature-flow@feature-flow
```

Both skills are installed. Say e.g. "facciamo una feature" (or call
`/feature-flow:feature-agent`) for the agent version, and "facciamo una feature in
chat" (or call `/feature-flow:feature-chat`) for the chat version.

## Install on Microsoft 365 Copilot Chat

1. Create an agent (e.g. "Feature") → Edit → Configure.
2. Instructions: paste the content of [`skills/feature-chat/SKILL.md`](skills/feature-chat/SKILL.md),
   without the front matter (the lines between the two `---` at the top).

## Licence

MIT. The coding rules in both skills are adapted from the Karpathy guidelines in
[forrestchang/andrej-karpathy-skills](https://github.com/forrestchang/andrej-karpathy-skills),
MIT: licence in [`karpathy-guidelines-LICENSE.txt`](karpathy-guidelines-LICENSE.txt).
