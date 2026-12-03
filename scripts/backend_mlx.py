"""MLX backend for Apple Silicon (M1/M2/M3/M4) — uses mlx-audio."""
import os
import subprocess
import sys


def synthesize(text: str, voice_sample: str, output_dir: str, language: str = "Chinese"):
    """Synthesize speech using Qwen3-TTS MLX backend on Apple Silicon.

    Args:
        text: Text to synthesize
        voice_sample: Path to reference audio file
        output_dir: Directory for output wav
        language: Unused (MLX backend auto-detects)
    """
    # Find model path
    engine_dir = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "engine")
    model_path = os.path.join(engine_dir, "models", "Qwen3-TTS-12Hz-1.7B-Base-8bit")

    if not os.path.exists(model_path):
        print("Error: Model not found. Run: ./setup.sh")
        sys.exit(1)

    # Convert sample to 24kHz mono WAV
    wav_path = os.path.join(os.path.dirname(voice_sample), "_work.wav")
    subprocess.run([
        "ffmpeg", "-y", "-v", "error", "-i", voice_sample,
        "-ar", "24000", "-ac", "1", "-c:a", "pcm_s16le", wav_path
    ], check=True)

    # Add engine venv to path
    venv_lib = os.path.join(engine_dir, ".venv", "lib")
    for d in os.listdir(venv_lib):
        if d.startswith("python"):
            sys.path.insert(0, os.path.join(venv_lib, d, "site-packages"))
            break

    from mlx_audio.tts.utils import load_model
    from mlx_audio.tts.generate import generate_audio

    os.makedirs(output_dir, exist_ok=True)
    print("Loading model...")
    model = load_model(model_path)
    print(f"Synthesizing: {text[:50]}...")
    generate_audio(
        model=model,
        text=text,
        ref_audio=wav_path,
        ref_text=".",
        output_path=output_dir + "/",
    )

    # Cleanup
    os.remove(wav_path)
    print(f"Done → {output_dir}/")
