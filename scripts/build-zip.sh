#!/usr/bin/env bash
# Builds growthagents-connector-<version>.zip from a release tag, never from the
# working tree, so the ZIP is always the released source.
#
#   scripts/build-zip.sh v0.1.4 [output-dir]
#
# To release: bump the version (header and constant), merge, tag the merge
# commit v<version>, run this, then replace the ZIP in
# DEV-growthagents-v2/assets/wordpress-connector/ and bump
# WORDPRESS_CONNECTOR_VERSION there.
set -euo pipefail
tag="${1:?usage: build-zip.sh v<version> [output-dir]}"
out=$(cd "${2:-.}" && pwd)
cd "$(dirname "$0")/.."

version=$(git show "$tag:growthagents-connector.php" | sed -nE 's/^ \* Version:[[:space:]]+([^[:space:]]+).*/\1/p')
if [[ "$tag" != "v$version" ]]; then
  echo "$tag holds plugin version '$version'." >&2
  exit 1
fi

zip="$out/growthagents-connector-$version.zip"
# autocrlf off: a Windows checkout must produce the same bytes as Linux.
git -c core.autocrlf=false archive --format=zip --prefix=growthagents-connector/ -o "$zip" \
  "$tag" README.md growthagents-connector.php uninstall.php
echo "$zip"
