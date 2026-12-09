# Workboard (Herdr pane)

Lightweight GitHub + agent-usage dashboard for one terminal pane. No server,
no database. Python 3 stdlib + `gh` (authenticated) + `jq` for the launcher.

Shows, per watched repo: review requested from me, my open PRs (draft /
changes-requested / CI-fail flags), issues assigned to me, other open issues,
plus Claude/Codex/Pi-omp token usage for the last 24h and 7d from local
harness logs (cost only where a harness reports it, e.g. Pi/omp).

## Configure

One watched repo per line in `workboard.repos` next to `workboard.py`:

```
owner/repo-a
owner/repo-b
```

Or pass `--repo OWNER/REPO` (repeatable) / set `WORKBOARD_REPOS="owner/a owner/b"`.
With neither, it falls back to the current directory's `origin` remote.

## Run in Herdr

```sh
./open-board.sh            # split pane (35% right)
./open-board.sh tab        # new "board" tab
./open-board.sh split --repo owner/repo-a --repo owner/repo-b
python3 workboard.py --once --repo owner/repo-a   # plain terminal / tmux
```

It refreshes every 120s (`WORKBOARD_REFRESH=60` or `--refresh 60` overrides).

## Act from the pane

The board is a display; work happens with `gh` in any sibling pane:

```sh
gh pr view 123 -R owner/repo-a
gh pr diff 123 -R owner/repo-a
gh pr checkout 123 -R owner/repo-a
gh issue view 45 -R owner/repo-a
```

## Upgrade path (only if needed)

Herdr plugins can open this same command as a managed pane
(`herdr plugin pane open ... --placement split|tab|overlay`) and add link
handlers for GitHub URLs. Plain `pane split` + `pane run` covers most needs
with zero manifest/maintenance.
