# claudio_setup

A collection of independent experiments: each top-level folder is a self-contained
project, as if it were its own repo, with its own manifests, `CLAUDE.md` and versioning.

- Work inside one folder at a time and follow that folder's `CLAUDE.md`.
- Never make a folder depend on files of another one.
- Exception: GitHub runs workflows only from `.github/workflows/` at the root, so a folder may
  keep there a thin trigger that only calls an action inside the folder
  (`bulwark-release.yml` for `bulwark/`).
- When adding, renaming or removing a folder, update the table in `README.md`.
