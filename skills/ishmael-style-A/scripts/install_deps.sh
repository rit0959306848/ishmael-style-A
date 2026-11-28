#!/bin/bash
# install_deps.sh [--yes|--dry-run]  - installs what ishmael-style-A needs and can fetch: Python packages + the Thai ASR model + the RVM matting model (hash-checked).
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
if have winget; then PM=winget; elif have brew; then PM=brew; elif have apt-get; then PM=apt; else PM=none; fi
sysid() { case "$PM:$1" in
  winget:python) echo "Python.Python.3.12";; winget:node) echo "OpenJS.NodeJS.LTS";; winget:ffmpeg) echo "Gyan.FFmpeg";;
  brew:python) echo "python";; brew:node) echo "node";; brew:ffmpeg) echo "ffmpeg";;
  apt:python) echo "python3 python-is-python3 python3-pip";; apt:node) echo "nodejs npm";; apt:ffmpeg) echo "ffmpeg";;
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
echo "Done. Now run: bash $(dirname "${BASH_SOURCE[0]}")/doctor.sh"
