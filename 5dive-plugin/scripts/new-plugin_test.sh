#!/usr/bin/env bash
# shellcheck disable=SC2016,SC2034  # the checks are eval strings, expanded inside ok()
# new-plugin_test.sh: scaffold from a local copy of the template and check that
# every part carrying the name was renamed and that the verb runs.
# usage: new-plugin_test.sh [<template checkout>]   (default: clones it)
set -uo pipefail
here=$(cd "$(dirname "$0")" && pwd)
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
tpl=${1:-}
if [[ -z "$tpl" ]]; then
  git clone --quiet --depth 1 https://github.com/5dive-ai/5dive-plugin-template "$tmp/tpl" \
    || { echo "SKIP: could not clone the template"; exit 2; }
  tpl="$tmp/tpl"
fi
pass=0 fail=0
ok()  { if eval "$2"; then pass=$((pass+1)); else fail=$((fail+1)); echo "FAIL: $1"; fi; }

out="$tmp/out/stock"
bash "$here/new-plugin.sh" stock "$out" --publisher="Acme" --template="$tpl" >/dev/null
m="$out/stock/.claude-plugin/plugin.json"
k="$out/.claude-plugin/marketplace.json"
ok "plugin folder renamed"        '[[ -d "$out/stock" && ! -e "$out/hello" ]]'
ok "verb file renamed, executable" '[[ -x "$out/stock/bin/stock" && ! -e "$out/stock/bin/hello" ]]'
ok "skill folder renamed"         '[[ -f "$out/stock/skills/stock/SKILL.md" ]]'
ok "skill name set"               'grep -qx "name: stock" "$out/stock/skills/stock/SKILL.md"'
ok "manifest name"                '[[ $(jq -r .name "$m") == stock ]]'
ok "manifest verb"                '[[ $(jq -r ".fivedive.verbs[0].name" "$m") == stock ]]'
ok "template settings dropped"    '[[ $(jq -r ".fivedive.settings // \"none\"" "$m") == none ]]'
ok "contract 1 kept"              '[[ $(jq -r ".fivedive.contract" "$m") == 1 ]]'
ok "publisher set"                '[[ $(jq -r ".fivedive.trust.publisher" "$m") == Acme ]]'
ok "LICENSE names the publisher"  'grep -q "^Copyright (c) [0-9]* Acme\$" "$out/LICENSE"'
ok "no template review line"      '[[ $(jq -r ".fivedive.trust.review // \"none\"" "$m") == none ]]'
ok "marketplace source"           '[[ $(jq -r ".plugins[0].source" "$k") == ./stock ]]'
ok "marketplace plugin name"      '[[ $(jq -r ".plugins[0].name" "$k") == stock ]]'
ok "state dir env renamed"       'grep -q STOCK_STATE_DIR "$out/stock/bin/stock" && ! grep -q HELLO_STATE_DIR "$out/stock/bin/stock"'
ok "no hello left anywhere"       '! grep -rqi hello --exclude=LICENSE "$out"'
for f in "$m" "$k" "$out/stock/bin/stock" "$out/stock/skills/stock/SKILL.md" "$out/README.md"; do
  ok "TODO marker in ${f#"$out"/}" 'grep -q "TODO(stock)" "$f"'
done
ok "verb runs"                    '[[ $(STOCK_STATE_DIR="$tmp/st" "$out/stock/bin/stock" Ada) == *Ada!* ]]'
ok "verb json via env"            '[[ $(STOCK_STATE_DIR="$tmp/st" FIVEDIVE_JSON_MODE=1 "$out/stock/bin/stock" config | jq -r .ok) == true ]]'

# publisher names that are special in a sed replacement (& / \) land verbatim
for pubname in 'Smith & Sons' 'A/B Trading' 'Back\slash \1 Co'; do
  po="$tmp/pub-${#pubname}"
  ok "publisher '$pubname' exits 0" 'bash "$here/new-plugin.sh" pubtest "$po" --publisher="$pubname" --template="$tpl" >/dev/null 2>&1'
  ok "publisher '$pubname' is the whole LICENSE line" '[[ $(grep "^Copyright (c) " "$po/LICENSE" 2>/dev/null) =~ ^Copyright\ \(c\)\ [0-9]+\ (.*)$ && ${BASH_REMATCH[1]} == "$pubname" ]]'
  ok "publisher '$pubname' in the manifest" '[[ $(jq -r ".fivedive.trust.publisher" "$po/pubtest/.claude-plugin/plugin.json" 2>/dev/null) == "$pubname" ]]'
done
ok "Smith & Sons: exact line" 'grep -qx "Copyright (c) [0-9]* Smith & Sons" "$tmp/pub-12/LICENSE"'
ok "LICENSE has one Copyright line" '[[ $(grep -c "^Copyright" "$tmp/pub-12/LICENSE") == 1 ]]'

# refusals
ok "bad name refused"     '! bash "$here/new-plugin.sh" Bad_Name "$tmp/x" --template="$tpl" 2>/dev/null'
ok "existing dir refused" '! bash "$here/new-plugin.sh" stock "$out" --template="$tpl" 2>/dev/null'

echo "$pass pass, $fail fail"
(( fail == 0 ))
