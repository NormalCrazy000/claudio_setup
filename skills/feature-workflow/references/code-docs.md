# Code documentation by language

Use the language's **official** doc-comment format and its official generator. If the
language has none, use the de facto community standard. If the project already uses a
style (for example Google-style Python docstrings), keep it.

## Contents
- Standards per language
- How to add the doc-comment lint to a project
- What every doc comment says
- Examples (Java, Kotlin, Python, TypeScript, Go)

## Standards per language

| Language | Format (official unless noted) | Generator | Enforce with |
|---|---|---|---|
| Java | Javadoc `/** … */` with `@param`, `@return`, `@throws` | `javadoc` | `javadoc -Xdoclint:all`, Checkstyle `MissingJavadocMethod` / `JavadocMethod` |
| Kotlin | KDoc `/** … */`, Markdown, `@param`, `@return`, `@throws`, `[Symbol]` links | Dokka | detekt `UndocumentedPublicClass` / `UndocumentedPublicFunction`, Dokka `reportUndocumented` |
| Scala | Scaladoc `/** … */`, `@param`, `@return`, `@throws` | `scaladoc` (`sbt doc`) | `sbt doc` with warnings as errors |
| Python | Docstrings (PEP 257). Pick one section style: Google, NumPy or reST (Sphinx) | Sphinx (autodoc), pdoc, mkdocstrings | ruff `D` rules (pydocstyle) with the chosen convention |
| TypeScript | TSDoc `/** … */`, `@param`, `@returns`, `@throws`, `@example` | TypeDoc, API Extractor | eslint-plugin-tsdoc (syntax), eslint-plugin-jsdoc (`require-jsdoc` for coverage) |
| JavaScript | JSDoc `/** … */` (de facto) with types | JSDoc, TypeDoc | eslint-plugin-jsdoc |
| Svelte | `<!-- @component … -->` at the top of the component, JSDoc/TSDoc on props and functions | svelte language tools (hover docs) | eslint-plugin-jsdoc in `<script>` |
| Go | Doc comments: plain `//` right before the declaration, starting with its name ([go.dev/doc/comment](https://go.dev/doc/comment)) | `go doc`, pkg.go.dev | revive `exported`, golangci-lint |
| Rust | `///` on items, `//!` for modules and crates, sections `# Examples`, `# Errors`, `# Panics`, `# Safety` | `cargo doc` (rustdoc) | `#![warn(missing_docs)]`, clippy `missing_errors_doc`, `missing_panics_doc` |
| C# | XML doc comments `///` with `<summary>`, `<param>`, `<returns>`, `<exception>` | DocFX | `GenerateDocumentationFile` + warning CS1591 as error |
| Swift | `///` Markdown with `- Parameters:`, `- Returns:`, `- Throws:` | DocC | SwiftLint `missing_docs` |
| PHP | PHPDoc `/** … */` (de facto, PSR-5 draft) | phpDocumentor | PHP_CodeSniffer / PHPStan rules |
| Ruby | RDoc (bundled) or YARD (de facto) | `rdoc`, `yard` | `yard stats --list-undoc`, RuboCop `Style/Documentation` |
| C / C++ | Doxygen `/** … */` or `///` (de facto) | Doxygen | Doxygen `WARN_IF_UNDOCUMENTED`, clang `-Wdocumentation` |
| SQL / migrations | A header comment per migration: what and why | n/a | review |
| Shell | A header comment per script (purpose, usage, env vars) plus one per function | n/a | review, shellcheck |

## How to add the doc-comment lint to a project

Always into the project (a pinned dev dependency, build plugin or config), never as a global
install, so every developer and CI run the same check. These are minimal starting points:
**check the tool's official docs and pin the current version** before adding them, since
plugin ids and config formats change between major versions. Then wire the command into the
project's check/lint task, run it in CI, and write it in `AGENTS.md`.

Every external plugin or tool below is installed only after the user has seen its
[library card](../../project-setup/references/library-approval.md) and said yes to it.
Built-in checks (`javadoc` doclint, rustdoc `missing_docs`, CS1591) need no approval.
A lint that the build tool can't fetch by itself (a golangci-lint binary, Doxygen, a
phpDocumentor PHAR…) runs in CI only, never installed on the user's machine; see
[where it runs](../../project-setup/references/library-approval.md#where-it-runs-local--ci-or-ci-only).

In an existing codebase with many undocumented elements, start with a baseline or with
the rule enabled for new and changed code only, rather than failing on the whole repo.

**Java, Gradle** (`build.gradle.kts`): the check is built into `javadoc`.
```kotlin
tasks.withType<Javadoc>().configureEach {
    (options as StandardJavadocDocletOptions).apply {
        addBooleanOption("Xdoclint:all", true)
        addBooleanOption("Werror", true)
    }
}
tasks.check { dependsOn(tasks.javadoc) }
```
Command: `./gradlew javadoc`. Alternative or complement: the Checkstyle plugin with `MissingJavadocMethod`, `MissingJavadocType` and `JavadocMethod`.

**Java, Maven** (`pom.xml`): `maven-javadoc-plugin` with `<doclint>all</doclint>` and
`<failOnWarnings>true</failOnWarnings>`, and an execution of the `javadoc-no-fork` goal in the `verify` phase.
Command: `mvn verify`.

**Kotlin** (`build.gradle.kts` + `config/detekt.yml`): detekt for the check, Dokka for the generated docs.
```kotlin
plugins { id("io.gitlab.arturbosch.detekt") version "<verified version>" } // detekt 1.x id; 2.x changed it
detekt { buildUponDefaultConfig = true; config.setFrom("config/detekt.yml") }
```
```yaml
comments:
  UndocumentedPublicClass: { active: true }
  UndocumentedPublicFunction: { active: true }
  UndocumentedPublicProperty: { active: true }
```
Command: `./gradlew detekt` (part of `check`).

**Python** (`uv add --dev ruff`, then `pyproject.toml`):
```toml
[tool.ruff.lint]
extend-select = ["D"]

[tool.ruff.lint.pydocstyle]
convention = "google"   # or "numpy" / "pep257", matching the project's style

[tool.ruff.lint.per-file-ignores]
"tests/**" = ["D"]
```
Command: `ruff check`.

**TypeScript / JavaScript** (`npm i -D eslint-plugin-jsdoc`, plus `eslint-plugin-tsdoc` for TSDoc syntax; `eslint.config.js`):
```js
import jsdoc from "eslint-plugin-jsdoc";
import tsdoc from "eslint-plugin-tsdoc";

export default [
  jsdoc.configs["flat/recommended-typescript"],
  {
    plugins: { tsdoc },
    rules: {
      "jsdoc/require-jsdoc": ["error", {
        publicOnly: true,
        require: { FunctionDeclaration: true, MethodDefinition: true, ClassDeclaration: true },
      }],
      "tsdoc/syntax": "error",
    },
  },
];
```
Command: `npm run lint`. Generated docs: `typedoc` as a dev dependency.

**Go** (`.golangci.yml`, golangci-lint v2 format; v1 puts settings under `linters-settings`):
```yaml
version: "2"
linters:
  enable: [revive]
  settings:
    revive:
      rules:
        - name: exported
        - name: package-comments
```
Command: `golangci-lint run`.

**Rust** (`Cargo.toml`):
```toml
[lints.rust]
missing_docs = "warn"

[lints.clippy]
missing_errors_doc = "warn"
missing_panics_doc = "warn"
```
CI: `RUSTDOCFLAGS="-D warnings" cargo doc --no-deps` and `cargo clippy -- -D warnings`.

**C#** (`.csproj` or `Directory.Build.props`):
```xml
<GenerateDocumentationFile>true</GenerateDocumentationFile>
<WarningsAsErrors>$(WarningsAsErrors);CS1591</WarningsAsErrors>
```

**Swift** (`.swiftlint.yml`): `opt_in_rules: [missing_docs]`.

**Others** (Scala, PHP, Ruby, C/C++): use the generator in the table above with warnings
as errors in CI (`sbt doc`, phpDocumentor + PHPStan, `yard stats --list-undoc`, Doxygen
`WARN_IF_UNDOCUMENTED` + `WARN_AS_ERROR`).

## What every doc comment says

1. **Summary**: one sentence, what it does from the caller's point of view, in the
   format the standard wants (Javadoc: third person, "Returns the…", ending with a period;
   Go: starts with the identifier's name; Python: imperative, "Return the…").
2. **Parameters**: meaning, units, allowed range, whether null/None/empty is accepted.
3. **Return value**: what it is, and what it is in edge cases (empty list, null, Optional).
4. **Errors**: every exception, error or panic, with the condition that causes it.
5. **Side effects and state**: I/O, DB writes, events published, mutation of arguments,
   caching, idempotency.
6. **Concurrency** where relevant: thread safety, must be called on which thread or
   dispatcher, blocking or not.
7. **Example**, when the correct usage isn't obvious from the signature.
8. **Links** to related types, the ADR or the feature page when they explain the why.

Don't restate the name ("Gets the name"), don't describe the implementation step by
step, and don't leave tags empty (`@param id`). Types and classes also get a summary of
their responsibility and invariants.

## Examples

Java (Javadoc):
```java
/**
 * Reserves stock for every line of the order, all or nothing.
 *
 * <p>Idempotent: calling it again with the same {@code orderId} returns the existing
 * reservation without reserving twice.
 *
 * @param orderId the order to reserve for, not {@code null}
 * @param lines the lines to reserve, not empty
 * @return the reservation, with an expiry 15 minutes from now
 * @throws InsufficientStockException if any line can't be fully reserved; nothing is reserved
 */
public Reservation reserve(OrderId orderId, List<OrderLine> lines) { … }
```

Kotlin (KDoc):
```kotlin
/**
 * Reserves stock for every line of the order, all or nothing.
 *
 * Idempotent on [orderId]: a second call returns the existing reservation.
 *
 * @param orderId the order to reserve for.
 * @param lines the lines to reserve; must not be empty.
 * @return the reservation, expiring 15 minutes from now.
 * @throws InsufficientStockException if any line can't be fully reserved; nothing is reserved.
 */
suspend fun reserve(orderId: OrderId, lines: List<OrderLine>): Reservation
```

Python (Google style):
```python
def reserve(order_id: OrderId, lines: list[OrderLine]) -> Reservation:
    """Reserve stock for every line of the order, all or nothing.

    Idempotent on ``order_id``: a second call returns the existing reservation.

    Args:
        order_id: The order to reserve for.
        lines: The lines to reserve. Must not be empty.

    Returns:
        The reservation, expiring 15 minutes from now.

    Raises:
        InsufficientStockError: If any line can't be fully reserved. Nothing is reserved.
    """
```

TypeScript (TSDoc):
```ts
/**
 * Reserves stock for every line of the order, all or nothing.
 *
 * @remarks Idempotent on `orderId`: a second call returns the existing reservation.
 * @param orderId - The order to reserve for.
 * @param lines - The lines to reserve; must not be empty.
 * @returns The reservation, expiring 15 minutes from now.
 * @throws {@link InsufficientStockError} If any line can't be fully reserved.
 */
export async function reserve(orderId: OrderId, lines: OrderLine[]): Promise<Reservation> { … }
```

Go:
```go
// Reserve reserves stock for every line of the order, all or nothing.
// It is idempotent on orderID: a second call returns the existing reservation.
// It returns ErrInsufficientStock if any line can't be fully reserved; in that
// case nothing is reserved.
func (s *Service) Reserve(ctx context.Context, orderID OrderID, lines []OrderLine) (Reservation, error)
```
