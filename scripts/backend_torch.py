"""PyTorch backend for Windows/Linux — uses the official qwen-tts package."""
import os
import subprocess
import sys


def synthesize(text: str, voice_sample: str, output_dir: str, language: str = "Chinese"):
    """Synthesize speech using Qwen3-TTS PyTorch backend.

    Args:
        text: Text to synthesize
        voice_sample: Path to reference audio file
        output_dir: Directory for output wav
        language: "Chinese" or "English"
    """
    import torch
    import soundfile as sf
    from qwen_tts import Qwen3TTSModel

    # Detect GPU
    if torch.cuda.is_available():
        device = "cuda:0"
        dtype = torch.bfloat16
        print(f"Using NVIDIA GPU: {torch.cuda.get_device_name(0)}")
    else:
        device = "cpu"
        dtype = torch.float32
        print("No GPU detected, using CPU (will be slow)")

    # Load model
    model_name = "Qwen/Qwen3-TTS-12Hz-1.7B-Base"
    print(f"Loading {model_name}...")
    model = Qwen3TTSModel.from_pretrained(
        model_name,
        device_map=device,
        dtype=dtype,
    )

    # Convert voice sample to WAV if needed
    if not voice_sample.endswith(".wav"):
        wav_path = voice_sample.rsplit(".", 1)[0] + "_converted.wav"
        subprocess.run([
            "ffmpeg", "-y", "-v", "error", "-i", voice_sample,
            "-ar", "24000", "-ac", "1", "-c:a", "pcm_s16le", wav_path
        ], check=True)
        voice_sample = wav_path

    # Generate
    print(f"Synthesizing: {text[:50]}...")
    os.makedirs(output_dir, exist_ok=True)

    wavs, sr = model.generate_voice_clone(
        text=text,
        language=language,
        ref_audio=voice_sample,
        ref_text="",  # Empty = auto-detect from audio
    )

    # Save
    import glob
    existing = glob.glob(os.path.join(output_dir, "audio_*.wav"))
    idx = len(existing)
    out_path = os.path.join(output_dir, f"audio_{idx:03d}.wav")
    sf.write(out_path, wavs[0], sr)
    print(f"Done → {out_path}")
    return out_path
