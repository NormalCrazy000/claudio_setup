# custom-skills

Custom skills for specific tasks, packaged as the Claude Code plugin `custom-skills`.

## Skills

| Skill | What it does |
|---|---|
| [`remote-feature`](skills/remote-feature/SKILL.md) | Exports every open GitHub/GitLab issue of the project to `remote-feature/`, one Markdown file each: title and text verbatim, linked MRs/PRs, labels, comments, history. Instructions only, no script. Needs `gh`, or `glab`/`GITLAB_TOKEN` |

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
