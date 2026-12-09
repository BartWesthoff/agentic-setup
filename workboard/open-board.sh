#!/bin/sh
# Spin up the workboard in Herdr:  ./open-board.sh [split|tab] [extra workboard.py args...]
#   split (default): right-hand pane of the calling/focused pane, 35% wide
#   tab:             new tab in the active workspace
set -eu
mode="${1:-split}"; shift 2>/dev/null || true
cd "$(dirname "$0")"
cmd="python3 $PWD/workboard.py $*"
case "$mode" in
  split)
    id=$(herdr pane split --direction right --ratio 0.35 | jq -r .result.pane.pane_id) ;;
  tab)
    id=$(herdr tab create --label board | jq -r .result.root_pane.pane_id) ;;
  *) echo "usage: open-board.sh [split|tab] [workboard args]" >&2; exit 2 ;;
esac
herdr pane rename "$id" board >/dev/null 2>&1 || true
herdr pane run "$id" "$cmd"
echo "workboard pane: $id"
