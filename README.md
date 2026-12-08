# agentic-setup

My personal agentic AI environment: **omp** + **Claude Code**, running **local models** on an RTX 5070, plus the dotfiles and scripts that make it reproducible. The goal: when I reset my PC, I can clone this repo and be back to a working setup within minutes.

## Current stack

| Piece | What I run |
|---|---|
| Harness (main) | **omp** 19.4.9 — `~/.local/bin/omp` |
| Harness (secondary) | **Claude Code** — `~/.local/bin/claude`, model `opus`, TUI fullscreen |
| Default engine (this session) | **Basalt** — local `Qwen4-35B-A3B` (GSQ-RCO IQ3_XXS 3-bit pack, MTP drafter), OpenAI-completions API on `http://127.0.0.1:8087/v1`, 143K context |
| Secondary engine | **NInfer** — local `Ternary-Bonsai-2.5-27B` (PTQ), `http://127.0.0.1:8080/v1`, 131K context |
| GPU | RTX 5070 (12 GB) — one model at a time; Basalt and Bonsai servers are mutually exclusive |
| Plugins | **ponytail** 5.3.3 (marketplace: `DietrichGebert/ponytail`), caveman 4.2.0 (installed, disabled) |
| Claude plugins | official marketplace (`anthropics/claude-plugins-official`), synced skills: deep-research, docx/pptx/xlsx/pdf, browser, computer-use, morning, … |

## Layout

```
dotfiles/        .bashrc, .profile, .bash_profile, .gitconfig, .xinitrc
omp/            agent config (models.yml, config.yml), lean.yml, marketplace + plugin state
claude-code/    settings.json (model, effort, TUI)
scripts/        basalt-server, bonsai-server — the local LLM server control scripts
```

## How the local models are wired

The `.bashrc` defines an `omp` shell wrapper with these flags:

- `--basalt` / `--basalt-quality` / `--basalt-fast` — Qwen4-35B-A3B on the **Basalt** engine (port 8087). Quality = 3-bit IQ3_XXS pack, fast = 2.75-bit IQ2_S pack, both with the MTP drafter (~20% faster on fast). Thinking off by default; Shift+Tab turns it on.
- `--local` — Bonsai 2.5 27B on **NInfer** (port 8080), stops Basalt first.
- `--lean` — slim config (`omp/lean.yml`): only read/write/edit/bash/glob/grep tools.

Server control: `basalt-server --status|--logs|--stop|--fast|--quality`, `bonsai-server --start|--ensure|--stop|--status|--logs`.

Models are registered in `omp/models.yml` as two providers (`basalt`, `ninfer`), both OpenAI-completions with zero cost.

## Restore on a fresh PC

1. `gh auth login`
2. `git clone https://github.com/BartWesthoff/agentic-setup`
3. Copy `dotfiles/*` into `$HOME`; source `.bashrc`.
4. Copy `omp/*` into `~/.omp/` (agent configs, marketplaces, plugins), `claude-code/settings.json` into `~/.claude/`.
5. Install the harnesses: omp, Claude Code, llama.cpp/Vulkan, whisper.cpp, gh CLI.
6. Restore model weights and the Basalt/NInfer container images (they are large; see `docs/models.md` — TODO).
7. `scripts/basalt-server --quality` (or `--fast`) to serve Qwen4; then `omp --basalt`.

## Notes

- Secrets (gh tokens, Claude credentials) are NOT in this repo — they live in the OS keyring and `~/.claude/.credentials.json`.
- Session history, caches, and plugin caches are machine state, not config — deliberately excluded.
