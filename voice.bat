@echo off
REM Voice Studio — Synthesize speech in your cloned voice (Windows)
REM Usage: voice.bat "text to speak"
setlocal

if not exist ".venv\Scripts\python.exe" (
    echo [ERROR] Not set up. Run: setup.bat
    pause
    exit /b 1
)

if "%~1"=="" (
    echo Usage: voice.bat "text to speak"
    echo Example: voice.bat "Hello, this is my cloned voice."
    pause
    exit /b 1
)

set PYTHONIOENCODING=utf-8
.venv\Scripts\python scripts\clone_voice.py "%~1"
