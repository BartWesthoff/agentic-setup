# AGENTS.md (user level)

Applies to omp and Claude Code, on this PC and macOS. If a request does not name a specific setup, assume omp and Claude Code for both machines.

## Writing and output style

- Talk in ASD-STE100 (Simplified Technical English) as the default structured style, always. Use a subset (~80% of the spec): short sentences, plain vocabulary, one idea per sentence, no idioms, active voice, no ambiguity. This mainlines how we talk; do not revert to unstructured prose.
- Prefer interactive HTML webpages for rich output (animations, visuals, artifacts).
- Explainer videos are the most bullish output format: bespoke, 3b1b-style, with narration (ElevenLabs API key or free/local alternatives).
- For X/Twitter threads, use Thread Reader (threadreaderapp.com/thread/<id>.html) or the fxtwitter API (api.fxtwitter.com/<user>/status/<id>) to read full threads; nitter mirrors are often blocked.
- Never write unit tests. Agent-written unit tests are bloat: they repeat the implementation and add no value. Do not create them.
- Testing intent: test what the user does (E2E, integration, golden), not implementation details. Goal-based assertions; no absence tests ("thing is gone") and no tests that can never fail.
- Prefer wikis and saved skills over tests: educate the user with a wiki, save the work as a skill. Durable value without test bloat.

## Oversight posture

- As models do more legwork autonomously, my work rises into oversight and understanding. Use LLMs to build large, custom, discardable software artifacts (web apps, video explainers) that would not have made sense to create before.
- Keep files modular and short. Cap single code files at ~1000 lines (lint rule, as early as possible). Long, non-modular files are a codebase-health win to enforce early; unwinding is costly later. (kunchenguid)
- Be thorough in your analysis and bold in your recommendations. Cover the full surface (edge cases, failure modes), then make the call with reasoning in one line — never present a menu of options. The mistakes are in the details, so be precise. (theo / t3.gg)

## GitHub tooling

- Use `gh-axi` for GitHub work (issues, pull requests, CI runs, releases). It returns token-efficient, pre-aggregated output and feeds ambient session context. Prefer it over raw `gh`. Installed for omp and Claude Code.

## Local worker

- For coding work, follow the `local-delegate` skill: hand well-defined pieces to the local Qwen4 worker with `qwen-worker` and review its diff yourself. Setup: ~/coding/agentic-setup/docs/local-delegate.md
