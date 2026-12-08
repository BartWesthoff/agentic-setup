# Personas — prompt references

Prompts and skills for the dedicated persona profiles you are building (bug hunter, reviewer, captain, etc.). These are references for the personas, NOT installed into the general config (skills belong in dedicated profiles, per the persona decision).

## Bug-hunter persona

Audit prompts that find latent bugs by exposing hidden structure:

- **"Find all of the implicit state machines in my app"** (steveruizok, 2116552016218710389) — surfaces state machines that exist in code but are never named/enforced. Implicit state machines are where bugs hide (transitions out of order, unreachable states, races).

- **"Find every invariant my app relies on but doesn't explicitly enforce"** (joshpuckett, 2118942637688512989) — surfaces invariants the code assumes but never checks. Unenforced invariants are silent bugs (data violating an assumed rule, edge cases slipping through).

- **"No implicit state machines"** as a coding rule (GarrettPetersen, 2118881530064019806) — "Simply knowing the phrase 'implicit state machine' is the kind of thing that pays off in the age of vibe coding." Garrett uses it as an agent skill and refactored his code as a result. This is a *design rule* (avoid implicit state machines) rather than an audit prompt — it prevents the bug class at write time.

These belong in the bug-hunter persona profile (skills + prompts), not the general config.

## Voxyz_ai — persona prompts (Fable 5.2 / Claude Code)

Voxyz_ai (2122011755240984607, Nov 15): "Don't tell Fable 5.2 'find the bugs.' Don't tell Fable 5.2 'build this feature.' Don't tell Fable 5.2 'why is CI so slow.' You're using the smartest coding model out there like it's an intern. Here are 6 prompts to copy and paste."

The point: don't give the smartest model vague intern-level tasks. Give it precise, structured prompts that use its full capability. These are persona prompts for the dedicated profiles:

- **"No one can tell AI made it"** (Linear/Apple Notes quality) — "simple purpose, simple architecture, simple design, simple implementation. Cut taglines, helper text and secondary labels. If a screen needs them to make sense, fix the layout. Every decision should elevate UX, DX and AX at once, without breaking anything." → **UI/craft persona**.

- **"Check these 20 things before you ship"** — send 5 subagents, one area each, without editing: Design (color/font/spacing/corner-radius consistency → DESIGN.md), Mobile, etc. → **review persona** (pre-launch audit).

- **UI/UX audit with 3 skills** (`/goal` + `$ux-audit`, `$impeccable`, `$transitions-dev`) — click/type/complete core flows like a real user; review visual hierarchy/typography/spacing/component consistency/mobile; review motion and add transitions. → **UI persona**.

- **Clickable code map** (`/goal`) — analyze the codebase, generate an interactive map in a browser: major modules, services, databases, external dependencies, calls/data flows, 3–5 end-to-end flows, tests/source evidence per module. → **architecture/reviewer persona**.

- **Orwell writing rules (1946)** — paste into global CLAUDE.md/AGENTS.md: never use a long word where a short one will do; cut a word if possible; never use a metaphor/simile/figure of speech you're used to seeing in print; etc. Governs prose (docs, PR text, messages), never code/technical terms. → **writing persona** (this is the "don't sound like AI" fix — give it a writing system, not word bans).

These belong in the persona profiles (UI/craft, review, architecture/reviewer, writing), not the general config.
