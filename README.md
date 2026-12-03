<div align="center">

# 🎙️ Voice Studio

**Clone your voice. Speak any text. Fully offline on your Mac.**

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Platform](https://img.shields.io/badge/Platform-Apple_Silicon-7c3aed.svg)]()
[![Offline](https://img.shields.io/badge/Mode-Fully_Offline-green.svg)]()
[![Cost](https://img.shields.io/badge/Cost-¥0-success.svg)]()

No API keys. No cloud upload. Your voice never leaves your machine.

</div>

---

## What is this?

Voice Studio lets you **clone your own voice** from a 30-second recording, then synthesize any text in that voice — all running locally on your Mac using [Qwen3-TTS](https://github.com/QwenLM/Qwen3-TTS) (Alibaba's open-source speech model, optimized for Apple Silicon via [MLX](https://github.com/ml-explore/mlx)).

Pair it with [HyperFrames](https://github.com/heygen-com/hyperframes) to produce **complete narrated videos** from a single sentence.

```
30s recording → cloned voice → any text as audio → (optional) animated video
```

## Quick Start

```bash
# 1. Clone
git clone https://github.com/Ming-H/voice-studio.git
cd voice-studio

# 2. One-command setup (installs deps + downloads 3.1GB model)
./setup.sh

# 3. Record 20-40s of your voice → save as voice/sample.m4a
#    (setup.sh will guide you)

# 4. Speak!
./voice.sh "Hello, this is my cloned voice speaking."
# → outputs/audio_000.wav
```

## Recording your voice sample

The quality of your clone depends on the quality of your sample:

| Do | Don't |
|----|-------|
| Record 20-40 seconds | Less than 15 seconds |
| Quiet room, no echo | Background music, fans, street noise |
| Phone one fist from mouth | Too close (pops) or too far (echo) |
| Natural pace and tone | Monotone reading or exaggerated acting |
| Any neutral text | Technical jargon or unusual words |

**Sample script to read** (~30 seconds):

> "Hello, welcome to my channel. Today I want to share something interesting with you. Over the past year, technology has changed how we work and live. In the next few minutes, I'll walk you through my thoughts and observations. I hope you find this helpful."

## Performance

Tested on M1 MacBook Air 8GB:

| Metric | Value |
|--------|-------|
| Synthesis speed | ~0.5× realtime |
| Peak RAM | 5-6 GB |
| Model size | 3.1 GB (one-time download) |
| Cost per synthesis | ¥0 / $0 |
| Internet required | No (after setup) |

## Going further: Text → Video

Voice Studio handles the voice. To create narrated videos:

1. Generate voiceover: `./voice.sh "your script"`
2. Install [HyperFrames](https://github.com/heygen-com/hyperframes): `npx skills add heygen-com/hyperframes`
3. Build animated scenes synced to your voice
4. Render to MP4

See **[docs/video-pipeline.md](docs/video-pipeline.md)** for the complete walkthrough.

## Project structure

```
voice-studio/
├── setup.sh          # One-command setup
├── voice.sh          # Daily use: ./voice.sh "text"
├── scripts/
│   └── clone_voice.py  # Core synthesis
├── engine/
│   ├── main.py         # Interactive CLI (from kapi2800)
│   └── requirements.txt
├── voice/             # Your voice sample (gitignored)
└── outputs/           # Generated audio (gitignored)
```

## Troubleshooting

See **[docs/troubleshooting.md](docs/troubleshooting.md)** for common issues:
- Model download failures (proxy/mirror)
- Out of memory on 8GB machines
- Robotic-sounding clones (sample quality)
- Python version conflicts

## Acknowledgments

- [Qwen3-TTS](https://github.com/QwenLM/Qwen3-TTS) — Alibaba's open-source TTS model
- [kapi2800/qwen3-tts-apple-silicon](https://github.com/kapi2800/qwen3-tts-apple-silicon) — MLX wrapper for Mac
- [MLX](https://github.com/ml-explore/mlx) — Apple's ML framework for Apple Silicon
- [HyperFrames](https://github.com/heygen-com/hyperframes) — HeyGen's open-source video renderer

## License

MIT — see [LICENSE](LICENSE)

---

<div align="center">
<i>Your voice is yours. Keep it that way.</i>
</div>
