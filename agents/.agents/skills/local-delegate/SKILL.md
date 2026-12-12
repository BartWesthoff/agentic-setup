---
name: local-delegate
description: Hand routine coding work to the local Qwen4-35B worker (Basalt, free, on this PC) with the `qwen-worker` command, and keep planning, review and hard parts for yourself. Use for any coding task with well-defined pieces (implementing a spec'd function or module, boilerplate, mechanical refactors, docs, simple bug fixes), especially when Claude/OpenRouter quota is getting low. Skip it for one-line edits, architecture decisions, security-sensitive code, and anything you must reason about end to end.
---

# Local delegate: you orchestrate, local Qwen writes the code

A local Qwen4-35B-A3B runs on this PC's RTX 5070 through Basalt (about 290 tok/s, no cost, no quota, nothing leaves the machine).
`qwen-worker` runs it inside omp as a full coding agent with file and shell tools. You stay the orchestrator:
you plan, split, delegate, review, and fix what the worker gets wrong.
Idea from @bebuu_ai and @AgentSparko on X (Dec 2026); setup notes in ~/coding/agentic-setup/docs/local-delegate.md.

## When to delegate

Delegate a piece when you can write down exactly what "done" means and checking it is cheaper than writing it:
- implementing a function, module, endpoint or CLI flag from a clear spec
- end-to-end or integration checks the user asked for; fixing failing checks whose cause is clear (no unit tests: the user does not want agent-written unit tests)
- boilerplate, scaffolding, config, mechanical refactors across files, renames, docstrings and comments
- read-only digging (`--read-only`): "find every caller of X and summarize how it is used"

Do it yourself when:
- it is a few lines (delegation overhead is ~10-20 s plus your review)
- it needs design judgment, cross-cutting architecture, or subtle concurrency
- it touches auth, credentials, crypto, payments, user data handling, or security boundaries
- the worker already failed twice on it

Quota: run `quota-axi --provider claude` when a session will be long. Below ~30% remaining in the current window,
delegate more aggressively (anything with a clear done-criterion) and use your own turns mainly for review.

## How to delegate

```sh
qwen-worker -C <repo-or-dir> "<task>"                      # default: fast profile, thinking low, 15 min cap
qwen-worker -C <dir> --thinking medium "<task>"            # trickier logic
qwen-worker -C <dir> --read-only "<question>"              # investigate, no edits
qwen-worker --status                                       # server state, VRAM
```

Write the task as a self-contained brief; the worker has not seen your conversation:
1. Goal and why, in one or two sentences.
2. Exact files to change or create, and anything it must not touch.
3. Interfaces: function names, signatures, expected behaviour, edge cases.
4. Done-criteria: the command that must pass (test, build, lint).

The command prints the worker's CHANGED / CHECKED / OPEN report and `git status --short`. The full transcript is in ~/.cache/qwen-worker/.
Run it from your shell tool and wait for it; long tasks can take a few minutes.

## Review (always)

- Read the diff (`git diff`), not just the report. The worker is a 2.75-bit 35B model: expect plausible but wrong edge cases, invented APIs, and over-broad edits.
- Run the done-criteria command yourself.
- Remove stray files it created (venvs, caches, scratch scripts) unless they belong in the repo.
- If it is wrong: send ONE focused follow-up with the specific failure (`qwen-worker -C <dir> "Fix: <test name> fails with <error>. Cause: ..."`).
  After two failed rounds, do it yourself. Never loop more than that.

## Parallelism

The GPU gives about 300 tok/s in total, shared by everything running. Measured 2026-12-12: 1 stream 287-310 tok/s, 2 streams ~145 each, 4 streams ~80 each, 8 streams ~40-50 each.
So parallel workers do not finish sooner in total; run one worker at a time (at most 2), and do your own review or planning while it runs.
Never run parallel workers that edit the same files. For parallel edits in one repo, give each worker its own git worktree.

## Rules that still apply

- Work under the user's normal permission mode; the worker runs with auto-approved tools inside the directory you give it, so only point it at directories you would edit yourself.
- Do not put customer data or secrets in task text. The model is local, but transcripts are kept in ~/.cache/qwen-worker/.
- Do not commit or push the worker's output without reviewing it; commit only when the user asked for commits.
- If the server does not start (`qwen-worker` exit 3), check `basalt-server --logs` and tell the user; do not retry in a loop.
