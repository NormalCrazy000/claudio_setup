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
| [`senior-java-copilot/`](senior-java-copilot/) | Microsoft 365 Copilot Chat agent "Senior Java" (Java/Spring backend), for chat-only use: instructions, starter prompts and 6 knowledge files taken unmodified from existing MIT skills (superpowers, mattpocock/skills, addyosmani/agent-skills, Karpathy guidelines). Setup in its README | in use |
| [`custom-skills/`](custom-skills/) | Marketplace `custom-skills` with one plugin per custom skill, each installable and disableable on its own: `remote-feature` (exports open GitHub/GitLab issues to one file each) | in use |
| [`feature-flow/`](feature-flow/) | Plugin `feature-flow`: one skill to design and build a feature together (architecture and detail questions, approved feature file, TDD on a branch in one go, static, security and dependency checks and clean-context review, docs in `docs/` that grow into a project guide, MR text), as a Claude Code skill (`feature-agent`), plus a simpler Microsoft 365 Copilot Chat agent (instructions only, not in the plugin); and `security-audit`, a security audit of the whole repository with a local report by severity and a list of fixes. Setup in its README | in use |
| [`token-statusline/`](token-statusline/) | **Claude Code only (for now).** Status line script (bash + jq), not a plugin, showing context window, tokens of the last request and of the session (new vs re-read from cache), and plan limits (5h / weekly) with reset times, at zero token cost. Setup in its README | in use |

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

## Using the status line from here

`token-statusline/` is not a plugin: it is a script that Claude Code runs as its
status line. It works only in Claude Code for now. Point `statusLine` in
`~/.claude/settings.json` at it, as its [README](token-statusline/README.md#install)
explains.

## License

[MIT](LICENSE). Files copied from other projects keep their own licence, stated next
to them (e.g. `senior-java-copilot/licenses/`).
