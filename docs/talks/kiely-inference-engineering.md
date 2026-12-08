# Inference Engineering for Coding Agents — Philip Kiely, Baseten
- Event: AI Engineer · 24:31 · 2026-12-06
- Video: https://youtu.be/u-Gy1PQ4dYw
- Transcript: kiely-inference-engineering.transcript.txt (ASR whisper tiny.en — mishears possible; infer from context, don't invent)

## What it is
Inference engineering specifically for coding agents. Three core areas: request routing (choosing the right model for each task), KV cache management (prefix caching and session affinity), and agentic kernel optimization. The talk addresses the problem that optimizing individual components (kernels, speculation) often doesn't translate to end-to-end model speedup — you must optimize the system as a whole.

## Actions to take

**Request Routing:**
- Route between 2-3 models (not dozens): one "frontier" expensive model, one "flash" cheap model, optionally one middle-tier. This mirrors Claude Code and Codex routing patterns.
- Model routing decision as: `score = P(success) - cost_penalty`, where cost is *task-based*, not per-token. A model using 10× tokens at 1/10 cost is equivalent per-task.
- Train router using public software engineering benchmarks (e.g. "SWE Bench" [ASR garbled it as "Sweet Bench"]) — clean ground-truth data, correct grading errors, add anti-cheating safeguards, remove in-distribution tasks.
- Run each task **4× through Opus, 8× through GLM** to control noise (label noise = pass@k variance; selection noise = random router luck). Average over runs for high signal-to-noise ratio.
- Use semantic embeddings (Qwen3 embedding or Gemma embedding) to capture task features; fit prediction heads for success probability and expected cost per model. Route based on the **ratio** of cost-to-success predictions.
- For local models you control: capture intermediate activations (without generating response) and fit a prediction head to estimate response steps — this predicts task difficulty. Not possible for closed models like Opus.
- Measured result: **429ms P95 routing overhead**, **72% cost reduction with <1 point quality drop**. Well worth a half-second penalty.
- Caveat: multi-turn tasks with KV cache preloaded in an expensive model — don't route follow-up requests to a cheap model even if easier.

**KV Cache / Subagent Session Affinity:**
- Send session ID headers with every request so the inference provider knows it's an ongoing coding session (long prefix match expected).
- For subagents: if compaction is significant and the subagent does many turns → use a new session ID, let the model compact its own context (don't use deterministic harness compaction — models are now good at this).
- If the subagent does single/short turns → keep the same session affinity header, run a quick side prompt, loop back to the main agent.

**Speculation:**
- "Despoke" [ASR garbled; likely "EAGLE" or "Medusa"] is good for coding agents. Limit training data for the speculator.
- For code completion/revision: may not need a speculation model at all — **n-grams work**.

**Agentic Kernel Optimization:**
- Don't optimize kernels in isolation — profile the full workload first, identify bottlenecks, then optimize only performance-critical kernels.
- Self-improving framework: kernels must pass correctness + end-to-end performance check → retain as candidates → try more changes → record lessons (success/failure) in agent memory → build an evolving knowledge base.
- **Kernel fusion**: combine multiple kernels to avoid memory round-trips, especially on decode. Fewer launches + less VRAM bandwidth bottleneck = substantial improvement.
- **PDL (Programmatic Dependent Launch)**: let kernel B's thread blocks start as soon as they have data, rather than waiting for the entire kernel A grid to finish. Overlaps kernels, eliminates the scheduling gap.
- **Host loop minimization**: group kernel launches into minimal CUDA graphs instead of scheduling hundreds one-by-one. CPU runs ahead of GPU with async launches; grouping reduces the host bottleneck.
- Image generation models (Qwen-Image, Flux 2) are "Wild West" for kernels — bigger uplifts available vs LLMs (which already have well-optimized kernels in vLLM, SGLang, TensorRT-LLM).

## Decisions to make
- **Router vs no router**: routing adds latency/cost but enables 72% savings. Only worth it if savings outweigh ~0.5s overhead.
- **Compaction strategy for subagents**: depends on turn count and compaction degree. Many turns + significant compaction → new session ID + model-driven compaction. Few turns → keep session affinity, skip compaction.
- **Agentic kernel optimization scope**: profile the end-to-end system first, then decide which kernels are critical. Don't just point agents at single components (speculator, KV cache, router, kernels) — must look at everything together.

## Critical view
- **Vendor angle**: Baseten sells inference infrastructure. The routing discussion assumes you can train routers on your data — works if you have production traces, but the talk admits they had to use public benchmarks. Session affinity headers are provider-specific (Baseten's ask). Kernel optimization examples are on image models, not the LLMs most users care about.
- **Hype risk**: "agents making models better and faster" is aspirational. The talk shows strong results on image gen models (Flux 2), but LLM kernels are already heavily optimized by vLLM/SGLang/TensorRT-LLM — uplift may be marginal for typical LLM users.
- **Missing counterpoints**: no discussion of router failure modes (what happens when the router misroutes a critical task?), no analysis of how routing decisions affect model consistency/quality variance, no comparison to simpler heuristics (e.g. always use the cheap model first, escalate on failure).

## Usefulness
Strong technical grounding with concrete numbers (429ms overhead, 72% savings, 4×/8× run counts) · high vendor pull (Baseten infrastructure pitch) · **transferable**: routing methodology (embed task → predict success/cost per model → route on ratio) is actionable for anyone building multi-model agents; kernel fusion + PDL + CUDA graph grouping are concrete optimization techniques; session affinity headers are a simple win for prefix caching.