"""Generate the illustration stills of one clip with a local ComfyUI (optional step; no upscaling).

Usage (source scripts/config.sh first so personal settings are exported):
  . scripts/config.sh && python -I scripts/gen_stills.py "<clip folder>" [--only 3,7] [--force] [--steps 4]

Reads  <clip folder>/image_prompts.txt : one English prompt per line (blank lines and # lines are ignored).
Writes <clip folder>/image/01.jpg, 02.jpg, ... in the same order, about 9:16 (320x576), not upscaled.
Existing files are kept, so an interrupted run continues where it stopped (--only / --force redo).
Needs ComfyUI with a Stable Diffusion 1.5 checkpoint, the LCM LoRA and a VAE (names below, env overridable).
Every image must be looked at before use: negative prompts are weak at this low cfg.
"""
import argparse, io, json, os, random, subprocess, sys, time, urllib.error, urllib.parse, urllib.request

from PIL import Image

BASE = os.environ.get("ISHMAEL_COMFY_URL", "http://127.0.0.1:8188")
COMFY = os.environ.get("ISHMAEL_COMFY") or os.path.expanduser("~/.ishmael-style-A/ComfyUI")
COMFY_PY = os.environ.get("ISHMAEL_COMFY_PY") or os.path.expanduser(
    "~/.ishmael-style-A/comfy-venv/" + ("Scripts/python.exe" if os.name == "nt" else "bin/python"))
CKPT = os.environ.get("ISHMAEL_SD_CKPT", "Realistic_Vision_V5.1.safetensors")
LORA = os.environ.get("ISHMAEL_SD_LORA", "lcm-lora-sdv1-5.safetensors")
VAE = os.environ.get("ISHMAEL_SD_VAE", "vae-ft-mse-840000-ema-pruned.safetensors")
WIDTH, HEIGHT = 320, 576
NEGATIVE = (
    "cartoon, illustration, painting, plastic skin, deformed hands, extra fingers, text, letters, logo, "
    "watermark, lowres, blurry, woman, women, girl, female, lady, nudity, naked, shirtless, bare chest, "
    "bare shoulders, bare arms, short sleeves, rolled up sleeves, sleeveless, tank top, shorts, cleavage"
)


def get(path, timeout=30):
    return urllib.request.urlopen(BASE + path, timeout=timeout).read()


def server_up():
    try:
        get("/system_stats", 3)
        return True
    except OSError:
        return False


def start_server():
    """Start ComfyUI if it is down. Returns the process we started, or None if it was already running."""
    if server_up():
        return None
    if not os.path.isfile(os.path.join(COMFY, "main.py")) or not os.path.isfile(COMFY_PY):
        sys.exit(f"ComfyUI not found (ISHMAEL_COMFY={COMFY}, ISHMAEL_COMFY_PY={COMFY_PY})")
    port = str(urllib.parse.urlsplit(BASE).port or 8188)
    proc = subprocess.Popen(
        [COMFY_PY, "main.py", "--cpu", "--port", port], cwd=COMFY,
        stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL,
        creationflags=getattr(subprocess, "CREATE_NO_WINDOW", 0),
    )
    start = time.time()
    while time.time() - start < 300:
        if server_up():
            return proc
        if proc.poll() is not None:
            break
        time.sleep(3)
    proc.terminate()
    sys.exit("ComfyUI server did not start")


def workflow(prompt, seed, steps):
    return {
        "1": {"class_type": "CheckpointLoaderSimple", "inputs": {"ckpt_name": CKPT}},
        "2": {"class_type": "LoraLoader", "inputs": {"model": ["1", 0], "clip": ["1", 1], "lora_name": LORA,
                                                     "strength_model": 1.0, "strength_clip": 1.0}},
        "3": {"class_type": "CLIPTextEncode", "inputs": {"clip": ["2", 1], "text": prompt}},
        "4": {"class_type": "CLIPTextEncode", "inputs": {"clip": ["2", 1], "text": NEGATIVE}},
        "5": {"class_type": "EmptyLatentImage", "inputs": {"width": WIDTH, "height": HEIGHT, "batch_size": 1}},
        "6": {"class_type": "KSampler", "inputs": {"model": ["2", 0], "positive": ["3", 0], "negative": ["4", 0],
                                                   "latent_image": ["5", 0], "seed": seed, "steps": steps,
                                                   "cfg": 1.5, "sampler_name": "lcm", "scheduler": "simple",
                                                   "denoise": 1.0}},
        "7": {"class_type": "VAELoader", "inputs": {"vae_name": VAE}},
        "8": {"class_type": "VAEDecode", "inputs": {"samples": ["6", 0], "vae": ["7", 0]}},
        "9": {"class_type": "SaveImage", "inputs": {"images": ["8", 0], "filename_prefix": "still"}},
    }


def generate(prompt, seed, steps):
    body = json.dumps({"prompt": workflow(prompt, seed, steps)}).encode()
    request = urllib.request.Request(BASE + "/prompt", data=body, headers={"Content-Type": "application/json"})
    try:
        job = json.load(urllib.request.urlopen(request))["prompt_id"]
    except urllib.error.HTTPError as error:
        sys.exit(error.read().decode())
    while True:
        history = json.loads(get(f"/history/{job}"))
        if job in history:
            break
        time.sleep(3)
    images = [i for out in history[job]["outputs"].values() for i in out.get("images", [])]
    if not images:
        sys.exit(f"generation failed: {history[job]['status']}")
    return Image.open(io.BytesIO(get("/view?" + urllib.parse.urlencode(images[0])))).convert("RGB")


def crop_9_16(image):
    width = min(image.width, image.height * 9 // 16)
    left = (image.width - width) // 2
    return image.crop((left, 0, left + width, image.height))


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("clip")
    parser.add_argument("--only", help="image numbers to redo, e.g. 3,7")
    parser.add_argument("--force", action="store_true", help="redo every image")
    parser.add_argument("--steps", type=int, default=4)
    args = parser.parse_args()

    prompt_file = os.path.join(args.clip, "image_prompts.txt")
    if not os.path.isfile(prompt_file):
        sys.exit(f"missing {prompt_file}")
    with open(prompt_file, encoding="utf-8-sig") as handle:
        prompts = [line.strip() for line in handle if line.strip() and not line.startswith("#")]
    only = {int(n) for n in args.only.split(",")} if args.only else None
    out_dir = os.path.join(args.clip, "image")
    os.makedirs(out_dir, exist_ok=True)

    todo = []
    for number, prompt in enumerate(prompts, 1):
        path = os.path.join(out_dir, f"{number:02d}.jpg")
        wanted = number in only if only else args.force or not os.path.exists(path)
        if wanted:
            todo.append((number, prompt, path))
    print(f"{len(prompts)} prompts, {len(todo)} to generate", flush=True)
    if not todo:
        return

    server = start_server()
    try:
        for number, prompt, path in todo:
            start = time.time()
            seed = random.randint(1, 2**31)
            crop_9_16(generate(prompt, seed, args.steps)).save(path, quality=95)
            print(f"{number:02d}.jpg  {time.time() - start:.0f}s  seed={seed}", flush=True)
    finally:
        if server:
            server.terminate()


if __name__ == "__main__":
    main()
