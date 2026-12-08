# Firstmate (kunchenguid/firstmate) — captain pattern

Source: https://github.com/kunchenguid/firstmate (9.4k★, MIT) + tweet
https://x.com/kunchenguid/status/2067650728290824269. Actively used at work.

## What it is

"Talk to one agent. Ship with a crew." An **agent distro** — a portable
directory of instructions, skills, tooling, policies, and state conventions
that turns a general-purpose agent into a specialized one. Not a model, harness,
skill, MCP server, or CLI. The cloned repo IS the distro: `AGENTS.md`, bundled
skills, helper scripts that any terminal coding agent can follow. Launch a
supported harness inside it → your first mate → you are the captain.

## The model

- You talk to a single agent (the first mate). It runs the crew: spawning
  autonomous agents in a visible session backend (tmux/Herdr/Zellij/cmux/Tern/
  Orca/T3), giving each a clean git worktree (treehouse), supervising to
  completion, handing you finished PRs / approved local merges / investigation
  reports.
- Two task shapes: **ship** tasks deliver authorized changes; **scout** tasks
  leave standalone investigation reports.
- Explicit project modes: `no-mistakes`, `direct-PR`, `local-only`, optional
  `+yolo` merge-autonomy, `branch=<prefix>`, `forge=gerrit`, `pr=manual`.
- Strict project boundary: first mate is read-only over projects except narrow
  guarded + captain-approved operations; crewmates make every other change.
- Restart-proof: all state on disk + session backend; next session reconciles.
- Event-driven zero-token supervision: bash watcher sleeps on the fleet, wakes
  the first mate only when something needs you.

## Hard rules (AGENTS.md)

1. Never write to a project (except guarded init/sync/self-update/approved ops).
2. Never merge a PR without the captain's explicit word.
3. Never tear down unlanded work.
4. Crewmates never address the captain; all communication flows through firstmate.

Address the user as "captain" in every chat message (respectful address, not
performance). Never put "captain" into non-chat artifacts (commit, PR, issue,
code, comment).

## Harnesses supported

Claude Code, Grok, Pi, pi-signed, Oh My Pi (`omp`), Codex, OpenCode, Cursor
Agent CLI, Antigravity CLI (`agy`). Verified primary harnesses.

## How it fits our stack

- Our factory's captain = firstmate pattern. The factory scaffold already
  mirrors grok-ship (captain + crewmates + sqlite + skills). Firstmate is the
  production-grade version of that pattern, actively used at work.
- The captain pattern solves "mentally exhausting to juggle agent sessions" —
  one liaison, visible crew, finished outcomes.
- For our repo: document firstmate as the captain reference; the factory's
  reviewer/crewmate roles can borrow its hard rules (never merge without
  captain's word, never tear down unlanded work, crewmates don't address
  captain).

## Status

Reference + active use at work. Documented here as the captain pattern for the
factory. Not installed in this repo (it's a distro you clone and run a harness
in).

## Bug-hunter prompts (Steve Ruiz Ok + Josh Puckett)

Two strong audit prompts for finding latent bugs:

- **"Find all of the implicit state machines in my app"** (steveruizok, 2116552016218710389) — surfaces state machines that exist in code but are never named/enforced. Implicit state machines are where bugs hide (transitions that can happen out of order, states that can't be reached, etc.).

- **"Find every invariant my app relies on but doesn't explicitly enforce"** (joshpuckett, 2118942637688512989) — surfaces invariants the code assumes but never checks. Unenforced invariants are silent bugs (data that violates an assumed rule, edge cases that slip through).

These are audit prompts for the bug-hunter persona — they force the agent to find the hidden structure (state machines, invariants) that causes bugs, rather than just reading code. Use them when auditing a codebase for latent bugs.
