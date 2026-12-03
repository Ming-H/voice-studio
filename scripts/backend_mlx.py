"""MLX backend for Apple Silicon (M1/M2/M3/M4) — uses mlx-audio."""
import os
import glob
import subprocess
import sys


def _get_model_path(model_key: str = "base") -> str:
    """Resolve local MLX model path."""
    engine_dir = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "engine")
    mlx_names = {
        "base":   "Qwen3-TTS-12Hz-1.7B-Base-8bit",
        "0.6b":   "Qwen3-TTS-12Hz-0.6B-Base-8bit",
        "custom": "Qwen3-TTS-12Hz-1.7B-CustomVoice-8bit",
        "design": "Qwen3-TTS-12Hz-1.7B-VoiceDesign-8bit",
    }
    model_path = os.path.join(engine_dir, "models", mlx_names.get(model_key, mlx_names["base"]))

    if not os.path.exists(model_path):
        print(f"Error: Model not found at {model_path}")
        print("Run: ./setup.sh")
        sys.exit(1)
    return model_path


def _add_venv_path():
    """Add engine venv to sys.path for mlx_audio imports."""
    engine_dir = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "engine")
    venv_lib = os.path.join(engine_dir, ".venv", "lib")
    for d in os.listdir(venv_lib):
        if d.startswith("python"):
            sys.path.insert(0, os.path.join(venv_lib, d, "site-packages"))
            break


def _save_output(output_dir):
    """Get next available output filename."""
    os.makedirs(output_dir, exist_ok=True)
    existing = glob.glob(os.path.join(output_dir, "audio_*.wav"))
    return len(existing)


def synthesize(text: str, voice_sample: str, output_dir: str,
               model_path: str = None, model_key: str = "base"):
    """Clone mode: synthesize text in the user's voice using MLX."""
    if model_path is None:
        model_path = _get_model_path(model_key)

    # Convert sample to 24kHz mono WAV
    wav_path = os.path.join(os.path.dirname(voice_sample), "_work.wav")
    subprocess.run([
        "ffmpeg", "-y", "-v", "error", "-i", voice_sample,
        "-ar", "24000", "-ac", "1", "-c:a", "pcm_s16le", wav_path
    ], check=True)

    _add_venv_path()
    from mlx_audio.tts.utils import load_model
    from mlx_audio.tts.generate import generate_audio

    print("Loading model...")
    model = load_model(model_path)
    print(f"Synthesizing (clone): {text[:50]}...")
    generate_audio(model=model, text=text,
                   ref_audio=wav_path, ref_text=".",
                   output_path=output_dir + "/")

    os.remove(wav_path)
    print(f"Done → {output_dir}/")


def synthesize_preset(text: str, voice_name: str, output_dir: str,
                      model_path: str = None, model_key: str = "custom"):
    """Preset mode: use a built-in voice via CustomVoice model."""
    if model_path is None:
        model_path = _get_model_path(model_key)

    _add_venv_path()
    from mlx_audio.tts.utils import load_model
    from mlx_audio.tts.generate import generate_audio

    print("Loading model...")
    model = load_model(model_path)

    # Build instruction for the specified voice
    instruction = f"Read this in a {voice_name} voice."
    print(f"Synthesizing (preset: {voice_name}): {text[:50]}...")
    generate_audio(model=model, text=text,
                   instruct=instruction,
                   output_path=output_dir + "/")

    print(f"Done → {output_dir}/")
