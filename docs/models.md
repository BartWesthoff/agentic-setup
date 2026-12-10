# Model weights & engine images (restore guide)

Large artifacts are NOT in this repo. On a fresh PC, restore them in this order:

## 1. Basalt engine (the main local LLM)

- Source: fork `BartWesthoff/basalt` (fork of `jesdga95/basalt`), `main` branch.
- Build the image:
  ```sh
  git clone https://github.com/BartWesthoff/basalt
  cd basalt
  docker build -t basalt:local --build-arg CUDA_TAG=13.2.1 .
  ```
  (Dockerfile default CUDA_TAG=13.4.3; this machine used 13.2.1.)
- Weights: `~/models/basalt/Qwen4-35B-A3B-GSQ-RCO-IQ3_XXS.basalt` (quality) and the fast 2.75-bit IQ2_S pack, converted from the ISTA-DASLab Qwen4-35B-A3B GSQ-RCO GGUFs via `tools/convert/convert.py` (needs the local changes on fork main: MTP trunk trimming, BF16 attn_kv Q8_0 side quantization, IQ2/IQ3 down-row pairs).
- Server: `scripts/basalt-server --quality|--fast` (port 8087), then `omp --basalt`.

## 2. Model sources (if weights are lost)

- Qwen4-35B-A3B GSQ-RCO packs: ISTA-DASLab (HuggingFace), converted locally.
