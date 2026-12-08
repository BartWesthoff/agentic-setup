# Build a Coding Agent Harness From an Empty Loop — Tejas Kumar, IBM
- Event: AI Engineer · 1:01:19 · 2026-12-03
- Video: https://youtu.be/hUCn9ZnXujQ
- Transcript: kumar-agent-harness.transcript.txt (ASR whisper tiny.en — mishears possible; infer from context, don't invent)

## What it is
Hands-on workshop building a complete coding agent harness live in one hour, starting from an empty `while(true)` loop. Demonstrates the three core components every production harness needs: tools, context management, and guardrails. Shows how to port across models (Anthropic→IBM Granite) and domains (coding→browser use) while keeping the same harness skeleton.

## Actions to take
- **Start minimal**: TypeScript, Anthropic SDK, Haiku model (cheap for demos), `readline.question()` loop, push user messages to array, call `client.messages.create()` with 16K token limit, push assistant response (including chain-of-thought tokens and metadata) to the messages array. [Lines 12:22-22:04]
- **Build tool registry**: array of tools with `{name, description, arguments, execute()}`. Harness passes the tool list to the SDK; model responds with JSON `{tool_name, arguments}`; harness does `tools.find(t => t.name === requestedName)` then `tool.run(args)`. [Lines 22:05-27:22]
- **Add guardrails**:
  - **Budget guardrail**: max 25 steps/task, max 300K tokens (input+output). Track via `budget.count()` increments and `budget.overspend()` check before each turn. [Lines 27:53-28:28]
  - **Permission gate**: `askFirst` array lists dangerous tool names (e.g. bash, delete). If the model requests one, prompt the user for confirmation; if "no", push a tool result saying "user refused, ask what to do instead" — the model sees this and adapts. [Lines 28:53-29:25]
- **Implement context caching**: use Anthropic SDK's `cache_control: {type: "ephemeral"}` — caches all messages before the latest one; subsequent turns only process new tokens. Demonstrated 28K tokens uncached = $0.02, same tokens cached = $0.08 total spend (2-3× savings). [Lines 35:01-42:15]
- **Auto-compact at 90K tokens**: Haiku pricing jumps 5× past 100K tokens; compact at 90K to avoid the cliff. Use Anthropic's compaction API (call the `"compact-2026-11-22"` version), or implement your own: call the LLM with a "compact this context" prompt. [Lines 34:19-36:28]
- **Truncate oversized tool results**: `fit(toolResult, maxTokens)` function — if the result exceeds the limit (e.g. 50K), truncate and append "Tool result too large, call tool again with smaller scope" to guide the agent. [Lines 37:34-38:11]
- **Use phases for long-horizon tasks**: instead of one 120-step agent, break into 10 phases × 12 tasks each. Create a `run_phase` tool that receives one phase's context, executes, returns notes; the lead agent aggregates. Success rate jumped from 29%→85% in his research. [Lines 42:16-46:16]
- **Port to other models**: set `ANTHROPIC_BASE_URL` env var to an Ollama endpoint; run IBM Granite 4 Tiny (or any local model) offline. Same harness, different model weights. [Lines 46:17-48:40]
- **Switch domains by changing tools only**: browser-use harness = same context/caching/guardrails, but tools are `{workspace, navigate, read_text, extract, act}` instead of `{read_file, write_file, bash}`. Only the tool registry changes. [Lines 48:41-53:00]
- **Build vs. buy decision**:
  - **Build**: tool registry, gates (where to ask permission), sub-agent phases, budgets/checkpoints — all domain-specific business logic. [Lines 54:19-55:27]
  - **Buy**: durable execution loop (Temporal, Ingest, Restate) — "you want someone you can sue if you lose money." Also: Anthropic Claude Managed Agents API (beta) — harness-as-a-service, they run the loop server-side. [Lines 55:28-56:07]
- **Evals before harness**: his previous workshop (AI Engineer World's Fair) covered evals; reliability testing must precede production deployment. [Lines 58:21-58:38]
- **Canary technique for context loss**: tell the model "start every message with 'Roger'"; when it stops, you've hit context exhaustion. [Lines 7:05-7:33]

## Decisions to make
- **Compact threshold**: 90K tokens for Haiku (avoids the 5× price cliff at 100K); scale proportionally for other models. If you have a 1M context window, 900K might still be too late — you've already paid. [Lines 34:22-36:28, 57:35-57:43]
- **Which tools get permission gates**: dangerous operations (bash, rm, delete) need gates; safe ones (read_file) don't. The user decides the `askFirst` list based on risk tolerance. [Lines 28:53-29:25]
- **Budget limits**: 25 steps and 300K tokens are his workshop defaults; real deployments need per-task calibration based on expected complexity and cost tolerance.
- **Harness vs. managed agents**: build if you have unique domain logic (tool registry, gates, phases); buy durable execution if you can't afford to lose money to network failures. Anthropic's Claude Managed Agents (beta) is the middle ground — their loop, their sandbox, your tools. [Lines 52:20-56:07]

## Critical view
- **No production hardening**: no tests, no error handling for edge cases, no mention of concurrent users or rate limiting. Workshop code is illustrative, not deployable as-is.
- **Anthropic-centric**: while he claims "you can use any SDK," all demos use Anthropic's API and pricing. Cache savings and compaction are Anthropic-specific; porting to other providers requires reimplementation.
- **Hype on AGI timeline**: closing speculation about a "super harness" creating other harnesses, ChatGPT+Codex merging for AGI — speculative and ungrounded. He acknowledges "I don't have a crystal ball," but the tangent wastes ~3 minutes of workshop time. [Lines 59:49-01:00:52]
- **Missing counterpoints**: no discussion of harness limitations (can't fix a dumb model's reasoning errors), no cost breakdown for the harness itself, no mention of when NOT to build a harness (simple tasks, existing tools suffice).

## Usefulness
**High for engineers building agent systems** — concrete, reproducible patterns with measured cost savings. Evidence: live demos, token counts, success rates (29%→85%). Transferable immediately to any coding agent project. Vendor pull: moderate (Anthropic SDK + IBM Granite mentioned, but he emphasizes portability and "you can use any SDK"). Best for: engineers who need to understand harness internals or build custom agents for unique domains.