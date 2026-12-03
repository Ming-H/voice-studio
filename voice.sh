#!/bin/bash
# Voice Studio — Synthesize speech in your cloned voice
# Usage: ./voice.sh "text to speak"
set -e
cd "$(dirname "$0")"

BACKEND="mlx"  # Apple Silicon default
if [[ "$(uname -m)" != "arm64" ]]; then
  BACKEND="torch"
fi

if [ "$BACKEND" = "mlx" ]; then
  # Mac: check engine venv
  if [ ! -d "engine/.venv" ]; then
    echo "❌ Engine not set up. Run: ./setup.sh"
    exit 1
  fi
  if [ ! -d "engine/models/Qwen3-TTS-12Hz-1.7B-Base-8bit" ]; then
    echo "❌ Model not found. Run: ./setup.sh"
    exit 1
  fi
else
  # Linux: check venv
  if [ ! -d ".venv" ]; then
    echo "❌ Not set up. Run: ./setup.sh --torch"
    exit 1
  fi
fi

SAMPLE=$(ls voice/*.m4a voice/*.wav voice/*.mp3 2>/dev/null | head -1)
if [ -z "$SAMPLE" ]; then
  echo "❌ No voice sample in voice/. Record 20-40s → voice/sample.m4a"
  exit 1
fi

if [ "$BACKEND" = "mlx" ]; then
  # Use engine venv Python
  ENGINE_PY="engine/.venv/bin/python"
  PYTHONPATH="$(dirname $0)/scripts" $ENGINE_PY -c "
import sys; sys.path.insert(0, 'scripts')
from clone_voice import main; main()" "$@"
else
  # Use .venv Python (torch backend)
  .venv/bin/python scripts/clone_voice.py "$@"
fi
