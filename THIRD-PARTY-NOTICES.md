# Third-party notices

This package is MIT-licensed (see LICENSE). It uses the following third-party items, which keep their own licences.

| Item | How it is used | Licence |
|---|---|---|
| IBM Plex Sans Thai Bold (`skills/ishmael-style-A/assets/scaffold/fonts/IBMPlexSansThai-Bold.ttf`) | bundled font for title cards | SIL Open Font License 1.1, text in `skills/ishmael-style-A/assets/scaffold/fonts/OFL.txt` |
| Robust Video Matting model `rvm_mobilenetv3_fp32.onnx` (PeterL1n/RobustVideoMatting) | NOT bundled: `install_deps.sh` downloads it from the project's release page into the user's own folder and checks its SHA-256 | GPL-3.0 (upstream repository licence) |
| sherpa-onnx Thai zipformer ASR model `sherpa-onnx-zipformer-thai-2024-06-20` (k2-fsa/sherpa-onnx) | NOT bundled: downloaded by `install_deps.sh` from the official release page | the sherpa-onnx project is Apache-2.0; check the model card for the model file's own terms |
| ComfyUI v0.47.0 (comfyanonymous/ComfyUI) and PyTorch | NOT bundled: installed by `install_deps.sh` | ComfyUI GPL-3.0; PyTorch BSD-style |
| Realistic Vision V5.1 (SG161222/Realistic_Vision_V5.1_noVAE) | NOT bundled: downloaded from Hugging Face, hash-checked | CreativeML OpenRAIL-M: commercial use allowed with use restrictions, read the licence before use |
| LCM LoRA SD1.5 (latent-consistency/lcm-lora-sdv1-5) | NOT bundled: downloaded from Hugging Face, hash-checked | OpenRAIL++ |
| sd-vae-ft-mse (stabilityai/sd-vae-ft-mse-original) | NOT bundled: downloaded from Hugging Face, hash-checked | MIT |
| HyperFrames, ffmpeg, Node.js, Python, numpy, onnxruntime, pillow | NOT bundled: installed by the user | their own licences |

The author's own assets (`click-source.wav`, `grain.png`, `phone1.png`) are covered by this package's MIT licence.
