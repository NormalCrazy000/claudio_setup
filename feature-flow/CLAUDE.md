# feature-flow

One skill in two versions:

- `skills/feature-agent/SKILL.md`: agent version, for Claude Code (runs commands,
  writes files, uses a subagent for the review).
- `skills/feature-chat/SKILL.md`: chat version (the user runs commands and pastes
  the output), for Claude Code and for Microsoft 365 Copilot Chat. In Copilot it goes
  in the agent's Instructions, so keep it under 8000 characters.

Rules:

- Keep the two versions aligned: a change to a phase goes into both, unless it is
  about running commands, files or subagents.
- `skills/feature-agent/karpathy-guidelines.md` is the only copy of the guidelines:
  both versions use it. Never edit it (copied unmodified, MIT, licence next to it).
- On every change bump `version` in `.claude-plugin/plugin.json` and in
  `.claude-plugin/marketplace.json`.
