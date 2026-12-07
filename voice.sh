#!/bin/bash
# Voice Studio — Synthesize speech (macOS / Linux)
# Usage:
#   ./voice.sh "text"                          # Clone mode (your voice)
#   ./voice.sh "text" --model 0.6b             # Lighter model
#   ./voice.sh "text" --mode preset --voice serena  # Preset voice
#   VOICE_MODEL=0.6b ./voice.sh "text"         # Via env var
set -e
cd "$(dirname "$0")"

# Locate backend venv: engine/.venv (Apple Silicon MLX) or .venv (PyTorch)
if [ -d "engine/.venv" ]; then
  ENGINE_PY="engine/.venv/bin/python"
  # MLX backend keeps weights in engine/models
  if [ ! -d "engine/models" ]; then
    echo "❌ No models found. Run: ./setup.sh"
    exit 1
  fi
elif [ -d ".venv" ]; then
  # PyTorch backend downloads weights to the HF cache on first use
  ENGINE_PY=".venv/bin/python"
else
  echo "❌ Not set up. Run: ./setup.sh"
  exit 1
fi

# Check if preset mode (skip voice sample check)
if echo "$@" | grep -q "preset"; then
  # Preset mode: no voice sample needed
  PYTHONPATH="$(dirname $0)/scripts" $ENGINE_PY -c "
import sys; sys.path.insert(0, 'scripts')
from clone_voice import main; main()" "$@"
  exit 0
fi

# Clone mode: check voice sample
SAMPLE=$(ls voice/*.m4a voice/*.wav voice/*.mp3 2>/dev/null | head -1)
if [ -z "$SAMPLE" ]; then
  echo "❌ No voice sample in voice/. Record 20-40s → voice/sample.m4a"
  echo "   Or use preset mode: ./voice.sh \"text\" --mode preset --voice serena"
  exit 1
fi

PYTHONPATH="$(dirname $0)/scripts" $ENGINE_PY -c "
import sys; sys.path.insert(0, 'scripts')
from clone_voice import main; main()" "$@"
