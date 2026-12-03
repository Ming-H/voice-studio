<div align="center">

# 🎙️ Voice Studio

**Clone your voice. Speak any text. Fully offline.**

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![macOS](https://img.shields.io/badge/macOS-Apple_Silicon-7c3aed.svg)]()
[![Windows](https://img.shields.io/badge/Windows-10/11-0078D4.svg)]()
[![Mode](https://img.shields.io/badge/Mode-Fully_Offline-green.svg)]()
[![Cost](https://img.shields.io/badge/Cost-$0_forever-success.svg)]()

[English](README.md) | [中文文档](README_CN.md)

**No API keys. No cloud upload. Your voice never leaves your computer.**

</div>

---

## 📖 Overview

Voice Studio is a local voice cloning tool that runs **entirely on your computer**. Record 20-40 seconds of your voice, and it can then synthesize **any text** in that voice.

It uses Alibaba's open-source [Qwen3-TTS](https://github.com/QwenLM/Qwen3-TTS) model with automatic platform detection:

- **macOS (Apple Silicon)** → MLX framework, optimized for unified memory
- **Windows** → PyTorch with CUDA GPU acceleration (or CPU)

Pair it with [HyperFrames](https://github.com/heygen-com/hyperframes) to produce **complete narrated videos** from a single sentence.

<div align="center">

### 🎙️ → 🧠 → 🔊 → 🎬

**30s Recording** → **Voice Clone** → **Any Text as Speech** → **Video**

</div>

### Why Voice Studio?

| Feature | Voice Studio | Cloud TTS API |
|---------|:---:|:---:|
| Cost | **$0 forever** | Per-character fees |
| Privacy | **Never leaves your computer** | Uploaded to cloud |
| Internet needed | **No** (after setup) | Always |
| API key needed | **No** | Yes |
| Rate limit | **None** | Character quotas |

## 🚀 Quick Start

### macOS (Apple Silicon M1/M2/M3/M4)

```bash
git clone https://github.com/Ming-H/voice-studio.git
cd voice-studio
./setup.sh
# Record your voice → voice/sample.m4a
./voice.sh "Hello, this is my cloned voice."
```

### Windows 10/11

```batch
git clone https://github.com/Ming-H/voice-studio.git
cd voice-studio
setup.bat
:: Record your voice → voice\sample.wav
voice.bat "Hello, this is my cloned voice."
```

<details>
<summary>📋 System Requirements</summary>

| | macOS | Windows |
|---|---|---|
| OS | macOS + Apple Silicon (M1/M2/M3/M4) | Windows 10/11 |
| CPU | Apple M-series | Any modern CPU |
| GPU | Built into M-series chip | NVIDIA recommended (not required) |
| RAM | 8GB minimum | 16GB recommended |
| Disk | ~4GB | ~10GB |
| Python | 3.13 (auto-installed) | 3.12+ (auto-installed) |
| ffmpeg | Auto-installed | Auto-installed |

</details>

<details>
<summary>🎯 Recording tips for best results</summary>

| ✅ Do | ❌ Don't |
|------|---------|
| Record 20-40 seconds | Less than 15 seconds |
| Find a quiet room | Background music, fans, street noise |
| Keep mic one fist away | Too close (pops) or too far (echo) |
| Speak at natural pace | Monotone or exaggerated acting |
| m4a or wav format | amr or other compressed formats |

<details>
<summary>📋 Sample script to read (~30s)</summary>

> "Hello, welcome to my channel. Today I want to share something interesting with you. Over the past year, technology has changed how we work and live. In the next few minutes, I'll walk you through my thoughts and observations. I hope you find this helpful."

</details>
</details>

## 📊 Performance

| Platform | Speed | Peak RAM | Model Size |
|----------|-------|----------|------------|
| Mac M1 (MLX) | ~0.5× realtime | 5-6 GB | 3.1 GB |
| Windows + NVIDIA GPU | ~0.3× realtime | 10-14 GB | ~7 GB |
| Windows CPU only | ~0.05× realtime | 8+ GB | ~7 GB |

## 🎬 Going Further: Text → Video

Pair with [HyperFrames](https://github.com/heygen-com/hyperframes) to produce narrated videos:

```bash
# Generate voiceover
./voice.sh "Your video script here..."       # Mac
voice.bat "Your video script here..."        # Windows

# Then use HyperFrames for the video (requires Node.js)
npx skills add heygen-com/hyperframes
```

See **[docs/video-pipeline.md](docs/video-pipeline.md)** for the complete walkthrough.

## 💻 How It Works

The project auto-detects your platform and picks the right engine:

```
Your OS ──┬── Apple Silicon? ──→ backend_mlx.py  (MLX, 8-bit, 3.1GB)
          │
          └── Windows/Linux? ──→ backend_torch.py (PyTorch, full precision, ~7GB)
```

| | macOS (MLX) | Windows (PyTorch) |
|---|---|---|
| RAM | **5-6 GB** | 10-14 GB (GPU) |
| Speed | **~0.5× realtime** | ~0.3× realtime (GPU) |
| Model | 3.1 GB quantized | ~7 GB full precision |
| GPU needed | No | Recommended |

## 📁 Project Structure

```
voice-studio/
├── README.md                  # This file
├── README_CN.md               # 中文文档
├── LICENSE                     # MIT
│
├── setup.sh                    # macOS setup
├── setup.bat                   # Windows setup
├── voice.sh                    # macOS CLI
├── voice.bat                   # Windows CLI
│
├── scripts/
│   ├── clone_voice.py          # Cross-platform entry point
│   ├── backend_mlx.py          # Apple Silicon engine
│   └── backend_torch.py        # Windows/Linux engine
│
├── engine/
│   ├── requirements.txt        # macOS dependencies
│   └── models/                 # Model weights (gitignored)
│
├── requirements_windows.txt    # Windows dependencies
│
├── voice/                      # Your voice sample (gitignored)
└── outputs/                    # Generated audio (gitignored)
```

## ❓ FAQ

<details>
<summary>Is my voice data safe?</summary>

Yes. Your voice sample and all generated audio stay in `voice/` and `outputs/` on your computer. Both are `.gitignore`d — they will never be uploaded anywhere. Synthesis runs entirely on your local hardware.

</details>

<details>
<summary>Can I use someone else's voice?</summary>

Technically yes, but **please obtain their consent first**. Voice cloning without permission may violate laws in many jurisdictions.

</details>

<details>
<summary>How is this different from ElevenLabs?</summary>

| | Voice Studio | ElevenLabs |
|---|---|---|
| Cost | $0 forever | $5-22/month |
| Privacy | Local only | Cloud processing |
| Quality | Good | Excellent |
| Internet | Not needed | Required |

</details>

<details>
<summary>The cloned voice sounds robotic. How to improve?</summary>

1. Record a better sample (quieter room, natural tone, 30+ seconds)
2. Add punctuation to your text (commas = pauses)
3. See [troubleshooting](docs/troubleshooting.md) for more

</details>

## 🛠️ Troubleshooting

See **[docs/troubleshooting.md](docs/troubleshooting.md)** for:
- Model download failures
- Out of memory issues
- Robotic-sounding clones
- Python version conflicts

## 🙏 Acknowledgments

- **[Qwen3-TTS](https://github.com/QwenLM/Qwen3-TTS)** — Alibaba's open-source TTS model
- **[MLX](https://github.com/ml-explore/mlx)** — Apple's ML framework
- **[kapi2800/qwen3-tts-apple-silicon](https://github.com/kapi2800/qwen3-tts-apple-silicon)** — MLX wrapper
- **[HyperFrames](https://github.com/heygen-com/hyperframes)** — Open-source video renderer

## 📜 License

MIT — see [LICENSE](LICENSE)

---

<div align="center">

**Your voice is yours. Keep it that way.** 🔒

[Report a bug](https://github.com/Ming-H/voice-studio/issues) · [中文文档](README_CN.md)

</div>
