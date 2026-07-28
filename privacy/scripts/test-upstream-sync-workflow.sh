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

grep -qF 'if git -C "$candidate" ls-remote --exit-code fork refs/heads/dev >/dev/null 2>&1; then' "$workflow" || {
  echo "Sync must check whether the dev branch already exists." >&2
  exit 1
}

grep -qF 'git -C "$candidate" push fork HEAD:refs/heads/dev --force-with-lease=refs/heads/dev' "$workflow" || {
  echo "Existing dev branches must keep force-with-lease protection." >&2
  exit 1
}

awk '
  /^          else$/ { in_else = 1; next }
  in_else && /^            git -C "\$candidate" push fork HEAD:refs\/heads\/dev$/ { found = 1 }
  END { exit !found }
' "$workflow" || {
  echo "Missing dev branches must be created by the sync workflow." >&2
  exit 1
}
