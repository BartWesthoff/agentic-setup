# I deleted 90% of my harness (And It Got Better) — Philipp Schmid, Google DeepMind
- Event: AI Engineer · 15:59 · 2026-12-07
- Video: https://www.youtube.com/watch?v=AnUH-wLTizU
- Transcript: schmid-delete-harness.transcript.txt (ASR whisper tiny.en — mishears possible; infer from context, don't invent)

## What it is
Schmid (Google DeepMind, works on agentic coding) argues that as models get better at agentic work, the harness should **shrink, not grow**. His recurring experiment: every ~6 months rebuild a coding agent harness from scratch and ask "how much of the harness do I really need?" His latest answer — give the agent **one tool (bash)** instead of 10–20 dedicated tools, and it performs the same or better while using far fewer tokens. Thesis: "models keep eating the harness." Give the model **a computer, not a toolbox**.

## Actions to take
- **When a new, stronger model ships, re-examine your harness — try deleting tools.** Be ambitious: "what if I remove my complete harness and just give it one tool?" Build-and-delete your harness overhead before the model makes it obsolete.
- **Measure token efficiency and $/task, not just accuracy/eval score.** Harnesses look *identical on accuracy* but differ massively on cost — the score column hides the real difference. Add token/cost columns to your evals.
- **Prefer one bash-style tool over many dedicated tools.** His single tool: runs in a clean subshell, takes a `command` arg, has a description, and an async parameter — long-running commands get backgrounded and return a file handle the model polls later. This covers long-running work, foreground→background moves, and reading streamed logs.
- **Let the agent invoke itself via bash** — no separate sub-agent tool needed. **Use the filesystem for planning/memory** — no dedicated planning or memory tools needed.
- **Add a view_media tool if the agent must see images/screenshots.** Bash alone returns binary for images, which floods context and the model can't see it — so "one tool" isn't literally one for multimodal work; he added view_media to return images in a visible form.
- **Run multiple samples per harness/config in evals.** He ran each task once, so score variance may be noise — the "scores are identical" claim needs repeated runs.
- **If you need security/auditability over raw bash, add a TypeScript abstraction layer (code mode).** Bash calls are hard to audit; a TS layer lets you watch every command and enforce security. MCP is coming back — servers now allow structured output so models write better scripts, and the abstraction layer improves the security proxy.
- **Expect a drift back to "code mode":** instead of writing bash commands, write TypeScript/Python directly for multi-step actions.

## Decisions to make
- **How much harness to keep:** full toolbox vs minimal (bash + filesystem + view_media). His data says minimal is cheaper at equal accuracy for stronger models.
- **Whether to measure cost in evals:** adding token/$ columns changes which harness "wins" — accuracy alone hides it.
- **Code mode vs raw bash vs MCP:** raw bash (flexible, hard to audit) vs a TypeScript/Python abstraction layer (secure, observable) vs MCP structured output.
- **Model choice interacts with harness size:** weaker models (his "3.5 Flash") don't chain commands much (1.3–1.8 per bash call) so tool count barely matters; stronger models ("Carbon", 2.2–3.7 commands per call) chain and save up to 3× tokens. Harness minimization pays off more as you move to stronger models.

## Critical view
- **Vendor angle is high:** this is a Google DeepMind talk that closes with a QR code for free credits to try "Carbon" and the new "Gemini decisions API." The "shrink the harness" thesis conveniently aligns with pushing newer, stronger Gemini models (stronger model → less harness needed → use ours). The argument is sound but commercially motivated.
- **Single-run evals:** he admits each task ran once, so score variance may be noise. The "same or better" headline rests on thin eval data; the token/cost advantage is more robust (mechanical) but the parity claim needs repeated runs.
- **n=1 personal experiment:** "~350 tasks" eval set and "every six months I rebuild a harness" is one person's setup on one model family (Gemini), not a broad benchmark. The principle transfers; the specific numbers are single-source.
- **Garbled model/product names (ASR):** "Gemini carbon" / "Gemini 4 carbon" / "Gemini 4 organ" / "Oregon" / "partigma" / "deep SVE" / "Chef" / "cursor bench eval" / "complexity benchmark" / "pie harness" / "3.5 flash" are mangled. Inferred from context: the Gemini model family (a "3.5 Flash" and a "Carbon" = some Gemini 4 variant), a SWE-bench-style eval ("deep SVE" ≈ SWE-bench?), and a "pi" harness. Exact product names are unreliable — flagged, not invented.
- **Scope limit:** the bash-only finding is for coding/terminal tasks where bash genuinely suffices; multimodal work needed the extra view_media tool. "One tool" has exceptions.
- **"Code mode / MCP coming back" is speculative trend-watching, not evidence.**

## Usefulness
Medium evidence (real ~350-task eval set, concrete token/cost numbers — 3× fewer tokens, ~2× cheaper, 2.2–3.7 vs 1.3–1.8 commands/call — but single-run scores, n=1 personal experiment, one model family) · **high vendor pull** (DeepMind, QR/free-credits CTA, thesis aligned with stronger Gemini models) · **transferable: high for agent builders** — "give the model a computer, not a toolbox," measure token efficiency not just accuracy, prune harness overhead as models improve, and bash+async+filesystem replaces most dedicated tools are concrete, immediately actionable patterns. The garbled model names don't block the principle.

## Cross-talk connections
- **Counterpoint to Kumar** ("build a harness from an empty loop"): Kumar builds the toolbox; Schmid says once the model is strong, delete most of it. Both agree the harness should be minimal and measured.
- **Converges with Ronacher** on code mode (write scripts directly, fewer deps, JS/TS orchestration) — Schmid independently lands on "write TypeScript/Python instead of bash commands."
- **Echoes Sumner** on measurement: verify/measure the thing that matters (tokens/cost), not the obvious metric (accuracy).