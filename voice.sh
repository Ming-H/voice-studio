#!/bin/bash
# Voice Studio — Synthesize speech in your cloned voice
# Usage: ./voice.sh "text to speak"
set -e
cd "$(dirname "$0")"

if [ ! -d "engine/.venv" ]; then
  echo "❌ Engine not set up. Run: ./setup.sh"
  exit 1
fi

if [ ! -d "engine/models/Qwen3-TTS-12Hz-1.7B-Base-8bit" ]; then
  echo "❌ Model not found. Run: ./setup.sh"
  exit 1
fi

SAMPLE=$(ls voice/*.m4a voice/*.wav voice/*.mp3 2>/dev/null | head -1)
if [ -z "$SAMPLE" ]; then
  echo "❌ No voice sample in voice/. Record 20-40s and save as voice/sample.m4a"
  exit 1
fi

engine/.venv/bin/python scripts/clone_voice.py "${1:?Usage: ./voice.sh \"text to speak\"}"
