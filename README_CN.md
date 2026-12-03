<div align="center">

# 🎙️ Voice Studio

**克隆你的声音，说出任何文字。完全在 Mac 本地运行。**

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Platform](https://img.shields.io/badge/平台-Apple_Silicon_M1/M2/M3/M4-7c3aed.svg)]()
[![Mode](https://img.shields.io/badge/模式-完全离线-green.svg)]()
[![Cost](https://img.shields.io/badge/费用-永久免费-success.svg)]()
[![Model](https://img.shields.io/badge/模型-Qwen3--TTS_1.7B-orange.svg)]()

[English](README.md) | [中文文档](README_CN.md)

**无需 API 密钥。无需上传云端。你的声音永远不会离开你的电脑。**

</div>

---

## 📖 项目简介

Voice Studio 是一个本地声音克隆工具，完全在你的 Mac 上运行。录一段 20-40 秒的声音样本，它就能用你的声音合成**任意文字**——使用阿里巴巴开源的 [Qwen3-TTS](https://github.com/QwenLM/Qwen3-TTS) 模型，通过 [MLX](https://github.com/ml-explore/mlx) 框架针对 Apple Silicon 优化。

配合 [HyperFrames](https://github.com/heygen-com/hyperframes)，可以从一句话出发，产出**完整的配音解说视频**。

```
┌──────────────┐     ┌─────────────────┐     ┌──────────────────┐
│ 30秒录音      │ ──→ │ 声音克隆        │ ──→ │ 任意文字 →        │
│ (你的声音)    │     │ (Qwen3-TTS+MLX) │     │ 语音 (.wav)      │
└──────────────┘     └─────────────────┘     └────────┬─────────┘
                                                      │ 可选
                                              ┌───────▼────────┐
                                              │ HyperFrames    │
                                              │ → 视频 (.mp4)  │
                                              └────────────────┘
```

### 为什么选择 Voice Studio？

| 特性 | Voice Studio | 云端 TTS API | 其他本地工具 |
|------|:---:|:---:|:---:|
| 费用 | **永久免费** | 按字符收费 | 免费 |
| 隐私 | **不离开你的 Mac** | 上传云端 | 本地 |
| 需要联网 | **不需要**（装好后） | 始终需要 | 视情况 |
| 声音质量 | 良好 | 最好 | 视情况 |
| API 密钥 | **不需要** | 需要 | 不需要 |
| 内存占用 | 5-6 GB | 0（云端处理） | 视情况 |

## 🚀 快速开始

### 前置条件

| 需求 | 说明 |
|------|------|
| 操作系统 | macOS + Apple Silicon（**M1 / M2 / M3 / M4**） |
| Homebrew | [brew.sh](https://brew.sh) |
| 磁盘空间 | 约 4GB（模型文件） |
| 内存 | 最低 8GB（推荐 16GB） |
| 网络 | 仅首次安装需要 |

> ⚠️ **Windows / Linux 用户**：本项目目前**不支持** Windows 和 Linux。替代方案见下方[平台支持](#-平台支持)章节。

### 一键安装

```bash
# 1. 克隆仓库
git clone https://github.com/Ming-H/voice-studio.git
cd voice-studio

# 2. 运行安装脚本（自动安装所有依赖 + 下载模型）
./setup.sh
```

`setup.sh` 会自动完成：
- ✅ 检测 Apple Silicon 平台
- ✅ 安装 ffmpeg（通过 Homebrew）
- ✅ 安装 uv（Python 包管理器）
- ✅ 创建 Python 3.13 虚拟环境
- ✅ 安装所有依赖（mlx-audio 等）
- ✅ 下载 Qwen3-TTS 1.7B 模型（约 3.1GB，支持断点续传和 20 次重试）
- ✅ 运行测试合成（如果有声音样本）

### 录制你的声音

安装完成后，你需要录一段声音样本：

1. 打开**语音备忘录**（或任何录音应用）
2. 自然地朗读任意文字，**20-40 秒**
3. 保存为 `voice/sample.m4a`

<details>
<summary>📋 推荐朗读文本（点击展开）</summary>

> "大家好，欢迎来到我的频道。今天我想和你分享一些有趣的事情。在过去的一年里，科技改变了我们的工作和生活方式。在接下来的几分钟里，我会带你了解我的思考和观察。希望对你有帮助。"

或者英文：

> "Hello, welcome to my channel. Today I want to share something interesting with you. Over the past year, technology has changed how we work and live."

</details>

<details>
<summary>🎯 录音技巧（点击展开）</summary>

| ✅ 推荐 | ❌ 避免 |
|---------|---------|
| 录 20-40 秒 | 少于 15 秒 |
| 安静的房间 | 背景音乐、风扇声、街道噪音 |
| 手机离嘴一拳距离 | 太近（喷麦）或太远（回声） |
| 自然语速和语调 | 平淡朗读或过度夸张 |
| 任意中性文本 | 专业术语或生僻词 |
| m4a 或 wav 格式 | amr 或其他高压缩格式 |

</details>

### 生成语音

```bash
# 基本用法
./voice.sh "大家好，这是我的克隆声音在说话。"

# 英文也没问题
./voice.sh "Hello, this is my cloned voice speaking."

# 输出文件在：
# outputs/audio_000.wav
```

播放结果：
```bash
afplay outputs/audio_000.wav
```

## 📊 性能参考

在 M1 MacBook Air（8GB 内存）上实测：

| 指标 | 数值 |
|------|------|
| 合成速度 | 约 0.5× 实时（1 分钟音频约需 2 分钟） |
| 合成时峰值内存 | 5-6 GB |
| 模型磁盘占用 | 3.1 GB（一次性下载） |
| 每次合成费用 | ¥0 |
| 装好后是否需要网络 | 不需要 |
| 首次安装时间 | 约 10-15 分钟（主要是模型下载） |

> ⚠️ **8GB 内存注意**：合成时请关闭浏览器等大型应用。超过 2 分钟的稿子建议分段合成（见 [故障排除](docs/troubleshooting.md#out-of-memory-during-synthesis)）。

## 🎬 进阶：文字 → 视频管线

Voice Studio 负责声音。要制作完整的配音解说视频：

```bash
# 1. 生成配音
./voice.sh "你的视频脚本..."

# 2. 安装 HyperFrames（一次性）
npx skills add heygen-com/hyperframes

# 3. 创建视频项目
mkdir my-video && cd my-video
npx hyperframes init film --skip-skills --skill=hyperframes
cp ../outputs/audio_000.wav film/assets/voiceover.wav

# 4. 构建场景、添加字幕、渲染
npx hyperframes render  # → MP4
```

完整教程见 **[docs/video-pipeline.md](docs/video-pipeline.md)**。

## 📁 项目结构

```
voice-studio/
├── README.md              # 英文文档
├── README_CN.md           # 中文文档（本文件）
├── LICENSE                 # MIT 许可证
├── setup.sh                # 一键安装
├── voice.sh                # 日常使用: ./voice.sh "文本"
│
├── scripts/
│   └── clone_voice.py      # 核心合成脚本
│
├── engine/
│   ├── main.py             # 交互式管理器（来自 kapi2800）
│   ├── requirements.txt    # Python 依赖
│   └── models/             # 模型权重（gitignored, 3.1GB）
│
├── voice/                  # 你的声音样本（gitignored）
│   └── .gitkeep
│
├── outputs/                # 生成的音频（gitignored）
│   └── .gitkeep
│
└── docs/
    ├── video-pipeline.md   # 文字转视频指南
    └── troubleshooting.md  # 故障排除
```

## 🔧 工作原理

```
voice/sample.m4a（20-40秒）
        │
        ▼ ffmpeg（转为 24kHz 单声道 WAV）
voice/_work.wav
        │
        ▼ Qwen3-TTS 1.7B Base（MLX 8bit 量化）
        │   ├── ref_audio = 你的声音样本
        │   └── text = 你输入的文字
        ▼
outputs/audio_NNN.wav（你的克隆声音）
```

模型使用**零样本声音克隆**技术：从你的样本中分析声音特征（音色、语速、语调），然后将这些特征应用到目标文字的合成中。无需微调训练。

## 💻 平台支持

| 平台 | 状态 | 说明 |
|------|------|------|
| macOS (Apple Silicon M1/M2/M3/M4) | ✅ **完整支持** | 本项目 |
| macOS (Intel 芯片) | ❌ 不支持 | MLX 框架仅支持 Apple Silicon |
| Windows | ❌ 不支持 | 替代方案见下方 |
| Linux (NVIDIA GPU) | ⚠️ 可通过原版实现 | 替代方案见下方 |

### Windows 和 Linux 用户怎么办？

本项目目前**不支持 Windows 和 Linux**，因为它依赖 Apple 的 [MLX](https://github.com/ml-explore/mlx) 框架（仅限 Apple Silicon）。

**为什么用 MLX？**

| | MLX（本项目） | PyTorch（原版） |
|---|---|---|
| 内存占用 | **2-3 GB**（8bit 量化） | 10+ GB（全精度） |
| 速度 | **快**（统一内存架构） | 较慢（CPU/GPU 分离） |
| 支持平台 | 仅 Mac | Windows/Linux/Mac |
| 发热 | 低（40-50°C） | 高（80-90°C） |

MLX 让我们在 8GB 内存的 Mac 上流畅运行 1.7B 模型——如果用 PyTorch 跑同样的模型需要 16GB 以上内存。

**Windows / Linux 用户的替代方案：**

1. **[Qwen3-TTS 原版](https://github.com/QwenLM/Qwen3-TTS)** — 基于 PyTorch，支持 Windows/Linux + NVIDIA GPU（8GB+ 显存），参考其[安装指南](https://github.com/QwenLM/Qwen3-TTS#getting-started)

2. **[faster-qwen3-tts](https://github.com/andimarafioti/faster-qwen3-tts)** — 社区实时推理优化版，可能支持 Windows

3. **云端 API 替代**：[ElevenLabs](https://elevenlabs.io)、[Azure 语音](https://azure.microsoft.com/en-us/products/ai-services/ai-speech)、[火山引擎语音](https://www.volcengine.com/product/voice) — 付费但跨平台

**未来 Windows 支持**：理论上可以通过添加 PyTorch 后端（替代 MLX）来实现，但需要大量重构且内存需求会大幅提高。欢迎贡献代码。

## ❓ 常见问题

<details>
<summary>我的声音数据安全吗？</summary>

安全。你的声音样本和所有生成的音频都保存在你 Mac 上的 `voice/` 和 `outputs/` 目录中。两个目录都已在 `.gitignore` 中——永远不会被上传到 GitHub 或任何服务器。合成过程完全在你的本地 GPU（Apple Silicon）上运行。

</details>

<details>
<summary>可以用别人的声音吗？</summary>

技术上可以（模型不做区分），但**请务必获得对方同意**。未经许可的声音克隆在许多司法管辖区可能违法。请负责任地使用。

</details>

<details>
<summary>和 ElevenLabs / 讯飞语音合成有什么区别？</summary>

| | Voice Studio | ElevenLabs |
|---|---|---|
| 费用 | 永久免费 | $5-22/月 |
| 隐私 | 仅本地 | 云端处理 |
| 质量 | 良好 | 最好 |
| 网络 | 不需要 | 始终需要 |
| 限制 | 无 | 字符配额 |

如果追求最高质量且不介意云端处理，用商业服务。如果想要免费、隐私、无限制，用 Voice Studio。

</details>

<details>
<summary>克隆的声音听起来很机器人。怎么改善？</summary>

1. **录更好的样本**：更安静的房间、自然的语调、30 秒以上
2. **给文字加标点**：逗号产生停顿，提升自然度
3. **使用 1.7B 模型**（默认）而非 0.6B
4. 更多技巧见 [故障排除](docs/troubleshooting.md#cloned-voice-sounds-robotic--unnatural)

</details>

## 🛠️ 故障排除

| 问题 | 解决方案 |
|------|---------|
| 模型下载失败 | 设置 `HTTPS_PROXY` 或使用 HF 镜像 — [指南](docs/troubleshooting.md#model-download-fails--hangs) |
| 内存不足 | 关闭应用、分段合成 — [指南](docs/troubleshooting.md#out-of-memory-during-synthesis) |
| 声音很机器人 | 改善样本质量 — [指南](docs/troubleshooting.md#cloned-voice-sounds-robotic--unnatural) |
| Python 版本错误 | 使用 Python 3.13+ — [指南](docs/troubleshooting.md#python-version-conflict) |
| 输出无声音 | 检查音频文件 — [指南](docs/troubleshooting.md#works-but-output-is-silent) |

## 🙏 致谢

本项目基于以下优秀的开源工作：

- **[Qwen3-TTS](https://github.com/QwenLM/Qwen3-TTS)** — 阿里巴巴开源的文字转语音模型，支持零样本声音克隆
- **[kapi2800/qwen3-tts-apple-silicon](https://github.com/kapi2800/qwen3-tts-apple-silicon)** — Mac MLX 优化包装器
- **[MLX](https://github.com/ml-explore/mlx)** — Apple 机器学习框架
- **[HyperFrames](https://github.com/heygen-com/hyperframes)** — HeyGen 开源 HTML 转视频渲染器

## 📜 许可证

MIT — 见 [LICENSE](LICENSE)

---

<div align="center">

**你的声音属于你。让它保持这样。** 🔒

[报告 Bug](https://github.com/Ming-H/voice-studio/issues) · [功能建议](https://github.com/Ming-H/voice-studio/issues) · [English](README.md)

</div>
