# UI persona/skills (Emil Kowalski) — reference, not installed

Source: https://github.com/emilkowalski/skills (MIT, 63k stars) + tweet
https://x.com/emilkowalski/status/2106752670405099523 ("Added two new skills:
/mobile-native, /break-ui").

This round is for GENERAL USE: a persona reference, not an install. The skills
are NOT installed in the general config. They belong in dedicated personas
(profiles of skills + prompts + tools), per the persona idea.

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

## The UI persona (when we build it)

A dedicated profile holding these skills + prompts + tools, instead of dumping
them into the general config:

- **Base:** emil-design-eng — the philosophy skill (UI polish, component design,
  animation decisions, invisible details).
- **Working:** animate / review-animations (build + critique motion against a
  high craft bar, default to flagging), break-ui (adversarial worst-case data
  testing), mobile-native (feel-native-on-phone fixes), fix-layout-shift,
  pick-ui-library.
- **Habit links:** break-ui replaces unit tests for UI (matches docs/testing.md:
  test intent, not implementation). learn-taste turns design corrections into
  durable rules (feeds the wiki/skill habit).

## Install commands (for the persona, when built)

- omp: `omp plugin marketplace add emilkowalski/skills` + `omp plugin install emil@emilkowalski`
- Claude Code: `claude plugin marketplace add emilkowalski/skills` + `claude plugin install emil@emilkowalski`

## Status

Reference only. Not installed. The persona (dedicated profile) is a future
build step; install commands recorded above so a fresh PC reproduces it.
