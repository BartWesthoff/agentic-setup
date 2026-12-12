#!/usr/bin/env bash
#
# install.sh - symlink dotfiles from this repo into their default locations.
# Re-runnable and safe: any existing real file/dir is backed up (never deleted)
# before a symlink replaces it. Stale/incorrect symlinks are replaced.
#
# Usage:   ./install.sh
# The repo can live anywhere; paths are resolved relative to this script.
#
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ts="$(date +%Y%m%d-%H%M%S)"

# Symlinks to create:  <source within repo>|<target in $HOME>
LINKS=(
  "dotfiles/.bashrc|$HOME/.bashrc"
  "dotfiles/.profile|$HOME/.profile"
  "dotfiles/.bash_profile|$HOME/.bash_profile"
  "dotfiles/.gitconfig|$HOME/.gitconfig"
  "dotfiles/.xinitrc|$HOME/.xinitrc"
  "omp/.omp/agent/models.yml|$HOME/.omp/agent/models.yml"
  "omp/.omp/AGENTS.md|$HOME/.omp/AGENTS.md"
  "omp/.omp/agent/config.yml|$HOME/.omp/agent/config.yml"
  "claude/.claude/hooks|$HOME/.claude/hooks"
  "omp/.omp/lean.yml|$HOME/.omp/lean.yml"
  "omp/.omp/marketplaces.json|$HOME/.omp/marketplaces.json"
  "omp/.omp/plugins/installed_plugins.json|$HOME/.omp/plugins/installed_plugins.json"
  "omp/.omp/plugins/omp-plugins.lock.json|$HOME/.omp/plugins/omp-plugins.lock.json"
  "claude/.claude/settings.json|$HOME/.claude/settings.json"
  "claude/.claude/CLAUDE.md|$HOME/.claude/CLAUDE.md"
  "agents/.agents/skills/local-delegate|$HOME/.agents/skills/local-delegate"
  "agents/.agents/skills/local-delegate|$HOME/.claude/skills/local-delegate"
  "scripts/qwen-worker|$HOME/.local/bin/qwen-worker"
)

for pair in "${LINKS[@]}"; do
  src="${pair%%|*}"
  dst="${pair##*|}"
  src_path="$REPO_DIR/$src"
  dst_dir="$(dirname "$dst")"

  if [[ ! -e "$src_path" ]]; then
    echo "[warn] missing source: $src"
    continue
  fi

  mkdir -p "$dst_dir"

  if [[ -L "$dst" ]]; then
    current="$(readlink "$dst")"
    if [[ "$current" == "$src_path" ]]; then
      echo "[ok]   $dst -> $src (already linked)"
      continue
    fi
    rm "$dst"
  elif [[ -e "$dst" ]]; then
    cp "$dst" "$dst.bak-$ts"
    echo "[bak]  $dst -> $dst.bak-$ts"
    rm "$dst"
  fi

  ln -s "$src_path" "$dst"
  echo "[link] $dst -> $src"
done

echo
echo "All set. Start a fresh shell: exec bash"
