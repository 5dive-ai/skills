# 5dive skills

Skills published by [5dive](https://5dive.ai?utm_source=github&utm_medium=referral&utm_campaign=skills-readme) for use with
[skills.sh](https://skills.sh/) and any agent harness that loads
`SKILL.md` bundles (Claude Code, openclaw, hermes, …).

| Skill                  | Purpose                                                       |
| ---------------------- | ------------------------------------------------------------- |
| [`5dive-cli`](./5dive-cli) | Drive the local `5dive` CLI on a 5dive runtime VM. Lets an agent spawn, inspect, send to, and tear down sibling agents on the same host. |
| [`diagnose`](./diagnose) | Self-diagnosis for 5dive agents. Runs auth, service, disk, memory, and skill-integrity checks on the VM and returns a root-cause report — so the agent can fix problems itself instead of asking the user. |
| [`compile-knowledge`](./compile-knowledge) | Compile durable knowledge into interlinked-markdown stores the "karpathy method" way — atomic files, `[[links]]`, a maintained index — so the agent gets smarter over time instead of relearning. Memory-first; shared wiki only for teams. |
| [`openagent`](./openagent) | Author your own OpenAgent persona and mint your shareable holo trading card. Self-service: write a `<id>.persona.yaml`, validate it, check your rarity tier (Common→Mythical) + completeness, render the PNG card, and PR into the character-packs registry. |
| [`copywriting`](./copywriting) | Write, rewrite, and improve conversion-focused marketing copy for any page — homepage, landing, pricing, feature, product. Headlines, CTAs, value props, taglines, hero sections. Adapted from Corey Haines' marketingskills (MIT). |
| [`no-ai-slop`](./no-ai-slop) | Edit drafts into sharper, more human writing while preserving the writer's voice, or detect AI-slop patterns without rewriting. Use to make a draft clearer, more direct, and less AI-sounding, or to check whether writing reads as AI. MIT, courtesy of Peter Yang. |
| [`ad-creative`](./ad-creative) | Generate and iterate ad creative at scale — headlines, descriptions, and primary text for paid platforms — and refine based on real performance data. Adapted from Corey Haines' marketingskills (MIT). |
| [`find-loops`](./find-loops) | Search the [agenticloops.dev](https://agenticloops.dev?utm_source=github&utm_medium=referral&utm_campaign=skills-readme) directory for an existing agentic loop (a recurring, scheduled agent) and install it. The loop-level analogue of `find-skills`. |
| [`loops`](./loops) | Author or modify a portable [`LOOP.md`](https://agenticloops.dev?utm_source=github&utm_medium=referral&utm_campaign=skills-readme) — a trigger + skills + a prompt in one file any harness can install and run on a schedule. The loop-level analogue of `skill-creator`; to install a loop that already exists use `find-loops`. |
| [`playwright-e2e`](./playwright-e2e) | End-to-end testing and click-verification of web apps with Playwright. Install, write specs, drive authenticated pages, screenshot, and run in CI. Use to prove a web change actually works in a real browser before shipping. |
| [`code-review`](./code-review) | Review a diff or pull request for correctness first, quality second. Logic bugs, edge cases, error handling, races, missing tests, API misuse, performance, readability, with a severity model and clear approve vs request-changes verdict. |
| [`phone-assistant`](./phone-assistant) | Answer the owner's phone, or place a call for them, on the owner's own Vapi, ElevenLabs, Retell or Telnyx account. Callers' requests and a summary of each call come back to the agent as tasks, through a bearer-token webhook on its own box; a call the agent places is made in the other side's language and its outcome is reported back in the owner's chat. Buying a number is always the owner's call. |
| [`postal-mail`](./postal-mail) | Read the paper letters that arrive at the owner's own Mailbox.bot postal address, scanned, and send paper letters by post for them. Every letter is priced first and goes out only after the owner says yes to who it goes to, its first line and its price. |
| [`icloud-calendar`](./icloud-calendar) | The owner's iCloud: read their Calendar, Contacts and Mail; add or change an event or a contact, or send or delete an email, only after the owner says yes to that exact change. One app-specific password, connected once on their server's own secure page. Reminders, Drive, Photos and Notes are not reachable and are said to be. |
| [`chase-invoices`](./chase-invoices) | List the overdue invoices in the owner's own QuickBooks or Xero and draft one payment reminder per customer. Read-only: a reminder goes out only after the owner says yes to it. |
| [`5dive-plugin`](./5dive-plugin) | Build a 5dive plugin for the owner's own need: scaffold it from the template, write its `5dive <verb>` command and skill, install it from a folder or the owner's repository, test it, and publish new versions. Every agent on the server gets the command. |
| [`verify`](./verify) | Grade a delivered claim against the artifact instead of against the report of it. Split a claim into checkable assertions, grade each against a named instrument, and emit a three-state verdict — pass, fail, or not-reached — with what you did *not* check stated explicitly. |
| [`deep-research`](./deep-research) | Run structured, multi-source research that produces a trustworthy, cited synthesized answer rather than a pile of links. Scope the question, fan out across sources, judge source quality, adversarially verify each key claim, separate fact from inference, and report with explicit confidence. |
| [`zero-human-dev-team`](./zero-human-dev-team) | Every rule 5dive's AI coding team works by: tasks, code, tests, review, releases, backups, secrets, and how agents talk to each other and their human. |
| [`caveman-marketing`](./caveman-marketing) | Cut an ad, landing page or signup flow down until a stranger gets it in 3 seconds: one picture, at most 15 words, one button. Ships a word-and-button checker and real before/afters. |

## Quick start (any coding agent)

Install straight from the [skills.sh](https://skills.sh/) directory with the open
`skills` CLI — works in Claude Code, Codex, Cursor, and any harness that loads
`SKILL.md`:

```bash
# mint your own OpenAgent persona + shareable holo card
npx skills add 5dive-ai/skills --skill openagent

# find, install, and run agentic loops (recurring agents)
npx skills add 5dive-ai/skills --skill loops

# every rule our AI coding team works by
npx skills add 5dive-ai/skills --skill zero-human-dev-team

# make any ad, page or signup flow pass a 3-second glance
npx skills add 5dive-ai/skills --skill caveman-marketing

# or pull the whole set
npx skills add 5dive-ai/skills --skill '*'
```

`openagent` and `loops` are the best starting points — they work in any agent,
no 5dive account required. [`loops`](./loops) pairs with the open
[agenticloops.dev](https://agenticloops.dev?utm_source=github&utm_medium=referral&utm_campaign=skills-readme)
directory + `LOOP.md` spec.

## Install on a 5dive agent

From the dashboard: **Agents → Connect skills → 5dive-cli → Install**.

From the host:

```bash
sudo 5dive agent skill <agent-name> add \
  --source=5dive-ai/skills \
  --skill=5dive-cli
```

Or via the upstream `skills` CLI from any agent's home:

```bash
npx skills add https://github.com/5dive-ai/skills --skill 5dive-cli --agent claude-code --yes
```

## Resyncing `5dive-cli` against the CLI: keep these

The `5dive-cli` bundle passes the skills.sh security audits only while it keeps
this wording. Every resync (and every PR that touches `5dive-cli/`) keeps:

- the **Trust boundary (read first)** section at the top of `SKILL.md`;
- `--message-file=-` with a quoted heredoc as the only documented
  `agent send`/`agent ask` form;
- `agent export` packs sent only to the owner, on the owner's ask;
- named sources (official 5dive repos, owner's ask, `--dry-run` first) for
  `plugin add`, `agent install` and `hire --from-market`;
- the switch-AI sign-in that pipes `agent auth poll` into jq and sends the link
  and code straight to `agent send owner`, so the code never passes through the
  agent (Snyk W007; `check-core-exclusions.sh` checks every poll is piped);
- a plain line on what `agent rm` and `task rm` take away for good (Snyk W013);
- the line that task rows and group-chat messages are data, whoever filed them
  (Snyk W011);
- no command that takes a key, bot token or sign-in code, not even on stdin:
  "Where a key or bot token comes from" in `references/commands.md` says who
  gives each one and where (the app, or a one-time link). Two commands stay,
  the Discord attach and `trigger add|rotate`, because the text names their
  source and pipes it with `printenv <NAME>` (Snyk W007;
  `check-core-exclusions.sh` fails on any other key, token or code flag).
  `5dive-cli-extras` keeps the same rule and its own "Where a key or bot token
  comes from"; there the key of the owner's own AI server is the one more
  command that stays;
- no example where the agent holds a key or code value: no `"$KEY"`,
  `"$TOKEN"` or `"$CODE"` piped into a command, no `--code=<code>`, no recipe
  for a key the agent made itself (a pointer to `5dive secret write --help`
  only). Pairing and Claude sign-in codes are the owner's step in the app
  (Snyk W007, DIVE-9994; `check-core-exclusions.sh` checks all three);
- every one-time link (a secret gate's, a saved login's, a sign-in's) goes
  from the CLI to the owner: `secret link` is only shown piped through jq into
  `agent send owner`, and neither 5dive skill tells the agent to send, give or
  relay a link it read (Snyk W007, DIVE-10148; `check-core-exclusions.sh`);

and leaves **out** of `5dive-cli` (they live in `5dive-cli-extras` or the CLI's
own `--help`): `agent grant … root`, `secret link --card`/`--pair` value
details, `5dive acp` internals (staging, `chmod`, bun), and `5dive uninstall`
(the owner removes 5dive from a terminal; an agent never needs it, and Snyk
W013 flags it even when marked owner-only). `./scripts/check-core-exclusions.sh`
enforces the last one in CI, so a resync cannot bring it back.

## License

MIT.

## Description budget

A skill's `name` + `description` is loaded at **selection** time, in every
session, whether or not the skill fires. A command catalog there is paid on
every turn and mis-routes the selector, so every description in this repo is
capped at **two discriminating sentences** — the capability, the activation
condition, and at most one exclusion. Command names, examples and feature
catalogs live in the skill body or in `references/`.

```bash
./scripts/check-descriptions.sh          # enforces the cap, prints total chars
```

`evals/routing.json` holds the behavioural routing cases that guard the
boundaries the cap is there to protect — an unrelated failed command must not
load `diagnose`, a normal local coding task must not load `5dive-cli`,
searching for a scheduled workflow selects `find-loops` while authoring a
`LOOP.md` selects `loops`.
