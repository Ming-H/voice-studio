---
name: voice-studio
description: Generate speech locally with voice cloning or preset voices, fully offline. Use when the user wants to create voiceovers, audio narration, text-to-speech with a cloned voice or built-in AI voices, or pair with HyperFrames to produce narrated videos. Triggers on "clone voice", "generate speech", "voiceover", "text to speech", "用我的声音说", "克隆声音", "配音", "语音合成", "preset voice", "AI voice", "make a video with my voice".
---

# Voice Studio · Local Speech Synthesis

Two modes:
1. **Clone mode** — clone the user's voice from a 30-second sample
2. **Preset mode** — use built-in Qwen3-TTS voices (no recording needed)

Fully offline, no API keys, no cloud.

## Prerequisites

- macOS with Apple Silicon (M1/M2/M3/M4), Linux x86_64/aarch64, Intel Mac, or Windows with Python 3.12+
- ffmpeg installed
- Setup must have been run once: `./setup.sh` (macOS/Linux) or `setup.bat` (Windows)
- Clone mode: user's voice sample in `voice/` directory (20-40 second recording)
- Preset mode: no voice sample required

## How to use

### Clone mode (user's voice)

```bash
./voice.sh "The text you want the user's voice to speak"
```

### Preset mode (built-in AI voices)

```bash
./voice.sh "Text to speak" --mode preset --voice serena
```

Available preset voices: serena (friendly F), vivian (cheerful F), ono_anna (gentle F), ryan (versatile F), eric (calm M), dylan (deep M), aiden (casual M), uncle_fu (authoritative M), sohee (elegant F).

### Model selection

```bash
# Default: 1.7B Base (best quality)
./voice.sh "text"

# Lighter: 0.6B (less RAM)
./voice.sh "text" --model 0.6b

# For preset voices: use custom model
./voice.sh "text" --mode preset --voice serena --model custom
```

Or via environment variable: `VOICE_MODEL=0.6b`

### Check if voice sample exists

```bash
ls voice/*.m4a voice/*.wav voice/*.mp3 2>/dev/null
```

If no sample:
- Clone mode: tell user to record 20-40s → `voice/sample.m4a`
- Preset mode: no sample needed, use `--mode preset --voice serena`

### Check if setup is complete

```bash
ls engine/models/*/model.safetensors 2>/dev/null && echo "Ready" || echo "Run ./setup.sh"
```

### Long text (> 2 minutes)

Split into chunks:

```bash
./voice.sh "First paragraph..."
./voice.sh "Second paragraph..."
ffmpeg -i "concat:outputs/audio_000.wav|outputs/audio_001.wav" -acodec copy outputs/combined.wav
```

### Pair with HyperFrames for video

```bash
ffmpeg -i outputs/audio_000.wav -af silencedetect=noise=-35dB:d=0.4 -f null - 2>&1 | grep silence_start
```

Then reference HyperFrames skill for video composition.

## Decision guide

| User says | Use |
|-----------|-----|
| "用我的声音说XXX" / "clone my voice" | Clone mode (default) |
| "generate a voiceover" / "配音" | Clone mode if sample exists, else preset |
| "use a female voice" / "用女声" | Preset: `--voice serena` or `--voice ono_anna` |
| "use a male voice" / "用男声" | Preset: `--voice eric` or `--voice dylan` |
| "make a video with narration" | Voice + HyperFrames pipeline |

## Important notes

- **Memory**: 1.7B peaks at 5-6 GB (Mac MLX) / 10-14 GB (Windows PyTorch). Use `--model 0.6b` for low-memory.
- **Speed**: ~0.5× realtime (1 min audio takes ~2 min). Warn for long scripts.
- **Privacy**: Voice samples and outputs never leave the local machine.
- **Language**: Auto-detects Chinese, German and English. Force any of the 10 languages with `--language German` (or env `VOICE_LANGUAGE=German`).
- **Transcript**: Put the exact words of the voice sample in a `.txt` file next to it (e.g. `voice/sample.txt`) for a more faithful clone.
- **Quality**: More punctuation = more natural pauses.
