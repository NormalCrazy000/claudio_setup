# feature-flow

One flow in two versions, plus a skill to audit a whole repository:

- `skills/feature-agent/SKILL.md`: Claude Code skill (runs commands, writes files,
  uses a subagent for the review).
- `skills/security-audit/SKILL.md`: Claude Code skill that audits the whole
  repository, past changes included, and writes a local report with a list of
  fixes, for the user to make by hand or with feature-agent; it changes no code. It
  has no Copilot version, and the rules below about the two versions don't apply
  to it.
- `copilot/INSTRUCTIONS.md`: Microsoft 365 Copilot Chat agent, not a skill and not
  part of the plugin (the user runs commands and git). It goes in the
  agent's Instructions, so keep it under 8000 characters. It is simpler on purpose,
  for weaker models: three phases (architecture questions, detail
  questions, implement), no feature file, review or merge request summary.

Rules:

- The two versions are different on purpose: a change goes only into the one the
  request names, unless the user asks for both.
- Both versions include the same "Coding rules", a short adaptation of the Karpathy
  guidelines (MIT, licence in `karpathy-guidelines-LICENSE.txt`): keep the two
  copies identical, and keep the attribution.
- On every change bump `version` in `.claude-plugin/plugin.json` and in
  `.claude-plugin/marketplace.json`.
