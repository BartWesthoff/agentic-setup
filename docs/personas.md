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

## UI persona — skill references (BenjaminUIX)

BenjaminUIX (2122286309855338953, Nov 16): "10 skills that kill AI slop. Install 2 or 3, not all 10."

The 10 skills (for the UI persona, reference only — install 2–3, not all):

1. **Anti UI Slop** — http://uizze.com
2. **Impeccable** — http://impeccable.style
3. **Taste Skill** — github.com/Leonxlnx/taste-skill
4. **Emil Design Engineering** — github.com/emilkowalski/skills (already in ui-skills.md)
5. **Vercel Web Design Guidelines** — github.com/vercel-labs/agent-skills
6. **Frontend Design (Anthropic)** — github.com/anthropics/skills
7. **Hallmark** — github.com/Nutlope/hallmark
8. **Make Interfaces Feel Better** — github.com/jakubkrehel/make-interfaces-feel-better
9. **UI UX Pro Max** — github.com/nextlevelbuilder/ui-ux-pro-max-skill
10. **Stageshow (Benji Taylor)** — github.com/benjitaylor/skills

**My pick for the UI persona (install 2–3):**
- **Emil Design Engineering** (emilkowalski/skills) — the philosophy/base skill (already documented in ui-skills.md). Best foundation.
- **UI UX Pro Max** (nextlevelbuilder/ui-ux-pro-max-skill) — 98K★, MIT; returns a full design system (colors with hex, fonts, pre-delivery checklist: no emoji icons, cursor-pointer, hover transitions 150–300ms, 4.5:1 contrast). Complements Emil.
- **Impeccable** (impeccable.style) — review visual hierarchy/typography/spacing/component consistency (matches Voxyz_ai's `$impeccable` skill).

These are references for the UI persona profile, not installed. Install 2–3, not all 10.

## UI persona — unslopping a vibecoded website (koppkev)

koppkev (2122633959888851130, Nov 17): "Unslopping a vibecoded website" → https://details.so/mcp

**Details.so MCP** — a Design MCP server / "Inspo Vault MCP" for AI. It's a reference source for unslopping a vibecoded website (the UI persona's job). Add as a UI persona reference when building the profile.

## The 10 anti-slop skills — marked for later decision

All 10 BenjaminUIX skills are marked here so you can decide later which to install (install 2–3, not all 10). Status: **not installed, reference only.**

| # | Skill | Source | Status |
|---|---|---|---|
| 1 | Anti UI Slop | uizze.com | marked, not installed |
| 2 | Impeccable | impeccable.style | marked, not installed |
| 3 | Taste Skill | github.com/Leonxlnx/taste-skill | marked, not installed |
| 4 | Emil Design Engineering | github.com/emilkowalski/skills | marked, not installed (in ui-skills.md) |
| 5 | Vercel Web Design Guidelines | github.com/vercel-labs/agent-skills | marked, not installed |
| 6 | Frontend Design (Anthropic) | github.com/anthropics/skills | marked, not installed |
| 7 | Hallmark | github.com/Nutlope/hallmark | marked, not installed |
| 8 | Make Interfaces Feel Better | github.com/jakubkrehel/make-interfaces-feel-better | marked, not installed |
| 9 | UI UX Pro Max | github.com/nextlevelbuilder/ui-ux-pro-max-skill | marked, not installed |
| 10 | Stageshow (Benji Taylor) | github.com/benjitaylor/skills | marked, not installed |

Plus: **Details.so MCP** (details.so/mcp) — unslopping reference for the UI persona.

All are references for the UI persona profile. Decide later which 2–3 to install.


Four fixes, zero safety cut:

1. **Replace Python PreToolUse/PostToolUse hooks with one compiled C binary** — 251ms -> 4ms on Linux, 2.3ms on Mac. Same safety checks. (docs: code.claude.com/docs/en/hooks)
2. **Split session-start checks onto a tiny cache, skip vault hints in worker lanes** — 5.3s -> 220ms.
3. **Swap full SQLite backups for VACUUM INTO + zstd under a memory cap, gate parallel builds on /proc/pressure/cpu (PSI > 40%)** — sqlite.org/lang_vacuum.html, docs.kernel.org/accounting/psi.html.
4. **Strip boilerplate from subagent worktree CLAUDE.md files** — 15.7 KB -> 195 B.

## Persona AXI tools (community AXIs)

Agent-ergonomic CLI tools that fit specific personas. Install per persona profile, not the general config. Each wraps a real tool and returns token-efficient, pre-aggregated output.

- **reactive-axi** - click any element in a live React/Vue/Svelte dev server and resolve it to the exact source file and line. Fits UI/craft (trace UI to source) and bug hunter.
- **npm-axi** - search and inspect npm packages: versions, dependencies, download counts, release age. Fits bug hunter (dependency and supply-chain issues).
- **specops** - spec-driven development for agents. (The catalog name is `specops`, not `specops-axi`.) Fits reviewer/captain.
- **pg-axi** - PostgreSQL: discover, inspect, query, back up, restore. Yes, it is PostgreSQL. Fits architecture/reviewer and bug hunter (DB state).

These are references for the persona profiles. Install the ones a persona needs.

