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
- Both skills include the Karpathy guidelines, copied unmodified (headings one level
  down; MIT, licence in `karpathy-guidelines-LICENSE.txt`): never edit them, and keep
  the two copies identical.
- On every change bump `version` in `.claude-plugin/plugin.json` and in
  `.claude-plugin/marketplace.json`.
