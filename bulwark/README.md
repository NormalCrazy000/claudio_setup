# bulwark

A shared standard for projects, as libraries they import: formatter and security rules are
set once here instead of by hand in each project. For now the libraries are a skeleton and
change nothing; importing them already works, so future rules reach every project with a
version bump.

| Stack | Library | How a project imports it |
|---|---|---|
| Gradle | plugin `io.github.normalcrazy000.bulwark` | GitHub Packages |
| Maven | parent POM `io.github.normalcrazy000:bulwark-parent` | GitHub Packages |
| Flutter, Dart | package `bulwark` (analysis options) | git |
| uv | package `bulwark` | git |

All stacks share one version: `0.1.0`, released as the git tag `bulwark-v0.1.0`.

## Credentials for GitHub Packages (Gradle and Maven)

GitHub Packages asks for a token even for public packages. Gradle and Maven read it from two
environment variables:

- `GITHUB_ACTOR`: your GitHub user name;
- `GITHUB_TOKEN`: a personal access token (classic) with only the `read:packages` scope
  (Settings → Developer settings → Personal access tokens → Tokens (classic)).

In CI, save the token as a repository secret (below, `BULWARK_PACKAGES_TOKEN`) and pass it to
the bulwark action: GitHub documents the job's own `GITHUB_TOKEN` only for packages of its own
repository.

Flutter and uv need no credentials: the repository is public.

## Gradle

Requires Gradle 9 and a JDK 17 or newer.

```kotlin
// settings.gradle.kts
pluginManagement {
    repositories {
        maven {
            url = uri("https://maven.pkg.github.com/NormalCrazy000/claudio_setup")
            credentials {
                username = providers.environmentVariable("GITHUB_ACTOR").orNull
                password = providers.environmentVariable("GITHUB_TOKEN").orNull
            }
        }
        gradlePluginPortal()
    }
}
```

```kotlin
// build.gradle.kts
plugins {
    id("io.github.normalcrazy000.bulwark") version "0.1.0"
}
```

## Maven

```xml
<!-- pom.xml -->
<parent>
  <groupId>io.github.normalcrazy000</groupId>
  <artifactId>bulwark-parent</artifactId>
  <version>0.1.0</version>
  <relativePath/>
</parent>

<repositories>
  <repository>
    <id>github</id>
    <url>https://maven.pkg.github.com/NormalCrazy000/claudio_setup</url>
  </repository>
</repositories>
```

```xml
<!-- ~/.m2/settings.xml: the server id matches the repository id above -->
<settings>
  <servers>
    <server>
      <id>github</id>
      <username>${env.GITHUB_ACTOR}</username>
      <password>${env.GITHUB_TOKEN}</password>
    </server>
  </servers>
</settings>
```

The parent sets `maven.compiler.release` to 17 and the source encoding to UTF-8; a project can
override both in its `<properties>`. A project has only one parent: a Spring Boot project
imports `spring-boot-dependencies` as a BOM in `<dependencyManagement>` instead of using
`spring-boot-starter-parent`.

## Flutter and Dart

```yaml
# pubspec.yaml
dev_dependencies:
  bulwark:
    git:
      url: https://github.com/NormalCrazy000/claudio_setup.git
      path: bulwark/flutter
      ref: bulwark-v0.1.0
```

```yaml
# analysis_options.yaml
include: package:bulwark/analysis_options.yaml
```

## uv

```
uv add --dev "bulwark @ git+https://github.com/NormalCrazy000/claudio_setup@bulwark-v0.1.0#subdirectory=bulwark/uv"
```

Requires Python 3.10 or newer.

## CI: GitHub Actions for projects

One composite action per stack, in `ci/github/<stack>/`, pinned to the release tag. Each one
sets up the toolchain and runs the stack's checks:

| Action | Runs |
|---|---|
| `gradle` | `./gradlew check` on a JDK (input `java-version`, default 21) |
| `maven` | `./mvnw --batch-mode verify` on a JDK (input `java-version`, default 21) |
| `flutter` | `flutter analyze`, `flutter test` on stable Flutter |
| `uv` | `uv sync --locked`, `uv run --locked pytest` (the project needs a `uv.lock` and pytest) |

The actions run at the root of the project's repository; Gradle and Maven projects need their
wrapper (`gradlew`, `mvnw`) committed there.

Gradle and Maven projects pass the token for GitHub Packages with the input `token`. Copy into
`.github/workflows/check.yml`, keeping the line of your stack:

```yaml
name: check

on:
  push:
  pull_request:

permissions:
  contents: read

jobs:
  check:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@3d3c42e5aac5ba805825da76410c181273ba90b1 # v7.0.1
        with:
          persist-credentials: false
      - uses: NormalCrazy000/claudio_setup/bulwark/ci/github/gradle@bulwark-v0.1.0
        with:
          token: ${{ secrets.BULWARK_PACKAGES_TOKEN }}
      # - uses: NormalCrazy000/claudio_setup/bulwark/ci/github/maven@bulwark-v0.1.0
      #   with:
      #     token: ${{ secrets.BULWARK_PACKAGES_TOKEN }}
      # - uses: NormalCrazy000/claudio_setup/bulwark/ci/github/flutter@bulwark-v0.1.0
      # - uses: NormalCrazy000/claudio_setup/bulwark/ci/github/uv@bulwark-v0.1.0
```

Secrets are not passed to workflows run by pull requests from forks, nor to Dependabot pull
requests unless the token is also saved as a Dependabot secret: there the Gradle and Maven
checks cannot download bulwark.

## Developing bulwark

Requirements: Linux (the scripts use GNU sed and coreutils), a JDK 17 or newer, Flutter, uv
and git. Gradle and Maven come with their wrappers.

```
bulwark/tools/test.sh
```

installs the Gradle plugin and the Maven parent in Maven Local, builds every `example/` project
against the local libraries and tests the release scripts.

### Release

```
bulwark/tools/release.sh 0.2.0
git push origin bulwark-v0.2.0
```

`release.sh` sets the version in every stack (and in the examples), commits only those files
and creates the tag `bulwark-v0.2.0`. It stops, changing nothing, if the tag exists or those
files are not committed or have uncommitted changes. If the files already hold the version, as for the first release
(`release.sh 0.1.0`), it only creates the tag. The pushed tag starts `.github/workflows/bulwark-release.yml`,
which runs `ci/github/release`: it checks that every file holds the tag's version
(`tools/check-version.sh`), runs `tools/test.sh`, then publishes the Gradle plugin and the Maven
parent to GitHub Packages. Nothing is published if a check or a test fails. If the Gradle plugin
is published and the Maven deploy then fails, re-running the job fails too, because GitHub
Packages refuses a version it already has: delete that version of the Gradle package in GitHub
Packages and re-run, or release a new patch version. Flutter and uv need no publishing:
projects read them from the tag.
