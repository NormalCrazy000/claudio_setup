# custom-skills

Custom skills for specific tasks, packaged as the Claude Code plugin `custom-skills`.

## Skills

| Skill | What it does |
|---|---|
| _(none yet)_ | |

## Adding a skill

1. Create `skills/<skill-name>/SKILL.md` (kebab-case name, one level deep: nested
   folders are not discovered), with `name` and `description` in the frontmatter.
2. Put any extra files it needs next to it (`references/`, `assets/`, scripts) and link
   them from `SKILL.md` with relative paths.
3. Add a row to the table above and bump `version` in both
   `.claude-plugin/plugin.json` and `.claude-plugin/marketplace.json`.

## Install from a local clone

```
/plugin marketplace add ./custom-skills
/plugin install custom-skills@custom-skills
```
