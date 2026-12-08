# TODO — things to check later

Items collected from tweets/threads that are worth revisiting. Not applied yet — check when relevant.

## Hook performance optimization (dreamyskyline)

dreamyskyline (2128539761963098374, Dec 03): "Save ~250ms on every Claude Code bash call by putting your Python hooks in one C binary. 251ms -> 4ms (Linux), 2ms (Mac), same safety checks."

Four fixes, zero safety cut:

1. **Replace Python PreToolUse/PostToolUse hooks with one compiled C binary** — 251ms -> 4ms on Linux, 2.3ms on Mac. Same safety checks. (docs: code.claude.com/docs/en/hooks)
2. **Split session-start checks onto a tiny cache, skip vault hints in worker lanes** — 5.3s -> 220ms.
3. **Swap full SQLite backups for VACUUM INTO + zstd under a memory cap, gate parallel builds on /proc/pressure/cpu (PSI > 40%)** — sqlite.org/lang_vacuum.html, docs.kernel.org/accounting/psi.html.
4. **Strip boilerplate from subagent worktree CLAUDE.md files** — 15.7 KB -> 195 B.

**Relevance check:** Our hooks are session-lifecycle shell scripts (SessionStart/SessionEnd), not per-tool-call PreToolUse/PostToolUse hooks. The C-binary win (fix 1) does NOT match our architecture. Fix 4 (strip subagent CLAUDE.md boilerplate) is the only piece that could help our factory/subagent work. Check when building factory subagents.

**Status:** Not applied. Reference only. Check later if relevant.
