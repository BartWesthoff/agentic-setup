# Kun Chen (@kunchenguid) — lessons

Profile: creator of @getinfinitary, @myfirstmate, @theSSHHIP. Bellevue, WA.
~46k followers. L8 engineer, mostly good tips. Linktree: linktr.ee/kunchenguid.
GitHub: github.com/kunchenguid (many repos, see below).

## The self-improve tweet (2114772499686998221, Oct 26 2026)

"you can make almost any program self-improve btw"
1. Prompt your agent: "help me plan comprehensive logging such that we can
   replay what the user experienced, meaningful internal operations, and
   visible outcomes"
2. Setup a daily loop: "analyze my logs from this program in the past 24h
   thoroughly, identify broken behaviors, user friction, inefficiencies, and
   propose improvements sorted by estimated impact"
3. Watch your code get better every day.
If the program collects telemetry from users → aggregated analysis is even
better.

Lesson: a **self-improvement loop** for any program. Logging that lets you
replay user experience + internal operations + visible outcomes; a daily
agent loop that analyzes the logs, finds broken behaviors/friction/
inefficiencies, and proposes improvements sorted by impact. This is a
monitoring + improvement skill. It pairs with the factory (the factory's
release-trigger loop can include a self-improvement pass) and with monitoring
(ghumare64's S3/billing checklist).

## His other threads (all real, not jokes)

- **2064196342248030352** — "DO NOT ASK YOUR AGENTS TO DO TDD!" Empirical:
  AI-written unit + integration tests proven unhelpful on the deepswe eval
  set (ProgramBench, GPT 5.5 in Codex). TDD harmful for coding agents.
  Note: he explicitly says human-written tests are fine; the ban is on
  AGENT-written tests. (This is the source our testing policy already cites.)
- **2090463366762676732** — "Grok Ship" software factory within Grok Bot.
  Repo: kunchenguid/grok-ship. Installs: Firstmate captain + global skills
  (lavish-session, adversarial-review, project-management, ahoy) + local
  sqlite DB + per-project crewmate template. Factory ships never merge
  without the captain's word; wired triage crewmate may auto-merge corrective
  or opt-in work only (green CI, VISION aligned, not default-behavior, not
  security, not new-default, not cannot-tell). Three computers: user's machine
  (bots never execute there), shared Grok Bot VM (runs all agents), Cursor
  cloud agents (ephemeral VMs for project work).
- **2067650728290824269** — "Firstmate" — talk to one agent, ship with a
  crew. Repo: kunchenguid/firstmate (9.4k stars). It's a FOLDER, not a
  harness/skill/CLI: clone it, run your agent in its directory, its AGENTS.md
  guides your harness to become your firstmate. You tell it what projects to
  work on. Solves "mentally exhausting to juggle between all agent sessions."
- **2054600854553206992** — npm supply-chain hardening: don't use any
  third-party package versions that are just published. Guardrail: 7-day
  minimum release age on the package version. npm ci enforces the lockfile but
  not the policy; enforce with tools.
- **2047042638625558860** — org-chart simulation: asked each org to build and
  ship a web spreadsheet; results blew his mind. Full report + 107 merged PRs
  open sourced (github.com/kunchenguid/or...). Apple hub-and-spoke = Steve the
  bottleneck (judge 3.00, 24 rounds, 7.2M tokens).
- **2043511416448307378** — Claude Code settings.json snippet to make CC
  behavior more stable.

## His repos (for the factory / personas)

- **firstmate** (9.4k★) — talk to one agent, ship with a crew. The captain
  pattern. Our factory's captain = this.
- **grok-ship** (214★) — software factory on Grok Bot. The factory pattern
  (captain + crewmates + sqlite DB + skills). Our factory scaffold already
  mirrors this.
- **axi** (2.3k★) — Agent eXperience Interface: 10 design principles for
  agent-ergonomic apps; token budget as first-class constraint. Higher
  accuracy + lower token cost than MCP and regular CLI. Relevant to how our
  tools/skills should be built.
- **no-mistakes** (9.4k★) — "git push no-mistakes" — a guardrail on pushes.
- **backpass** (1.5k★) — "You don't write AGENTS.md. You train it with
  gradient descent." (AGENTS.md training pattern.)
- **runner-up** (389★) — GitHub Actions runners on your own machines, one
  fresh container/VM per job. Eliminates cloud CI bill. (Pairs with our
  factory's self-hosted runner note.)
- **treehouse** (2k★) — manage worktrees without managing worktrees.
- **gnhf** (4.3k★) — "Before I go to bed, I tell my agents: good night, have fun."
- **lavish-axi** (4.7k★) — HTML is the new markdown; lavish is the editor for
  HTML artifacts. (Pairs with our HTML-output preference in AGENTS.md.)
- **vision** (530★) — agent skill that mines repo history to draft a vision
  document, stress-tests it with hard hypotheticals, iterates on an
  interactive review board. (Pairs with the factory's VISION.)
- **quota-axi** (185★) — let agents see your LLM subscription quota windows.
- **chrome-devtools-axi** (466★) — agent-ergonomic browser automation.

## What we can use

1. **Self-improvement loop** (the tweet) → a monitoring/improvement skill:
   comprehensive logging + daily analyze-and-propose loop. Feeds the factory
   and the monitoring persona.
2. **Firstmate captain pattern** → our factory's captain = talk to one agent,
   ship with a crew. The factory scaffold already mirrors grok-ship.
3. **AXI principles** → build our tools/skills agent-ergonomic (token budget
   first-class). Relevant to the factory's reviewer skill and the personas.
4. **TDD debunk** → confirms our testing policy (agent-written tests banned;
   human tests fine). Already cited in docs/testing.md.
5. **Supply-chain guardrail** → 7-day minimum release age on package versions;
   relevant to bootstrap.sh / dependency installs.
6. **Vision skill** → factory VISION drafting/stress-testing.

## Status

Reference only. Not implemented. Lessons recorded for the factory, monitoring
persona, and testing policy. The self-improve tweet is the headline lesson.
