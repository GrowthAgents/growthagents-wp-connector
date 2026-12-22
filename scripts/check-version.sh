#!/usr/bin/env bash
# One version number means one build. Fails when:
#   - the plugin header Version and GROWTHAGENTS_CONNECTOR_VERSION disagree, or
#   - tag v<Version> already exists and a shipped file differs from it
#     (the change needs a version bump).
set -euo pipefail
cd "$(dirname "$0")/.."

FILES=(growthagents-connector.php uninstall.php README.md)
main=growthagents-connector.php
header=$(sed -nE 's/^ \* Version:[[:space:]]+([^[:space:]]+).*/\1/p' "$main")
constant=$(sed -nE "s/^define\( 'GROWTHAGENTS_CONNECTOR_VERSION', '([^']+)' \);.*/\1/p" "$main")

if [[ -z "$header" || "$header" != "$constant" ]]; then
  echo "Version mismatch: header '$header', constant '$constant'." >&2
  exit 1
fi

tag="v$header"
if git rev-parse -q --verify "refs/tags/$tag" >/dev/null; then
  if ! git diff --quiet "$tag" -- "${FILES[@]}"; then
    git diff --stat "$tag" -- "${FILES[@]}" >&2
    echo "$tag is already released and these files differ from it. Bump the version." >&2
    exit 1
  fi
  echo "OK: $header matches $tag."
else
  echo "OK: $header is not released yet."
fi
