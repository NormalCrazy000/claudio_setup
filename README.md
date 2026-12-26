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
| [`anvil/`](anvil/) | Plugin `anvil`: Claude Code skills to plan a request (`plan`), build each point with TDD on a branch and a clean-context review (`forge`), write the merge request title and description (`merge-request`), report vulnerable dependencies with the versions to install (`audit`), and check that vulnerability scans and tests run in CI and locally and look for bugs in the code (`security`), plus a simpler Microsoft 365 Copilot Chat agent (instructions only, not in the plugin). Setup in its README | in use |
| [`bulwark/`](bulwark/) | Shared standard libraries projects import (Gradle plugin, Maven parent POM, Dart/Flutter analysis options, uv package), with their release to GitHub Packages or git tags and the GitHub Actions projects call; for now a skeleton that changes nothing. Setup in its README | in progress |

## Adding a new experiment

1. Create a new top-level folder with a short kebab-case name.
2. Put everything it needs inside it (manifests, skills, `CLAUDE.md`, its own README if
   useful): never reference files of another folder.
3. Add a row to the table above.

## Using a plugin from here

Each plugin folder is its own marketplace. To install one from a local clone:

```
/plugin marketplace add ./anvil
/plugin install anvil@anvil
```

## License

[MIT](LICENSE). Files copied from other projects keep their own licence, stated next
to them (e.g. `anvil/karpathy-guidelines-LICENSE.txt`).
