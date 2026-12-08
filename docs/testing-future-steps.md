# Testing: future steps

Working list for the testing policy. Figure out /prune-tests and the system
prompt carefully before adopting them.

## 1. /prune-tests (mazeincoding)

Goal: a repeatable pass that removes test bloat.

- Define the prune criteria precisely:
  - tests that change whenever the code does (mirror the implementation)
  - tests that check deleted features are gone (absence tests)
  - tests that can never fail (tautologies)
- Decide the mechanism: an agent skill/command that scans a repo, lists
  candidate tests with reasons, and deletes them after human review.
- Guardrail: never prune tests that encode user intent (E2E/golden). Only
  prune implementation-mirroring and absence tests.
- When to run: after a feature is removed, or periodically on a repo.
- Open questions: how to distinguish "intent test" from "mirror test"
  automatically; whether to keep a prune log for reversibility.

## 2. System prompt (AGENTS.md) tuning

Current lines (added 2026-12-08):
- Never write unit tests.
- Testing intent: test what the user does (E2E, integration, golden), not
  implementation details. Goal-based assertions; no absence tests, no
  tests that can never fail.
- Prefer wikis and saved skills over tests.

To refine carefully:
- Verify the ban does not block needed verification: when a change is
  behavior-changing, the narrow E2E/golden check must still run. The ban is
  on unit tests, not on all verification.
- Decide whether "never write unit tests" should be absolute or scoped
  (e.g. "agent-authored code: no unit tests; human-authored tests allowed").
- Add the wiki/skill preference as a concrete workflow: after a task, write
  a short wiki section and offer to save the work as a skill.
- Test the prompt on real tasks before locking it in.

## 3. Wikis and saved skills (0xSero)

- Adopt as the default durable-value artifact: instead of tests, agents write
  a wiki (educate the user) and save the work as a skill.
- Where wikis live: repo docs/ or a per-project wiki dir; skills go to
  ~/.omp/skills or the repo's skills dir.
- Decide the trigger: after each significant task, or on request.

## 4. E2E infrastructure (o_kwasniewski / e2e.com/oss)

- If we build E2E tests: use goal-based primitives (agent.act/agent.assert),
  a caching layer that replays actions, and a filters API to run only relevant
  tests per PR. Evaluate e2e.com/oss vs building our own minimal harness.
- Only when we have a real product to test; not yet.

## Status

Notes only. Nothing implemented. Revisit /prune-tests and the system prompt
before adopting; keep the archived tweets in docs/testing.md as the source.
