---
name: voice-studio
description: Clone your voice and generate speech locally, fully offline. Use when the user wants to create voiceovers, audio narration, text-to-speech with a cloned voice, or pair with HyperFrames to produce narrated videos. Triggers on "clone voice", "generate speech", "voiceover", "用我的声音说", "克隆声音", "配音", "语音合成", "make a video with my voice".
---

# Voice Studio · Local Voice Cloning

Clone the user's voice from a 30-second sample, then synthesize any text in that voice. Fully offline, no API keys, no cloud.

## Prerequisites

- macOS with Apple Silicon (M1/M2/M3/M4), or Windows with Python 3.12+
- ffmpeg installed
- Setup must have been run once: `./setup.sh` (Mac) or `setup.bat` (Windows)
- User's voice sample in `voice/` directory (20-40 second recording)

## How to use

### Generate speech in the user's cloned voice

```bash
# Mac
./voice.sh "The text you want the user's voice to speak"

# Windows
voice.bat "The text you want the user's voice to speak"
```

Output lands in `outputs/audio_NNN.wav`. Report the file path to the user.

### Check if voice sample exists

```bash
ls voice/*.m4a voice/*.wav voice/*.mp3 2>/dev/null
```

If no sample exists, tell the user:
> Please record 20-40 seconds of your voice in a quiet room and save it as `voice/sample.m4a`. Tips: natural pace, mic one fist away, no background music.

### Check if setup is complete

```bash
# Mac: check model exists
ls engine/models/Qwen3-TTS-12Hz-1.7B-Base-8bit/model.safetensors 2>/dev/null && echo "Ready" || echo "Run ./setup.sh"

# Windows: check venv exists
test -d .venv && echo "Ready" || echo "Run setup.bat"
```

### Long text (> 2 minutes)

Split into sentence-level chunks to avoid memory pressure on 8GB machines:

```bash
./voice.sh "First paragraph of the script..."
./voice.sh "Second paragraph of the script..."
# Then concatenate:
ffmpeg -i "concat:outputs/audio_000.wav|outputs/audio_001.wav" -acodec copy outputs/combined.wav
```

### Pair with HyperFrames for video

After generating voiceover, use silencedetect to find sentence boundaries for scene timing:

```bash
ffmpeg -i outputs/audio_000.wav -af silencedetect=noise=-35dB:d=0.4 -f null - 2>&1 | grep silence_start
```

Then reference [HyperFrames skill](https://github.com/heygen-com/hyperframes) for video composition.

## Important notes

- **Memory**: Synthesis peaks at 5-6 GB RAM on Mac. Warn user to close heavy apps.
- **Speed**: ~0.5× realtime (1 min audio takes ~2 min). Warn user for long scripts.
- **Privacy**: Voice samples and outputs never leave the local machine. Never upload to any service.
- **Language**: Auto-detects Chinese/English. Can force with `--language Chinese` or `--language English`.
- **Quality tips**: More punctuation in the text = more natural pauses in the speech.

## Output format

Always report to the user:
1. The output file path (e.g., `outputs/audio_000.wav`)
2. How to play it: `afplay outputs/audio_000.wav` (Mac) or open in any audio player
3. Estimated duration of the generated audio
