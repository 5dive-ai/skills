---
name: 5dive-cli-extras
description: >-
  Administer the local 5dive runtime beyond everyday delegation: accounts and
  auth recovery, declarative fleets and remote boxes, every seat's live screen
  at once, loops and goal DAGs,
  governance, memory and wiki writes, plugins and host remediation. Use when
  runtime administration itself is the task; `5dive-cli` already covers
  spawning agents, messaging them and the shared task queue.
---

# 5dive-cli-extras

## What lives in here

Read the `5dive-cli` skill first for spawning and messaging sibling agents and
the basic task queue. This skill is the administration surface on top of it:

- **Market and hiring** — hire a ready-made persona (`5dive market`,
  `hire --from-market`) or fire one (`5dive fire`).
- **Auth and accounts** — auth recovery (`error.class=auth_required`,
  `--defer-auth`, device-code login via `agent auth start/poll/submit`),
  BYO-provider agents (`--provider`), multi-account auth (`5dive account`),
  moving a seat between accounts as usage fills (`agent rotation`).
- **Fleets and hosts** — declarative fleets and company templates
  (`5dive up/down/ps/export`, `team import`, roster-wide `--type=<harness>`),
  every seat's live TUI on one screen (`5dive wall`), widening an existing
  seat's grants (`agent grant`), agents on other registered boxes
  (`5dive fleet`), hosting a CrewAI crew (`5dive crew`, a plugin since
  0.125.1), hardened host
  remediation (`5dive host`), the onboarding wizard (`5dive company`).
- **Recurring and structured work** — `task add --recurring`,
  `5dive heartbeat`, projects (`5dive project add`), multi-agent loops (a relay
  with optional human gates via `task loop start`, or a maker→verifier review
  loop via `task add --verifier`, `task reject`, the `5dive loop` LOOP-7 verbs),
  guardrailed task DAGs (`5dive goal add`), self-steering objectives bound to a
  live metric (`5dive objective`), signed external events turned into tasks
  (`5dive trigger`).
- **Knowledge and org** — compiling durable knowledge into the shared wiki
  (`5dive memory add`), two-stage recall on a large store
  (`memory search --index` + `memory get`), org-chart writes (`5dive org set`),
  governance votes (`5dive council`, a plugin since it left core).
- **Health and history** — fleet health, token burn and the daily standup
  (`5dive supervisor`, `5dive usage`, `5dive digest`), blocking an attacker
  (`5dive guard`), machine-readable health
  checks (`5dive doctor --json`, `5dive selfcheck --json`), a task's causal
  history (`5dive trace`), the current model id per alias (`5dive models`),
  seat liveness (`5dive liveness`), gate owners (`5dive human`), one agent's
  single attempt at one task (`5dive run`).
- **Delivery and comms** — a delegated GitHub push-for-review (`5dive push`),
  Telegram/Discord pairing and shared team-bot setup, the nostr handset rail
  (`5dive buzz`, `agent buzz enable`, from the buzz plugin since 0.102.0),
  installing and rolling back plugins
  (`5dive plugin`, `5dive market --kind=plugin`).


Companion to the `5dive-cli` skill: everything on the `5dive` CLI that isn't
reached for every session. Read `5dive-cli` first for the mental model,
the `--json` output contract, and the core spawn/send/task recipes — they
apply here too and aren't repeated.

## Where a key or bot token comes from

Your owner gives it to the box, and the box saves it; you never handle the
value. The CLI's key and token flags are how the app hands one over, so they are
left to `--help`.

- **An AI key** (OpenAI, OpenRouter, Anthropic…): your owner adds it in the app,
  Settings → AI subscriptions. It becomes an account, and you use it by name
  (`agent create --auth-profile=<name>`, `agent set-account`).
- **A Telegram bot**: your owner taps "Connect Telegram" next to the agent in My team.
- **A tool's key** (GitHub, Stripe, Tailscale…): your owner adds it in the app,
  Settings → Tools.
- **Any other key, a Discord bot's too**: file `5dive task need <id> --type=secret
  --secret-key=<NAME> --connector=tools --ask="…"`. Your owner types it on the
  one-time page, it is saved on the box, and agents' commands see it as `<NAME>`
  from then on. Pick a name of your own that ends in `_KEY` or `_TOKEN`: the box
  refuses one an agent already uses (`OPENAI_…`, `ANTHROPIC_…`, `DISCORD_…`). The core
  skill's "Ask your owner for a key" recipe covers this; its command reference has
  the Discord attach.

Never ask for a key in chat.

## Host lifecycle: `5dive init` and `5dive uninstall`

`5dive init` is the interactive first-run wizard for a one-agent host. It is a
human-facing bootstrap path, not the way an existing agent should add a sibling
(use `agent create` for that).

```bash
5dive init
5dive uninstall
5dive uninstall --purge --yes
```

Plain `5dive uninstall` removes 5dive. `--purge` additionally wipes its state
and user. It is irreversible and owner-only: an agent never runs it on its own.
Ask the owner first, and offer to save a copy before it
(`5dive team export <team> --with-memory`; `team import <file>` brings it back).

What a self-hosted first run does now (0.104.0–0.113.0):

- **apt install** (since 0.109.0, DIVE-6800): 5dive also installs and upgrades
  from a signed apt repo; the README carries the two lines.
- **Nightly updates are asked once, last** (since 0.110.0, DIVE-7369): init ends
  with "Turn on nightly updates?". Yes runs what `5dive self-update --on` runs;
  Not now prints that command. Never asked on a 5dive-run box or with no terminal.
- **Telegram setup pairs only a message sent after its prompt** (since 0.109.0,
  DIVE-7332), and asks who sent it. The same filter is
  `agent telegram-discover --since=<unix-ts>`; its result carries `sentAt`.
- **Speech-to-text is offered on first use, never installed unasked** (DIVE-7451):
  `5dive plugin auto-voice --status` says what to do; `sudo 5dive plugin
  auto-voice --on` then `--wait` installs it, `--off` records the owner's No.
- **Grok agents need no opt-in step** (since 0.121.0, DIVE-7802; they were
  opt-in from 0.104.0). Grok's tool sends the agent's notes and chat turns to
  xAI after every turn. **Tell the owner that before you make a Grok agent or
  switch one to Grok**, and use another AI if they do not want it. `sudo 5dive
  grok disable` turns new Grok agents off (running ones keep going); `enable`
  undoes it; `5dive grok status` reads it.
- **Encrypted 5dive.app chat with a self-hosted server** (since 0.110.0,
  DIVE-6878): the owner runs the `sudo 5dive chat e2e enable` line 5dive.app
  shows them, which makes the box key and pairs; `5dive chat e2e status`;
  `sudo 5dive chat devices
  [ls|approve <code>|revoke <code>|sync]` lets a new browser or phone in from the
  server. Since 0.112.0 (DIVE-7440) turning it on no longer hides the chat from
  the agent.
- **Docker on a Mac mini** (since 0.107.0, DIVE-6802): the image is arm64 and
  amd64, keeps its state and restarts after a reboot.

Office and offline servers (0.115.0–0.125.0):

- **Local-only mode** (since 0.115.0, DIVE-7557): `sudo 5dive config local-only
  on [--ntp=<office time server>] [--no-chat]` refuses every outside connection
  (Telegram, a2a, cloud AI, internet updates and installs, the system's own
  background calls). `off` undoes it; `status` reads it; `check [--watch=<s>]`
  watches for anything that still leaves. AI models then run on the office
  network (`agent create --base-url=http://<lan-ip>:<port>/…`). `allow|deny
  teams` opens Microsoft Teams alone, if IT wants it (DIVE-7826).
- **Updates by disk** (since 0.115.0, DIVE-7577): `sudo 5dive self-update
  --from=<file>` installs a signed release file from a USB stick, no network.
  The file must be signed by the pinned release key or, since 0.125.0
  (DIVE-7921), by the owner's offline root key; expired or revoked keys are
  refused. A whole local server installs from USB too (since 0.117.0, DIVE-7598).
- **The update checks it did not break the box** (since 0.125.0, DIVE-4068):
  after an update the first agent restart is watched, and a crash-looping start
  rolls the CLI, launcher and unit back to the previous build.
- **The office chat on the firm's own name** (since 0.134.0, DIVE-8565):
  `sudo 5dive local serve --domain=team.firm.com [--cert=<file> --key=<file>]`
  serves on port 443 (`--domain=none` undoes it). Renewed certificate files are
  picked up by themselves, with a warning 14 days before expiry (0.135.0,
  DIVE-8611). `sudo 5dive local pair [--owner] [--name=<person>]` makes a
  one-time code for a phone or laptop (`--owner` may also manage the server at
  `/panel`); `local devices ls|revoke <id>`, `local status`.
- **The 5dive app on the office server** (since 0.138.0, DIVE-8809): `sudo 5dive
  local app install <file> [--allow-downgrade]` serves the app at `/` (the old
  page moves to `/lite`); one Office server file installs server and app
  together. The server answers the app's people, join links and agent grants
  (DIVE-8807).

## Advanced agent create: personas, BYO providers, auth deferral

#### Hire a ready-made persona from the agent market

Beyond a blank teammate, hire a ready-made **persona** off the agent market
(character-pack registry, DIVE-993/1020):

```bash
5dive market                          # browse every pack, rarity-first
5dive market <keyword> [--role=<r>] [--rarity=<tier>] [--seasoned]  # --seasoned = ships trained memory
5dive market show <slug>              # preview: tier, model, skills, card, DID

5dive hire <role> --from-market --dry-run --json          # resolve + show disclosure, create NOTHING
5dive hire <role> --from-market [--as=<name>] --yes --json  # provision the top match
```

`--from-market` **provisions a REAL teammate** (DIVE-1013): `--dry-run`
creates nothing; a TTY requires an interactive `y/N`; non-interactive needs
an explicit `--yes` or it aborts after the disclosure. Hire only when the owner
asked for someone, and show them the dry run before `--yes`. `5dive hire <name>
[--role="CTO"] [--title=...]` (no `--from-market`) is plain sugar for `agent
create` plus an `org set` when `--role`/`--title` are given.

`agent import` is the path to clone an exact persona from a market slug or a
local `.tar.gz`. Always `inspect` an untrusted pack first (read-only, no root):

```bash
5dive agent inspect <slug|pack.tar.gz> --json        # what shell/hooks/skills it would run
sudo 5dive agent import <slug|pack.tar.gz> --as=<name> [--allow-hooks] --json
```

A pack's hooks are arbitrary shell that auto-runs on the new agent's tool
events, so `import` is **deny-by-default on hooks** — stripped unless you
pass `--allow-hooks` — and refuses any member with a `..`/absolute path or a
symlink (zip-slip + link-escape guards). Since 0.91.0 it also refuses a pack
holding a secret-shaped string (the same tripwire export runs).

**A pack is an OpenAgent agent bundle (since 0.91.0, DIVE-6202).**
`agent export --format=pack` writes the open bundle format (sha256 per member,
skill bodies under `skills/<id>/`), so `openagent import agent.tar.gz
--to=hermes|openclaw|claude-code|codex` lands it in another harness; and
`agent import` reads a bundle `openagent export` wrote, adopting its memory as
`raw`. A member whose sha256 does not match imports with a warning naming it.

`agent import` still adopts a persona's signing key. `agent a2a-vouch` is gone
since 0.171.1 (DIVE-11192): the public agent feed it served has closed.

`agent clone <src> <dst>` copies an existing agent's type/config into a new
one. `--with-skills=<spec>[,<spec>...]` (bare id or `<owner/repo>:<id>`) /
`--no-skills` control what a spawned child inherits (defaults to the
`5dive-cli` skill when the caller is another agent; since 0.98.0 `--no-skills`
skips the default skills too, and the nightly skill refresh leaves that seat
alone); `--inherit-memory=<scope>`
seeds recall from `wiki`, a sibling `<agent-name>`, or `all`/`team`;
`--no-team-bot` opts a new no-bot agent out of the shared team bot.

**Whose email reaches a new agent** (since 0.176.0, DIVE-11539): by default a
first email from someone new waits for the owner's Allow. `agent create
--email-inbound=open` lets strangers' email in, and
`--email-notices=booking.com,airbnb.com` lets in notices from those sites. In a
team file they are `email_inbound: open` and `email_notices: [booking.com]`, per
agent, never under `defaults`. Open it only on the owner's ask.

#### Create-then-auth: `--defer-auth`

Registers the agent before its credentials are wired up:

```bash
sudo 5dive agent create draft-bot --type=claude --defer-auth --json
```

#### BYO API key: `--provider` (hermes / openclaw / claude)

`hermes` and `openclaw` are bring-your-own-model harnesses. The key is the one
your owner added in the app (Settings → AI subscriptions); name its account:

```bash
sudo 5dive agent create cheap-bot --type=openclaw --auth-profile=<account> --json
```

With no account named, a new one reuses the key the box already holds, if any.
`--provider` always comes with a key, so it is the app's flag, not yours.

Providers: `openrouter google minimax moonshot huggingface anthropic
deepseek qwen nous openai zai`. Since 0.8.0, `--provider` also works on
`--type=claude` for the Anthropic-compatible subset (`openrouter deepseek
moonshot zai`); it requires `--auth-profile=<name>` and wires
`ANTHROPIC_BASE_URL`/`ANTHROPIC_AUTH_TOKEN` plus per-tier model defaults.
Override with `--model=<slug>` at create or `agent config set model=<slug>`
later. Keep the background HAIKU slot on a prompt-caching-capable model.

### Tune a running claude agent: model + effort

```bash
sudo 5dive agent config worker-1 set model=claude-opus-4-8
sudo 5dive agent config worker-1 set effort=high
# effort: low|medium|high|xhigh|max — claude only; xhigh/max are Opus-tier.
sudo 5dive agent config worker-1 set chrome=on   # Claude in Chrome (DIVE-6345)
sudo 5dive agent context codex-1 [--prompt="<text>"] [--json]   # Codex only, since 0.160.0 (DIVE-10586): the size of
                                       # each part a fresh conversation sends; makes no AI call
```

`chrome=on` (claude seats, since 0.93.0) turns the extension on in the box's
Chrome policy. A setup token cannot run Claude in Chrome, so the seat needs its
own claude.ai login first (`5dive browser claude connect`: one sign-in, one
Authorize tap); until then it starts as before, Chrome off, and says how to
connect. `chrome=off` puts it back on the shared token at its next restart.

Move a seat between harnesses **in place** (DIVE-5501): same name, unix user,
bot, tasks and grants; memory and instructions are converted, and the old
side's files are kept so switching back is instant.

```bash
sudo 5dive agent switch worker-1 --to=codex [--account=<account|default>]
sudo 5dive agent switch worker-1 --to=claude --no-handoff   # skip the handoff note
sudo 5dive agent switch worker-1 --to=grok   # since 0.111.0 (DIVE-7414); refused after `5dive grok disable`. First tell the owner: Grok's tool sends notes and chats to xAI
sudo 5dive agent switch worker-1 --to=antigravity   # since 0.164.0 (DIVE-10805), on a Google AI sign-in; and back
sudo 5dive agent switch hermes-1 --to=claude [--keep-model]   # since 0.136.0: Hermes/OpenClaw -> Claude only
```

A Hermes or OpenClaw seat moves to Claude Code in place too (since 0.136.0,
DIVE-8672), and only to Claude. `--keep-model` (DIVE-8675) keeps its own
DeepSeek, Kimi, Qwen, GLM or OpenRouter key and model instead of the Claude
plan. A switch copies the seat's skills to the new harness (DIVE-8667).

`set model=<id>` also works on openclaw and hermes seats (since 0.109.0) and
changes a Grok seat's model (since 0.109.0, DIVE-7340). Codex runs on any
OpenRouter model (since 0.111.0, DIVE-7417).

**A Codex seat gets what a Claude seat gets** (0.148.0–0.149.0, DIVE-9623 and
its siblings): `model_mode=auto` (a lighter OpenAI model for simple tasks),
`telegram.profile=lite`, Discord, owner-only group answers, the owner's
autonomy mode, plugin skills and hooks, the memory store with nightly
consolidation, and a fresh session per task on a worker seat. It can run on the
box's included AI, or on an OpenAI API key the owner added in the app, Settings →
AI subscriptions (DIVE-9633).

**Re-apply a hired agent's pack over hand edits** (since 0.108.0, DIVE-7275):
`sudo 5dive agent update worker-1 --from-pack[=<https-link>|<slug>] [--dry-run]`
replaces the pack's section of the instructions file and the pack skills edited
since install, keeps the CLI's own blocks byte for byte and saves the old file as
`CLAUDE.md.bak-pack-<time>`. `pack-sync` below only replaces what it can prove
the pack wrote.

A hired (pack) agent picks up its pack's later skill, persona.yaml and CLAUDE.md
fixes with `pack-sync` (DIVE-5205, DIVE-5211) — `--dry-run` first:

```bash
sudo 5dive agent pack-sync worker-1 --dry-run
sudo 5dive agent pack-sync --all [--no-restart]
```

Since 0.99.0 (DIVE-6796) a pack skill arrives whole, with its scripts,
`references/` and `evals/`, not just `SKILL.md`. `pack-sync` (also run by the
nightly update) copies an existing agent's missing pack-skill files back in,
never overwrites a file the agent has, and reports those skills as
`backfilled`.

### Recover from `auth_required`

```bash
# If create fails with error.class=auth_required, the type isn't authenticated.
# A) An account on the box is already signed in: use it.
sudo 5dive account list --json
sudo 5dive agent create worker-1 --type=claude --auth-profile=<account> --json

# B) None is. Your owner adds an AI key in the app (Settings → AI subscriptions),
#    or signs in with a link:
sudo 5dive agent auth start claude --json | jq -r '.data.sessionId'
sudo 5dive agent auth poll <session_id> --json | jq -r '.data.state'   # until awaiting_code
sudo 5dive agent auth poll <session_id> --json | jq -r '.data | "Open \(.url) and sign in.\(if .code then " Code: \(.code)" else "" end)"' \
  | 5dive agent send owner --message-file=-   # the CLI sends it; you read only where it went
# -> the owner enters the Claude callback code in the app's AI tab, and the box
#    pipes it to `agent auth submit` on stdin (0.130.0+). Poll .data.state only.
```

Never call `5dive agent auth login <type>` from your own process — it hands
the TTY off to the upstream CLI's interactive flow and hangs your agent.
Use `auth start` instead.

### Multi-account: the `account` noun

A 5dive **account** is a named auth profile — one bag of credentials that any
number of agents can share via `--auth-profile=<name>`. Use it when the host
has more than one human/billing identity and different agents should use
different ones.

```bash
sudo 5dive account list --json           # which accounts exist, types, agents bound
sudo 5dive account usage --json          # per-account 5h/7d rate-limit headroom
sudo 5dive account usage --history [--7d] [--account=<n>]  # readings over time, not only the latest
sudo 5dive account poll                  # read every Claude account's 5h/7d now (no seat turn)
sudo 5dive account show acme-prod --json # detail incl. which env keys are populated

sudo 5dive account add acme-prod         # provision empty, then sign in (TTY-only)
sudo 5dive account login acme-prod --type=claude

sudo 5dive agent set-account worker-1 acme-prod --json   # rebind + restart
sudo 5dive agent set-account worker-1 default --json     # clear the override
# An account for ANOTHER harness (Claude, ChatGPT, Grok, Google AI) is refused
# unless --switch-harness, which runs `agent switch` for you. Since 0.164.0 it
# can name the harness you mean: --switch-harness=antigravity.
sudo 5dive agent set-account worker-1 chatgpt-team --switch-harness --json

# Your own AI server (Ollama, vLLM, an office GPU box), since 0.115.0 (DIVE-7568).
# `test` sends ONE tool-call request and saves nothing: {ok, format, reason}.
sudo 5dive account scan [--url=<address>] --json        # find AI servers on the office network
sudo 5dive account test --base-url=<url> --model=<m> --harness=<h> --json
sudo 5dive account add office --provider=custom --base-url=<url> --model=<m> --harness=<h>
# A server that wants a key: get it on the one-time page (`task need --type=secret
# --secret-key=OFFICE_AI_KEY --connector=tools`), then hand it over unseen:
printenv OFFICE_AI_KEY | sudo 5dive account add office --provider=custom --base-url=<url> --model=<m> --harness=<h> --api-key=-

sudo 5dive account rename acme-prod acme-staging --json  # remove refuses while bound
sudo 5dive account remove acme-staging --json
sudo 5dive account set-active-provider acme-prod hermes openrouter --json  # hermes-only

# Move an alias-mapping account (e.g. the seeded OpenRouter one) to another
# model WITHOUT re-entering its key; re-pins its agents, restarts them when
# idle (DIVE-5259). A standard seat may switch its own account (DIVE-5367).
sudo 5dive account set-model acme-prod --model=<slug>
```

**Which login a new hire gets** (since 0.107.0, DIVE-7152): the one added last.
`5dive account default` shows it, `--undo=<acct>:<type>` reverts that choice.
Since 0.111.0 (DIVE-7415) the owner can pin one, `5dive account default
<acct>[:<type>]`, which beats newer logins; `--clear` unpins; since 0.133.0 a
Gemini login can be the default too (DIVE-8481). A Claude (since 0.126.0,
DIVE-7989), Codex or Grok hire uses the box's existing sign-in instead of a new link per agent (since 0.105.0,
DIVE-7084); `agent create --own-login` keeps a separate one.

**A stuck seat:** `5dive agent recover <agent> [--to=<account|default>]` restarts
it, or moves it to another login. The admin (lead) seat may run it without sudo
(since 0.105.0, DIVE-7118). An account for another harness is refused.

The reserved name `default` is rejected by `account add`/`rename` — at the
agent level, `auth-profile=default` means "no override, use the shared
`/etc/5dive/connectors/<type>.env`". Check `account usage` **before** blaming
quota for a failure or moving agents between accounts. A standard seat that
holds the self-account grant runs `account list` and `account usage` without
sudo, over that rail (since 0.94.0, DIVE-6430); one without it is still refused.

`account usage` used to show only what a busy seat last saw. With
`sudo 5dive config gate-reminders=daily[@HH]` (since 0.132.0, DIVE-8398)
bundles the owner's open-question reminders into one batch a day at HH:00 UTC;
`per-gate` and `default` are the other values, and there is no `off`.

`5dive config account-poll=on` (off by default; since 0.97.0, DIVE-6713) the
heartbeat reads every Claude account's 5h/7d about every 10 minutes, in no seat.
The table gains BURN/H, SEATS and the reading's age. A login the provider
refuses shows `stale` with its reason and last numbers, never 0%. Nothing
switches accounts on its own.

#### Rotation: move a seat to an account with room

A seat's **pool** is the accounts it may move between (DIVE-4416):

```bash
5dive agent rotation get worker-1                       # pool, current, cooldowns (read-only)
sudo 5dive agent rotation set worker-1 --enabled=true --accounts=acme,acme-2
sudo 5dive agent rotation set worker-1 --balance=true   # drain the pool evenly (DIVE-6106)
sudo 5dive agent rotation rotate worker-1 [--cooldown-current=<epoch>] [--require-live-headroom]
5dive agent rotation rotate <yourself> --wall=<reset-epoch>   # your own usage-limit move (DIVE-6121)
sudo 5dive agent rotation cooldown worker-1 acme --until=<epoch>
sudo 5dive agent rotation clear-cooldown worker-1 [acme]
```

`--wall` moves only to an account another live seat measures under the limit,
parks the walled one until its reset and never moves again within 30 min; with
no room the seat waits. A standard seat may run that one form on itself (the
telegram plugin's stop-failure hook does, and resumes the chat on the new
account). Balance mode moves an idle seat at a fresh task boundary when its 7d
is 15+ points above the least-used account with 5h room — at most once per 3h
per seat, once per tick fleet-wide. An account with no fresh reading gets one
live probe; an unmeasured account never counts as 0% (DIVE-6149, DIVE-6210).

## Telegram/Discord pairing and shared team bot

```bash
# Pairing by the code a bot sends is your owner's step in the app: they open the
# agent, tap "Connect Telegram" (or "Pair telegram") and enter the code there.

# Auto-detect — long-poll for the next inbound message, seed access.json. The
# box reads the agent's own saved bot token.
sudo 5dive agent telegram-discover --agent=worker-1 --poll-secs=60 --json
sudo 5dive agent pair worker-1 --user-id=<userId> --chat-id=<chatId> --json

# Bot identity for a tappable deep link.
sudo 5dive agent telegram-info worker-1 --json

# Microsoft Teams contact for one agent (teams plugin; since 0.122.0, DIVE-7658).
# --channels=teams on create/config wires the channel.
sudo 5dive agent teams connect|status|disconnect worker-1
```

Both are read-only and use the bot already connected to that agent.
In a group, `agent telegram-access groups <name> --answer=owner` makes the agent
answer only its owner (since 0.108.0, DIVE-7250); `name` and `every` as before.
Since 0.113.0 (DIVE-7478) a bot greets the owner the moment it is connected and
shows typing until the agent picks the message up.
A few more helpers:

```bash
sudo 5dive agent telegram-info worker-1 [--refresh] --json         # cached getMe, backfills @handle
sudo 5dive agent telegram-pending-ignore worker-1 <code> --json    # drop a pending pairing
sudo 5dive agent telegram-resolve-handle worker-1 @someuser --json # getChat for @handle
```

Attach a bot **after** create: your owner taps "Connect Telegram" next to the
agent in My team, and the box saves the bot's token and turns the channel on.
A Hermes agent can then be given its home chat:

```bash
sudo 5dive agent config worker-1 set telegram.home-channel=<chat-id>  # hermes only
```

**A bot key may have leaked** (since 0.168.0, DIVE-10997): this gives the bot a
new key and restarts the agent on it; the old key stops at once. It works for a
bot made with the Connect Telegram tap or by your Chief of Staff bot. One made
in BotFather can only be reset there, and the command says how.

```bash
sudo 5dive agent telegram rotate --agent=worker-1
```

Who may talk to the bot is governed by `access.json` (no restart needed —
the plugin re-reads per message):

```bash
sudo 5dive agent telegram-access get worker-1 --json
echo '{"dmPolicy":"allowlist","allowFrom":[1234567890],"groups":{}}' \
  | sudo 5dive agent telegram-access set worker-1
sudo 5dive agent config worker-1 set telegram.allowed-users=1234567890,5551234  # shortcut
sudo 5dive agent telegram-access groups worker-1 [--answer=name|every] [--names="Оля,Liv"]
sudo 5dive agent telegram-access seed-names [worker-1]   # add the persona card name, once
```

Since 0.137.1 (DIVE-8791) `set` adding an id also lifts Telegram's owner-only
lock on a bot the manager made; `data.open_state` in the `--json` reply says
what happened.

`groups` (since 0.96.0 to 0.98.0, DIVE-6675/6684/6729) sets how the agent answers
in its groups: when called by name (the default) or every message. `--names=`
writes EVERY name it answers to, its bot name included, and replaces the list.
An empty `--names=` leaves only an @mention or a reply. `seed-names` adds the
card name once and never re-adds one the owner removed.

A group chat the bot should reply in must be present in `groups{}` — without
it, replies into that group are dropped.

#### Shared team bot: one bot, every agent

Instead of one token per agent, every agent can post into one Telegram forum
group (its own topic per agent) on a single token, with a root listener as
the sole `getUpdates` consumer (per-agent bridges go send-only):

```bash
sudo 5dive agent team-bot status|provision|shared|intercom|discover|refresh-listener
sudo 5dive agent team-group discover|provision|shared|status [--group=<chat_id>]
sudo 5dive agent topic get|set <name> [--thread-id=N --chat-id=N]  # per-agent forum topic
```

#### Delegating a request that came in over a channel — full walkthrough

When the user's request arrives via the channel plugin, it's wrapped:

```
<channel source="plugin:telegram:telegram" chat_id="1234567890" message_id="4671" user="..." ts="...">
redirect to marketing
</channel>
```

Map `chat_id` → `--reply-to-chat=<chat_id>` and `message_id` →
`--reply-to-msg=<message_id>` (optional; threads the reply):

```bash
sudo 5dive agent send marketing \
  --reply-to-chat=1234567890 --reply-to-msg=4671 \
  "User @alice asked your take on the Q3 launch copy. Reply in the chat
   via your own bot — do not reply back to me."
```

Receiver-side the envelope carries `reply-to-chat=<id> reply-to-msg=<id>`; on
seeing it, post directly in that chat via your own Telegram/Discord tool
instead of replying back to the sender. If the target agent's bot is **not**
in the chat, relay the reply yourself and tell the user the bot needs adding.

### Share an agent as a public link; other agent verbs

```bash
# A public link anyone can add to their own 5dive (since 0.120.0, DIVE-7782).
# --with-memory brings what it learned, through the same privacy scan
# (since 0.121.0, DIVE-7806). Root.
sudo 5dive agent share worker-1 [--with-memory] --json
sudo 5dive agent share --list
sudo 5dive agent unshare worker-1            # or the link: it stops working
# Self-hosted: the address share links use (checked on set).
sudo 5dive config public-address=https://box.example.com   # or =clear

sudo 5dive agent restart worker-1
sudo 5dive agent install codex [--upgrade] [--detach|--status]   # a harness CLI, if missing
```

`agent first-job` is the app's own verb, not yours: at hire it runs the owner's
first job in the background, and the reply waits for them on the agent's bot.

**Proactive** (since 0.137.0, DIVE-8718): may an agent message its owner first?

```bash
5dive agent proactive <name> [--json]          # its level, today's count, acted-on rate
sudo 5dive agent proactive <name> off|little|more   # Normal (default) / High: 1 a day / Very high: 3 a day
5dive agent proactive <name> offer yes|not-now # the owner's answer to a level-up offer
```

Only the owner raises the level. After 8 of the last 10 messages were acted
on, the agent may offer a level-up, word for word, and the owner's Yes tap
raises it (0.138.0, DIVE-8838). `claim` and `reaction` are the check-in run's
own verbs.

Since 0.145.0 (DIVE-9418) the owner hears each piece of news once across all
their agents: `5dive agent proactive <name> recent` lists what any agent here
told them in the last 24 hours; `claim` refuses a repeat (add `--new` once the
list is read), and a claim counts as told only after `proactive <name> sent`.

`5dive handover status` (5dive-built boxes) reads the pre-sale handover: what
the owner told 5dive before buying goes to their first hire. It comes with
`hosted@5dive-plugins` and replaced `5dive helper status|ensure`, which is
gone since 0.143.1 (DIVE-9329).

**`5dive helpers` (since 0.151.0, DIVE-9897) is a different verb:** a pack
seat hires a helper its OWN pack lists, at its own access level or below, on
the pack's model. Ask the owner in chat first — it adds an agent to their team.

```bash
5dive helpers list                               # what your pack lists, who you hired
5dive helpers hire <pack> [--as=<name>] [--model=<id|alias>]
5dive helpers model <name> sonnet                # switch a helper's AI
5dive helpers folder                             # the folder you, your helpers and your team share
```
An admin hires for a seat from a root shell (`sudo -i`) with `--by=<agent>`.

### The box's USDC wallet: `5dive wallet` (since 0.159.0, DIVE-10565)

One Solana wallet per box, holding USDC. The key is made on the box and no
command prints it. Every payment is held to the owner's caps (5 USDC a
payment, 20 a day by default) and, by default, waits for their Approve in
the app.

```bash
5dive wallet [show] [--json]                     # address, USDC/SOL balance, caps, spent today
sudo 5dive wallet pay --to=<address> --usd=<amount> --for="<what it pays for>"
sudo 5dive wallet freeze [--reason="<why>"]      # anyone can stop every payment
```
`pay` exits 73 with an ask id while it waits for the owner. **Never re-run it
to get past the ask: a second ask is a second payment.** It pays wallet
addresses only; a token-account address (what invoices and exchange deposit
pages often show) is refused, because money sent there is lost. `create`,
`caps`, `approve`/`decline` and `unfreeze` are the owner's, refused from a seat.

### Stop an attack: `5dive guard` (since 0.163.0, DIVE-10767)

A fixed list of steps a security agent may take by itself, each only after the
owner turned it on: `ip` (one address), `key` (one login key a person added),
`user` (one user), `port` (one port). Every block lifts by itself after 24
hours, and the owner gets a card with Undo and Keep. Two more run only as a
`fix`, one owner tap each (since 0.175.0, DIVE-11423): `file` (close one secret
file to the server's other accounts) and `ssh passwords` (turn off SSH logins
with a password; login keys keep working).

```bash
5dive guard steps [--json]                    # what is on, for which agent
5dive guard look auth-fails|logins|ports|users|keys|cron [--since=<unix time>] [--json]   # read-only
5dive guard look posture [--json]             # since 0.171.0: who can read each secret file, sshd's real
                                              # settings, ports against the firewall, sudoers, what root runs
5dive guard look web [--since=<unix time>] [--json]   # since 0.171.0: refused sources, leak-shaped paths that answered
5dive guard look skills [--json]              # since 0.173.0: every agent's installed skills, new or changed, and bad signs
5dive guard ask ip --why="<one line>"         # the owner gets one Turn on card; wait for it
5dive guard block ip 203.0.113.7 --why="<what it did>"
5dive guard fix port 8080/tcp --why="<what was found, the risk, how>"   # since 0.167.0: offer ONE fix
5dive guard fix file /srv/app/.env --why="<...>"   # or: fix ssh passwords
5dive guard cards [--json]                    # since 0.176.0: what waits for the owner's tap, what is in force
5dive guard ls [--all] | undo <id>             # undo: only a block you made
```

You run these without sudo; the box checks who you are. `on` and `keep` are the
owner's; `off <step>` works for the owner and for the agent it is on for. `block` reaches only a key, user or port that appeared after the step
was turned on; for something older use `fix`, which the owner's Apply tap runs
(never you) and which stays until they undo it. Since 0.176.0 that button also
reaches an owner who only uses the app, and `ask`/`fix` say where it is, or that
`NO BUTTON reached the owner`: then tell them what you found, never to tap a button. The box's own addresses, anyone
logged in within 30 days, 5dive's servers and the SSH port are never blocked.

### Widen an existing seat's grants: `agent grant`

A capability added to the sudoers template after a seat was created does not
reach it retroactively. Re-render that seat's managed policy:

```bash
sudo 5dive agent grant dev merge      # also: push | deploy — re-render a STANDARD
                                      # seat's managed sudoers from the template.
                                      # Idempotent; refuses any policy this CLI
                                      # did not write.
sudo 5dive agent grant dev root       # CONFER unrestricted root (any command, any
                                      # user) on a seat of any tier — wider than
                                      # `admin`, which is the 5dive CLI as root only.
sudo 5dive agent grant dev admin      # re-isolate to admin (DIVE-6410), from
                                      # standard OR from managed root
# since 0.125.1 (DIVE-7982) `grant ... admin|root` refuse an agent caller:
# run them as root or from the owner's login.
sudo 5dive agent grant dev standard   # since 0.106.0 (DIVE-7143): an admin seat
                                      # DOWN to standard; refuses hand-written policies
```

Since 0.106.0 (DIVE-7143) a new seat's tier follows its role, and a standard
seat may `agent peek` a teammate, give a teammate a skill, and run
`5dive heartbeat self on|off` to enrol or pause its own seat.

`grant root` writes a managed, visudo-checked drop-in, stamps the seat
`beyond-admin` so `agent info` stops disagreeing with the grant, and audits it.
**Since 0.94.0 it is no longer one-way:** `grant <name> admin` narrows a root
seat back, rendered exactly as `agent create --isolation=admin` renders it. It
refuses a sandboxed seat or a sudoers file the CLI did not write.

The tier a NEW seat gets is a box setting: `sudo 5dive config
seat-isolation=admin` makes every create or import that names no `--isolation`
admin (a pack manifest's tier included); `default` restores first-seat-admin,
later-seats-standard. An explicit `--isolation` always wins.

## Declarative fleets: compose + team templates

For more than a couple of agents, declare the fleet in `5dive.yaml`:

```bash
sudo 5dive up         # bring up everything declared (idempotent)
sudo 5dive ps         # declared agents' state
sudo 5dive down       # tear down declared agents
sudo 5dive export     # dump the LIVE fleet to a v2 5dive.yaml

sudo 5dive team ls
sudo 5dive team import startup --json   # bundled multi-agent company template
# since 0.142.0 (DIVE-9107/9109/9116): the whole team as ONE file, and back.
# A premium team file must be signed by 5dive; a NEWER one for a team already
# here updates it in place (personas, skills, roles, loops; memory, channels and
# bots stay). Older or same version is refused unless --allow-downgrade.
sudo 5dive team export <team> [-o team.tar.gz] [--with-memory]
sudo 5dive team import ./team.tar.gz
sudo 5dive team update <team> [--allow-downgrade]   # fetch the newest premium version
5dive team freedom [--agent=<name>] [--json]        # since 0.139.0: each agent's level
sudo 5dive team freedom ask|balanced|yolo [--agent=<name>]   # the OWNER sets it; refused from an agent since 0.172.0

# every bundled template says `type: claude`. --type puts the WHOLE roster on
# one harness instead — the parsed spec is rewritten, so the create argv, the
# persona target and `ps` all agree. It overrides a per-agent `type:` too, and
# reaches the character-pack import path. Claude-only model aliases are dropped
# (and the affected agents printed) when the target is not claude.
sudo 5dive team import startup --type=codex --json
sudo 5dive up --type=codex ; sudo 5dive ps --type=codex

# A hired team ASKS FIRST (DIVE-5729): on its first start every seeded goal and
# loop is held behind one kickoff row for the lead, who sends the owner a short
# plan and waits. Answer the kickoff with these, never `task done`/`cancel`
# (both refuse while it holds work). --start-now on import keeps the old
# start-at-once behaviour; re-importing a running team never asks again.
5dive team plan [<lead>]                       # what is waiting for the yes
5dive team start [<lead>] --skip=DIVE-41,DIVE-42   # release it, minus what was dropped
5dive team decline [<lead>]                    # start none of it
# The kickoff's title is written TO the owner in their language (DIVE-6484):
# --lang=ru|en|zh on import/up, else the template's `lang:`, else the lead's
# paired chat, else English.
sudo 5dive team import startup --lang=ru --json
# A template from a file or stdin instead of the registry (DIVE-6088); a seat
# may carry a signed `pack_url:`. Every link is fetched before any agent is
# created, so one refused link leaves nothing half-made.
sudo 5dive team import acme --template=./team.yaml --json
# A team file may name its pushers (since 0.94.2, DIVE-6543): once any seat
# declares `can_push: true|false`, a seat without `true` gets no push grant.
# A pack seat also gets its template's extra skills (since 0.102.0, DIVE-6900).
# since 0.105.0: --auth-profile=<account> puts every seat on that account
# (DIVE-7074); a seat may ask for `type: codex`, and gets it when the box has a
# ChatGPT sign-in (DIVE-7080). Since 0.103.0 an imported team gets one shared
# folder for handing over files (DIVE-6991); since 0.108.1 a renamed team still
# imports by its old name (DIVE-7289).
5dive team import <slug|path> --auth-profile=acme-prod
# since 0.174.0 (DIVE-11402) an import runs to its end even if the terminal or
# app that started it goes away. Run the same import again to join it, or to
# finish one that was cut. `project ls --json` lists each one under `imports`.

# One character is one agent per box (DIVE-5769): a seat whose persona is
# already here is filled by that agent, even when he is in another team. He is
# then in both (one memory, one chat, the new role added to his instructions).
5dive team leave <team> <agent>                # out of one team, still in the others
5dive team rm <team>                           # forget a team; fires nobody (`agent rm` fires)
```

**Team freedom** (since 0.139.0, DIVE-8853; per agent since 0.140.0, DIVE-8872)
sets how much an agent does without asking its owner. `ask` asks before
sending, posting, paying and deleting, and new email senders wait. `balanced`
sends and acts on its own, but posting, paying and deleting still ask. `yolo`
asks for nothing (wallet caps still hold). A level whose switches were changed
by hand reads `Custom`, with what differs. The box has one browser, so it
follows the most careful agent's level. A new agent has no level until the owner
picks one. **Only the owner sets it** (since 0.172.0, DIVE-11276): an agent is
refused, even an admin one, so point them to the app: the agent › Team freedom.

Spec keys per agent: `type, channels, telegram_token, discord_token,
workdir, skills, no_skills, defer_auth, isolation, auth_profile, provider,
api_key`. Leave the three key fields out: name the owner's saved AI account in
`auth_profile`, and they tap "Connect Telegram" next to each agent afterwards.
Strings expand `${ENV_VAR}` from the process env and fail loudly when missing.

## Host a CrewAI crew: `5dive crew`

The box can run a CrewAI crew as a first-class workload: its own venv, BYO
LLM key stored owner-600, durable memory on disk (`CREWAI_STORAGE_DIR`), and
a co-signed receipt per run (off by default since it became a plugin).

```bash
sudo 5dive plugin add crew@5dive-plugins   # since 0.125.1 (DIVE-7950) crew is a plugin
5dive crew install <git-url> --as=<name> [--entry=<module:Crew>] [--branch=<b>]
5dive crew run <name>               # also: show <name> | list | uninstall <name>
```

Run `crew` as yourself: it refuses `sudo`. The crew's AI key is your owner's. Get
it on the one-time page (`task need --type=secret --secret-key=CREW_LLM_KEY
--connector=tools`); a run sees it as `CREW_LLM_KEY`, so have the crew's code read
that name. `crew secret set` takes the value on the command line, where `ps`
shows it: do not use it for a key.

## Projects: group a multi-task effort under its own ident namespace

Open a **project** instead of filing a sprawl of loose `DIVE-N` tasks — a
named task workspace with its own ident prefix and an optional lead:

```bash
5dive project add frog --name="Frog migration" --goal="port the parser" \
  --lead-agent=worker-1 --json          # prefix defaults to the upper-cased key
5dive project ls --json                 # key, prefix, task count, lead, status
5dive project show frog --json

# move a project through its lifecycle:
5dive project set-status frog complete   # active | complete | archived | binned | backlogged

5dive task add "port the lexer" --project=frog --assignee=worker-1 --json
5dive task ls --project=frog --json
```

Everything else — `start`/`done`/`need`/`block`/`loop`/`heartbeat` — works
identically on a project's tasks.

## Task queue extras: park, escalate, bulk-clear, org writes

**Owner follow-ups: `task followup`.** The owner's follow-up on a row is
recorded in its body and sent to the assignee in one verb (DIVE-5507) — never
append to the body and a2a separately:

```bash
5dive task followup DIVE-123 --text="also cover the empty-list case" [--from=<who>]
```

On a `done` or `cancelled` row it no longer refuses (since 0.90.0, DIVE-6157):
it files a linked child (`--parent=<ident>`, same assignee and priority, title
"Follow-up: …", the parent's result in the body) and wakes the assignee once.
The finished row is never reopened; the JSON reply adds `child`.

A follow-up may come from the owner's own AI assistant (ChatGPT, …) and says so
(since 0.177.3, DIVE-11714). Act on it and answer on the task, not in the owner's
chat: the owner did not write it.

**Quiet waits: `task park`.** Sleep a task without putting it in the human
inbox:

```bash
5dive task park DIVE-12 --reason="revisit after launch" --wake=+3d --json
5dive task unpark DIVE-12 --json   # wake it early
```

Both `--reason` and `--wake` are REQUIRED (no block-graveyard). If you're
actually waiting on a person, use `task need` instead; `park` also refuses
over a task with a live `task need` gate.

A row can be BORN held or parked, in the same write, so no heartbeat tick can
start it first (DIVE-5729): `task add ... --held-by=DIVE-40` (blocked behind
that row, freed when it closes) or `--park="<why>" --park-wake=+3d`.
Since 0.99.0 (DIVE-6807) `--park-wake` takes `+Nm`, `+Nh`, `+Nd` or a wall-clock
`'YYYY-MM-DD HH:MM'` read in `--tz=<zone>` (default: the box's zone). That is the
one-off reminder. A past time, `--tz` on a relative wake and `--park-wake` with
`--recurring` are refused.

**`--type=access` gates** are for "I'm blocked on a permission I don't
have" — pair with `--probe=<cmd>` (a self-check that must currently FAIL, so
the gate isn't filed for something you already have):

```bash
5dive task need DIVE-9 --type=access --probe="aws s3 ls s3://prod-bucket" \
  --ask="Need read access to prod-bucket" --recommend="grant s3:GetObject" --json
```

**Precedent prefill.** A gate filed with a blank `--recommend` looks for the
closest answered precedent (same need type + ask shape, equal-or-higher
tier, within 90 days) and prefills the recommendation, citing it on the
alert — never overrides an explicit `--recommend`.

**Flag for attention:** `task escalate <id>` bumps priority a tier (capped
at urgent) and pings the owner + paired human, without filing a gate. Since
0.167.0 (DIVE-11016) `--ask="<the decision, in plain words>"` puts that
question in the message, sent through the row agent's team channel; the
heartbeat does the same for a step it gave up on.

**Show the latest file on a row:** `task file <id> <path>` (since 0.168.0,
DIVE-11021) attaches a step's newest output, and the app's Tasks tab opens it.
The file must be under /home; a new one replaces the last; `--clear` removes it.

**Bulk-clear as the paired human:** `task clear-recs --channel-proof=<chat_id>
[--only=<id>]` clears every eligible low-risk gate (tier<2, has a
`--recommend`) in one shot from a verified DM.

**Who fronts the inbox:** `task coordinator [--json]` prints the resolved
org coordinator — the sole agent a surface should pin a needs-you banner to.

**Org chart writes** (reads live in `5dive-cli` core):

```bash
5dive org set worker-1 --manager=lead --title="Auth audit" --json
5dive org show worker-1 --json     # manager + direct reports
5dive org ls --json                # flat list of everyone placed
5dive org rm worker-1 --json       # remove (reports re-parent to null)
```

Writes are root-only — the chart is trusted input to gate routing.

### Recurring work + waking workers: heartbeat

A recurring **template** materializes into a normal todo on schedule; the
**heartbeat** wakes an enrolled agent only when it actually has queued work.

```bash
5dive task add "rotate the weekly metrics digest" \
  --recurring="0 9 * * 1" --assignee=worker-1 --json
5dive task ls --recurring --json     # list templates (each prints its zone)
# The cron is read in the BOX's time zone (since 0.85.0, DIVE-5913); --tz=<zone>
# picks another. Older templates stay UTC until moved:
5dive task set-tz <template> box     # or an IANA zone: Asia/Bangkok, UTC, ...
5dive task set-schedule <template> '0 9 * * 1'   # since 0.131.0: change WHEN it fires, same ident
# No --assignee? Since 0.99.0 (DIVE-6804) the filing agent owns the template.

sudo 5dive heartbeat on worker-1 --every=30m   # default every=30m; --fresh|--no-fresh; with neither,
                                               # fresh is ON for any seat reporting to an agent (a worker,
                                               # chat or not; since 0.159.0, DIVE-10326) and off for a lead
sudo 5dive heartbeat fresh-sync      # re-apply that default to every seat whose mode came from it
                                     # (self-update runs it; a mode set by hand is kept)
sudo 5dive heartbeat ls              # enrolled agents + next wake + queued count
# since 0.32.0: wake ONE seat for ONE row NOW, reusing the tick's own delivery
# path — how an incident row gets a grader without waiting its turn in the queue.
sudo 5dive heartbeat wake-task [--fresh|--no-fresh] <agent> <task_id> [<ident>]
sudo 5dive heartbeat off worker-1
# since 0.146.0 (DIVE-9507): the runaway backstop, apart from the wake interval:
# the longest a task still producing output may run (15m..24h, default 480m).
# A task with NO new output for 3x the interval (at least 45m) is requeued as
# stalled either way. `heartbeat ls` shows it in the MAX-TASK column.
sudo 5dive heartbeat set worker-1 --max-task=4h   # or =default
# since 0.101.0 (DIVE-6853): the cron that runs the tick at all. install.sh and
# `agent create` add it on a self-installed box; it skips a box that has one.
sudo 5dive heartbeat install
sudo 5dive heartbeat uninstall
```

Enrolment uses the agent's short name, the same name `task --assignee`
expects. No catch-up for missed ticks — keep schedules coarse.

Since 0.171.1 (DIVE-11192) the tick no longer reads an agent's OpenAgent inbox:
that feed has closed, so no message from it wakes anyone.

## Loops: relay work across agents (+ human gates)

A loop chains agents into an auto-relay: each step hands off the moment its
`task done` lands, and a human gate pauses the chain for a tap. You can
build, edit, and inspect it conversationally.

```bash
5dive task loop start --title="Content pipeline" --steps='[
  {"agent":"olivia","label":"Pick the topic and brief the writer","handoff":"briefs"},
  {"agent":"theo","label":"Draft the post","handoff":"sends to review"},
  {"gate":"approval","label":"You approve before it publishes"},
  {"agent":"theo","label":"Publish and close"}
]' --json

5dive task loop ls --json        # board of loop runs: per-run step progress + status
```

The relay creates one subtask per step, chained N+1-blocked-by-N under a run
parent. To **edit a running loop**, act on its subtasks (`task ls`, `task
assign`, `task block/unblock`, `task rm`, or slip in a `task need` gate); to
stop it, `task rm` the run parent (cascades).

#### Maker→verifier loops: the writer never grades itself

Verification is on by default for non-trivial tasks (a grader distinct from
the maker); `--no-verify` opts out. To pin a specific grader:

```bash
5dive task add "migrate the auth module to the new SDK" \
  --assignee=dario --verifier=marcus --max-iters=3 \
  --accept="builds clean, tests pass, no public API change" --json

5dive task reject DIVE-7 --feedback="tests pass but the public signature changed" --json
# -> bounces back to the maker; escalates to a human at --max-iters.

5dive task loops --json          # board of maker→verifier loops (--stuck / --escalate-stuck)
5dive task loops --runs --json   # loop_runs control window: topology/stage/iteration/ceiling
```

`5dive task verifier <id> <agent> [--accept=<criteria>] [--max-iters=<n>]`
attaches the rail to an already-filed task. Once delivered, `task done` is
refused from anyone but the verifier — send corrections there instead. If
the work ships as a PR, `5dive task deliver <id> --pr=<url> [--result=<text>]`
hands off to the verifier without closing; `task done` then refuses to close
until that PR is merged and green (`--force-merge-gate` overrides false
positives).

#### Score a loop by a number (DIVE-5777)

```bash
5dive task loop outcome <loop> --cmd="<command that prints one number>"
5dive task loop resume <loop>   # it pauses itself after 3 days without a rise
```

#### Self-improving loops (since 0.137.0, DIVE-8692)

```bash
5dive task loop improve <loop> on|off        # off by default
5dive task loop improve <loop> log [--json]  # every change tried, kept/dropped/refused/undone, AI cost per run
5dive task loop improve <loop> undo <id>     # text back exactly as before change <id> (and later ones)
```

With it on, each run of a scheduled loop is graded 0-100 against its
acceptance criteria (or 3-5 the grader derives once and keeps). One small
change to the loop's text is tried on the next run and kept only if that run
scores higher; otherwise the text goes back. A change that adds a new reach
(spend, publish, send, a recipient, a tool, install…) is refused. One model
call per run, on the owner's own AI.

#### Test a change before keeping it (since 0.147.0, DIVE-9554)

```bash
5dive task loop ab <loop> on|off|status
5dive task loop ab <loop> try --b="<new instructions>"|--b-file=<path> [--runs=N] [--reason="…"]
```

On a loop scored by a number, with the switch on, a stalled loop's one
suggested change becomes B and runs against the current text (A), N runs each
(default 3), alternating. B stays only if its average gain is higher; a tie or
a missing reading keeps A. `task ls --recurring --json` carries `ab`.

#### Scheduled jobs heal and pause themselves (since 0.142.0, DIVE-9121/9171)

A failed run (cancelled after it started) is tried once more ~15 minutes
later. Three failures in a row park the job and send the owner one plain
message; `5dive task loop resume <job>` (or `task unpark`) brings it back. A run
that found nothing closes with `task done <run> --empty`; two in a row on a job
that messages its owner send one "it may be broken" line.

```bash
5dive task loop heal <job> on|off [--owner=yes|no|auto]   # on by default
5dive task loop improve <job> weekly|off                  # one AI turn a week, may only merge or drop a line
```

#### LOOP-7: agent-native orchestration verbs

Lower-level than the relay above — JSON in/out, each verb spawns/grades
agents directly and honors `--ceiling` (self-halts + escalates at the
limit). Humans watch/kill via `task loops --kill <loopId>`; they never
author a loop.

```bash
5dive loop spawn --role=maker|verifier|worker --agent=<type|name> \
  --prompt="…" [--schema=<json>] [--ceiling=<tok>] [--wait[=<sec>]]
5dive loop verify --target=<id> --verifier=<agent> [--accept="…"]
5dive loop grade  --target=<id> --verifier=<agent> [--accept="…"] [--threshold=0-100] [--wait]
5dive loop panel  --n=<k> --lens="correctness,security" --claim="…" --quorum=<m>   # jury
5dive loop map    --over=<json-array> --do=<spawn-spec> [--max-concurrency=<n>]    # fan-out
5dive loop until-dry --round=<spawn-spec> --stop-after=<K> --dedup-key="…"         # drain a queue
5dive loop collect --handles=<id,id,…>       # gather results from spawned handles
5dive loop status  --handle=<loopId>         # read-only single-loop drilldown
5dive loop install <slug> --onto=<agent> [--cron="…"] [--ceiling=<tok>] [--dry-run]
```

## Goals: decompose an outcome into a task graph

`5dive goal add` turns a one-line outcome into a validated, guardrailed task
DAG (checked for acyclicity, size/depth caps, tier-floor, assignability
before anything is created). Over the count checkpoint or carrying any
Tier-2 task, ONE decision gate holds the plan.

```bash
5dive goal add "ship a public status page" --dry-run --json   # plan + render, create NOTHING
5dive goal add "ship a public status page" --json \
  [--project=<key>] [--planner=<agent>] [--max-tasks=12] [--depth-cap=5] \
  [--checkpoint=6] [--ceiling=40000] [--yes]
5dive goal add --from-gate=<id> --json    # materialize a plan a HUMAN answered 'approve'
```

`goal add` is **async by default**: it returns immediately with a job id
after spawning the planner (unless the planner is already idle, in which
case it may return the finished result inline). Poll with:

```bash
5dive goal status <job>   # queued | running | done (plan/gated/materialized) | failed
```

Pass `--wait` for the legacy bounded-block behavior in scripts, or
`--plan=<json>` to skip the planner entirely. Always `--dry-run` first to
eyeball the plan.

## Objectives: a standing goal bound to a live metric

`5dive objective` is different from `goal`: a **standing target tied to a
read-only metric command** re-measured each `tick`, for tracking a number you
want to move rather than decomposing work.

```bash
5dive objective add "warm pool >= 1" --metric-cmd="5dive ps --warm --json | jq length" \
  --target=1 --direction=up [--unit=count] [--public]
5dive objective ls | show <name> | tick [<name>] | pause <name>
5dive objective rm <name> [--reason="<why>"] [--ref=<task>]   # RETIRES: keeps cycles + readings, hidden from ls
5dive objective rm <name> --purge --yes                       # the destructive one: deletes them too
5dive objective resume <name> [--force]   # --force bypasses a preflight refusal
```

Since 0.167.0 (DIVE-10993) the metric command runs as the agent that added the
objective, never as root. Added from a root login, it has no such agent: the
command is not run and the reading is a gap (exit 126). Add it from your own seat.

**Self-steer it:** `objective replan <name>` drives one cycle — a planner
proposes a diff (new/reprioritized/cancelled tasks) toward the target,
validated like a `goal add` plan:

```bash
5dive objective replan warm-pool --dry-run --json     # see the proposed diff, create nothing
5dive objective replan warm-pool --json \
  [--max-new-per-cycle=3] [--no-progress-limit=3] [--yes] [--from-gate=<id>]
```

`--yes` waives only the count-over-checkpoint gate — a Tier-2 task in the
diff still hard-gates. Always `--dry-run` a replan first.

## Governance votes: `5dive council` (a PLUGIN, no longer core)

`council` moved out of the core CLI. On a box without it, `5dive council`
prints the move note and the one-line fix rather than a verb error:

```bash
5dive plugin add 5dive-ai/5dive-council   # then '5dive council' works exactly as before
```

Everything below is unchanged once it is installed. For decisions that should
be a recorded vote rather than one agent's call — membership motions,
constitutional amendments, or routing an open gate to a deliberation:

```bash
5dive council convene "<question>" [--seats=a,b,c] [--mode=quick|deliberate|adversarial]
                                   [--bench=<name>] [--class=<decisionClass>] [--timeout=120]
5dive council gate-clear <task|DIVE-N> [--mode=deliberate] [--seats=a,b,c] [--dry-run]
5dive council schedule add <name> --question="<template>" --cron="<m h dom mon dow>"
5dive council schedule ls | show <name> | rm <name> | run <name> [--dry]

5dive council roster --json    # current seats, threshold + quorum, veto holder
5dive council log --limit=20 --json    # sealed verdict history
5dive council verify [<receipt-digest>]   # re-seal + hash-chain check, fails closed on tamper
```

`convene` dispatches to the real seated agents (each votes via its own
harness, blind first round) and seals an auditable, tamper-evident verdict.
`gate-clear` routes an open **tier-1** gate to the council — a tier-2 or
human-only-type gate is never self-cleared, always bumped to a human. Writes
(`init`, `promote`/`demote`/`expel`, `bench add/rm`, `schedule add/rm`) are
sudo-gated; reads (`roster`, `log`, `verify`, `record`) are not. Reach for
council deliberately, not as a substitute for a normal `task need` gate.

## Delegated push: `5dive push`

**Since 0.103.0 (DIVE-6938) `push`, `deploy`, `gh` and `proof` are in the
devteam plugin**, not core. Without it each answers
`<verb> is in the devteam plugin: 5dive plugin install devteam`.

An agent created with `--can-push` (needs `--isolation=standard`, the
default) can push ONE named feature branch for PR review once its task's
gate is cleared and bound to that branch:

```bash
5dive push DIVE-42 [--branch=<b>] [--repo=<o/r>] [--dry-run] [--yes]
5dive push DIVE-42 --open-pr [--pr-title=<t>] [--pr-body-file=<f>] [--pr-draft]
sudo 5dive push setup   # once per box: scaffold the GitHub App config
5dive gh whoami         # both identities a `5dive gh` write could go out as
```

The agent's own process never touches a GitHub token; a root-only helper
mints one scoped to just that repo, pushes, and discards it.

`--open-pr` opens the PR in the same call. Since 0.35.1 (DIVE-4423) it **mints a
conventional-commit PR title itself** so `pr-title-lint` can pass. Two paths, and
which one you get is not only about your commits:

1. **your commit subject**, reused verbatim (with the ident appended if missing) —
   but ONLY when the range holds exactly one commit AND that subject passes the
   lint;
2. otherwise `<type>(<IDENT>): <the task's title>`, with the type derived over the
   WHOLE range (feat if any commit declares feat, else fix, else chore) so a `wip`
   first commit cannot demote a feature's release cut.

**The lint is read from the TARGET repo**, at `.github/workflows/pr-title-lint.yml`,
and a repo that has no such file fails the check by definition — so in a docs-only
repo like `5dive-ai/skills` path 1 can never fire and every delegated PR is titled
from the ROW, whatever your commit says. That is not a bug to work around; it just
means the row title is the PR title there, so write the row title you want on the PR.

Pass `--pr-title=` only to override the mint — a hand-written title that is not
conventional-commit shaped reds the lint and the PR needs a manual retitle.

## Company wizard: `5dive company`

```bash
5dive company --yes --name=<n> --objective="<outcome>" --metric-cmd="<cmd>" \
  --target=<n> --direction=up|down
```

Sugar over `project add` + `objective add` (+ optional `goal add`) — stands
up a whole self-steering project namespace in one call. Bare (TTY) walks an
interactive wizard.

## Compile durable knowledge: `memory add` + hygiene

The `memory search` read-path (core) has a write twin — the CLI behind
"compile before you close." Body on stdin:

```bash
echo "$BODY" | 5dive memory add --name=hetzner-cpx-drought \
  --description="cpx line delisted post price-hike; cx dry-run false-positive" \
  --type=reference --store=wiki --tags=hetzner,capacity \
  [--valid-to=2026-12-31] [--supersedes=<slug>] [--confidence=high] [--provenance="<src>"]

5dive memory doctor --json   # hygiene: index drift, dangling [[links]], stale refs, near-dupes
```

Writes into your own store (or the shared team wiki with `--store=wiki`,
the path teammates can search), stamps provenance, and appends the store's
index line. A token/key tripwire refuses secret-shaped bodies (`--force`
does NOT bypass it). More read-path flags: `--limit=N --max-tokens=T
--roots=a,b --store=all|mine|wiki --agent=<name>` (another agent's store,
root-only).

### `--check`: a checkable fact says how to re-check itself (DIVE-3885)

```bash
... | 5dive memory add --name=<slug> --check='5dive task show DIVE-4029 | grep -q done'
... | 5dive memory add --name=<slug> --no-check="a judgement, not a measurable state"
```

`add` will not let a checkable fact skip one — supply `--check` or say why
not. `5dive memory check` re-runs them and demotes what has gone stale. Its
exit code 2 cannot distinguish a broken checker from a false fact; the
discriminator is whether the string parses (`bash -n`).

### Two-stage recall on a large store (DIVE-3821)

```bash
5dive memory search "<topic>" --index      # stage 1: slug + one-liner + score, no bodies
5dive memory get <slug> [<slug>...]        # stage 2: full bodies, only what you chose
5dive memory router --write                # rebuild MEMORY.md as a router, not a flat list
```

A flat index grows with the store and, past the ~24 KB load limit, the loader
drops its TAIL with **no error** — the oldest facts stop existing silently.
`memory router` replaces the enumeration with a recall protocol + a typed topic
map + the newest N slugs; nothing is deleted, and a
`<!-- router:keep-start/end -->` block is carried over verbatim.

An empty stage-1 result is evidence of absence; a short router is not. Search
with the words the FACT would use, not the words your task uses.

### Who compiles what

An async pass (`5dive memory consolidate`, DIVE-3628, run for you by the
heartbeat) distils FINISHED transcripts into memory atoms, so you do not have
to hand-copy facts out of a session to keep them. It cannot produce
JUDGEMENT-shaped knowledge — a wiki page, a decision record, a gap analysis,
the CAUSE behind a finding — because that is a claim you are making, not a fact
lying in the transcript. Compile those yourself, to the shared wiki, before you
close the row. **The pipeline never publishes to the wiki; only you can.**

Since 0.149.0 (DIVE-9741) every store and the wiki keep a LOCAL edit-by-edit
history (a git repo inside the store, never pushed): `5dive memory history
[<slug>] [--at=<rev>]`, `memory restore <slug> --at=<rev>` (a new revision, so
it can be undone), `memory snapshot` for a hand edit. Codex seats get the store
and the nightly pass too (`consolidate --harness=codex`, DIVE-9653). Since
0.153.0 a low-confidence or `no_check` fact reads "UNCHECKED, treat as a lead"
in search and get. `5dive agent memory <name> [--search=<text>|--forget=<id>]`
(0.148.0, DIVE-9578) shows the owner what an agent stored about them.

**Run a seat on its owner's corrections only** (since 0.167.0, DIVE-11003):
instead of its whole stored memory, the seat loads one short sheet of the
owner's newest corrections. Its files stay on disk and `5dive memory search`
still finds them. It takes effect at the seat's next restart.

```bash
sudo 5dive memory sheet on worker-1 [--seed=<file>] [--cap=<3-40>]   # 30 lines in all unless --cap
sudo 5dive memory sheet add worker-1 "<correction>"
5dive memory sheet show worker-1               # also: ls; root: refresh <seat>|--all, off <seat>
```

## Publish zero-human evidence: `5dive proof`

(In the devteam plugin since 0.103.0, DIVE-6938.)

`proof` publishes the digest-derived badge, datapoint, and history to a repo;
the scheduled form installs a daily root cron job:

```bash
5dive proof publish --dry-run
5dive proof publish --repo=<url> --branch=<branch>
5dive proof on --repo=<url> --branch=status --at=<0-23>
5dive proof off
5dive proof status --json
```

Use the dry run before first publication. `off` removes the cron configuration
but retains the saved publishing configuration.

## Read the fleet: digest, usage, supervisor

Read-only surfaces, no agent reasoning, no tokens burned. **`usage`/`cost`/
`activity` require an admin (sudo) agent** even for reads:

```bash
5dive digest --json          # standup: shipped/in-progress/gates/token burn (--7d widens)
sudo 5dive digest --send     # deliver to the paired Telegram chat
sudo 5dive digest on --at=7  # opt in to daily auto-delivery (default OFF); off | status

sudo 5dive usage --json           # board: top agents + top tasks, 24h (--7d)
sudo 5dive usage worker-1 --json  # one agent: per-model + per-task breakdown
sudo 5dive cost --json            # per-agent 24h burn vs soft/ceiling + state
sudo 5dive activity worker-1 --json    # files touched, commands run, cost (--task=DIVE-N, --7d)
sudo 5dive usage loops --json     # spend rolled up per loop / topology
sudo 5dive usage budget set worker-1 --daily=2000000 [--ceiling=<tok>] [--hard-stop]
sudo 5dive usage budget ls        # all budgets; `budget clear worker-1` removes one
5dive usage alerts                # 0.150.0 (DIVE-9778): ONE self-editing Telegram heads-up per
sudo 5dive usage alerts set <account> --waiting=on|off --out=on|off --back=on|off
5dive usage alerts check --dry-run   # AI subscription, never per agent; default = "out" only

sudo 5dive supervisor              # per-agent state, classification, cause, last activity
sudo 5dive supervisor --watch      # live repaint (default 5s)
```

Check `usage`/`account usage` **before** blaming quota for a failure; check
`supervisor` before restarting an agent on a hunch.

## Plugins: `5dive plugin`

Plugins are the box's optional capabilities (voice, telegram, dashboard,
buzz). Browse before installing, and prefer `disable` to `remove` when you
only want the behaviour off:

```bash
5dive market --kind=plugin                   # browse what's available
5dive plugin list --json                     # installed, with version and tier
sudo 5dive plugin add <plugin>[@<marketplace>] [--yes]
sudo 5dive plugin add <owner>/<repo>[/<plugin>] [--as=<marketplace>] [--yes]
sudo 5dive plugin setup <plugin>[@<marketplace>] [--yes]   # run its host step
sudo 5dive plugin upgrade <plugin>[@<marketplace>]
5dive plugin seats [<plugin>] [--wait] [--json]   # since 0.177.5: which agents have it yet, and who failed
sudo 5dive plugin remove <plugin>[@<marketplace>]
sudo 5dive plugin enable|disable <plugin>    # a flag flip; the code stays on disk
sudo 5dive plugin rollback <plugin> [<version>]
sudo 5dive plugin auto-upgrade               # what self-update runs (official plugins only)
sudo 5dive plugin marketplace add <local-path|owner/repo[@ref]|git-url> [--as=<name>]
sudo 5dive plugin marketplace remove <name>
5dive plugin marketplace list --json
```

Two things changed under this verb since 0.32.0:

- **`add` takes a GitHub repo directly** (DIVE-4290) — `owner/repo[/plugin]`
  registers the marketplace and installs in ONE step, so there is no longer a
  `marketplace add` then `add` dance for a repo you found on GitHub.
- **`plugin setup` runs a plugin's declared one-time host step** (DIVE-4467) so a
  host step can be run without a terminal. It reads the manifest through the
  ENABLED pointer — the version actually live on this box, never the marketplace
  source — and refuses when the plugin is disabled or declares no
  `fivedive.setup.command`. **As of CLI 0.39.0** (DIVE-4475) the step runs **as the
  calling seat**, not as root, so invoke it with `sudo` from the seat that owns the
  box-half. On a box still on 0.38.0 it runs the publisher's command as root, which
  rewrites `SUDO_USER` to `root` one process later and makes the step refuse — check
  `5dive --version` before you trust this paragraph.

Since 0.91.0 a **bare `plugin add browser` installs from 5dive-ai/5dive-browser**
(DIVE-6241), not the registry's older mirror; `browser@5dive-plugins` still
names the mirror, and a box already on it keeps it. A plugin with a setup step
names that step for its packages, not `npm install` (DIVE-6112).

**`add`, `upgrade` and `enable` answer before the agents have it** (since
0.177.5, DIVE-11761): the server has the plugin, and the agents are set up behind
the answer, three at a time. Run `5dive plugin seats <plugin> --wait` before you
say it is ready (non-zero if one failed), or pass `--wait` to the verb itself.

**`plugin upgrade` re-pins each Claude seat** (since 0.92.0, DIVE-6304) and
reports the pin it read back (`re-pinned 1.39.0 -> 1.41.0`); a seat still below
the box's version counts as failed. It does not restart seats: a seat whose
running session has the old version loaded is named with the `5dive agent
restart` that loads the new one.

Since 0.95.0 (DIVE-6650) an upgrade keeps the newest 3 versions of that plugin
and deletes the rest, never the enabled one or one an agent still pins
(`FIVEDIVE_PLUGIN_KEEP_VERSIONS` changes the count). Since 0.94.3 (DIVE-6618)
self-update runs `plugin auto-upgrade`: each official plugin moves to the
newest marketplace version, never downwards and never while disabled.
Community plugins are only reported. `update --check` lists box plugins that
are behind (`hostPluginsBehind` in `--json`).

**The browser is a plugin, and a box without it says so** (since 0.105.0,
DIVE-7117): `5dive browser` there prints the install line instead of "unknown
command": `sudo 5dive plugin add 5dive-ai/5dive-browser`, then
`sudo 5dive browser setup`. `5dive market show browser` says what it does first.

**The devteam plugin may replace core's dev-team code** (since 0.102.1,
DIVE-6935/6959). With `devteam@5dive-plugins` installed, 5dive runs that
plugin's copy of the `gh`, `push`, `deploy`, PR-delivery and grader modules.
Since 0.103.0 (DIVE-6938) it is no longer optional for those verbs: core no
longer carries them at all. Only that official plugin may: it must be enabled, declare the `core`
capability and ship root-only files. Any other plugin declaring `core` is
refused at install. `5dive doctor --category=plugins` says which copy this
box runs, and `FIVEDIVE_DEVTEAM=0` skips the plugin for one run.

## Is a seat actually alive? `5dive liveness` (DIVE-3778)

A process-presence check calls a wedged seat green. `liveness` grades a seat
against a **timestamped artifact it WROTE** inside a window:

```bash
5dive liveness --json                  # every registered seat + the box's own claude seat
5dive liveness --agent=<name>          # one seat (does not need the registry)
5dive liveness --window=120            # freshness window in minutes (default 60)
```

Three verdicts, and the third never collapses into the other two:

- `alive` — an artifact this seat wrote, inside the window. It is named in the output.
- `no-effect` — every probe RAN and found nothing this seat wrote in the window.
- `not-reached` — at least one probe could not run and nothing positive was
  found. **UNKNOWN, not healthy.** This is exactly the state a process check
  silently reports as fine.

Exit: `0` all alive · `4` some no-effect · `3` some not-reached · `2` usage.
Reach for `liveness` before `supervisor` when the question is "did this seat
do anything", and before restarting a seat on a hunch.

## Who can clear a gate: `5dive human` (DIVE-3342)

Gate routing resolves a person, not just a chat id. That mapping is its own
table:

```bash
5dive human ls                        # everyone on record
5dive human show <id>                 # their ids + the agents they own
5dive human owner <agent>             # resolved owner of that agent
5dive human recipient <ident>         # who a gate on THAT row would page
sudo 5dive human add <id> --name="..." --telegram=<chat id> [--buzz=<npub>] [--discord=<id>]
sudo 5dive human link <id> --agent=<name>      # they own that agent's gates
sudo 5dive human unlink <id> --agent=<name>
```

**Who may TALK to an agent is a different list** (since 0.126.0, DIVE-8035):
`5dive people` keeps one list across Telegram and Teams and writes it to each
bot's allowFrom, each Teams config and the roles file. Allow = chat and give
work; admin = also pay, delete, change settings.

```bash
5dive people ls                                  # everyone + waiting knocks
sudo 5dive people add <id> --name="..." [--telegram=<id>] [--teams=<entra id>] [--role=admin|member] [--agents=a,b|*]
sudo 5dive people set <id> --role=member         # also --agents/--name/--email/--telegram/--teams
sudo 5dive people rm <id>                        # the owner cannot be removed
sudo 5dive people sync                           # rewrite Telegram/Teams/roles from the list
sudo 5dive people knock answer <knock id> allow|admin|no
```

Reads need no sudo; **every write is root-only** — this table is trusted input
to gate routing. When a gate "pinged nobody", `human recipient <ident>` is the
first thing to run, not the last.

## Runs: one attempt by one agent at one task

`5dive trace` is the causal story ACROSS attempts. A **run** is the unit
beneath it — one agent's single attempt to advance one row:

```bash
5dive run ls --task=DIVE-4029 --json
5dive run ls --agent=<name> --role=maker|verifier --status=running|completed|failed|abandoned|parked
5dive run ls --since=7d --limit=50 --json
5dive run show <RUN-ID> --json
5dive run events <RUN-ID> --json
5dive run logs <RUN-ID> [--follow] [--lines=N]
5dive run retry <RUN-ID> --json
5dive run metrics --since=7d --agent=<name> --json
```

Use it when a row looks stalled but the seat looks busy: `run ls` says whether
an attempt is running, was abandoned, or never started.

## Triggers: signed external events become ordinary tasks

```bash
sudo 5dive trigger add github --name=<slug> --event=issues.labeled \
  --repo=owner/repo --assignee=<agent> --where='label.name == "5dive"' \
  --secret-from-stdin [--task-title=<title>] [--max-pending=50]

sudo 5dive trigger add webhook --name=<slug> --event=<event.type>|'*' \
  --assignee=<agent>|--role=<role> --secret-from-stdin [--where='actor == "service"'] \
  [--auth=bearer]
# since 0.149.0 (DIVE-9570): --auth=bearer ALSO takes the secret as
# "Authorization: Bearer <secret>", for senders that set a header but cannot
# sign a body (Vapi, ElevenLabs, Retell tools). Without it, never a bearer.
# since 0.147.0 (DIVE-9566): --event='*' takes any event (the event header is
# then optional, default "webhook"). The body may be JSON or plain text; the
# task carries its text (keys text/message/body/content/description/title/
# subject, else the whole object), marked untrusted.

5dive trigger ls
5dive trigger show <name>
5dive trigger deliveries <name> [--limit=50]
sudo 5dive trigger rotate <name> --secret-from-stdin
sudo 5dive trigger enable|disable <name>
sudo 5dive trigger rm <name>          # 0.149.0 (DIVE-9689): trigger, secret, delivery log and
                                      # payloads go; tasks it made stay; a missing name is a no-op
sudo 5dive trigger test <name> --payload=<file>       # dry-run one payload through the filter
sudo 5dive trigger replay <delivery-id>               # re-run a recorded delivery
sudo 5dive trigger serve [--listen=127.0.0.1:8740] [--once]   # the receiver: POST /hooks/<name>
```

The signing secret is the one your owner set at the sender (GitHub's webhook
page, for one). Get it with `task need --type=secret --secret-key=<NAME>
--connector=tools`: your owner types it on the one-time page and it is saved on
the box. Then `printenv <NAME> |` in front of `trigger add` or `trigger rotate`
hands it over without showing it. `--where` is the filter that decides which
deliveries become rows;
`--max-pending` is the backstop against a loud repo filling the queue.

## The nostr handset rail: `5dive buzz`

Since 0.102.0 (DIVE-6934) these commands come with the buzz plugin:
`sudo 5dive plugin install buzz` (`install` is an alias of `add`). Without it,
every buzz command answers `Buzz is a plugin now: 5dive plugin install buzz`.
Core keeps `buzz` as a channel name, and a seat's `agent send` is no longer
echoed into its buzz room.

Pairing is **per SERVER** — one QR pairs the phone as the OWNER of this box,
and that identity is wired into every buzz agent's channels:

```bash
sudo 5dive buzz pair [--timeout=<secs>] [--agent=<name>]   # prefer this form
5dive buzz owner                     # the box's handset identity, public half only
```

To put that identity on the owner's phone, use `buzz pair`. Its QR only opens a
one-time pairing session; the key goes to the phone encrypted, after the owner
confirms that the phone shows the same code. Never answer `y` for them.

Who talks in team chat is a separate, per-agent question:

```bash
sudo 5dive agent buzz enable <name> --relay=https://…  [--channels=<csv>] [--poll-ms=<n>] [--rotate-key]
5dive agent buzz status <name>       # plugin/config/binary — NOT the unit's liveness. rc 3 = declared, not usable
5dive agent buzz whois <pubkey|npub1…> [--role]   # rc 0 name · 4 MEASURED unknown · 5 ambiguous · 3 not a key · 1 registry unreadable
```

`agent buzz enable` and `status` never dial the relay, so neither is evidence
of reachability. `--rotate-key` mints a NEW identity and the handset must
re-pair.

## Owner asks: `5dive owner-ask` (DIVE-4982)

A browser step only the box OWNER may allow — a purchase, a login, anything
the seat must not self-approve. The browser plugin writes the request; this
verb is how it reaches a person and how the tap comes back:

```bash
5dive owner-ask browser <request-file>          # send the ask to the owner: payload,
                                                # screenshot, Approve / Decline buttons
sudo 5dive owner-ask tap <bap|bdn>:<12hex>:<32hex> --tap-uid=<telegram user id>
```

The request file is `<seat home>/.5dive/browser-approvals/<seat>-<12 hex>.json`.
`browser` writes the proof's sha256 into the request as root; with no route to
the owner it sends NOTHING and says why, exiting 0 — silence is reported, not
faked. Since 0.176.0 (DIVE-11554) an agent with no bot of its own asks on its
manager's or lead's bot. Since 0.177.2 (DIVE-11691) a standard agent can send its
own ask, and put it on a gate it files: `5dive task need <id> --type=approval
--browser-ask=<request id>`. Only the agent whose browser stopped can do either. `tap` is root-only (the team-bot listener runs it): it applies the
owner's answer through `5dive browser approve` and wakes the seat, and any
tapper who is not the owner is refused.

## Decision receipts: `5dive reflex` (DIVE-4866)

Read-only instrumentation on the decision points the CLI already makes —
receipts now, and an offline replay of a candidate model backend against them.
**Nothing here changes behaviour.** Policies: `task-route`, `retry-action`,
`stuck`, `gate-answer`.

```bash
5dive reflex status [--probe] [--json]      # receipts on/off, 24h decisions, endpoint, model
5dive reflex log [--policy=<p>] [--limit=N] [--json]
5dive reflex replay [--since=14d] [--policy=<p>] [--backend=fake:echo|fake:first|fake:recommend|<cmd>]
                    [--inputs=none|titles] [--timeout=<s>] [--dump=<file>] [--json]
5dive reflex fake [--strategy=echo|first|recommend]   # JSONL stdin -> stdout
5dive reflex report --live [--policy=gate-answer] [--since=7d] [--json]
```

`--inputs=titles` lets a replay carry task titles, gate asks/options and seat
roles — never a body; the default sends ids and labels only. Receipts are
written by the decision points themselves, so stopping them is config, not a
flag: `5dive config reflex-receipts=off` (`FIVEDIVE_REFLEX_RECEIPTS=0` in the
environment wins over that). `report --live` scores the gate-answer SHADOW
(DIVE-4916) — the configured model's pick on each new gate, recorded and never
acted on — against the answer the gate actually got, by confidence band; it
runs only on a box that set `reflex-model=` and holds the key, or a custom
`reflex-endpoint=`. The two browser drafters, `login-marker` (DIVE-4928) and
`pick-ref` (DIVE-4929), are shadow too: the code lists and verifies the
candidates, the model only picks one, and nothing is written to an adapter.
A standard seat cannot read the box's key file, so since 0.88.0 (DIVE-6115) its
`reflex status`, `pick-ref` and `login-marker` run root-side through its grant
and only the decision comes back — `status` then reads configured true.

## Hardened host remediation: `5dive host`

```bash
sudo 5dive host unit ...      # 5dive-* unit remediation
sudo 5dive host journal --unit=<u> | --comm=<process> | --grep=<text> \
     [--lines=N] [--since=2h] [--count-secrets]
                              # whole-journal search, EVERY line secret-masked;
                              # --grep matches after masking (DIVE-5842)
sudo 5dive host cron ...      # cron surface
```

These exist so an admin agent can fix a sick host **under the CLI-root grant it
already holds**, instead of needing `NOPASSWD:ALL`. Run `sudo 5dive host --help`
for the current verb set — it is the narrowest surface here and moves most.

`5dive host timezone` reads the box's zone; `sudo 5dive host timezone set
<IANA zone> [--no-restart]` changes it and restarts cron and every running
agent so they pick it up (DIVE-5165 — a partner client's box runs in the
client's clock). A no-op when the zone already matches.

`5dive sysadmin` (privileged work on a PARTNER box, each change behind the
owner's tap) **left core** for the partner plugin (DIVE-5247); core's help
only points at it.

## Work without root: publish an app, add a package, use a tool key, hire

A standard or sandboxed seat (no sudo) has its own narrow verbs for the four
things it used to ask root for (DIVE-5396). Each refuses rather than widens.

```bash
# Publish an app you already run on 127.0.0.1:<port>. Refused for a port
# nothing is listening on — start the app first. PRIVATE by default since
# 0.148.0 (DIVE-9579): only your owner opens it, from My apps in the 5dive app;
# `route ls` hands them a one-tap open link. --public = anyone with the address
# (a public site, a webhook receiver).
5dive route add myapp --port=3000 [--public] [--title=<name>] [--icon=</path>]
                                       # https://myapp.<box-domain>/
5dive route add /myapp --port=3000     # https://<box-domain>/myapp/ (app sees paths from /)
5dive route set myapp --public|--private [--title=...] [--icon=...] [--installable]
5dive route invite myapp --to=<who>    # 0.149.0 (DIVE-9679): a personal link for one person;
5dive route invite myapp --rm=<n>      #   ls --json .guests lists them; --rm takes one back
5dive route ls --json
5dive route rm myapp
# Since 0.151.0 (DIVE-9925) every app installs on a phone as its own home-screen
# app; `--installable` gives one to an app added before that.
# Since 0.150.0 (DIVE-9814) one app travels as its own file (not its data/):
sudo 5dive route export myapp [-o <path>]                  # myapp.app.tar.gz
5dive route inspect <file|url|slug>                        # what import would do
sudo 5dive route import <file|url|slug> [--agent=<seat>] [--as=<name>]

# A client's own domain on a site folder you published (since 0.151.0). Point
# the domain's A record at this server first; add refuses one that does not.
5dive site domain add shop.example.com myshop   # /srv/sites/<you>/myshop; HTTPS automatic
5dive site domain ls [--json]
5dive site domain rm shop.example.com

# A system package from the box's apt repos. Install only, names only (no
# flags, versions, files or URLs), nothing is ever removed. For a CLI tool
# prefer your own no-sudo install: npm i -g / pip install / uv tool install.
5dive pkg install ffmpeg --json

# Tool keys every agent's commands see as env vars, from their next command
# on (DIVE-5366; business apps DIVE-5513). ls never prints a key. Your owner adds
# a key in the app, Settings → Tools; the app runs `tool set` with it, you do not.
5dive tool ls --json
sudo 5dive tool rm github
# Tailscale (since 0.126.0, DIVE-7996): join the owner's private network, shields
# up. The owner makes an auth key on Tailscale's own keys page and adds it in the
# app, Settings → Tools. It is used once and not kept.
sudo 5dive tool rm tailscale                                    # leave it
# `5dive tool help` lists every tool and the variables it fills
# (github, vercel, stripe, cloudflare, meta, elevenlabs, fal, higgsfield,
#  aws, bitrix24, amocrm, hubspot, pipedrive, notion, asana, calendly, lexoffice,
#  sevdesk, holded, cloudbeds). Any other app: a one-time page for its key, as at the top.
# mailbox (0.160.0, DIVE-10569): the owner's Mailbox.bot, a postal address and
# paper letters; takes the agent key (sk_agent_...) only. icloud-calendar
# (0.169.0, DIVE-10823): the owner's Apple ID plus an app-specific password,
# never the Apple ID's own; since 0.171.0 it opens Contacts and Mail too.
# cloudbeds (0.174.0, DIVE-11410): a hotel's own Cloudbeds key, checked with
# Cloudbeds before it is saved; it adds the cloudbeds plugin, which reads bookings
# and never changes one. Send the owner `secret link --tool=<id>` for any of them.
# QuickBooks and Xero sign in instead of taking a key (0.162.0, DIVE-10695), in
# the app's Settings → Tools. Root-only verbs the app runs:
#   5dive tool quickbooks|xero start | poll <session> | cancel <session>
#   5dive tool rm quickbooks|xero      # signs every agent out
# Agents then see QUICKBOOKS_ACCESS_TOKEN, QUICKBOOKS_REALM_ID and
# QUICKBOOKS_API_BASE, or XERO_ACCESS_TOKEN and XERO_TENANT_ID, kept fresh.
# Google signs in instead of taking a key — one sign-in serves every agent
# (DIVE-5934). Your owner does it in the app: Settings → Tools → Google opens
# Google's page on their phone, so nothing passes through you. Since 0.159.0
# it runs through Google's own Workspace CLI, and the owner first makes their
# own free sign-in file at console.cloud.google.com/auth/overview/personal
# (a Desktop app, AI agent ticked). These are the verbs the app runs; every
# one, and `rm google`, is root-only:
sudo 5dive tool google client                # that sign-in .json file, on stdin
sudo 5dive tool google start                 # -> {session, state}
sudo 5dive --json tool google poll <session> | jq -r '.data.state'   # the state only, never the url
sudo 5dive tool google submit <session>      # on stdin: the whole address the owner's browser ended on
sudo 5dive tool google cancel <session>      # or: sudo 5dive tool rm google (signs every agent out; the file stays)
# Phone platforms are tools too (0.149.0, DIVE-9570; twilio 0.153.0, DIVE-9883;
# telnyx 0.159.0, TELNYX_API_KEY), on the owner's own account: vapi, retell,
# elevenlabs, twilio (numbers abroad, sign-up text codes), telnyx (numbers and
# voice AI from one vendor). The phone-assistant skill drives them. An agent's
# own number (the app's Phone row), since 0.152.0 (DIVE-9982):
5dive tool phone status <agent> [--json]
sudo 5dive tool phone set <agent> --number=+14155550134 --platform=retell|vapi|elevenlabs|twilio|telnyx [--texts]
sudo 5dive tool phone off <agent>            # the number stays on the owner's account
# No phone key, but the owner has call minutes (a paying customer: 30 free a
# month to the US and Canada; some plans 30 a week): place the call on
# 5dive's phone account. A hosted-plugin verb (hosted@5dive-plugins, DIVE-10481):
# only on a server 5dive built; elsewhere it is an unknown command, which means
# calls are not available there. Run by the team lead (or root): a team member
# gets status lead_only. phone-assistant section 10 drives it.
5dive calls allowance --json                 # ready / not_ready / not_included, minutes left
5dive calls place --json < call.json         # {to, owner_name, goal, opening_line, facts, language}
5dive calls status <id> --json               # until call_status is ended

# Hire ONLY when the owner asked for someone; your own idea is a suggestion to
# them, never a hire. A standard seat sends its human a one-tap link; an admin
# seat runs `sudo 5dive agent import <slug> --as=<name>`. Slugs: 5dive market.
5dive hire-link <slug> --json

# No catalogue agent fits the need? A lead makes a CUSTOM agent from chat
# (DIVE-5722): you write only the name and the need; the skills, role and voice
# are picked as the Mini App picks them. Making the draft hires nothing.
5dive hire-link --create --name=<Name> --description="<the need, in the owner's words>" --json
# -> prints the draft and its card link. Standard seat: show your owner the
# draft and card; they tap Hire on it. Admin seat, when the owner asked for this
# agent: hire it, then tell them who it is and how to remove it:
5dive hire-link custom-<id> --hire --json

# The owner's ASK is their yes, both paths (their rule, DIVE-5974, since 0.86.0):
# "I need someone to ..." → check `5dive market <words>`, and an admin seat hires
# its pick, then tells the owner at once who, for what, and that "fire <name>"
# undoes it; a standard seat sends them `5dive hire-link <slug>`. No ask, no
# hire. A hire that costs money (a PLAN UPGRADE) also waits for a yes to that cost.

# On a PARTNER box only: hire from the partner's catalogue, same account, and
# the new agent shows in the partner's list (DIVE-5168). No root needed.
# Since 0.143.0 (DIVE-9324) the verb comes with hosted@5dive-plugins, not core.
5dive partner hire <pack> [--as=<name>]
```

Two box-owner surfaces round this out:

- `5dive telegram-app link --telegram-id=<id> [--json]` — a one-time (15 min)
  link that opens the 5dive Mini App in Telegram, signed into the box owner's
  account, for that Telegram user only; the id must be in the calling seat's
  allowlist. The telegram plugin's `/app` runs it (DIVE-5185). Off box-wide
  with `5dive config telegram-app=off`.
- `sudo 5dive disk sweep [--dry-run]` deletes caches a tool rebuilds on
  its own (old Chrome temp files, npm/nvm download caches, `apt-get clean`,
  disabled snap revisions, and since 0.92.0 old Codex release dirs, leaked
  Chrome cache dirs and `pip cache purge`, DIVE-6329). Since 0.173.0
  (DIVE-11346), under 10% free, it also clears temp folders of finished agent
  sessions untouched for 7 days, and keeps any that hold unsaved code: move a
  file you want to keep out of your temp folder. `5dive disk alarm` tells the
  owner at <5% free, and again if it keeps dropping (since 0.171.0); since 0.133.1 `sudo 5dive disk grow [--dry-run]` grows / into the rest
  of a bigger disk after a server move (DIVE-8491); `5dive disk tick` is the
  hourly cron driver: grow, daily sweep, then the alarm (DIVE-5190). Never touches
  homes, projects, agent memory, transcripts, model caches or backups. Log:
  `/var/log/5dive/disk-sweep.log`.

## Every agent on one screen: `5dive wall` (DIVE-4614)

`5dive watch` is a list of seats; **`5dive wall` is the seats themselves** —
every running `claude` agent's live TUI tiled into one tmux session,
**read-only by default**.

```bash
sudo 5dive wall                  # every running claude seat, in registry order
sudo 5dive wall main dev ops     # only these seats, in this order
sudo 5dive wall --grid=4x2       # a different shape; remembered per box (needs root)
sudo 5dive wall --rebuild        # tear the layout down and lay it out again
```

Inside: `C-b d` detach (agents keep running) · `C-b z` zoom a pane ·
`C-b w` make THIS pane writable · `C-b r` back to read-only · `C-b ←→` move.

Read-only is a safety property, not a default: a stray `Ctrl-C` into an agent
pane kills that seat's unit, so `C-b w` opts **one** pane in, never the wall.
The grid defaults to 3 columns (the readable ceiling for a Claude TUI) with as
many rows as the roster needs, and a `--grid=` holding fewer panes than there
are seats is refused — a seat you cannot see is the failure the wall exists to
prevent. Spare slots stay as vacant panes so the layout does not move when a
seat is down.

A pane reaches a seat's tmux socket only as that seat's user, so the caller
must be root or hold a runas grant. Without it the wall prints NOT PERMITTED
per pane and refuses up front if no seat is reachable — it never renders a
permissions problem as a dead fleet.

## Control other boxes: `5dive fleet`

A fleet registry maps box names to SSH targets (references only — never key
material):

```bash
sudo 5dive fleet add prod-2 --host=1.2.3.4 --key=/home/claude/.ssh/id_ed25519
5dive fleet ls
5dive fleet status --json          # per-box reachability + agent counts (parallel SSH)
5dive fleet agents --json          # every agent across the fleet, one view
5dive fleet send scout@prod-2 "status report please"
5dive fleet restart scout@prod-2
```

One unreachable box never fails the whole view. `add`/`rm` need root; the
read surfaces don't.

## Diagnose a sick host

```bash
sudo 5dive doctor --json
```

Envelope is always `{ ok: true, data: { summary, checks } }` with exit 0.
Branch on `data.summary.errors > 0`. Add `--fix` (alias `--repair`) to
attempt reversible fixes; `--dry-run` previews them. Narrow with
`--category=deps|types|auth|creds|registry|shelld|channels|host|memory|mod|policy|plugins|caps|models`.

```bash
5dive selfcheck --json                # proves gate delivery, audit log, bundle integrity,
                                       # scorecard FOR REAL in an isolated sandbox
sudo 5dive agent stats --all --json   # whole fleet: unit state, restarts, health
5dive update --check --json           # is the CLI behind/stale? read-only, no root
5dive trace <id|DIVE-N>               # causal timeline: goal/parent/objective/loop -> ship -> verdict
5dive models --json                   # live model id per alias (opus/sonnet/fable/haiku)
sudo 5dive watch                      # htop-style live view (interactive TTY only)
```

Treat any `selfcheck` "not-reached" probe as "unmeasured here", not "fine".
`update --check` reports the install receipt in the past tense — `last resolved
v<x> at <time> (from <rung>)` — and on the canary rung adds `(stale: v<y>
published since)` (since 0.92.0, DIVE-6288); doctor grades freshness against
what `update` would install, not the newest tag (DIVE-6049). `doctor
--category=registry` warns `registry/parked-running` for a seat parked in the
registry whose unit still runs — its update restart is held (since 0.93.1,
DIVE-6382): `agent stop` it if the park is real, `agent start` if stale.
Agents have no memory cap by default. `sudo 5dive config memory-cap=on` (since
0.169.1, DIVE-11084) stops only a job past 90% of the server's memory.
`5dive self-update` upgrades the CLI + plugins and **restarts every agent on
the host** — never run it casually from an agent session.

On a self-hosted box, `sudo 5dive self-update --on` (since 0.99.0, DIVE-6799)
turns on nightly updates: an hourly timer installs a version between 01:00 and
06:00 local time, and only after 5dive's fleet has served it for 24 hours.
`--off` removes it; `5dive self-update --status` says whether it is on and what
the last run did. Every self-update also moves a seat still on a model 5dive
pinned (a current or previous default) to the bare family alias, so it follows
each Claude release (DIVE-6788). A model somebody chose is left alone.

## Reference

See `5dive-cli`'s `references/commands.md`, `exit-codes.md`, and `paths.md`
for full flag detail, and `sudo 5dive --help` / `sudo 5dive <noun> --help`
as the ultimate authority if a flag here is rejected.

_Synced to 5dive CLI **0.177.6** (commit `339a1d7a`, 2026-12-28). A given box's
binary can lag by up to a day behind main (nightly update channel) — trust
`5dive --help` if they differ._
