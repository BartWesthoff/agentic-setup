# Factory: next steps (per idea, when useful)

Discussed 2026-12-08. The factory is a scaffold, not built. These are the ideas
worth acting on when we create software; each gets its own implementation note
here instead of living in a long personal todo list.

## Useful for creating software (brief assessment)

- **Role decomposition** (one agent per task): YES for any multi-step build.
  Maps to omp task agents + Claude Code skills. Cheap to adopt.
- **Shared-state contracts on disk**: YES — lets agents hand off without
  conversation context. The mantis pattern (plan.json, findings, KB) is the
  template.
- **Supervisor (meta-agent)**: YES for long campaigns; overkill for one-off tasks.
- **Snapshot model**: YES when agents edit code mid-pass; pin an immutable copy.
- **Reflect/calibrate**: YES — the factory improves over iterations; this is the
  "software factory" loop that makes it more than a one-shot pipeline.
- **Safety/isolation**: REQUIRED if any agent executes generated code. Human
  verification before output affects shipped software.

## Not useful yet (skip until needed)

- ADK/Python harness — we run omp + Claude Code.
- GitHub Action PR-scan — untested upstream; we target releases, not merges.
- Security-specific skills — adapt roles to our own tasks when we pick a domain.

## Per-idea implementation notes (fill as we go)

1. **Stage definitions**: pick our domain's roles (planner, researcher,
   implementer, reviewer, tester, calibrator, reflector, reporter). Write one
   contract per role (SKILL.md-style). Start with `reviewer` as the template.
2. **State contracts**: define plan.json / findings / KB / learnings formats.
3. **Supervisor**: a persistent agent that launches and monitors a campaign
   (omp task agents or a Claude Code skill).
4. **Trigger**: release pipeline — run over a release candidate, verify, report,
   ship. Not a merge gate.
5. **Isolation**: sandbox for any agent-run code; networkless where possible.

Reference: https://github.com/google/mantis (Apache-2.0) — skills/ and
README_AGENTS.md hold the stage contracts and state model.
