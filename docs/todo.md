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
