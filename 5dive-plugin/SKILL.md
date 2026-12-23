---
name: 5dive-plugin
description: >-
  Build, install and update a 5dive plugin that adds a new `5dive <verb>`
  command and a skill for every agent on the owner's server. Use when the owner
  wants something custom the box cannot do yet and it should become a lasting
  tool for all their agents, not a one-off script.
version: 1.0.1
license: MIT
---

# Write a 5dive plugin

A plugin is a folder with a manifest, an executable and a skill. Once it is
installed, every agent on the box can run `5dive <verb>`, and every agent
reads its skill. Build one when the owner asks for a tool the box does not
have, such as "check our stock levels", "post the daily numbers to our sheet"
or "look up an order". Do not say the box cannot do it.

Keywords: 5dive plugin, custom command, new verb, extend the server, plugin
template, plugin.json, marketplace.json.

The full rules are in the plugin standard:
https://github.com/5dive-ai/5dive/blob/main/docs/plugin-contract.md. Read it
when this page does not answer a question.

## 1. Scaffold from the template

Pick a name: lowercase letters, digits and dashes, starting with a letter, 2 to
31 characters. It becomes the command, so it must be free:
`5dive <name> --help` must answer `unknown command`. A builtin or another
plugin's verb is refused at install.

```bash
bash <this skill's folder>/scripts/new-plugin.sh stock ~/plugins/stock --publisher="<owner or company>"
```

The publisher is the owner's name or company if you know it; the install
screen shows it as the plugin's own claim. The script copies
https://github.com/5dive-ai/5dive-plugin-template, renames every part that
carries the name, drops the template's example settings (section 4 shows
how to add your own), and marks each line you must write with `TODO(stock)`. If you cannot run it, clone the template
and follow "Make it yours" in its README by hand. You get:

```
stock/.claude-plugin/marketplace.json   lists the plugin
stock/stock/.claude-plugin/plugin.json  the manifest
stock/stock/bin/stock                   what `5dive stock` runs
stock/stock/skills/stock/SKILL.md       what every agent reads
stock/README.md, LICENSE                for when it goes in a repository
```

You are done writing when `grep -rn 'TODO(stock)' ~/plugins/stock` prints
nothing.

## 2. Write the verb

`bin/<verb>` is any executable: bash, Python, Node. 5dive runs it with the
user's arguments and nothing else. In the scaffolded bash file, replace the
greeting in the last `case` branch with your logic. Keep the `config` code
only if you add settings (section 4); otherwise delete it.

- **JSON:** 5dive takes `--json` out of the arguments, wherever it is on the
  line, and sets `FIVEDIVE_JSON_MODE=1` instead. Read the variable, and also
  accept a literal `--json` for direct runs.
- Print the answer on stdout and errors on stderr, and exit non-zero on
  failure. Answer `--help`. Build JSON with `jq -n` or a JSON library, not
  by hand.
- It runs as whoever calls it, with that agent's access. Never print a key or
  token. Read secrets from the environment or from a file the owner set up.
  Never ask the owner for a key in chat: the 5dive-cli skill says how to get
  one through a one-time secure link.
- Keep it executable (`chmod 755`). A verb with no executable `bin/<verb>` is
  refused at install.

## 3. Write the skill

Rewrite `skills/<verb>/SKILL.md`. Its `description` says WHEN an agent should
use the command, in at most two sentences, using the owner's own words for the
need. The body says HOW: the one or two ways to call it, what it prints, and
what to do when it fails ("if the command is not found, the plugin is not
installed: say so, never invent the output").

## 4. The manifest

`plugin.json` has a `fivedive` block. 5dive refuses a plugin without it.

- `version`: bump it every time you change anything. An install is keyed on
  the version, so a change without a bump never reaches the box.
- `capabilities`: list every surface you ship (`verb`, `skill`, `mcp`).
  Anything not listed is ignored. Never list `core`, which is refused.
- `verbs`: one entry per command; each one needs its own `bin/<name>`.
- `grants`: what the plugin needs from the host, for example `["network"]` to
  call an outside service, or `fs-home`. The owner sees each one on the
  install screen. Needs nothing? Leave the key out.
- `settings` (optional): knobs the owner changes on the dashboard's Plugins
  page, such as a markup or an account name, with no agent involved. Add the
  block below to `fivedive`, with `"verb"` set to your verb:

  ```json
  "settings": {"verb": "price", "fields": [
    {"key": "markup", "label": "Markup (%)", "type": "string", "default": "35",
     "help": "A number, such as 35 or 37.5."},
    {"key": "rounding", "label": "Rounding", "type": "enum", "default": "cents",
     "options": [{"value": "cents", "label": "To the cent"}, {"value": "whole", "label": "Whole amounts"}]}
  ]}
  ```

  Only `string` and `enum` exist. A value is one word of letters, digits and
  `. _ : / @ + -`, at most 128 characters, so ask for `40`, not `40%`. The
  scaffolded verb's `config` code reads this block, answers `config --json`
  (what the dashboard reads) and `config set <key> <value>` (what it writes),
  and checks only that shape and the enum options: check the meaning (is it a
  number?) in your own code where you use the value. Agents change a setting
  with `sudo 5dive <verb> config set <key> <value>`. Values are saved in
  `$STATE_DIR/plugin-data/<verb>/`, outside the install folder, which every
  upgrade replaces.

Validate before installing:

```bash
jq . <repo>/.claude-plugin/marketplace.json <repo>/<verb>/.claude-plugin/plugin.json >/dev/null
bash -n <repo>/<verb>/bin/<verb>      # for a bash verb
```

## 5. Install from the folder and test

```bash
sudo 5dive plugin marketplace add ~/plugins/stock --as=stock-local
sudo 5dive plugin add stock@stock-local        # prints the install screen, then stops
sudo 5dive plugin add stock@stock-local --yes  # installs: only after the owner's yes
5dive stock --help
5dive stock <a real example from the owner's ask>
5dive --json stock <example>                   # if it speaks JSON
```

The first `add` prints the install screen and stops. Check that what the plugin
is handed matches what you declared, then show the owner that screen in chat
with one plain line: what the plugin does, what it is handed and why, and that
it runs with their agents' access. Ask if you should install it. `--yes` says
the owner has seen the screen and agreed, so pass it only after their yes to
this screen; asking for the tool is not that yes. Plugins you did not write
follow the 5dive-cli skill instead.

`sudo` refused? Hand the install to an agent on the box that has it, or tell
the owner plainly that the install needs an admin agent.

Run the verb with the owner's real case, not only `--help`, before you tell
them it works. Then tell them in one line: the command, and one example.

`add` registers the skill with every agent on the box and lists them under
"Registering … with existing agents" (an empty list means the box has no
agents yet). Each agent reads it from its next session. `5dive doctor` names
any agent that is missing it.

## 6. Change it

Edit the folder, bump `version`, then:

```bash
sudo 5dive plugin marketplace upgrade stock-local   # re-copy the folder
sudo 5dive plugin upgrade stock@stock-local         # install the new version
```

`upgrade` shows no install screen and does not ask. If the new version adds a
grant or does something the owner has not heard about, tell them and get their
yes before you run it.

Run `upgrade` without the first line and it answers "already at" the old
version. `sudo 5dive plugin rollback stock@stock-local` goes back one version.

## 7. Keep it in a repository (optional)

To keep the plugin or put it on other servers, put the folder in a git
repository the owner controls (commit `bin/<verb>` as executable:
`git update-index --chmod=+x`), push it, and install from there instead. The
same rule holds: run `add` without `--yes`, show the owner the screen, and pass
`--yes` only after their yes.

```bash
sudo 5dive plugin add <owner>/<repo> --yes            # GitHub, public
sudo 5dive plugin marketplace add <git-url> --as=<repo> && sudo 5dive plugin add <verb>@<repo> --yes
```

The second form takes any git URL the box can clone, such as a private
repository the box has a deploy key for. The installed name is
`<verb>@<repo name>`, whatever `marketplace.json` says, so use that in
`remove`, `disable` and `upgrade`. To publish a change: bump `version`, push,
then `marketplace upgrade <repo>` and `plugin upgrade <verb>@<repo>` on each
server. The nightly update does not move these plugins; it only reports that
a newer version exists.

## Remove

```bash
sudo 5dive plugin disable stock@stock-local   # stop it, keep the files
sudo 5dive plugin remove stock@stock-local    # every version, gone
```

Saved settings stay in `$STATE_DIR/plugin-data/<verb>/` (usually
`/var/lib/5dive/plugin-data/<verb>/`) until you delete that folder.
