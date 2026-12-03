@echo off
REM Voice Studio — Windows Setup
REM Clone your voice locally using Qwen3-TTS, no API, no cloud.
REM
REM Usage: setup.bat
REM Requires: Python 3.12+, ffmpeg, NVIDIA GPU (recommended) or CPU

setlocal EnableDelayedExpansion

echo.
echo  ============================================
echo   Voice Studio - Windows Setup
echo   Clone your voice, speak any text
echo  ============================================
echo.

REM ─── 1. Check Python ────────────────────────────────────────
python --version >nul 2>&1
if %errorlevel% neq 0 (
    echo [ERROR] Python not found. Install Python 3.12 from python.org
    echo         Or: winget install Python.Python.3.12
    pause
    exit /b 1
)
for /f "tokens=2" %%i in ('python --version 2^>^&1') do set PYVER=%%i
echo [OK] Python %PYVER%

REM ─── 2. Check ffmpeg ─────────────────────────────────────────
ffmpeg -version >nul 2>&1
if %errorlevel% neq 0 (
    echo [WARN] ffmpeg not found. Installing via winget...
    winget install Gyan.FFmpeg
    if !errorlevel! neq 0 (
        echo [ERROR] ffmpeg installation failed.
        echo         Install manually: https://ffmpeg.org/download.html
        pause
        exit /b 1
    )
    echo [OK] ffmpeg installed
) else (
    echo [OK] ffmpeg detected
)

REM ─── 3. Check GPU ────────────────────────────────────────────
nvidia-smi >nul 2>&1
if %errorlevel% neq 0 (
    echo [WARN] No NVIDIA GPU detected — will use CPU (slower)
    echo         For GPU acceleration, install CUDA Toolkit
) else (
    echo [OK] NVIDIA GPU detected
)

REM ─── 4. Create venv + install deps ──────────────────────────
echo.
echo [INFO] Creating Python virtual environment...
if not exist ".venv" (
    python -m venv .venv
)

echo [INFO] Installing dependencies (PyTorch, qwen-tts, ~5 min)...
.venv\Scripts\pip install -r requirements_windows.txt --quiet
if %errorlevel% neq 0 (
    echo [ERROR] Dependency installation failed.
    echo         Try: .venv\Scripts\pip install -r requirements_windows.txt
    pause
    exit /b 1
)
echo [OK] Dependencies installed

REM ─── 5. Model download (auto on first use) ───────────────────
echo.
echo [INFO] Model (Qwen3-TTS 1.7B, ~7GB) will download automatically
echo       on first use. Or download manually:
echo.
echo       .venv\Scripts\python -c "from qwen_tts import Qwen3TTSModel; m = Qwen3TTSModel.from_pretrained('Qwen/Qwen3-TTS-12Hz-1.7B-Base')"
echo.

REM ─── 6. Check for voice sample ──────────────────────────────
if not exist "voice\*.m4a" if not exist "voice\*.wav" if not exist "voice\*.mp3" (
    echo.
    echo  ┌────────────────────────────────────────────────────┐
    echo  │  Record your voice (20-40 seconds)                │
    echo  │                                                    │
    echo  │  1. Open Voice Recorder                            │
    echo  │  2. Read any text naturally, 20-40 seconds         │
    echo  │  3. Save as voice\sample.wav                       │
    echo  │                                                    │
    echo  │  Tips: quiet room, mic 1 fist away, natural pace   │
    echo  └────────────────────────────────────────────────────┘
    echo.
    echo [DONE] Setup complete! Add voice sample, then run:
    echo        voice.bat "hello"
    pause
    exit /b 0
)

echo.
echo  ============================================
echo   Setup complete!
echo   Usage: voice.bat "any text to speak"
echo  ============================================
pause
