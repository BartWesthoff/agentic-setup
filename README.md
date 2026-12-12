# agentic-setup

My personal agentic AI environment: **omp** + **Claude Code**, running **local models** on an RTX 5070, plus the dotfiles and scripts that make it reproducible. The goal: when I reset my PC, I can clone this repo and be back to a working setup within minutes.

## Current stack

| Piece | What I run |
|---|---|
| Harness (main) | **omp** 19.4.9 — `~/.local/bin/omp` |
| Harness (secondary) | **Claude Code** — `~/.local/bin/claude`, model `opus`, TUI fullscreen |
| Default engine (this session) | **Basalt** — local `Qwen4-35B-A3B` (GSQ-RCO IQ3_XXS 3-bit pack, MTP drafter), OpenAI-completions API on `http://127.0.0.1:8087/v1`, 143K context |
| GPU | RTX 5070 (12 GB) — one model at a time |
| Plugins | **ponytail** 5.3.3 (marketplace: `DietrichGebert/ponytail`), caveman 4.2.0 (installed, disabled) |
| Claude plugins | official marketplace (`anthropics/claude-plugins-official`), synced skills: deep-research, docx/pptx/xlsx/pdf, browser, computer-use, morning, … |

## Layout (Stow-compatible: top-level dirs mirror `$HOME`)

```
dotfiles/.bashrc, .profile, .bash_profile, .gitconfig, .xinitrc
omp/.omp/agent/models.yml, config.yml, lean.yml, marketplaces.json, plugins/
claude/.claude/settings.json, CLAUDE.md
scripts/basalt-server — local LLM server control script
scripts/qwen-worker — hand one coding task to the local Qwen4 (omp + Basalt), used by the local-delegate skill
agents/.agents/skills/local-delegate — skill: frontier model orchestrates, local Qwen writes routine code (Claude Code + omp)
firstmate/crew-dispatch.json — reference copy of firstmate's task-based model/effort routing (live file is gitignored in ~/firstmate/config)
docs/local-delegate.md — how the orchestrator + local worker setup works, measurements, firstmate routing
scripts/twitter-bookmarks — fetch X bookmarks via qutebrowser cookies into ~/twitter-bookmarks/ (raw data stays out of repo)
docs/twitter-bookmarks.md — that workflow + research/applied digest (personal tweets excluded)
docs/models.md — weights & engine image restore guide
install.sh — symlinks everything into $HOME (idempotent, backs up existing files)
bootstrap.sh — installs tools + builds engine images, then runs install.sh
```

## How the local models are wired

The `.bashrc` defines an `omp` shell wrapper with these flags:

- `--basalt` / `--basalt-quality` / `--basalt-fast` — Qwen4-35B-A3B on the **Basalt** engine (port 8087). Quality = 3-bit IQ3_XXS pack, fast = 2.75-bit IQ2_S pack, both with the MTP drafter (~20% faster on fast). Thinking off by default; Shift+Tab turns it on.
- `--local` — Qwen4-35B-A3B on the **Basalt** engine, quality profile (default local model).
- `--lean` — slim config (`omp/.omp/lean.yml`): only read/write/edit/bash/glob/grep tools.

Server control: `basalt-server --status|--logs|--stop|--fast|--quality`.

Models are registered in `omp/.omp/agent/models.yml` as one provider (`basalt`), OpenAI-completions with zero cost.

## Restore on a fresh PC

1. `gh auth login`
2. `git clone https://github.com/BartWesthoff/agentic-setup`
3. `./bootstrap.sh` — installs gh, omp, Claude Code, Docker, builds the Basalt image, symlinks configs.
4. Restore model weights (large; see `docs/models.md`).
5. `basalt-server --quality` (or `--fast`) → `omp --basalt`.

Or manually: `./install.sh` only symlinks configs; `bootstrap.sh` does the full restore.

## Notes

- Secrets (gh tokens, Claude credentials) are NOT in this repo — they live in the OS keyring and `~/.claude/.credentials.json`.
- Session history, caches, and plugin caches are machine state, not config — deliberately excluded (see `.gitignore`).
- The repo is structured to be extensible to macOS (work) and other Linux PCs; OS-specific bits go in per-machine overrides (`*.local`), not in the shared configs.
- The configs reference absolute paths (`/home/void/...`, `~/basalt-test`, `~/models/basalt`) that only exist on this machine. On a fresh PC, `bootstrap.sh` + the weights restore (docs/models.md) must run first; until then the `omp` wrapper in `.bashrc` and the server scripts will fail. Per-machine path differences belong in `*.local` overrides, not in the shared configs.
