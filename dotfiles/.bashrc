# .bashrc

# If not running interactively, don't do anything
[[ $- != *i* ]] && return

alias ls='ls --color=auto'
PS1='[\u@\h \W]\$ '

export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"  # This loads nvm
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"  # This loads nvm bash_completion

# Pi
export PATH="/home/void/.pi/agent/bin:$PATH"
export PATH="$HOME/.local/bin:$PATH"

# Local LLM (llama.cpp Vulkan on RTX 5070) + whisper.cpp
export LD_LIBRARY_PATH="$HOME/.local/share/llama.cpp:$HOME/.local/share/whisper.cpp:$LD_LIBRARY_PATH"
export LLAMA_MODEL="$HOME/.local/share/models/Qwen3-8B-Q4_K_M.gguf"

# `omp --local`: start/reuse the local Qwen4 Basalt server (quality profile), then run omp on it.
# `omp --basalt`: start/reuse the local Qwen4 Basalt server (140K context) on its last profile, then run omp on it
#                with thinking off (Shift+Tab in omp turns it on).
# `omp --basalt-quality` / `omp --basalt-fast`: the same on the 3-bit pack / the faster 2.75-bit pack
# `omp --help` adds a section listing these local-model flags.
omp() {
  local -a args=()
  local has_local=0 has_basalt=0 has_model=0 has_lean=0 has_tools=0 has_thinking=0 has_help=0 a basalt_profile=""
  for a in "$@"; do
    case "$a" in
      --local) has_local=1 ;;
      --basalt) has_basalt=1 ;;
      --basalt-quality) has_basalt=1; basalt_profile=--quality ;;
      --basalt-fast) has_basalt=1; basalt_profile=--fast ;;
      --qwen) echo "omp: --qwen (tqLLM) was removed on 2026-12-08; use --basalt-fast or --basalt-quality" >&2; return 2 ;;
      --thinking | --thinking=*) has_thinking=1; args+=("$a") ;;
      --model | --model=*) has_model=1; args+=("$a") ;;
      --lean) has_lean=1 ;;
      --tools | --tools=*) has_tools=1; args+=("$a") ;;
      -h | --help) has_help=1; args+=("$a") ;;
      *) args+=("$a") ;;
    esac
  done
  if (( has_help )) && (( ${#args[@]} == 1 )); then
    command omp --help
    cat <<'EOF'

LOCAL MODELS (shell wrapper in ~/.bashrc)
  --basalt-fast     Qwen4-35B-A3B on Basalt, 2.75-bit IQ2_S pack + MTP drafter (fastest, ~20% over quality)
  --basalt-quality  Qwen4-35B-A3B on Basalt, 3-bit IQ3_XXS pack + MTP drafter (better benchmark scores)
  --basalt          Qwen4-35B-A3B on Basalt, whichever profile ran last (basalt-server --status shows it)
  --local           Qwen4-35B-A3B on Basalt, quality profile (default local model)
  --lean            slim config (~/.omp/lean.yml) and tools read,write,edit,bash,glob,grep
  Local runs start with thinking off; pass --thinking=<level> or press Shift+Tab to turn it on.
  Server control: basalt-server --status | --logs | --stop | --fast | --quality
EOF
    return 0
  fi
  if (( has_lean )); then
    args=(--config /home/void/.omp/lean.yml "${args[@]}")
    if (( ! has_tools )); then
      args=(--tools=read,write,edit,bash,glob,grep "${args[@]}")
    fi
  fi
  if (( has_local + has_basalt > 1 )); then
    echo "omp: use only one of --local or --basalt* (Qwen4 Basalt)" >&2
    return 2
  fi
  if (( has_basalt )); then
    basalt-server --ensure $basalt_profile || return $?
    (( has_thinking )) || args=(--thinking off "${args[@]}")
    if (( ! has_model )); then
      command omp --model basalt/Qwen4-35B-A3B "${args[@]}"
    else
      command omp "${args[@]}"
    fi
  elif (( has_local )); then
    basalt-server --ensure --quality || return $?
    (( has_thinking )) || args=(--thinking off "${args[@]}")
    if (( ! has_model )); then
      command omp --model basalt/Qwen4-35B-A3B "${args[@]}"
    else
      command omp "${args[@]}"
    fi
  else
    command omp "${args[@]}"
  fi
}
. "$HOME/.cargo/env"
export TZ=Europe/Amsterdam
