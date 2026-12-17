#!/usr/bin/env bash
# Moves every stack of bulwark to a new version, commits the change and creates the tag
# bulwark-vX.Y.Z. Pushing the tag, which starts the release job, is left to the user.
# If the files already hold the version (the first release), it only creates the tag.
#
# Usage: bulwark/tools/release.sh X.Y.Z (from inside the git repository)
# Needs: Linux (GNU sed).
# Exits non-zero, before committing or tagging, if the version is not X.Y.Z, its tag
# already exists, a version file is not committed or has uncommitted changes, or a file
# was not updated.
set -euo pipefail

if [ $# -ne 1 ] || ! [[ "$1" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
  echo "usage: $0 X.Y.Z" >&2
  exit 2
fi
version="$1"
tools="$(cd "$(dirname "$0")" && pwd)"
cd "$(dirname "$tools")"

# Every place holding the version, also listed in check-version.sh.
files=(gradle/build.gradle.kts gradle/example/build.gradle.kts maven/pom.xml
  maven/example/pom.xml flutter/pubspec.yaml uv/pyproject.toml uv/example/uv.lock)

# The tag must point to a commit holding bulwark; git diff below can't see untracked files.
if ! git ls-files --error-unmatch -- "${files[@]}" >/dev/null 2>&1; then
  echo "the version files are not committed: commit bulwark first" >&2
  exit 1
fi
if git rev-parse --quiet --verify "refs/tags/bulwark-v$version" >/dev/null; then
  echo "tag bulwark-v$version already exists" >&2
  exit 1
fi
# The commit takes the whole files: other changes in them would end up in it.
if ! git diff --quiet HEAD -- "${files[@]}"; then
  echo "uncommitted changes in the version files: commit or discard them first" >&2
  exit 1
fi

sed -i -E "s/^version = \"[^\"]*\"$/version = \"$version\"/" gradle/build.gradle.kts
sed -i -E "s/^(    id\(\"io\.github\.normalcrazy000\.bulwark\"\) version )\"[^\"]*\"$/\1\"$version\"/" \
  gradle/example/build.gradle.kts
# Project version: the only <version> indented by two spaces.
sed -i -E "s|^  <version>[^<]*</version>$|  <version>$version</version>|" maven/pom.xml
# Parent version: the only <version> indented by four spaces.
sed -i -E "s|^    <version>[^<]*</version>$|    <version>$version</version>|" maven/example/pom.xml
sed -i -E "s/^version: .*$/version: $version/" flutter/pubspec.yaml
sed -i -E "s/^version = \"[^\"]*\"$/version = \"$version\"/" uv/pyproject.toml
sed -i -E "/^name = \"bulwark\"$/{n;s/^version = \"[^\"]*\"$/version = \"$version\"/}" \
  uv/example/uv.lock

# Proves each line was replaced.
"$tools/check-version.sh" "$version"

if git diff --quiet -- "${files[@]}"; then
  echo "The files already hold $version: tagging the current commit."
else
  git commit --quiet -m "chore(bulwark): version $version" -- "${files[@]}"
fi
git tag "bulwark-v$version"
echo "Created tag bulwark-v$version: push it with 'git push origin bulwark-v$version'."
