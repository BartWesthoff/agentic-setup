# Rust tweets — firstmate agentic build setup

# Rust tweets — agentic / firstmate worktree setup: analysis & decisions

Saved: 2026-12-10. Purpose: shareable record of all 14 tweets below, so the

original links can be removed from the todo list without losing them.

Context assumed throughout: many parallel Rust builds, many worktrees via

firstmate (`kunchenguid/firstmate`, maintainer Kun Chen) — firstmate gives each

crewmate a clean git worktree via treehouse (`kunchenguid/treehouse` pool:

reusable worktrees, dependency/build cache preserved, reset to default branch),

on an AMD PC, not resource-constrained. Experimental/early/narrow-use tools OK.

Local machine note: the machine this analysis was run on checks out as Intel

i7-10700K, ext4, 16 threads. ext4 has no reflink, so no copy-on-write savings

apply there; the AMD target machine's filesystem is the deciding factor (see

Decision 5).

## All tweets (links + verbatim text)

### 1. https://x.com/rockwotj/status/2113667797108580576 — Tyler Rockwood (@rockwotj)

> @nvartolomei @criccomini vs rust? I don't know the details of what cargo does
>
> by default. I've been using https://t.co/Qnw23K1SFM and it works great!

Resolved link: https://github.com/kunobi-ninja/kache

### 2. https://x.com/criccomini/status/2113654035488424365 — Chris (@criccomini)

> Rust has kind of become unusable for me with AI and worktrees… Between the
>
> compile times and the disk usage, it's a huge tax. I'm working in a C++
>
> codebase right now and it's such a breath of fresh air… I never thought I
>
> would say that

### 3. https://x.com/seuros/status/2113696205964214610 — Abdelkader Boudih (@seuros)

> @criccomini use @jdxcode mbx https://t.co/xgTerJfsjK

Resolved link: https://mr-boxington.jdx.dev/ (mbx / "mr boxington" by jdx)

### 4. https://x.com/MrBye32/status/2114131201493500070 — Yuri (@MrBye32)

> Got Rust hot reload, even with GPUI. Without writing any additional code
>
> into app itself.
>
> But currently initial build is slow, it took 195.62s to build this app from
>
> scratch to have hot-reload, with Zed it takes 800s+
>
> Have to fix that. Btw it works kinda like Vite, by exposing
>
> https://t.co/DWazYoI86t

Resolves to the tweet itself; mechanism is upstream GPUI hot reload

(`dx serve --hot-patch` / subsecond).

### 5. https://x.com/peterpme/status/2107969169756987715 — Peter Piekarczyk (@peterpme)

> @mitsuhiko have you heard of ocaml

Parent tweet (mitsuhiko / Armin Ronacher): "Someone please rewrite the rust

compiler in assembler. The compile times are killing me."

### 6. https://x.com/rikarends/status/2118507991419031720 — Rik Arends (@rikarends)

> Rust compiles too slowly! it uses too much diskspace!. Yea ok not for me,
>
> it's solved. https://t.co/sQ0XJVCpfs work branch, tell your AI to look at
>
> 'relax'

Resolved link: https://github.com/makepad/makepad

### 7. https://x.com/huacnlee/status/2118768410847027362 — Jason Lee (@huacnlee)

> GPUI Fast vs GPUI
>
> The CPU cost.
>
> https://t.co/LN2oKP1uvB https://t.co/WIUiYyHGtx

Resolved link: https://github.com/longbridge/gpui-fast

### 8. https://x.com/leostera/status/2126723655778676848 — Leo (@leostera)

> huh i think this fixes cargo build sizes for agents
>
> https://t.co/V5QgWSoOfu
>
> my little 512gb disk can finally breathe!

Resolved link: https://cargo-gc.leostera.dev

### 9. https://x.com/MaxInPublic/status/2126648908826956049 — Max (@MaxInPublic)

> Lots of people complain about Rust compile times, and about target dirs
>
> eating their disk.
>
> I've spent the past few days building nitro: a drop-in rustc wrapper that
>
> makes builds faster and cleans your target dir for you.
>
> First results, 620k-line workspace, \~450 deps 👇 https://t.co/oE1NyknJIX

### 10. https://x.com/dwisiswant0/status/2127200586739376304 — dw1 (@dwisiswant0)

> `git worktree` is eating your disk (especially with agents).
>
> `git coworktree` is a drop-in replacement that uses copy-on-write on
>
> APFS/btrfs/XFS.
>
> linux: 1.65 GB → 39 MB (98%)
>
> rust: 459 MB → 31 MB (93%)
>
> next.js: 298 MB → 21 MB (93%)
>
> paste this to your agent:
>
> ```
> Do these in https://t.co/yllSPpGp7A
> ```

### 11. https://x.com/zeroxtlt/status/2129259504483119604 — Thomas (@zeroxtlt)

> Introducing Forge v0.1.0 🔥
>
> A drop-in Cargo replacement & Rust compiler backend written 100% in Rust
>
> with 0 MB of LLVM.
>
> → 42× faster builds across git worktrees (shared cache)
>
> → 3.1× less CPU on cold builds, 20–52% smaller binaries
>
> → 18+ cross-compile targets built in, no https://t.co/aPk7XEVcNz

### 12. https://x.com/rustaceans_rs/status/2129903093365997844 — Rust Bytes (@rustaceans\_rs)

> Forge is a code generation backend for rustc, written in Rust, plus a forge
>
> CLI that wraps Cargo.
>
> Your Cargo.toml, Cargo.lock and workspaces stay as they are. forge build
>
> --release runs the real Cargo, compiles your code with Forge instead of
>
> LLVM. https://t.co/9SGbxtooJ6

### 13. https://x.com/lassejlv/status/2129878370372485373 — Lasse (@lassejlv)

> Never thought i would say this, but.
>
> Rune >>> GPUI

### 14. https://x.com/comfortablesoil/status/2129626290923925868 — (@comfortablesoil)

> Deslopping a Rust codebase is extremely easy. Just tell your agent to use
>
> ast-grep to find duplicates and move state machines to typestate pattern.

## Verdicts

Answer first: adopt `cargo-gc` now. Bake off `kache` vs `mbx`. Trial `Forge`

isolated. Everything UI-specific only if you build UI apps. `coworktree`

useless until filesystem supports reflink.

| # | Tweet | What it is | Verdict for you |
| --- | --- | --- | --- |
| 1 | rockwotj → kache | Zero-copy content-addressed compiler cache, Rust+C/C++, single-flight duplicate compiles, build pacing, CoW restore on APFS/reflink | **Adopt candidate. Bake-off vs mbx.** |
| 2 | criccomini | Problem statement: Rust + AI worktrees = compile-time + disk tax | No tool. Diagnosis valid. Baseline measurement action only. |
| 3 | seurOS → mbx / mr-boxington (jdx) | Shared Cargo cache, managed `target/`, scheduler for parallel builds/tests, `gc`/`explain`/`stats`, mise integration | **Adopt candidate. Bake-off vs kache. Pick one, never stack both.** |
| 4 | MrBye32 hot reload GPUI | Upstream GPUI `hot_reload.rs` + Dioxus `dx serve --hot-patch` (subsecond). No app code needed | **Use only for GPUI apps.** Dev-loop feature, enable in dev profile only. Initial build still slow — cache (1/3) fixes that part. |
| 5 | peterpme → mitsuhiko: "have you heard of ocaml" | Reply to "rewrite rustc in assembler, compile times killing me" | **Skip.** Joke/nudge, no Rust action. OCaml compile speed does not transfer to your Rust estate. |
| 6 | rikarends → makepad `work` branch, Relax | Makepad framework + Relax JIT: hot-patches running app while agent edits, `makepad run --ahead …`, agent manual in repo | **UI-only spike.** Not a general compile speedup. Verify x86-64 path on AMD before committing — `libs/relax` has arm64 asm and x64 disassembler pieces. |
| 7 | huacnlee → gpui-fast | GPUI fork, retained mode. Claims −73% to −88% CPU scrolling/idle. Drop-in crate alias | **UI-only spike, if already GPUI.** Experimental v0.1.0, upstream-sync lag risk. Pin rev, measure your slowest screen. |
| 8 | leostera → cargo-gc | `cargo gc build/test/…` wrapper deletes stale target generations after each build. Up to \~89% less disk after 50 builds | **Adopt now.** Orthogonal to caches. No speedup, disk only. Zero risk: never deletes what current build used, keep=8 default. |
| 9 | MaxInPublic → nitro | Claimed rustc wrapper + target cleaner, 620k-line workspace results in screenshot. **No public repo found in search.** | **Watchlist only.** Do not adopt without source/install path. Overlaps kache+mbx+cargo-gc anyway. Ask author for link. |
| 10 | dwisiswant0 → git-coworktree | `git worktree add` with CoW clones on APFS/btrfs/XFS. Claims 93–98% less disk per worktree | **Conditional: blocked on ext4.** Falls back to plain worktree there = zero benefit. Also bypasses treehouse lifecycle — firstmate/treehouse owns worktree creation, pooling, leasing. Test standalone first, never hack into firstmate untested. |
| 11 | zeroxtlt → Forge v0.1.x | Rustc codegen backend (MIR→own SSA→x86-64/ARM/wasm, 0 MB LLVM) + Cargo wrapper + shared CoW store `~/.forge/store`. Claims 42× second-worktree build, 3.1× less CPU cold, 20–52% smaller binaries. Linux x86-64 prebuilt exists | **High-risk trial, isolated project only.** If correct, it replaces the cache layer — has own store, do not stack under kache/mbx. Risks: miscompiles, debug-info/unwind gaps, pinned toolchains (stable 1.100.1/1.99.1, nightly-2026-11-13). Full test suite + binary comparison mandatory before crew-wide use. |
| 12 | rustaceans\_rs → Forge explainer | Same Forge, `forge build --release`, Cargo files unchanged | No separate action. Corroborates #11. |
| 13 | lassejlv: Rune ≫ GPUI | anomalyco/rune: new native GPU UI framework, own renderer/text/layout, built-in subsecond hot reload, **headless agent verification** (render PNG, dump element tree, scripted input). Pre-release, pin `dev` rev + workspace `[patch.crates-io]` | **UI-only spike for new apps.** Headless checking fits agent workflow unusually well. Not a migration path for existing GPUI apps. |
| 14 | comfortablesoil | Tell agent: ast-grep for duplicates, typestate for state machines | **Adopt as crew rule now.** Zero install risk, no runtime cost. Add to firstmate crewmate instructions / skill: periodic `sg` duplicate scan, convert stringly-typed state enums to typestate where invalid states are representable. |

## Decisions, in order

1. **Baseline first.** Pick largest Rust project. Time: cold build, second
    fresh-worktree build, one-file edit build, six parallel builds, `du` of

    `target/` per worktree. No tool choice is defensible without this.
2. **Adopt cargo-gc immediately.** Independent of everything. Instruct crews:
    `cargo gc build|test|clippy`. Run `cargo gc --unused --dry-run` once on

    existing bloated targets.
3. **Parallel-build pacing (AMD, many cores).** Oversubscription is your real
    enemy with crews building in parallel. Cap total jobs ≈ cores across

    fleet, not per crew. Both kache (pacing + test pacing) and mbx (scheduler,

    `scheduler.tests`) address this — measure contention scenario in bake-off,

    mbx's own benchmarks show \~9s saved under 6-job contention.
4. **Cache bake-off: kache vs mbx, one winner.** Independent benchmarks show
    a tie (warm/edit within noise). Decider = your workload: second-worktree

    time, edit rebuild time, contention time, disk per worktree. Install via

    `kache init` / mise `mr_boxington=true`, run `doctor`/`explain` on misses.

    Needs Rust ≥1.95 for kache per its README.
5. **Filesystem decision (biggest lever, separate project).** CoW benefits in
    kache, coworktree, Forge store, and treehouse APFS-sharing analog all need

    btrfs/XFS + reflink. On ext4 you get plain copies and must budget cache

    disk generously. Migrating `~/.treehouse` + project roots to a btrfs

    subvolume unlocks all four at once. Decide explicitly; do not half-do it.
6. **Forge trial, isolated.** One non-critical project, `forge build/test`,
    full suite, compare output binaries and panic/unwind behavior. Promote

    only on clean pass. Never default for crew yet.
7. **UI branch — only if building UI.** Existing GPUI app → gpui-fast +
    `dx serve --hot-patch`. New app → one spike each: Rune (headless agent

    checks) vs Makepad Relax (live agent hot-patch). Do not adopt all three.
8. **Crew practice.** ast-grep dedup + typestate rule into firstmate
    instructions now. Nitro: watchlist, request repo link.

## Skipped / risks

Skipped: no installs or benchmarks run — verdicts rest on upstream

docs/benchmarks, your numbers may differ. Risk you must know: kache/mbx/

Forge/cargo-gc all fight over the same wrapper/target slot — stacking them

untested is the main way to break every crew build at once.
