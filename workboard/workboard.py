#!/usr/bin/env python3
"""One-pane workboard: GitHub queues + local agent usage. Stdlib only, needs `gh`.

Repos: --repo flags, $WORKBOARD_REPOS (comma/space separated), ./workboard.repos
(one per line), else the cwd repo's `origin` remote. Refreshes in place.
"""
import argparse, glob, json, os, re, shutil, subprocess, sys, time
from datetime import datetime, timedelta, timezone

B, R, G, D, X = "\033[1m", "\033[31m", "\033[32m", "\033[2m", "\033[0m"

def gh(args, repo=None):
    cmd = ["gh"] + args + (["-R", repo] if repo else [])
    r = subprocess.run(cmd, capture_output=True, text=True, timeout=60)
    if r.returncode:
        raise RuntimeError((r.stderr or r.stdout).strip().splitlines()[-1][:120])
    return json.loads(r.stdout or "[]")

def checks_bad(pr):
    for c in pr.get("statusCheckRollup") or []:
        if c.get("conclusion") == "FAILURE" or c.get("state") == "FAILURE":
            return True
    return False

def line(w, mark, num, title, extra=""):
    t = f"#{num} {title}"
    room = max(20, w - len(mark) - len(str(num)) - 8 - len(extra))
    print(f"{mark} {t[:room]:<{room}} {D}{extra}{X}")

def section(title, rows):
    print(f"\n{B}{title}{X} {D}({len(rows)}){X}")
    if not rows:
        print(f"  {D}—{X}")
    for r in rows:
        line(W, *r)

W = 100

def repo_view(repo, me, limit):
    print(f"\n{'=' * W}\n{B}{repo}{X}")
    errs = []
    def try_(fn, what):
        try:
            return fn()
        except Exception as e:
            if "disabled issues" not in str(e): errs.append(f"{what}: {e}")
            return []
    reviews = try_(lambda: gh(["search", "prs", "--review-requested", "@me", "--state", "open",
                                "--limit", str(limit), "--json", "number,title,author,updatedAt,isDraft"], repo), "reviews")
    myprs = try_(lambda: gh(["pr", "list", "--author", "@me", "--limit", str(limit), "--json",
                             "number,title,reviewDecision,isDraft,statusCheckRollup,updatedAt"], repo), "my PRs")
    assigned = try_(lambda: gh(["issue", "list", "--assignee", "@me", "--limit", str(limit),
                                "--json", "number,title,labels,updatedAt"], repo), "assigned")

    rows = [(f"{R}!{X}" if p.get("isDraft") else " ", p["number"], p["title"],
             f"{p.get('updatedAt','')[:10]} · by {p['author']['login'] if p.get('author') else '?'}") for p in reviews]
    section("REVIEW REQUESTED FROM ME", rows)

    rows = []
    for p in myprs:
        flags = []
        if p.get("isDraft"): flags.append("draft")
        if p.get("reviewDecision") == "CHANGES_REQUESTED": flags.append(f"{R}changes{X}")
        elif p.get("reviewDecision") == "REVIEW_REQUIRED": flags.append("review-req")
        elif p.get("reviewDecision") == "APPROVED": flags.append(f"{G}approved{X}")
        if checks_bad(p): flags.append(f"{R}CI FAIL{X}")
        rows.append((" " if not flags else "*", p["number"], p["title"],
                     f"{p.get('updatedAt','')[:10]} {' '.join(flags)}"))
    section("MY OPEN PRs", rows)

    rows = [(" ", i["number"], i["title"],
             f"{i.get('updatedAt','')[:10]} {','.join(l['name'] for l in i.get('labels') or [])}") for i in assigned]
    section("ASSIGNED TO ME", rows)
    openiss = try_(lambda: gh(["issue", "list", "--limit", "200", "--json", "number,title,assignees"], repo), "open issues")

    mine = {i["number"] for i in assigned}
    rest = [i for i in openiss if i["number"] not in mine]
    rows = [(" ", i["number"], i["title"],
             ",".join(a["login"] for a in i.get("assignees") or []) or "unassigned") for i in rest[:limit]]
    print(f"\n{B}OTHER OPEN ISSUES{X} {D}({len(rest)}{'+' if len(openiss) == 200 else ''} total, showing {len(rows)}){X}")
    for r in rows: line(W, *r)
    if not rows: print(f"  {D}—{X}")
    for e in errs:
        print(f"{R}error:{X} {e}")

# ---- usage: local harness logs, tokens only where the harness reports none ----
def ts(s):
    if isinstance(s, (int, float)):
        return datetime.fromtimestamp(s / 1000 if s > 1e11 else s, timezone.utc)
    try: return datetime.fromisoformat(str(s).replace("Z", "+00:00"))
    except Exception: return None

def usage():
    now = datetime.now(timezone.utc)
    cut7, cut1 = now - timedelta(days=7), now - timedelta(days=1)
    agg = {}  # src -> [win, inp, out, cache, cost]
    def add(src, t, i, o, c, cost=0.0):
        if t is None or t < cut7: return
        a = agg.setdefault(src, [0, 0, 0, 0, 0.0])
        a[0] += 1

        a[1] += i or 0; a[2] += o or 0; a[3] += c or 0; a[4] += cost or 0
        if t >= cut1:
            b = agg.setdefault(src + "·24h", [0, 0, 0, 0, 0.0])
            b[0] += 1; b[1] += i or 0; b[2] += o or 0; b[3] += c or 0; b[4] += cost or 0
    seen = set()
    for f in glob.glob(os.path.expanduser("~/.claude/projects/**/*.jsonl"), recursive=True):
        if os.path.getmtime(f) < cut7.timestamp(): continue
        for ln in open(f, errors="ignore"):
            try: o = json.loads(ln)
            except Exception: continue
            m = o.get("message") or {}
            u, mid = m.get("usage") or {}, m.get("id")
            if not u or mid in seen: continue
            seen.add(mid)
            cache = (u.get("cache_creation_input_tokens") or 0) + (u.get("cache_read_input_tokens") or 0)
            add("claude", ts(o.get("timestamp", "")), u.get("input_tokens"), u.get("output_tokens"), cache)
    seen_files = set()
    for pat in ("~/.pi/agent/sessions/**/*.jsonl", "~/.omp/agent/sessions/**/*.jsonl"):
        for f in glob.glob(os.path.expanduser(pat), recursive=True):
            st = os.stat(f)
            if (st.st_dev, st.st_ino) in seen_files: continue
            seen_files.add((st.st_dev, st.st_ino))
            if os.path.getmtime(f) < cut7.timestamp(): continue
            for ln in open(f, errors="ignore"):
                try: o = json.loads(ln)
                except Exception: continue
                m, u = o.get("message") or {}, (o.get("message") or {}).get("usage") or {}
                if not u: continue
                add("pi/omp", ts(m.get("timestamp") or o.get("timestamp", "")),
                    u.get("input"), u.get("output"), (u.get("cacheRead") or 0) + (u.get("cacheWrite") or 0),
                    (u.get("cost") or {}).get("total"))
    for f in glob.glob(os.path.expanduser("~/.codex/sessions/**/*.jsonl"), recursive=True):
        if os.path.getmtime(f) < cut7.timestamp(): continue
        prev = None
        for ln in open(f, errors="ignore"):
            try: o = json.loads(ln)
            except Exception: continue
            info = ((o.get("payload") or {}).get("info") or {}).get("total_token_usage")
            if not info: continue
            cur = (info.get("input_tokens") or 0, info.get("output_tokens") or 0)
            if prev and cur[0] >= prev[0] and cur[1] >= prev[1]:
                add("codex", ts(o.get("timestamp", "")), cur[0] - prev[0], cur[1] - prev[1], 0)
            prev = cur
    print(f"\n{B}USAGE{X} {D}(from local harness logs; cost only where harness reports it){X}")
    if not agg:
        print(f"  {D}no Claude/Codex/Pi logs in last 7d on this host{X}"); return
    def row(name, a):
        cost = f" ${a[4]:.2f}" if a[4] else ""
        print(f"  {name:<12} turns={a[0]:<6} ctx~={a[1] + a[3]:,} (in={a[1]:,}+cache={a[3]:,}) out={a[2]:,}{cost}")
    for src in ("claude", "codex", "pi/omp"):
        if src in agg: row(src + " 7d", agg[src])
        if src + "·24h" in agg: row(src + " 24h", agg[src + "·24h"])

def default_repos():
    here = os.path.dirname(os.path.abspath(__file__))
    p = os.path.join(here, "workboard.repos")
    if os.path.exists(p):
        return [l.strip() for l in open(p) if l.strip() and not l.startswith("#")]
    env = os.environ.get("WORKBOARD_REPOS", "")
    if env: return [r for r in re.split(r"[\s,]+", env) if r]
    try:
        u = subprocess.run(["git", "remote", "get-url", "origin"], capture_output=True, text=True, timeout=10)
        m = re.search(r"github\.com[:/]([^/]+/[^/.]+)", u.stdout)
        if m: return [m.group(1)]
    except Exception: pass
    return []

def render(repos, limit):
    global W
    W = max(60, shutil.get_terminal_size().columns - 2)
    print(f"{B}WORKBOARD{X} {D}{datetime.now():%Y-%m-%d %H:%M:%S} · {len(repos)} repo(s){X}")
    me = "@me"
    try: me = gh(["api", "user", "--jq", ".login"]) or "@me"
    except Exception: pass
    for r in repos: repo_view(r, me, limit)
    usage()
    print(f"\n{D}ACTIONS: gh pr view <n> · gh pr diff <n> | gh pr checkout <n> · gh issue view <n> · refresh in pane{X}")

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--repo", action="append", default=[])
    ap.add_argument("--once", action="store_true")
    ap.add_argument("--refresh", type=int, default=int(os.environ.get("WORKBOARD_REFRESH", "120")))
    ap.add_argument("--limit", type=int, default=8)
    a = ap.parse_args()
    repos = a.repo or default_repos()
    if not repos:
        sys.exit("no repos: pass --repo OWNER/REPO, set WORKBOARD_REPOS, or add workboard.repos next to this script")
    while True:
        try:
            os.system("clear")
            render(repos, a.limit)
        except KeyboardInterrupt:
            return
        except Exception as e:
            print(f"{R}error:{X} {e}")
        if a.once: return
        try: time.sleep(a.refresh)
        except KeyboardInterrupt: return

if __name__ == "__main__":
    main()
