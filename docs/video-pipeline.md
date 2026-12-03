# From Text to Video: The Full Pipeline

Voice Studio handles the **voice**. To turn that into a complete narrated video, pair it with [HyperFrames](https://github.com/heygen-com/hyperframes) — an open-source tool that renders HTML/CSS/GSAP animations into MP4.

## Architecture

```
Your text ──→ Voice Studio ──→ voiceover.wav (your cloned voice)
                                    │
                                    ▼
             HyperFrames ──→ scenes + captions + animations
                                    │
                                    ▼
                              final video.mp4
```

## Step 1: Generate voiceover

```bash
cd voice-studio
./voice.sh "Your narration script here. Keep sentences short for better pacing."
# → outputs/audio_000.wav
```

## Step 2: Install HyperFrames

```bash
# Requires Node.js >= 22.19 and ffmpeg
npx skills add heygen-com/hyperframes
```

## Step 3: Create a video project

```bash
mkdir my-video && cd my-video
npx hyperframes init film --skip-skills --skill=hyperframes
cp ../outputs/audio_000.wav film/assets/voiceover.wav
```

## Step 4: Build scenes and captions

Use the silence boundaries in your voiceover to time scenes:

```bash
# Detect sentence pauses (real timing anchors)
ffmpeg -i film/assets/voiceover.wav -af silencedetect=noise=-35dB:d=0.4 -f null - 2>&1 | grep silence_start
```

Write your `index.html` with scenes matching those boundaries, add captions, then:

```bash
npx hyperframes check    # quality gate
npx hyperframes render   # → MP4
```

## Performance reference (M1 MacBook Air 8GB)

| Metric | Value |
|--------|-------|
| Voice synthesis | ~0.5× realtime (16s clip takes ~30s) |
| Peak RAM during synthesis | 5-6 GB |
| Video render (50s, 1080p) | ~70s |
| Total cost | ¥0 (fully local) |

## Tips

- **Script pacing**: Write with natural pauses (commas, short sentences). The TTS respects punctuation for breathing.
- **Memory**: Don't run other large apps during synthesis (peak 6GB on 8GB machines).
- **Chunking**: For scripts > 3 minutes, synthesize in sentence-level chunks and concatenate with ffmpeg to avoid memory pressure.
