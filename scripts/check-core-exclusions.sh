#!/usr/bin/env bash
# DIVE-9611 — top-level verbs that must never appear in the agent-facing
# `5dive-cli` bundle. A weekly resync copies CLI help into references/, so
# this check is what stops it from restoring a verb Snyk flags (W013:
# `5dive uninstall --purge` wipes every agent's shared state). The verb stays
# documented in `5dive-cli-extras` and in the CLI's own `--help`.
set -euo pipefail

cd "$(dirname "$0")/.."

bundle="${1:-5dive-cli}"
excluded=(uninstall)

[[ -d "$bundle" ]] || { echo "FAIL: bundle directory missing: $bundle" >&2; exit 2; }

found=0
for verb in "${excluded[@]}"; do
  # Top-level only: `5dive crew ... uninstall <name>` and
  # `5dive loop uninstall` are different verbs and stay allowed.
  pattern="(^|[^[:alnum:]_-])(sudo[[:space:]]+)?5dive[[:space:]]+${verb}([^[:alnum:]_-]|$)"
  if hits=$(grep -rEn -- "$pattern" "$bundle"); then
    echo "FAIL: \`5dive $verb\` is excluded from $bundle/ (README: Resyncing):" >&2
    echo "$hits" >&2
    found=1
  fi
done

((found == 0)) || exit 1
echo "OK — $bundle/ documents none of: ${excluded[*]}"
