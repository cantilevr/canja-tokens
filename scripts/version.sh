#!/usr/bin/env bash
# Prints the version the next release takes: one more than the package's highest on GitHub Packages, or
# 0.0.1 when it has none.
set -euo pipefail

package=$(jq -r .name package.json)
if ! versions=$(npm view "$package" versions --json); then
  if [[ $(jq -r '.error.code?' <<<"$versions") != E404 ]]; then
    echo "could not read the versions of $package: $versions" >&2
    exit 1
  fi
  versions='[]'
fi

# npm prints a single version as a string, not a list.
highest=$(jq '[.] | flatten | map(ltrimstr("0.0.") | tonumber) | max // 0' <<<"$versions")
echo "0.0.$((highest + 1))"
