# Testing notes (agent era)

Source: nine X threads, Oct-Dec 2026, on tests in the age of coding agents.
Read via Thread Reader / fxtwitter (see AGENTS.md).

## The consensus

Agent-written unit tests are mostly bloat. Frontier models get the implementation
right on the first shot; the tests are a second, worse copy of the same intent.
Empirical support (kunchenguid, deepswe eval): banning an agent from writing
tests raised success slightly (non stat-sig) and cut time/tokens (stat-sig);
65% of agent tests were unit tests, 35% integration, neither improved outcomes;
disabling execution of existing tests did not change success either. Most agent
tests repeat the implementation.

## What to keep (priority order, 0xrwu)

1. **Full E2E tests.** Nothing mocked. Can run in prod on test accounts
   (Playwright or equivalent). Tests user intent, not implementation.
2. **Integration tests.** Catch schema drift between data/API boundaries,
   where agents make mistakes.
3. **Golden tests.** Real data examples; regressions against edge cases.

## Pitfalls and fixes

- **E2E pitfall (o_kwasniewski):** testing implementation details instead of
  intent. Fix: goal-based primitives (`agent.act()`, `agent.assert()`), with a
  caching layer that replays actions on later runs, plus a filters API to run
  only the tests that matter per PR. (e2e.com/oss is the open-source framework
  he promotes.)
- **Absence tests (sm0olr):** agents write thousands of lines asserting a
  removed thing "can't come back." Bloat; prune them.
- **Pruning (mazeincoding /prune-tests):** remove tests that change whenever the
  code does, check deleted features, or can never fail.

## What we can do (our policy)

1. **Agents write E2E and golden tests, not unit tests.** Unit tests are banned
   by default in AGENTS.md for agent-authored code.
2. **Humans write the tests when intent is hard to articulate.** kunchenguid:
   value may remain if the human describes test cases better than requirements.
   So: human-authored tests for tricky intent; agent-authored E2E for the rest.
3. **Test intent, not implementation.** Goal-based assertions; avoid checking
   internals that change with every refactor.
4. **Prune on sight.** Tests that mirror the implementation, assert absence, or
   can never fail get deleted, not maintained.
5. **Wiki + skill over tests (0xSero).** Instead of unit tests, have agents
   write a wiki educating the user, and save the work as a skill. Durable value
   without test bloat.
6. **No test-execution tax.** Do not make agents run full suites; run the narrow
   E2E/golden check that covers the change.

## Status

Policy notes. Apply when building systems: ban agent unit tests by default,
keep E2E/golden/integration, prune absence tests, prefer wikis/skills.
