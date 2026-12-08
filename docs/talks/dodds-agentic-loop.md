# Closing the Agentic Loop — Kent C. Dodds
- Event: AI Engineer · 1:02:59 · 2026-12-02
- Video: https://youtu.be/Zo4hSRXD1Ww
- Transcript: dodds-agentic-loop.transcript.txt (ASR whisper tiny.en — mishears possible; infer from context, don't invent)

## What it is
Dodds presents a practical framework for "closing the agentic loop" — building a software factory where agents autonomously implement features while humans focus on product decisions and architecture. He demonstrates this on a solo project with 1.5 million lines of code, showing how to earn agent trust through systematic safeguards. The core idea: you're no longer the coder; you're the product owner managing agents that write code.

## Actions to take

**1. Create a primitives catalog (YAML file)**
- Build a structured map of all your codebase's building blocks: surfaces (app UI, desktop, MCP server, workers), authentication primitives, component library, storage, runtime utilities.
- This is the most critical document for agents to find what exists, what's missing, and what needs extending/combining/deleting.
- Keep it in YAML (not markdown) for deterministic checks.
- Reference it in agent conversations: "What are the pieces that overlap with this new feature?"

**2. Write architectural decision records (ADRs)**
- Document every significant decision: context (why), decision (what), consequences (impact), status (accepted/superseded), date.
- Pair ADRs with the primitives they affect or create.
- Agents create ADRs in conversation with you; you don't need to read them all.
- Supersede old ADRs when direction changes; keep git history for archaeology.

**3. Implement a PR template with these sections:**
- **Intent**: start with why the change is needed.
- **Door type**: two-way (easy to reverse, auto-merge) vs. one-way (expensive to undo, require human review).
- **Cleanup**: explicitly list what needs deletion (agents love writing code, hate deleting).
- **System changes**: show how primitives are affected; include a visual diagram (sequence or system).
- **Manual verification**: what did you test to confirm correctness?
- **Referenced issues/PRs**: auto-close relationships.

**4. Set up a friction logging system**
- Agents should complain about what's hard: slow tests, painful data seeding, confusing workflows.
- Run a weekly agent that reviews friction logs and files GitHub issues.
- Other agents pick up those issues and fix them while you sleep.
- This is where most of your PRs come from — emergent improvements, not new features.

**5. Build a "ship PR" skill (tick-based)**
- Agent runs on a tick (scheduled loop), asking "what's the next thing?"
- Script-driven state machine: draft → ready → CI → AI review → merge → production.
- Use type-1 models (cheap, fast) to classify comments (review vs. thanks).
- Merge policy: auto-merge low/medium risk once CI passes; high risk waits for human approval.
- High risk = auth, secrets, billing, data migrations, destructive changes (one-way doors).

**6. Enforce feature flags aggressively**
- "Get feature flags into your product right now, yesterday."
- This turns one-way doors into two-way doors — reversible experiments.
- Essential for safe autonomous shipping.

**7. Set up disaster recovery and error handling**
- Wire Sentry (or similar) to your factory: errors wake up a bot that decides product decision vs. auto-fix.
- User feedback flows into the same loop.
- **Critical**: test backup recovery. Pocket OS deleted their production volume with Cursor+Opus 4.8 in April 2025; backups were on the same volume, and they'd never tested restore. Everything was gone.

**8. Keep AGENTS.md short (enforce ≤21 lines)**
- Static test fails the build if it grows longer.
- Include: project purpose, local verification steps, map to key docs.
- Agents spawn sub-agents that get primitive lists directly, not full docs.

## Decisions to make
- **Autonomy level**: where on the "autopilot ladder" are you? Still doing tab-complete? Reading all code? Agents merge without looking? The talk shows a room poll where many attendees let agents merge autonomously.
- **PR review scope**: Dodds doesn't read most PRs — he consumes summaries via Discord notifications. Decide what requires your attention vs. what auto-merges based on risk policy.
- **ADR consumption**: he no longer reads ADRs (creates them in conversation with agents). Trust that agents learn your process well enough to apply them correctly?

## Critical view
- **Vendor pull is heavy**: Dodds repeatedly pitches his product "Kodi" (kodi.codes) as the platform that prevents walled gardens from agent providers. He admits this bias: "I've been trying to avoid talking up my product so much, but this is how I develop software."
- **Unrealistic for most teams**: managing a 1.5M LOC solo project with donated tokens ($20-25K/month value) is not representative. The practices transfer, but the scale and resources don't.
- **Missing counterpoint on agent limitations**: he acknowledges agents "don't have product vision" and "don't understand the problem like you do," but then claims competitors can't copy features because they lack a product division — this feels like rationalization rather than analysis.
- **Garbled passages**: "Fable 5.2," "Chopin," "Quad Duet," "Grockbot" — likely ASR errors for product names (possibly Fable 5.2 is a Claude model? Chopin might be Copilot? Grockbot = Grok?). Can't verify what he actually said.

## Usefulness
High for individual builders and small teams willing to invest in systematic agent infrastructure. The primitives catalog, ADRs, friction logs, and ship-PR skill are concrete, actionable patterns. Medium vendor pull (Kodi pitch throughout). Transferable to practical work if you have the autonomy to experiment, but the scale and token budget are unrealistic for most engineers.