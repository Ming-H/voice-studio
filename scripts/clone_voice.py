#!/usr/bin/env python3
"""Voice Studio — Cross-platform voice cloning and speech synthesis.

Supports two modes:
  1. Voice Cloning (zero-shot): clone your voice from a sample
  2. Preset Voices: use built-in Qwen3-TTS voices (no recording needed)

Supports multiple models via VOICE_MODEL env var or --model flag:
  base      → Qwen3-TTS-12Hz-1.7B-Base (default, best quality)
  0.6b      → Qwen3-TTS-12Hz-0.6B-Base (lighter, less RAM)
  custom    → Qwen3-TTS-12Hz-1.7B-CustomVoice (preset voices + emotion)

Auto-detects platform and uses the appropriate backend:
  - Apple Silicon (M1/M2/M3/M4): MLX backend (mlx-audio)
  - Windows / Linux: PyTorch backend (qwen-tts)
"""
import argparse
import os
import platform
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
VOICE_DIR = os.path.join(ROOT, "voice")
OUTPUTS = os.path.join(ROOT, "outputs")

# Model registry: name → HuggingFace repo ID
MODELS = {
    "base":       "Qwen/Qwen3-TTS-12Hz-1.7B-Base",
    "0.6b":       "Qwen/Qwen3-TTS-12Hz-0.6B-Base",
    "custom":     "Qwen/Qwen3-TTS-12Hz-1.7B-CustomVoice",
    "design":     "Qwen/Qwen3-TTS-12Hz-1.7B-VoiceDesign",
}

# MLX model paths (quantized, stored locally)
MLX_MODELS = {
    "base":       "Qwen3-TTS-12Hz-1.7B-Base-8bit",
    "0.6b":       "Qwen3-TTS-12Hz-0.6B-Base-8bit",
    "custom":     "Qwen3-TTS-12Hz-1.7B-CustomVoice-8bit",
    "design":     "Qwen3-TTS-12Hz-1.7B-VoiceDesign-8bit",
}


def detect_backend():
    """Return 'mlx' on Apple Silicon, 'torch' otherwise."""
    if platform.system() == "Darwin" and platform.machine() == "arm64":
        return "mlx"
    return "torch"


def get_model(model_key: str, backend: str) -> str:
    """Return the model path/ID for the given key and backend."""
    if model_key not in MODELS:
        available = ", ".join(MODELS.keys())
        raise ValueError(f"Unknown model '{model_key}'. Available: {available}")

    if backend == "mlx":
        engine_dir = os.path.join(ROOT, "engine")
        return os.path.join(engine_dir, "models", MLX_MODELS[model_key])
    else:
        # PyTorch: return HuggingFace repo ID (auto-downloads)
        return MODELS[model_key]


def find_voice_sample(voice_dir=VOICE_DIR):
    for f in sorted(os.listdir(voice_dir)):
        if f.endswith((".m4a", ".wav", ".mp3")) and not f.startswith(".") and not f.startswith("_"):
            return os.path.join(voice_dir, f)
    return None


# Languages supported by Qwen3-TTS (names as the models expect them)
LANGUAGES = ["Chinese", "English", "Japanese", "Korean", "German",
             "French", "Russian", "Portuguese", "Spanish", "Italian"]

GERMAN_HINTS = {"und", "der", "die", "das", "ist", "nicht", "ich", "du",
                "wir", "sie", "mit", "ein", "eine", "auf", "für", "auch",
                "zu", "den", "dem", "von", "sich", "es", "wird", "sind"}


def normalize_language(name: str) -> str:
    """Map a user-given language name (any case) to the model's name."""
    for lang in LANGUAGES:
        if name.strip().lower() == lang.lower():
            return lang
    available = ", ".join(LANGUAGES)
    raise ValueError(f"Unknown language '{name}'. Available: {available}")


def detect_language(text: str) -> str:
    """Simple language detection based on Unicode ranges and common words."""
    cjk = sum(1 for c in text if '一' <= c <= '鿿' or '㐀' <= c <= '䶿')
    if cjk > len(text) * 0.3:
        return "Chinese"
    words = {w.strip(".,;:!?\"'()").lower() for w in text.split()}
    if any(c in text for c in "äöüÄÖÜß") or len(words & GERMAN_HINTS) >= 2:
        return "German"
    return "English"


def find_transcript(sample):
    """Optional transcript of the voice sample: same name with .txt."""
    txt = os.path.splitext(sample)[0] + ".txt"
    if os.path.exists(txt):
        with open(txt, encoding="utf-8") as f:
            return f.read().strip() or None
    return None


def synthesize_clone(text, sample, output_dir, model_path, language, backend):
    """Voice cloning mode: synthesize in the user's cloned voice."""
    import subprocess

    # Convert sample to 24kHz mono WAV
    wav_path = os.path.join(os.path.dirname(sample), "_work.wav")
    subprocess.run([
        "ffmpeg", "-y", "-v", "error", "-i", sample,
        "-ar", "24000", "-ac", "1", "-c:a", "pcm_s16le", wav_path
    ], check=True)

    os.makedirs(output_dir, exist_ok=True)

    if backend == "mlx":
        from backend_mlx import synthesize
        synthesize(text, wav_path, output_dir, model_path=model_path,
                   language=language, ref_text=find_transcript(sample))
    else:
        from backend_torch import synthesize_clone
        output_path = synthesize_clone(text, wav_path, output_dir,
                                       model_id=model_path, language=language)
        print(f"Done → {output_path}")

    os.remove(wav_path)


def synthesize_preset(text, voice_name, output_dir, model_path, language, backend):
    """Preset voice mode: use built-in Qwen3-TTS voices."""
    os.makedirs(output_dir, exist_ok=True)

    if backend == "mlx":
        from backend_mlx import synthesize_preset
        output_path = synthesize_preset(text, voice_name, output_dir,
                                        model_path=model_path, language=language)
    else:
        from backend_torch import synthesize_preset
        output_path = synthesize_preset(text, voice_name, output_dir,
                                        model_id=model_path, language=language)

    print(f"Done → {output_path}")


def main():
    parser = argparse.ArgumentParser(
        description="Voice Studio: clone your voice or use preset voices",
        formatter_class=argparse.RawDescriptionHelpFormatter,
        epilog="""
Examples:
  %(prog)s "Hello"                                    # Clone mode (default model)
  %(prog)s "Hello" --model 0.6b                      # Lighter model
  %(prog)s "Hello" --mode preset --voice serena      # Preset voice
  VOICE_MODEL=0.6b %(prog)s "Hello"                   # Via env var
        """)
    parser.add_argument("text", help="Text to synthesize")
    parser.add_argument("--mode", choices=["clone", "preset"], default="clone",
                        help="Synthesis mode: clone (your voice) or preset (built-in voice)")
    parser.add_argument("--model", default=None,
                        choices=list(MODELS.keys()),
                        help="Model to use (default: base/1.7B)")
    parser.add_argument("--voice", default="serena",
                        help="Preset voice name for --mode preset (default: serena)")
    parser.add_argument("--voice-dir", default=VOICE_DIR, help="Voice sample directory")
    parser.add_argument("--output-dir", default=OUTPUTS, help="Output directory")
    parser.add_argument("--language", default=os.environ.get("VOICE_LANGUAGE"),
                        help="Force language, e.g. German or English "
                             "(default: auto-detect; env VOICE_LANGUAGE)")
    args = parser.parse_args()

    # Resolve model (CLI flag > env var > default)
    model_key = args.model or os.environ.get("VOICE_MODEL")
    if not model_key:
        # Preset voices only exist in the CustomVoice model
        model_key = "custom" if args.mode == "preset" else "base"
    backend = detect_backend()
    model_path = get_model(model_key, backend)
    lang = normalize_language(args.language) if args.language else detect_language(args.text)

    print(f"[Voice Studio] Backend: {backend} | Model: {model_key} | Mode: {args.mode} | Language: {lang}")

    if args.mode == "preset":
        # Preset voice mode
        if model_key not in ("custom", "base"):
            print(f"Note: Preset voices work best with 'custom' model. Current: {model_key}")
        synthesize_preset(args.text, args.voice, args.output_dir, model_path, lang, backend)
    else:
        # Clone mode - require voice sample
        sample = find_voice_sample(args.voice_dir)
        if not sample:
            print("Error: No voice sample found in voice/")
            print("Record 20-40 seconds → save as voice/sample.m4a")
            print("Or use preset mode: --mode preset --voice serena")
            sys.exit(1)
        synthesize_clone(args.text, sample, args.output_dir, model_path, lang, backend)


if __name__ == "__main__":
    main()
