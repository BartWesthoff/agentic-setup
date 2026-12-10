# omp lean tool set (default)

Local-model runs use a lean tool set by default. The `omp()` wrapper in `~/.bashrc` passes `--tools` on every run, so the lean set is active unless you pass `--full` or an explicit `--tools`.

## Active tools (7)

`bash, edit, task, wait, todo, web_search, write`

- `web_search` stays — bash is clumsy for web search.
- `task, wait, todo` stay — the harness needs them for planning and background work.
- `bash, edit, write` stay — the core.

## Disabled tools (5)

`read, grep, glob, find, eval`

- Removed with `--tools` — the only mechanism that also drops `read`, which has no config switch.
- With them gone, the agent reads and searches through `bash`, which RTK intercepts and compresses.
- Tradeoff: no inline image viewing by default (the `read` tool carried it). Use `--full` when a run needs it.

## Escape hatch

`omp --basalt-quality --full` restores all 12 tools for one run. `--lean` still loads `~/.omp/lean.yml` on top of the default tools.

## Decision: keep edit and write

Schmid ("I deleted 90% of my harness", 2026-12-07) showed that with only the bash tool, the agent writes a Python inline script to make file changes, using far fewer tokens. So bash CAN do edit/write. We keep the dedicated tools anyway:

- **RTK does not help writes.** RTK compresses reads/searches (`cat`, `grep`, `find`), not file writes. Dropping `read/grep/glob` was the RTK win; dropping `edit/write` saves only 2 tool definitions.
- **`edit` is the safe mutation path.** It anchors edits to a file snapshot and verifies the change. Bash `sed`/Python has no anchoring — a wrong line can be hit.
- **Model strength matters.** Schmid's "3x fewer tokens" came from a frontier model that chains commands well (2.2-3.7 per call). Qwen4-35B-A3B is mid-tier — smaller chaining benefit, higher mis-edit risk.

Status: applied (lean default in `~/.bashrc`). Revaluate after a week of logging via `~/coding/token-usage.db`.