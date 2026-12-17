#!/usr/bin/env bash
# Tests bulwark: builds every stack's example project against the local library, then
# checks the release scripts on a throwaway copy of bulwark.
#
# Usage: bulwark/tools/test.sh
# Needs: Linux (GNU sed and coreutils), a JDK, Flutter, uv and git on the PATH; network
# access for the first downloads.
# Exits non-zero at the first failure.
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

# Prints a section title.
step() { printf '\n== %s\n' "$1"; }

step "gradle: plugin in Maven Local, example check"
(cd "$root/gradle" && ./gradlew --quiet publishToMavenLocal && ./gradlew --quiet -p example check)

step "maven: parent POM in Maven Local, example verify"
(cd "$root/maven" && ./mvnw --quiet install && ./mvnw --quiet -f example/pom.xml verify)

step "flutter: example analyze and test"
(cd "$root/flutter/example" && flutter analyze && flutter test)

step "flutter: analyze fails when the included options cannot be found"
# Proves the example really resolves package:bulwark/analysis_options.yaml: on a copy whose
# include points to a missing file, analyze must fail.
mkdir "$tmp/flutter"
cp -r "$root/flutter/pubspec.yaml" "$root/flutter/lib" "$root/flutter/example" "$tmp/flutter/"
rm -rf "$tmp/flutter/example/.dart_tool"
sed -i 's|package:bulwark/analysis_options.yaml|package:bulwark/missing.yaml|' \
  "$tmp/flutter/example/analysis_options.yaml"
# The diagnostic is required, so a failure for another reason (e.g. no network) does not pass.
if out="$(cd "$tmp/flutter/example" && flutter analyze 2>&1)"; then
  echo "flutter analyze passed with a missing include" >&2
  exit 1
fi
if ! grep -q include_file_not_found <<<"$out"; then
  echo "flutter analyze failed without include_file_not_found:" >&2
  echo "$out" >&2
  exit 1
fi

step "uv: example sync and pytest"
(cd "$root/uv/example" && uv sync --locked && uv run --locked pytest -q)

step "release scripts, on a copy in a throwaway git repository"
repo="$tmp/repo"
mkdir -p "$repo/bulwark"
# Tracked and new files only, as git sees them: build outputs are not needed by the scripts.
(cd "$root" && git ls-files -z --cached --others --exclude-standard | xargs -0 cp --parents -t "$repo/bulwark")
git -C "$repo" init --quiet
git -C "$repo" config user.name test
git -C "$repo" config user.email test@example.invalid
git -C "$repo" config commit.gpgsign false
git -C "$repo" config tag.gpgsign false
git -C "$repo" add -A
git -C "$repo" commit --quiet -m init

current="$(sed -n 's/^version = "\(.*\)"$/\1/p' "$repo/bulwark/gradle/build.gradle.kts")"
"$repo/bulwark/tools/check-version.sh" "$current"

# Fails expecting $1 to fail; used for the cases the release scripts must refuse.
refuse() {
  if "$@" >/dev/null 2>&1; then
    echo "expected to fail: $*" >&2
    exit 1
  fi
}

sed -i 's/^version: .*/version: 0.0.0-other/' "$repo/bulwark/flutter/pubspec.yaml"
refuse "$repo/bulwark/tools/check-version.sh" "$current"
git -C "$repo" checkout --quiet -- bulwark/flutter/pubspec.yaml

# The lock line is found through the package name, so it gets a case of its own.
sed -i '/^name = "bulwark"$/{n;s/^version = .*/version = "0.0.0-other"/}' "$repo/bulwark/uv/example/uv.lock"
refuse "$repo/bulwark/tools/check-version.sh" "$current"
git -C "$repo" checkout --quiet -- bulwark/uv/example/uv.lock

# Version files not committed yet: refused, as the tag would point to a commit without them.
untracked="$tmp/untracked"
mkdir "$untracked"
cp -r "$repo/bulwark" "$untracked/"
git -C "$untracked" init --quiet
git -C "$untracked" -c user.name=test -c user.email=test@example.invalid \
  -c commit.gpgsign=false commit --quiet --allow-empty -m init
refuse "$untracked/bulwark/tools/release.sh" "$current"
test -z "$(git -C "$untracked" tag)"

cd "$repo"
refuse bulwark/tools/release.sh 1.2

# A version file with uncommitted changes: refused, nothing committed or tagged.
echo "<!-- local change -->" >> bulwark/maven/pom.xml
refuse bulwark/tools/release.sh 9.9.9
test "$(git rev-list --count HEAD)" = 1
test -z "$(git tag)"
git checkout --quiet -- bulwark/maven/pom.xml

# The version the files already hold (the first release): tag only, no commit.
bulwark/tools/release.sh "$current" >/dev/null
test "$(git rev-list --count HEAD)" = 1
git rev-parse --quiet --verify "refs/tags/bulwark-v$current" >/dev/null

bulwark/tools/release.sh 9.9.9 >/dev/null
bulwark/tools/check-version.sh 9.9.9
git rev-parse --quiet --verify refs/tags/bulwark-v9.9.9 >/dev/null
test -z "$(git status --porcelain)"
test "$(git rev-list --count HEAD)" = 2

# An existing tag: refused before any change.
refuse bulwark/tools/release.sh 9.9.9
test "$(git rev-list --count HEAD)" = 2
test -z "$(git status --porcelain)"

step "all tests passed"
