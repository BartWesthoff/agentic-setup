# API design notes

Source: Thomas Karatzas (@karatzas_thomas, ex-Apple Staff Engineer), thread
"non-obvious tips for API design and maintainability", Oct 1 2026.
https://threadreaderapp.com/thread/2105691392169394384.html
(mirror: https://api.fxtwitter.com/karatzas_thomas/status/2105691392169394384)

Use these when designing agent/skill contracts, service APIs, or any system
interface. They fit the software-factory pattern (minimal public surface per role).

## The tips

1. **Reduce public symbols.** Once public, impossible to rip out. Re-use existing
   types creatively instead of adding new ones.
2. **Optimize for clean call sites, not clean declarations.** Gnarly declaration
   is fine if the adopter-facing API is clean (keypaths are the classic case).
3. **Progressive disclosure.** API design = landing-page design: the user knows
   what you do in 2 seconds, then it gets easier to learn more. SwiftUI is the
   golden example.
4. **Remove dependencies.** More deps = more adopters carrying supply-chain risk,
   bigger bundles, more breakage.
5. **Keep things opaque.** Layers often do not care about the concrete type
   (`some View` in WidgetKit: serialize, do not expose).
6. **Rapid-fire:** avoid string types (no autocomplete, adopters get mad);
   design the client API first, then implement; **errors are part of the API** —
   poor error handling loses users.

## How this applies to our factory / skills

- Each agent stage exposes a minimal interface: its disk-state file + exit
  status. Internals stay opaque (mantis pattern: stages read/write shared files,
  no tight coupling).
- Define each agent's input/output contract (client API) before implementing it.
- Include the error/failure shape in every contract, not just the happy path.
- Progressive disclosure in docs: short clear first layer, depth on demand.

## Status

Reference notes. When we build a system interface (factory role contracts,
service APIs), apply these as design rules. No implementation yet.
