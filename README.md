# ishmael-style-A (Claude Code plugin)

Makes **Vox-style vertical (1080x1920) Thai talking-head explainer clips** with HyperFrames: keyed speaker at the bottom, three full-screen speaker windows, red kinetic keywords, word-timed captions that dodge the face, click SFX, voice clean-up, RVM matting, title card, and **local generation of the illustration stills** (ComfyUI, CPU). Skill name: `ishmael-style-A`. สกิลทำคลิปแนวตั้งสไตล์ Vox ภาษาไทย (ผู้พูดแยกฉาก, คำแดง, คำบรรยายตามเวลาพูด)

## Quick start (3 steps)
1. Have Claude Code (on Windows it needs Git for Windows).
2. In Claude Code run, one after the other:
   `/plugin marketplace add rit0959306848/ishmael-style-A` then `/plugin install ishmael-style-A@ishmael-style-A-marketplace`
3. Tell Claude: **"set up ishmael-style-A"**. Claude asks for your four folders and where to save the settings file, runs the machine check, and, with your OK, runs the installer: it installs missing programs (Python, Node.js, ffmpeg via winget / brew / apt), the Python packages, the Thai ASR model (700 MB), the RVM matting model (15 MB), ComfyUI with CPU PyTorch and the three image models (about 4.7 GB), all models hash-checked. Allow about 15 GB of free disk space. If it had to install programs, close and reopen Claude Code and say "continue the setup". Then say "make a clip from <your video>".

Tested on Windows 11 only; the macOS/Linux branches of the installer are written but untested.

**Windows shortcut:** instead of letting Claude do the programs, run `powershell -ExecutionPolicy Bypass -File setup-windows.ps1` once (it asks first; `-DryRun` only shows the plan). It installs Git, Python, Node.js, ffmpeg if missing and then the packages, ComfyUI and all models.

## Requirements (the installer can do all of this for you)
| Needs | Tested with | Windows | macOS | Linux |
|---|---|---|---|---|
| Python 3 + numpy, onnxruntime, pillow | Python 3.12.10, numpy 2.5.3, onnxruntime 1.32.0, pillow 12.3.0 | `winget install -e --id Python.Python.3.12` | `brew install python` | `sudo apt install python3 python-is-python3 python3-pip` |
| Node.js (with npm / npx) | Node 24.19.0, npm 11.17.0 | `winget install -e --id OpenJS.NodeJS.LTS` | `brew install node` | `sudo apt install nodejs npm` |
| ffmpeg + ffprobe | ffmpeg 9.0.2 (gyan.dev full build) | `winget install -e --id Gyan.FFmpeg` | `brew install ffmpeg` | `sudo apt install ffmpeg` |
| HyperFrames | 0.9.102 | downloads itself on first `npx hyperframes` | same | same |
| Git (Windows only, needed by Claude Code) | Git 2.55 for Windows | `winget install -e --id Git.Git` | - | - |

Tested on Windows 11 only. Other versions may work but were not tried. `scripts/doctor.sh` prints the matching command for anything missing; `scripts/install_deps.sh` runs them for you after asking.

## Install (auto-updates through the plugin marketplace)
```
/plugin marketplace add rit0959306848/ishmael-style-A
/plugin install ishmael-style-A@ishmael-style-A-marketplace
```
Updates reach users only when `version` in `.claude-plugin/plugin.json` is raised (maintainer: bump it on every release). Manual install without updates: copy `skills/ishmael-style-A` into `~/.claude/skills/`.

## First run: settings and dependencies (nothing is hard-coded)
1. On first use Claude asks you for four folders and **where to save the settings file** (suggested `~/.ishmael-style-A.env`), then writes it there. You can also copy `skills/ishmael-style-A/ishmael-style-A.env.example` yourself or set environment variables: `ISHMAEL_WORK` (project folders), `ISHMAEL_RAW` (raw videos), `ISHMAEL_PICTURES` (the **Pictures** folder with the illustration images `cNNsXX_*.png`), `ISHMAEL_ASR` (Thai ASR model folder).
2. `bash skills/ishmael-style-A/scripts/doctor.sh` lists what is missing.
3. `bash skills/ishmael-style-A/scripts/install_deps.sh` installs the Python packages and downloads the Thai ASR model, the RVM model, ComfyUI and the image models after asking you. `--dry-run` only shows the plan.

## Illustration stills (generated on your PC)
The skill writes 15 prompts from the narration and `scripts/gen_stills.py` renders them at 320x576 (4 steps, no upscaling, so they look soft when zoomed). On the author's CPU-only PC (AMD Ryzen 5 7430U, 16 GB RAM) this takes about 2-3 minutes per image, about 35 minutes per clip. To use a ComfyUI you already have, set `ISHMAEL_COMFY`, `ISHMAEL_COMFY_PY` and `ISHMAEL_SD_DIR` in your settings file. The models have their own use restrictions (see `THIRD-PARTY-NOTICES.md`); you are responsible for how you use the pictures.

## Your consultation number
Before your first clip Claude **asks which phone number to show**, makes `phone1.png` (516x120, transparent) with `scripts/make_phone.py` and saves it in your work folder (`ISHMAEL_WORK`). Later clips reuse it; ask Claude to change it at any time. The shipped `0XX-XXX-XXXX` image is only a placeholder.

## What the plugin does NOT contain (and why you do not need to bundle it)
HyperFrames (downloads itself on first use). Python 3, Node.js, ffmpeg, the Thai ASR model (700 MB) and the RVM model (15 MB), ComfyUI and the image models are fetched by `install_deps.sh`. Bundling them would make the plugin huge and mix in other licences; the scripts above install them on demand instead.

## Included files and licences
- This package: MIT (`LICENSE`). Third-party details: `THIRD-PARTY-NOTICES.md`.
- `assets/scaffold/fonts/IBMPlexSansThai-Bold.ttf` - IBM Plex Sans Thai (SIL OFL, text next to the font).
- `assets/click-source.wav`, `grain.png`, `phone1.png` - the author's own assets (MIT with the rest).
- The RVM matting model (GPL-3.0 upstream) is **not** bundled: `install_deps.sh` downloads it into `ISHMAEL_MODELS` (default `~/.ishmael-style-A/models`, outside the plugin so updates never delete it) and verifies its SHA-256.

## Notes
- `SKILL.md` contains the author's own working rules and an optional persona bullet ("Ishmael"); other users may delete that bullet. Image content rules (no women, men fully clothed, no nudity, no depiction of the Prophet) are the author's house rules for his channel; change them for your own use.
- Only still frames and files were checked during development; audio and motion were not auditioned by the author's assistant.
