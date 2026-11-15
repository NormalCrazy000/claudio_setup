# claudio_setup

Personal collection of agent skills (Claude Code, pi, and any agent supporting the [Agent Skills](https://agentskills.io/specification) `SKILL.md` format), plus a reusable `CLAUDE.template.md`.

## Skills

| Skill | What it does |
|---|---|
| [planning-tasks](skills/planning-tasks/SKILL.md) | Requirement → questions on how to do it → approved `ROADMAP-*.md` |
| [developing-test-first](skills/developing-test-first/SKILL.md) | Tests first (failing) → code → tests pass → lint/type check/analyzers pass |
| [issue-branches](skills/issue-branches/SKILL.md) | One branch per open GitHub/GitLab issue with its content in `ISSUE-N.md` |
| [creating-merge-requests](skills/creating-merge-requests/SKILL.md) | PR/MR created directly via gh/glab, or title + description text to paste |
| [filing-todo-issues](skills/filing-todo-issues/SKILL.md) | Instead of a TODO in the code, opens an issue with problem, location and context |

### Typical flow

```
issue-branches ──► ISSUE-N.md ──► planning-tasks ──► ROADMAP-N.md
                                                         │
                         filing-todo-issues ◄── developing-test-first (per step)
                     (out-of-scope work, no TODOs)       │
                                                         ▼
                                              creating-merge-requests
```

A requirement can also start directly from `planning-tasks` without an issue.

## How skills are activated

- **Automatically**: the agent sees only each skill's `name` + `description` and loads the full `SKILL.md` when a request matches the description.
- **Manually**: `/skill-name` in Claude Code (e.g. `/planning-tasks`), `/skill:skill-name` in pi.
- **Always-on reinforcement** (optional): add a line to a project's `CLAUDE.md`, e.g. *"For any code change, follow the `developing-test-first` skill."*

## Installation

Skills are used from where the agent looks for them; symlink each skill folder so edits in this repo apply immediately:

```bash
REPO=~/Desktop/DATA/Projects/claudio_setup
# Claude Code (personal skills). Claude Code only scans one level deep.
mkdir -p ~/.claude/skills
for s in "$REPO"/skills/*/; do ln -sfn "$s" ~/.claude/skills/"$(basename "$s")"; done
# pi
mkdir -p ~/.pi/agent/skills
for s in "$REPO"/skills/*/; do ln -sfn "$s" ~/.pi/agent/skills/"$(basename "$s")"; done
```

For a single project instead, link into `<project>/.claude/skills/` (Claude Code) or `<project>/.pi/skills/` (pi).

## Adding or editing a skill

1. Copy [templates/SKILL.template.md](templates/SKILL.template.md) to `skills/<name>/SKILL.md` (folder name = `name`).
2. Follow the conventions:
   - `name`: gerund form, lowercase-hyphenated (`reviewing-code`).
   - `description` (≤ 1024 chars): third person, **what it does + when to use it**, with the words a user would type. This is what triggers the skill.
   - Body in English, short (aim < 150 lines, max 500), only what the model doesn't already know. Rules stated as hard rules where the workflow must not be skipped.
   - Long checklists/templates go in `references/` or `assets/`, linked directly from `SKILL.md` (one level deep).
   - Language-agnostic skills refer to "the project's test/lint command" instead of hard-coding tools.
3. Add the skill to the table above.
4. Run the validator:

```bash
python3 scripts/validate.py            # all skills
python3 scripts/validate.py skills/x   # one skill
```
