# Agentic setup: frontier model plans, local Qwen writes the code

Set up 2026-12-12 on this PC (RTX 5070 12 GB, Basalt, Qwen4-35B-A3B).

## Source

The idea comes from these posts on X (read through the fxtwitter mirror, because x.com blocks automated reading):

- @bebuu_ai, 2026-12-06: "Must read" + article "Gemini 4 Neon + Local Qwen4-35B Together: 2 Tests, 4x Less Usage, and the Exact Setup"
  https://x.com/bebuu_ai/status/2129594519897460892
- @bebuu_ai, 2026-12-09: Fable 5.2 orchestrates, local Qwen 4 35B writes code through a custom MCP server; ~8% of the 5-hour limit for a full project
  https://x.com/bebuu_ai/status/2130652983771938954
- @AgentSparko, 2026-12-09: summary of the above, "4x usage-limit headroom" (3% vs 12% of the 5-hour window)
  https://x.com/AgentSparko/status/2130811686294523938

The posts give no code or install steps. Their numbers are self-reported and not verified here.

## What the setup does

1. The main agent (Claude Code, or omp with Luna) plans the work and splits it into tasks with clear criteria for "done".
2. It sends each well-defined task to the local Qwen4-35B with `qwen-worker`. Qwen runs inside omp with file and shell tools, does the work, and ends with a CHANGED / CHECKED / OPEN report.
3. The main agent reads the diff, runs the checks, and fixes or re-sends (max 2 rounds).
4. Architecture, security-sensitive code, and hard bugs stay with the main agent.

Difference from the posts: no custom MCP server. omp already is a full coding agent, so the worker is one shell script. This is less code to maintain, and Qwen gets real tools.

## Files

| File | What it is |
|---|---|
| `~/.local/bin/qwen-worker` | Worker command. Starts Basalt if needed (`basalt-server --ensure --fast`), runs `omp --model basalt/Qwen4-35B-A3B -p` in the given directory, prints the report and `git status`. Transcripts: `~/.cache/qwen-worker/`. `qwen-worker --help` lists the options. |
| `~/.agents/skills/local-delegate/SKILL.md` | The skill: when to delegate, how to write the task, how to review, parallelism limits. omp reads it from here. |
| `~/.claude/skills/local-delegate` | Symlink to the same skill, for Claude Code (same pattern as gh-axi and quiet-md). |
| `~/.claude/CLAUDE.md` | New "Local worker" section: every Claude Code session is told to follow the skill for coding work. |
| `~/.omp/AGENTS.md` | New "Local worker" bullet: same for every omp session (Luna or any other model). Backup: `~/.omp/AGENTS.md.bak-2026-12-12`. |
| `~/firstmate/config/crew-dispatch.json` | New task-based routing for firstmate crewmates (see below). Backup: `crew-dispatch.json.bak-2026-12-12`. |

## How to use

- **Claude Code:** nothing to do. The skill is always listed and CLAUDE.md points to it. You can also say "use local-delegate" or `/local-delegate`.
- **omp with Luna:** `omp --model openrouter/openai/gpt-5.6-luna`. The skill is discovered from `~/.agents/skills` and AGENTS.md points to it.
- **By hand:** `qwen-worker -C ~/some/repo "Add a --json flag to cli.py that prints the result as JSON; check with: python cli.py --json foo"`

Options: `--thinking low|medium|high` (default low), `--read-only` (investigate, no edits), `--quality` (3-bit pack, restarts the server), `--max-time 15m`.

## Validation (2026-12-12)

| Test | Result |
|---|---|
| `qwen-worker` alone: add `median()` and error handling to a small Python module | Done in 13 s, correct code, it ran its own check. It created a `.venv` because system Python has no pytest (the reviewer must clean such files). |
| Claude Code: skill discovered | Yes (listed as `local-delegate`). |
| omp + Luna: skill discovered | Yes. Luna named `local-delegate` and the `qwen-worker` command. |
| Full loop, Luna orchestrates: add `list` / `done N` / `remove N` to a todo CLI | 29 s total. Luna delegated, Qwen wrote the code, Luna reviewed the diff and ran 10 CLI checks. All passed, no fixes needed. |
| firstmate `crew-dispatch.json` | Passes firstmate's own bootstrap validator (`crew_dispatch_validate`). Not yet exercised in a live firstmate session. |

## max-running: keep 2

Measured on the fast profile, 500-token answers, all requests at the same time:

| Streams | max-running 2: total tok/s (per stream) | max-running 4: total tok/s (per stream) |
|---|---|---|
| 1 | 287 (287) | 310 (310) |
| 2 | 288 (~145) | 324 (~168) |
| 4 | 316 (40-160, queued) | 299 (~80) |
| 8 | 319 | 307 |

The GPU gives about 300 tok/s in total, whatever the slot count. More slots only split it between more requests,
and each slot costs KV memory that the expert cache needs on a 12 GB card. So more slots do not make the work finish sooner.
Keep `max-running: 2` (one worker plus omp side requests) and run one worker at a time.
The "12 concurrent subagents" from the posts does not help on this hardware. `qwen-worker` warns when a second worker shares the GPU.
(The test ran from a separate data dir; the daily config was not changed. Its root-owned leftovers can be removed with `sudo rm -rf ~/basalt-test/data-conc`.)

## firstmate: why it picked the wrong model and effort

Found in `~/firstmate/state/*.meta` for the last 14 tasks:

- **effort=default on every task.** No profile in the old `crew-dispatch.json` had an `effort`, so the worker always ran on omp's default thinking level (`minimal` in `~/.omp/agent/config.yml`), even for hard relands.
- **The model depended on the seat, not on the task.** The only rule was "second concurrent worker -> SubQ Savant", and the default was the free Muse Ember. Nothing looked at the size or risk of the task, and nothing used quota.
- **The typed resolver is off** (no `TYPESAFE_API_KEY` / `FM_DISPATCH_PROVIDER` in a firstmate `.env`), so firstmate matches rules by its own judgment. That works, but only when the rules describe tasks.

New `config/crew-dispatch.json`. Each tier has an explicit effort, and arrays are quota-ranked by firstmate's quota-array-dispatch with `quota-axi`:

| Task kind | Profiles (first = preferred, quota decides) | Effort |
|---|---|---|
| Small, well-specified, low risk | omp + local Basalt Qwen4 | low |
| Normal feature / bug fix, clear criteria | omp + SubQ Savant, then omp + Muse Ember (free) | medium |
| Hard or ambiguous, reland, unknown cause | Claude Fable (floor: 20% Claude quota left), then omp + Luna (OpenRouter) | high |
| Security- or data-sensitive (auth, secrets, payments, GDPR data, migrations, prod config) | Claude Fable, then Luna. Needs your approval. | xhigh |
| Scout (report, no code) | Claude Fable, Luna, SubQ Savant | xhigh / high |
| Anything else (default) | SubQ Savant, then Muse Ember | medium |

The old seat rule ("second worker = SubQ Savant", 2026-12-10) is replaced. SubQ Savant is now the standard tier instead.
To go back: `cp ~/firstmate/config/crew-dispatch.json.bak-2026-12-12 ~/firstmate/config/crew-dispatch.json`.

Optional next step: turn on firstmate's typed resolver (`FM_DISPATCH_PROVIDER` in `~/firstmate/.env`) so rule matching becomes one deterministic call.
It sends the task brief to an outside API (typesafe.ai, OpenRouter or OpenAI). Under company data policy, decide first whether briefs may leave the machine.

## Limits and rules

- Qwen runs the 2.75-bit fast pack with lossy relaxed drafting. It is good for routine code; review is what catches its mistakes.
- The worker runs with auto-approved tools inside the directory it gets. Only point it at directories the main agent may edit.
- Nothing leaves the PC on the worker side. Still, keep customer data and secrets out of task text, because transcripts are kept in `~/.cache/qwen-worker/`.
- Basalt and Bonsai cannot run at the same time (12 GB card). `qwen-worker` starts Basalt, which stops Bonsai.

## Undo everything

```sh
rm ~/.local/bin/qwen-worker ~/.claude/skills/local-delegate
rm -r ~/.agents/skills/local-delegate
cp ~/.omp/AGENTS.md.bak-2026-12-12 ~/.omp/AGENTS.md
cp ~/firstmate/config/crew-dispatch.json.bak-2026-12-12 ~/firstmate/config/crew-dispatch.json
# and remove the "Local worker" section from ~/.claude/CLAUDE.md
```
