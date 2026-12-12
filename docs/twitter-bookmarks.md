# Twitter/X bookmarks — workflow + research/applied digest

Saved: 2026-12-10. 53 bookmarks fetched, classified by tweet text.
This doc keeps **only Research (14) + Applied (18)**. Personal, meme/media-only,
gaming and football bookmarks are deliberately excluded (raw JSON stays
outside this repo, see `.gitignore`).

Reference machine for relevance: RTX 5070 12 GB, Basalt, Qwen4-35B-A3B local.

## Workflow (repeatable)

```bash
scripts/twitter-bookmarks fetch                       # -> ~/twitter-bookmarks/bookmarks.json
# classify new bookmarks by text, edit docs/twitter-bookmarks.categories.json
# ({"Research": ["<tweet id>", ...], "Applied": [...]}, IDs are stable)
scripts/twitter-bookmarks render docs/twitter-bookmarks.categories.json
# -> ~/twitter-bookmarks/sorted.{md,html}
```

How it works:

- Reads `auth_token`+`ct0` from qutebrowser's QtWebEngine cookie DB
  (`~/.local/share/qutebrowser/webengine/Cookies`, copied first — it is locked
  while the browser runs). Cookies are plaintext, never printed/committed.
- Calls X web GraphQL `Bookmarks` with the public web bearer + `x-csrf-token`.
- **count=20 pagination** (count=100 returns all, then an empty page 2).
  Host filter must be exactly `.x.com`/`x.com` — `'%x.com%'` also matches
  `netflix.com`.
- Classification is judgement, not keywords: memes/video-only tweets have no
  usable text. Future runs: fetch, read `all` texts, update the categories
  JSON (tweet IDs), re-render.
- X renamed `Bookmarks` → `BookmarkSearchTimeline` (~2026-02, per Rettiwt PR);
  the old operation still worked 2026-12-10. If it 404s, switch operation in
  the script. First run: 53 tweets + 1 tombstone (no id, skipped).

Current mapping: `docs/twitter-bookmarks.categories.json` (Research+Applied
IDs from the 2026-12-10 fetch).

## Research (14)

### PHOTON cluster (9) — Fujitsu hierarchical long-context LLM

- **Conversion claim** — https://x.com/AxelGarciaK/status/2128848091394527562 :
  convert open-weight Transformers to PHOTON, 11.4× faster inference, comparable
  accuracy. Claim only, no numbers in tweet.
- **Engine teaser (JP)** — https://x.com/4ltena/status/2129998158872932769 :
  PHOTON inference engine v0.8 perf preview (video).
- **PHOTON Rebuilt release** — https://x.com/Naritaasah1/status/2129573708612489612
  and https://x.com/Naritaasah1/status/2129794870185459919 :
  GGUF→`.photon` converter + llama.cpp runtime, "no warranty, help fix bugs"
  (github.com/kiyo2010/Fujitsu-Kozuchi-PHOTON-Rebuilt-Ver).
- **Verification (JP, detailed)** — https://x.com/eiho_tsukuyomi/status/2129924696108110016 :
  frozen-model graft fails — summary vectors do not carry content to a frozen
  generator (all compressed-chunk questions wrong; zeroing summary vector =
  same score). Caveat: 0.5B/CPU/21 synthetic questions. Proposal: train only
  the summarizer (ICAE-style), or LoRA the generator. Metric: "beat the
  zero-summary baseline".
- **Learned KV compression** — https://x.com/orenoa7/status/2129765189738463446 :
  Inkling-2-Mini + PHOTON-inspired compressor (frozen backbone, +2.9 MB
  compressor, Basalt fork on DGX Spark): decode +77% @256K (20.0→35.4 tok/s),
  global KV −77.6%, RULER/NIAH no quality loss in their quick bench.
  **Most directly relevant PHOTON item for a Basalt setup.**
- **Replication claim** — https://x.com/bradlishman/status/2129416036026036391 :
  replicated and "beaten" PHOTON on speed + KV (unverified, screenshot only).
- **Adaptive PHOTON** — https://x.com/bradlishman/status/2129693465026175439 :
  PHOTON only fits a subset of architectures (not Qwen4); building a
  generalized adaptive version.
- **Combos (idea posts, no experiments yet)** —
  https://x.com/AgentSparko/status/2129984988238028832 (Recurloop+PHOTON) and
  https://x.com/AgentSparko/status/2130000639035879859 (Recurloop+LoopD).

Verdict: grafted PHOTON ≠ trained PHOTON. Watch: adaptive PHOTON for Qwen-class
archs, and learned-compressor-on-frozen-backbone (the orenoa7 result).

### Other architectures / KV

- **Async Attention** — https://x.com/SohirMaskey/status/2130971478275604605 :
  use previous token's attention output, compute MoE in parallel; claims
  >99% latency hidden, >124× attn decode @10M ctx on CPU, 1.1 MB on GPU.
  Paper/thread caveats inside; treat multipliers as claims.
- **Ark** — https://x.com/avivbick/status/2129985602535686415 :
  one layer = Transformer + SSM; exact-recall tokens cached, rest recurrent.
  ~90% less memory, @64K 3.8× vs FlashAttention / 1.8× vs GLA hybrid
  (400M–2B scale).
- **TileKV** — https://x.com/YuvrajInfer/status/2130644397645840654 :
  KV-cache redesign for CPU vLLM prefix caching; up to 48.3× effective
  throughput (Qwen3-8B INT8, 100 ms/token SLO, Xeon+128 GB). CPU-serving only.
- **Recurloop** — https://x.com/AgentSparko/status/2129978564858536132 :
  weight reuse vertically (depth) + horizontally (state carry); 1.3B/130B-token
  model beats larger baselines, 2.39× compute efficiency (their numbers).
- **LoopD (via combo post)** — in https://x.com/AgentSparko/status/2130000639035879859 :
  looped model + diffusion block-drafting, up to 5.76× decode, claimed lossless.

## Applied (18)

### Agent harness / workflow

- **Local worker + frontier orchestrator** —
  https://x.com/AgentSparko/status/2130811686294523938 :
  local Qwen4-35B does coding via MCP/OpenCode, frontier model only
  plans/reviews; 3% vs 12% of 5-hour limit (≈4× headroom). Pattern fits our
  Basalt+frontier split; quota claim is theirs, unverified.
- **PR review policy** — https://x.com/ClaudeDevs/status/2130803209757458886 :
  how Claude decides which PRs need human review; 7× merged changes Jun–Oct,
  revert rate −⅔ (claude.dev/blog/our-prs-doubled-every-45-days).
- **Harness anti-patterns** — https://x.com/ClaudeDevs/status/2130377920824877172 :
  common agent-harness anti-patterns + a skill to find/fix them.
- **Audit agent-facing text prompt** — https://x.com/poteto/status/2128595523787431957 :
  inventory AGENTS.md/skills/rules, convert enforceable prose to
  lints/tests/types, then blinded ablation (full vs domain-only vs minimal)
  before keeping any text. Directly reusable on this repo.
- **/lplan** — https://x.com/lucasmeijer/status/2130680846738940320 :
  cognitively lighter alternative to /grill-me interviewing (lucasmeijer.com/skills/lplan).
- **No PRs in our present** — https://x.com/zeddotdev/status/2130377751869739132 :
  delta.dev/blog/pull-requests-the-good-parts (workflow essay, pairs with above).
- **Inference-opt skill loop** — https://x.com/0xSero/status/2128136519353311279 :
  "30%–500% throughput in 1 prompt" skill. Already in docs/todo.md I2 — not duplicated here.
- **PR babysitting setup (announced)** — https://x.com/jalalash/status/2121385766467350670 :
  hands-free agentic PR babysitting, details promised, none yet in tweet.

### Local inference tools / tuning

- **Merc (SSD KV cache)** — https://x.com/ayaangazali/status/2130821040444236276 :
  35B/1M-token on a Mac via SSD-resident KV, token-identical to stock MLX.
  Already in docs/todo.md I17 — not duplicated here.
- **Mac MTP tuning lesson** — https://x.com/waderzhang/status/2129778809948049590 :
  on 24 GB Mac, enabling MTP + a 2 GB drafter made Qwen4-35B 3× *slower*
  (spilled to disk); shrinking quant+drafter restored 43.7 tok/s.
  Lesson transfers directly to 12 GB: fit beats features.
- **Skill-Venus** — https://x.com/TeksEdge/status/2130769463620542901 :
  0.6B embedding fine-tuned for skill retrieval (Recall@5 33.05% vs BM25
  29.45%), CPU-runnable, +14.3% task score in their OpenCode bench.
- **RepoBeagle** — https://x.com/MiaAI_lab/status/2130595510641741950 :
  scan HuggingFace repos; safetensors header audit (attacker-controlled
  metadata despite "safe" format).
- **RL harness adapter recipe** — https://x.com/ben_burtenshaw/status/2129964790738981033 :
  ~$10 HF Jobs RL recipe, frozen base + LoRA learns harness tool loop,
  −38–59% wasted reasoning tokens, exports to GGUF.
- **autoarxiv** — https://x.com/askalphaxiv/status/2067593673072877833 :
  change `arxiv`→`autoarxiv` in a paper URL; agent resolves setup, runs
  minimal reproduction, estimates full replication cost.

### Misc tools / accounts

- **besparro.nl MCP** — https://x.com/wellavelino/status/2130393605256904913 :
  "Dutch people, thank me later" + besparro.nl/mcp (tool linked, text thin).
- **ZDR self-serve** — https://x.com/subquadratic/status/2130394690138825132 :
  enable Zero Data Retention in Console → Settings (payment method required).
- **OpenMouse for Linux** — https://x.com/openmouseapp/status/2128202541389267017 :
  Linux support now available (openmouse.app/download).
- **AI accounts to follow** — https://x.com/MiaAI_lab/status/2130681606599827952 :
  35-account curation list in tweet text.

## PHOTON deep dive (2026-12-10)

Paper: arXiv:2512.20687 (Dec 2025), ACL 2026 long paper 1778 (Ichikawa et al.,
Fujitsu). Fujitsu PR 2026-12-04: conversion of existing open-weight models,
11.4x on Laguna S 2.1 and 9.3x on Inkling 2 Small at 1M tokens; no public
weights or conversion tools (per Dec 5 audit).

Core idea: replace flat token-by-token attention over a growing KV cache
(O(T) KV, O(T^2) reads) with a hierarchy. A bottom-up encoder chunk-compresses
sets of lower-level states into one coarse vector per level and runs attention
over the shortened stream; a top-down decoder expands the *previous* coarse
latent into a small prefix and decodes each chunk locally (span = prefix +
chunk, independent of T). With recursive generation only the coarsest KV is
retained; generation cost per chunk is bounded instead of growing with T.
Win is therefore mainly prefill + long-context decode/memory, not short decode.

Repos / implementations:

- kiyo2010/Fujitsu-Kozuchi-PHOTON-Rebuilt-Ver — independent reimplementation
  (Fujitsu permission, noncommercial), GGUF -> .photon converter + Shino Engine
  on llama.cpp. α1.3 experimental. Linux CUDA guide targets sm_120a (Blackwell).
  README states repeatedly: long-context accuracy improvement NOT demonstrated;
  converter/engine issues can reduce long-document quality.
- shi3z/PHOTON_3090 — Rebuilt fork + RTX 3090 benchmarks: decode 85-88 vs
  llama.cpp 90.5 tok/s (parity/slower), prefill 32K 0.47s vs ~20s (~40x),
  needle 12/12 (retrieval only, not comprehension)
- miolini/openphoton — pure-Rust reimplementation + conversion strategies
  H1-H4, small models; research code, not a Qwen4 path
- No public repo found (2026-12-10) for bradlishman's adaptive PHOTON,
  orenoa7's Basalt-fork compressor, or 4ltena's v0.8 engine teaser.

Distance to applied (for Basalt + Qwen4-35B-A3B on RTX 5070 12 GB): far.
Fujitsu's own conversion is trained/lab-only and unreleased; independent
Rebuilt runs and prefills fast but long-context quality is unproven and
decode is not faster on GPU; Qwen4-class architecture support is called out
as unsupported by bradlishman (PHOTON fits only a subset of archs); switching
to Shino/llama.cpp would abandon Basalt. The orenoa7 shape (train only a
small chunk compressor on a frozen backbone, ~100 steps) is the closest
transferable recipe, but no code released and it was measured on DGX Spark.

Next actions:

- [ ] Watchlist only for the main stack. Revisit when any trigger fires:
  Fujitsu releases weights/conversion tool; Rebuilt shows long-context QA
  (RULER-style, not needle) beating its own full-attention baseline;
  bradlishman's adaptive PHOTON repo appears; Qwen4-MoE PHOTON bench on
  a 12 GB card exists.
- [ ] Optional half-day spike (separate from Basalt): build Rebuilt α1.3
  Linux CUDA (sm_120a), run public Inkling2-mini-unlock-PHOTON bundle
  (26B MoE Q8 16.4 GiB — will need CPU/GPU split on 12 GB), bench prefill/
  decode + needle, and grade with the zero-summary baseline test from
  eiho_tsukuyomi before trusting any long-context claim.
- [ ] If long-context prefill becomes the bottleneck: revisit the
  learned-compressor-on-frozen-backbone route (orenoa7 recipe shape) as a
  Basalt research spike — days of work, not hours. Do not block current
  inference-speed work (docs/todo.md) on PHOTON.

### Qwen4 support — not impossible, not tried, quality is the hard part

- Fujitsu's official conversion: algorithm/spec unpublished, demonstrated
  only on Laguna S 2.1 + Inkling 2 Small. "Qwen4 unsupported" (bradlishman
  tweet) refers to this undisclosed eligibility — unverified, engine-side.
- Rebuilt (independent): architecture-generic via `check-portable`
  (token vs continuous-latent interface check; token-conditioned models get
  a neutral latent identity). Tested on Llama, Qwen2.5-0.5B and Qwen2.5-1.5B
  (dense). So Qwen-family is not mechanically excluded — but those tests are
  small dense models, not a 35B MoE.
- Why Inkling ≠ Qwen: Inkling has a native continuous-latent input path
  (token_embd_norm, looped layers) the hierarchy plugs into. A stock Qwen
  needs a grafted bridge whose summary vectors are untrained, which is
  exactly what eiho_tsukuyomi showed carries no content. Rebuilt PR #18
  "fixes" non-Inkling reading by skipping the untrained latent prefix and
  restoring evidence text — a fallback, not learned PHOTON comprehension.
- Hurdles for the current quant stack, in order: (1) running weights are
  Basalt-container (`.basalt`, BASALTMF) files, Rebuilt consumes GGUF —
  need the source GGUF of the same weights; (2) Qwen4-35B-A3B is MoE + MTP
  drafter, unproven in Rebuilt (MTP calibration code exists); (3) IQ3_XXS/
  IQ2_S weights are stored byte-for-byte in bundles, calibration happens on
  top of already-lossy weights, low quality headroom; (4) engine is Shino/
  llama.cpp, not Basalt.
- Difficulty estimate: `check-portable` go/no-go on a Qwen4 GGUF = hours
  (build + conversion). Getting trustworthy long-context quality = research
  project (proper hierarchy training/calibration corpus), days-weeks,
  uncertain. Expect prefill win, decode parity, comprehension risk.

### Unbookmarking (2026-12-10)

All 9 PHOTON bookmarks removed via GraphQL `DeleteBookmark`
(queryId `Wlmlj2-xzyS1GN3a6cj-mQ`, POST `{"tweet_id": ...}`, same cookie
auth) after this knowledge was saved. Verified by re-fetch: 0 PHOTON ids
remain. IDs are preserved above, so re-adding is possible. New subcommand:
`scripts/twitter-bookmarks unbookmark <id>...`. Categories JSON updated to
the still-bookmarked Research (5) + Applied (18).
