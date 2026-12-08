# UI persona/skills (Emil Kowalski)

Source: https://github.com/emilkowalski/skills (MIT, 63k stars) + tweet
https://x.com/emilkowalski/status/2106752670405099523 ("Added two new skills:
/mobile-native, /break-ui").

## What it is

"Skills for Designers and Engineers" — domain-expertise skills from Emil
Kowalski (ex-Vercel/Linear). They encode his design-engineering philosophy so
agents build better UIs: animation decisions, motion review, mobile-native
feel, worst-case data breaking, layout-shift fixes, UI library picking, taste.

21 skills: animate, animate-expo, animation-performance, animation-vocabulary,
apple-design, ask-emil, ask-sonner, break-ui, choreograph, emil-design-eng,
find-animation-opportunities, fix-layout-shift, gestures, improve-animations,
learn-taste, mobile-native, pick-ui-library, prototype, remove-animations,
review-animations, write-swift.

## Installed (both harnesses)

- omp: `omp plugin marketplace add emilkowalski/skills` + `omp plugin install emil@emilkowalski` (user scope). Skills load under `/emil:*` or by description match.
- Claude Code: `claude plugin marketplace add emilkowalski/skills` + `claude plugin install emil@emilkowalski` (user scope, enabled).

## Which skills matter for the UI persona

- **emil-design-eng** — the philosophy skill: UI polish, component design, animation decisions, invisible details. The base persona.
- **animate / review-animations** — build motion that feels right; review against a high craft bar (default to flagging).
- **break-ui** — adversarial: worst-case data (long names, unbreakable emails, huge counts, zero items) behind a Demo/Worst-case toggle; reports what broke + fix. This is the "test intent" skill for UI (pairs with the testing policy: no unit tests, break-ui instead).
- **mobile-native** — makes a web app feel native on a phone (hover gating, 100vh, tap delay, safe areas); test on real hardware.
- **fix-layout-shift** — find/fix CLS with before/after video.
- **pick-ui-library** — curated library picks (primitives, toasts, drawers, charts...).
- **learn-taste** — turn session design corrections into rules in DESIGN.md / a project skill / a lint check. (Pairs with the wiki/skill habit.)
- **ask-emil** — router over the skills.

## How it fits our stack

- The UI persona = emil-design-eng as the base, with animate/review-animations/break-ui/mobile-native as the working skills.
- break-ui replaces unit tests for UI: stress-test with worst-case data, not implementation-mirroring tests (matches docs/testing.md).
- learn-taste feeds the wiki/skill habit: design corrections become durable rules.
- No ADK harness needed; these are plain SKILL.md files that both omp and Claude Code load natively.

## Status

Installed and live on this machine. Repo records the install commands and the
persona mapping. Nothing further to build yet.
