# TODO — things to check later

Items collected from tweets/threads that are worth revisiting. Not applied yet — check when relevant.

## Hook performance optimization (dreamyskyline)

dreamyskyline (2128539761963098374, Dec 03): "Save ~250ms on every Claude Code bash call by putting your Python hooks in one C binary. 251ms -> 4ms (Linux), 2ms (Mac), same safety checks."

Four fixes, zero safety cut:

1. **Replace Python PreToolUse/PostToolUse hooks with one compiled C binary** — 251ms -> 4ms on Linux, 2.3ms on Mac. Same safety checks. (docs: code.claude.com/docs/en/hooks)
2. **Split session-start checks onto a tiny cache, skip vault hints in worker lanes** — 5.3s -> 220ms.
3. **Swap full SQLite backups for VACUUM INTO + zstd under a memory cap, gate parallel builds on /proc/pressure/cpu (PSI > 40%)** — sqlite.org/lang_vacuum.html, docs.kernel.org/accounting/psi.html.
4. **Strip boilerplate from subagent worktree CLAUDE.md files** — 15.7 KB -> 195 B.

**Relevance check:** Our hooks are session-lifecycle shell scripts (SessionStart/SessionEnd), not per-tool-call PreToolUse/PostToolUse hooks. The C-binary win (fix 1) does NOT match our architecture. Fix 4 (strip subagent CLAUDE.md boilerplate) is the only piece that could help our factory/subagent work. Check when building factory subagents.

**Status:** Not applied. Reference only. Check later if relevant.

## Cut work token burn with Jev-style decision models (local model on 8GB)

Goal: stretch the Claude Code quota at work by moving cheap decisions off the
frontier model onto System One / Jev-style typed-decision models, served by a
local model on 8GB. Complements docs/jevgrep.md (which already picked jevgrep
for Claude Code's exploration tokens); this adds dispatch + compaction.

Levers:

1. **firstmate typed dispatch resolution** — `FM_DISPATCH_PROVIDER`
   (typesafe | systemone | openrouter | openai) + `FM_DISPATCH_MODEL`. Offloads
   crewmate/scout routing from the captain's context to one short decision-model
   turn ("the rule match firstmate otherwise reasons out in its own context
   becomes one short tool turn"). `systemone` takes `FM_DISPATCH_BASE_URL` (a
   local llama.cpp / hosted System One host), so the 8GB local model hosts the
   endpoint and routing stays local + free. Rules come from
   `config/crew-dispatch.json`; off by default. (firstmate `configuration.md`
   §"Typed dispatch resolution"; `bin/fm-dispatch-resolve.sh`.)
2. **Jev-based compaction** — `fast-jev-compaction` (Claude Code) /
   `pi-fast-jev-compaction` (omp/Pi) replace lossy LLM compaction summaries with
   Jev keep/drop decisions, verbatim. Cuts compaction tokens and stops file
   paths / exact errors vanishing. Needs `TYPESAFE_API_KEY` or a local System One
   host.
3. **Fleet caps** — 1–3 crewmates, standing low/intermediate effort (the dominant
   token lever).

8GB / open question: Jev itself is not open-weights (docs/jevgrep.md). For the
8GB local model to serve firstmate's `/v1/systemone` Choice shape, host a
compatible decision endpoint (or a small local LLM that answers the Choice
requests). Confirm which model fits 8GB and whether it serves the System One
shape, or fall back to `typesafe`/`openrouter` with a key.

**Relevance check:** matches the work quota problem; firstmate is the work
captain (docs/firstmate.md); Basalt/Bonsai are >8GB, so 8GB is for a new small
decision/routing model, not the existing engines.

**Status:** Not applied. Work action — stand up local decision-model dispatch +
compaction; resolve the 8GB model/endpoint.
---

## Agentic setup todo — tweets added 2026-12-10

## Todo — agentic setup (moved from todo list)

Added 2026-12-10. These tweets now live here; originals can be deleted from

the personal todo list. Items 1–7 below. Rust-tweet items 1–14 are above;

cross-cutting overlap notes are per item.

### T1. Prompt Cache Control for Claude Code — trial install

- Tweet: https://x.com/dani_avila7/status/2106455605925822967 — Daniel San (@dani\_avila7)
- Tweet text: "Absolutely recommend using Cache Control in Claude Code / Probably one of the Mods that will save you the most tokens and help keep your sessions going much longer / It adds this bar for Claude's 5 minute cache and sends notifications to help keep the cache warm" (install command shown in video).
- Technique: Claude Code **mod** (`observability/prompt-cache-control`). Passive meter, not a cache writer: shows cache % read/wrote/new per request, countdown to TTL lapse (5m or 1h), `/cache` per-turn table, toast at 60/10/3/2/1s left (prompts ≥20k). Names miss cause: expired, model/effort/toolset prefix change. Suggests `/compact` or `/clear` when expired on large prompt.
- GitHub: https://github.com/davila7/claude-code-templates (component `cli-tool/components/mods/observability/prompt-cache-control`)
- Install: `npx claude-code-templates@latest --mod observability/prompt-cache-control`
- Where usable: Claude Code only (not omp/Pi/Grok crewmates). Primary firstmate session especially: parked/idle while crew works, return after hours = next message rewrites whole prompt unless `/compact` first.
- Checked here: Claude Code 2.1.339 (mods need ≥2.1.287), not installed, no `promptCacheTtl` override set, idle-compaction flag `tengu_sunny_locket` = `off` (built-in protection absent), firstmate already loads own mods (`~/firstmate/.claude/mods/firstmate-calm`) so mod mechanism proven in this setup.
- Decide first: install from `~` user scope, NOT inside `~/firstmate` repo tree. Config: `band: true`, `toast: false` in fleet (parked sessions cannot act on toasts; dummy keep-warm messages fight firstmate supervision). Verify TTL source line in `/cache` (subscription likely 1h, not tweet's 5m). Optional: set `"promptCacheTtl": "1h"` explicitly in user settings.
- Action: \[ \] Trial-install, run 1 week, judge by expired-cache events caught.

### T2. ConvertX — self-hosted file converter (1000+ formats)

- Tweet: https://x.com/GithubProjects/status/1999366122890838240 — GitHub Projects Community (@GithubProjects)
- Tweet text: "Open-source, self-hosted file converter for 1000+ formats" (project named in photo).
- Technique: Not an agent technique. Self-hosted web service (TypeScript/Bun/Elysia, Docker) wrapping many converters (FFmpeg, ImageMagick, LibreOffice, Pandoc, Calibre, Inkscape…) behind one upload/convert UI, multiple accounts, batch conversion.
- GitHub: https://github.com/C4illin/ConvertX — \~19.8k stars, AGPL-3.0, actively pushed.
- Where usable: Personal/team infra. Replace sketchy ad/privacy-hostile online converters; agents/crews could call it as a conversion utility instead of installing every converter locally.
- Decide first: which host runs it (Docker), who accesses (LAN/VPN only vs public), AGPL-3.0 terms acceptable for team use. Nothing to decide re firstmate/Claude — do not wire into crew path unless a conversion need appears.
- Action: \[ \] Deploy on homelab/private host if wanted; low priority, standalone infra item, not agentic setup proper.

### T3. /codebase-design + /zero-tech-debt — pre-PR skill gate

- Tweet: https://x.com/iamsahaj_xyz/status/2105746013709631735 — Sahaj (@iamsahaj\_xyz)
- Tweet text: "I don't push a single PR that doesn't use /codebase-design and /zero-tech-debt". Related tweet by same author: `/zero-tech-debt` install via `npx skills add jnsahaj/skills`.
- Technique: Two review/design skills run before pushing a PR.
    - `codebase-design` (Matt Pocock): shared vocabulary for **deep modules** — module/interface/depth/seam/adapter/leverage/locality; small interface, much behavior behind it, placed at clean seam, testable through interface.
    - `zero-tech-debt` (jnsahaj): rework the change from intended end-state, not historical path — state end state, search real callers, delete caller-less compatibility cruft (modes/flags/wrappers/fallbacks), one clear flow over mode flags, shared rules in one place.
- GitHub: https://github.com/mattpocock/skills (`skills/engineering/codebase-design`) · https://github.com/jnsahaj/skills (`skills/zero-tech-debt/SKILL.md`)
- Where usable: Every crew ship task before PR, as skill checklist in Claude Code/omp. Complements earlier ast-grep/typestate deslopping rule (item 14 above): ast-grep finds duplication mechanically, these judges at design level.
- Decide first: install scope (global user skills vs per-project `.agents/skills`), and hard boundary — `zero-tech-debt` deletes compatibility paths, so forbid it on public APIs/libraries with external users (scope: app/internal code only; firstmate captain-approval rules stay on top). Decide which skill owns vocabulary disputes (codebase-design glossary wins).
- Action: \[ \] Install both skills, pilot on next 3 crew PRs, then make pre-PR gate standard.

### T4. /untangle-codebase — whole-codebase structural refactor skill

- Tweet: https://x.com/mazeincoding/status/2118378945557004477 — maze (@mazeincoding); skill link in author's reply: https://github.com/caldoai/skills/blob/main/skills/untangle-codebase/SKILL.md
- Tweet text: "introducing /untangle-codebase / say goodbye to messy code: leaky abstractions, copy paste, temporary workarounds, useless wrappers, and more."
- Technique: Manual-invocation skill (`disable-model-invocation: true`) for one-pass whole-codebase refactor. Asks user about two additions (remove restating comments; remove/repair tests that can't catch bugs). Lists every problem under three headings — hidden links (must change together, invisible), needless links (coupled for different reasons), surplus (wrappers/dead/speculative generality) — plus special cases. Redesign from first principles, fix everything, then subagents re-sweep until nothing worth fixing remains.
- GitHub: https://github.com/caldoai/skills (Caldo, \~1.7k stars)
- Where usable: Dedicated messy-repo cleanup task, run by crew in one treehouse worktree as scout→ship sequence. Not a per-PR tool.
- Decide first: target repo and optional area argument; whether to enable comments/tests additions (tests deletion variant is dangerous — only with strong suite); token budget/runaway limit (skill says repeat until done — set explicit stop); overlap resolution — one cleanup method per repo: untangle = structural whole pass, T3 zero-tech-debt = per-change, T5 improve = audit+plans only.
- Action: \[ \] Pick smallest messy repo as pilot, run with explicit scope + budget cap, review decision log before fixes land.

### T5. /improve — expensive model audits, cheap model executes (shadcn)

- Tweet: https://x.com/GithubProjects/status/2121132207792423201 — GitHub Projects Community (@GithubProjects)
- Tweet text: "Your best model keeps re-deriving the same fixes, so run /improve in the repo to get a findings table, then turn chosen findings into plans a cheaper model can execute. Explore it here: https://osp.fyi/improve"
- Technique: Agent skill, split advisor/executor. `/improve` maps repo (stack, build/test/lint commands = verification gates, intent docs ADR/PRD/CONTEXT.md), fans out parallel audit subagents over 9 categories, vets findings itself (false positives dropped, rejections recorded with reasons), returns prioritized findings table (category/effort/confidence). Selected findings become self-contained `plans/*.md` specs: current-code excerpts, exact steps, machine-checkable gates, out-of-scope lists, STOP conditions, stamped git commit for drift check. Skill itself never implements. Variants: `quick`, `deep`, `security|perf|tests|bugs`, `branch`, `next`, `plan`, `review-plan`, `execute`, `reconcile`, `--issues`.
- GitHub: https://github.com/shadcn/improve — \~12.3k stars. Install: `npx skills add shadcn/improve`
- Where usable: **Direct fit with firstmate**: firstmate already = expensive captain + cheap crewmates in isolated treehouse worktrees. `/improve` adds durable `plans/` handoff artifact + findings memory (rejected findings don't return) that firstmate dispatch lacks.
- Decide first: don't double-orchestrate — use `/improve execute` (skill's own executor) OR hand plans to firstmate as ship-task briefs, not both. Decide whether `plans/` is committed or gitignored per repo; which model is advisor (Claude primary) vs executor dispatch profile; intent-docs presence (CONTEXT.md/ADRs improve quality).
- Action: \[ \] Pilot `/improve quick` on one repo, hand 2 plans to firstmate crews, compare vs captain-written briefs.

### T6. ty — fast Python type checker (15× mypy claim)

- Tweet: https://x.com/GithubProjects/status/2124204955720679455 — GitHub Projects Community (@GithubProjects)
- Tweet text: "Open-source Python type checker that's 15x faster than Mypy" (tool named in photo).
- Identification: **ty by Astral** — https://github.com/astral-sh/ty (\~20.6k stars, Rust). Confidence high but photo itself was not OCR-verified; date fits (tweet Nov 2026, ty 1.0 announced 2026-12-01: https://astral.sh/blog/ty-1.0). Third candidate in same class: Meta's Pyrefly — check photo if certainty needed.
- Technique: Rust-written type checker + language server, mypy/Pyright alternative. Speed = fast agent/CI feedback loop: independent test reported 0.06s vs mypy 0.76s on same code (\~15×). 1.0 release reports low false-positive/false-negative counts vs mypy baselines, incl. strict-mode-style rules.
- Where usable: Any Python project in the fleet: crew verification gate, editor LSP diagnostics, CI. Speed matters most where agents loop build→check→fix.
- Decide first: parity audit on actual Python repos before dropping mypy/Pyright (rule coverage still differs; "one catch" per independent tests = false positives on some patterns); run dual-checker period; config home for `[tool.ty]` in pyproject; only relevant if Python repos are in agentic fleet — Rust/Lean repos unaffected.
- Action: \[ \] On one Python repo: run ty alongside current checker, diff findings, decide keep/replace.

### T7. MCP Code Mode — replace many MCP tools with one JS `run` tool

- Tweet: https://x.com/KasparsDancis/status/2127255201946194077 — Kaspars Dancis (@KasparsDancis)
- Tweet text: "replacing all MCP tools with a single 'run' tool that lets agents execute JavaScript cut the token usage by half, made it faster and improved eval scores / Anybody else doing this?" (self-reported, no linked eval/repo in tweet).
- Technique: **Code execution with MCP** (Anthropic engineering post, Nov 2025; Cloudflare "Code Mode"; Docker MCP Code Mode). Instead of advertising one tool per operation (every name+description+schema costs prompt tokens, and every intermediate result lands in context), server exposes **one** `execute_code`/`run` tool. MCP operations become a typed JS/TS API inside a sandbox; model writes code that loops/filters/aggregates server-side; only final result enters context. Anthropic reports up to 98.7% context reduction in their benchmark setup; author's "halved" claim is his own anecdote.
- References: https://www.anthropic.com/engineering/code-execution-with-mcp · https://developers.cloudflare.com/agents/model-context-protocol/guides/build-codemode-mcp-server · https://docs.docker.com/ai/docker-agent/features/code-mode
- Where usable: Only where Claude Code/agents connect to MCP servers with many tools or large returns (e.g. GitHub, browser, database, SaaS MCPs). Does NOT apply to firstmate internals (bash hooks/scripts are not MCP tools).
- Decide first: (1) Inventory: which MCP servers are actually configured here, tool count, token share — if small, skip entirely. (2) Sandbox: Cloudflare Workers-style codemode SDK vs Docker MCP gateway vs own QuickJS/Wasm isolate; model-written code executes with server credentials — allowlists, no filesystem/network beyond server, timeouts. (3) Typed API surface generation/maintenance. (4) Eval before/after on own tasks (author's numbers are unverified).
- Action: \[ \] Inventory MCP usage first; experiment only if tool-token share is material.

### Overlap / priority order for T1–T7

1. T5 improve (fits firstmate model directly) and T3 skills (cheap, immediate) first.
2. T1 cache-control trial in parallel — passive, near-zero risk.
3. T4 untangle only as bounded pilot on one messy repo.
4. T7 code-mode only after MCP inventory proves token cost.
5. T6 ty only if Python repos in fleet. T2 ConvertX standalone infra, unrelated to agentic setup.
