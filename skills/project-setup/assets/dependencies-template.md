# External dependencies

Everything this project downloads from outside the repo, in one list: libraries, dev
tools, build plugins, pre-commit hooks, CI actions, Docker images, standalone binaries
and downloaded scripts. Every entry was approved by the user with its library card
(see the *Approved* column).

A row is added or removed in the same commit as the dependency. Versions are **not**
listed: the exact pinned version, SHA, digest or checksum is in the file linked in
*Declared in* (manifest, lockfile, CI file, Dockerfile, download script), so this list
never goes stale when a version is bumped. Transitive dependencies are not listed: they
are covered by the lockfile and the scans.

Allowed licences: <SPDX ids, e.g. MIT, Apache-2.0, BSD-3-Clause>, enforced by
[<licence tool config>](../<path>). Anything else needs an explicit yes, noted in its row.

Last manual security check: <YYYY-MM-DD>, <tools used>, <result: clean / N findings, see …>
(a feature's Phase 5, or a check by hand). The automatic weekly check is not recorded
here: see the runs of the security workflow (<link to the workflow's runs page>).

## Runtime libraries

Shipped with the product.

| Name | Purpose | Licence | Declared in | Approved |
|---|---|---|---|---|
| <name> | <the job it does here> | <SPDX> | [<manifest>](../<path>) | <YYYY-MM-DD>, [ADR-NNNN](adr/NNNN-<slug>.md) |

## Development libraries and tools

Used only to build, test, lint, analyse or document: never shipped, still able to run
code on developers' machines and in CI.

| Name | Purpose | Runs | Licence | Declared in | Approved |
|---|---|---|---|---|---|

*Runs*: `local + CI` (native, through the build tool or package manager), `CI only`
(needs a separate install, kept off developers' machines) or `CI + local (user's
choice)` (a CI-only tool the user asked to run locally too, installed project-local).

## Build plugins

| Name | Purpose | Licence | Declared in | Approved |
|---|---|---|---|---|

## Pre-commit hooks

| Name | Purpose | Licence | Declared in | Approved |
|---|---|---|---|---|

## CI actions

Pinned to a full commit SHA in the workflow, with the version tag in a comment.

| Name | Purpose | Licence | Declared in | Approved |
|---|---|---|---|---|

## Docker images

Pinned to a tag **and** a digest where they're used.

| Image | Purpose | Used in | Approved |
|---|---|---|---|

## Standalone binaries and downloaded scripts

Anything fetched by URL (install scripts, release binaries), verified against a checksum
in the script that downloads it.

| Name | Source | Purpose | Used in | Approved |
|---|---|---|---|---|

Drop the sections that are empty, and say so in one line.
