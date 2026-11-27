# docs/ structure

The project documentation lives in the repo as Markdown with Mermaid diagrams. It's
reviewed in the same MR as the code and checked in CI. `project-setup` creates it, and
`feature-workflow` keeps it up to date after every feature.

```
docs/
  README.md               index: who should read what, where to start
  overview.md             what the system is, glossary, feature map
  architecture.md         modules, rules, diagrams, conventions (architecture template)
  dependencies.md         every external library, tool, plugin, hook, action, image, script (dependencies template)
  adr/
    NNNN-<slug>.md        one decision per file (ADR template)
  features/
    <slug>.md             one page per feature: user part + developer part
  api/
    openapi.yaml          HTTP contract (if any), generated from the code or kept in sync
    asyncapi.yaml         events/messages contract (if any)
    README.md             auth, versioning, error format, how to call it
  operations/
    configuration.md      every config key and env var: meaning, default, required, secret?
    runbook.md            start, stop, deploy, rollback, backup/restore, health and metrics
    troubleshooting.md    symptom → cause → fix
```

Drop the folders that don't apply (for example `api/` for a CLI tool), and say so in `docs/README.md`.

## What goes where

| File | Audience | Content |
|---|---|---|
| `README.md` | everyone | One line per document, plus reading paths: "new user → overview, features", "new developer → overview, architecture, ADRs", "on call → operations". Links to `../TODO.md` for what's planned. |
| `overview.md` | everyone | Purpose, users, a system context diagram, the **feature map** (feature → page → main modules), the glossary of domain terms |
| `architecture.md` | developers | See the architecture template |
| `dependencies.md` | developers + security | See the dependencies template: what is downloaded from outside, why, licence, where it's declared, when it was approved, the last security check |
| `features/<slug>.md` | users + developers | Written by `feature-workflow` |
| `api/` | integrators | The contract, with examples of requests and responses |
| `operations/` | operators | How to run it in production and how to fix it when it breaks |

## Rules

- Relative links between docs and into the code (`../../src/...`), so they're checked
  by the link checker and survive forks and mirrors.
- Diagrams are Mermaid code blocks, not images, so they can be diffed and reviewed.
  Images only for screenshots.
- One fact in one place. Link instead of copying: the commands live in `AGENTS.md`, the
  decisions in ADRs, the config keys in `operations/configuration.md`.
- Describe the current state. History belongs to git and to the ADRs.
