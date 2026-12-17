#!/usr/bin/env bash
# Checks that every place holding the bulwark version holds the given one, so all stacks
# are released together under one tag.
#
# Usage: bulwark/tools/check-version.sh X.Y.Z
# Needs: Linux (GNU grep).
# Exits 1 and names each file that holds another version.
set -euo pipefail

if [ $# -ne 1 ]; then
  echo "usage: $0 X.Y.Z" >&2
  exit 2
fi
version="$1"
root="$(cd "$(dirname "$0")/.." && pwd)"
failed=0

# Checks that file $1 (relative to bulwark/) has a line equal to $2.
expect() {
  if ! grep -qxF -- "$2" "$root/$1"; then
    echo "$1: expected the line '$2'" >&2
    failed=1
  fi
}

expect gradle/build.gradle.kts "version = \"$version\""
expect gradle/example/build.gradle.kts "    id(\"io.github.normalcrazy000.bulwark\") version \"$version\""
expect maven/pom.xml "  <version>$version</version>"
expect maven/example/pom.xml "    <version>$version</version>"
expect flutter/pubspec.yaml "version: $version"
expect uv/pyproject.toml "version = \"$version\""
# In the lock the version is the line right after the package name.
if ! grep -A1 -xF 'name = "bulwark"' "$root/uv/example/uv.lock" | grep -qxF "version = \"$version\""; then
  echo "uv/example/uv.lock: expected bulwark at version $version" >&2
  failed=1
fi

exit "$failed"
