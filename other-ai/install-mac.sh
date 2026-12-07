#!/bin/sh
# Installs the done sound for Claude Code, Cursor, OpenAI Codex CLI and Gemini CLI on macOS.
# Only tools that are present (their config folder exists) are set up.
# Existing settings are kept (a .bak copy is made); running it again changes nothing.
#
#   sh other-ai/install-mac.sh
set -e

here="$(cd "$(dirname "$0")" && pwd)"
repo="$(dirname "$here")"
home="${DONE_SOUND_HOME:-$HOME}"

# 1. Sound + player in ~/.done-sound
dest="$home/.done-sound"
mkdir -p "$dest"
cp "$repo/sounds/done.mp3" "$dest/done.mp3"
cp "$here/play.sh" "$dest/play.sh"
chmod +x "$dest/play.sh"
player="$dest/play.sh"
cmd="/bin/sh \"$player\""

merge() { # kind file
  osascript -l JavaScript "$here/merge-json.js" "$1" "$2" "$cmd"
}

# 2. Claude Code: ~/.claude/settings.json -> hooks.Stop
#    (skipped when the done-sound plugin is installed, so the sound does not play twice)
if [ -d "$home/.claude" ]; then
  f="$home/.claude/settings.json"
  case "$(merge claude "$f")" in
    added)  echo "Claude Code: installed ($f)" ;;
    exists) echo "Claude Code: already installed" ;;
    plugin) echo "Claude Code: the done-sound plugin is already installed, nothing to add" ;;
    *)      echo "Claude Code: $f is not valid JSON, left unchanged" ;;
  esac
else
  echo "Claude Code: not found, skipped"
fi

# 3. Cursor: ~/.cursor/hooks.json -> hooks.stop
if [ -d "$home/.cursor" ]; then
  f="$home/.cursor/hooks.json"
  case "$(merge cursor "$f")" in
    added)  echo "Cursor:     installed ($f)" ;;
    exists) echo "Cursor:     already installed" ;;
    *)      echo "Cursor:     $f is not valid JSON, left unchanged" ;;
  esac
else
  echo "Cursor:     not found, skipped"
fi

# 4. Gemini CLI: ~/.gemini/settings.json -> hooks.AfterAgent
if [ -d "$home/.gemini" ]; then
  f="$home/.gemini/settings.json"
  case "$(merge gemini "$f")" in
    added)  echo "Gemini CLI: installed ($f)" ;;
    exists) echo "Gemini CLI: already installed" ;;
    *)      echo "Gemini CLI: $f could not be read as JSON (comments?), left unchanged" ;;
  esac
else
  echo "Gemini CLI: not found, skipped"
fi

# 5. Codex CLI: ~/.codex/config.toml -> notify
if [ -d "$home/.codex" ]; then
  f="$home/.codex/config.toml"
  line="notify = [\"/bin/sh\", \"$player\"]"
  if [ -f "$f" ] && grep -q '\.done-sound' "$f"; then
    echo "Codex CLI:  already installed"
  elif [ -f "$f" ] && grep -Eq '^[[:space:]]*notify[[:space:]]*=' "$f"; then
    echo "Codex CLI:  config.toml already has a notify command, left unchanged. To use done-sound instead, replace it with:"
    echo "            $line"
  else
    tmp="$(mktemp)"
    { echo "# done-sound: play a sound when Codex finishes a turn"; echo "$line"; echo; } > "$tmp"
    if [ -f "$f" ]; then cp "$f" "$f.bak"; cat "$f" >> "$tmp"; fi
    mv "$tmp" "$f"
    echo "Codex CLI:  installed ($f)"
  fi
else
  echo "Codex CLI:  not found, skipped"
fi

echo "Restart the tools that were set up so they load the new settings."
