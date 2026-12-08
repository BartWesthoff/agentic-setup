# Personas — prompt references

Prompts and skills for the dedicated persona profiles you are building (bug hunter, reviewer, captain, etc.). These are references for the personas, NOT installed into the general config (skills belong in dedicated profiles, per the persona decision).

## Bug-hunter persona

Audit prompts that find latent bugs by exposing hidden structure:

- **"Find all of the implicit state machines in my app"** (steveruizok, 2116552016218710389) — surfaces state machines that exist in code but are never named/enforced. Implicit state machines are where bugs hide (transitions out of order, unreachable states, races).

- **"Find every invariant my app relies on but doesn't explicitly enforce"** (joshpuckett, 2118942637688512989) — surfaces invariants the code assumes but never checks. Unenforced invariants are silent bugs (data violating an assumed rule, edge cases slipping through).

- **"No implicit state machines"** as a coding rule (GarrettPetersen, 2118881530064019806) — "Simply knowing the phrase 'implicit state machine' is the kind of thing that pays off in the age of vibe coding." Garrett uses it as an agent skill and refactored his code as a result. This is a *design rule* (avoid implicit state machines) rather than an audit prompt — it prevents the bug class at write time.

These belong in the bug-hunter persona profile (skills + prompts), not the general config.
