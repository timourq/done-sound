#!/bin/sh
# Double-click to add the done sound to Claude Code, Cursor, Codex CLI and Gemini CLI.
cd "$(dirname "$0")" || exit 1
echo "Installing done-sound..."
echo
sh other-ai/install-mac.sh
echo
printf "Done. Press Enter to close this window."
read -r _
