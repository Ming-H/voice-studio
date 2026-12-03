#!/bin/bash
# Voice Studio — One-command setup
# Clones your voice locally using Qwen3-TTS, no API, no cloud, fully offline.
#
# Usage: ./setup.sh
# Requires: macOS Apple Silicon (M1/M2/M3/M4) + Homebrew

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

# ─── 1. Check platform ──────────────────────────────────────
ARCH=$(uname -m)
if [[ "$ARCH" != "arm64" ]]; then
  fail "This tool requires Apple Silicon (M1/M2/M3/M4). Current: $ARCH"
fi
info "Apple Silicon detected"

# ─── 2. Check Homebrew ──────────────────────────────────────
if ! command -v brew &>/dev/null; then
  warn "Homebrew not found. Installing..."
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)" \
    || fail "Homebrew installation failed"
fi
info "Homebrew OK"

# ─── 3. Check ffmpeg ────────────────────────────────────────
if ! command -v ffmpeg &>/dev/null; then
  info "Installing ffmpeg..."
  brew install ffmpeg || fail "ffmpeg installation failed"
fi
info "ffmpeg $(ffmpeg -version 2>/dev/null | head -1 | grep -oE '[0-9]+\.[0-9]+')"

# ─── 4. Check/install uv (Python package manager) ───────────
if ! command -v uv &>/dev/null; then
  info "Installing uv..."
  curl -LsSf https://astral.sh/uv/install.sh | sh
  export PATH="$HOME/.local/bin:$PATH"
fi
info "uv $(uv --version 2>/dev/null | grep -oE '[0-9]+\.[0-9]+')"

# ─── 5. Create Python 3.13 venv + install deps ──────────────
echo ""
info "Creating Python 3.13 environment..."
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

# ─── 6. Download model (3.1GB) ──────────────────────────────
MODEL_DIR="engine/models/Qwen3-TTS-12Hz-1.7B-Base-8bit"
MODEL_FILE="$MODEL_DIR/model.safetensors"
MODEL_URL="https://huggingface.co/mlx-community/Qwen3-TTS-12Hz-1.7B-Base-8bit/resolve/main/model.safetensors"

if [ -f "$MODEL_FILE" ] && [ $(stat -f%z "$MODEL_FILE" 2>/dev/null || echo 0) -gt 2000000000 ]; then
  info "Model already exists (skipping download)"
else
  echo ""
  info "Downloading Qwen3-TTS model (~3.1GB)..."
  warn "This may take 5-15 min depending on your connection"
  warn "If download fails, try: export HTTPS_PROXY=your_proxy && ./setup.sh"

  mkdir -p "$MODEL_DIR"

  # Download main weights with curl (resumable, 20 retries)
  curl -sSL -C - --retry 20 --retry-all-errors --retry-delay 3 \
    -o "$MODEL_FILE" "$MODEL_URL" \
    || fail "Model download failed. Check your network or set HTTPS_PROXY"

  # Download supporting files (config, tokenizer, etc.)
  for f in config.json generation_config.json preprocessor_config.json \
           tokenizer_config.json vocab.json merges.txt model.safetensors.index.json; do
    curl -sSL --retry 5 -o "$MODEL_DIR/$f" \
      "https://huggingface.co/mlx-community/Qwen3-TTS-12Hz-1.7B-Base-8bit/resolve/main/$f" \
      2>/dev/null || warn "Optional file $f not downloaded (may still work)"
  done

  # Download speech tokenizer
  mkdir -p "$MODEL_DIR/speech_tokenizer"
  for f in config.json special_tokens_map.json tokenizer.json tokenizer_config.json; do
    curl -sSL --retry 5 -o "$MODEL_DIR/speech_tokenizer/$f" \
      "https://huggingface.co/mlx-community/Qwen3-TTS-12Hz-1.7B-Base-8bit/resolve/main/speech_tokenizer/$f" \
      2>/dev/null || true
  done
  curl -sSL --retry 10 -o "$MODEL_DIR/speech_tokenizer/model.safetensors" \
    "https://huggingface.co/mlx-community/Qwen3-TTS-12Hz-1.7B-Base-8bit/resolve/main/speech_tokenizer/model.safetensors" \
    2>/dev/null || true

  info "Model downloaded: $(du -sh "$MODEL_DIR" | cut -f1)"
fi

# ─── 7. Check for voice sample ──────────────────────────────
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

# ─── 8. Run test ────────────────────────────────────────────
info "Voice sample found: $SAMPLE"
info "Running test synthesis..."
echo ""

chmod +x voice.sh
./voice.sh "Hello, this is my cloned voice. Setup is complete." 2>&1 | tail -5

echo ""
info "═══════════════════════════════════════════"
info "  Setup complete! You're ready to go."
info "  Usage: ./voice.sh \"any text to speak\""
info "═══════════════════════════════════════════"
