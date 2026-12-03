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

# ─── 6. Download models ──────────────────────────────────────
# Function to download a model from HuggingFace
download_model() {
  local MODEL_NAME="$1"   # e.g. Qwen3-TTS-12Hz-1.7B-Base-8bit
  local MODEL_DIR="engine/models/$MODEL_NAME"
  local HF_BASE="https://huggingface.co/mlx-community/$MODEL_NAME/resolve/main"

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
    -o "$MODEL_DIR/model.safetensors" "$HF_BASE/model.safetensors" \
    || { warn "$MODEL_NAME download failed"; return 1; }

  # Supporting files
  for f in config.json generation_config.json preprocessor_config.json \
           tokenizer_config.json vocab.json merges.txt model.safetensors.index.json; do
    curl -sSL --retry 5 -o "$MODEL_DIR/$f" "$HF_BASE/$f" \
      2>/dev/null || warn "Optional file $f not downloaded"
  done

  # Speech tokenizer
  mkdir -p "$MODEL_DIR/speech_tokenizer"
  for f in config.json special_tokens_map.json tokenizer.json tokenizer_config.json; do
    curl -sSL --retry 5 -o "$MODEL_DIR/speech_tokenizer/$f" "$HF_BASE/speech_tokenizer/$f" \
      2>/dev/null || true
  done
  curl -sSL --retry 10 -o "$MODEL_DIR/speech_tokenizer/model.safetensors" \
    "$HF_BASE/speech_tokenizer/model.safetensors" \
    2>/dev/null || true

  info "Downloaded: $(du -sh "$MODEL_DIR" | cut -f1)"
}

# 6a. Base model (required — voice cloning)
download_model "Qwen3-TTS-12Hz-1.7B-Base-8bit" || fail "Base model is required"

# 6b. CustomVoice model (optional — preset voices)
if [ "$INCLUDE_PRESET" = "1" ] || [ "$VOICE_MODEL" = "custom" ]; then
  download_model "Qwen3-TTS-12Hz-1.7B-CustomVoice-8bit" || warn "CustomVoice model failed (preset voices won't work, clone mode still OK)"
else
  echo ""
  info "Preset voice model (CustomVoice) not included by default."
  info "To enable preset voices: INCLUDE_PRESET=1 ./setup.sh"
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
