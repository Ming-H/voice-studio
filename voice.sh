#!/bin/bash
# Voice Studio — Synthesize speech (macOS)
# Usage:
#   ./voice.sh "text"                          # Clone mode (your voice)
#   ./voice.sh "text" --model 0.6b             # Lighter model
#   ./voice.sh "text" --mode preset --voice chelsie  # Preset voice
#   VOICE_MODEL=0.6b ./voice.sh "text"         # Via env var
set -e
cd "$(dirname "$0")"

if [ ! -d "engine/.venv" ]; then
  echo "❌ Not set up. Run: ./setup.sh"
  exit 1
fi

if [ ! -d "engine/models" ]; then
  echo "❌ No models found. Run: ./setup.sh"
  exit 1
fi

# Check if preset mode (skip voice sample check)
if echo "$@" | grep -q "preset"; then
  # Preset mode: no voice sample needed
  ENGINE_PY="engine/.venv/bin/python"
  PYTHONPATH="$(dirname $0)/scripts" $ENGINE_PY -c "
import sys; sys.path.insert(0, 'scripts')
from clone_voice import main; main()" "$@"
  exit 0
fi

# Clone mode: check voice sample
SAMPLE=$(ls voice/*.m4a voice/*.wav voice/*.mp3 2>/dev/null | head -1)
if [ -z "$SAMPLE" ]; then
  echo "❌ No voice sample in voice/. Record 20-40s → voice/sample.m4a"
  echo "   Or use preset mode: ./voice.sh \"text\" --mode preset --voice chelsie"
  exit 1
fi

ENGINE_PY="engine/.venv/bin/python"
PYTHONPATH="$(dirname $0)/scripts" $ENGINE_PY -c "
import sys; sys.path.insert(0, 'scripts')
from clone_voice import main; main()" "$@"
