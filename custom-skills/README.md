# custom-skills

Custom skills for specific tasks. This folder is a Claude Code **marketplace** with
**one plugin per skill**, so each skill can be installed, updated or disabled on its own.

## Plugins

| Plugin | What it does |
|---|---|
| [`remote-feature`](remote-feature/skills/remote-feature/SKILL.md) | Exports every open GitHub/GitLab issue of the project to `remote-feature/`, one Markdown file each: title and text verbatim, linked MRs/PRs, labels, comments, history. Instructions only, no script. Needs `gh`, or `glab`/`GITLAB_TOKEN` |
| [`feature`](feature/skills/feature/SKILL.md) | Builds a feature together, one question at a time: architecture questions, then detail questions, a step list in `feature/<name>.md` to approve, TDD on branch `feature/<name>` with one commit per step, the project's formatter/lint/static checks plus a review by a clean-context agent against the feature file (fixes become new approved steps), and a merge request text to paste |

## Adding a skill

1. Create `<skill-name>/skills/<skill-name>/SKILL.md` (kebab-case name), with `name`
   and `description` in the frontmatter. Put any extra files it needs next to it and
   link them from `SKILL.md` with relative paths.
2. Create `<skill-name>/.claude-plugin/plugin.json` with `name`, `description` and
   `version` `0.1.0`.
3. Add the plugin to `plugins` in `.claude-plugin/marketplace.json`
   (`"source": "./<skill-name>"`) and a row to the table above.

When changing a skill, bump `version` in its `plugin.json` and in its
`marketplace.json` entry.

## Install from a local clone

```
/plugin marketplace add ./custom-skills
/plugin install remote-feature@custom-skills
```

Disable one without touching the others with `/plugin`, or in settings:
`"enabledPlugins": { "remote-feature@custom-skills": false }`.
