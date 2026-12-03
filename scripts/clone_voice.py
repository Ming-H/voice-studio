#!/usr/bin/env python3
"""Voice Studio — Cross-platform voice cloning synthesis.

Auto-detects platform and uses the appropriate backend:
  - Apple Silicon (M1/M2/M3/M4): MLX backend (mlx-audio)
  - Windows / Linux: PyTorch backend (qwen-tts)

Usage: python scripts/clone_voice.py "text to speak"
       (called by voice.sh / voice.bat — use those instead)
"""
import argparse
import os
import platform
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
VOICE_DIR = os.path.join(ROOT, "voice")
OUTPUTS = os.path.join(ROOT, "outputs")


def detect_backend():
    """Return 'mlx' on Apple Silicon, 'torch' otherwise."""
    if platform.system() == "Darwin" and platform.machine() == "arm64":
        return "mlx"
    return "torch"


def find_voice_sample():
    for f in sorted(os.listdir(VOICE_DIR)):
        if f.endswith((".m4a", ".wav", ".mp3")) and not f.startswith(".") and not f.startswith("_"):
            return os.path.join(VOICE_DIR, f)
    return None


def detect_language(text: str) -> str:
    """Simple language detection based on Unicode ranges."""
    cjk = sum(1 for c in text if '一' <= c <= '鿿' or '㐀' <= c <= '䶿')
    if cjk > len(text) * 0.3:
        return "Chinese"
    return "English"


def main():
    parser = argparse.ArgumentParser(description="Voice Studio: clone your voice, synthesize speech")
    parser.add_argument("text", help="Text to synthesize")
    parser.add_argument("--voice-dir", default=VOICE_DIR, help="Voice sample directory")
    parser.add_argument("--output-dir", default=OUTPUTS, help="Output directory")
    parser.add_argument("--language", default=None, help="Force language (Chinese/English)")
    args = parser.parse_args()

    # Find voice sample
    global VOICE_DIR
    VOICE_DIR = args.voice_dir
    sample = find_voice_sample()
    if not sample:
        print("Error: No voice sample found in voice/")
        print("Record 20-40 seconds → save as voice/sample.m4a")
        sys.exit(1)

    # Detect language
    lang = args.language or detect_language(args.text)

    # Select and run backend
    backend = detect_backend()
    if backend == "mlx":
        from backend_mlx import synthesize
    else:
        from backend_torch import synthesize

    print(f"[Voice Studio] Backend: {backend} | Language: {lang}")
    synthesize(args.text, sample, args.output_dir, language=lang)


if __name__ == "__main__":
    main()
