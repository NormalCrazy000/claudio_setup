# <Project> architecture

Living document. Change it through a PR, and add an ADR in `docs/adr/` for every
significant decision.

## 1. Context and goal
<What the system does, for whom, in which form.>

## 2. Main use cases
<Names only, one line each. They become features in feature-workflow.>

## 3. Quality attributes (ranked)
| # | Attribute | Target (measurable) |
|---|---|---|

## 4. Constraints and non-goals
- Repository visibility: <public / private / private, public later> (ADR <NNNN>)

## 5. Technology stack
| Area | Choice | Version | ADR |
|---|---|---|---|

## 6. Architecture
### Style
<e.g. modular monolith, ports and adapters>

### System context and containers
```mermaid
flowchart LR
  user([User]) --> app[App]
```

### Modules and dependency rules
| Module | Responsibility | May depend on |
|---|---|---|

Enforced by: <ArchUnit / Konsist / import-linter / dependency-cruiser / depguard test name>

### Directory layout
```
<tree>
```

## 7. Cross-cutting conventions
- Configuration and secrets:
- Error handling:
- Logging and observability:
- API style and versioning:
- Persistence and migrations:
- Versioning and releases: <scheme, how a release is cut, where it's published, ADR>

## 8. Testing strategy
| Level | Scope | Framework | Location | Runs in |
|---|---|---|---|---|

Coverage target for new code: <x% or "not measured", with the reason>

## 9. Quality and security gates
| Gate | Tool | Class (native: local + CI / CI only) | Command | Pre-commit | CI | Blocks merge |
|---|---|---|---|---|---|---|

## 10. Deferred decisions and known gaps
