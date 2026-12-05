# <Feature name>

> <One sentence: what the user can do now.> · Source: [#<n> / PROJ-<n>](<url>), the `TODO.md` item, or "described by hand" · Since: <version or date>

## For users

### What it does
<2–5 lines in the user's language, no internals.>

### How it works
<The main flow(s) step by step: what the user does, what the system answers.>

```mermaid
sequenceDiagram
  actor User
  participant App
  User->>App: <action>
  App-->>User: <result>
```

### Rules and limits
- <business rule, validation, limit, permission>

### Examples
<Concrete input → output, screenshots, or CLI/API calls.>

### Errors
| Situation | What the user sees | What to do |
|---|---|---|

## For developers

### How it's built
<Modules and components involved, the path of a request through them, the data model
changes. Link to the architecture doc instead of repeating it.>

```mermaid
flowchart LR
  in[Adapter in] --> uc[Use case] --> port[Port] --> out[Adapter out]
```

### Code map
| Concern | Where |
|---|---|
| Entry point | [`path/to/Controller`](../../path/to/Controller) |
| Domain logic | [`path/to/UseCase`](../../path/to/UseCase) |
| Persistence | [`path/to/Repository`](../../path/to/Repository) |

### API / events
<The endpoints or events added or changed, linking to `docs/api/`.>

### Configuration and operations
<New config keys and env vars, feature flags, metrics, logs, linking to `docs/operations/`.>

### Extension points and known limitations

### Acceptance criteria → tests
| AC | Behaviour | Test(s) |
|---|---|---|

## Decisions
<Links to the ADRs, if any.>
