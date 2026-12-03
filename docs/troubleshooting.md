# Troubleshooting

## Model download fails / hangs

**Problem**: HuggingFace download stops at the same byte offset or corrupts on resume.

**Fix**: Use direct `curl` with retries (setup.sh already does this), but if it still fails:

```bash
# Set proxy if behind firewall
export HTTPS_PROXY=http://127.0.0.1:7897  # your proxy port

# Or use a mirror
export HF_ENDPOINT=https://hf-mirror.com

# Manual download with resume
curl -L -C - --retry 30 --retry-all-errors \
  -o engine/models/Qwen3-TTS-12Hz-1.7B-Base-8bit/model.safetensors \
  "https://huggingface.co/mlx-community/Qwen3-TTS-12Hz-1.7B-Base-8bit/resolve/main/model.safetensors"
```

**Verify integrity**: File should be exactly 2,417,320,525 bytes.

---

## Out of memory during synthesis

**Problem**: Peak memory > 6GB, system freezes or swap-thrashes.

**Fix**:
1. Close browsers and other memory-heavy apps
2. For long scripts (>2 min), split into chunks:
   ```bash
   ./voice.sh "First paragraph..."
   ./voice.sh "Second paragraph..."
   # Then concatenate:
   ffmpeg -i "concat:outputs/audio_000.wav|outputs/audio_001.wav" -acodec copy combined.wav
   ```
3. Use the 0.6B model instead (lower quality, less RAM):
   ```bash
   # Edit scripts/clone_voice.py, change model path to:
   # Qwen3-TTS-12Hz-0.6B-Base-8bit
   ```

---

## Cloned voice sounds robotic / unnatural

**Causes and fixes**:

| Cause | Fix |
|-------|-----|
| Sample too short (<15s) | Record 20-40 seconds |
| Background noise in sample | Re-record in a quieter room |
| Monotone reading | Read with natural expression |
| Wrong sample format | Use .m4a or .wav, not .amr |

**Best practice sample script** (30 seconds):
> "Hello, welcome to my channel. Today I want to share something interesting with you. Over the past year, technology has changed how we work and live. In the next few minutes, I'll walk you through my thoughts and observations. I hope you find this helpful."

---

## Python version conflict

**Problem**: `audioop-lts requires Python >=3.13`

**Fix**: setup.sh uses `uv venv --python 3.13` which automatically downloads Python 3.13 if not present. If it fails:

```bash
# Install Python 3.13 via uv
uv python install 3.13

# Or manually create venv
cd engine
uv venv .venv --python 3.13
uv pip install -p .venv/bin/python -r requirements.txt
```

---

## Voice sample conversion fails

**Problem**: ffmpeg error when converting .m4a to .wav

**Fix**:
```bash
# Check ffmpeg is installed
brew install ffmpeg

# Manual conversion
ffmpeg -i voice/sample.m4a -ar 24000 -ac 1 -c:a pcm_s16le voice/_work.wav
```

---

## Works but output is silent

**Check**:
1. System volume / audio output device
2. Try playing the wav file directly:
   ```bash
   afplay outputs/audio_000.wav
   ```
3. If file exists but is 0 bytes, the model didn't generate — check console for errors
