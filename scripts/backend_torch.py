"""PyTorch backend for Windows/Linux — uses the official qwen-tts package."""
import os
import glob
import subprocess
import sys


def _load_model(model_id: str):
    """Load Qwen3-TTS model via PyTorch."""
    import torch
    from qwen_tts import Qwen3TTSModel

    if torch.cuda.is_available():
        device = "cuda:0"
        dtype = torch.bfloat16
        print(f"Using NVIDIA GPU: {torch.cuda.get_device_name(0)}")
    else:
        device = "cpu"
        dtype = torch.float32
        print("No GPU detected, using CPU (will be slow)")

    print(f"Loading {model_id}...")
    return Qwen3TTSModel.from_pretrained(model_id, device_map=device, dtype=dtype)


def _save_output(wavs, sr, output_dir):
    """Save audio to next available file."""
    import soundfile as sf
    os.makedirs(output_dir, exist_ok=True)
    existing = glob.glob(os.path.join(output_dir, "audio_*.wav"))
    out_path = os.path.join(output_dir, f"audio_{len(existing):03d}.wav")
    sf.write(out_path, wavs[0], sr)
    return out_path


def synthesize_clone(text: str, voice_sample: str, output_dir: str,
                     model_id: str = "Qwen/Qwen3-TTS-12Hz-1.7B-Base",
                     language: str = "Chinese"):
    """Clone mode: synthesize text in the user's voice."""
    model = _load_model(model_id)

    # Convert sample if needed
    if not voice_sample.endswith(".wav"):
        wav_path = voice_sample.rsplit(".", 1)[0] + "_converted.wav"
        subprocess.run([
            "ffmpeg", "-y", "-v", "error", "-i", voice_sample,
            "-ar", "24000", "-ac", "1", "-c:a", "pcm_s16le", wav_path
        ], check=True)
        voice_sample = wav_path

    print(f"Synthesizing (clone): {text[:50]}...")
    wavs, sr = model.generate_voice_clone(
        text=text, language=language,
        ref_audio=voice_sample, ref_text="",
    )
    return _save_output(wavs, sr, output_dir)


def synthesize_preset(text: str, voice_name: str, output_dir: str,
                      model_id: str = "Qwen/Qwen3-TTS-12Hz-1.7B-CustomVoice",
                      language: str = "Chinese"):
    """Preset mode: use a built-in Qwen3-TTS voice."""
    model = _load_model(model_id)

    print(f"Synthesizing (preset: {voice_name}): {text[:50]}...")
    wavs, sr = model.generate_custom_voice(
        text=text, voice=voice_name, language=language,
    )
    return _save_output(wavs, sr, output_dir)
