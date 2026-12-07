#!/bin/bash
# Voice Studio — One-command setup (macOS / Linux)
# Clones your voice locally using Qwen3-TTS, no API, no cloud, fully offline.
#
# Usage: ./setup.sh
# Platform routing (runtime auto-detected by scripts/clone_voice.py):
#   macOS Apple Silicon (M1-M4)          → MLX backend   (engine/.venv, requirements.txt)
#   macOS Intel / Linux x86_64 / aarch64 → PyTorch backend (.venv, requirements_torch.txt)
#   Windows                              → run setup.bat instead
# Homebrew is only needed on macOS when ffmpeg is not already installed.
# Mirror override for model downloads (e.g. mainland China):
#   macOS:   HF_BASE=https://hf-mirror.com ./setup.sh
#   Linux:   export HF_ENDPOINT=https://hf-mirror.com   (before first synthesis)

set -e

RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'; NC='\033[0m'
info()  { echo -e "${GREEN}✓${NC} $1"; }
warn()  { echo -e "${YELLOW}⚠${NC} $1"; }
fail()  { echo -e "${RED}✗${NC} $1"; exit 1; }

ROOT="$(cd "$(dirname "$0")" && pwd)"
cd "$ROOT"

echo "╔══════════════════════════════════════════╗"
echo "║     Voice Studio — Setup                 ║"
echo "║     Clone your voice, speak any text     ║"
echo "╚══════════════════════════════════════════╝"
echo ""

# ─── 1. Detect platform & backend ───────────────────────────
OS="$(uname -s)"
ARCH="$(uname -m)"
case "$OS:$ARCH" in
  Darwin:arm64)                BACKEND="mlx" ;;
  Darwin:x86_64)               BACKEND="torch" ;;   # Intel Mac
  Linux:x86_64|Linux:aarch64)  BACKEND="torch" ;;
  *) fail "Unsupported platform: $OS $ARCH. Windows users: run setup.bat" ;;
esac
info "Platform: $OS $ARCH → backend: $BACKEND"

# ─── 2. Check ffmpeg (package managers are only a means to get it) ──
# Cover standalone installs (e.g. ~/.local/bin) in non-interactive shells
export PATH="$HOME/.local/bin:$PATH"
if command -v ffmpeg &>/dev/null; then
  info "ffmpeg $(ffmpeg -version 2>/dev/null | head -1 | grep -oE '[0-9]+\.[0-9]+') already installed"
else
  if [ "$OS" = "Darwin" ]; then
    # macOS: install via Homebrew (only now do we need it)
    if ! command -v brew &>/dev/null; then
      warn "Homebrew not found. Installing (needed only for ffmpeg)..."
      /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)" \
        || fail "Homebrew installation failed"
      # Fresh Homebrew is not on PATH of the current shell — wire it up
      eval "$(/opt/homebrew/bin/brew shellenv 2>/dev/null)" || true
    fi
    info "Homebrew OK"
    info "Installing ffmpeg..."
    brew install ffmpeg || fail "ffmpeg installation failed"
  else
    # Linux: use the distro package manager (with consent) or tell the user
    if command -v apt-get &>/dev/null; then      PKG_CMD="sudo apt-get install -y ffmpeg"
    elif command -v dnf &>/dev/null; then        PKG_CMD="sudo dnf install -y ffmpeg"
    elif command -v pacman &>/dev/null; then     PKG_CMD="sudo pacman -S --noconfirm ffmpeg"
    elif command -v zypper &>/dev/null; then     PKG_CMD="sudo zypper install -y ffmpeg"
    else PKG_CMD=""; fi
    if [ -n "$PKG_CMD" ]; then
      warn "ffmpeg not found. Install it with:  $PKG_CMD"
      if [ -t 0 ]; then
        read -r -p "Run this now? [y/N] " ans
        case "$ans" in
          y|Y) $PKG_CMD || fail "ffmpeg installation failed" ;;
          *)   fail "Install ffmpeg first, then re-run ./setup.sh" ;;
        esac
      else
        fail "Non-interactive shell — install ffmpeg, then re-run ./setup.sh"
      fi
    else
      fail "No supported package manager found. Install ffmpeg manually: https://ffmpeg.org/download.html"
    fi
  fi
  info "ffmpeg installed"
fi

# ─── 3. Check/install uv (Python package manager) ───────────
if ! command -v uv &>/dev/null; then
  info "Installing uv..."
  curl -LsSf https://astral.sh/uv/install.sh | sh
  export PATH="$HOME/.local/bin:$PATH"
fi
info "uv $(uv --version 2>/dev/null | grep -oE '[0-9]+\.[0-9]+')"

# ─── 4. Create venv + install deps (per backend) ────────────
echo ""
if [ "$BACKEND" = "mlx" ]; then
  info "Creating Python 3.13 environment (MLX)..."
  cd engine
  if [ ! -d ".venv" ]; then
    uv venv .venv --python 3.13 2>/dev/null || {
      info "Downloading Python 3.13 via uv..."
      uv venv .venv --python 3.13
    }
  fi
  info "Installing dependencies (mlx-audio, ~2 min)..."
  uv pip install -p .venv/bin/python -r requirements.txt --quiet
  info "Python environment ready"
  cd "$ROOT"
else
  # PyTorch path: venv at repo root, Python 3.12 (same layout as Windows setup.bat)
  info "Creating Python 3.12 environment (PyTorch)..."
  if [ ! -d ".venv" ]; then
    uv venv .venv --python 3.12 2>/dev/null || {
      info "Downloading Python 3.12 via uv..."
      uv venv .venv --python 3.12
    }
  fi
  info "Installing dependencies (PyTorch, qwen-tts, ~2-5 min)..."
  uv pip install -p .venv/bin/python -r requirements_torch.txt --quiet
  info "Python environment ready"
  # GPU hint
  if command -v nvidia-smi &>/dev/null; then
    info "NVIDIA GPU detected — CUDA acceleration will be used"
  else
    warn "No NVIDIA GPU detected — synthesis will run on CPU (slower)"
  fi
fi

# ─── 5. Models ───────────────────────────────────────────────
if [ "$BACKEND" = "mlx" ]; then
  # Download mlx-community 8-bit weights now (curl, resumable, mirror-aware)
  download_model() {
    local MODEL_NAME="$1"   # e.g. Qwen3-TTS-12Hz-1.7B-Base-8bit
    local MODEL_DIR="engine/models/$MODEL_NAME"
    # HF_BASE can point to a mirror for regions with poor connectivity, e.g.
    #   HF_BASE=https://hf-mirror.com ./setup.sh
    local HF_HOST="${HF_BASE:-https://huggingface.co}"
    local URL_BASE="$HF_HOST/mlx-community/$MODEL_NAME/resolve/main"

    if [ -f "$MODEL_DIR/model.safetensors" ] && [ $(stat -f%z "$MODEL_DIR/model.safetensors" 2>/dev/null || echo 0) -gt 2000000000 ]; then
      info "$MODEL_NAME already exists (skipping)"
      return 0
    fi

    echo ""
    info "Downloading $MODEL_NAME (~3.1GB)..."
    warn "This may take 5-15 min depending on your connection"

    mkdir -p "$MODEL_DIR"

    # Main weights (resumable, 20 retries)
    curl -sSL -C - --retry 20 --retry-all-errors --retry-delay 3 \
      -o "$MODEL_DIR/model.safetensors" "$URL_BASE/model.safetensors" \
      || { warn "$MODEL_NAME download failed"; return 1; }

    # Supporting files
    for f in config.json generation_config.json preprocessor_config.json \
             tokenizer_config.json vocab.json merges.txt model.safetensors.index.json; do
      curl -sSL --retry 5 -o "$MODEL_DIR/$f" "$URL_BASE/$f" \
        2>/dev/null || warn "Optional file $f not downloaded"
    done

    # Speech tokenizer
    mkdir -p "$MODEL_DIR/speech_tokenizer"
    for f in config.json special_tokens_map.json tokenizer.json tokenizer_config.json; do
      curl -sSL --retry 5 -o "$MODEL_DIR/speech_tokenizer/$f" "$URL_BASE/speech_tokenizer/$f" \
        2>/dev/null || true
    done
    curl -sSL --retry 10 -o "$MODEL_DIR/speech_tokenizer/model.safetensors" \
      "$URL_BASE/speech_tokenizer/model.safetensors" \
      2>/dev/null || true

    info "Downloaded: $(du -sh "$MODEL_DIR" | cut -f1)"
  }

  # 5a. Base model (required — voice cloning)
  download_model "Qwen3-TTS-12Hz-1.7B-Base-8bit" || fail "Base model is required"

  # 5b. CustomVoice model (optional — preset voices)
  if [ "$INCLUDE_PRESET" = "1" ] || [ "$VOICE_MODEL" = "custom" ]; then
    download_model "Qwen3-TTS-12Hz-1.7B-CustomVoice-8bit" || warn "CustomVoice model failed (preset voices won't work, clone mode still OK)"
  else
    echo ""
    info "Preset voice model (CustomVoice) not included by default."
    info "To enable preset voices: INCLUDE_PRESET=1 ./setup.sh"
  fi
else
  # PyTorch path: full-precision weights (~7GB) download automatically on
  # first synthesis via qwen-tts (respects HF_ENDPOINT).
  echo ""
  info "Model (Qwen3-TTS 1.7B, ~7GB) downloads automatically on first use."
  if [ -z "$HF_ENDPOINT" ]; then
    info "Slow/timeout on first use? Use a mirror:"
    info "  export HF_ENDPOINT=https://hf-mirror.com"
  fi
fi

# ─── 6. Check for voice sample ──────────────────────────────
echo ""
SAMPLE=""
for f in voice/*.m4a voice/*.wav voice/*.mp3; do
  [ -f "$f" ] && SAMPLE="$f" && break
done

if [ -z "$SAMPLE" ]; then
  warn "No voice sample found in voice/ directory"
  echo ""
  echo "  ┌────────────────────────────────────────────────────┐"
  echo "  │  🎙️  Record your voice (20-40 seconds)           │"
  echo "  │                                                    │"
  echo "  │  1. Open Voice Memos (or any recorder)             │"
  echo "  │  2. Read any text naturally, 20-40 seconds         │"
  echo "  │  3. Save as voice/sample.m4a                       │"
  echo "  │                                                    │"
  echo "  │  Tips: quiet room, phone 1 fist from mouth,       │"
  echo "  │  normal speed, no background music                 │"
  echo "  └────────────────────────────────────────────────────┘"
  echo ""
  warn "After adding your voice sample, run: ./voice.sh \"hello\""
  echo ""
  info "Setup complete! (Voice sample pending)"
  exit 0
fi

# ─── 7. Run test ────────────────────────────────────────────
info "Voice sample found: $SAMPLE"
if [ "$BACKEND" = "torch" ]; then
  # Skip live test: it would trigger the full ~7GB model download
  info "Setup complete! First run downloads the model (~7GB):"
  info "  ./voice.sh \"hello\""
  exit 0
fi

info "Running test synthesis..."
echo ""

chmod +x voice.sh
./voice.sh "Hello, this is my cloned voice. Setup is complete." 2>&1 | tail -5

echo ""
info "═══════════════════════════════════════════"
info "  Setup complete! You're ready to go."
info "  Usage: ./voice.sh \"any text to speak\""
info "═══════════════════════════════════════════"
