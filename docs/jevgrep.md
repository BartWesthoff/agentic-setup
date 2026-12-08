# jevgrep decision

jevgrep (`jg`) answers a repository question with relevant file locations and source excerpts in one call. It cuts exploration rounds, so it lowers token use.

## Decision: use it for Claude Code, not omp

- **Claude Code — yes.** At work the Claude Code quota runs out. jevgrep lowers tokens per task, so it helps stretch the quota. It helps either way.
- **omp — no.** The local model (Qwen4 via Basalt) is free at work, so there is no quota pressure. RTK already compresses searches. jevgrep adds little there.

## Setup (Claude Code)

```sh
npm install -g @dzhng/jevgrep
jg auth       # provider: Vercel / TypeSafe / OpenRouter, or a custom endpoint
jg skill      # install the agent skill
```

## Notes

- Needs Node 22+ (machine has v27).
- An offline judge is possible via the custom endpoint (`http://localhost` is accepted), but Jev itself is not open-weights — you would host a compatible judge that returns a `0-1` relevance score.
- `jg` output is not compressed by RTK (RTK has no `jg` method).