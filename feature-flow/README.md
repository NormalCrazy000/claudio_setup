# feature-flow

A skill to design and build a feature together, in six phases: architecture
questions, detail questions (one at a time, with a recommendation), a feature file saved
in `feature/<name>.md` to approve, TDD on the branch `feature/<name>` (the whole feature
in one go, no steps), a review
(formatter, lint, static analysis, then a review with a clean context against the
feature file), and a merge request text to paste. The
Karpathy guidelines, included in both skills, apply to every
phase.

Two versions of the same skill:

| Version | For | Who runs commands |
|---|---|---|
| [`feature-agent`](skills/feature-agent/SKILL.md) | Claude Code | Claude: writes files, runs tests and checks, commits, reviews with a subagent |
| [`feature-chat`](skills/feature-chat/SKILL.md) | Claude Code, Microsoft 365 Copilot Chat | the user: runs what Claude asks and pastes the output (Claude does what it can, e.g. creates the feature file); the clean-context review is a new chat |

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

MIT. The Karpathy guidelines in both skills come unmodified (headings one level down) from
[forrestchang/andrej-karpathy-skills](https://github.com/forrestchang/andrej-karpathy-skills),
MIT: licence in [`karpathy-guidelines-LICENSE.txt`](karpathy-guidelines-LICENSE.txt).
