
@echo off
setlocal

set /p "source=Source video: "
set "source=%source:"=%"

if not defined source (
    echo Error: No source video specified.
    pause
    exit /b
)

if not exist "%source%" (
    echo Error: Source video not found.
    pause
    exit /b
)

powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0video_progress.ps1" -Source "%source%"

pause
