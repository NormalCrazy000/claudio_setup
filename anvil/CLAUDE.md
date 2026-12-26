# anvil

One flow in two versions, plus skills used around it:

- `skills/forge/SKILL.md`: Claude Code skill (runs commands, writes files,
  uses a subagent for the review).
- `skills/plan/SKILL.md`: Claude Code skill that asks the design questions and
  writes a plan file whose points the user copies, one at a time, into forge. It
  has no Copilot version, and the rules below about the two versions don't apply
  to it.
- `skills/merge-request/SKILL.md`: Claude Code skill that reads the changes
  not yet committed and writes a merge request title and description. No Copilot version,
  like plan.
- `skills/audit/SKILL.md`: Claude Code skill that checks the dependencies for known
  vulnerabilities and reports the versions to install, with their release dates. It
  changes no project file. No Copilot version, like plan.
- `skills/security/SKILL.md`: Claude Code skill that checks whether vulnerability checks
  and tests run in CI and locally, proposes Trivy and OSV-Scanner where they are missing,
  and looks for bugs in the code. It changes files only after approval. No Copilot
  version, like plan.
- `copilot/INSTRUCTIONS.md`: Microsoft 365 Copilot Chat agent, not a skill and not
  part of the plugin (the user runs commands and git). It goes in the
  agent's Instructions, so keep it under 8000 characters. It is simpler on purpose,
  for weaker models: three phases (architecture questions, detail
  questions, implement), no feature file, review or merge request summary.
- `evals/scenarios.md`: fixed scenarios to run by hand on a throwaway repository,
  to check that a change didn't make a skill worse.

Rules:

- The two versions are different on purpose: a change goes only into the one the
  request names, unless the user asks for both.
- Both versions include the same "Coding rules", a short adaptation of the Karpathy
  guidelines (MIT, licence in `karpathy-guidelines-LICENSE.txt`): keep the two
  copies identical, and keep the attribution.
- After changing a skill, run its scenarios in `evals/scenarios.md`, or say they
  were not run; when a skill's behaviour changes on purpose, update its scenarios.
- On every change bump `version` in `.claude-plugin/plugin.json` and in
  `.claude-plugin/marketplace.json`.
