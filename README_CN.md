<div align="center">

# 🎙️ Voice Studio

**克隆你的声音，说出任何文字。完全离线运行。**

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![macOS](https://img.shields.io/badge/macOS-Apple_Silicon-7c3aed.svg)]()
[![Windows](https://img.shields.io/badge/Windows-10/11-0078D4.svg)]()
[![Claude Code](https://img.shields.io/badge/Claude_Code-Skill-orange.svg)]()
[![模式](https://img.shields.io/badge/模式-完全离线-green.svg)]()
[![费用](https://img.shields.io/badge/费用-永久免费-success.svg)]()

[English](README.md) | [中文文档](README_CN.md)

**无需 API 密钥。无需上传云端。你的声音永远不会离开你的电脑。**

</div>

---

## 📖 Voice Studio 是什么？

Voice Studio 是一个本地声音克隆工具，**完全在你的电脑上运行**。录一段 20-40 秒的声音样本，它就能用你的声音合成**任意文字**——用于配音、旁白、播客或视频。

支持**三种使用方式**：

| 方式 | 适合谁 | 安装 |
|------|--------|------|
| 🖥️ **macOS 命令行** | Mac 用户，终端工具 | `./setup.sh` |
| 🪟 **Windows 命令行** | Windows 用户 | `setup.bat` |
| 🤖 **Claude Code Skill** | AI 工作流、视频管线 | `npx skills add Ming-H/voice-studio` |

<div align="center">

### 🎙️ → 🧠 → 🔊 → 🎬

**30秒录音** → **声音克隆** → **任意文字转语音** → **配音视频**

</div>

### 核心特性

- 🔒 **完全离线** — 无 API 密钥，不上云，声音不离开你的电脑
- 💰 **永久免费** — 无限合成，无字符配额
- 🌐 **跨平台** — macOS (MLX) + Windows (PyTorch) 自动检测
- 🤖 **AI 就绪** — 可作为 Claude Code Skill，对话即用
- 🎬 **视频管线** — 配合 HyperFrames 产出配音解说视频
- 🗣️ **多语言** — 自动检测中英文

---

## 🚀 使用方式

### 方式一：macOS（Apple Silicon）

```bash
# 克隆并安装（一次性，约10分钟）
git clone https://github.com/Ming-H/voice-studio.git
cd voice-studio
./setup.sh

# 录一段你的声音 → voice/sample.m4a
# (setup.sh 会引导你)

# 生成语音
./voice.sh "你好，这是我的克隆声音。"
# → outputs/audio_000.wav
```

### 方式二：Windows 10/11

```batch
:: 克隆并安装（一次性，约10分钟）
git clone https://github.com/Ming-H/voice-studio.git
cd voice-studio
setup.bat

:: 录一段你的声音 → voice\sample.wav

:: 生成语音
voice.bat "你好，这是我的克隆声音。"
:: → outputs\audio_000.wav
```

### 方式三：Claude Code / AI Agent

安装为 Skill 后，**直接对话**即可：

```bash
# 安装（一次性）
npx skills add Ming-H/voice-studio
```

然后在 Claude Code、Cursor 或任何兼容 skills 的 Agent 里说：

> *"用我的声音说：欢迎来到我的频道"*
> *"克隆我的声音，给这段脚本生成2分钟配音"*
> *"用我的声音做一个讲解视频"*

Agent 会自动：
1. 检测你的声音样本
2. 生成语音
3. 可选：配合 HyperFrames 产出视频

<details>
<summary>📋 Skill 工作原理</summary>

`SKILL.md` 文件告诉 AI Agent：
- 什么时候触发（声音克隆、语音生成、配音请求）
- 如何检查安装是否完成
- 如何调用 CLI 工具（`voice.sh` / `voice.bat`）
- 如何处理长文本（分段合成）
- 如何配合 HyperFrames 产出视频

Agent 调用的是跟人类一样的 CLI 工具——只是通过对话来编排。

</details>

<details>
<summary>🖥️ 系统要求</summary>

| | macOS | Windows |
|---|---|---|
| 操作系统 | macOS + Apple Silicon (M1/M2/M3/M4) | Windows 10/11 |
| CPU | Apple M 系列 | 任意现代 CPU |
| GPU | M 系列芯片内置 | 推荐 NVIDIA |
| 内存 | 最低 8GB | 推荐 16GB |
| 磁盘 | 约 4GB | 约 10GB |
| Python | 3.13（自动安装） | 3.12+（自动安装） |
| ffmpeg | 自动安装 | 自动安装 |
| Node.js | Skill 模式需要 | Skill 模式需要 |

</details>

<details>
<summary>🎯 录音技巧</summary>

| ✅ 推荐 | ❌ 避免 |
|---------|---------|
| 录 20-40 秒 | 少于 15 秒 |
| 安静房间 | 背景音乐、风扇声 |
| 麦克风离嘴一拳 | 太近或太远 |
| 自然语速 | 平淡或夸张 |
| m4a 或 wav | amr 等高压缩格式 |

</details>

---

## 📊 性能参考

| 平台 | 速度 | 峰值内存 | 模型大小 |
|------|------|---------|---------|
| Mac M1 (MLX) | ~0.5× 实时 | 5-6 GB | 3.1 GB |
| Windows + NVIDIA GPU | ~0.3× 实时 | 10-14 GB | ~7 GB |
| Windows 仅 CPU | ~0.05× 实时 | 8+ GB | ~7 GB |

## 🎬 进阶：文字 → 视频

配合 [HyperFrames](https://github.com/heygen-com/hyperframes)：

```bash
# 1. 生成配音
./voice.sh "你的视频脚本..."

# 2. 安装 HyperFrames（如果用 Claude Code）
npx skills add heygen-com/hyperframes

# 3. 对 Claude 说："用这个配音做一个视频"
#    或手动操作见 docs/video-pipeline.md
```

## 💻 工作原理

```
你的操作系统 ──┬── Apple Silicon? ──→ MLX 后端 (8bit 量化, 3.1GB, 5-6GB 内存)
              │
              └── Windows? ───────→ PyTorch 后端 (全精度, ~7GB)
```

## 📁 项目结构

```
voice-studio/
├── SKILL.md               # Claude Code Skill 定义
├── README.md               # 英文文档
├── README_CN.md            # 中文文档（本文件）
├── LICENSE                  # MIT 许可证
│
├── setup.sh                 # macOS 安装
├── setup.bat                # Windows 安装
├── voice.sh                 # macOS CLI
├── voice.bat                # Windows CLI
│
├── scripts/
│   ├── clone_voice.py       # 跨平台入口
│   ├── backend_mlx.py       # Apple Silicon 引擎
│   └── backend_torch.py     # Windows/Linux 引擎
│
├── engine/                  # macOS 引擎 (MLX)
├── requirements_windows.txt # Windows 依赖
├── voice/                   # 你的声音样本（gitignored）
├── outputs/                 # 生成的音频（gitignored）
└── docs/                    # 进阶指南
```

## ❓ 常见问题

<details>
<summary>我的声音数据安全吗？</summary>

安全。所有内容都保存在你电脑上。`voice/` 和 `outputs/` 已在 `.gitignore` 中——永远不会被上传到任何地方。

</details>

<details>
<summary>可以用别人的声音吗？</summary>

请务必获得对方同意。未经许可的声音克隆在许多地区可能违法。

</details>

<details>
<summary>和 ElevenLabs 有什么区别？</summary>

| | Voice Studio | ElevenLabs |
|---|---|---|
| 费用 | 永久免费 | $5-22/月 |
| 隐私 | 仅本地 | 云端 |
| 质量 | 良好 | 最好 |
| 网络 | 不需要 | 始终需要 |

</details>

## 🙏 致谢

- [Qwen3-TTS](https://github.com/QwenLM/Qwen3-TTS) — 阿里巴巴开源 TTS 模型
- [MLX](https://github.com/ml-explore/mlx) — Apple 机器学习框架
- [HyperFrames](https://github.com/heygen-com/hyperframes) — 开源视频渲染器

## 📜 许可证

MIT — 见 [LICENSE](LICENSE)

---

<div align="center">

**你的声音属于你。让它保持这样。** 🔒

[报告 Bug](https://github.com/Ming-H/voice-studio/issues) · [English](README.md)

</div>
