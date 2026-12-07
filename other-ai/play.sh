#!/bin/sh
# done-sound player for Cursor, Codex and Gemini CLI (macOS).
# Returns at once; afplay keeps playing in the background.
# Extra arguments (Codex passes one) are ignored.
f="$(cd "$(dirname "$0")" && pwd)/done.mp3"
if [ -f "$f" ]; then
  (afplay "$f" </dev/null >/dev/null 2>&1 &)
fi
echo '{}'
exit 0
