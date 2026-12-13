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
| [`feature-flow/`](feature-flow/) | Plugin `feature-flow`: one skill to design and build a feature together (architecture and detail questions, approved feature file, TDD on a branch in one go, static, security, CI pipeline and dependency checks (project, local dev and CI) and clean-context review, docs in `docs/` that grow into a project guide, MR text), as a Claude Code skill (`feature-agent`), plus a simpler Microsoft 365 Copilot Chat agent (instructions only, not in the plugin); and `security-audit`, a security audit of the whole repository, CI pipeline and dev and CI dependencies included, with a local report by severity and a list of fixes. Setup in its README | in use |

## Adding a new experiment

1. Create a new top-level folder with a short kebab-case name.
2. Put everything it needs inside it (manifests, skills, `CLAUDE.md`, its own README if
   useful): never reference files of another folder.
3. Add a row to the table above.

## Using a plugin from here

Each plugin folder is its own marketplace. To install one from a local clone:

```
/plugin marketplace add ./feature-flow
/plugin install feature-flow@feature-flow
```

## License

[MIT](LICENSE). Files copied from other projects keep their own licence, stated next
to them (e.g. `feature-flow/karpathy-guidelines-LICENSE.txt`).
