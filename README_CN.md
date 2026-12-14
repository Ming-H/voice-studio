<div align="center">

# Voice Studio

### 30 秒克隆你的声音 —— 完全离线、零成本、无 API。

🎙️ Record 30 seconds → speak any text in your own voice · fully offline · $0 · no API

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![macOS](https://img.shields.io/badge/macOS-Apple_Silicon_M1/M2/M3/M4-7c3aed.svg)]()
[![Windows](https://img.shields.io/badge/Windows-10/11-0078D4.svg)]()
[![Claude Code](https://img.shields.io/badge/Claude_Code-Skill_Ready-orange.svg)]()
[![Engine](https://img.shields.io/badge/引擎-Qwen3--TTS_1.7B-ff6b35.svg)]()
[![推理](https://img.shields.io/badge/推理-完全本地-green.svg)]()

[English](README.md) | [中文文档](README_CN.md)

**9 种预置音色** · **10 种语言** · **1.7B 模型** · **8GB Mac 可跑** · **每月 ¥0**（云端 TTS 收 $5–22/月）

**无需 API 密钥。无云端处理。无数据传输。**

</div>

---

## 演示 —— 一条命令产线的成品

![](docs/demo/poem-explainer.mp4)

90 秒讲解张继《枫桥夜泊》，全程在 8GB M1 Mac 上自动产出，零手工剪辑：

- 🎙️ **配音** —— 35 秒声纹样本克隆合成，完全离线
- ✂️ **场景切点** —— 从合成音频自动检测句间停顿（`ffmpeg silencedetect`），无需手动对轴
- 🖼️ **画面与渲染** —— AI 生成水墨分镜 + 排版，经 [HyperFrames](docs/video-pipeline.md) 合成渲染

完整产线文档：[docs/video-pipeline.md](docs/video-pipeline.md)

## 为什么不用云端 TTS？

| | 云端 TTS（ElevenLabs 等） | Voice Studio |
|---|:---:|:---:|
| 费用 | $5–22/月 | **¥0，无限量** |
| 声音克隆 | 付费档专属 | **内置** |
| 你的声纹数据 | 上传云端 | **永不离机** |
| API Key / 配额 | 必须 | **无 —— 离线可用** |

跨平台声音克隆系统，在本地硬件上执行零样本文本转语音合成。基于阿里巴巴 Qwen3-TTS 模型，采用双推理后端架构——Apple Silicon 使用 MLX，Windows 使用 PyTorch CUDA。

## 项目概述

Voice Studio 提供两种语音合成模式：

1. **声音克隆（零样本）** — 录制 20-40 秒自己的声音，系统提取说话人嵌入后即可用你的声音合成任意文字
2. **预置音色** — 使用 Qwen3-TTS 内置的 9 种音色（不同性别/年龄/风格），无需录音

整个流程在你的本地机器上执行，无生物特征数据外传。

### 模型选择

Voice Studio 支持多个 Qwen3-TTS 模型，可根据硬件和画质需求切换：

| 模型 | 参数量 | 磁盘 | 内存 (MLX) | 画质 | 适用场景 |
|------|--------|------|-----------|------|---------|
| **1.7B Base** *(默认)* | 1.7B | 3.1 GB | 5-6 GB | 高 | 画质与资源最佳平衡。**setup.sh 默认下载** |
| 0.6B Base | 0.6B | 1.2 GB | 3-4 GB | 良好 | 低内存设备（8GB Mac） |
| 1.7B CustomVoice | 1.7B | 3.1 GB | 5-6 GB | 高 | 9 种预置音色。**需 `INCLUDE_PRESET=1 ./setup.sh` 额外下载** |
| 1.7B VoiceDesign | 1.7B | 3.1 GB | 5-6 GB | 高 | 从文字描述生成声音 |

通过环境变量或 CLI 参数配置：

```bash
# 使用默认模型（1.7B Base）
./voice.sh "你好"

# 使用轻量模型（0.6B）
VOICE_MODEL=0.6b ./voice.sh "你好"

# 使用预置音色模式
./voice.sh "你好" --mode preset --voice serena
```

<details>
<summary>可用预置音色</summary>

Qwen3-TTS CustomVoice 模型包含 9 种预训练音色：

| 音色 | 性别 | 风格 |
|------|------|------|
| serena | 女 | 友好、温暖 |
| vivian | 女 | 活泼、有活力 |
| ono_anna | 女 | 温柔、舒缓 |
| sohee | 女 | 优雅、精致 |
| ryan | 女 | 多用途 |
| eric | 男 | 沉稳、专业 |
| dylan | 男 | 低沉、共鸣 |
| aiden | 男 | 轻松、对话感 |
| uncle_fu | 男 | 权威感 |

> 需额外下载 CustomVoice 模型：`INCLUDE_PRESET=1 ./setup.sh`（增加 3.1GB）
>
> **全部 9 种音色均支持全部 10 种语言**（中/英/日/韩/德/法/俄/葡/西/意）。音色是叠加在语言音素化器之上的说话人嵌入——任意音色可以说任意语言。

</details>

### 技术架构

系统采用双后端架构，自动检测运行平台：

| 后端 | 平台 | 框架 | 模型格式 | 内存占用 |
|------|------|------|---------|---------|
| MLX | macOS (Apple Silicon) | [MLX](https://github.com/ml-explore/mlx) | 8bit 量化 | 5-6 GB (1.7B) |
| PyTorch | Windows / Linux | [PyTorch](https://pytorch.org) | BFloat16 | 10-14 GB (1.7B) |

在 Apple Silicon 上，MLX 统一内存架构使 8bit 推理在 8GB 内存内高效运行。在 Windows 上，PyTorch CUDA 加速提供更广泛的硬件兼容性。

### 零样本声音克隆

与需要大量训练数据和计算资源的微调方案不同，Voice Studio 使用**零样本克隆**：模型直接从参考音频中提取说话人嵌入（音色、音域、语速），并将其应用到目标文本的合成中。无需模型训练——一段 30 秒的样本即可。

### 应用场景

- **内容创作者** — 用自己的声音或预置音色为视频生成配音
- **开发者** — 通过 CLI 或 AI Agent 将语音合成集成到自动化流程中
- **无障碍** — 为文本转语音应用创建个性化合成声音
- **多语言** — 从单一声音样本生成 10 种语言的旁白
- **快速原型** — 先用预置音色验证效果，再切换到克隆声音

---

## 安装

Voice Studio 提供四种安装方式，取决于你的平台和工作流。

### macOS（Apple Silicon）

**前置条件：** macOS 12+ / Apple Silicon（M1/M2/M3/M4）/ 约 4GB 磁盘（已装 `ffmpeg` 则无需 Homebrew）

```bash
git clone https://github.com/Ming-H/voice-studio.git
cd voice-studio
./setup.sh
```

安装脚本自动完成：
1. 检测 `ffmpeg`——已装则直接复用，缺失才经 Homebrew 安装；`uv`（Python 包管理器）独立安装
2. 创建 Python 3.13 虚拟环境并安装 MLX 依赖
3. 下载 Qwen3-TTS 模型（3.1GB，支持断点续传和 20 次重试）
4. 如果已有声音样本，运行验证测试

模型下载慢或超时？换镜像源：

```bash
HF_BASE=https://hf-mirror.com ./setup.sh
```

### Linux（x86_64 / aarch64）

也适用于 Intel Mac。脚本自动路由到 PyTorch 后端（qwen-tts）。

**前置条件：** 主流 Linux 发行版 / 约 10GB 磁盘 / 推荐 NVIDIA GPU（非必须，CPU 可跑但慢）

```bash
git clone https://github.com/Ming-H/voice-studio.git
cd voice-studio
./setup.sh
```

安装脚本自动完成：
1. 检测 `ffmpeg`——缺失时按发行版给出安装命令（apt/dnf/pacman/zypper，需确认）
2. 创建 Python 3.12 虚拟环境并安装 PyTorch + qwen-tts 依赖
3. 模型在首次合成时自动下载（约 7GB）

首次运行前模型下载慢或超时？换镜像源：

```bash
export HF_ENDPOINT=https://hf-mirror.com
```

### Windows 10/11

**前置条件：** Python 3.12+ / 约 10GB 磁盘 / 推荐 NVIDIA GPU（非必须）

```batch
git clone https://github.com/Ming-H/voice-studio.git
cd voice-studio
setup.bat
```

安装脚本自动完成：
1. 检测 Python 3.12+ 和 ffmpeg
2. 检测 NVIDIA GPU 可用性（CUDA）
3. 创建虚拟环境并安装 PyTorch 和 qwen-tts 依赖
4. 模型在首次合成时自动下载（约 7GB）

### Claude Code / AI Agent

**前置条件：** [Claude Code](https://claude.com/claude-code) 或任何兼容 skills 的 Agent / Node.js 18+

```bash
npx skills add Ming-H/voice-studio
```

安装为 Skill 后，通过自然语言调用语音合成：

> *"用我的声音说：欢迎来到我的频道"*
> *"克隆我的声音，为这段脚本生成 2 分钟配音"*
> *"用我的声音做一个讲解机器学习的视频"*

Agent 读取 `SKILL.md`，检测你的声音样本，调用对应的 CLI 工具，返回音频文件路径——全程通过对话完成。

<details>
<summary>系统要求</summary>

| 需求 | macOS（Apple Silicon） | macOS（Intel）/ Linux | Windows |
|------|----------------------|----------------------|---------|
| 操作系统 | macOS 12+（Monterey 或更高） | 主流发行版（Ubuntu/Debian/Fedora/Arch…） | Windows 10/11（64 位） |
| 后端 | MLX（mlx-audio） | PyTorch（qwen-tts） | PyTorch（qwen-tts） |
| CPU | Apple M1/M2/M3/M4 | Intel i5 / AMD Ryzen 5 或更好 | Intel i5 / AMD Ryzen 5 或更好 |
| GPU | 集成（Apple Silicon） | NVIDIA CUDA 11.8+（推荐，CPU 可跑） | NVIDIA CUDA 11.8+（推荐，CPU 可跑） |
| 内存 | 最低 8GB，推荐 16GB | 推荐 16GB | 推荐 16GB |
| 存储 | 4GB（模型 + 依赖） | 10GB（模型 + PyTorch） | 10GB（模型 + PyTorch） |
| Python | 3.13（uv 自动安装） | 3.12（uv 自动安装） | 3.12+（预装或 winget） |
| ffmpeg | 已装则复用，缺失经 Homebrew 装 | 已装则复用，缺失按发行版提示装 | 已装则复用，缺失经 winget 装 |
| 网络 | 仅安装时需要 | 安装 + 首次合成需要 | 安装 + 首次合成需要 |

</details>

---

## 使用方法

### 录制声音样本

克隆声音的质量主要取决于参考录音。请遵循以下指南：

| 指南 | 原因 |
|------|------|
| 录制 20-40 秒 | 数据不足会降低克隆保真度 |
| 使用安静环境 | 背景噪音会污染说话人嵌入 |
| 保持自然语速和语调 | 模型会复现你的说话风格 |
| 麦克风离嘴一拳距离 | 防止喷麦和近讲效应 |
| 使用 WAV 或 M4A 格式 | 有损压缩（AMR、OGG）降低质量 |

### 生成语音

**macOS：**
```bash
./voice.sh "你想让你的声音说的任何文字。"
# 输出: outputs/audio_000.wav
```

**Windows：**
```batch
voice.bat "你想让你的声音说的任何文字。"
:: 输出: outputs\audio_000.wav
```

**通过 AI Agent（Claude Code）：**
> *"用我的声音说：[你的文字]"*

### 长文本处理

超过 2 分钟的脚本，建议分段合成以管理内存：

```bash
./voice.sh "脚本第一段..."
./voice.sh "脚本第二段..."

# 拼接各段
ffmpeg -i "concat:outputs/audio_000.wav|outputs/audio_001.wav" -acodec copy outputs/full.wav
```

### 视频制作管线

Voice Studio 与 [HyperFrames](https://github.com/heygen-com/hyperframes)（HeyGen 开源视频渲染器）集成，可产出配音解说视频：

```bash
# 步骤 1: 生成配音
./voice.sh "你的完整视频脚本..."

# 步骤 2: 检测句子边界用于场景时间轴
ffmpeg -i outputs/audio_000.wav -af silencedetect=noise=-35dB:d=0.4 -f null - 2>&1 | grep silence_start

# 步骤 3: 用 HyperFrames 合成视频
# (完整流程见 docs/video-pipeline.md)
```

详细教程：**[docs/video-pipeline.md](docs/video-pipeline.md)**

---

## 性能

在参考硬件上的实测数据：

| 配置 | 合成速度 | 峰值内存 | 模型大小 | 安装时间 |
|------|---------|---------|---------|---------|
| Mac M1 (MLX, 8bit) | 0.5× 实时 | 5-6 GB | 3.1 GB | 约 10 分钟 |
| Windows + RTX 4090 (CUDA) | 0.3× 实时 | 10-14 GB | 约 7 GB | 约 15 分钟 |
| Windows 仅 CPU | 0.05× 实时 | 8 GB | 约 7 GB | 约 15 分钟 |

> **说明：** 0.5× 实时表示合成 1 分钟语音约需 2 分钟。

### 与云端服务对比

| 指标 | Voice Studio | ElevenLabs | Azure TTS |
|------|:---:|:---:|:---:|
| 费用 | **$0（无限）** | $5-22/月 | 按字符计费 |
| 隐私 | **仅本地** | 云端处理 | 云端处理 |
| 需要网络 | **不需要** | 始终需要 | 始终需要 |
| API 密钥 | **不需要** | 需要 | 需要 |
| 使用限制 | **无** | 字符配额 | 事务限制 |
| 声音质量 | 良好 | 优秀 | 很好 |
| 自定义声音克隆 | **内置** | 仅付费版 | 有限 |

---

## 项目结构

```
voice-studio/
├── SKILL.md                   # Claude Code Skill 定义
├── README.md                  # 英文文档
├── README_CN.md               # 中文文档（本文件）
├── LICENSE                    # MIT 许可证
│
├── setup.sh                   # macOS 安装脚本
├── setup.bat                  # Windows 安装脚本
├── voice.sh                   # macOS CLI 入口
├── voice.bat                  # Windows CLI 入口
│
├── scripts/
│   ├── clone_voice.py         # 跨平台合成调度器
│   ├── backend_mlx.py         # Apple Silicon 推理后端
│   └── backend_torch.py       # Windows/Linux 推理后端
│
├── engine/
│   ├── requirements.txt       # macOS Python 依赖
│   ├── main.py               # 交互式管理器
│   └── models/               # 模型权重（gitignored, 3.1GB）
│
├── requirements_torch.txt    # Windows/Linux PyTorch 依赖
│
├── voice/                     # 用户声音样本（gitignored）
├── outputs/                   # 生成的音频文件（gitignored）
│
└── docs/
    ├── video-pipeline.md      # 文字转视频集成指南
    └── troubleshooting.md     # 常见问题与解决方案
```

---

## 常见问题

<details>
<summary><b>我的声音数据如何受到保护？</b></summary>

你的声音样本和所有生成的音频仅存储在本地机器的 `voice/` 和 `outputs/` 目录中。两个目录已通过 `.gitignore` 排除在版本控制之外。推理过程完全在本地 GPU/CPU 上运行——在安装或合成过程中，不会有任何音频数据、文本内容或模型输出传输到外部服务。

</details>

<details>
<summary><b>可以克隆别人的声音吗？</b></summary>

技术上可行，但**你必须事先获得声音所有者的明确同意**。未经授权的声音克隆可能构成对人格权、知识产权法的违反，或触犯反冒充法规（视司法管辖区而定）。Voice Studio 专为克隆自己的声音或你有合法使用权的声音而设计。

</details>

<details>
<summary><b>什么决定了克隆声音的质量？</b></summary>

三个主要因素：
1. **参考录音质量** — 信噪比、麦克风质量和录音环境影响最大
2. **样本时长** — 30 秒以上提供足够的数据以生成稳定的说话人嵌入；更短的样本会增加伪影
3. **文本格式** — 标点直接控制韵律；逗号和句号产生自然停顿，提升感知自然度

</details>

<details>
<summary><b>支持哪些语言？</b></summary>

底层 Qwen3-TTS 模型支持 10 种语言：中文、英语、日语、韩语、德语、法语、俄语、葡萄牙语、西班牙语和意大利语。系统根据 Unicode 字符分布自动检测输入语言，并选择对应的音素化器。

</details>

<details>
<summary><b>为什么 macOS 比 Windows 需要更少内存？</b></summary>

macOS 使用 Apple 的 MLX 框架配合 8bit 量化模型权重（3.1GB vs 全精度 7GB）。MLX 利用 Apple Silicon 的统一内存架构——CPU 和 GPU 共享同一内存池，消除了在独立 CPU 内存和 GPU 显存之间传输数据的开销。在 Windows 上，PyTorch 将全精度模型加载到独立 GPU 显存（或 CPU 推理时的系统内存），需要显著更多内存。

</details>

---

## 故障排除

常见问题及解决方案见 **[docs/troubleshooting.md](docs/troubleshooting.md)**：

| 问题 | 章节 |
|------|------|
| 模型下载失败或卡住 | [下载问题](docs/troubleshooting.md#model-download-fails--hangs) |
| 合成时内存不足 | [内存管理](docs/troubleshooting.md#out-of-memory-during-synthesis) |
| 克隆声音不自然 | [质量改善](docs/troubleshooting.md#cloned-voice-sounds-robotic--unnatural) |
| Python 版本冲突 | [环境配置](docs/troubleshooting.md#python-version-conflict) |
| 输出文件为空 | [输出验证](docs/troubleshooting.md#works-but-output-is-silent) |

---

## 致谢

本项目基于以下开源工作：

- **[Qwen3-TTS](https://github.com/QwenLM/Qwen3-TTS)** — 阿里巴巴开源语音合成模型，支持零样本声音克隆（[论文](https://arxiv.org/abs/2601.15621)）
- **[MLX](https://github.com/ml-explore/mlx)** — Apple Silicon 机器学习数组框架
- **[kapi2800/qwen3-tts-apple-silicon](https://github.com/kapi2800/qwen3-tts-apple-silicon)** — 社区 Qwen3-TTS MLX 包装器
- **[HyperFrames](https://github.com/heygen-com/hyperframes)** — HeyGen 开源 HTML 转视频渲染器

## 许可证

MIT 许可证 — 详情见 [LICENSE](LICENSE)。

---

<div align="center">

**你的声音是你的生物特征数据。像对待密码一样对待它。**

如果 Voice Studio 帮你省下一笔 TTS 订阅费，欢迎点个 ⭐ —— 让更多人看到它。

[报告问题](https://github.com/Ming-H/voice-studio/issues) · [功能建议](https://github.com/Ming-H/voice-studio/issues) · [English](README.md)

</div>
