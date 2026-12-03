#!/usr/bin/env python3
"""Voice cloning synthesis: turn text into speech in your voice.

Usage: python scripts/clone_voice.py "text to speak"
       (called by voice.sh — use that instead)
"""
import os
import subprocess
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ENGINE = os.path.join(ROOT, "engine")
MODEL = os.path.join(ENGINE, "models", "Qwen3-TTS-12Hz-1.7B-Base-8bit")
VOICE_DIR = os.path.join(ROOT, "voice")
OUTPUTS = os.path.join(ROOT, "outputs")


def find_voice_sample():
    for f in sorted(os.listdir(VOICE_DIR)):
        if f.endswith((".m4a", ".wav", ".mp3")) and not f.startswith("."):
            return os.path.join(VOICE_DIR, f)
    return None


def main():
    text = sys.argv[1] if len(sys.argv) > 1 else \
        "Hello, this is my cloned voice."

    sample = find_voice_sample()
    if not sample:
        print("Error: No voice sample in voice/. Record 20-40s → voice/sample.m4a")
        sys.exit(1)

    if not os.path.exists(os.path.join(MODEL, "model.safetensors")):
        print("Error: Model not found. Run: ./setup.sh")
        sys.exit(1)

    # Convert sample to 24kHz mono WAV (Qwen3-TTS requirement)
    wav = os.path.join(VOICE_DIR, "_work.wav")
    subprocess.run([
        "ffmpeg", "-y", "-v", "error", "-i", sample,
        "-ar", "24000", "-ac", "1", "-c:a", "pcm_s16le", wav
    ], check=True)

    # Import mlx_audio from engine venv
    sys.path.insert(0, os.path.join(ENGINE, ".venv", "lib",
                     f"python{sys.version_info.major}.{sys.version_info.minor}",
                     "site-packages"))

    from mlx_audio.tts.utils import load_model
    from mlx_audio.tts.generate import generate_audio

    os.makedirs(OUTPUTS, exist_ok=True)

    print(f"Loading model...")
    model = load_model(MODEL)
    print(f"Synthesizing: {text[:50]}...")
    generate_audio(model=model, text=text,
                   ref_audio=wav, ref_text=".",
                   output_path=OUTPUTS + "/")

    os.remove(wav)
    print(f"Done → {OUTPUTS}/")


if __name__ == "__main__":
    main()
