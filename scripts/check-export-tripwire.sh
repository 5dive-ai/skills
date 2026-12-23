#!/usr/bin/env bash
# DIVE-10149. Every file of a skill is staged into `5dive agent export`, and the
# export refuses the WHOLE agent when any staged file trips the CLI's secret
# tripwire. So one skill with a fake token in a test fixture blocks exporting
# every agent that carries it. This runs the CLI's own tripwire (fetched from
# the CLI repo, never a copy that can drift) over every skill folder.
#
# usage: scripts/check-export-tripwire.sh [<path to the CLI's cmd_pack.sh>]
set -uo pipefail
root=$(cd "$(dirname "$0")/.." && pwd)
src=${1:-}
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
if [[ -z "$src" ]]; then
  src="$tmp/cmd_pack.sh"
  curl -fsSL https://raw.githubusercontent.com/5dive-ai/5dive/main/src/cmd_pack.sh -o "$src" \
    || { echo "could not fetch the CLI's cmd_pack.sh" >&2; exit 2; }
fi
# The rules and the function, from the first rule array to the function's end.
awk '/^_PACK_SECRET_VALUE_RULES=\(/{on=1} on{print} on&&/^_pack_secret_tripwire\(\)/{fn=1} fn&&/^}/{exit}' \
  "$src" > "$tmp/tripwire.sh"
grep -q '^_pack_secret_tripwire()' "$tmp/tripwire.sh" \
  || { echo "the tripwire was not found in $src (renamed?): update this check" >&2; exit 2; }
# shellcheck source=/dev/null
source "$tmp/tripwire.sh"

fail=0
for d in "$root"/*/; do
  [[ -f "$d/SKILL.md" ]] || continue
  if ! _pack_secret_tripwire "${d%/}" 2> "$tmp/hits"; then
    sed "s|^|$(basename "$d")/|" "$tmp/hits" >&2
    fail=1
  fi
done
if (( fail )); then
  echo "FAIL: the lines above would make \`5dive agent export\` refuse every agent with that skill." >&2
  echo "Is it a real secret? Remove it. A test fixture? Make it short and plainly fake (fake-token), never split or renamed to get past the check." >&2
  exit 1
fi
echo "ok: no skill file trips the agent-export secret tripwire"
