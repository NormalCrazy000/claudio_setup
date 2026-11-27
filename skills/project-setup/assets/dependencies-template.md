# External dependencies

Everything this project downloads from outside the repo, in one list: libraries, dev
tools, build plugins, pre-commit hooks, CI actions, Docker images, standalone binaries
and downloaded scripts. Every entry was approved by the user with its library card
(see the *Approved* column).

Keep it in sync with the manifests: a row is added, changed or removed in the same commit
as the dependency. Versions come from the lockfiles and manifests linked in *Declared in*;
if this list and a manifest disagree, the manifest is right and this list is fixed.
Transitive dependencies are not listed: they are covered by the lockfile and the scans.

Last full security check: <YYYY-MM-DD>, <tools used>, <result: clean / N findings, see …>

## Runtime libraries

Shipped with the product.

| Name | Version | Purpose | Licence | Declared in | Approved |
|---|---|---|---|---|---|
| <name> | <x.y.z> | <the job it does here> | <SPDX> | [<manifest>](../<path>) | <YYYY-MM-DD>, [ADR-NNNN](adr/NNNN-<slug>.md) |

## Development libraries and tools

Used only to build, test, lint, analyse or document: never shipped, still able to run
code on developers' machines and in CI.

| Name | Version | Purpose | Runs | Licence | Declared in | Approved |
|---|---|---|---|---|---|---|

*Runs*: `local + CI` (native, through the build tool or package manager), `CI only`
(needs a separate install, kept off developers' machines) or `CI + local (user's
choice)` (a CI-only tool the user asked to run locally too, installed project-local).

## Build plugins

| Name | Version | Purpose | Licence | Declared in | Approved |
|---|---|---|---|---|---|

## Pre-commit hooks

| Name | Revision | Purpose | Licence | Declared in | Approved |
|---|---|---|---|---|---|

## CI actions

Pinned to a full commit SHA, with the version tag in a comment.

| Name | Version / SHA | Purpose | Licence | Declared in | Approved |
|---|---|---|---|---|---|

## Docker images

Pinned to a tag **and** a digest.

| Image | Tag / digest | Purpose | Used in | Approved |
|---|---|---|---|---|

## Standalone binaries and downloaded scripts

Anything fetched by URL (install scripts, release binaries, `curl … | sh`), with the
checksum it is verified against.

| Name | Version | Source URL | Checksum | Used in | Approved |
|---|---|---|---|---|---|

Drop the sections that are empty, and say so in one line.
