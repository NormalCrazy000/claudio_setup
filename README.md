# claudio_setup

My playground for Claude Code (and other coding agents) setups: skills, plugins,
workflows and experiments.

Each top-level folder is a **self-contained project**, as if it were its own repo: it
has its own manifests, its own `CLAUDE.md` and its own versioning. Nothing is shared
between folders, so one can be copied out, moved to its own repo or deleted without
touching the others.

## Projects

| Folder | What it is | Status |
|---|---|---|
| [`claude-made-dev-workflow/`](claude-made-dev-workflow/) | Built from scratch with Claude Code. Plugin `dev-workflow` with a complete, disciplined dev workflow: `project-setup` (architecture, stack, lint/static/security toolchain, walking skeleton), `feature-workflow` (spec, plan, TDD, checks, merge request) and `feature-lite` (single-task spec, TDD and reviews done by reading, for chats with no tooling) | in use |

## Adding a new experiment

1. Create a new top-level folder with a short kebab-case name.
2. Put everything it needs inside it (manifests, skills, `CLAUDE.md`, its own README if
   useful): never reference files of another folder.
3. Add a row to the table above.

## Using a plugin from here

Each plugin folder is its own marketplace. To install one from a local clone:

```
/plugin marketplace add ./claude-made-dev-workflow
/plugin install dev-workflow@claudio-setup
```
