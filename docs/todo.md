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

the personal todo list. Items 1–8 below. Rust-tweet items 1–14 are above;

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

### T8. Jalal Ashrafi — deterministic PR-babysitting loop, agents only for fixes

- Tweet: https://x.com/jalalash/status/2121385766467350670 — Jalal Ashrafi (@jalalash, Atlassian)
- Tweet text: "Planning to share my agentic set up in parts. To start with going to write up about my pr baby sitting which is almost hands-free now, killing lots of distractions. Stay tuned, will share this weekend!"
- Follow-up: https://x.com/jalalash/status/2122066461007175851 (15 Nov 2026) — article "Stop babysitting your PRs": https://x.com/jalalash/article/2122066461007175851
- Follow-up text: "i took a day off. my PRs kept moving. 129 PRs in a few weeks. 118 fix requests to my agents. 24 nudges to reviewers. and the loop running it has no AI in it. part 1 of my agent setup, and how to build yours"
- Technique: Builder agents raise PR, grade risk, add trace footer, then stop driving it. A plain-code loop (no model) runs every few minutes: snapshot all open PRs → put each PR in exactly one state bucket by fixed rules → pick at most one next action per PR → check ledger to avoid duplicate actions. An agent is called only when a fix is needed, routed via the footer link to the exact session that authored the code (footer on PRs, comments, commits, docs, chat), so the fixer already has context.
    - Risk grade at PR creation (he uses `/blast-radius` from pstack): Low = docs/tests/flag-off features; Medium = build scripts, some configs; High = data loss, secrets, auth, turning flags on.
    - Human control: central "Brain Desk" page; loop asks a numbered merge question, reply = number, added note wins.
    - Reviewer nudges (configurable rules, templated wording, no LLM needed): no human review for 4h → nudge; only non-approvers, bots excluded; if comments addressed and nobody returns, ask again; max 2 nudges, 3 days apart, third needs his confirmation; working hours only (fixes run at night).
    - Reviewing others' PRs: separate reviewer agent, one brief per new commit (push stales prior review), may consult domain owner. Trust ladder: L0 write reviews locally only → L1 post comments with permission → L2 auto comments, human approves → L3 auto-approve low-risk. Same ladder for his own PRs.
    - Claimed results (self-reported): 129 PRs in a few weeks, 118 fix requests, 125 reviews on 66 PRs, 24 nudges, zero reverts; PRs kept moving on his day off. Later post shows his multi-agent dashboard "rex" (agents built it and live in it; names changed): https://x.com/jalalash/status/2128668499488980994 — runner/tool details promised in later parts, not yet written up.
- Where usable: firstmate/captain loop analog. Deterministic poller over crew PRs is the missing cheap layer between captain checks: snapshot → state bucket → one action → ledger, escalating to owning crew agent only for fixes. Reviewer-agent + trust ladder maps to crew review requests; numbered-question desk maps to captain-approval flow.
- Decide first: state taxonomy and rules per repo; ledger home (per-repo file vs fleet-wide) and dedupe key (PR + commit + action); trace footer format linking PR back to crew session/treehouse; adopt risk-grade criteria at PR-raise time; start trust ladder at L0 and earn up per repo; nudger caps (working hours, max nudges) before enabling.
- Action: \[ \] Build loop v0 read-only (snapshot + state bucket + ledger, report only); then enable fix-routing to owning crew; enable reviewer nudges last.

### Overlap / priority order for T1–T8

1. T5 improve (fits firstmate model directly) and T3 skills (cheap, immediate) first.
2. T1 cache-control trial in parallel — passive, near-zero risk.
3. T8 PR-babysitting loop v0 read-only (snapshot + state bucket + ledger, report only); fix-routing and nudges only after that proves clean.
4. T4 untangle only as bounded pilot on one messy repo.
5. T7 code-mode only after MCP inventory proves token cost.
6. T6 ty only if Python repos in fleet. T2 ConvertX standalone infra, unrelated to agentic setup.

---

## Inference speed optimisation — tweets added 2026-12-10

18 tweets, grouped. Hardware + speeds stated per tweet; missing = not in
tweet text [photo/video only]. Our reference machine for relevance checks:
RTX 5070 12 GB, Basalt engine, Qwen4-35B-A3B local (see README).

**Team hardware & bench protocol (2026-12-10, answers to open questions):**

- Personal PC: RTX 5070 12 GB (Basalt, Qwen4-35B-A3B).
- Working machine: 2× RTX 3090 + 1× RTX 4090 — I5 (q4x dual-3090), I9/I7 (Strata 3090 batching
  1,072 tok/s @2×3090), I8 (NInfer 4090) are directly testable here. Note q4x expert-split
  uses both 3090s for one stream; Strata batching/replicas may suit 4-stream protocol better.
- Test machine: RTX 3070 (8 GB) + AMD CPU — low-VRAM entries only: Strata 8–12 GB sm_86 setups
  (I9), GSQ IQ2/IQ3 small quants (I14/I15 quality curve). AMD RAM bandwidth is the ceiling
  input for I2 skill calc here.
- Benchmark protocol: **4 concurrent streams, 256K context.** Most tweet numbers are
  single-stream / short-context — NOT directly comparable. Re-measure candidates under
  4×256K protocol; report aggregate tok/s, per-stream tok/s, and TTFT/prefill at 256K.
  Closest existing protocol-shaped numbers: Strata batching (I9), q4x replicas mode (I5).
- Macs: team develops on M5 Air; personal M5 Pro. I10 uzu (macOS 27, M5 Max bench) needs
  re-measure on M5 Air; I12 Merc memory-cap mode relevant to Air RAM tiers. I17 Neuralithic
  ASR was measured on M5 Pro = exact personal hardware — directly replicable.
- Speech work is planned: I17/I18 are active items, not watchlist. Trial both on M5 Pro,
  same audio set, compare ×realtime + WER.

### Apples-to-apples: Qwen4-35B-A3B single-stream decode (main comparable group)

| Setup | Hardware | Decode tok/s | Prefill tok/s | Context | Notes |
|---|---|---|---|---|---|
| Basalt + lossless speculative (selzer25) | 1× RTX 5090 (32 GB) | 1,083 claimed, 1 user | — | — | 198 → 1,083 (5.46×) over 24 versions. Method/thread unverified; independent 5090 dataset max single-stream was 538 tok/s (2026-12-07). Treat as unverified outlier until method checked |
| Strata fork, GSQ-RCO (alesha-pro) | 1× RTX 3090 (24 GB) | 265–1,039 solo (workload-dependent) | 5,057 (pp8192, UD-IQ4_XS) | 256K int8 KV | 1,004–1,039 on code edits; low end on prose. Draft acceptance drives number |
| q4x (lxe) | 2× RTX 3090 (x16 + x4, no NVLink) | 323–352 live code; 855 edit peak | — | 1M | Tweet: flat 286–346 @1M. Checkpoint 24.5 GB, 5.2 bpw, 95.9% top-1 vs BF16 |
| NInfer + DFlash2 + quant KV (crazyMLguy) | 1× RTX 4090 (24 GB) | 378 short prompt; 364 @32K; 363 @128K | 6,262 (unit truncated in tweet) | 128K tested | Most credible flat-curve number: decode barely drops with context |
| NVFP4 + DFlash2 (fawnunwrap) | RTX 5070 Ti mobile 12 GB + Core Ultra 9 285H, 32 GB RAM | 327 sustained, 378 peak | — | 512K window | **Closest to our 12 GB class.** Stock NVFP4 weights |
| uzu specdec (trymirai/norpadon) | Apple M5 Max 128 GB | 236 | 5,525 | 1,355-token fixed prompt bench | Mirai-M 4-bit, 31.9 GB, 19.83 GB RAM. vs Splash 211, llama.cpp 105 decode |
| Merc, exact SSD-KV (ayaangazali) | Mac Studio M3 Ultra 96 GiB | 49.4 @400K; 27.8 @1M | TTFT 384 s @400K, 1,729 s @1M | 1M | Not a speed play — memory-cap play (see I17) |

Confounds everywhere: speculative acceptance (code/edits ≫ prose), batch vs
single-stream, context length, quant bpw, structured-output constraints.
Never compare a batch/edit-peak number against a single-stream prose number.

### Group A — NVIDIA single-GPU Qwen4-35B-A3B speed

#### I1. https://x.com/trymirai/status/2126433272016273559 — TryMirai (@trymirai)

- Tweet: "We combined Apple's Neural Engine (ANE) and GPU within uzu and achieved up to 3.1× faster prompt processing"
- Hardware: Apple Silicon (ANE + GPU), engine **uzu** (https://github.com/trymirai/uzu). No chip in tweet.
- Speeds: 3.1× prompt processing (prefill). Absolute numbers from their model page (M5 Max 128 GB, Qwen4-35B-A3B Mirai-M 4-bit): **prefill 5,525 tok/s, decode 236 tok/s speculative, 19.83 GB RAM**.
- Technique: ANE+GPU co-execution in uzu; Mirai quantization format designed for decode speed.
- Decide: only relevant if team runs Macs. macOS 27 required.

#### I2. https://x.com/0xSero/status/2128136519353311279 — 0xSero (@0xSero)

- Tweet: "Over 100 people have reported 30%–500% throughput improvement in 1 prompt with this skill" — workflow: check effective memory bandwidth, KV cache size, active params, theoretical limit vs current speed.
- Hardware: none (skill, hardware-agnostic).
- Speeds: claimed range 30%–500% (1.3×–6×). Skill repo https://github.com/sybil-solutions/inference-optimisation-skill (~3.3k stars) documents measured hill-climbs: e.g. Intel Arc B390 laptop Ornith-35B-A3B EXL3 decode 43.6 → 53 tok/s solo, prefill 256K 297 → 628 tok/s; RTX 3090 Qwen3.6-35B-A3B EXL3 3bpw + MTP 251.7 prose / 357.9 code tok/s solo.
- Technique: agent skill — compute theoretical ceiling first (bytes/token ÷ bandwidth), change one lever at a time, interleaved controls, ledger incl. failures, long-context needle gate before accepting.
- Decide: **adopt as standard method for our Basalt hill-climb on RTX 5070.** Cheap, no code change. Action: [ ] install skill, run ceiling calc for current Basalt Qwen4 setup, log baseline.

#### I3. https://x.com/swarogan/status/2128843915478327499 — swarogan (@swarogan)

- Tweet: experimental llama.cpp mod "MoE Expert Correction" — GPU stores all MoE experts at 2-bit, CPU corrects top experts.
- Hardware: **Intel Arc B580 12 GB, Intel i7-10700K, 32 GB DDR4, Windows 11** (repo: https://github.com/USMorgan14/moe-expert-correction). Model Qwen3.5-35B-A3B (not Qwen4).
- Speeds: stock Q4_K_M llama.cpp CPU-offload **29 tok/s** → 2-bit-only 76 tok/s → **60 tok/s with top-3 experts CPU-corrected at 4-bit** (~2× stock, near-4bit quality: KL 0.020, 94.8% same next token; MMLU-Pro 75.9 vs 78.1 for 4-bit). ~46 tok/s after 18K prompt.
- Technique: dual-quant experts; CPU recomputes top-3 router-weighted experts at 4-bit in GPU shadow time via shared memory, 25 ms deadline fallback to 2-bit result.
- Decide: Vulkan/Windows prototype, single-PC measured. Relevant pattern for 12 GB cards where full 4-bit doesn't fit; our Basalt 12 GB path may not need offload. Watchlist.

#### I4. https://x.com/selzer25/status/2129309824831684940 — Max (@selzer25)

- Tweet: "We made Qwen 4 35B run at 1,083 tok/s on a single RTX 5090… Day one: 198 tok/s. 24 versions later: 1,083 tok/s end-to-end for one user, 5.46x faster. It's a 35B MoE (3B active per token), and lossless speculative decoding keeps full-model quality."
- Hardware: 1× RTX 5090 (32 GB). Engine not named in tweet text.
- Speeds: 198 → **1,083 tok/s** end-to-end, single user.
- Caveat: independent RTX 5090 recipe dataset (raytone-lab, 2026-12-07) lists fastest measured single-device single-stream at 538 tok/s; a separate Basalt result past 1,000 tok/s (Saylek, 2026-12-05) is **64 concurrent requests aggregate** (1,181–1,323 tok/s total, DFlash 2), not single-stream. Selzer method (spec acceptance, workload, quant) needs thread/video check before trusting 1,083 as single-stream decode.
- Decide: [ ] read full thread; if method is Basalt+DFlash2 structured/code workload, reclassify as edit-peak number, not prose decode.

#### I5. https://x.com/lxe/status/2129475919295488052 — lxe (@lxe)

- Tweet: "Tripled the decode performance with no quality degradation — Qwen4-35B-A3B at a flat, steady 286–346 tok/s on two RTX 3090s (x16 + x4) with 1M context" — https://github.com/lxe/q4x/releases/tag/v0.1.5
- Hardware: 2× RTX 3090 asymmetric PCIe (x16 + PCIe 3.0 x4 PCH, no NVLink/P2P), 128 GB RAM target (64 GB with Q8_0 PLE variant).
- Speeds: tweet 286–346 tok/s @1M context. Repo current (v0.2.3): 323–352 tok/s live code, 855 tok/s live-edit peak, 1,006–1,142 tok/s synthetic edits.
- Technique: native Rust+CUDA engine; EXL3 Trellis 5.2 bpw experts (24.5 GB), PLE n-gram table in host RAM (lossless BF16 41 GB or Q8_0 21.8 GB), DFlash2 + suffix drafter, experts split across both GPUs (zero PCIe weight streaming), NVFP4 KV for 1M ctx. Quality: KL 0.0194, 95.9% top-1 vs BF16 (beats UD-Q6_K_XL at 30.5 GB). Note: authors archived GSQ-RCO quants after sampled-coding regressions — draft acceptance ≠ quality.
- Decide: dual-3090 rig only; interesting architecture (host-RAM PLE) transferable conceptually. Watchlist unless team gets 2×3090.

#### I6. https://x.com/fawnunwrap/status/2129946536142688380 — fawnunwrap (@fawnunwrap)

- Tweet: "327 tok/s sustained on a 12 vram and 32 GB ram laptop, peaks of 378. Qwen4 35B, stock NVFP4 weights + DFlash 2, 512K window"
- Hardware: **RTX 5070 Ti mobile (12 GB) + Intel Core Ultra 9 285H, 32 GB RAM** laptop.
- Speeds: **327 tok/s sustained, 378 peak**, 512K context window.
- Technique: stock NVFP4 weights + DFlash 2 speculative decoding (RadixArk).
- Decide: **most directly comparable to our RTX 5070 12 GB setup** — same VRAM class (mobile Ti ≈ desktop 5070 tier). Action: [ ] replicate DFlash2+NVFP4 config on our 5070, measure sustained vs peak with same prompts at 128K/512K.

#### I7. https://x.com/nawariokra/status/2130184534570455499 — nawariokra (@nawariokra)

- Tweet: "Qwen4 35B A3B able to reach 1,000 tok/s on decode 5,000 tok/s prefill run on single RTX3090 !! … GSQ-RCO-IQ3_XXS all expert fit into single GPU. But honestly I have not try it yet and check about the accuracy."
- Hardware: 1× RTX 3090 (24 GB).
- Speeds: claimed **1,000 decode / 5,000 prefill tok/s**. Author explicitly unverified.
- Source: same work as I15 (Alesha-pro Strata + GSQ-RCO). Repo measured range is workload-dependent: 265–1,004 tok/s solo.
- Decide: treat 1,000 as edit/code-workload peak with high draft acceptance, not general decode. See I15.

#### I8. https://x.com/crazyMLguy/status/2130169458576801961 — crazyMLguy (@crazyMLguy)

- Tweet: "378 tokens/sec on a single RTX 4090 running Qwen4-35B-A3B locally. A community developer optimized Qwen4 using NInfer, DFlash2 speculative decoding and quantized KV cache."
- Hardware: 1× RTX 4090 (24 GB).
- Speeds: short prompt **378.3 tok/s**, 32K context **363.6**, 128K context **362.7**; prefill **6,262** (unit truncated in tweet text, presumably tok/s).
- Technique: NInfer engine + DFlash2 spec + quantized KV.
- Decide: credible flat curve (decode −4% from short→128K). Good reference target: our 5070 should be judged on context-flatness too, not just peak. Note NInfer is the engine the team just removed in `707e114` — different context (that was local Bonsai use).

#### I9. https://x.com/TeksEdge/status/2130565614573879555 — TeksEdge (@TeksEdge)

- Tweet: "Qwen4-35B at over 1,000 tps on a 1x RTX 3090" — developer Alesha-pro combined ISTA-DASLab GSQ-RCO quants with custom Strata fork optimized for Ampere.
- Hardware: 1× RTX 3090; repo also 2× 3090 batching.
- Speeds (repo https://github.com/alesha-pro/Strata): **1,039 tok/s solo** headline; **5,057 tok/s prefill** (pp8192, UD-IQ4_XS 19 GB); 1,072 tok/s 2×3090 batching; GSQ-RCO-IQ3_XXS (14.03 GB) solo range **265–1,004 tok/s**; 981 tok/s on JSON `write_file` edits. Full 256K int8 KV on 24 GB.
- Technique: Ampere sm_86 custom CUDA kernels, native GSQ-RCO IQ2/IQ3 kernels, DFlash2 + suffix drafter, FP32 GDN state kept (quality), uncensored/control-vector defaults.
- Decide: [ ] if a 3090 enters team fleet, this is the engine to trial. On our 5070 (sm_120) Strata sets arch via CMAKE_CUDA_ARCHITECTURES=120 — unproven path, test before trusting headline.

### Group B — Apple Silicon

#### I10. https://x.com/norpadon/status/2129345181849915623 — norpadon (@norpadon)

- Tweet: "Our inference engine Uzu is now the fastest way to run Qwen4 35 A3B on a Mac. We beat Splash at decode speed, and beat Unsloth quantization frontier in terms of quality at a given level of memory consumption!" — https://github.com/trymirai/uzu, requires macOS 27.
- Hardware: Apple M5 Max 128 GB (benchmark page; tweet itself gives no chip).
- Speeds (fixed 1,355-token prompt, 2026-12-06, Qwen4-35B-A3B Mirai-M 4-bit 31.9 GB): **uzu decode 236 tok/s speculative** vs Splash 211, oMLX 171.5, Kapitsa 152.5, llama.cpp 104.9; **prefill 5,525 tok/s** vs llama.cpp 1,973; RAM 19.83 GB.
- Decide: Mac-only (macOS 27). Relevant if team Macs appear; benchmark methodology (fixed prompt, specdec) is the part worth copying.

#### I11. https://x.com/TheDavidTai/status/2129914269772677418 — TheDavidTai (@TheDavidTai)

- Tweet: "Get ready to melt your M5s on the fastest Qwen 4 you've ever seen." (photo only, no numbers in text)
- Hardware: Apple M5 (variant/feats in photo, not text-verified).
- Speeds: not stated in tweet text. [ ] open photo / linked thread to extract numbers before comparing with I10.
- Decide: hold as unverified Mac claim until numbers extracted.

#### I12. https://x.com/ayaangazali/status/2130821040444236276 — ayaangazali (@ayaangazali)

- Tweet: "I tried to run a 35B model on a 1M-token codebase on my Mac. It ran out of memory. So I built Merc: the AI's memory cache lives on the SSD, and only the pieces the model needs go to the GPU. Same output as stock MLX, token for token."
- Hardware: benchmark on **Mac Studio M3 Ultra 96 GiB**, mlx 4-bit weights; repo https://github.com/ayaangazali/merc. Claim is capacity under memory cap, not raw speed.
- Speeds: 400K context — Merc **49.4 tok/s** (28.4 GiB footprint) vs stock MLX 42.3 tok/s (46.4 GiB). Under 24 GiB cap (≈32 GB Mac): Merc **29.8 tok/s** vs stock 9.4 tok/s @400K. @1M: 27.8–28.9 tok/s, ~26–32 GiB. Cost: TTFT 384 s @400K, 1,729 s @1M (prefill not solved).
- Technique: Qwen4 sparse-attention indexer picks 512 blocks×4 tokens/layer; full KV history on SSD, picked blocks paged into bounded GPU pool; PLE tables read from disk. Greedy output token-identical to stock MLX (verified 32K/128K/400K).
- Decide: Mac + long-context-under-RAM-cap niche. For our GPU rigs, KV quant (I8/I6) solves same problem faster. Watchlist for Mac fleet.

### Group C — Giant model, host-RAM streaming

#### I13. https://x.com/nawariokra/status/2128655950303354913 — nawariokra (@nawariokra)

- Tweet: "Now you can run full precision DeepSeek-v4.1-Flash on 24GB GPU RTX4090 — 78 tok/s decode, 600–700 tok/s prefill. Remember you must have GIGA butt RAM at least 512GB+ !!" — https://axel-labs.com/research/deepseek-v4-1-flash-on-one-rtx-4090
- Hardware: **1× RTX 4090 24 GB active (22.7 GiB used) + AMD EPYC 9534 (1 socket) + 468.1 GiB resident RAM**, no swap. Model: DeepSeek-V4.1-Flash 748B, unmodified FP8+MXFP4 release weights (510.3 GB).
- Speeds: decode **78.76 tok/s** (long filmed run, 6,862 tokens), end-to-end 74.91, TTFT 4.5 s; separate 18 short requests averaged 42.81 tok/s decode. Prefill: 127,993-token prompt TTFT 196.90 s ≈ **650 tok/s** (matches tweet's 600–700). Decode after that prefill: 59.69 tok/s.
- Technique: Axel Engine streams most weights from host RAM, GPU holds hot fraction. Point of demo: full-precision giant on one GPU + big RAM.
- Decide: hardware cost absurd for team (512 GB RAM). Value = existence proof + honest measurement protocol (they publish receipt, workload variance included). No action unless someone donates a 512 GB box.

### Group D — Quantization quality (speed is secondary)

#### I14. https://x.com/filicroval/status/2130370155309846889 — filicroval (@filicroval)

- Tweet: "squeezed Qwen4-35B-A3B down to 13.21 GiB (5x smaller!) for 16GB GPUs and tested it straight against exact BF16 across 122k held-out tokens (full 248k vocab): 95.13% top-1 token agreement (99.74% top-5), 97.8% on tool [calling …]" (truncated)
- Hardware: none stated; target 16 GB GPUs (fits our 12 GB? 13.21 GiB > 12 GB — no, needs 16 GB class).
- Speeds: none in text. This is a quality-at-size result, not tok/s.
- Decide: [ ] get repo/quant name from photo/thread; if reproducible, candidate for 16 GB cards. For our 12 GB 5070, 13.21 GiB doesn't fit — check if experts-only subset fits.

#### I15. https://x.com/atasrb/status/2130955993618022826 — atasrb (@atasrb)

- Tweet: "Qwen4-35B-A3B at 8 bits picks the same next token as the full model 93% of the time. At 2 bits it is 80%. I ran every unsloth file from 16 bits down to 1 on DGX Spark and compared each one with the BF16 file, token by token. The step to 8 bits already costs 7 points…" (truncated)
- Hardware: **NVIDIA DGX Spark (GB10, unified memory)**.
- Speeds: none in text — bitwidth↔agreement curve (16→1 bit vs BF16).
- Decide: useful prior for quant choices: 8-bit already −7pts agreement, 2-bit −20pts. Pair with I14 (13.21 GiB ≈ ~3bpw effective claiming 95.13% top-1 — better than this curve suggests, different quant method). [ ] extract full curve from photo.

#### I16. https://x.com/raspy135/status/2129447779777015836 — raspy135 (@raspy135)

- Tweet (JP, translated): accidental tweak discovery — on Qwen4-35B-A3B, raising temperature to 0.9 only during thinking and lowering to 0.6 for output improved benchmarks to a degree that looks like a loop-modified model; NVFP4 + FP8 dense config beating official BF16 / FP8+BF16 [photo].
- Hardware: not stated in text. Speeds: none — sampling change, quality/bench effect only.
- Technique: phase-dependent temperature (high in reasoning, low in final answer).
- Decide: cheapest experiment in this batch — try in Basalt sampling defaults and eval on our own reasoning tasks. Zero hardware cost. Action: [ ] A/B on team eval set.

### Group E — Speech (ASR, not LLM tok/s)

#### I17. https://x.com/Neuralithic/status/2130133357598065100 — Neuralithic (@Neuralithic)

- Tweet: "Cohere released Transcribe 2.0 Nano today. Claude and I rewrote it from scratch in Metal, so it runs on a Mac's GPU with no PyTorch or Core ML. On an M5 Pro: 397x real time, 1.77% WER (same as Cohere's own code), 5.9x faster than their PyTorch version."
- Hardware: Apple M5 Pro. Metric: ×realtime audio throughput, WER — not comparable with LLM tok/s tables above.
- Decide: only if team does speech-to-text on Mac. Note I18 claims 660× on unspecified Mac.

#### I18. https://x.com/rachpradhan/status/2130697688937336915 — rachpradhan (@rachpradhan)

- Tweet: "Introducing nanoattention v0.3.77: Cohere Transcribe 2.0 Nano at 660× real-time on one Mac. 25.7s of audio in 38.88 ms. Faster than cohere-metal in every mode. 56/56 exact NeMo parity. Native Zig + Metal on Apple Silicon. No Python, MLX, PyTorch or CUDA."
- Hardware: "one Mac" (unspecified chip in text).
- Speeds: **660× realtime** vs I17's 397× on M5 Pro — different/unknown hardware, do not rank directly. [ ] get chip + mode before comparing.
- Decide: same niche as I17; pick one to trial only if ASR work appears.

### Priority order for team (protocol: 4 streams @ 256K unless noted)

1. **I2 skill first, all machines** — ceiling calc per machine (5070 / 2×3090+4090 / 3070+AMD / M5 Air / M5 Pro) before any engine trial. Baseline ledger under team protocol.
2. **Working machine (2×3090 + 4090): I9 Strata vs I5 q4x bake-off at 4×256K** — Strata batching/replicas vs q4x expert-split vs q4x replicas; I8 NInfer+DFlash2 on the 4090 as reference. Report aggregate + per-stream tok/s + 256K TTFT.
3. **Personal 5070: I6 replicate** — NVFP4 + DFlash2, target ≥327 tok/s sustained single-stream, then re-measure at 4×256K (12 GB will bind: KV quant needed).
4. **I16 temperature A/B** — zero-cost, run inside Basalt sampling on 5070 and 3090s.
5. **Macs: I17/I18 ASR trial on M5 Pro** (speech planned) — same audio set, ×realtime + WER; then I10 uzu spot-check on M5 Air (macOS 27 gate), I12 Merc only if Air RAM cap bites at long context.
6. **Test machine 3070+AMD: I9 low-VRAM Strata setups + I14/I15 small quants** — validate GSQ IQ2/IQ3 quality-per-GB curve on real work.
7. **I4 selzer thread check** — verify 1,083 tok/s method; deprioritised: 5090 ≠ any team card, only levers transfer.
8. Watchlist: I3 (Arc/Vulkan prototype, pattern only), I13 (512 GB RAM — no), I1 (folded into I10).
