#!/bin/bash
# install_deps.sh [--yes|--dry-run]  - installs what ishmael-style-A needs and can fetch: Python packages + the Thai ASR model + the RVM matting model
# + ComfyUI (CPU) and the three still-generator models (all hash-checked).
# Nothing is installed without your OK (--yes skips the question). The ASR model (about 700 MB) comes from its official release page.
# Missing programs (python, node, ffmpeg) are installed with winget (Windows), brew (macOS) or apt (Linux). If it installs any, CLOSE and REOPEN Claude Code and run this script again.
# HyperFrames downloads itself on first `npx hyperframes`. Tested on Windows only.
. "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/config.sh"
URL="https://github.com/k2-fsa/sherpa-onnx/releases/download/asr-models/sherpa-onnx-zipformer-thai-2024-06-20.tar.bz2"
PARENT="$(dirname "$ISHMAEL_ASR")"
RVM_URL="https://github.com/PeterL1n/RobustVideoMatting/releases/download/v1.0.0/rvm_mobilenetv3_fp32.onnx"
RVM_SHA="88d4531297118f595bf2fd60f6f566aec2e559393802d1f436c380f0cbbd2828"
RVM="$ISHMAEL_MODELS/rvm_mobilenetv3_fp32.onnx"
have() { command -v "$1" >/dev/null 2>&1; }
SYS=()
python -c "import sys" >/dev/null 2>&1 || SYS+=(python)
have node || SYS+=(node)
have ffmpeg || SYS+=(ffmpeg)
have git || SYS+=(git)
if have winget; then PM=winget; elif have brew; then PM=brew; elif have apt-get; then PM=apt; else PM=none; fi
sysid() { case "$PM:$1" in
  winget:python) echo "Python.Python.3.12";; winget:git) echo "Git.Git";; brew:git|apt:git) echo "git";; winget:node) echo "OpenJS.NodeJS.LTS";; winget:ffmpeg) echo "Gyan.FFmpeg";;
  brew:python) echo "python";; brew:node) echo "node";; brew:ffmpeg) echo "ffmpeg";;
  apt:python) echo "python3 python-is-python3 python3-pip python3-venv";; apt:node) echo "nodejs npm";; apt:ffmpeg) echo "ffmpeg";;
esac; }
echo "Plan:"
if [ ${#SYS[@]} -gt 0 ]; then
  if [ $PM = none ]; then echo "  0. MISSING programs: ${SYS[*]} - no package manager found (winget/brew/apt): install them by hand, then run this script again"
  else echo "  0. install the missing programs with $PM: ${SYS[*]}"; fi
else echo "  0. python, node and ffmpeg: already installed (skipped)"; fi
echo "  1. pip install numpy onnxruntime pillow"
if [ -f "$ISHMAEL_ASR/tokens.txt" ]; then echo "  2. Thai ASR model: already present at $ISHMAEL_ASR (skipped)"; NEED_ASR=0
else echo "  2. download the Thai ASR model (~700 MB) from $URL and unpack it into $PARENT"; NEED_ASR=1; fi
if [ -f "$RVM" ]; then echo "  3. RVM matting model: already present at $RVM (skipped)"; NEED_RVM=0
else echo "  3. download the RVM matting model (15 MB, GPL-3.0, official release page) into $ISHMAEL_MODELS and check its SHA-256"; NEED_RVM=1; fi
COMFY_TAG="v0.47.0"
HF="https://huggingface.co"
# folder | file name | sha256 | url
SD_MODELS=(
 "checkpoints|Realistic_Vision_V5.1.safetensors|00445494c80979e173c267644ea2d7c67a37fe3c50c9f4d5a161d8ecdd96cb2f|$HF/SG161222/Realistic_Vision_V5.1_noVAE/resolve/main/Realistic_Vision_V5.1.safetensors"
 "loras|lcm-lora-sdv1-5.safetensors|8f90d840e075ff588a58e22c6586e2ae9a6f7922996ee6649a7f01072333afe4|$HF/latent-consistency/lcm-lora-sdv1-5/resolve/main/pytorch_lora_weights.safetensors"
 "vae|vae-ft-mse-840000-ema-pruned.safetensors|735e4c3a447a3255760d7f86845f09f937809baa529c17370d83e4c3758f3c75|$HF/stabilityai/sd-vae-ft-mse-original/resolve/main/vae-ft-mse-840000-ema-pruned.safetensors"
)
NEED_COMFY=0; [ -f "$ISHMAEL_COMFY/main.py" ] && "$ISHMAEL_COMFY_PY" -c "import torch,safetensors" >/dev/null 2>&1 || NEED_COMFY=1
if [ $NEED_COMFY = 0 ]; then echo "  4. ComfyUI: already present at $ISHMAEL_COMFY (skipped)"
else echo "  4. install ComfyUI $COMFY_TAG (GPL-3.0) with CPU PyTorch into $ISHMAEL_COMFY (several GB)"; fi
echo "  5. still-generator models into $ISHMAEL_SD_DIR (about 4.7 GB in total, present files are skipped; see THIRD-PARTY-NOTICES.md for their licences)"
[ "$1" = "--dry-run" ] && { echo "(dry run: nothing done)"; exit 0; }
if [ "$1" != "--yes" ]; then read -r -p "Proceed? [y/N] " a; case "$a" in y|Y|yes) ;; *) echo "cancelled"; exit 1;; esac; fi
if [ ${#SYS[@]} -gt 0 ]; then
  [ $PM = none ] && { echo "Install ${SYS[*]} by hand first."; exit 1; }
  for p in "${SYS[@]}"; do
    id="$(sysid $p)"
    case $PM in
      winget) winget install -e --id "$id" --accept-package-agreements --accept-source-agreements || exit 1;;
      brew) brew install $id || exit 1;;
      apt) sudo apt-get install -y $id || exit 1;;
    esac
  done
  echo "Programs installed. CLOSE and REOPEN Claude Code (so the new PATH is seen), then run this script again to finish the rest."
  exit 0
fi
python -X utf8 -m pip install numpy onnxruntime pillow || exit 1
if [ $NEED_ASR = 1 ]; then
  mkdir -p "$PARENT" && T="$PARENT/_asr_download.tar.bz2" && curl -L --fail -o "$T" "$URL" && tar -xjf "$T" -C "$PARENT" && rm -f "$T" || { echo "ASR download failed"; exit 1; }
fi
if [ $NEED_RVM = 1 ]; then
  mkdir -p "$ISHMAEL_MODELS" && curl -L --fail -o "$RVM.part" "$RVM_URL" || { echo "RVM download failed"; rm -f "$RVM.part"; exit 1; }
  GOT="$(python -X utf8 -c "import hashlib,sys;print(hashlib.sha256(open(sys.argv[1],'rb').read()).hexdigest())" "$RVM.part")"
  if [ "$GOT" = "$RVM_SHA" ]; then mv "$RVM.part" "$RVM" && echo "RVM model ok (hash verified)"; else echo "RVM hash mismatch: expected $RVM_SHA got $GOT"; rm -f "$RVM.part"; exit 1; fi
fi
if [ $NEED_COMFY = 1 ]; then
  if [ ! -f "$ISHMAEL_COMFY/main.py" ]; then
    git clone --depth 1 --branch "$COMFY_TAG" https://github.com/comfyanonymous/ComfyUI "$ISHMAEL_COMFY" || { echo "ComfyUI download failed"; exit 1; }
  fi
  if [ ! -x "$ISHMAEL_COMFY_PY" ]; then
    python -X utf8 -m venv "$(dirname "$(dirname "$ISHMAEL_COMFY_PY")")" || { echo "could not create the ComfyUI environment"; exit 1; }
  fi
  case "$(uname -s)" in Darwin) IDX=();; *) IDX=(--index-url https://download.pytorch.org/whl/cpu);; esac
  "$ISHMAEL_COMFY_PY" -m pip install torch torchvision torchaudio "${IDX[@]}" || exit 1
  "$ISHMAEL_COMFY_PY" -X utf8 -m pip install -r "$ISHMAEL_COMFY/requirements.txt" || exit 1
fi
for m in "${SD_MODELS[@]}"; do
  IFS='|' read -r dir name sha url <<< "$m"; f="$ISHMAEL_SD_DIR/$dir/$name"
  [ -f "$f" ] && { echo "$name: already present"; continue; }
  mkdir -p "$ISHMAEL_SD_DIR/$dir" && curl -L --fail -C - -o "$f.part" "$url" || { echo "$name download failed (run again to resume)"; exit 1; }
  GOT="$(python -X utf8 -c "import hashlib,sys;print(hashlib.file_digest(open(sys.argv[1],'rb'),'sha256').hexdigest())" "$f.part")"
  if [ "$GOT" = "$sha" ]; then mv "$f.part" "$f" && echo "$name ok (hash verified)"; else echo "$name hash mismatch: expected $sha got $GOT"; rm -f "$f.part"; exit 1; fi
done
echo "Done. Now run: bash $(dirname "${BASH_SOURCE[0]}")/doctor.sh"
