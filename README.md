<div align="center">

# Voice Studio

### Clone your voice in 30 seconds — fully offline, $0 forever, no API.

🎙️ 30 秒录音，让任何文字变成你自己的声音 · 完全离线 · 零成本 · 无 API

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![macOS](https://img.shields.io/badge/macOS-Apple_Silicon_M1/M2/M3/M4-7c3aed.svg)]())
[![Windows](https://img.shields.io/badge/Windows-10/11-0078D4.svg)]())
[![Claude Code](https://img.shields.io/badge/Claude_Code-Skill_Ready-orange.svg)]())
[![Engine](https://img.shields.io/badge/Engine-Qwen3--TTS_1.7B-ff6b35.svg)]())
[![Mode](https://img.shields.io/badge/Inference-Fully_Local-green.svg)]())

[English](README.md) | [中文文档](README_CN.md)

**9 preset voices** · **10 languages** · **1.7B model** · runs on an **8GB Mac** · **$0/month** (cloud TTS charges $5–22)

**No API keys. No cloud processing. No data transmission.**

</div>

---

## Demo — a narrated video, produced end-to-end on an 8GB M1 Mac

![](docs/demo/poem-explainer.mp4)

A 90-second explainer of *Mooring by Maple Bridge at Night* (张继《枫桥夜泊》), generated with zero manual editing:

- 🎙️ **Narration** — voice cloned from a 35-second sample, synthesized fully offline
- ✂️ **Scene timing** — sentence boundaries auto-detected from the generated audio (`ffmpeg silencedetect`), no hand-timed cuts
- 🖼️ **Visuals & render** — AI-generated ink paintings + typography, assembled and rendered via [HyperFrames](docs/video-pipeline.md)

Full workflow: [docs/video-pipeline.md](docs/video-pipeline.md)

## Why not a cloud TTS?

| | Cloud TTS (ElevenLabs…) | Voice Studio |
|---|:---:|:---:|
| Cost | $5–22/month | **$0, unlimited** |
| Voice cloning | Paid tier only | **Included** |
| Your voice data | Uploaded to the cloud | **Never leaves your machine** |
| API key / quota | Required | **None — works offline** |

A cross-platform voice cloning system that performs zero-shot text-to-speech synthesis entirely on local hardware. Built on Alibaba's Qwen3-TTS model with dual inference backends — MLX for Apple Silicon, PyTorch for NVIDIA GPU and CPU.

## Overview

Voice Studio provides two speech synthesis modes:

1. **Voice Cloning (zero-shot)** — Record 20-40 seconds of your own voice; the system extracts speaker embeddings and synthesizes any text in your voice
2. **Preset Voices** — Use built-in voices from Qwen3-TTS (9 voices across different genders, ages, and styles) — no recording required

The entire pipeline executes on your local machine. No biometric data or generated audio is transmitted externally.

### Model Selection

Voice Studio supports multiple Qwen3-TTS models depending on your hardware and quality requirements:

| Model | Parameters | Disk Size | Memory (MLX) | Quality | Use Case |
|-------|-----------|-----------|-------------|---------|----------|
| **1.7B Base** *(default)* | 1.7B | 3.1 GB | 5-6 GB | High | Best quality/resource balance. **Downloaded by setup.sh** |
| 0.6B Base | 0.6B | 1.2 GB | 3-4 GB | Good | Low-memory machines (8GB Mac) |
| 1.7B CustomVoice | 1.7B | 3.1 GB | 5-6 GB | High | 9 preset voices. **Requires `INCLUDE_PRESET=1 ./setup.sh`** |
| 1.7B VoiceDesign | 1.7B | 3.1 GB | 5-6 GB | High | Design voices from text descriptions |

Configure via environment variable or CLI flag:

```bash
# Use default (1.7B Base)
./voice.sh "Hello"

# Use lighter model (0.6B)
VOICE_MODEL=0.6b ./voice.sh "Hello"

# Use preset voices instead of cloning
VOICE_MODE=preset ./voice.sh "Hello" --voice serena
```

<details>
<summary>Available preset voices</summary>

Qwen3-TTS CustomVoice model includes 9 pre-trained voices:

| Voice | Gender | Style |
|-------|--------|-------|
| serena | Female | Friendly, warm |
| vivian | Female | Cheerful, energetic |
| ono_anna | Female | Gentle, soothing |
| sohee | Female | Elegant, refined |
| ryan | Female | Versatile |
| eric | Male | Calm, professional |
| dylan | Male | Deep, resonant |
| aiden | Male | Casual, conversational |
| uncle_fu | Male | Authoritative |

> Requires the CustomVoice model: `INCLUDE_PRESET=1 ./setup.sh` (adds 3.1GB download)
>
> **All 9 voices support all 10 languages** (Chinese, English, Japanese, Korean, German, French, Russian, Portuguese, Spanish, Italian). Voice is a speaker embedding layered over the language phonemizer — any voice can speak any language.

</details>

### Technical Architecture

The system employs a dual-backend architecture with automatic platform detection:

| Backend | Platform | Framework | Model Format | Memory Footprint |
|---------|----------|-----------|--------------|-----------------|
| MLX | macOS (Apple Silicon) | [MLX](https://github.com/ml-explore/mlx) | 8-bit quantized | 5-6 GB (1.7B) |
| PyTorch | Windows / Linux | [PyTorch](https://pytorch.org) | BFloat16 | 10-14 GB (1.7B) |

On Apple Silicon, MLX's unified memory architecture enables efficient 8-bit inference within 8GB RAM. On Windows, PyTorch with CUDA acceleration provides wider hardware compatibility.

### Zero-Shot Voice Cloning

Unlike fine-tuning approaches that require extensive training data and compute, Voice Studio uses **zero-shot cloning**: the model extracts speaker embeddings (timbre, pitch range, speaking rate) directly from your reference audio and applies them to synthesize the target text. No model training is required — a single 30-second sample is sufficient.

### Use Cases

- **Content creators** — Generate voiceovers with your own voice or preset voices
- **Developers** — Integrate voice synthesis into automated pipelines via CLI or AI agents
- **Accessibility** — Create personalized synthetic voices for text-to-speech applications
- **Localization** — Produce multilingual narration (10 languages supported)
- **Rapid prototyping** — Use preset voices for immediate results; switch to cloned voice later

---

## Installation

Voice Studio offers four installation paths depending on your platform and workflow.

### macOS (Apple Silicon)

**Prerequisites:** macOS 12+ with Apple Silicon (M1/M2/M3/M4), ~4GB disk space (Homebrew only needed if `ffmpeg` is not already installed)

```bash
git clone https://github.com/Ming-H/voice-studio.git
cd voice-studio
./setup.sh
```

The setup script automatically:
1. Checks for `ffmpeg` — reuses it if present, only installs via Homebrew when missing; `uv` (Python package manager) is installed standalone
2. Creates a Python 3.13 virtual environment with MLX dependencies
3. Downloads the Qwen3-TTS model (3.1GB, resumable with 20 retries)
4. Runs a verification test if a voice sample is present

Model download slow or timing out? Use a mirror:

```bash
HF_BASE=https://hf-mirror.com ./setup.sh
```

### Linux (x86_64 / aarch64)

Also covers Intel Macs. The script routes to the PyTorch backend (qwen-tts) automatically.

**Prerequisites:** a mainstream distro, ~10GB disk space, NVIDIA GPU recommended (optional — CPU works but slower)

```bash
git clone https://github.com/Ming-H/voice-studio.git
cd voice-studio
./setup.sh
```

The setup script automatically:
1. Checks for `ffmpeg` — if missing, prints the install command for your distro (apt/dnf/pacman/zypper, asks before running)
2. Creates a Python 3.12 virtual environment with PyTorch + qwen-tts dependencies
3. The model (~7GB) downloads automatically on first synthesis

Model download slow on first run? Use a mirror:

```bash
export HF_ENDPOINT=https://hf-mirror.com
```

### Windows 10/11

**Prerequisites:** Python 3.12+, ~10GB disk space, NVIDIA GPU recommended (not required)

```batch
git clone https://github.com/Ming-H/voice-studio.git
cd voice-studio
setup.bat
```

The setup script automatically:
1. Checks for Python 3.12+ and ffmpeg
2. Detects NVIDIA GPU availability (CUDA)
3. Creates a virtual environment with PyTorch and qwen-tts dependencies
4. Models download automatically on first synthesis (~7GB)

### Claude Code / AI Agent

**Prerequisites:** [Claude Code](https://claude.com/claude-code) or any skills-compatible agent, Node.js 18+

```bash
npx skills add Ming-H/voice-studio
```

Once installed as a skill, you can invoke voice synthesis through natural language:

> *"Use my voice to say: Welcome to my channel"*
> *"Generate a 2-minute narration for this script in my voice"*
> *"Create a narrated video with my voice explaining machine learning"*

The agent reads `SKILL.md`, detects your voice sample, executes the appropriate CLI tool, and returns the audio file path — all through conversation.

<details>
<summary>System Requirements</summary>

| Requirement | macOS (Apple Silicon) | macOS (Intel) / Linux | Windows |
|-------------|----------------------|----------------------|---------|
| OS | macOS 12+ (Monterey or later) | Mainstream distros (Ubuntu/Debian/Fedora/Arch…) | Windows 10/11 (64-bit) |
| Backend | MLX (mlx-audio) | PyTorch (qwen-tts) | PyTorch (qwen-tts) |
| CPU | Apple M1/M2/M3/M4 | Intel i5 / AMD Ryzen 5 or better | Intel i5 / AMD Ryzen 5 or better |
| GPU | Integrated (Apple Silicon) | NVIDIA CUDA 11.8+ (recommended, CPU works) | NVIDIA CUDA 11.8+ (recommended, CPU works) |
| RAM | 8GB minimum, 16GB recommended | 16GB recommended | 16GB recommended |
| Storage | 4GB (model + dependencies) | 10GB (model + PyTorch) | 10GB (model + PyTorch) |
| Python | 3.13 (auto-installed via uv) | 3.12 (auto-installed via uv) | 3.12+ (pre-installed or winget) |
| ffmpeg | Reused if present, else via Homebrew | Reused if present, else distro package manager | Reused if present, else via winget |
| Network | Required only for setup | Setup + first synthesis | Setup + first synthesis |

</details>

---

## Usage

### Recording Your Voice Sample

The quality of your voice clone depends primarily on the reference recording. Follow these guidelines:

| Guideline | Rationale |
|-----------|-----------|
| Record 20-40 seconds | Insufficient data degrades cloning fidelity |
| Use a quiet environment | Background noise contaminates speaker embeddings |
| Maintain natural pace and intonation | The model reproduces your speaking style |
| Position microphone one fist distance | Prevents plosives and proximity effect |
| Use WAV or M4A format | Lossy compression (AMR, OGG) reduces quality |

### Generating Speech

**macOS:**
```bash
./voice.sh "Any text you want your voice to speak."
# Output: outputs/audio_000.wav
```

**Windows:**
```batch
voice.bat "Any text you want your voice to speak."
:: Output: outputs\audio_000.wav
```

**Via AI Agent (Claude Code):**
> *"Use my voice to say: [your text]"*

### Long-Form Content

For scripts exceeding 2 minutes, split synthesis into sentence-level chunks to manage memory usage:

```bash
./voice.sh "First paragraph of your script..."
./voice.sh "Second paragraph of your script..."

# Concatenate segments
ffmpeg -i "concat:outputs/audio_000.wav|outputs/audio_001.wav" -acodec copy outputs/full_narration.wav
```

### Video Production Pipeline

Voice Studio integrates with [HyperFrames](https://github.com/heygen-com/hyperframes) (HeyGen's open-source video renderer) to produce narrated videos:

```bash
# Step 1: Generate voiceover
./voice.sh "Your complete video script..."

# Step 2: Detect sentence boundaries for scene timing
ffmpeg -i outputs/audio_000.wav -af silencedetect=noise=-35dB:d=0.4 -f null - 2>&1 | grep silence_start

# Step 3: Compose video with HyperFrames
# (See docs/video-pipeline.md for the complete workflow)
```

Detailed walkthrough: **[docs/video-pipeline.md](docs/video-pipeline.md)**

---

## Performance

Benchmarks measured on reference hardware:

| Configuration | Synthesis Speed | Peak Memory | Model Size | Setup Time |
|---------------|----------------|-------------|------------|------------|
| Mac M1 (MLX, 8-bit) | 0.5× realtime | 5-6 GB | 3.1 GB | ~10 min |
| Windows + RTX 4090 (CUDA) | 0.3× realtime | 10-14 GB | ~7 GB | ~15 min |
| Windows CPU only | 0.05× realtime | 8 GB | ~7 GB | ~15 min |

> **Note:** 0.5× realtime means synthesizing 1 minute of speech takes approximately 2 minutes.

### Comparison with Cloud Services

| Metric | Voice Studio | ElevenLabs | Azure TTS |
|--------|:---:|:---:|:---:|
| Cost | **$0 (unlimited)** | $5-22/month | Pay-per-character |
| Privacy | **Local only** | Cloud processing | Cloud processing |
| Internet required | **No** | Always | Always |
| API key needed | **No** | Yes | Yes |
| Rate limits | **None** | Character quotas | Transaction limits |
| Voice quality | Good | Excellent | Very good |
| Custom voice cloning | **Included** | Paid tier only | Limited |

---

## Project Structure

```
voice-studio/
├── SKILL.md                   # Claude Code skill definition
├── README.md                  # English documentation
├── README_CN.md               # Chinese documentation
├── LICENSE                    # MIT license
│
├── setup.sh                   # macOS installation script
├── setup.bat                  # Windows installation script
├── voice.sh                   # macOS CLI entry point
├── voice.bat                  # Windows CLI entry point
│
├── scripts/
│   ├── clone_voice.py         # Cross-platform synthesis orchestrator
│   ├── backend_mlx.py         # Apple Silicon inference backend
│   └── backend_torch.py       # Windows/Linux inference backend
│
├── engine/
│   ├── requirements.txt       # macOS Python dependencies
│   ├── main.py               # Interactive CLI manager
│   └── models/               # Model weights (gitignored, 3.1GB)
│
├── requirements_torch.txt    # Windows/Linux PyTorch dependencies
│
├── voice/                     # User voice samples (gitignored)
├── outputs/                   # Generated audio files (gitignored)
│
└── docs/
    ├── video-pipeline.md      # Text-to-video integration guide
    └── troubleshooting.md     # Common issues and solutions
```

---

## FAQ

<details>
<summary><b>How is my voice data protected?</b></summary>

Your voice sample and all generated audio reside exclusively in the `voice/` and `outputs/` directories on your local machine. Both directories are excluded from version control via `.gitignore`. The inference process runs entirely on your local GPU/CPU — no audio data, text content, or model outputs are transmitted to any external service at any point during setup or synthesis.

</details>

<details>
<summary><b>Can I clone someone else's voice?</b></summary>

Technically possible, but **you must obtain explicit consent** from the voice owner before doing so. Unauthorized voice cloning may constitute a violation of personality rights, intellectual property law, or anti-impersonation statutes depending on your jurisdiction. Voice Studio is designed for cloning your own voice or voices you have legitimate authority to use.

</details>

<details>
<summary><b>What determines the quality of the cloned voice?</b></summary>

Three primary factors:
1. **Reference recording quality** — Signal-to-noise ratio, microphone quality, and recording environment have the largest impact
2. **Sample duration** — 30+ seconds provides sufficient data for stable speaker embedding; shorter samples increase artifacts
3. **Text formatting** — Punctuation directly controls prosody; commas and periods create natural pauses, improving perceived naturalness

</details>

<details>
<summary><b>Which languages are supported?</b></summary>

The underlying Qwen3-TTS model supports 10 languages: Chinese, English, Japanese, Korean, German, French, Russian, Portuguese, Spanish, and Italian. The system auto-detects the input language based on Unicode character distribution and selects the appropriate phonemizer.

</details>

<details>
<summary><b>Why does macOS need less memory than Windows?</b></summary>

macOS uses Apple's MLX framework with 8-bit quantized model weights (3.1GB vs 7GB full precision). MLX leverages Apple Silicon's unified memory architecture, where the CPU and GPU share the same memory pool — eliminating the overhead of data transfer between separate CPU RAM and GPU VRAM. On Windows, PyTorch loads the full-precision model into discrete GPU VRAM (or system RAM for CPU inference), requiring significantly more memory.

</details>

---

## Troubleshooting

Common issues and solutions are documented in **[docs/troubleshooting.md](docs/troubleshooting.md)**:

| Issue | Section |
|-------|---------|
| Model download fails or hangs | [Download troubleshooting](docs/troubleshooting.md#model-download-fails--hangs) |
| Out of memory during synthesis | [Memory management](docs/troubleshooting.md#out-of-memory-during-synthesis) |
| Cloned voice sounds unnatural | [Quality improvement](docs/troubleshooting.md#cloned-voice-sounds-robotic--unnatural) |
| Python version conflicts | [Environment setup](docs/troubleshooting.md#python-version-conflict) |
| Silent or empty output files | [Output verification](docs/troubleshooting.md#works-but-output-is-silent) |

---

## Acknowledgments

This project builds on the following open-source work:

- **[Qwen3-TTS](https://github.com/QwenLM/Qwen3-TTS)** — Alibaba's open-source speech synthesis model with zero-shot voice cloning ([paper](https://arxiv.org/abs/2601.15621))
- **[MLX](https://github.com/ml-explore/mlx)** — Apple's array framework for machine learning on Apple Silicon
- **[kapi2800/qwen3-tts-apple-silicon](https://github.com/kapi2800/qwen3-tts-apple-silicon)** — Community MLX wrapper for Qwen3-TTS
- **[HyperFrames](https://github.com/heygen-com/hyperframes)** — HeyGen's open-source HTML-to-video renderer

## License

MIT License — see [LICENSE](LICENSE) for details.

---

<div align="center">

**Your voice is your biometric data. Treat it like a password.**

If Voice Studio saves you a TTS subscription, drop a ⭐ — it helps others find it.

[Report an issue](https://github.com/Ming-H/voice-studio/issues) · [Request a feature](https://github.com/Ming-H/voice-studio/issues) · [中文文档](README_CN.md)

</div>
