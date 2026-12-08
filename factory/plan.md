# Factory build plan (working list)

1. Define the factory's stages (roles) for OUR domain — not security-specific:
   e.g. planner → researcher → implementer → reviewer → tester → calibrator →
   reflector → reporter, each a skill/agent with a contract.
2. Define the shared-state contracts on disk (plan.json, findings, KB, learnings).
3. Design the supervisor (meta-agent) that launches and monitors a campaign.
4. Adopt the snapshot model: pin an immutable target copy per pass.
5. Decide the trigger: release pipeline (not merge gate). Run on a release
   candidate, verify, report, ship.
6. Safety: isolated execution for any agent-run code; human verification of
   outputs before they affect shipped software.
7. Adapt to omp task agents + Claude Code skills (no ADK harness).

Reference: https://github.com/google/mantis (Apache-2.0) — read its skills/ and
README_AGENTS.md for the stage contracts and state model.
