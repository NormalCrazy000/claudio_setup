# bulwark

Libraries projects import to share one standard (formatter, security checks): for now a
skeleton that changes nothing, with its publishing and CI actions.

- `gradle/`, `maven/`, `flutter/`, `uv/`: one library per stack, each with an `example/`
  project that imports the local library.
- `ci/github/release/`: the release, started by the root `.github/workflows/bulwark-release.yml`
  (the only bulwark file outside this folder: GitHub runs workflows only from there). Keep that
  file a thin trigger; the work goes in the action.
- `ci/github/<stack>/`: composite actions projects call from their own workflows.
- `tools/test.sh`: builds every example against the local libraries and tests the release
  scripts. Run it after any change.
- `tools/release.sh X.Y.Z` / `tools/check-version.sh X.Y.Z`: one version for every stack,
  tag `bulwark-vX.Y.Z`.

Rules:

- A new place holding the version goes in both `release.sh` and `check-version.sh`.
- Pin third-party actions to a commit SHA, with the version in a comment.
- Credentials only from the `GITHUB_ACTOR` and `GITHUB_TOKEN` environment variables, never in
  files.
- Every change is described in `README.md` for whoever uses the libraries.
