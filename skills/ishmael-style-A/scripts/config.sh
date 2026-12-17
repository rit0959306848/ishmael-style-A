#!/bin/bash
# Central settings of ishmael-style-A. Source it from other scripts (they already do). Every value can be overridden
# by an environment variable or by a personal file ~/.ishmael-style-A.env (copy ../ishmael-style-A.env.example there).
ISHMAEL_SK="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"      # the skill folder, found automatically (works inside a plugin cache too)
[ -f "$HOME/.ishmael-style-A.env" ] && . "$HOME/.ishmael-style-A.env"
export ISHMAEL_SK
export ISHMAEL_WORK="${ISHMAEL_WORK:-$PWD/ishmael-work}"            # holds "clip N/" folders, cache/, phone1.png
export ISHMAEL_RAW="${ISHMAEL_RAW:-$ISHMAEL_WORK/raw}"              # raw camera videos (IMG_*.MOV)
export ISHMAEL_PICTURES="${ISHMAEL_PICTURES:-$ISHMAEL_WORK/Pictures}"   # the Pictures folder: generated illustration images named cNNsXX_*.png (any image generator's output)
export ISHMAEL_ASR="${ISHMAEL_ASR:-$HOME/asr/sherpa-onnx-zipformer-thai-2024-06-20}"   # Thai zipformer ASR model folder
export ISHMAEL_MODELS="${ISHMAEL_MODELS:-$HOME/.ishmael-style-A/models}"   # downloaded models (RVM); outside the plugin folder so plugin updates never delete them
# Local still generator (scripts/gen_stills.py). install_deps.sh installs ComfyUI and the models into these places.
export ISHMAEL_COMFY="${ISHMAEL_COMFY:-$HOME/.ishmael-style-A/ComfyUI}"       # ComfyUI program folder
if [ -z "${ISHMAEL_COMFY_PY:-}" ]; then
  case "$(uname -s)" in MINGW*|MSYS*|CYGWIN*) ISHMAEL_COMFY_PY="$HOME/.ishmael-style-A/comfy-venv/Scripts/python.exe";; *) ISHMAEL_COMFY_PY="$HOME/.ishmael-style-A/comfy-venv/bin/python";; esac
fi
export ISHMAEL_COMFY_PY
export ISHMAEL_SD_DIR="${ISHMAEL_SD_DIR:-$ISHMAEL_COMFY/models}"             # holds checkpoints/ loras/ vae/
for v in ISHMAEL_COMFY_URL ISHMAEL_SD_CKPT ISHMAEL_SD_LORA ISHMAEL_SD_VAE; do [ -n "${!v:-}" ] && export "$v"; done
true
