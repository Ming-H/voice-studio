<div align="center">

# 🎙️ Voice Studio

**Clone your voice. Speak any text. Fully offline on your Mac.**

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Platform](https://img.shields.io/badge/Platform-Apple_Silicon_M1/M2/M3/M4-7c3aed.svg)]()
[![Mode](https://img.shields.io/badge/Mode-Fully_Offline-green.svg)]()
[![Cost](https://img.shields.io/badge/Cost-$0_forever-success.svg)]()
[![Model](https://img.shields.io/badge/Model-Qwen3--TTS_1.7B-orange.svg)]()

[English](README.md) | [中文文档](README_CN.md)

**No API keys. No cloud upload. Your voice never leaves your machine.**

</div>

---

## 📖 Overview

Voice Studio is a local voice cloning tool that runs entirely on your Mac. Record 20-40 seconds of your voice, and it can then synthesize **any text** in that voice — using Alibaba's open-source [Qwen3-TTS](https://github.com/QwenLM/Qwen3-TTS) model, optimized for Apple Silicon via [MLX](https://github.com/ml-explore/mlx).

Pair it with [HyperFrames](https://github.com/heygen-com/hyperframes) to produce **complete narrated videos** from a single sentence.

```
┌──────────────┐     ┌─────────────────┐     ┌──────────────────┐
│ 30s recording │ ──→ │ Voice Clone     │ ──→ │ Any text as      │
│ (your voice)  │     │ (Qwen3-TTS+MLX) │     │ speech (.wav)    │
└──────────────┘     └─────────────────┘     └────────┬─────────┘
                                                      │ optional
                                              ┌───────▼────────┐
                                              │ HyperFrames    │
                                              │ → Video (.mp4) │
                                              └────────────────┘
```

### Why Voice Studio?

| Feature | Voice Studio | Cloud TTS API | Other local tools |
|---------|:---:|:---:|:---:|
| Cost | **$0 forever** | Per-character fees | Free |
| Privacy | **Never leaves your Mac** | Uploaded to cloud | Local |
| Internet needed | **No** (after setup) | Always | Varies |
| Voice quality | Good | Best | Varies |
| API key needed | **No** | Yes | No |
| RAM usage | 5-6 GB | 0 (cloud) | Varies |

## 🚀 Quick Start

### Prerequisites

| Requirement | Details |
|-------------|---------|
| OS | macOS with Apple Silicon (**M1 / M2 / M3 / M4**) |
| Homebrew | [brew.sh](https://brew.sh) |
| Disk space | ~4GB (for model weights) |
| RAM | 8GB minimum (16GB recommended) |
| Internet | Only for initial setup |

> ⚠️ **Windows / Linux users**: This project currently **does not support** Windows or Linux. See [Windows & Linux Support](#-windows--linux-support) below for alternatives.

### Installation (one command)

```bash
# 1. Clone this repo
git clone https://github.com/Ming-H/voice-studio.git
cd voice-studio

# 2. Run setup (auto-installs everything + downloads model)
./setup.sh
```

`setup.sh` handles:
- ✅ Checks Apple Silicon platform
- ✅ Installs ffmpeg (via Homebrew)
- ✅ Installs uv (Python package manager)
- ✅ Creates Python 3.13 virtual environment
- ✅ Installs all dependencies (mlx-audio, etc.)
- ✅ Downloads Qwen3-TTS 1.7B model (~3.1GB, resumable with 20 retries)
- ✅ Runs a test synthesis (if voice sample exists)

### Record your voice

After setup, you'll be prompted to record a voice sample:

1. Open **Voice Memos** (or any recorder app)
2. Read any text naturally for **20-40 seconds**
3. Export/save as `voice/sample.m4a`

<details>
<summary>📋 Recommended reading script (click to expand)</summary>

> "Hello, welcome to my channel. Today I want to share something interesting with you. Over the past year, technology has changed how we work and live. In the next few minutes, I'll walk you through my thoughts and observations. I hope you find this helpful."

Or in Chinese:

> "大家好，欢迎来到我的频道。今天我想和你分享一些有趣的事情。在过去的一年里，科技改变了我们的工作和生活方式。在接下来的几分钟里，我会带你了解我的思考和观察。希望对你有帮助。"

</details>

<details>
<summary>🎯 Recording tips for best results</summary>

| ✅ Do | ❌ Don't |
|------|---------|
| Record 20-40 seconds | Less than 15 seconds |
| Find a quiet room | Background music, fans, street noise |
| Keep phone one fist away | Too close (pops) or too far (echo) |
| Speak at natural pace | Monotone or exaggerated acting |
| Use any neutral text | Technical jargon or unusual words |
| m4a or wav format | amr or other compressed formats |

</details>

### Generate speech

```bash
# Basic usage
./voice.sh "Hello, this is my cloned voice speaking."

# Chinese works too
./voice.sh "大家好，这是我的克隆声音在说话。"

# Output lands in:
# outputs/audio_000.wav
```

Play the result:
```bash
afplay outputs/audio_000.wav
```

## 📊 Performance

Tested on M1 MacBook Air (8GB RAM):

| Metric | Value |
|--------|-------|
| Synthesis speed | ~0.5× realtime (1 min audio takes ~2 min) |
| Peak RAM during synthesis | 5-6 GB |
| Model disk size | 3.1 GB (one-time download) |
| Cost per synthesis | $0 |
| Internet after setup | Not required |
| First-time setup | ~10-15 min (mostly model download) |

> ⚠️ **8GB RAM note**: Close browsers and other memory-heavy apps during synthesis. For scripts > 2 minutes, split into chunks (see [troubleshooting](docs/troubleshooting.md#out-of-memory-during-synthesis)).

## 🎬 Advanced: Text → Video Pipeline

Voice Studio handles the voice. To create complete narrated videos with animations:

```bash
# 1. Generate voiceover
./voice.sh "Your video script here..."

# 2. Install HyperFrames (one-time)
npx skills add heygen-com/hyperframes

# 3. Create a video project
mkdir my-video && cd my-video
npx hyperframes init film --skip-skills --skill=hyperframes
cp ../outputs/audio_000.wav film/assets/voiceover.wav

# 4. Build scenes, add captions, render
npx hyperframes render  # → MP4
```

See **[docs/video-pipeline.md](docs/video-pipeline.md)** for the full walkthrough with timing, captions, and scene synchronization.

## 📁 Project Structure

```
voice-studio/
├── README.md              # This file (English)
├── README_CN.md           # 中文文档
├── LICENSE                 # MIT License
├── setup.sh                # One-command setup
├── voice.sh                # Daily use: ./voice.sh "text"
│
├── scripts/
│   └── clone_voice.py      # Core synthesis script
│
├── engine/
│   ├── main.py             # Interactive CLI (from kapi2800)
│   ├── requirements.txt    # Python dependencies
│   └── models/             # Model weights (gitignored, 3.1GB)
│
├── voice/                  # Your voice sample (gitignored)
│   └── .gitkeep
│
├── outputs/                # Generated audio (gitignored)
│   └── .gitkeep
│
└── docs/
    ├── video-pipeline.md   # Text-to-video guide
    └── troubleshooting.md  # FAQ and fixes
```

## 🔧 How It Works

```
voice/sample.m4a (20-40s)
        │
        ▼ ffmpeg (convert to 24kHz mono WAV)
voice/_work.wav
        │
        ▼ Qwen3-TTS 1.7B Base (MLX 8-bit quantized)
        │   ├── ref_audio = your sample
        │   └── text = whatever you typed
        ▼
outputs/audio_NNN.wav (your cloned voice)
```

The model uses **zero-shot voice cloning**: it analyzes your voice characteristics from the sample (timbre, pace, intonation) and applies them to synthesize the target text. No fine-tuning required.

## 💻 Platform Support

| Platform | Backend | Status | Setup | Usage |
|----------|---------|--------|-------|-------|
| macOS (M1/M2/M3/M4) | MLX | ✅ **Recommended** | `./setup.sh` | `./voice.sh "text"` |
| Windows 10/11 | PyTorch | ✅ Supported (beta) | `setup.bat` | `voice.bat "text"` |
| Linux (NVIDIA GPU) | PyTorch | ✅ Supported (beta) | `./setup.sh --torch` | `./voice.sh "text"` |
| macOS (Intel) | — | ❌ Not supported | — | — |

### How cross-platform works

The project auto-detects your platform and picks the right inference engine:

```
                    ┌── Apple Silicon? ──→ backend_mlx.py  (MLX + mlx-audio)
                    │                       Model: 8-bit quantized, 3.1GB
Your OS ────────────┤
                    └── Windows/Linux? ──→ backend_torch.py (PyTorch + qwen-tts)
                                            Model: full precision, ~7GB
```

| | Mac (MLX) | Windows/Linux (PyTorch) |
|---|---|---|
| RAM usage | **5-6 GB** | 10-14 GB (GPU) / 8+ GB (CPU) |
| Speed | ~0.5× realtime | ~0.3× realtime (GPU) / ~0.05× (CPU) |
| Model size | 3.1 GB | ~7 GB |
| GPU required | No (Apple Silicon) | Recommended (NVIDIA) |
| Heat | Low (40-50°C) | High (80-90°C) |

### Windows Setup

```batch
# 1. Clone
git clone https://github.com/Ming-H/voice-studio.git
cd voice-studio

# 2. Run setup (installs Python deps + checks GPU)
setup.bat

# 3. Record your voice → voice\sample.wav

# 4. Speak!
voice.bat "Hello, this is my cloned voice."
```

**Windows prerequisites:**
- Python 3.12+ ([python.org](https://python.org) or `winget install Python.Python.3.12`)
- ffmpeg (`winget install Gyan.FFmpeg`)
- NVIDIA GPU with CUDA (recommended, not required — CPU works but ~10× slower)
- ~10GB free disk (for PyTorch model)

> ⚠️ Windows support is **beta** — code is implemented but not extensively tested on all hardware configurations. Please [report issues](https://github.com/Ming-H/voice-studio/issues) if you encounter problems.

## ❓ FAQ

<details>
<summary>Is my voice data safe?</summary>

Yes. Your voice sample and all generated audio stay in the `voice/` and `outputs/` directories on your Mac. Both are `.gitignore`d — they will never be uploaded to GitHub or any server. The synthesis runs entirely on your local GPU (Apple Silicon).

</details>

<details>
<summary>Can I use someone else's voice?</summary>

Technically yes (the model doesn't distinguish), but **please obtain their consent first**. Voice cloning without permission may violate laws in many jurisdictions. Use responsibly.

</details>

<details>
<summary>How is this different from ElevenLabs / Azure TTS?</summary>

| | Voice Studio | ElevenLabs |
|---|---|---|
| Cost | $0 forever | $5-22/month |
| Privacy | Local only | Cloud processing |
| Quality | Good | Excellent |
| Internet | Not needed | Required |
| Rate limit | None | Character quotas |

If you need the absolute best quality and don't mind cloud processing, use a commercial service. If you want free, private, and unlimited, use Voice Studio.

</details>

<details>
<summary>The cloned voice sounds robotic. How do I improve it?</summary>

1. **Record a better sample**: quieter room, natural tone, 30+ seconds
2. **Add punctuation to your text**: commas create pauses, improving naturalness
3. **Try the 1.7B model** (default) instead of 0.6B
4. See [troubleshooting](docs/troubleshooting.md#cloned-voice-sounds-robotic--unnatural) for more tips

</details>

## 🛠️ Troubleshooting

| Problem | Solution |
|---------|----------|
| Model download fails | Set `HTTPS_PROXY` or use HF mirror — [guide](docs/troubleshooting.md#model-download-fails--hangs) |
| Out of memory | Close apps, split long text into chunks — [guide](docs/troubleshooting.md#out-of-memory-during-synthesis) |
| Voice sounds robotic | Improve sample quality — [guide](docs/troubleshooting.md#cloned-voice-sounds-robotic--unnatural) |
| Python version error | Use Python 3.13+ — [guide](docs/troubleshooting.md#python-version-conflict) |
| Silent output | Check audio file — [guide](docs/troubleshooting.md#works-but-output-is-silent) |

## 🙏 Acknowledgments

This project builds on excellent open-source work:

- **[Qwen3-TTS](https://github.com/QwenLM/Qwen3-TTS)** — Alibaba's open-source text-to-speech model with zero-shot voice cloning
- **[kapi2800/qwen3-tts-apple-silicon](https://github.com/kapi2800/qwen3-tts-apple-silicon)** — MLX-optimized wrapper for Mac
- **[MLX](https://github.com/ml-explore/mlx)** — Apple's machine learning framework for Apple Silicon
- **[HyperFrames](https://github.com/heygen-com/hyperframes)** — HeyGen's open-source HTML-to-video renderer

## 📜 License

MIT — see [LICENSE](LICENSE)

---

<div align="center">

**Your voice is yours. Keep it that way.** 🔒

[Report a bug](https://github.com/Ming-H/voice-studio/issues) · [Request a feature](https://github.com/Ming-H/voice-studio/issues) · [中文文档](README_CN.md)

</div>
