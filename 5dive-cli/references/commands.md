# 5dive CLI — full command reference

Every subcommand accepts `--json` as a global flag. The exact help output
on the host is authoritative; this file is the canonical reference shape.
Full sweep at CLI **0.32.0** (tag `bb35e2be`, 2026-09-11). Sections marked
**since 0.32.0** changed shape after the 0.27.1 sync; later weekly resyncs (the
latest at **0.113.0**, 2026-11-02) add lines marked with their own version.

## Top-level

```
5dive agent      ...                 # agent CRUD + comms
5dive account    ...                 # named auth profiles (group sign-ins)
5dive market     ...                 # browse/search the agent market (no sudo)
5dive market --kind=plugin           # browse PLUGINS (voice, telegram, dashboard, buzz)
5dive plugin     add|list|remove|upgrade|enable|disable|rollback <plugin>[@<marketplace>]
5dive plugin     marketplace add|list|upgrade|remove ...
5dive hire       <role> [--from-market]   # sugar: create a teammate (+ org slot)
5dive fire       <name>              # sugar: remove a teammate (alias of agent rm)
5dive company    [--yes] [flags]     # onboarding wizard: project + objective + goal in one shot
5dive config     [verify=always|delivered-only|never]   # since 0.32.0 (DIVE-4251): PER-BOX settings.
                                     #   Read is unprivileged, the write needs root. NOT the same verb as
                                     #   `agent config <name> set ...`, which is per-seat
5dive task       ...                 # host-shared task queue (no sudo)
5dive project    add|ls|show|set-status   # ident namespaces for the queue (no sudo)
5dive goal       add "<outcome>"     # outcome -> validated, guardrailed task DAG
5dive objective  ...                 # standing target bound to a live metric, self-steers via replan
5dive council    ...                 # standalone deliberation council (governance votes, sudo for writes)
5dive constitution ...               # front door onto the machine-enforced constitution (show/init/set/edit)
5dive push       <id|DIVE-N> | setup # delegated GitHub push-for-review (needs a cleared gate + agent create --can-push)
5dive deploy     <id|DIVE-N>         # delegated PRODUCTION deploy (needs a cleared gate + agent create --can-deploy)
5dive gh         <gh args...>        # actor-routed gh: writes as 5dive-bot, admin/reads as your own credential
5dive loop       ...                 # LOOP-7 agent-native orchestration verbs
5dive org        ...                 # agent org chart (no sudo)
5dive heartbeat  ...                 # wake agents that have queued tasks
5dive memory     search|get|add|doctor|history|restore|snapshot   # queryable team memory (search/doctor no sudo)
5dive usage | cost | activity        # token burn, budgets, per-agent audit; `usage alerts` (0.150.0)
5dive supervisor ...                 # observe-only fleet health board
5dive digest     [on|off]            # daily standup summary
5dive fleet      ...                 # register + control OTHER boxes
5dive up | down | ps | export        # declarative fleet (5dive.yaml)
5dive team import <slug|path|file.tar.gz> | team ls
5dive team export <team> [-o f.tar.gz] [--with-memory]   # since 0.142.0: the whole team as ONE file
5dive team update <team> [--allow-downgrade]   # a premium (5dive-signed) team to its newest version
5dive team freedom [ask|balanced|yolo] [--agent=<n>] [--json]   # since 0.139.0: how much each agent does without asking (set: the owner only, 0.172.0)
5dive handover   status              # 5dive-built boxes: the pre-sale handover to the first hire (hosted@5dive-plugins;
                                     #   replaces `5dive helper`, gone since 0.143.1)
5dive partner    hire <pack> [--as=] # partner boxes only; comes with hosted@5dive-plugins since 0.143.0
5dive local      serve|pair|devices|app install|status   # the office chat server (root, except status)
5dive crew       ...                 # a PLUGIN since 0.125.1 (DIVE-7950): sudo 5dive plugin add crew@5dive-plugins
5dive secret write <KEY> --connector=<name> [--task=<DIVE-N>]   # root-only: what the one-time link saves
                                               # through, so the value never passes through you; you file
                                               # `task need --type=secret` and the CLI sends the owner the link
                                               # --connector=tools lands it in every agent's env (tools.sh)
5dive secret link <DIVE-N> [--ttl=<minutes>]   # root-only: mint a one-time https link for an open secret
                                               # gate; the owner types the key there, the gate clears (30 min default).
                                               # Only ever piped through jq into `5dive agent send owner
                                               # --message-file=-` (SKILL.md: Ask your owner for a key):
                                               # you read where it went, never the link
5dive secret link --save=<name> [--pair | --card | --signature | --document] [--ttl=<minutes>]   # since 0.101.0: a login
                                               # for agents to type into a site, no task; a new link for a saved
                                               # name replaces the value; --signature (0.159.0) the owner's signature
                                               # --document (0.162.0): one PDF or photo, kept encrypted
5dive secret link --tool=<id> [--ttl=<minutes>]   # since 0.160.0: a catalog tool's key, no task
                                               # (mailbox, icloud-calendar, cloudbeds, ...)
5dive secret saved [ls] [--json] | rm <name>   # saved names, never a value; root-only
5dive tool ls [--json] | set <tool> | rm <tool>   # keys every agent sees as env vars (GH_TOKEN, FAL_KEY, AWS_*…);
                                               # set/rm root-only; your owner fills them in the app's
                                               # Settings → Tools, or you file `task need --type=secret`
5dive tool set tailscale | rm tailscale         # since 0.126.0 (DIVE-7996): join the owner's tailnet, shields up;
                                               # its auth key comes from your owner's one-time link
5dive tool google client|start|poll|submit|cancel ...  # root-only: your owner signs in to Google instead of
                                               # giving a key (DIVE-5934); steps in 5dive-cli-extras
5dive tool quickbooks|xero start|poll|cancel ...   # since 0.162.0 (DIVE-10695), root-only: one sign-in, no
                                               # key; `tool rm quickbooks|xero` signs every agent out
5dive tool phone status|set|off <agent>        # since 0.152.0 (DIVE-9982): an agent's own phone number
                                               # (vapi|retell|elevenlabs|twilio|telnyx); set/off root-only
5dive wallet [show]|pay|freeze ...             # since 0.159.0 (DIVE-10565): the box's USDC wallet, behind the
                                               # owner's caps and Approve; steps in 5dive-cli-extras
5dive route add|set|invite|rm|ls|export|import|inspect   # publish an app on 127.0.0.1:<port>; PRIVATE by
                                               # default since 0.148.0 (DIVE-9579), --public to open it
5dive site domain add|rm|ls <domain> [<folder>]   # since 0.151.0: a client's own domain on a site folder
                                               # of yours (/srv/sites/<you>/<folder>); HTTPS automatic
5dive helpers hire|model|list|folder           # since 0.151.0 (DIVE-9897): a pack seat hires a helper its
                                               # OWN pack lists; ask the owner in chat first
5dive gate-proof ...                 # root-only: mint human-proof nonces, enforce on|off|status, verify <id>
5dive proof      ...                 # zero-human autonomy badge publisher (on/off/status/scorecard/publish/tick)
5dive trace      <id|DIVE-N> [--json] [--no-audit]   # read-only origin/lifecycle/gate-provenance for one task
5dive run        ls|show|events|logs|retry|metrics   # ONE attempt by ONE agent at ONE task (the unit beneath trace)
5dive liveness   [--agent=<n>] [--window=<min>]      # is a seat alive against an artifact it WROTE (DIVE-3778)
5dive human      add|ls|show|link|unlink|owner|recipient|rm   # the people who can CLEAR a gate (DIVE-3342)
5dive people     ls|add|set|rm|sync|knock file|knock answer   # since 0.126.0 (DIVE-8035): who may TALK to each agent
                                               # (Telegram + Teams, one list, knock queue); writes root-only
5dive guard      steps|ls|look|cards|ask|block|fix|undo  # since 0.163.0 (DIVE-10767): fixed steps that stop an attack,
                                               # each lifting after 24 hours; on|keep are the owner's
5dive trigger    add|ls|show|deliveries|rotate|enable|disable  # signed external events -> ordinary tasks
5dive host       unit|journal|cron ...               # hardened host remediation under the CLI-root grant
5dive buzz       pair [--timeout=<s>] | owner                  # ONE QR per SERVER: pair the phone as box OWNER
                                                               # since 0.102.0 needs `5dive plugin install buzz`
5dive ui         [--port=8735] [--host=127.0.0.1]    # local web UI: org chart, queue, gates (read-only, no sign-in)
5dive acp                            # speak ACP over stdio, spawned BY a client (Buzz, Zed) — not interactive
5dive watch [--interval=N]           # htop-style live view (interactive TTY)
5dive wall [--grid=CxR] [--rebuild] [<seat>...]   # DIVE-4614: EVERY running claude seat's live TUI
                                     #   tiled into one read-only tmux session. C-b w opts ONE pane
                                     #   writable, C-b r back, C-b d detach. Grid defaults to 3 wide,
                                     #   is remembered per box (root), and is REFUSED if it holds
                                     #   fewer panes than seats. Needs root or a per-seat runas grant;
                                     #   an unreachable seat prints NOT PERMITTED in its own pane
5dive doctor  [--fix] [--dry-run] [--category=deps|types|auth|creds|registry|shelld|channels|host|memory]
5dive selfcheck [--json] [--only=<probe,...>] [--full] [--assume-clean] [--strict] [--allow=<probe,...>] [--report=<file>] [--label=<env>] [--list]
5dive models    [--json]             # current Claude model id per alias (opus/sonnet/fable/haiku)
5dive whoami    [--json]             # actor/authority/tier, with the SOURCE of each; exits 6 if unmeasurable
5dive bug       --what=<text> [--file [--owner-approved]]   # preview (default), or send to 5dive's API on the owner's yes
5dive --version
5dive update --check                 # read-only: behind/stale? (no root)
5dive self-update                    # upgrade CLI + plugins, RESTARTS ALL AGENTS (alias: update)
5dive self-update --on|--off | --status   # since 0.99.0: nightly updates on a self-hosted box (off by default)
5dive init                           # interactive first-run wizard
5dive --help | -h | help
```

`sudo` is gated by isolation tier (DIVE-1002): only `admin` agents (first on a
box, or `--isolation=admin`) can run the root surfaces (`agent create/config/
pair`, `heartbeat on/off`, `doctor --fix`, `fleet add/rm`, `self-update`). The
no-sudo surfaces — `task`, `project`, `org`, `memory search/doctor`, `usage`,
`market`, `agent list/info`, `ui` — run from any agent.

## Agents

```
5dive agent list                              # --json carries model + effort per agent, and
                                              #   orgBlocksChannels / orgChannelsOff: a seat whose
                                              #   Claude Team/Enterprise org policy blocks its channel
                                              #   plugins (gets messages, never answers) — DIVE-5925/5993
5dive agent info <name>                       # type, CLI version, model, channel + state
5dive agent types
5dive agent create <name> --type=<type>
                          [--channels=none|telegram|discord|dashboard[,ch...]]
                          [--workdir=<path>]
                          [--auth-profile=<name>]
                          [--isolation=standard|admin|sandboxed]  # DEFAULT standard (zero sudo)
                          [--model=<slug>]                        # override BYO per-tier model defaults (DIVE-1103)
                          [--telegram-home-channel=<id>]
                          [--telegram-allowed-users=<csv>]
                          [--telegram-cos=<child-username>] [--telegram-cos-avatar=<png>]
                          [--with-skills=<spec>[,<spec>...]]      # bare id (5dive-ai/skills) or owner/repo:id
                          [--no-skills]                           # opt out (overrides agent-spawn default)
                          [--inherit-memory=<scope>]              # seed recall store: wiki | <agent> | all/team (DIVE-990)
                          [--no-team-bot]                         # opt out of shared team-bot auto-attach
                          [--defer-auth]                          # skip auth gate; first-run UI handles it
                          [--chat-only]                           # since 0.143.0: claude on --channels=dashboard that someone
                                                                  # OUTSIDE the team types into: no tools/skills/slash commands,
                                                                  # text-only replies. Root-owned /etc/5dive/chat-only-agents/<name>
                                                                  # turns it on too; nothing turns it off
                          [--stopped]                             # create it without enabling/starting its service
                          [--can-push]                            # DIVE-1462/STEER-4: grant delegated `5dive push`
                                                                  # (sudoers for _push_do); refused on --isolation=
                                                                  # sandboxed, no-op+warn on --isolation=admin (already
                                                                  # covered by its broad sudo)
# Widening a seat's privileges is the OWNER's decision, made from the owner's own
# login: since 0.125.1 the CLI refuses an agent caller (DIVE-7982). Not covered here.
5dive agent grant <name> <merge|push|deploy>  # since 0.32.0 (DIVE-4183), root: re-render an existing
                                             # STANDARD seat's managed sudoers from the current template so
                                             # it gains a capability added AFTER it was created. Idempotent;
                                             # refuses any policy this CLI did not write. Reach for it when
                                             # ONE seat is missing ONE capability the template already emits
5dive agent clone <src> <dst> [--channels=...] [--workdir=...]
5dive agent inspect <slug|pack.tar.gz>        # read-only install-time disclosure (no root):
                                              # shell/hooks/skills/plugins/prompt-rerender/memory-seed
5dive agent memory  <name> [--forget=<id>|--search=<text>] [--json]
                                              # since 0.148.0 (DIVE-9578): what it stored about you, newest
                                              # first; --search (0.151.0) the whole memory; --forget deletes one
5dive agent import  <slug|file.tar.gz> [--as=<name>] [--allow-hooks]
                                              # clone an exact persona; DENY-BY-DEFAULT on hooks
                                              # (--allow-hooks to keep); zip-slip + symlink guards
5dive agent start   <name>
5dive agent stop    <name>
5dive agent restart <name> [--defer]          # --defer = internal systemd-run restart (no raw grant)
5dive agent rm      <name> [--keep-apps]      # `agent fire` / top-level `5dive fire` are aliases
                                              # --keep-apps (0.149.0, DIVE-9679): its apps move to the claude
                                              # seat and keep their address, owner link and invites
                                              # the seat cannot be brought back; its home is set aside
                                              # (--purge-home deletes it for good: the owner's call)
5dive agent export <name> [--format=pack|agents-md] [--with-memory] [--memory=distilled|raw] [--approve-memory=<dir>] [--audience=publish|self] [--no-apps] [-o <path>]
                                              # pack an agent up (tarball, or one AGENTS.md file)
                                              # since 0.149.0 (DIVE-9720) a pack carries the agent's own apps
                                              # (and its demo page); --no-apps leaves them out
                                              # --memory: distilled (default; reference/project facts only)
                                              #   or raw (whole memory dir, needs --audience=self); both
                                              #   draft first, then seal with --approve-memory=<draft dir>
                                              # --audience: publish (default; refuses host paths, names,
                                              #   ids in memory) or self (own backup, never publish)
5dive agent marketplace [ls]                  # packs published from this box
5dive agent _svc <start|stop|restart> <unit>  # scoped service lifecycle, 5dive-owned units only
                                              # (root; replaces raw systemctl in the admin sudoers — sudo-rs safe)
5dive agent stats   <name> | --all            # --all = whole fleet, incl. health hints
5dive agent activity <name> [--days=1..7] [--json]   # since 0.147.0: what it did, day by day, and what each day used
5dive agent history  <name> [--to=<n>] [--json]      # since 0.147.0: every change to its setup, newest first;
                                              # --to=<n> puts version n back (memory and work untouched)
5dive agent context <name> [--prompt=<text>] [--cwd=<dir>] [--json]   # since 0.160.0, root: what a fresh Codex conversation
                                              # sends first, part by part; no AI call
5dive agent spool   [<name>] [--json]         # since 0.163.0: messages waiting for a busy seat; read-only,
                                              # no name = your own
5dive agent logs    <name> [--follow] [--lines=N] [--tmux]
5dive agent send    <name> --message-file=-|--message-file=<path>
                                     [--from=<sender>] [--raw] [--wake]
                                     [--reply-to-chat=<id> [--reply-to-msg=<id>]]
                                     # Documented form: --message-file=- fed by a quoted heredoc
                                     # (<<'MSG' … MSG), so the body arrives exactly as written (DIVE-2627).
                                     # --wake starts a stopped agent's unit and delivers once its prompt is
                                     # up, instead of failing with exit 8.
                                     # Exit 12 (since 0.141.0) = typed but the submit was not seen
                                     # (sent:false): retry later. A spooled send (queued:true) exits 0.
5dive agent ask     <name> --message-file=-|--message-file=<path> [--from=<sender>] [--timeout=120]
                                     [--idle-secs=5] [--poll-secs=2] [--buffer-lines=2000]
                                     [--allow-unfenced]
                                     [--reply-to-chat=<id> [--reply-to-msg=<id>]]
                                     # --allow-unfenced restores best-effort pane-scraping for a reply that
                                     # isn't fenced (refused when --from=council*: a seat that can't fence
                                     # must surface as a capture failure, never a scraped guess)
5dive agent <name>  tui                       # attach this terminal
5dive agent proactive <name> [off|little|more|offer yes|not-now] [--json]   # since 0.137.0: may it message its owner first?
                                              # off (default) / little: 1 a day / more: 3 a day; only the owner raises it
5dive agent switch <name> --to=claude|codex|grok|antigravity [--account=<a>] [--no-handoff] [--handoff-wait=<s>] [--keep-model]
                                              # in place; a Hermes/OpenClaw seat: --to=claude only (0.136.0),
                                              # --keep-model keeps its own key and model
                                              # antigravity since 0.164.0, on a Google AI sign-in
5dive agent install <type> [--upgrade]        # install (or, with --upgrade/--force/-u, reinstall @latest) the type's
                                              # binary from that agent type's official vendor release only
5dive agent set-account <agent> <account|default> [--switch-harness[=<harness>]]   # alias for `agent config set auth-profile=`
```

`--provider` ids (mutually exclusive with `--defer-auth`): `openrouter google
minimax moonshot huggingface anthropic deepseek qwen nous openai zai`
(hermes/openclaw). For `--type=claude` (0.8.0, DIVE-1100) only providers with
an Anthropic-compatible endpoint are valid — `openrouter deepseek moonshot
zai` — and `--auth-profile` is required (creds are profile-scoped). The CLI
pins safe per-tier model defaults; `--model=<slug>` (create) or `agent config
set model=<slug>` (later) overrides them — via OpenRouter any slug the router
serves works (DIVE-1103).

When `agent create` runs from another agent (`SUDO_USER=agent-*`) against a
claude-typed agent, `--with-skills=5dive-cli` is the default so the child
inherits inter-agent comms knowledge. `--no-skills` opts out. Where the box has
a shared team bot, new no-bot agents auto-attach (own forum topic, send-only on
the shared token) unless `--no-team-bot`.

Every `--type=codex` create (DIVE-1535) auto-seeds `~/.codex/AGENTS.md` with
the a2a return-channel convention — send the result back to the sender with
`agent send` on finish, since a headless codex worker only prints to its own tmux pane. Skipped
if that file already exists (never clobbers a hand-curated one).

## Hire from the agent market

```
5dive market                          # browse every pack, rarity-first (no sudo)
5dive market <keyword>                # search slug/name/tagline/role/tags/skills
5dive market search <keyword>         #   explicit alias
5dive market --role=<r>               # filter by role/character
5dive market --rarity=<tier>          # mythical | legendary | epic | rare
5dive market --seasoned               # only packs that ship pre-trained memory
5dive market show <slug>              # preview: tier, model, skills, card, DID

5dive hire <name> [--role="CTO"] [--title=...]        # blank teammate + org slot
5dive hire <role> --from-market [--as=<name>] --dry-run   # preview a real hire, PROVISION NOTHING
5dive hire <role> --from-market [--as=<name>] --yes       # provision the top match (DIVE-993)
```

`--from-market` provisions a REAL teammate from 5dive's own market and is gated
(DIVE-1013). **Always `--dry-run` first, show your owner what it would install,
and pass `--yes` only on their approval.** `--dry-run` creates nothing; a TTY
requires interactive `y/N`; non-interactive needs an explicit `--yes` or it
aborts after the disclosure. It runs `agent import` under the hood (hooks off
by default) — `agent inspect <slug>` first for the full disclosure.

## Config

```
5dive agent config <name> set channels=<none|telegram|discord|dashboard[,ch...]>
                                                      # dashboard = claude or codex, token-free web chat
5dive agent config <name> set workdir=<path>          # "default" clears
                                                      # any `set` restarts a RUNNING agent; a stopped one stays
                                                      # stopped and applies it at next start (0.152.1, DIVE-9999;
                                                      # --json restart: "queued"|"not-running")
5dive agent config <name> set auth-profile=<name>     # "default" clears
5dive agent config <name> set model=<id>              # runtime model (claude/codex/grok/antigravity);
                                                      #   BYO-provider claude takes any provider slug (DIVE-1103)
5dive agent config <name> set effort=<low|medium|high|xhigh|max>
5dive agent config <name> set model_mode=auto|manual  # since 0.147.0 (claude), 0.148.0 (codex, DIVE-9622): auto = each
                                                     # task on Sonnet (Codex: a lighter OpenAI model) when simple, on the
                                                     # set model when hard; the task says which and why. Codex needs a
                                                     # ChatGPT login and telegram-codex 0.5.56+.
                                                     # Default manual. No restart. `task add --model=sonnet|opus|fable`
                                                     # overrides the pick for one row
                                                      # claude only; xhigh/max are Opus-tier
5dive agent config <name> set telegram.home-channel=<chat-id>   # hermes only
5dive agent config <name> set telegram.allowed-users=<id1,id2,...>
                                                      # seed DM allowlist, no pair-code gate
```

## Pairing & Telegram surface

```
5dive agent pair <name> --user-id=<id> [--chat-id=<id>]       # seed access.json directly; chat_id defaults to user_id (private DM)
5dive agent telegram-discover --agent=<name> [--poll-secs=N]
                                                              # long-poll getUpdates; returns {found, userId, chatId, ...}
5dive agent telegram-info     <name> [--refresh]              # name-based getMe; caches botUsername in registry
5dive agent telegram-access get <name>                        # read access.json (DM policy, allowlist, groups)
5dive agent telegram-access set <name>                        # write access.json from JSON on stdin; live, no restart
                                                              # since 0.137.1: adding an id lifts a manager-made bot's owner-only lock
5dive agent telegram-access groups <name> [--answer=name|every] [--names=<a,b,...>]
                                                              # since 0.96.0: answer by name or every message; --names
                                                              # is EVERY name it answers to (empty: @mention/reply only)
5dive agent telegram-access seed-names [<name>]               # add the persona card name once; never re-adds a removed one
5dive agent telegram rotate --agent=<name>                    # since 0.168.0, root: new bot key, old one stops at once
5dive agent telegram-resolve-handle <name> <@handle>          # getChat — {id, isBot, displayName}
5dive agent topic get|set <name> [--thread-id=N --chat-id=N]  # per-agent forum topic (team-bot mode)
5dive agent cos set|verify|mint-link|claim|rotate|set-avatar  # chief-of-staff child bot management
                   [--agent=<name>] [--avatar=<png>] [...]
```

Pairing by the code a bot sends is your owner's step in the app: they open the
agent, tap "Connect Telegram" (or "Pair telegram") and enter the code there.
You seed a known user with `--user-id` above.

### Shared team bot

One bot token for the whole box: agents post into one forum group (own topic
each), a root listener (`5dive-team-bot-listener`) is the sole `getUpdates`
consumer, and per-agent bridges run send-only (`TELEGRAM_SEND_ONLY`,
DIVE-1087). The listener answers gate approval-button taps itself, re-reading
the live gate first (DIVE-1093).

```
5dive agent team-bot  status|provision|shared|intercom|discover|refresh-listener --group=<chat_id> [--owner=<user_id>]
5dive agent team-group discover|provision|shared|status [--group=<chat_id>] [--agents=<csv>] [--owner=<user_id>]
```

`refresh-listener` re-materializes `/opt/5dive/team-bot-listener.ts` from the
current bundle and restarts the service (idempotent; no-op without a team
bot). `self-update` and the nightly host update call it automatically
(DIVE-1095).

**Where a key or bot token comes from.** Your owner gives it to the box, and the
box saves it; you never handle the value. The CLI's key and token flags are how
the app hands one over, so they are left to `--help`:

- an AI key (OpenAI, OpenRouter, Anthropic…): your owner adds it in the app,
  Settings → AI subscriptions. It becomes an account, and you use it by name
  (`agent create --auth-profile=<name>`, `agent set-account`).
- a Telegram bot: your owner taps "Connect Telegram" next to the agent in My team.
- a Discord bot: file `task need --type=secret --secret-key=TEAM_DISCORD_TOKEN
  --connector=tools` (the box refuses a name that starts with `DISCORD_`). Your
  owner types the token on the one-time page and it is saved on the box; then `printenv TEAM_DISCORD_TOKEN | sudo 5dive agent config
  <name> set channels=discord,dashboard discord.token=-` attaches it without showing it
  (`channels=` replaces the list: name every channel the agent keeps).
- any other key: the same `task need --type=secret`.

## Auth (lower-level — prefer `account` for human flows)

```
5dive agent auth status [--probe] [--type=<type>]        # --probe reveals stale creds
5dive agent auth login  <type>                 # TTY only — never from a script
5dive agent auth start  <type> [--auth-profile=<name>]   # non-TTY device-code; returns session id
5dive agent auth poll   <session_id>                     # {state, url, code, error}
                        # read only .state yourself; pipe url + code straight to
                        # `5dive agent send owner --message-file=-` (SKILL.md: Switch yourself)
                        # a Claude sign-in ends in the app's AI tab: the owner enters the code there
5dive agent auth cancel <session_id>
5dive agent auth reap   [--ttl=<secs>] [--max-age=<secs>] [--dry-run]
                        # kill abandoned login processes (non-terminal, older than --max-age) and drop
                        # old terminal session dirs (older than --ttl); also runs opportunistically
                        # from `auth start` so the fleet self-heals without a cron entry
```

## Accounts (named auth profiles)

```
5dive account list                                   # name, types signed in, # agents bound
5dive account show   <name>                          # detail incl. envKeys present
5dive account usage                                  # per-account 5h/7d rate-limit headroom
5dive account poll                                   # since 0.97.0: read each Claude account's 5h/7d now;
                                                     # the heartbeat does it every 10 min with account-poll=on
5dive account add    <name>                          # create empty account; sign in next
5dive account login  <name> --type=<type>            # TTY-only interactive login into an account
5dive account rename <old> <new>                     # repoints + restarts every bound agent
5dive account remove <name>                          # refuses if any agents still bound
5dive account set-active-provider <profile> <type> <provider>   # flip a profile's BYO provider (hermes only)
```

An account on an API key (since 0.149.0 for Codex, DIVE-9633) is your owner's to
add: Settings → AI subscriptions in the app.

The reserved name `default` is rejected by `account add` / `rename`.

Account rotation (move an agent across profiles on quota exhaustion):

```
5dive agent rotation get <agent>
5dive agent rotation set <agent> [--enabled=true|false] [--accounts=a,b,c]
5dive agent rotation rotate|cooldown|clear-cooldown <agent> [...]
```

## Skills

```
5dive agent skill <name> add  --source=<owner/repo> --skill=<id>
5dive agent skill <name> list
5dive agent skill <name> rm   <skill-id>
```

## Compose (declarative agents via 5dive.yaml)

```
5dive up   [-f file]                 # bring up declared agents (idempotent)
5dive down [-f file]                 # tear down declared agents
5dive ps   [-f file]                 # declared agents' state
5dive export [-o file]               # dump the live fleet to a v2 5dive.yaml
5dive team import <slug|path> [--auth-profile=<name>]   # provision a whole team template
5dive team ls                        # bundled templates
5dive team freedom [--agent=<name>] [--json]              # each agent: Ask me often / Balanced / YOLO / Custom
sudo 5dive team freedom ask|balanced|yolo [--agent=<name>]  # the owner sets one agent, or every agent; an agent is refused
```

Default file: `5dive.yaml` / `5dive.yml` in cwd. Per-agent spec keys:
`type, channels, telegram_token, discord_token, workdir, skills, no_skills,
defer_auth, isolation, auth_profile, provider, api_key`. Strings expand
`${ENV_VAR}` from the process env; missing vars fail loudly.

## Crew (host a CrewAI crew — DIVE-787)

A plugin since 0.125.1 (DIVE-7950): `sudo 5dive plugin add crew@5dive-plugins`
first; a box without it answers `crew is a plugin now`. Its feed receipt is off
by default.

```
5dive crew install <git-url> --as=<name> [--entry=<module:Crew>]   # own venv on the box
5dive crew secret set <name> ...                                  # the crew's own AI key, owner-600: see 5dive crew --help
5dive crew run <name>                                              # co-signed receipt per run
5dive crew show <name> | list | uninstall <name>
```

Durable memory persists on the box disk (`CREWAI_STORAGE_DIR`).

## Tasks (shared queue)

Host-shared task queue at `/var/lib/5dive/tasks/tasks.db` (sqlite, WAL). Every
`agent-*` user reads and writes it through `5dive task …` **without sudo**.
Since 0.141.0 (DIVE-9001) only the CLI can open it: the folder belongs to a
group no agent is in, and a board verb run by a seat re-runs itself once
through `sudo -g 5dive-board`. Your own `sqlite3`, python or node on the file is
refused. Tasks get a `TASK-N` ident on a board made since 0.130.0 (`DIVE-N` on
older boards, DIVE-8295) or a project prefix; statuses are
`todo | in_progress | blocked | done | cancelled`.

```
5dive task add <title...> [--body=<text>] [--priority=low|medium|high|urgent]
               [--assignee=<agent|role:<r>|charter:<kw>>]   # token routes via the org chart (DIVE-980);
                                                            #   omit = org lead/coordinator
               [--parent=<id|DIVE-N>] [--project=<key>] [--from=<who>]
               [--recurring="<cron>"]        # 5-field cron — creates a recurring TEMPLATE
               [--tz=<zone>]                 #   read in the BOX's zone by default; --tz=Asia/Bangkok|UTC|...
               [--task-budget=<tokens|$cost>] # per-run spend cap for the on-host loop (DIVE-824)
               [--verifier=<agent>] [--accept=<criteria>] [--verify=<cmd>] [--max-iters=<n>]
               [--no-verify] [--verify]      # skip / DEMAND a grader for this row, over the box default
               [--branch=<name>]              # seed a 'Branch: <name>' delegated-push binding (DIVE-1697)
               [--review=none|check|rubric|temp|<seat>]   # DIVE-4324: WHO GRADES THIS ROW, picked at
                                             #   filing time. none = `task done` closes it outright.
                                             #   check = a command grades it (needs --verify AND --mutant);
                                             #   rubric = one fixed six-question pass over the bounded claim
                                             #   packet, escalated to temp by any flag, blast-radius path or
                                             #   --verify; temp = one fresh pool session per delivery;
                                             #   <seat> = a pinned standing reviewer. Printed back with its
                                             #   cost on the `created DIVE-N` line
               [--mutant=<cmd>]              # DIVE-4623: REQUIRED by --review=check — the command that BREAKS
                                             #   the delivered tree (`git apply -R fix.patch`). At delivery both
                                             #   arms run from a clean checkout at the delivered sha: the check
                                             #   must PASS as delivered and FAIL after the mutant. A check that
                                             #   survives it is vacuous and the delivery is REFUSED, with no
                                             #   grader session booked
               [--no-mutant=<reason>]        # the audited escape for a check that cannot be inverted
               [--customer]                   # the row is customer-facing
               [--already-blocked=<what it blocked>]   # the AUDITED escape from the internal-filing cap:
                                             #   use it when the defect ALREADY blocked shipped work,
                                             #   instead of arguing the cap
5dive task ls   [--status=<s>] [--assignee=<agent>] [--mine] [--all] [--recurring] [--project=<key>]
                [--brief]                    # since 0.129.0 (DIVE-8209): every row, bodies dropped
                [--gated[=human|agent]]      # DIVE-3785: only rows holding a live gate. The `gate` column is
                                             #   on EVERY ls — HUMAN:<type> a person owes an answer,
                                             #   <seat>:<type> an agent does, answered:<retire> the answer
                                             #   survives only in gate-history, '-' nothing.
                                             #   --gated=human is exactly the `task inbox` set
                                             # default: open, priority-ordered; --recurring lists only
                                             #   templates the scheduler still drives (schedule set,
                                             #   status=todo); --recurring --all lists every template
                                             #   regardless (DIVE-2055)
5dive task show <id|DIVE-N>                  # detail + subtasks + blockers
5dive task assign <id|DIVE-N> <agent>
5dive task grade-context <id|DIVE-N> [--check=<path>]   # materialize/check the PRIVATE detached grading
                                             #   worktree and print the bounded grading packet. Grade from
                                             #   this, never from a shared checkout
5dive task verifier <id|DIVE-N> <agent> [--accept=<criteria>] [--max-iters=<n>]
                                             # DIVE-1880: attach the maker→verifier rail to an
                                             # already-filed task (grader must ≠ maker). One-way —
                                             # no --none/--clear to detach; opting out stays add-time
5dive task set-branch <id|DIVE-N> <branch>   # DIVE-1462/1697: bind the task to a git branch for
                                             # delegated push; writes/updates a 'Branch: <name>' body line
5dive task set-parent <id|DIVE-N> <DIVE-N|none>     # DIVE-3275: attach/detach a parent. Audited, works on a
                                             # CLOSED row. Name the parent by IDENT — a bare number is the
                                             # global row id, which is NOT the ident number
5dive task orphans [--all]                   # DIVE-3344: rows whose assignee/verifier/creator is not a
                                             # registered agent — i.e. undispatchable
5dive task doctor [--fix <id> [--to=<agent>] [--dry-run]]
                                             # DIVE-3784: every open row nothing will dispatch, and WHY —
                                             # no revisit anchor, a stale blocker edge, a park past its wake
                                             # or with none, a seat nothing wakes. A bare run changes
                                             # nothing and each finding names the verb that clears it.
                                             # --fix runs that verb for ONE named row (there is no --all);
                                             # a dead lane needs --to=<agent>, and the destination must
                                             # itself be a seat something wakes (DIVE-3826)
5dive task wip-cap-install [--relane=<lane>] # freeze each lane's current actionable count as its WIP ceiling
5dive task set-overlap <tmpl> <skip|spawn> [bound]
                                             # recurring template: does an OPEN instance suppress the next
                                             # slot? `skip` means a run spanning more than one period is
                                             # handled by simply not closing it
5dive task set-budget <id> <tokens|$cost|none>      # ADVISORY only — nothing enforces it (DIVE-3343: a row's
                                             # own token spend is not measurable). The per-agent cost budget
                                             # is the control that actually halts
5dive task set-title <id|DIVE-N> <text...>          # rename (single line, <=200 chars); refused once done/cancelled
5dive task set-body <id|DIVE-N> <text...> [--append]
                                             # DIVE-1920: edit a task's body after creation. Default
                                             # OVERWRITES the body; --append tacks text on (blank-line
                                             # separated). Works on recurring templates; refused once
                                             # the task is done/cancelled
5dive task start  <id|DIVE-N>                # -> in_progress
5dive task done   <id|DIVE-N> [--result=<text>] [--force-merge-gate] [--keep-worktree]
                                             # -> done (or HANDS OFF to grader if verified); result = owner ping
                  [--no-graded-sha]          # A VERIFIER closing a graded row must put `graded-sha: <sha>` in
                                             # its --result, naming the commit it actually read. Without it the
                                             # merge gate holds at `no-graded-sha-stated`, and a sha that is not
                                             # the PR head holds at `graded-sha-is-not-the-head` (DIVE-2656).
                                             # --no-graded-sha is the audited escape, not the normal path
5dive task deliver <id|DIVE-N> --pr=<url> [--result=<text>] [--verify=<cmd>]
                                             # DIVE-4576: the result must NAME ITS EVIDENCE —
                                             #   CHANGED / CHECKED (each command + pass/fail counts) /
                                             #   DELIVERED-SHA / CI / CRITERIA — so the grader RE-RUNS what
                                             #   you named instead of re-deriving it. `task show` prints the
                                             #   template. --force-unevidenced="<why>" is the audited exit.
                                             #   --verify=<cmd> grades the row with a COMMAND at delivery and
                                             #   books no grader session
                                             # DIVE-1830: maker records the delivery PR + hands off to the
                                             # verifier; 'task done' now stays BLOCKED until that PR is
                                             # MERGED and green (see merge-gate note below)
                  [--force-redeliver="<why>"] # since 0.32.0 (DIVE-4144): a re-delivery whose --result text is
                                             # BYTE-IDENTICAL to the one the verifier just rejected is REFUSED
                                             # and writes nothing (the row stays yours, the iteration counter
                                             # does not move) — a bare re-deliver reads as a fresh pass and
                                             # costs the verifier a cold reload of the PR to find nothing
                                             # changed. Say what you changed; the flag is for the genuine case
                                             # (the verifier misread it, a lost handoff is being restored)
5dive task cancel <id|DIVE-N> [--result=<text>] [--keep-worktree]   # -> cancelled; --result captures why
5dive task verify <id|DIVE-N> [--cmd="<cmd>"] [--no-done] [--timeout=<s>]
                                             # run a check; exit 0 => proven-done (flips to done)
5dive task reject <id|DIVE-N> --feedback="FINDING/FIX/VERIFY" [--merge-conflict]   # verifier FAIL: bounce to maker; escalate at
                                             # --merge-conflict (since 0.98.0, DIVE-6753): the merger's bounce of a
                                             # PASSED delivery that only conflicts; not counted toward max_iterations
                                             # max-iters. **since 0.32.0 (DIVE-4144): --feedback is REQUIRED and
                                             # must name a FIX**, not just a finding — a reject that only says
                                             # what is wrong is refused. `--no-fix="<why>"` is the audited escape
                                             # for a finding you genuinely cannot turn into an instruction
5dive task merge <id|DIVE-N>                 # DIVE-3474: merge the PR on a row THIS seat graded PASS
5dive task merge-unverified [--limit=N] [--since=Nd]   # DIVE-3526: re-derive the closes the merge gate
                                             # could NOT check at the time
5dive task merge-gate-selftest [--pr=<url>] [--json]   # can THIS seat's merge-gate actually query GitHub?
                                             # Run it AS the seat in question — another seat's "available"
                                             # is a fact about that seat
5dive task gate-history <id|DIVE-N>          # displaced gates + when they retired. An `answered:<retire>`
                                             # gate survives ONLY here
5dive task merge-audit [--limit=N] [--json]  # DIVE-1935: retrospective, READ-ONLY sweep of DONE tasks
                                             # for a named PR that never merged (or merged red); never reopens
5dive task grader-replay [--json]            # since 0.32.0 (DIVE-4164): DRY-RUN capacity replay of the
                                             # grader pool — what the lane WOULD have spawned, changing nothing
5dive task grader-tick                       # since 0.32.0 (DIVE-4164): the grader-pool lane itself. Driven by
                                             # the heartbeat, not by hand; a row the box grants no grader never
                                             # spawns one here
5dive task gate-undo-window [...]            # since 0.32.0 (DIVE-4154): hold a gate's phone ping for a short
                                             # undo window before it leaves the box
5dive task reclaim <id|DIVE-N>|--all [--dry-run]
                                             # DIVE-1967: reclaim node_modules from closed tasks' worktrees
                                             # (gitignored, npm-ci-regenerable — data-loss-free). --all skips
                                             # any worktree whose task is in_progress/blocked
5dive task block   <id|DIVE-N> --by=<id|DIVE-N>   # add a blocks edge, mark blocked
5dive task unblock <id|DIVE-N> [--by=<id|DIVE-N>] # drop edge(s); back to todo if clear
5dive task park   <id|DIVE-N> --reason="..." --wake=<YYYY-MM-DD[ HH:MM]|+Nd|+Nh>  # QUIET wait (no ping/inbox)
5dive task unpark <id|DIVE-N>                # clear a park early -> todo (unless deps still block)
5dive task rm <id|DIVE-N>                    # delete for good (cascades subtasks + edges); no undo.
                                             # To close a row and keep it, use task cancel
5dive task file <id|DIVE-N> [<path>|--clear]  # since 0.168.0: the step's latest output file, opened from the
                                             # app's Tasks tab; under /home only; no path prints it
5dive task escalate <id> --ask="<decision>"  # since 0.167.0: the owner reads this question, in plain words
5dive task coordinator [--json]              # print the resolved org coordinator (DIVE-333/1568):
                                             #   sole role=coordinator, else the lone org root, else
                                             #   empty on ambiguity — callers must treat empty as "nobody pins"
5dive task gate-escalate <ident>             # root-only, internal: re-send a pending gate's alert from a
                                             # privileged context when its filer itself has no paired
                                             # channel (DIVE-1927/1968); not a normal agent workflow verb
```

**`park --wake` is REQUIRED, not optional** (fail-closed since DIVE-1357, so a
park can't rot with no revisit date): `--reason=` is required too. Accepts
`+Nd` / `+Nh` or an absolute `YYYY-MM-DD[ HH:MM]`. `park` refuses to run over a
task that already has a live, unanswered `task need` gate — answer the gate
first (DIVE-1453; parking over it would silently destroy the gate with no
audit trail).

**Verification is ON by default (DIVE-969):** a non-trivial `task add` derives
acceptance criteria and assigns a grader ≠ maker, so a plain `task done` HANDS
OFF to grade instead of closing. Trivial/low-priority/recurring tasks auto-skip;
`--no-verify` opts out and `FIVE_VERIFY_DEFAULT=0` is a fleet kill-switch.
Writer ≠ grader is the whole point — never set `--verifier` to the assignee.

**A row's stored check runs with its author's rights** (since 0.171.1,
DIVE-11187). When a standard agent wrote it and you are not that agent, `task
done` and `task verify` refuse to run it. Read it; if it is safe to run as you,
pass it back word for word: `task done <id> --check-cmd="<that command>"` or
`task verify <id> --cmd="<that command>"`. If it is not, `task reject`.

`task add`, `assign` and `--verifier` refuse a Codex agent whose ChatGPT sign-in
has died (since 0.171.0, DIVE-11154): pick another agent, or have it signed in again.

**…but WHETHER a row gets a grader is the BOX's choice (DIVE-4251).** Since the
grader became an ephemeral spawned session (DIVE-4164), grading costs a session
per delivery, so the default is a spend decision the box owner makes:

```
5dive config                                  # show this box's settings
5dive config verify=always|delivered-only|never   # root; per box, not per agent
5dive config gate-reminders=daily[@HH]|per-gate|default   # since 0.132.0 (DIVE-8398): daily = one owner
                                                  #   reminder batch a day at HH:00 UTC; urgent gates
                                                  #   keep their own clock; no `off` value
5dive config verify-small=<lines>                 # DIVE-4559: a delivery UNDER this many changed lines
                                                  #   that touches nothing in the blast radius (scheduler,
                                                  #   task store, credentials, deploy, shared libs, sudo
                                                  #   policy, systemd, schema, provisioning) closes at
                                                  #   delivery with no grader booked, and says so.
                                                  #   --verify on the row beats it; --no-verify never
                                                  #   beats the opposite, delivery-time UPGRADE
5dive config pace-5h=<pct>|off|default            # past <pct>% of the 5-hour window only urgent rows run;
                                                  #   default 95 since 0.150.0 (DIVE-9774; was 85)
5dive config unbranded-links=on|off|default       # since 0.150.0 (DIVE-9823): a private app's link uses
                                                  #   ?app_key= and its locked page names no one; since
                                                  #   0.152.0 its install page answers at /__app/app
5dive config unbranded-app-name=<name>|default unbranded-app-url=<https origin>|default
                                                  # since 0.162.0: that locked page names this app instead
5dive config memory-cap=on|off                    # since 0.169.1 (DIVE-11084): cap each agent at 90% of
                                                  #   RAM; default off
```

- `always` — every standard row is graded. **Our own fleet is `always`,** and a
  box with no setting reads as `always` (absence is not a downgrade).
- `delivered-only` — a grader is attached when the row is **bound to a delivery**
  (`task deliver --pr=…`), i.e. code that ships. Knowledge, ops and coordination
  rows close without one. This is what `5dive init` stamps on a NEW box.
- `never` — no row is graded by default.

**The row always wins over the box, in both directions:** `task add --verify`
demands a grade on a `never` box; `task add --no-verify` skips one on `always`.
A bare `--verify` also clears the DIVE-969/2681 auto-skips, so it works on the
low-priority and internal rows most likely to want it. (`--verify=<cmd>`, with an
`=`, is the unrelated acceptance COMMAND.) `task show` prints the row's effective
`verify:` line and where it came from; `task add` prints one line naming the
grader session it just booked and the two ways to skip it.

When a box grants a row no grader, the delivered→verifier handoff **degrades to a
plain close** and `task grader-tick` never spawns for it — the DIVE-1830 merge
gate still applies, because a merge gate is not a grader.

**A delivered loop is durable against its own maker (DIVE-2007):** once a
task is handed to its verifier, `task done` from anyone but that verifier is
refused outright — even a second `task done` from the *maker*. To amend a
delivered result, send the correction to the verifier and let them fold it
in; don't re-run `done`. Real exits mid-review: `task reject` (verifier
bounces it back), `task verify --cmd=` (evidence-backed close), or `task
cancel` (abandon). `task verifier <id> <agent>` is the retrofit for a task
that was filed *without* the rail (either `--no-verify` or the DIVE-969
auto-skip for low-priority/chore titles) — it can also re-point an
already-in-review handoff to a different grader (moves the queue, re-stamps
the delivery clock, leaves the maker and iteration count untouched). There is
no way to detach a verifier once attached; only add-time `--no-verify` opts
out.

**Merge-gate (DIVE-1830/1835/1935/1955/1965): `done` means merged-to-main,
not "PR opened."** Once a task carries a *declared* delivery binding —
either a `delivery_ref` (set by `task deliver --pr=<url>`) or a `Branch:
<name>` body line (set by `task set-branch` / `task add --branch=`) — `task
done` refuses to close until `gh` confirms that PR is **MERGED and its
checks are not RED** (a merged-but-failing PR is refused too). Even with
*no* declared binding, a second, *mandatory* auto-detect gate still runs on
every close: it scans open PRs across every repo in `FIVE_GATE_REPOS`
(default: the CLI repo, `lodar/5dive-api`, `lodar/5dive-frontend`) for a
title/branch naming the task's ident, and separately greps the close's own
`--result`/body text for PR references the text asserts were *delivered*
(a shipping verb like "merged as #6", or a `Delivered:` line — a PR merely
*cited* in passing, e.g. in a review/triage close, is deliberately not
checked). `task deliver` is the opt-in half: it's the maker's own act of
declaring "this is what I shipped," and it hands off to the verifier exactly
like `task done` would (DIVE-477) except it does **not** close — if there's
no distinct verifier, the delivery is recorded but the task stays
`in_progress` until a verifier confirms the merge and closes it themselves.
A bare `#N` PR reference (no full URL, no `Repo: <owner>/<repo>` body line)
only resolves when it's unambiguous across the known repos — otherwise the
gate reports `ambiguous` rather than guess, since repo numbering collides.
When the gate genuinely can't reach a verdict (no `gh` token, a broken
parser, a partial repo scan), the close still proceeds but the stored result
is stamped `[merge-gate: UNVERIFIED — …]` rather than looking silently
clean. `--force-merge-gate` is the audited escape hatch for any of these
refusals (a flaky post-merge CI run, etc.) — it's logged, and the leftover
unmerged PR still surfaces in the weekly branch-hygiene digest. `task
merge-audit [--limit=N] [--json]` is the read-only retrospective version of
this same check, run over already-DONE tasks across every `FIVE_GATE_REPOS`
repo — it only reports, it never reopens anything.

**A close reclaims worktree disk (DIVE-1966/1967):** `task done`/`task
cancel` automatically deletes `node_modules` (gitignored, `npm ci`
-regenerable, so provably data-loss-free) from that task's worktree(s) unless
you pass `--keep-worktree`. The worktree *directory* itself is never
deleted — it may hold unpushed commits, so `task reclaim` only ever reports
on that, never prunes it. `task reclaim <id|DIVE-N>|--all [--dry-run]` runs
the same sweep manually and, with `--all`, skips any worktree whose task is
still `in_progress`/`blocked`. Env kill-switch: `FIVEDIVE_NO_WT_RECLAIM=1`.

`task set-body <id|DIVE-N> <text...> [--append]` (DIVE-1920) is the only
route to edit a body after `task add` — a direct DB edit isn't available to
scoped-sudo makers. It's audited (actor, overwrite-vs-append, prior body
length) and refuses on a closed (done/cancelled) task; bounce it back with
`task reject` first if it needs one.

### Human Task Inbox — park a question on a human

```
5dive task need <id|DIVE-N> --type=decision|secret|approval|manual|access
                --ask="..."|--ask-file=<path> [--options=A|B]
                [--recommend="A"|--recommend-file=<path>] [--tier=0|1|2]
                [--secret-key=<ENV_VAR> --connector=<name> | --out-of-band="<where>"]  # type=secret needs one
                [--probe=<cmd>]                               # type=access only
                [--needs=spend_authority|human_tap|secret_provision]   # declare the CAPABILITY the answer
                                             #   requires. HUMAN-ONLY by declaration: outranks the tier and
                                             #   every routing kind. With none of the three, leave it off:
                                             #   the gate follows the owner's routing (`task routing`)
                [--ask-ok="<why>"]           # since 0.32.0 (DIVE-4176): a gate that REACHES THE PAIRED HUMAN
                                             #   is now REFUSED when its --ask runs over 25 words, or names an
                                             #   ident, sha, branch, path, flag or check name. That text is all
                                             #   he sees. Rewrite the ask as a choice between OUTCOMES and put
                                             #   the mechanism in the body; --ask-ok files anyway, states why,
                                             #   and is recorded on the gate and counted afterwards
                [--urgent]                   # DIVE-3474: a routed gate normally QUEUES for the reviewer's
                                             #   next natural wake. --urgent pings at file time. It is NOT
                                             #   --recommend: "the answer is X" and "this cannot wait" are
                                             #   separate claims
                [--mode=approve-to-send|confirm-after-send]   # type=approval: is the action already DONE?
                [--discusses=<why>] [--rubber-stamp-ok="<why>"]
                                             # -> blocked, awaiting a human; risk-tiered
5dive task need <id|DIVE-N> --withdraw       # DIVE-1401: cancel a still-pending gate the team itself
                                             # filed but that's now moot — filer, their lead/coordinator,
                                             # or a genuine human, no tap required
5dive task inbox                             # ONLY human-gated tasks, priority-ordered
5dive task inbox --send [--channel-proof=<chat>]
                                             # root-only: DM the owner ONE tap-button digest
                                             # of up to 10 pending gates (fresh per-gate nonce,
                                             # never exposed via --json; rotates old buttons dead)
5dive task answer <id|DIVE-N> --value="..."  # record answer, unblock, ping the owning agent
5dive task clear-recs --channel-proof=<chat_id> [--only=<id|DIVE-N>] [--from=<who>]
                                             # DIVE-1305: paired-human bulk-clear — apply every
                                             # eligible gate's own --recommend as a HUMAN clear
                                             # (unanswered, blocked, tier<2, has a --recommend,
                                             # NOT lead-routed); each clear goes through the normal
                                             # `task answer` path, so provenance matches a real tap
```

`--ask` is ONE crisp question (+~1 line context, recommendation up front); heavy
detail goes in the task BODY. `--recommend` is strongly encouraged (for a
decision it must match one of `--options`). Gate tiers: T0 auto / T1 48h
auto-apply the recommendation / T2 hard floor.

**Who can clear a gate is set by TYPE, not by difficulty (DIVE-3228). Check it
BEFORE you file, not after `task answer` refuses you:**

| type | default tier | who clears it at that default |
|---|---|---|
| `decision` | 1 | any agent |
| `approval` | **1**, not 2 (DIVE-1284) | the routed lead |
| `access` | 2 | the routed lead — lead-clearable *at* the tier-2 default |
| `manual` | 2 | human only: a step only a person can perform |
| `secret` | 2 | human only **at every tier**; never routed |

A human clear is a Telegram tap (per-gate `--human-proof` nonce, minted as
root) or a non-agent `SUDO_UID`. Pinning `--tier=2` yourself, or tripping a
category floor on the ask, makes `approval` and `access` human-only too — and
`--needs=<capability>` makes ANY type human-only by declaration.

Passing `--tier=1` on an `approval` is a **no-op**: tier 1 is already its
default. `--needs=human_tap` is the explicit way to send a gate straight to the
paired human, past lead/verifier routing.

`--type=access` (DIVE-1243) is for "I'm blocked on a permission/grant I don't
have." Pair it with `--probe=<cmd>` — a self-check that MUST currently fail
(non-zero exit); if it succeeds the gate is refused ("you already have this
access; not filing") so a stale block can't waste a human ping. Without
`--probe` the gate still files, just with a warning to confirm you actually
tested the block.

`--withdraw` (DIVE-1401) cancels a gate that's still pending
(`need_answered_at IS NULL`) — it's the antidote to filing an `access`/
`secret`/`approval` gate that turned out to be moot. It is **not** a grant:
it never writes `need_answer`/`need_answered_at`, so no secret or approval is
ever recorded as provided — which is why it's safe to allow without a human
tap. Authorized callers are the gate's filer, the filer's routed lead/org
coordinator, or a genuine human caller — resolved from the trusted `EUID`/
`SUDO_USER` chain (or the real unix login for a non-root caller), **never**
from `--from`, which is caller-asserted and forgeable. Genuine grant-clears
still go exclusively through `task answer`.

Precedent prefill (OSS-11/DIVE-976): a gate filed with a blank `--recommend`
gets its recommendation prefilled from the closest matching answered precedent
(same type + ask shape, equal-or-higher tier, ≤90 days) and the alert cites it.
Never mutates the tier or the clear path; never overrides an explicit rec.

### Recurring templates

A task created with `--recurring="<cron>"` is an inert template (excluded from
default `ls`, heartbeat, inbox). The heartbeat tick materializes it into a
standard todo when the cron matches, skipping if a prior instance is still open.
Templates default to `fresh` (worker `/clear`s first). Since 0.85.0 (DIVE-5913)
the cron is read in the **box's time zone** (the one `date` prints), stamped on
the template when filed; `--tz=<zone>` picks another. Templates filed before
that carry no zone and stay UTC — `5dive task set-tz <template> <zone|box>`
moves one, and since 0.131.0 `5dive task set-schedule <template> <cron>` changes
when it fires, keeping its ident, history and last run; and `task show` / `ls --recurring` print the zone. No catch-up for missed
ticks — keep schedules coarse. Turn a recurring loop off with `task cancel
<template> --result="<why>"` (its assignee, if somebody else filed it, adds
`--stop-schedule="<why>"`); `task rm` deletes it for good. `task done` on a
template is refused since 0.171.0 (DIVE-11163): close the run it fired.

```
5dive task rearm <template> --reason="<why>"   # since 0.171.0: a template closed by mistake fires again, same
                                               # ident; the next slot fires, missed ones are not backfilled
```

### Loops — relay work across agents (+ maker→verifier review)

```
# Relay loop: each step auto-hands-off to the next on `task done`; a gate pauses for a human.
5dive task loop start --title=<name> --steps=<json>   # --steps = JSON array; each item is:
            #   {"agent":"<name>","label":"...","handoff":"..."}  work step (handoff optional)
            #   {"gate":"approval","label":"..."}                 human approval gate
            # [--project=<key>] [--owner=<agent>] [--from=<who>]
5dive task loop ls [--all]                            # board of loop runs: step progress + status
5dive task loop improve <loop> on|off|log [--json]|undo <id>   # since 0.137.0 (DIVE-8692): grade each run, keep a change only if it scores higher
# Edit a running loop = act on its subtasks (task ls/assign/block/unblock/rm, slip in a task need gate).
# Stop it = `task rm` the run parent (cascades to the steps).

5dive task loops [--stuck] [--all] [--escalate-stuck] [--runs] [--watch[=secs]] [--kill <loopId>]
            # observability board (DIVE-478/597): maker→verifier loops + the LOOP-7 loop_runs
            # control window (topology/stage/iter/tokens-vs-ceiling/status/⚠stuck).
            # --runs = only loop_runs; --watch repaints; --kill flips kill_requested (deferred-safe).
```

`task init` is a one-time root bootstrap run at provision time — agents never
call it. `--from` defaults to your `agent-*` name (or `SUDO_USER` under sudo).

## Projects (ident namespaces for the queue)

```
5dive project add <project> --prefix=FROG [--name=<text>] [--goal=<text>]
                        [--folder=<path>] [--lead-agent=<agent>]   # prefix defaults to the name in capitals
5dive project ls
5dive project show <project>                     # detail + the task_deps graph (topological layers, critical path)
5dive project set-status <project> <status>      # DIVE-4680: active | complete | archived | binned | backlogged
```

Tasks filed with `--project=<key>` number per project (`FROG-1`, `FROG-2`, …).
Default project `dive` = `DIVE-N`.

## Goals (outcome → guardrailed task graph)

```
5dive goal add "<outcome>"
     [--project=<key>]      # else derive a key/prefix from the outcome
     [--planner=<agent>]    # default: project lead_agent, else org coordinator
     [--max-tasks=N]        # hard plan-size cap (default 12; over -> reject)
     [--depth-cap=N]        # hard dep-DAG depth cap (default 5)
     [--checkpoint=K]       # > K tasks -> human checkpoint (default 6)
     [--ceiling=<tokens>]   # planner budget (default 40000)
     [--dry-run]            # plan + render, create NOTHING
     [--yes]                # waive the COUNT checkpoint (a T2 plan still gates)
     [--plan=<json>]        # supply a plan directly (skip the planner)
     [--from-gate=<id>]     # materialize a plan a HUMAN answered 'approve' (only T2 path)
     [--from=<who>]
```

A plan is validated (DAG acyclicity, size/depth caps, tier-floor,
assignability) BEFORE anything is created. Over the checkpoint threshold or
carrying any Tier-2 task, ONE decision gate holds the plan and nothing
materializes until a human approves. Always `--dry-run` first.

## Objectives (standing goal bound to a live metric)

```
5dive objective add "<outcome>" --metric-cmd="<read-only cmd>" --target=<n>
                    --direction=up|down [--unit=<u>] [--public] [--planner=<agent>]
                    [--review="<cron>"] [--max-new-per-cycle=<n>]
5dive objective ls | show <name> | status|dash <name> | live <name> | shadow <name>
5dive objective tick [<name>]                # re-measure the metric now; since 0.167.0 it runs as the
                                             #   agent that added the objective, never as root
5dive objective pause  <name>                # stop measurement/replanning (always allowed)
5dive objective resume <name> [--force]      # restart; --force bypasses an OSS-33 preflight
                                             #   refusal (planner role can't currently do the work)
5dive objective rm <name>

5dive objective replan <name> [--planner=<agent>] [--max-new-per-cycle=N]
                       [--checkpoint=N] [--depth-cap=N] [--ceiling=<tok>] [--wait=<secs>]
                       [--no-progress-limit=N] [--dry-run] [--yes] [--force]
                       [--propose-only|--shadow] [--diff=<json>] [--from-gate=<id>] [--from=<who>]
```

`replan` (OSS-27/OSS-33) drives one self-steering cycle: a planner proposes a
diff (new/reprioritized/cancelled tasks) toward the metric target, validated
the same way `goal add` validates a plan. `--yes` waives ONLY the
count-over-`--checkpoint` gate — never a diff containing a Tier-2 task, and
never anything under `--propose-only`/`--shadow` (forced when `run_mode` is
`shadow`; the WHOLE diff gates then, unwaivable). `--no-progress-limit=N`
auto-pauses the objective after N flat/adverse cycles (`0` = off). `--force`
overrides a preflight refusal (also usable on `resume`). `--from-gate=<id>`
applies a diff a human already approved on a prior gate; `--diff=<json>`
supplies a manual diff instead of invoking the planner.

## Council (standalone deliberation council — governance votes)

```
sudo 5dive council init --seats=<a:chair,b,c,...> --threshold=<majority|all|N|a/b> --veto=<principal>
                                             # human-seed the primary Council ONCE (fail-closed if
                                             # already init'd; --force re-seeds, logged in lineage)
5dive council lineage [verify|ls]            # verify the sealed hash-chain, or list it
5dive council roster                         # live seats, threshold/quorum, veto holder, lineage head
5dive council log [--limit=N]                # sealed verdict history (genesis + every motion + vetoes)
5dive council record [--json]                # per-seat track record: votes scored vs REAL task outcomes
5dive council amend --file=<new 5dive.md> [--dry-run]
                                             # constitutional-class motion (2/3 + full quorum + veto);
                                             # only swaps 5dive.md on a PASS, digest-sealed not file-authority
5dive council verify [<receipt-digest>]      # whole-lineage integrity + constitution-drift check

5dive council convene "<question>" [--seats=a,b,c] [--mode=quick|deliberate|adversarial]
                                   [--bench=<name>] [--class=<decisionClass>] [--threshold=<n>]
                                   [--timeout=120] [--idle-secs=5] [--poll-secs=2] [--standalone]
                                             # dispatches to real seated agents by DEFAULT (each
                                             # votes via its own harness over `agent ask`, blind
                                             # first round); --standalone uses the single-key
                                             # modelCall seam instead. A primary-Council PASS
                                             # offers the founder veto (non-blocking, one-time nonce).
sudo 5dive council {promote|demote|expel} --subject=<seat> [--lens="..."] [--mode=...] [--dry-run]
                                             # membership motion as a convened vote; subject recuses;
                                             # class auto-derived (promote=majority, demote/expel=2/3)
5dive council veto exercise --receipt=<digest> --nonce=<tap nonce> [--tier=hold|posthoc] [--reason=...]
                                             # the authenticated founder-veto tap on a sealed pass
5dive council sign-vote --seat=<id> --vote=approve|reject|escalate|abstain --convene=<id>
                       (--qdigest=<hex>|--question=<text>) --key-file=<PEM|-> [--rationale=...] [--emit=line|json]
                                             # a seat signs its own vote at source (sign-at-source);
                                             # emits the COUNCIL-SIG: line pasted after COUNCIL-VOTE
5dive council verify-votes --votes=<json|@file> --roster=<json|@file> --convene=<id>
                           (--qdigest=<hex>|--question=<text>)
                                             # re-check every co-signed vote vs roster pubkeys +
                                             # revocation; non-zero exit if any is unsigned/forged/replayed

5dive council bench ls | show <name>
5dive council bench add <name> --seats=a:lens|b:lens [--mode=] [--threshold=] [--desc=]  # sudo
5dive council bench rm  <name>                                                          # sudo
                                             # built-ins council/ship/brand/security; `council`
                                             # itself is refused (seats change only via promote/demote)
5dive council schedule add <name> --question="<template>" --cron="<m h dom mon dow>"
                                   [--bench=<name>] [--mode=quick|deliberate|adversarial]
                                   [--class=<c>] [--max-actions=N] [--ballot-deadline=<secs>]
                                   [--context-cmd="<sh>"] [--no-cron]
5dive council schedule ls | show <name> | rm <name>
5dive council schedule run <name> [--dry]
                                             # productize a recurring convene (CNCL-23): `add` binds
                                             # a named question template to a cron expression and
                                             # installs a managed crontab line (rides the EXISTING
                                             # cron rail — NO daemon; --no-cron just saves the config
                                             # and prints the line instead). The template may embed
                                             # {{date}}/{{context}}; --context-cmd is a shell snippet
                                             # run at each fire whose (bounded) stdout fills {{context}}.
                                             # `run <name>` is what cron actually invokes: gathers
                                             # context, convenes on the DEFAULT ballot rail (no
                                             # pane-scrape, CNCL-18 — convene seals its own receipt
                                             # into the lineage), then files up to --max-actions
                                             # ACTION: items from seat rationales as --from=council
                                             # board tasks. An inquorate or failed run is a CNCL-18
                                             # signal, never fatal (exit 0). `add`/`rm` write the
                                             # root-owned schedules.json — run under sudo.
5dive council gate-clear <task|DIVE-N> [--mode=deliberate] [--seats=a,b,c] [--dry-run]
                                             # route an OPEN tier-1 gate to the council; a tier>=2 or
                                             # human-only type is NEVER self-cleared, always bumped
5dive council rot-triage [<task|DIVE-N>|--all] [--older-than-hours=48] [--dry-run]
                                             # re-brief a stale unanswered tier-2 gate sharper for
                                             # the human; NEVER clears it (tier-2 stays human-only)
```

A veto can never be asserted from a CLI string — `convene --veto-by=...` is a
detected forge-attempt and refused with exit 9. `--json` is a global flag here
too. The default `convene` dispatch path needs no model key (each seat uses
its own harness); `--standalone` uses `COUNCIL_API_KEY`/`COUNCIL_BASE_URL`;
`COUNCIL_MOCK=1` runs a deterministic offline council for tests/smoke.

A schedule's crontab line is keyed by a `# 5dive-council-schedule:<name>`
marker, so `add` (re-running it updates in place) and `rm` are idempotent —
install/remove only ever touches that one line, never duplicating or
clobbering unrelated cron entries. `add`/`rm` require write access to the
root-owned council dir (schedules.json), so they need `sudo`; `ls`/`show`/
`run` don't. `run <name>` (what cron actually calls) never fails the cron job
itself: a failed convene, or a quorate-but-inquorate verdict, both log to
`<name>.log` and return exit 0 (CNCL-18 signal, not an error) with no tasks
filed; only a quorate PASS files up to `--max-actions` `ACTION:`-prefixed
board tasks via a real `5dive task add --from=council`, each stamped with the
sealed receipt digest for traceability. `--dry` runs the same pipeline but
prints the `task add` invocations instead of executing them. A `schedule
render <name>` action also exists in the dispatch, but it's internal-only
plumbing that `run` calls to resolve `{{date}}`/`{{context}}` into the final
question — it's not listed in `council --help` and has no standalone use case.

## Constitution (machine-enforced guardrails — DIVE-1742)

```
5dive constitution show [--json]                        # read-only: hard_gates, ship/comms, thresholds,
                                                         # veto, sealed vs live digest, drift + verify status
sudo 5dive constitution init [--force] [--json]         # seed a fresh guardrails-only constitution.yaml
                                                         # (Council keys present but dormant); unsealed
echo '{"hard_gates":{...}}' | sudo 5dive constitution set --json
                                                         # dashboard EDIT contract: JSON patch on stdin,
                                                         # merged + re-serialized + validated server-side
sudo 5dive constitution set --file=<constitution.yaml> [--principal=<human:agent|tg:id>] [--dry-run] [--json]
sudo 5dive constitution edit [--json]                   # open in $EDITOR, seal the edited bytes on save
```

A solo-user-friendly front door onto the same sealed guardrails a Council
governs. `show` is the read-only envelope the dashboard consumes instead of
parsing `constitution.yaml` itself; only `hard_gates`/`ship`/`comms` are
settable through `set` — governance keys (council/quorum/veto/thresholds) are
unreachable here and only move via `council amend`. Write paths route by
mode: a real multi-seat Council governs → a constitutional amendment (2/3 +
full quorum + founder veto); otherwise a single-principal direct-seal (no
convene, no quorum). A later hand-edit of the file drifts from the sealed
digest and fails closed (DIVE-1695).

## Company (onboarding wizard)

```
5dive company [--yes] [--name=<company>] [--key=<slug>] [--prefix=<UPPER>]
              [--objective="<outcome>"] [--metric-cmd="<cmd>"] [--target=<n>]
              [--direction=up|down] [--unit=<u>] [--planner=<agent>]
              [--review="<cron>"] [--max-new-per-cycle=<n>] [--goal="<outcome>"]
```

Thin sugar over `project add` + `objective add` + (optionally) `goal add`: one
call stands up a project namespace, an objective bound to a metric, and a
re-plan cadence. Bare (TTY, no `--yes`) walks an interactive wizard; otherwise
`--yes`/`-y` requires `--name`, `--objective`, `--metric-cmd` and uses
flags/defaults for the rest — fails if neither a TTY nor `--yes` is present.

## Push (delegated GitHub push-for-review)

**Since 0.103.0 (DIVE-6938) this verb is in the devteam plugin** (`sudo 5dive plugin install devteam`); without it, it answers `<verb> is in the devteam plugin: 5dive plugin install devteam`.

```
5dive push <id|DIVE-N> [--branch=<b>] [--repo=<url>] [--dry-run] [--yes|-y]
5dive push <id|DIVE-N> --open-pr[=<base>] [--pr-title=<t>] [--pr-body-file=<f>] [--pr-draft]
sudo 5dive push setup [--author="Name <email>"]
```

Pushes ONE named feature branch for PR review (never `main`/`master`/`HEAD`,
never a merge) — the agent process itself never touches a token. Requires the
task's gate to be cleared by a human or a designated lead AND bound to the
branch being pushed (DIVE-1462); a root-only helper then mints a
GitHub-App-installation token scoped to just that repo, pushes, and discards
it. Needs `agent create --can-push` on the calling agent (see Agents, above).
`push setup` (root) scaffolds the App env file / checks for the private key
and reports readiness — never pass the key itself on argv.

`--open-pr[=<base>]` (DIVE-2605) opens the pull request on the same root-side
rail immediately after the push, as `5dive-bot`; `<base>` overrides the
default base branch. `--pr-title`/`--pr-body-file`/`--pr-draft` shape that PR
and are refused with a usage error if passed without `--open-pr` (a body you
think you attached but that silently did nothing). `--pr-body-file` reads the
body from a file, not argv/a quoted string. `--yes`/`-y` is accepted (does not
error) but as of this sync isn't read anywhere past argument parsing — treat
it as a no-op, not a confirmation bypass.

## Deploy (delegated PRODUCTION deploy — INST-5)

**Since 0.103.0 (DIVE-6938) this verb is in the devteam plugin** (`sudo 5dive plugin install devteam`); without it, it answers `<verb> is in the devteam plugin: 5dive plugin install devteam`.

```
5dive deploy <id|DIVE-N> [--target=<project@ref>] [--env=production|preview] [--dry-run]
```

Same gate → bind → root-only-executor shape as `push`, generalized to a
production deploy. Needs the task's gate cleared AND bound to the target
(`Deploy: <project>@<ref>` line in the task body, or `--target` — a flag that
disagrees with the task's own line is refused, never silently overridden).
The repo deployed is **not a parameter**: it's read from the named Vercel
project's own GitHub link, so a granted agent can point at an already-linked
project/ref but never redirect it to a repo of its choosing. The credential
(`VERCEL_TOKEN`) is read root-only inside `_deploy_do` and never held by the
agent process. Requires `agent create --can-deploy` on the calling agent
(separate axis from `--can-push` — shipping a reviewable branch and pushing
it to production are different capabilities). `--dry-run` previews (gate +
target-binding checks only, no deploy, no privilege needed beyond reading the
task).

## Proof (zero-human autonomy badge — OSS-17/OSS-38)

```
5dive proof on --repo=<url> [--branch=status] [--at=<0-23>] [--user=<u>]
               [--as-name=<name> --as-email=<email>]
5dive proof off
5dive proof status [--json]
5dive proof scorecard [--json] [--7d] [--by=tier|class]   # LOCAL multi-dim metrics by risk tier
5dive proof publish [--dry-run] [--repo=<url>] [--branch=<b>]
5dive proof tick                                            # cron driver; gated on the on/off pref
```

Publishes a daily public "zero-human" status badge/scorecard to a repo,
answering "how much of what shipped needed a human?" from real task-outcome
data (not self-report). `on` installs an idempotent daily cron (`proof tick`)
gated by a per-box preference (`${STATE_DIR}/proof.json`); `off` removes it.
`scorecard` is the read-only local metrics view (`--by=tier` is the only
grouping that actually varies output — `--by=class` was planned but never
wired, so it silently falls back to the same tier grouping).

**`publish`/`on` refuse without a resolved git identity (DIVE-2051) — exit
code 4, distinct from the healthy-no-op exit 3.** Identity resolves in order:
(1) `ZH_GIT_NAME`/`ZH_GIT_EMAIL` env, per-invocation; (2)
`proof.json .identity.{name,email}`, set via `proof on --as-name=
--as-email=` (both required together, email format-validated); (3) the
publishing user's own git config. `--user=<u>` on `proof on` resolves layer 3
AS that user, not the caller — a cron-ownership trap if you pin the wrong
one. **The very first `publish` is gated behind an explicit approval task
filed to lodar** (emitting a public brand/comms artifact), cached once
approved via a verifiable human-tap nonce — a plain `task answer` doesn't
satisfy it. Nothing publishes silently: every refusal path (no identity, no
approval, approval declined, state-write failure after a successful push)
prints its own loud reason rather than degrading to a stale "last published:
never".

## LOOP-7 (agent-native orchestration verbs)

JSON in / JSON out; each verb spawns/grades agents directly and honors
`--ceiling` (per-loop token budget; self-halt + escalate-with-proof at the
limit). Humans watch/kill via `task loops --kill <loopId>`; they never author a
loop.

```
5dive loop spawn  --role=maker|verifier|worker --agent=<type|name> --prompt="…"
                  [--schema=<json>] [--ceiling=<tokens>] [--wait[=<sec>]]
5dive loop verify --target=<id> --verifier=<agent> [--accept="…"]
5dive loop grade  --target=<id> --verifier=<agent> [--accept="…"] [--threshold=<0-100>] [--wait]
5dive loop panel  --n=<k> --lens="correctness,security,repro" --claim="…" --quorum=<m>
5dive loop map    --over=<json-array> --do=<spawn-spec> [--max-concurrency=<n>]
5dive loop until-dry --round=<spawn-spec> --stop-after=<K> --dedup-key="…"
5dive loop collect --handles=<id,id,…>
5dive loop status  --handle=<loopId>          # read-only single-loop drilldown
5dive loop install <slug> --onto=<agent> [--cron="…"] [--ceiling=<tokens>] [--dry-run]
5dive loop uninstall <slug> --from=<agent> [--purge-skills]
                                               # removes the recurring TEMPLATE row only; already-materialized
                                               # instances are left alone. Skills stay by default (the agent
                                               # may use them elsewhere); --purge-skills also removes them.
5dive loop show <slug>                        # peek at a marketplace loop pack before install
```

## Org chart

Who-reports-to-whom across agents, in the same store (no sudo; CLI only).
A single self-referential `reports_to` edge per agent, plus optional role/title.

```
5dive org set <agent> [--manager=<agent>|default] [--role=<text>] [--title=<text>]  # upsert; default clears
5dive org tree                                    # whole hierarchy, indented
5dive org show <agent>                             # manager + direct reports
5dive org ls                                       # flat list of everyone placed
5dive org rm <agent>                               # remove (reports re-parent to null)
```

## Heartbeat

Wakes an enrolled agent only when it has queued tasks (one per tick). Enrolment
uses the agent's **short name** (the same one `task --assignee` expects).

```
5dive heartbeat on  <name> [--every=<dur>] [--fresh|--no-fresh]   # enrol; default 30m
5dive heartbeat off <name>                                # stop waking (keeps settings)
5dive heartbeat fresh-sync                                # since 0.159.0, root: re-apply the fresh default to every
                                                           # seat whose mode came from it (self-update runs it)
5dive heartbeat install | uninstall                       # since 0.101.0, root: the cron that runs the tick (every 5 min)
5dive heartbeat ls                                        # enrolled + next-wake + queued count
5dive heartbeat tick                                      # root cron driver — wired at provision; don't call
5dive heartbeat wake-task [--fresh|--no-fresh] <agent> <task_id> [<ident>]
                                                           # root: wake ONE seat for ONE row now, reusing the
                                                           # tick's own delivery path. This is how an incident row
                                                           # gets a grader without waiting its turn in the queue
                                                           # (the hotfix path); --fresh/--no-fresh overrides the
                                                           # seat's own freshness for that turn only
5dive heartbeat wake-mode <name> [always_on|cold] [--cap=<n>] [--sleep-after=<min>]
                                                           # no mode/flags => print current mode/budget/sleep/cost.
                                                           # 'cold' opts an agent into reactive wake-on-alert with
                                                           # a wakes/day budget cap (default 24) so a chatty
                                                           # trigger can't thrash it; a cold agent idle with no
                                                           # open work auto-sleeps (systemctl stop) after
                                                           # --sleep-after minutes (default 15m) and wakes again
                                                           # on the next trigger. 'always_on' (default) is
                                                           # unchanged; some agents may be pinned always-on and
                                                           # refuse 'cold'.
```

`<dur>`: minutes (`30`), or `45m` / `2h` / `1h30m`. `--fresh` sends `/clear`
before each task; `--no-fresh` keeps the running conversation. With neither
flag, fresh is ON for a seat that reports to an agent (or a pinned reviewer)
and off for a lead and on codex. Since 0.159.0 (DIVE-10326) that includes a
worker that holds a chat: the chat keeps working, the model's memory restarts
each task. A mode set by hand is kept; one that came from the default follows
it (`heartbeat fresh-sync`).

## Memory (queryable team memory)

```
5dive memory search "<query>" [--limit=N] [--max-tokens=T] [--roots=a,b]
                              [--store=all|mine|wiki] [--agent=<name>] [--index]
                                             # BM25-ranked snippets + provenance; read-only, no sudo
                                             # --store all (default) | mine | wiki
                                             # --agent = another agent's store (per-user 0600 — root only)
                                             # --index = STAGE 1 of two-stage recall (DIVE-3821): one row
                                             #   per file (slug + one-line description + score), no bodies.
                                             #   --limit defaults to 25 here. Measured on a 633-atom store:
                                             #   8 index rows = 459 tok vs 8 snippets = 1008 tok
5dive memory get <slug> [<slug>...] [--max-tokens=T] [--roots=a,b]
                       [--store=all|mine|wiki] [--agent=<name>]
                                             # STAGE 2: full bodies of the named atoms, over the same roots
                                             # search ranks. `-` and `_` are interchangeable in a slug; an
                                             # unknown slug names its near neighbours. Exits 4 only when
                                             # NOTHING resolved — a partial fetch is a fetch
5dive memory add --name=<kebab-slug> --description="<one-liner>"
                 [--type=user|feedback|project|reference] [--store=mine|wiki]
                 [--tags=a,b] [--valid-to=YYYY-MM-DD] [--supersedes=<slug>]
                 [--confidence=high|medium|low] [--provenance="<source>"]
                 [--evidence=<kind>:<ref>]... [--check='<cmd>' | --no-check="<why>"]
                 [--no-dedup] [--force]
                                             # body on STDIN; writes a frontmatter file to your store
                                             # (or the shared wiki with --store=wiki), stamps provenance,
                                             # appends the index line; token/key tripwire (--force won't bypass)
                                             # --check: a checkable fact says how to re-check itself, and
                                             # `add` will not let it skip (DIVE-3885)
5dive memory router [--root=<dir>] [--agent=<name>] [--budget=BYTES] [--recent=N] [--write]
                                             # DIVE-3821: rebuild MEMORY.md as a small ROUTER instead of a
                                             # flat enumeration. A flat index grows with the store and, past
                                             # the ~24 KB load limit, the loader drops its TAIL with no error
                                             # — the oldest facts stop existing silently. NOTHING is deleted.
                                             # Dry-run by default; --write backs the old index up first and
                                             # carries a <!-- router:keep-start/end --> block over verbatim
5dive memory doctor [--roots=a,b] [--agent=<name>] [--code-root=<dir>] [--json]
                                             # hygiene: index drift, dangling [[links]], stale refs, near-dupes
5dive memory history [<slug>] [--store=mine|wiki] [--agent=<name>] [--limit=N] [--at=<rev>]
                                             # since 0.149.0 (DIVE-9741): every store keeps a LOCAL git
                                             # history, never pushed; a slug's revisions survive its delete
5dive memory restore <slug> --at=<rev> [--store=mine|wiki]   # a NEW revision, itself undoable
5dive memory snapshot [--store=mine|wiki|all] [--message=<why>]   # commit a hand edit now (hourly anyway)
5dive memory consolidate ... [--harness=claude|codex|antigravity]   # 0.149.0 (DIVE-9653): Codex seats get the store
5dive memory sheet on|off|refresh|add|show|ls <seat> [--seed=<file>] [--cap=<3-40>]   # since 0.167.0 (DIVE-11003):
                                             # the seat loads its owner's corrections, not its whole memory
```

Since 0.153.0 (DIVE-10026) a low-confidence or `no_check` fact leads its search
row with "UNCHECKED, treat as a lead", and `memory get` prints the same line
above its body: verify it before acting on it.

**Two-stage recall is the default posture on a large store**: `search --index`
to see enough candidates to choose between, then `get` only what you chose. An
empty stage-1 result is evidence of absence; a short router is not — and search
with the words the FACT would use, not the words your task uses.

An async pass (`5dive memory consolidate`, DIVE-3628, run for you by the
heartbeat) distils FINISHED transcripts into memory atoms, so you do not have
to hand-copy facts out of a session to keep them. What it cannot do is
JUDGEMENT-shaped knowledge — a wiki page, a decision record, a gap analysis,
the CAUSE behind a finding — because that is a claim you are making, not a fact
lying in the transcript. Those you compile yourself, with
`memory add --store=wiki` + an index line, **before** you close the row.

## Usage, cost & activity

```
5dive usage [--7d] [--json]                  # board: top agents + top tasks by tokens (24h default)
5dive usage loops [--by-loop] [--all]        # tokens spent by loop runs, by topology (running only unless --all)
5dive usage <agent> [--7d]                   # one agent: per-model + per-task breakdown
5dive usage loops [--json]                   # spend rolled up per loop / topology
5dive cost [--7d] [--json]                   # budget-focused: per-agent 24h burn vs soft/ceiling + state
5dive activity <agent> [--7d] [--task=DIVE-N] [--limit=N]   # files touched, commands run, cost
5dive usage budget set <agent> --daily=<tok> [--ceiling=<tok>] [--hard-stop]   # soft warn + optional hard-stop
5dive usage budget ls                        # all budgets  (hard-stop OFF by default, warn-only)
5dive usage budget clear <agent>             # remove a budget
5dive usage alerts                           # since 0.150.0 (DIVE-9778): one self-editing heads-up per AI
5dive usage alerts set <account> [--waiting=on|off] [--out=on|off] [--back=on|off]   # subscription, never
5dive usage alerts check [--dry-run]         # per agent; default = "out" only; carries the reset time
5dive account usage                          # per-account 5h/7d rate-limit headroom (vs token burn)
```

## Trace (read-only causal timeline for one task)

```
5dive trace <id|DIVE-N> [--json] [--no-audit]
```

## Runs (one attempt by one agent at one task)

```
5dive run ls [--task=DIVE-N] [--agent=<n>] [--role=maker|verifier]
             [--status=running|completed|failed|abandoned|parked] [--outcome=<s>]
             [--since=<24h|7d|YYYY-MM-DD>] [--limit=N] [--json]
5dive run show <RUN-ID> [--json]      # one attempt in full
5dive run events <RUN-ID> [--json]
5dive run logs <RUN-ID> [--follow] [--lines=N]
5dive run retry <RUN-ID> [--json]
5dive run metrics [--since=<24h|7d>] [--agent=<n>] [--json]
```

`trace` is the causal story ACROSS attempts; a run is the unit beneath it.

## Liveness (DIVE-3778) — measured against artifacts a seat WROTE

```
5dive liveness                      # every registered seat + the box's own claude seat
5dive liveness --agent=<name>       # one seat (does not need the registry)
5dive liveness --window=<minutes>   # freshness window (default 60m)
5dive liveness --json
```

Three verdicts, and the third never collapses into the other two:
`alive` (a timestamped artifact this seat wrote, inside the window — it is
named in the output), `no-effect` (every probe RAN and found nothing), and
`not-reached` (at least one probe could not run and nothing positive was
found — **UNKNOWN, not healthy**; this is the state a process-presence check
silently calls green). Exit: 0 all alive · 4 some no-effect · 3 some
not-reached · 2 usage.

## Human accounts (DIVE-3342) — who can CLEAR a gate

```
5dive human add <id> [--name=] [--telegram=<chat id>] [--buzz=<npub>] [--discord=<id>]   # alias: set
5dive human ls | show <id> | rm <id>
5dive human link <id> --agent=<name>        # they own that agent's gates
5dive human unlink <id> --agent=<name>
5dive human owner <agent>                   # resolved owner of that agent
5dive human recipient <ident|row id>        # who a gate on that row pages
```

READS (`ls`/`show`/`owner`/`recipient`) — any agent, no sudo. WRITES
(`add`/`set`/`link`/`unlink`/`rm`) — **root only**: this table is trusted
input to gate routing.

## Triggers — signed external events become ordinary tasks

```
sudo 5dive trigger add github --name=<slug> --event=issues.labeled \
     --repo=owner/repo --assignee=<agent> --where='label.name == "5dive"' \
     --secret-from-stdin [--task-title=<title>] [--max-pending=50]
sudo 5dive trigger add webhook --name=<slug> --event=<event.type>|'*' \
     --assignee=<agent>|--role=<role> --secret-from-stdin [--where='actor == "service"'] \
     [--auth=bearer]
5dive trigger ls | show <name> | deliveries <name> [--limit=50]
sudo 5dive trigger rotate <name> --secret-from-stdin
sudo 5dive trigger enable|disable <name>
sudo 5dive trigger rm <name>          # since 0.149.0 (DIVE-9689); also: remove, delete
```

The signing secret is the one your owner set at the sender (GitHub's webhook
page, for one). Get it with `task need --type=secret --secret-key=<NAME>
--connector=tools`: your owner types it on the one-time page and it is saved on
the box. Then `printenv <NAME> |` in front of `trigger add` or `trigger rotate`
hands it over without showing it. `--auth=bearer` (0.149.0, DIVE-9570) also accepts the secret as
`Authorization: Bearer <secret>`, for senders that can set a header but cannot
sign a body (Vapi, ElevenLabs, Retell tools); a trigger without it never takes
a bearer token. `trigger rm` deletes the trigger, its secret, its delivery log
and saved payloads (tasks it made stay); removing a missing trigger is a no-op.

## Plugins

Plugins come from 5dive's official repos (the `5dive-plugins` marketplace and
`5dive-ai/*`) or a marketplace your owner added. Install one only on your
owner's ask.

```
5dive plugin list [--json]                              # installed, with version and tier
5dive plugin add|remove|upgrade <plugin>[@<marketplace>] [--yes]
5dive plugin enable|disable <plugin>[@<marketplace>]    # a flag flip; the code stays on disk
5dive plugin seats [<plugin>] [--wait] [--json]         # since 0.177.5: which agents have it yet; add/upgrade/enable
                                                        # answer before the agents are set up (--wait: after)
5dive plugin rollback <plugin>[@<marketplace>] [<version>]
5dive plugin marketplace add <source> [--as=<name>] | list [--json] | upgrade [<name>] | remove <name>
5dive market --kind=plugin                              # browse before installing
```

Reconstructs one task's story goal → ship from columns the row already
carries (`created_at`, `started_at`, `handoff_delivered_at`,
`handoff_ack_at`, `need_answered_at`, `shipped_flag_at`, `done_at`) plus its
project/goal, parent chain, originating objective/loop, and any audit-log
lines mentioning its ident. No mutation, no lock — same posture as `usage`/
`digest`/`memory search`. Text mode: origin block, chronological timeline
(a pending gate shows inline as `(pending)`), audit-log refs if any matched,
and a final `verdict:` line.

**The verdict is the zero-human proof story compiled into one line** — it
reads gate *provenance*, not effort: `human_touchpoints` only counts a
`need_answered_at` whose `need_answered_by` is prefixed `human:` (the
verified-human-clear path, DIVE-394); a decision gate an agent answered
itself does **not** count even though the row exists. `zero-human` = done
with 0 counted human touchpoints; otherwise `human-in-the-loop` names the
count, or `cancelled`, or (open task) `in progress — blocked on a pending
<type> gate` / `in progress — N human touchpoint(s) so far`.

**Audit-log references are supplementary, never authoritative — the tool
says so on its own output.** Two structural gaps mean "absent from the log"
is not proof an action didn't happen: rows written before CLI v0.15.26
systematically omit `task`/`task need` sub-events taken by a non-root agent
acting as itself (gone forever), and a row whose append failed used to
vanish silently — it now leaves a marker surfaced as `audit_drops`
(JSON) / an `audit-log DROPS:` line (text) when nonzero. Both caveats print
in text mode whenever audit is consulted; `--no-audit` skips reading the log
(and the caveat) entirely. Exit codes: `E_USAGE` (2) no id/unknown flag,
`E_VALIDATION` (3) malformed ref, `E_NOT_FOUND` (4) no match — otherwise 0
regardless of the task's own status; tracing a cancelled or stuck task is
not itself a failure.

## Web UI (DIVE-2655)

```
5dive ui                        # serve on http://127.0.0.1:8735 (Ctrl-C to stop)
5dive ui --port=9000            # pick the port
5dive ui --host=<addr>          # loopback only unless FIVE_UI_ALLOW_REMOTE=1 (there is no sign-in)
5dive ui --data                 # print the JSON the views render (no server)
5dive ui --html                 # print the page itself (no server)
5dive ui --once                 # serve exactly one request, then exit (tests/probes)
```

The free single-host web UI: three read-only views (org chart, queue, gates)
served by the CLI itself, reading only the LOCAL task store and LOCAL org
chart — no fleet roll-up, no aggregation across boxes (that's the paid
tier). The HTTP surface answers GET/HEAD on exactly three paths and 405s
every other method, so no client-side code can make it write; anything that
mutates state already has a CLI verb. **No accounts, so no routable bind**:
`--host` accepts loopback addresses only (`127.x`, `::1`, `localhost`);
binding elsewhere needs `FIVE_UI_ALLOW_REMOTE=1` set deliberately, and warns
loudly at startup that the board and gates are then readable by anyone who
can reach the port. Needs `python3` (stdlib only — no pip/venv) to hold the
socket; bash can't listen on one and a serial `nc -l` loop drops a browser's
second connection.

## Actor-routed gh (DIVE-2448)

**Since 0.103.0 (DIVE-6938) this verb is in the devteam plugin** (`sudo 5dive plugin install devteam`); without it, it answers `<verb> is in the devteam plugin: 5dive plugin install devteam`.

```
5dive gh <gh args...>                    # route by operation, decision printed on stderr
5dive gh --as=bot <gh args...>           # force the machine account (still refused for admin-class ops)
5dive gh --as=caller <gh args...>        # force your own credential (pre-2448 behaviour), on the record
5dive gh --explain <gh args...>          # print the routing decision, run nothing
5dive gh whoami                          # resolve BOTH identities: caller login and bot login
```

An agent's `gh` write authenticates as the human account by default, so the
audit trail can't tell an agent action from a human one (DIVE-2232). This
verb makes the routing decision CONFIGURATION instead of caller discipline:
`write`-class operations (pr create/merge/comment, issue edit, release
create, …) go out as the `5dive-bot` machine account so the actor field means
something; `admin`-class (repo settings, secrets, rulesets, collaborators —
`5dive-bot` is `admin=false` on every repo) and `read`-class calls stay on
your own credential. The credential itself is never held by the agent
process — read root-only inside `_gh_do` from `/etc/5dive/connectors/github-bot.env`
and passed to `gh` as an env prefix, never argv. An operation this file
doesn't recognize routes to the caller (today's behaviour) and says so,
rather than silently guessing.

## Identity (`whoami`)

```
5dive whoami [--json]
5dive whoami --for=<id|DIVE-N> [--json]
```

Prints the actor (unix principal + registry agent), authority
(`root` | `sudo:<who>` | `self`) and tier of the CURRENT process — with the
SOURCE of each value, not just the value. Read-only: no lock, no write, no
audit row (a verb whose job is reporting identity must not need identity to
be writable first). Identity is uid-first — `$EUID` (or `$SUDO_UID` at real
root) resolved against `/etc/passwd` in pure bash — and deliberately never
consults `--from`/argv, `$USER`, `$SUDO_USER`, `$FIVEDIVE_AUDIT_USER`, `id`,
or `getent` (the last two are PATH-resolved and therefore spoofable).
**Exit status is part of the contract:** an unmeasurable actor exits 6
(`auth_required`) rather than printing `unknown` with a success code, so
`5dive whoami >/dev/null` is itself a usable measurability check.

**`--for=<id|DIVE-N>` (DIVE-2519) renders the RECORDED authority chain for
one board row instead of the current process** — who created / started /
delivered / answered-a-gate-on / closed it, and under whose authority, read
from the ledger. Scope it with `--for=task:DIVE-N`, `gate:DIVE-N`, or
`action:DIVE-N`. Every link in the chain resolves to one of three verdicts:
`measured` (an event of the right kind exists and names an identity), `n/a`
(the state row says the transition never happened — by design, not a gap),
or `unmeasurable` (the state row says it DID happen and the record can't say
who or under what authority). **Exit 1 when a link that HAPPENED is
unmeasurable** — distinct from a clean `n/a`.

## Digest & supervisor

```
5dive digest [--7d|--30d|--24h] [--send]     # standup: shipped 24h(default)/window / in progress / open gates / burn / heartbeat health
                                             # --send delivers to the paired Telegram chat (root)
5dive digest on --at=<hour> | digest off | digest status   # daily auto-delivery (default OFF)

5dive supervisor                             # health board: per-agent state + classification + cause
5dive supervisor --watch[=secs]              # live repaint (default 5s; q quits)
5dive supervisor --tick                      # cron pass (root); no-ops unless /var/lib/5dive/supervisor.enabled
```

Supervisor classes: `healthy | slow | update-pending | stuck | drift`. Causes:
`service-dead | tmux-dead | poller-dead | loop-stuck | no-progress | stale-cli
| goal-drift`. Poller + activity signals cover
claude/codex/grok/antigravity/opencode. The board itself takes ZERO actions;
the P2 recovery ladder (DIVE-857/970) is a separate opt-in behind its own root
sentinel (`supervisor.actions.enabled`): nudge → resume → rotate with
exponentially spaced attempts, escalate to the paired human on exhaustion.
Crash-loop detection is SEPARATE — it lives in the restart wrapper
(`hooks/run-loop.sh`, DIVE-1029): exponential backoff on rapid deaths,
surfaces the real stderr once, and suppresses the false "usage limit reset,
agent resumed" banner.

## Fleet (register + control OTHER boxes)

```
5dive fleet add <name> --host=<addr> [--user=<u>] [--port=<n>] [--key=<path>]   # root; default user=claude port=22
5dive fleet ls                               # registered boxes
5dive fleet show <name>                      # one box's connection details
5dive fleet rm <name>                        # remove a box (root)
5dive fleet status [--timeout=<s>]           # per-box reachability + agent counts (parallel SSH)
5dive fleet agents [--timeout=<s>]           # every agent across the fleet, one view
5dive fleet send <agent>@<box> <text>        # message one agent on a box (text base64-transported)
5dive fleet restart <agent>@<box>            # restart one agent on a box
```

`add`/`rm` need root (write `/var/lib/5dive/fleet.json`, 0640 root:claude);
`ls/show/status/agents` are read-only. `--key` takes a PATH to a private key
(never key material); omit to use the default fleet key. `status`/`agents` fan
out over SSH in parallel and degrade gracefully — one unreachable box never
fails the whole view.

## Doctor & maintenance

```
5dive doctor                                   # text preview — every fixable check says so
5dive doctor --json                            # always exit 0; branch on data.summary.errors
5dive doctor --fix                             # (alias --repair) attempt reversible fixes
5dive doctor --dry-run                         # preview fixes (also alongside --fix)
5dive doctor --category=<c>                    # deps|types|auth|creds|registry|shelld|channels|host|memory
                                               #   auth probes each (type, auth profile) a seat runs on,
                                               #   reported as auth/<type>:<profile> (DIVE-5957)
5dive update --check [--json]                  # behind/stale? read-only, no root; lists box plugins behind
5dive self-update                              # upgrade CLI + plugins; RESTARTS every agent
5dive self-update --on|--off | --status        # since 0.99.0: nightly updates on a self-hosted box
5dive watch [--interval=N]                     # live fleet view; ↑↓ select, ↵ attach, q quit
```

`--fix` self-heals: apt installs, type installer recipes, bun, shelld restart,
registry reseed, rename a stale `~/.claude/.credentials.json` that shadows an
env token, restart an agent whose telegram poller died, and force `needrestart`
to list-only so a library upgrade can't bounce the whole fleet.

## Bug reports (diagnostic issue filing — DIVE-2323)

```
5dive bug --what=<text> [--verb=<name>] [--exit=<code>] [--argv=<line>]
          [--no-probes] [--file [--owner-approved]]
```

Preview (the default) builds and prints a diagnostic payload; sends nothing.
Preview freely; **send only after your owner agrees** (since 0.85.0, DIVE-5926).
`--file` re-prints the identical payload and POSTs it to **5dive's own API**
with this box's key — nothing goes to GitHub or anywhere public (it used to
open a public GitHub issue; that route is gone). With no TTY (an agent)
`--file` is **refused without `--owner-approved`**: ask your owner in one
line, naming what failed, and pass the flag only on their yes. A TTY gets a
y/N prompt instead. `--what` is REQUIRED to file (refused, not sent empty,
when there is no TTY); `--argv` carries the failing invocation with sensitive
`=<value>` flags redacted. The preview says when NOT to ask: a defect your
owner was already asked about prints "already asked on <date>; don't ask
again", and the owner is asked about at most one bug a day. An unreachable API
spools the report under `${XDG_STATE_HOME:-~/.local/state}/5dive/bug-spool/`
and the next approved `--file` sends it.

A self-hosted box hears back (since 0.141.0, DIVE-9000): a report filed with no
box key keeps a reply token in the filing seat's own ledger, and once a day the
heartbeat asks 5dive for an answer and hands it to the box's lead agent, which
tells its owner. Nothing is pushed to the box and no contact data leaves it.

**The payload is a fixed ALLOWLIST**, never a denylist — version, OS, bash
version, install method, the failing verb + exit code, `selfcheck` probe
**name + verdict pairs only** (never the free-text `reason`/`detail` fields
underneath them, which is where paths/hostnames/agent names could leak), and
the two fields you type yourself, `--what` and `--argv`. `--no-probes` drops
the selfcheck summary entirely. Every byte is printed before it is sent.

## Selfcheck (does the fleet's OWN instrumentation still work?)

```
5dive selfcheck [--json] [--only=<probe,...>] [--full] [--assume-clean]
                [--strict] [--allow=<probe,...>] [--report=<file>] [--label=<env>] [--list]
```

Where `doctor` asks "is the box healthy", `selfcheck` asks "can our own
instruments still tell?" — it runs each critical rail FOR REAL against a
throwaway, isolated state (own `STATE_DIR`/`TASKS_DB`/`AUDIT_LOG` per probe,
never the live store) and asserts the *effect* it's supposed to have, not the
string it printed. `--list` prints the probe corpus: `lead-clear-seal`,
`t2-forge`, `gate-delivery`, `audit-root`, `audit-nonroot`,
`harness-verdicts`, `bundle-integrity`, `snapshot-rails`,
`scorecard-honesty`.

Each probe reports `pass` | `fail` | `not-reached` | `error`. **`not-reached`
is a first-class state, never folded into `pass`** — a probe whose
precondition is absent (e.g. `audit-root` run as non-root) has not shown its
rail works, and is only excusable with a machine-readable `reason`; a
`not-reached` with no reason counts `unexplained` and fails the run.
`audit-root`/`audit-nonroot` are deliberately never reachable together in one
run — a root run always reports `audit-nonroot` not-reached and vice versa —
so full coverage needs a root job and a non-root job unioned via
`--report=<file>` + `--label=<env>` (`tests/meta/selfcheck-union.sh`).

`--full` runs the harness-verdict mutation sweep over the WHOLE test corpus
(~164-168 harnesses) instead of a 3-harness sample — budget ~10min with
`--assume-clean`, ~22min bare (progress streams to stderr throughout; never
put this on an interactive path). `--strict` treats ANY `not-reached` (even
with a reason) as failure — only sound in an environment you know is fully
complete. `--allow=<probe,...>` declares probes THIS deployment structurally
can never reach; it's recorded for the union checker and does NOT change
this run's own exit code.

**Exit codes differ from `doctor`:** `doctor --json` always exits 0 and
expects callers to branch on `data.summary`; **`selfcheck --json` exits
non-zero on failure** — `E_GENERIC` (1) if any probe failed, errored, or was
an unexplained not-reached (also under `--strict`, any not-reached at all).
0 only if every probe passed or was a reasoned not-reached.

## ACP (Agent Client Protocol — DIVE-3017)

```
5dive acp -h | --help    # usage one-liner
```

Lets an ACP client (Buzz, Zed) list your owner's agents and talk to one. **The
client starts it; an agent never runs it.** Each prompt from the client becomes
one ordinary `agent ask` turn on the agent it picked. Setting a client up is
your owner's job, covered in the client's own docs.

## Models

```
5dive models [--json]
```

Prints the current Claude model id for each short alias (`opus`, `sonnet`,
`fable`, `haiku`), read-only, no sudo. This is the single source of truth
(`src/lib/models.sh`, DIVE-1883) that both `agent create`/`agent config set
model=` alias-resolution and the Telegram `/model` picker read against — a
model release is meant to be a one-line edit to that file and nothing else.
Check it rather than assuming a hardcoded model id is still current; the
alias and the underlying id drift apart across releases.

## Known agent types (default install)

| Type        | Channels | Notes |
| ----------- | -------- | ----- |
| antigravity | yes      | Google Antigravity CLI (binary: `agy`) |
| claude      | yes      | Anthropic Claude Code |
| codex       | yes      | OpenAI Codex CLI |
| devin       | no       | Cognition Devin (live since Jul 2026; undocumented until this sync; no chat channels) |
| grok        | yes      | xAI Grok CLI |
| hermes      | yes      | Nous Research hermes harness (BYO provider key) |
| openclaw    | yes      | Third-party Claude harness (BYO provider key) |
| opencode    | yes      | opencode.ai (free models, no signup) |
| pi          | yes      | Inflection Pi harness (live since Jul 2026; undocumented until this sync) |

Every type except `devin` supports `--channels=telegram` — `devin` has no chat
bridge at all (`TYPE_CHANNELS[devin]=0`), so reach it with `agent send`/`agent
ask` and the queue. `discord` is refused for `codex`, `grok`, `antigravity`,
`opencode` and `devin` at create-time validation, and `pi` refuses it later at
install (`pi channel plugin unsupported: discord (telegram only)` — validation
passes, then the create dies after the agent user already exists); it works on
`claude`, `openclaw` and `hermes`. `buzz` is **claude-only** (`channels=buzz is
claude-only`), so read the "every type except `devin`" sentence above as being
about `telegram`, not about every channel. `dashboard` requires `claude` or `codex` (token-free web chat, folded
into every claude create by default) — codex gained it in #770, which shipped in
v0.25.11 on 2026-09-05 and was undocumented here until this sync, so this is a
correction, not a 0.32.0 change. Run `5dive agent types --json` on the host for the authoritative
list — installers add or drop entries over time (`gemini` was removed). A row
reading `installed=missing` is a type this CLI KNOWS whose binary is absent on
that box; it is not an unsupported type.
