<div align="center">

# 🎙️ Voice Studio

**克隆你的声音，说出任何文字。完全离线运行。**

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![macOS](https://img.shields.io/badge/macOS-Apple_Silicon-7c3aed.svg)]()
[![Windows](https://img.shields.io/badge/Windows-10/11-0078D4.svg)]()
[![模式](https://img.shields.io/badge/模式-完全离线-green.svg)]()
[![费用](https://img.shields.io/badge/费用-永久免费-success.svg)]()

[English](README.md) | [中文文档](README_CN.md)

**无需 API 密钥。无需上传云端。你的声音永远不会离开你的电脑。**

</div>

---

## 📖 项目简介

Voice Studio 是一个本地声音克隆工具，**完全在你的电脑上运行**。录一段 20-40 秒的声音样本，它就能用你的声音合成**任意文字**。

使用阿里巴巴开源的 [Qwen3-TTS](https://github.com/QwenLM/Qwen3-TTS) 模型，自动检测平台选择最优引擎：

- **macOS (Apple Silicon)** → MLX 框架，统一内存优化
- **Windows** → PyTorch + CUDA GPU 加速（也支持 CPU）

配合 [HyperFrames](https://github.com/heygen-com/hyperframes)，可以从一句话出发，产出**完整的配音解说视频**。

<div align="center">

### 🎙️ → 🧠 → 🔊 → 🎬

**30秒录音** → **声音克隆** → **任意文字转语音** → **配音视频**

</div>

### 为什么选择 Voice Studio？

| 特性 | Voice Studio | 云端 TTS API |
|------|:---:|:---:|
| 费用 | **永久免费** | 按字符收费 |
| 隐私 | **不离开你的电脑** | 上传云端 |
| 需要联网 | **不需要**（装好后） | 始终需要 |
| API 密钥 | **不需要** | 需要 |
| 使用限制 | **无** | 字符配额 |

## 🚀 快速开始

### macOS（Apple Silicon M1/M2/M3/M4）

```bash
git clone https://github.com/Ming-H/voice-studio.git
cd voice-studio
./setup.sh
# 录一段你的声音 → voice/sample.m4a
./voice.sh "你好，这是我的克隆声音。"
```

### Windows 10/11

```batch
git clone https://github.com/Ming-H/voice-studio.git
cd voice-studio
setup.bat
:: 录一段你的声音 → voice\sample.wav
voice.bat "你好，这是我的克隆声音。"
```

<details>
<summary>📋 系统要求</summary>

| | macOS | Windows |
|---|---|---|
| 操作系统 | macOS + Apple Silicon (M1/M2/M3/M4) | Windows 10/11 |
| CPU | Apple M 系列 | 任意现代 CPU |
| GPU | M 系列芯片内置 | 推荐 NVIDIA（非必须） |
| 内存 | 最低 8GB | 推荐 16GB |
| 磁盘 | 约 4GB | 约 10GB |
| Python | 3.13（自动安装） | 3.12+（自动安装） |
| ffmpeg | 自动安装 | 自动安装 |

</details>

<details>
<summary>🎯 录音技巧</summary>

| ✅ 推荐 | ❌ 避免 |
|---------|---------|
| 录 20-40 秒 | 少于 15 秒 |
| 安静的房间 | 背景音乐、风扇声 |
| 麦克风离嘴一拳 | 太近（喷麦）或太远 |
| 自然语速和语调 | 平淡或夸张 |
| m4a 或 wav 格式 | amr 等高压缩格式 |

<details>
<summary>📋 推荐朗读文本（~30秒）</summary>

> "大家好，欢迎来到我的频道。今天我想和你分享一些有趣的事情。在过去的一年里，科技改变了我们的工作和生活方式。在接下来的几分钟里，我会带你了解我的思考和观察。希望对你有帮助。"

</details>
</details>

## 📊 性能参考

| 平台 | 速度 | 峰值内存 | 模型大小 |
|------|------|---------|---------|
| Mac M1 (MLX) | ~0.5× 实时 | 5-6 GB | 3.1 GB |
| Windows + NVIDIA GPU | ~0.3× 实时 | 10-14 GB | ~7 GB |
| Windows 仅 CPU | ~0.05× 实时 | 8+ GB | ~7 GB |

## 🎬 进阶：文字 → 视频

配合 [HyperFrames](https://github.com/heygen-com/hyperframes) 产出配音解说视频：

```bash
# 生成配音
./voice.sh "你的视频脚本..."       # Mac
voice.bat "你的视频脚本..."        # Windows

# 然后用 HyperFrames 做视频（需要 Node.js）
npx skills add heygen-com/hyperframes
```

完整教程见 **[docs/video-pipeline.md](docs/video-pipeline.md)**。

## 💻 工作原理

项目自动检测操作系统并选择对应的推理引擎：

```
你的操作系统 ──┬── Apple Silicon? ──→ backend_mlx.py  (MLX, 8bit 量化, 3.1GB)
              │
              └── Windows? ──────→ backend_torch.py (PyTorch, 全精度, ~7GB)
```

| | macOS (MLX) | Windows (PyTorch) |
|---|---|---|
| 内存 | **5-6 GB** | 10-14 GB (GPU) |
| 速度 | **~0.5× 实时** | ~0.3× 实时 (GPU) |
| 模型 | 3.1 GB 量化 | ~7 GB 全精度 |
| 需要 GPU | 不需要 | 推荐 |

## 📁 项目结构

```
voice-studio/
├── README.md                  # 英文文档
├── README_CN.md               # 中文文档（本文件）
├── LICENSE                     # MIT 许可证
│
├── setup.sh                    # macOS 安装
├── setup.bat                   # Windows 安装
├── voice.sh                    # macOS CLI
├── voice.bat                   # Windows CLI
│
├── scripts/
│   ├── clone_voice.py          # 跨平台入口
│   ├── backend_mlx.py          # Apple Silicon 引擎
│   └── backend_torch.py        # Windows/Linux 引擎
│
├── engine/
│   ├── requirements.txt        # macOS 依赖
│   └── models/                 # 模型权重（gitignored）
│
├── requirements_windows.txt    # Windows 依赖
│
├── voice/                      # 你的声音样本（gitignored）
└── outputs/                    # 生成的音频（gitignored）
```

## ❓ 常见问题

<details>
<summary>我的声音数据安全吗？</summary>

安全。你的声音样本和所有生成的音频都保存在你电脑上的 `voice/` 和 `outputs/` 目录中。两个目录都已在 `.gitignore` 中——永远不会被上传到任何地方。合成过程完全在你的本地硬件上运行。

</details>

<details>
<summary>可以用别人的声音吗？</summary>

技术上可以，但**请务必获得对方同意**。未经许可的声音克隆在许多地区可能违法。

</details>

<details>
<summary>和 ElevenLabs 有什么区别？</summary>

| | Voice Studio | ElevenLabs |
|---|---|---|
| 费用 | 永久免费 | $5-22/月 |
| 隐私 | 仅本地 | 云端处理 |
| 质量 | 良好 | 最好 |
| 网络 | 不需要 | 始终需要 |

</details>

<details>
<summary>克隆的声音听起来很机器人？</summary>

1. 录更好的样本（安静环境、自然语调、30 秒以上）
2. 给文字加标点（逗号产生自然停顿）
3. 更多技巧见[故障排除](docs/troubleshooting.md)

</details>

## 🛠️ 故障排除

见 **[docs/troubleshooting.md](docs/troubleshooting.md)**：
- 模型下载失败
- 内存不足
- 声音机器人味
- Python 版本冲突

## 🙏 致谢

- **[Qwen3-TTS](https://github.com/QwenLM/Qwen3-TTS)** — 阿里巴巴开源 TTS 模型
- **[MLX](https://github.com/ml-explore/mlx)** — Apple 机器学习框架
- **[kapi2800/qwen3-tts-apple-silicon](https://github.com/kapi2800/qwen3-tts-apple-silicon)** — MLX 包装器
- **[HyperFrames](https://github.com/heygen-com/hyperframes)** — 开源视频渲染器

## 📜 许可证

MIT — 见 [LICENSE](LICENSE)

---

<div align="center">

**你的声音属于你。让它保持这样。** 🔒

[报告 Bug](https://github.com/Ming-H/voice-studio/issues) · [English](README.md)

</div>
