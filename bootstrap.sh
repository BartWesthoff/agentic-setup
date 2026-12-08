#!/usr/bin/env bash
#
# bootstrap.sh - prepare a fresh machine, then install the dotfiles.
# Installs the tools the configs depend on (omp, Claude Code, gh, docker),
# builds the local LLM engine images, then runs install.sh to symlink configs.
#
# Usage: ./bootstrap.sh
# Idempotent: re-running it is safe; already-installed tools are skipped.
#
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
OS="$(uname -s)"

if [[ "$(id -u)" -eq 0 ]]; then SUDO=""; else SUDO="sudo"; fi

echo "=== bootstrap: $OS ==="

# --- gh CLI ---
if ! command -v gh >/dev/null 2>&1; then
  echo "[gh] installing GitHub CLI"
  if [[ "$OS" == "Darwin" ]]; then
    brew install gh || echo "  [warn] brew install gh failed"
  else
    (type -p curl >/dev/null || $SUDO apt-get install -y curl)
    curl -fsSL https://cli.github.com/packages/githubcli-archive-keyring.gpg \
      | $SUDO dd of=/usr/share/keyrings/githubcli-archive-keyring.gpg
    $SUDO chmod go+r /usr/share/keyrings/githubcli-archive-keyring.gpg
    echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main" \
      | $SUDO tee /etc/apt/sources.list.d/github-cli.list >/dev/null
    $SUDO apt-get update
    $SUDO apt-get install -y gh
  fi
else
  echo "[gh] already installed"
fi

# --- gh-axi (agent-ergonomic GitHub CLI; used by omp + Claude Code) ---
if ! command -v gh-axi >/dev/null 2>&1; then
  echo "[gh-axi] installing"
  npm install -g gh-axi || echo "  [warn] npm install gh-axi failed"
  npx -y skills add kunchenguid/gh-axi --skill gh-axi -g || echo "  [warn] gh-axi skill install failed"
  gh-axi setup hooks || echo "  [warn] gh-axi hook setup failed"
else
  echo "[gh-axi] already installed"
fi

# --- omp ---
if ! command -v omp >/dev/null 2>&1; then
  echo "[omp] installing omp"
  echo "  [warn] install omp manually, then re-run bootstrap.sh"
else
  echo "[omp] already installed"
fi

# --- Claude Code ---
if ! command -v claude >/dev/null 2>&1; then
  echo "[claude] installing Claude Code"
  npm install -g @anthropic-ai/claude-code || echo "  [warn] npm install failed"
else
  echo "[claude] already installed"
fi

# --- Docker + local LLM engines (Linux/CUDA) ---
if [[ "$OS" != "Darwin" ]]; then
  if ! command -v docker >/dev/null 2>&1; then
    echo "[docker] not installed; install Docker, then build the engines (see docs/models.md)"
  else
    echo "[docker] already installed"
    if [[ ! -d "$HOME/basalt" ]]; then
      git clone https://github.com/BartWesthoff/basalt "$HOME/basalt"
    fi
    if [[ -d "$HOME/basalt" ]]; then
      echo "[basalt] building engine image (this takes a while)"
      docker build -t basalt:local --build-arg CUDA_TAG=13.2.1 "$HOME/basalt" \
        || echo "  [warn] basalt image build failed"
    fi
    docker pull ghcr.io/iamwavecut/ninfer-all:cuda13.4 \
      || echo "  [warn] ninfer image pull failed"
  fi
fi

# --- macOS specifics (skeleton; fill per machine later) ---
if [[ "$OS" == "Darwin" ]]; then
  echo "[macos] skeleton - macOS-specific steps go here:"
  echo "  - Xcode Command Line Tools (git, compiler): xcode-select --install"
  echo "  - Homebrew packages: brew install gh (done above); add omp/claude installs"
  echo "  - Local LLM engines: Docker Desktop or OrbStack; GPU is Apple Silicon (no CUDA),"
  echo "    so Basalt/NInfer CUDA images do NOT run on macOS - use CPU/MLX alternatives or skip."
  echo "  - Per-machine overrides: create *.local files (see .gitignore); do not edit shared configs."
  echo "  - TODO: fill the macOS engine path (MLX/llama.cpp Metal, or cloud API) when we set up the work Mac."
fi

# --- Model weights ---
echo "[models] weights are NOT in this repo; restore them per docs/models.md"
echo "  Basalt: ~/models/basalt/*.basalt"
echo "  Bonsai: ~/ninfer/models/*.ninfer"

# --- Symlinks ---
"$REPO_DIR/install.sh"

echo
echo "Bootstrap complete. Start a fresh shell: exec bash"
echo "Then: basalt-server --quality (or --fast) and omp --basalt"
