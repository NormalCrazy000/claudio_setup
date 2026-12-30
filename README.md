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
| [`anvil/`](anvil/) | Plugin `anvil`: Claude Code skills to plan a request (`plan`), build a whole plan on one branch with one commit per point (`forge-plan`), build each point with TDD and a clean-context review (`forge`), write the merge request title and description (`merge-request`), and check that vulnerability scans and tests run in CI and locally and look for bugs in the code (`security`), plus a simpler Microsoft 365 Copilot Chat agent (instructions only, not in the plugin). Setup in its README | in use |
| [`bulwark/`](bulwark/) | Shared standard libraries projects import (Gradle plugin, Maven parent POM, Dart/Flutter analysis options, uv package), with their release to GitHub Packages or git tags and the GitHub Actions projects call; for now a skeleton that changes nothing. Setup in its README | in progress |

## Adding a new experiment

1. Create a new top-level folder with a short kebab-case name.
2. Put everything it needs inside it (manifests, skills, `CLAUDE.md`, its own README if
   useful): never reference files of another folder.
3. Add a row to the table above.

## Using a plugin from here

Each plugin folder is its own marketplace. From the repository root, install Anvil
for Codex with:

```sh
codex plugin marketplace add ./anvil
codex plugin add anvil@anvil
```

Codex and Claude Code both load the five skills from `anvil/skills/`.

For Claude Code, run:

```
/plugin marketplace add ./anvil
/plugin install anvil@anvil
```

## Vulnerability checks

[OSV-Scanner](https://google.github.io/osv-scanner/) and [Trivy](https://trivy.dev) look for known vulnerabilities in the dependencies. They only report: whether to update is your decision.

- **On every push and every day**, on GitHub: the check turns red for any vulnerability.
- **By hand**: `scripts/vuln_scan.sh`.

New versions wait: Dependabot proposes them only when they are at least 7 days old. Its security updates do not wait, if they are enabled in the repository settings.

uv waits 7 days too. To take one urgent fix sooner, add `exclude-newer-package = { NAME = "0 days" }` under `[tool.uv]` in `pyproject.toml`, run `uv lock --upgrade-package NAME`, and remove the line (then `uv lock` again) once the version is 7 days old.

To accept a vulnerability, list it in `osv-scanner.toml` and in `.trivyignore.yaml`, with the reason and an expiry date.

## License

[MIT](LICENSE). Files copied from other projects keep their own licence, stated next
to them (e.g. `anvil/karpathy-guidelines-LICENSE.txt`).
