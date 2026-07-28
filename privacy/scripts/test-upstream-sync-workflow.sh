#!/usr/bin/env bash
set -euo pipefail

workflow="${1:-.github/workflows/upstream-sync.yml}"

line_number() {
  grep -nF "$1" "$workflow" | head -n 1 | cut -d: -f1
}

identity_line="$(line_number 'git -C "$candidate" config user.name "github-actions[bot]"')"
apply_line="$(line_number 'git -C "$candidate" am --3way "${patches[@]}"')"

[[ -n "$identity_line" && -n "$apply_line" && "$identity_line" -lt "$apply_line" ]] || {
  echo "Git identity must be configured before git am applies privacy patches." >&2
  exit 1
}

grep -qF 'gh label create "$title" --repo "$GITHUB_REPOSITORY" --color "B60205" --description "Automated upstream synchronization failed" --force' "$workflow" || {
  echo "Failure reporting must ensure the upstream-sync-failure label exists." >&2
  exit 1
}
