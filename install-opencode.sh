#!/usr/bin/env bash
set -euo pipefail

requested_version=$1
args=(--no-modify-path)
if [[ "$requested_version" != latest ]]; then
  args+=(--version "$requested_version")
fi
curl -fsSL https://opencode.ai/v2/install | bash -s -- "${args[@]}"

version=$(opencode --version)
version=${version##* }
version=${version#v}
if [[ "$version" != 2.* || ( "$requested_version" != latest && "$version" != "${requested_version#v}" ) ]]; then
  printf 'Unexpected OpenCode version: %s (requested: %s)\n' "$version" "$requested_version" >&2
  exit 1
fi
