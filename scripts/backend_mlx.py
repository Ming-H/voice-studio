"""MLX backend for Apple Silicon (M1/M2/M3/M4) — uses mlx-audio."""
import os
import glob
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


def _next_prefix(output_dir):
    """Next free file prefix (audio_000, audio_001, ...) so runs never overwrite."""
    os.makedirs(output_dir, exist_ok=True)
    n = 0
    while glob.glob(os.path.join(output_dir, f"audio_{n:03d}*.wav")):
        n += 1
    return f"audio_{n:03d}"


def synthesize(text: str, voice_sample: str, output_dir: str,
               model_path: str = None, model_key: str = "base",
               language: str = "auto", ref_text: str = None):
    """Clone mode: synthesize text in the user's voice using MLX.

    voice_sample must already be a 24kHz mono WAV (clone_voice.py converts it).
    ref_text is the transcript of the voice sample; with it the model clones
    the voice more faithfully. Without it a placeholder is used as before.
    """
    if model_path is None:
        model_path = _get_model_path(model_key)

    _add_venv_path()
    from mlx_audio.tts.utils import load_model
    from mlx_audio.tts.generate import generate_audio

    prefix = _next_prefix(output_dir)
    print("Loading model...")
    model = load_model(model_path)
    print(f"Synthesizing (clone, {language}): {text[:50]}...")
    generate_audio(model=model, text=text,
                   ref_audio=voice_sample, ref_text=ref_text or ".",
                   lang_code=language.lower(),
                   output_path=output_dir, file_prefix=prefix, join_audio=True)

    out = os.path.join(output_dir, prefix + ".wav")
    print(f"Done → {out}")
    return out


def synthesize_preset(text: str, voice_name: str, output_dir: str,
                      model_path: str = None, model_key: str = "custom",
                      language: str = "auto"):
    """Preset mode: use a built-in voice via CustomVoice model."""
    if model_path is None:
        model_path = _get_model_path(model_key)

    _add_venv_path()
    from mlx_audio.tts.utils import load_model
    from mlx_audio.tts.generate import generate_audio

    prefix = _next_prefix(output_dir)
    print("Loading model...")
    model = load_model(model_path)

    # The CustomVoice model selects the speaker via `voice`
    print(f"Synthesizing (preset: {voice_name}, {language}): {text[:50]}...")
    generate_audio(model=model, text=text,
                   voice=voice_name,
                   lang_code=language.lower(),
                   output_path=output_dir, file_prefix=prefix, join_audio=True)

    return os.path.join(output_dir, prefix + ".wav")
