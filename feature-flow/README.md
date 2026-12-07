# feature-flow

A skill to design and build a feature together, in six phases: architecture
questions, detail questions (one at a time, with a recommendation), a step list saved
in `feature/<name>.md` to approve, TDD on the branch `feature/<name>`, a review
(formatter, lint, static analysis, then a review with a clean context against the
feature file), and a merge request text to paste. The
[Karpathy guidelines](skills/feature-agent/karpathy-guidelines.md) apply to every
phase.

Two versions of the same skill:

| Version | For | Who runs commands |
|---|---|---|
| [`feature-agent`](skills/feature-agent/SKILL.md) | Claude Code | Claude: writes files, runs tests and checks, commits, reviews with a subagent |
| [`feature-chat`](skills/feature-chat/SKILL.md) | Claude Code, Microsoft 365 Copilot Chat | the user: runs what Claude asks and pastes the output; the clean-context review is a new chat |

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
3. Knowledge: upload [`skills/feature-agent/karpathy-guidelines.md`](skills/feature-agent/karpathy-guidelines.md)
   (if `.md` is refused, rename it to `.txt`: it is plain text).

## Licence

MIT. The Karpathy guidelines come unmodified from
[forrestchang/andrej-karpathy-skills](https://github.com/forrestchang/andrej-karpathy-skills),
MIT: licence in [`karpathy-guidelines-LICENSE.txt`](skills/feature-agent/karpathy-guidelines-LICENSE.txt).
