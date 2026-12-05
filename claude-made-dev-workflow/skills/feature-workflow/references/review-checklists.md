# Review checklists

The checks done by reading the diff, on top of what the tools report: Phase 4 uses the
static-analysis and test-strength lists, Phase 5 the security list.

`feature-lite` carries the same three lists inline (it must stay a single file). When
you change one here, change it there in the same commit.

## Contents
- Static analysis by reading
- Test strength
- Security review by reading
- How to report a finding

## Static analysis by reading

- **Correctness**: off-by-one and boundary errors, null/undefined/`None` dereferences,
  unchecked casts, integer overflow, floating point used for money, wrong equality
  (`==` vs `equals`, reference vs value), mutated arguments or shared collections,
  time zones and locale in dates and string handling.
- **Error handling**: swallowed or over-broad exceptions, lost causes, errors that leave
  state half-updated, missing rollback, retries without limit or without idempotency.
- **Resources**: streams, connections, files, locks not closed on every path,
  missing timeouts, unbounded collections, caches or queues.
- **Concurrency** where relevant: shared mutable state, races, check-then-act, blocking
  calls on async or UI threads, deadlock-prone lock ordering.
- **Performance**: N+1 queries, work repeated inside loops, unbounded memory.
- **Design**: fits the existing patterns and layering, no needless abstraction.
- **Operability**: logging (useful, structured, no personal data), metrics, config,
  backward compatibility.
- **Dead and leftover code**: unused variables, parameters, imports and branches,
  commented-out code, debug prints, `TODO`s.
- **Complexity**: functions longer than about 30–40 lines or with deep nesting, many
  parameters, duplicated logic: propose the split.
- **Readability and style**: names, comments that explain why, formatting consistent
  with the project's code, as a formatter and a style linter would enforce.
- **Language pitfalls**: the known traps of the language and version in use (for
  example `Optional.get()` without check in Java, mutable default arguments in Python,
  floating promises in TypeScript, `defer` in loops in Go).

## Test strength

- Every acceptance criterion maps to at least one test (give the table).
- For each important test, ask "would it fail if I broke the code in the obvious way?"
  (inverted condition, off-by-one, missing branch): a mental mutation test. A test
  that would still pass is too weak: strengthen it.
- Edge cases from the spec covered, error paths covered, no test that depends on time,
  order or the environment without control.

## Security review by reading

On the change, the checks a SAST tool and a security reviewer would do:

- input validation at every trust boundary (type, length, range, format, allow-list)
- injection: SQL/JPQL/HQL, command, LDAP, XPath, path traversal, template, log injection,
  HTML/JS (XSS) in anything rendered
- unsafe deserialization and XML parsing (XXE)
- authentication and authorisation on new endpoints, handlers or actions, including
  access to other users' data (IDOR)
- secrets, keys, tokens or passwords in code, config or tests
- personal data or credentials in logs, error messages leaking internals or stack traces
- crypto and TLS: weak algorithms, home-made crypto, disabled certificate checks,
  predictable randomness for security uses
- SSRF and open redirects on outbound calls and URLs built from input
- resource exhaustion: unbounded input, missing timeouts, regexes vulnerable to ReDoS
- file uploads and downloads: type, size, storage path

## How to report a finding

Each finding gets: its **severity** (critical / high / medium / low), whether it's
**certain** (you can point at the line and the input that breaks it) or **to verify**
(it depends on code or runtime behaviour not in the diff), the file and line, a concrete
attack or failing input, and the fix.
