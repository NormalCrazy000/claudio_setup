# feature-flow

One skill in two versions:

- `skills/feature-agent/SKILL.md`: agent version, for Claude Code (runs commands,
  writes files, uses a subagent for the review).
- `skills/feature-chat/SKILL.md`: chat version (the user runs commands and git on
  their own), for Claude Code and for Microsoft 365 Copilot Chat. In Copilot it goes
  in the agent's Instructions, so keep it under 8000 characters. It is simpler on
  purpose, for weaker models: three phases (architecture questions, detail
  questions, implement), no feature file, review or merge request summary, and it
  never asks the user to run, paste or commit anything.

Rules:

- The two versions are different on purpose: a change goes only into the one the
  request names, unless the user asks for both.
- Both skills include the same "Coding rules", a short adaptation of the Karpathy
  guidelines (MIT, licence in `karpathy-guidelines-LICENSE.txt`): keep the two
  copies identical, and keep the attribution.
- On every change bump `version` in `.claude-plugin/plugin.json` and in
  `.claude-plugin/marketplace.json`.
