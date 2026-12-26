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

# DIVE-9822 — Snyk W007: the switch-AI sign-in code must never pass through the
# agent. Every `agent auth poll` in SKILL.md pipes into jq, so the agent reads
# the state alone and the url + code go straight to `agent send owner`.
if [[ -f "$bundle/SKILL.md" ]]; then
  if hits=$(grep -En -- '5dive[[:space:]]+agent[[:space:]]+auth[[:space:]]+poll' "$bundle/SKILL.md" | grep -Ev '\|[[:space:]]*jq '); then
    echo "FAIL: \`agent auth poll\` in $bundle/SKILL.md must pipe into jq (the sign-in code goes to the owner, never to the agent; README: Resyncing):" >&2
    echo "$hits" >&2
    found=1
  fi
fi

# DIVE-9909 — Snyk W007: no public skill may let a key arrive by chat. Every
# key goes through the one-time secret link; a key pasted anyway is never
# repeated or reused. Paragraphs wrap, so each file is read as one line.
chat_key_bundles=("$bundle" 5dive-cli-extras phone-assistant)
chat_key_pattern='(may|can|could|is (fine|ok|okay)( to)?)[[:space:]*_]+(come|arrive|be (sent|pasted|given|shared|passed))[[:space:]*_]+(by|in|via|over|through)[[:space:]*_]+(the[[:space:]]+)?chat|key[^.]{0,40}(is|are)[[:space:]]+(fine|ok|okay)[[:space:]]+(by|in|via|over)[[:space:]]+chat'
for dir in "${chat_key_bundles[@]}"; do
  [[ -d "$dir" ]] || continue
  while IFS= read -r -d '' f; do
    if hits=$(tr '\n' ' ' <"$f" | grep -oiE -- "$chat_key_pattern"); then
      echo "FAIL: $f lets a key arrive by chat; every key goes through the one-time link (Snyk W007, DIVE-9909):" >&2
      echo "$hits" >&2
      found=1
    fi
  done < <(find "$dir" -name '*.md' -print0)
done

# DIVE-9937 — Snyk W007: a key or bot token never appears as a literal value
# on the command line. The bundle documents only the stdin form (`--api-key=-`,
# `--telegram-token=-`, `set telegram.token=-`), so ANY key or token assignment
# whose value is not `-` is red: `=<key|->`, `=...`, `=sk-…` alike.
# DIVE-11773: 5dive-cli-extras is held to the same rules, down to the flag check.
key_dirs=("$bundle")
[[ "$bundle" == 5dive-cli-extras || ! -d 5dive-cli-extras ]] || key_dirs+=(5dive-cli-extras)
if hits=$(grep -rEin -- '(api[-_]key|[a-z]*[._-]token)=[^-[:space:]]' "${key_dirs[@]}"); then
  echo "FAIL: a skill shows a literal key or token on the command line; document only the stdin form (--api-key=-, --telegram-token=-, set telegram.token=-) (Snyk W007, DIVE-9937):" >&2
  echo "$hits" >&2
  found=1
fi

# DIVE-9994 — Snyk W007, fifth round: the model never holds a key or code
# value. #57..#61 each cleared one cited line and the next audit cited the
# next sibling, so this checks the whole class in the agent-facing bundle:
#  - a credential-named shell variable expanded to its value ("$KEY",
#    ${TOKEN}, "$CODE"…); `${NAME:+set}` prints only "set" and stays allowed;
#  - `--code=` with any value but `-` (pairing and callback codes are the
#    owner's step in the app);
#  - a key or token flag followed by a space and a value (`--api-key sk-…`),
#    the shape the DIVE-9937 `=` check cannot see.
cred_var='\$\{?[A-Z0-9_]*(KEY|TOKEN|CODE|SECRET|PASSWORD|PASS)\}?([^A-Z0-9_:]|$)'
if hits=$(grep -rEn -- "$cred_var" "${key_dirs[@]}"); then
  echo "FAIL: a skill puts a key or code value in a shell variable the agent expands; the value goes through the one-time link or the app, never through the agent (Snyk W007, DIVE-9994):" >&2
  echo "$hits" >&2
  found=1
fi
if hits=$(grep -rEn -- '--code=[^-[:space:]]|--(api-key|[a-z-]*token)[[:space:]]+[^-[:space:]|\\]' "${key_dirs[@]}"); then
  echo "FAIL: a skill shows a literal code, key or token value on the command line; codes are the owner's step in the app, keys read stdin (Snyk W007, DIVE-9994):" >&2
  echo "$hits" >&2
  found=1
fi

# Snyk W007, 2026-12-23 audit: a stdin flag is the same finding when the page
# does not say where the value comes from. So neither 5dive skill shows a key,
# token or code flag at all; two stay, only behind `printenv NAME |`, which hands
# over a value the owner's one-time link saved: the Discord attach and the key of
# the owner's own AI server. The command wraps in
# prose, so each file is read as one line.
while IFS= read -r -d '' f; do
  if hits=$(tr '\n' ' ' <"$f" | sed -E 's/  +/ /g; s/printenv [A-Z_]+ \| sudo 5dive agent config <name> set channels=discord,dashboard discord\.token=-//g; s/printenv [A-Z_]+ \| sudo 5dive account add [^|]{0,120} --api-key=-//g' \
      | grep -oE -- '.{0,60}(--(api-key|code|[a-z-]*token)=|\.token=)-?.{0,20}'); then
    echo "FAIL: $f shows a key, token or code flag without saying where the value comes from; point to the app or the one-time link instead (Snyk W007; README: Resyncing):" >&2
    echo "$hits" >&2
    found=1
  fi
done < <(find "${key_dirs[@]}" -name '*.md' -print0)

# DIVE-11773: `crew secret set <name> KEY=VALUE` puts the key on the command line,
# and it has no stdin form.
if hits=$(grep -rEn -- 'secret[[:space:]]+set[[:space:]].*[A-Z_]+=' "${key_dirs[@]}"); then
  echo "FAIL: a skill puts a key on the command line with \`secret set NAME=value\`; the value comes from the one-time link (Snyk W007, DIVE-11773):" >&2
  echo "$hits" >&2
  found=1
fi

# DIVE-10148 — Snyk W007, sixth round: a one-time link (secret gate, saved
# login, sign-in) never passes through the model either. Every `secret link`
# command in SKILL.md pipes into jq on the same line, the same rule as
# `agent auth poll`, and no page in either 5dive skill tells the agent to send,
# give or relay a link or url it read. Paragraphs wrap, so each file is read
# as one line for the wording check.
if [[ -f "$bundle/SKILL.md" ]]; then
  if hits=$(grep -En -- '5dive[[:space:]]+(--json[[:space:]]+)?secret[[:space:]]+link' "$bundle/SKILL.md" | grep -Ev '\|[[:space:]]*jq '); then
    echo "FAIL: \`secret link\` in $bundle/SKILL.md must pipe into jq and on to \`agent send owner\` (the link goes to the owner, never to the agent; Snyk W007, DIVE-10148):" >&2
    echo "$hits" >&2
    found=1
  fi
fi
relay_pattern='(send|give|show|paste|relay|forward|pass)[[:space:]]+(it[[:space:]]+|on[[:space:]]+)?((to[[:space:]]+)?(the|your)[[:space:]]+(owner|user|human)[[:space:]]+)?(that|this|the)[[:space:]]+(one-time[[:space:]]+|sign-in[[:space:]]+|secure[[:space:]]+)?(link|url|code)|(send|give)[[:space:]]+that[[:space:]]+link|the[[:space:]]+(link|url)[[:space:]]+(it|that)[[:space:]]+prints'
for dir in "$bundle" 5dive-cli-extras; do
  [[ -d "$dir" ]] || continue
  while IFS= read -r -d '' f; do
    if hits=$(tr '\n' ' ' <"$f" | sed 's/  */ /g' | grep -oiE -- "$relay_pattern"); then
      echo "FAIL: $f tells the agent to pass on a link or code it read; the CLI sends it to the owner (Snyk W007, DIVE-10148):" >&2
      echo "$hits" >&2
      found=1
    fi
  done < <(find "$dir" -name '*.md' -print0)
done

# DIVE-11352 — Snyk W007: `buzz owner --envelope` prints the box's private key.
# The owner's phone gets it from `buzz pair`; no skill shows the printing form.
for dir in "$bundle" 5dive-cli-extras; do
  [[ -d "$dir" ]] || continue
  if hits=$(grep -rEn -- 'buzz.*--envelope' "$dir"); then
    echo "FAIL: $dir/ shows \`buzz owner --envelope\`, which prints a private key into the agent's output; leave the flag out (Snyk W007, DIVE-11352):" >&2
    echo "$hits" >&2
    found=1
  fi
done

((found == 0)) || exit 1
echo "OK — $bundle/ documents none of: ${excluded[*]}; every SKILL.md auth poll is piped; no skill lets a key arrive by chat; no key, token or code flag without its source; the agent never holds a key or code value; every one-time link goes from the CLI to the owner"
