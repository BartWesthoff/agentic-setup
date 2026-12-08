# AXI — Agent eXperience Interface (kunchenguid/axi)

Source: https://github.com/kunchenguid/axi (2.3k★) + website axi.md.

## What it is

A **new paradigm** for agent-native CLI tools — 10 design principles that treat
token budget as a first-class constraint. Higher accuracy with lower token cost
than both MCP and regular CLI.

Results (Claude Sonnet 4.6):
- Browser (490 runs): chrome-devtools-axi 100% success, $0.074, 21.5s, 4.5 turns
  vs chrome-devtools-mcp 99%, $0.101, 26.0s, 6.2 turns.
- GitHub (425 runs): gh-axi 100% success, $0.050, 15.7s, 3 turns vs gh CLI 86%,
  $0.054, 17.4s, 3 turns; GitHub MCP 87%, $0.148, 34.2s, 6 turns.

## The 10 principles

1. **Token-efficient output** — TOON format (~40% token savings over JSON).
2. **Minimal default schemas** — 3–4 fields per list item, not 10+.
3. **Content truncation** — truncate large text with size hints + `--full` escape.
4. **Pre-computed aggregates** — aggregated counts/statuses eliminate round trips.
5. **Definitive empty states** — explicit "0 results", not ambiguous empty output.
6. **Structured errors & exit codes** — idempotent mutations, structured errors,
   no interactive prompts, fail loud on unknown flags.
7. **Ambient context** — install opt-in session integrations first, then offer
   an on-demand skill.
8. **Content first** — running with no arguments shows live data, not help text.
9. **Contextual disclosure** — include next-step suggestions after each output.
10. **Consistent way to get help** — concise per-subcommand reference.

## Official AXIs (catalog)

- gh-axi — GitHub operations (issues, PRs, workflow runs, releases).
- chrome-devtools-axi — browser automation (navigate, click, fill, extract).
- lavish-axi — human review of agent-generated HTML artifacts.
- quota-axi — LLM subscription quota/usage windows.

Community AXIs: adb-axi, jj-axi, but-axi, npm-axi, sqlite-axi, slack-axi,
gws-axi, harvest-axi, specops, gitsheets-axi, metabase-axi, otter-axi,
notion-axi, clickup-axi, databricks-axi, aws-axi, docker-axi, doctl-axi,
dynamodb-axi.

## How it fits our stack

- **Build our tools/skills agent-ergonomic** — the 10 principles are the rubric
  for any CLI tool or skill we build. Token budget first-class.
- **gh-axi / chrome-devtools-axi** — use for GitHub + browser automation in our
  factory and harnesses (lower token cost than MCP/CLI).
- **lavish-axi** — pairs with our HTML-output preference (AGENTS.md): agent
  generates HTML artifacts, lavish turns them into collaborative review surfaces.
- **quota-axi** — agents see LLM quota windows (routing-aware).
- The principles also inform the factory's reviewer skill and the personas:
  every skill/tool should be agent-ergonomic.

## Status

- **gh-axi: INSTALLED** (2026-12-08) for omp + Claude Code.
  - CLI: `npm install -g gh-axi` (symlinked into `~/.local/bin` so it is on PATH).
  - Claude Code skill: `npx skills add kunchenguid/gh-axi --skill gh-axi -g`.
  - Ambient session hook: `gh-axi setup hooks` (SessionStart in `~/.claude/settings.json`). Restart Claude Code to pick it up.
  - Usage note added to `AGENTS.md`.
- chrome-devtools-axi, lavish-axi, quota-axi: not installed (candidates).
- The 10 principles stay the rubric for building our tools/skills.

## Building your own AXI - axi-axi

`axi-axi` (kunchenguid) is the meta-tool: it scaffolds a new AXI for your own use case and runs compliance checks against the 10 principles. Use it when you build a CLI tool or skill for this stack, so the tool is agent-ergonomic from the start. Install it with the skills CLI like the other AXIs; see the kunchenguid/axi catalog for the exact source.
