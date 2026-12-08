# Software factory (planned)

A multi-agent "software factory": specialized agents, each doing one specific task,
coordinated by a supervisor, producing secure software. Inspired by Google's
`google/mantis` (Apache-2.0) — a security-audit factory built as a pipeline of
on-demand skills plus an ADK harness.

## Why mantis is the reference

Mantis proves the pattern works: 19 skills, each a narrow agent role
(threat-model → plan → research → dedupe → review → critic → reproduce →
chain → patch → calibrate → reflect → report), sharing state on disk
(`workspace/kb/`, `plan.json`, `findings/*.json`), supervised by a meta-agent,
with a snapshot model so mid-pass edits don't corrupt verdicts.

## What we borrow (not the harness)

- **Role decomposition**: one skill per stage, each with a contract (SKILL.md-style).
- **Shared-state contracts**: disk files for handoff between agents.
- **Meta-agent supervisor**: a persistent agent that launches and monitors the campaign.
- **Snapshot model**: pin an immutable copy of the target per pass.
- **Reflect/calibrate**: extract learnings from trajectories, score empirically.
- **Safety posture**: isolated execution (sandbox/networkless), human verification
  of findings, no untrusted code on the host.

## What we do NOT borrow

- The ADK/Python harness (we run on omp + Claude Code).
- The GitHub Action PR-scan (explicitly untested upstream; we target releases, not merges).
- Mantis's security-specific skills (we adapt the roles to our own factory tasks).

## Planned trigger

Not a merge-gating PR scan. Target: **release** (or periodic campaign) — run the
factory over a release candidate, verify, report, and only then ship.

## Status

Placeholder. The role definitions, state contracts, and supervisor design will be
filled in across sessions. See `factory/plan.md` for the working list.
