<div align="center">

# 🎙️ Voice Studio

**Clone your voice. Speak any text. Fully offline.**

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![macOS](https://img.shields.io/badge/macOS-Apple_Silicon-7c3aed.svg)]()
[![Windows](https://img.shields.io/badge/Windows-10/11-0078D4.svg)]()
[![Claude Code](https://img.shields.io/badge/Claude_Code-Skill-orange.svg)]()
[![Mode](https://img.shields.io/badge/Mode-Fully_Offline-green.svg)]()
[![Cost](https://img.shields.io/badge/Cost-$0_forever-success.svg)]()

[English](README.md) | [中文文档](README_CN.md)

**No API keys. No cloud upload. Your voice never leaves your computer.**

</div>

---

## 📖 What is Voice Studio?

Voice Studio is a local voice cloning tool that runs **entirely on your computer**. Record 20-40 seconds of your voice, and it can then synthesize **any text** in that voice — for voiceovers, narrations, podcasts, or videos.

It supports **three ways to use it**:

| Method | Best for | Setup |
|--------|----------|-------|
| 🖥️ **macOS CLI** | Mac users who want a simple terminal tool | `./setup.sh` |
| 🪟 **Windows CLI** | Windows users | `setup.bat` |
| 🤖 **Claude Code Skill** | AI-assisted workflows, video pipelines | `npx skills add Ming-H/voice-studio` |

<div align="center">

### 🎙️ → 🧠 → 🔊 → 🎬

**30s Recording** → **Voice Clone** → **Any Text as Speech** → **Video**

</div>

### Key features

- 🔒 **Fully offline** — no API keys, no cloud, your voice never leaves your machine
- 💰 **$0 forever** — unlimited synthesis, no character quotas
- 🌐 **Cross-platform** — macOS (MLX) and Windows (PyTorch) with auto-detection
- 🤖 **AI-ready** — works as a Claude Code Skill for agent-driven workflows
- 🎬 **Video pipeline** — pairs with [HyperFrames](https://github.com/heygen-com/hyperframes) for narrated videos
- 🗣️ **Multilingual** — auto-detects Chinese and English

---

## 🚀 Usage

### Method 1: macOS (Apple Silicon)

```bash
# Clone and setup (one time, ~10 min)
git clone https://github.com/Ming-H/voice-studio.git
cd voice-studio
./setup.sh

# Record your voice → save as voice/sample.m4a
# (setup.sh will guide you)

# Generate speech
./voice.sh "Hello, this is my cloned voice speaking."
# → outputs/audio_000.wav
```

### Method 2: Windows 10/11

```batch
:: Clone and setup (one time, ~10 min)
git clone https://github.com/Ming-H/voice-studio.git
cd voice-studio
setup.bat

:: Record your voice → save as voice\sample.wav

:: Generate speech
voice.bat "Hello, this is my cloned voice speaking."
:: → outputs\audio_000.wav
```

### Method 3: Claude Code / AI Agent

Install as a skill, then just **ask in natural language**:

```bash
# Install (one time)
npx skills add Ming-H/voice-studio
```

Then in Claude Code, Cursor, or any skills-compatible agent:

> *"Use my voice to say: Welcome to my channel"*
> *"Clone my voice and generate a 2-minute narration for this script"*
> *"Create a video with my voice explaining X"*

The agent will automatically:
1. Detect your voice sample
2. Generate the speech
3. Optionally pair with HyperFrames to produce a video

<details>
<summary>📋 How the skill works</summary>

The `SKILL.md` file tells the AI agent:
- When to trigger (voice cloning, speech generation, voiceover requests)
- How to check if setup is complete
- How to run the CLI tools (`voice.sh` / `voice.bat`)
- How to handle long texts (split into chunks)
- How to pair with HyperFrames for video output

The agent uses the same CLI tools as a human would — just orchestrated through conversation.

</details>

<details>
<summary>🖥️ System Requirements</summary>

| | macOS | Windows |
|---|---|---|
| OS | macOS + Apple Silicon (M1/M2/M3/M4) | Windows 10/11 |
| CPU | Apple M-series | Any modern CPU |
| GPU | Built into M-series chip | NVIDIA recommended |
| RAM | 8GB minimum | 16GB recommended |
| Disk | ~4GB | ~10GB |
| Python | 3.13 (auto-installed) | 3.12+ (auto-installed) |
| ffmpeg | Auto-installed | Auto-installed |
| Node.js | Not required (only for skill mode) | Not required (only for skill mode) |

</details>

<details>
<summary>🎯 Recording tips</summary>

| ✅ Do | ❌ Don't |
|------|---------|
| Record 20-40 seconds | Less than 15 seconds |
| Quiet room | Background music, fans |
| Mic one fist away | Too close or too far |
| Natural pace | Monotone or exaggerated |
| m4a or wav format | amr or compressed |

</details>

---

## 📊 Performance

| Platform | Speed | Peak RAM | Model Size |
|----------|-------|----------|------------|
| Mac M1 (MLX) | ~0.5× realtime | 5-6 GB | 3.1 GB |
| Windows + NVIDIA GPU | ~0.3× realtime | 10-14 GB | ~7 GB |
| Windows CPU only | ~0.05× realtime | 8+ GB | ~7 GB |

## 🎬 Going Further: Text → Video

Pair with [HyperFrames](https://github.com/heygen-com/hyperframes):

```bash
# 1. Generate voiceover
./voice.sh "Your video script..."

# 2. Install HyperFrames (if using Claude Code)
npx skills add heygen-com/hyperframes

# 3. Ask Claude: "Create a video with this voiceover"
#    Or manually: see docs/video-pipeline.md
```

## 💻 How It Works

```
Your OS ──┬── Apple Silicon? ──→ MLX backend (8-bit, 3.1GB, 5-6GB RAM)
          │
          └── Windows? ───────→ PyTorch backend (full precision, ~7GB)
```

## 📁 Project Structure

```
voice-studio/
├── SKILL.md               # Claude Code skill definition
├── README.md               # This file
├── README_CN.md            # 中文文档
├── LICENSE                  # MIT
│
├── setup.sh                 # macOS setup
├── setup.bat                # Windows setup
├── voice.sh                 # macOS CLI
├── voice.bat                # Windows CLI
│
├── scripts/
│   ├── clone_voice.py       # Cross-platform entry point
│   ├── backend_mlx.py       # Apple Silicon engine
│   └── backend_torch.py     # Windows/Linux engine
│
├── engine/                  # macOS engine (MLX)
├── requirements_windows.txt # Windows dependencies
├── voice/                   # Your voice sample (gitignored)
├── outputs/                 # Generated audio (gitignored)
└── docs/                    # Advanced guides
```

## ❓ FAQ

<details>
<summary>Is my voice data safe?</summary>

Yes. Everything stays on your computer. `voice/` and `outputs/` are `.gitignore`d — never uploaded anywhere.

</details>

<details>
<summary>Can I use someone else's voice?</summary>

Please obtain their consent first. Unauthorized voice cloning may violate laws.

</details>

<details>
<summary>How is this different from ElevenLabs?</summary>

| | Voice Studio | ElevenLabs |
|---|---|---|
| Cost | $0 forever | $5-22/month |
| Privacy | Local only | Cloud |
| Quality | Good | Excellent |
| Internet | Not needed | Required |

</details>

## 🙏 Acknowledgments

- [Qwen3-TTS](https://github.com/QwenLM/Qwen3-TTS) — Alibaba's open-source TTS model
- [MLX](https://github.com/ml-explore/mlx) — Apple's ML framework
- [HyperFrames](https://github.com/heygen-com/hyperframes) — Open-source video renderer

## 📜 License

MIT — see [LICENSE](LICENSE)

---

<div align="center">

**Your voice is yours. Keep it that way.** 🔒

[Report a bug](https://github.com/Ming-H/voice-studio/issues) · [中文文档](README_CN.md)

</div>
