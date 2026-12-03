@echo off
REM Voice Studio — Synthesize speech (Windows)
REM Usage:
REM   voice.bat "text"                          REM Clone mode (your voice)
REM   voice.bat "text" --model 0.6b             REM Lighter model
REM   voice.bat "text" --mode preset --voice chelsie  REM Preset voice
REM   set VOICE_MODEL=0.6b && voice.bat "text"  REM Via env var
setlocal

if not exist ".venv\Scripts\python.exe" (
    echo [ERROR] Not set up. Run: setup.bat
    pause
    exit /b 1
)

if "%~1"=="" (
    echo Usage: voice.bat "text to speak"
    echo.
    echo Examples:
    echo   voice.bat "Hello, this is my cloned voice."
    echo   voice.bat "Hello" --mode preset --voice chelsie
    echo   voice.bat "Hello" --model 0.6b
    pause
    exit /b 1
)

set PYTHONIOENCODING=utf-8
.venv\Scripts\python scripts\clone_voice.py %*
