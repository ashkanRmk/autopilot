#!/usr/bin/env bash
# Prints one sha256 digest over an Autopilot run's package: plan.md, spec.md,
# decisions.md and issues/, in a stable order. Approval binds to it. state.md,
# qa.md and experiment directories are outside the package and never counted.
# Usage: package-digest.sh <run-dir>
set -euo pipefail

dir="${1:?usage: package-digest.sh <run-dir>}"
[ -d "$dir" ] || { echo "not a directory: $dir" >&2; exit 1; }

if command -v sha256sum >/dev/null 2>&1; then
  hash() { sha256sum | awk '{print $1}'; }
elif command -v shasum >/dev/null 2>&1; then
  hash() { shasum -a 256 | awk '{print $1}'; }
else
  echo "need sha256sum or shasum" >&2; exit 1
fi

cd "$dir"
files="$(
  { for f in plan.md spec.md decisions.md; do if [ -f "$f" ]; then echo "./$f"; fi; done
    if [ -d issues ]; then find ./issues -type f -name '*.md'; fi
  } | LC_ALL=C sort
)"
[ -n "$files" ] || { echo "no package files (plan.md, spec.md, decisions.md, issues/) in $dir" >&2; exit 1; }

# Hash each file, then hash the list of "path digest" lines, so a rename counts as a change.
printf '%s\n' "$files" | while IFS= read -r f; do
  printf '%s %s\n' "$f" "$(hash <"$f")"
done | hash
