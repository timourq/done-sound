@echo off
rem Double-click to add the done sound to Claude Code, Cursor, Codex CLI and Gemini CLI.
echo Installing done-sound...
echo.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0other-ai\install-windows.ps1"
echo.
pause
