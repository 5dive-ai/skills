#!/usr/bin/env bash
# new-plugin.sh <name> <dir> [--publisher=<who>] [--template=<path-or-git-url>]
#
# Copies the 5dive plugin template into <dir> and renames every part that
# carries the plugin's name: the folder, both manifests, the verb file, the
# settings verb and the skill. The result installs as it is:
#   sudo 5dive plugin marketplace add <dir> --as=<name>-local
#   sudo 5dive plugin add <name>@<name>-local --yes
set -euo pipefail

TEMPLATE="https://github.com/5dive-ai/5dive-plugin-template"
name="" dir="" publisher=""
for a in "$@"; do
  case "$a" in
    --publisher=*) publisher="${a#--publisher=}" ;;
    --template=*)  TEMPLATE="${a#--template=}" ;;
    -h|--help) sed -n '2,9p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    --*) echo "unknown flag: $a" >&2; exit 64 ;;
    *) if [[ -z "$name" ]]; then name="$a"; elif [[ -z "$dir" ]]; then dir="$a"; else echo "too many arguments" >&2; exit 64; fi ;;
  esac
done
[[ -n "$name" && -n "$dir" ]] || { echo "usage: new-plugin.sh <name> <dir> [--publisher=<who>]" >&2; exit 64; }
[[ "$name" =~ ^[a-z][a-z0-9-]{1,30}$ ]] \
  || { echo "name '$name': 2 to 31 lowercase letters, digits and dashes, starting with a letter" >&2; exit 2; }
command -v jq >/dev/null || { echo "jq is required" >&2; exit 3; }
[[ -e "$dir" ]] && { echo "$dir already exists; pick an empty path" >&2; exit 2; }

tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
if [[ -d "$TEMPLATE" ]]; then
  cp -a "$TEMPLATE/." "$tmp/t"
else
  git clone --quiet --depth 1 "$TEMPLATE" "$tmp/t"
fi
rm -rf "$tmp/t/.git"
[[ -f "$tmp/t/hello/.claude-plugin/plugin.json" ]] \
  || { echo "the template no longer has hello/: read its README and rename by hand" >&2; exit 4; }

t="$tmp/t"
mv "$t/hello" "$t/$name"
mv "$t/$name/bin/hello" "$t/$name/bin/$name"
mv "$t/$name/skills/hello" "$t/$name/skills/$name"
chmod 755 "$t/$name/bin/$name"

pub="${publisher:-Your name}"
todo="TODO($name)"
m="$t/$name/.claude-plugin/plugin.json"
# The template's settings fields (greeting, style) are its example. Drop them:
# the verb's config code reads whatever `fivedive.settings` the manifest has.
jq --arg n "$name" --arg p "$pub" --arg todo "$todo" '
  .name = $n | .version = "0.1.0" | .author.name = $p | del(.homepage)
  | .keywords = ["5dive"]
  | .description = ($todo + ": one line on what the plugin does")
  | .fivedive.verbs = [{name: $n, summary: ($todo + ": a few words")}]
  | del(.fivedive.settings)
  | .fivedive.trust = {publisher: $p}' "$m" > "$tmp/m" || exit 5
mv "$tmp/m" "$m"
k="$t/.claude-plugin/marketplace.json"
jq --arg n "$name" --arg p "$pub" --arg todo "$todo" '
  .name = $n | .owner.name = $p
  | .description = ($todo + ": one line on what this repository offers")
  | .plugins = [{name: $n, description: ($todo + ": one line on what the plugin does"), source: ("./" + $n)}]' \
  "$k" > "$tmp/k" || exit 5
mv "$tmp/k" "$k"

b="$t/$name/bin/$name"
envname=$(printf '%s' "$name" | tr 'a-z-' 'A-Z_')_STATE_DIR
sed -i -e "s/HELLO_STATE_DIR/$envname/g" -e "3,20s/\\bhello\\b/$name/g" \
  -e "2s/.*/# \\\`5dive $name\\\`: $todo say what this command does./" \
  -e "s/^5dive \$VERB: say hello (an example 5dive plugin verb)\$/5dive \$VERB: $todo say what it does/" \
  -e "s/^  5dive \$VERB \[name\]                     print a greeting\$/  5dive \$VERB $todo arguments and what they do/" \
  -e "s/^  \*)\$/  *) # $todo replace the greeting below with your logic/" "$b"

# The publisher is the owner's own text (&, /, \ included): awk reads it from
# ENVIRON, which applies no escapes, so it never reaches a sed replacement.
if [[ -n "$publisher" && -f "$t/LICENSE" ]]; then
  PUB="$publisher" awk '/^Copyright \(c\) [0-9]* / { print "Copyright (c) " $3 " " ENVIRON["PUB"]; next } { print }' \
    "$t/LICENSE" > "$tmp/lic" || exit 5
  cat "$tmp/lic" > "$t/LICENSE"
fi

cat > "$t/$name/skills/$name/SKILL.md" <<SKILL
---
name: $name
description: $todo say what \`5dive $name\` does, then "Use when ..." with the owner's own words for the need.
---

# $name

$todo Tell an agent HOW to use the command:

- \`5dive $name <...>\`: what it prints.
- \`5dive --json $name <...>\`: the same as JSON, if it speaks JSON.

If \`5dive $name\` is not found, the plugin is not installed or is disabled:
say so, and never make up its output.
SKILL

cat > "$t/README.md" <<README
# $name

$todo one paragraph: what \`5dive $name\` does and who it is for.

A [5dive](https://5dive.ai) plugin. Install it on a server with 5dive:

\`\`\`sh
sudo 5dive plugin add <owner>/<this-repo>
5dive $name --help
\`\`\`
README

mkdir -p "$(dirname "$dir")"
mv "$t" "$dir"
echo "created $dir"
echo "  verb:     $dir/$name/bin/$name   (5dive $name)"
echo "  skill:    $dir/$name/skills/$name/SKILL.md"
echo "  manifest: $dir/$name/.claude-plugin/plugin.json"
echo "next: replace every TODO($name); grep -rn 'TODO($name)' $dir must print nothing"
