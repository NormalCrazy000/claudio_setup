---
name: audit
description: >-
  Use when the user wants to check a project's dependencies for known vulnerabilities, with a report of what to update, to which version and since when that version has been out (e.g. "verifica le vulnerabilità", "controlla le CVE", "report delle vulnerabilità", "audit the dependencies").
---

# audit

Find the known vulnerabilities in the project's dependencies and report how to fix
each one, with the release date of every version you recommend. Only report: change no
project file, and install nothing but the scanner the user approves in phase 1.

Take versions, vulnerabilities and dates only from the sources below, never from
memory. If a source doesn't answer, say what was not checked: never report it as clean.

## 1. Scanner

Prefer a scanner to checking by hand: it reads the dependency tree reliably and the
result can be repeated. For each package manager in the repository, take the first that
applies:

1. a scanner the project already configures (e.g. OWASP dependency-check in the
   `pom.xml` or `build.gradle`), run as configured;
2. one already available: `npm audit --json`, or `osv-scanner` if installed;
3. one that can be added. Propose it, saying what it installs or downloads and where,
   and wait for approval:
   - `osv-scanner` (`osv-scanner scan source -r . --format json`): the default, a single
     program that reads the lockfiles of most package managers and `pom.xml`;
   - Maven, if the user prefers a plugin: `mvn
     org.owasp:dependency-check-maven:<version>:check` runs without touching the
     `pom.xml`. Warn that the first run downloads the whole NVD database, extremely
     slowly without an NVD API key, and that it matches by similar names, so it gives
     false positives.
4. by hand, with phases 2 and 3, if the user says no or the scanner doesn't work. Say
   in the report that it was done by hand.

Put all the proposals in one question. Never add a scanner to the project's files: if
it would be useful to keep there, say so at the end of the report.

A scanner may send package names out. With packages from private registries, run
`osv-scanner` with `--offline-vulnerabilities --download-offline-databases`, and ask
before running any other that sends them to a public service.

A scanner replaces only the search. Check its findings against the advisory and drop
the false positives, saying which; get from phases 2 and 3 only what it doesn't give.
**Always do phase 4 yourself**: the "fixed in" version of a scanner may be hit by other
vulnerabilities, and has no release date.

## 2. Dependencies

List every dependency with its exact resolved version, direct and transitive, for each
package manager in the repository: from the lockfile when there is one, otherwise from
the resolved tree (`mvn dependency:tree`, `gradle dependencies`). With neither, check
the versions declared in the manifest and say that transitive ones are not covered.
Note which are direct, which are used only for development or tests, and what brings in
each transitive one.

Leave out the packages from private registries and the project's own modules: their
names must not be sent to public services. List them as not checked.

## 3. Vulnerabilities

Query OSV: `POST https://api.osv.dev/v1/querybatch` (up to 1000 packages per call;
follow `next_page_token`), then `GET https://api.osv.dev/v1/vulns/<id>` for the
details. Ecosystem names are case sensitive: `npm`, `PyPI`, `Maven`
(`group:artifact`), `Pub`, `Go`, `crates.io`, `NuGet`, `RubyGems`, `Packagist`.
Skip withdrawn entries and count the ids that are aliases of each other once.

Mark the CVEs in CISA's list of those exploited in real attacks:
`https://www.cisa.gov/sites/default/files/feeds/known_exploited_vulnerabilities.json`.

An id starting with `MAL-` means the package itself is malicious: put it first, and
say to remove it and to change the secrets of the machines that installed it.

## 4. Version to install

For each vulnerable package choose the lowest stable version, not yanked or deprecated,
that fixes all its vulnerabilities, preferring the same major. Then:

- **Query OSV again for that exact version.** The version that fixes one vulnerability
  is often hit by a later one: if so, move up and repeat until one is clean. If none
  is, say so and give the least bad one, with what stays open and any workaround in the
  advisory.
- **Get its release date**, from the registry:
  - npm: `https://registry.npmjs.org/<name>`, field `time`
  - PyPI: `https://pypi.org/pypi/<name>/<version>/json`, `upload_time_iso_8601`
  - Pub: `https://pub.dev/api/packages/<name>`, `published`
  - Maven, and any other with no date in its registry:
    `https://api.deps.dev/v3/systems/<system>/packages/<name>/versions/<version>`,
    `publishedAt` (URL-encode the name, `:` is `%3A`)
- **Judge its age.** A version out for less than 7 days may be compromised or broken
  without anyone having noticed yet: mark it "too recent", and give the date it turns 7
  days old and an older clean version if there is one. If the vulnerability is being
  exploited, say that waiting is a risk too and let the user decide.

For a transitive dependency, say which direct one to update so that it brings in the
fixed version; if none does, how to force it (npm `overrides`, Maven
`dependencyManagement`, Gradle `constraints`, uv `constraint-dependencies`, Pub
`dependency_overrides`).

## 5. Report

Write it in chat, in the user's language. Don't save it in the repository, where
attackers could read which problems are still open; if the user wants a file, put it
where they say and warn them not to commit it.

1. **Summary**: scanner used, or by hand; packages checked, vulnerable ones by severity, what to do first.
2. **Table**, one row per vulnerable package, most urgent first (malicious, exploited,
   then severity; development only after the rest at equal severity):

   | Package | Installed | Severity | CVE | Install | Released | Age | Notes |
   |---|---|---|---|---|---|---|---|

   Notes: direct or brought in by what, development only, exploited, too recent, major
   change.
3. **Details** for each package: what an attacker can do, in one line; the exact
   command or manifest change to update; for a major change, what breaks, from its
   changelog; the link to each advisory.
4. **Not checked**: private packages, sources that didn't answer, transitive
   dependencies not covered.

With no vulnerabilities, give only the summary, the date and what was not checked.
