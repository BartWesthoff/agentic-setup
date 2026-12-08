# Slop indicators (ayushsoni_io + mazeincoding, Oct 28 2026)

Two short list-posts of "slop indicators" — things that signal bad design /
bad code. Useful as review rubrics. Comments/replies were not retrievable
(nitter/threadreader blocked; fxtwitter replies null), so this records the
tweets themselves.

## Design slop indicators — @ayushsoni_io (2115322579187867898)

- tags
- italicized words
- instrument serif, negative kerning
- over the top detailed UI
- dividers
- multiple color shades and opacities
- containers with borders
- diagrams (the more detailed, the worse)
- code breadcrumbs
- section numbering

These are UI/design slop tells. They pair with the emil-design-eng persona
(docs/ui-skills.md): an agent reviewing a UI should flag these tells. The
"over the top detailed UI", "diagrams the more detailed the worse", and
"containers with borders" are the strongest — they signal AI-made UI that
over-designs.

## Codebase slop indicators — @mazeincoding (2115575731585507796)

- implicit coupling
- layer-first folders
- duplication
- representable illegal states
- god files
- shotgun surgery
- layering violations
- pass-through wrappers
- errors / validation not at the boundary

These are code-quality slop tells. They pair with:
- the factory's reviewer role (rubric for code review)
- docs/testing.md /prune-tests (mazeincoding's own /prune-tests tweet:
  https://x.com/mazeincoding/status/2122718134679298058 — "find and remove
  tests that change whenever the code does, check deleted features are gone,
  or can never fail")
- mardehaym's checklist (dead code, 2,000-line files, god files)

"Representable illegal states" is the strongest — it's the type-level design
tell (make illegal states unrepresentable). "God files" + "shotgun surgery" +
"pass-through wrappers" are the AI-code smells (the AI appends to one file,
couples everything, wraps without adding value).

## Authors

- **mazeincoding** ("maze 🎄", "don't think", 13.9k followers) — the /prune-tests
  author (already cited in docs/testing.md and docs/testing-future-steps.md).
  His repos are small (hex, Cap, blender mirror); the value is the tweets.
- **ayushsoni_io** — profile not retrievable; the design-slop list is the value.

## What we can use

1. **Design slop tells** → a UI-review rubric for the emil-design-eng persona
   and the factory's reviewer role. Flag tags, italicized words, instrument
   serif, over-detailed UI, dividers, multiple shades/opacities, bordered
   containers, over-detailed diagrams, code breadcrumbs, section numbering.
2. **Codebase slop tells** → a code-review rubric for the factory's reviewer
   role. Flag implicit coupling, layer-first folders, duplication, representable
   illegal states, god files, shotgun surgery, layering violations,
   pass-through wrappers, errors/validation not at the boundary.
3. **Both pair with existing docs** — design slop ↔ ui-skills.md (emil persona);
   codebase slop ↔ testing.md (/prune-tests) + mardehaym checklist (dead code,
   god files).

## Status

Reference only. Not implemented. The two lists are recorded as review rubrics
for the UI persona and the factory reviewer. Comments were not retrievable;
if they hold value, re-check via a working nitter mirror later.
