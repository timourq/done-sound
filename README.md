# done-sound

Plays a short sound every time your AI coding assistant finishes a response.

Works with **Claude Code**, **Cursor**, **OpenAI Codex CLI** and **Gemini CLI**, on **Windows** (built-in Windows media player via PowerShell) and **macOS** (built-in `afplay`). No extra software needed.

## Install (one double-click)

1. Download this repository: green **Code** button → **Download ZIP**, then unzip it.
2. In the unzipped folder, double-click:
   - **Windows:** `install-windows.cmd`
   - **macOS:** `install-mac.command`
3. Restart the AI tools.

The installer finds which of the four tools are on the computer and adds the sound to each of them; it skips the ones that are not installed. It prints what it did, for example:

```
Claude Code: installed
Cursor:     installed
Gemini CLI: not found, skipped
Codex CLI:  installed
```

**If Windows warns** ("Windows protected your PC"): click **More info** → **Run anyway**.

**If macOS refuses to open the file:** right-click `install-mac.command` → **Open** → **Open**. If it says you don't have permission, open Terminal in the folder and run:

```
sh install-mac.command
```

### Or ask your AI assistant to install it

Paste this into Claude Code, Cursor, Codex or Gemini CLI (any of them can run commands on your computer):

```
Install the done-sound notification from https://github.com/timourq/done-sound for me.
1. Download the repository (git clone, or the ZIP from
   https://github.com/timourq/done-sound/archive/refs/heads/main.zip) into a temporary folder.
2. Read its README.md and other-ai/install-windows.ps1 or other-ai/install-mac.sh before running anything.
3. Run the installer for my system:
   - Windows: powershell -NoProfile -ExecutionPolicy Bypass -File other-ai\install-windows.ps1
   - macOS:   sh other-ai/install-mac.sh
4. Show me the installer's report (which tools were installed or skipped).
5. Play the sound once to check it works:
   - Windows: powershell -NoProfile -ExecutionPolicy Bypass -File "$env:USERPROFILE\.done-sound\play.ps1" -Play
   - macOS:   afplay -v 0.3 ~/.done-sound/done.mp3
6. Tell me which tools I need to restart.
Do not change any other settings.
```

### What the installer changes

| Tool | Settings file | Event |
| --- | --- | --- |
| Claude Code | `~/.claude/settings.json` | `Stop` |
| Cursor | `~/.cursor/hooks.json` | `stop` |
| Codex CLI | `~/.codex/config.toml` | `notify` |
| Gemini CLI | `~/.gemini/settings.json` | `AfterAgent` |

- The sound and the player are copied to `~/.done-sound/`.
- Existing settings are kept; each changed file gets a `.bak` copy first.
- Running the installer again changes nothing.
- Claude Code is skipped if the done-sound plugin (below) is already installed, so the sound does not play twice.
- If Codex already has a `notify` command, the installer leaves it alone and prints the line to use instead.
- If a tool is installed later, run the installer again.

To remove it: delete the `done-sound` entry from the settings files above (the `notify` line in Codex) and the `~/.done-sound` folder.

## Claude Code only: install as a plugin

Instead of the installer, Claude Code users can install the plugin. At the prompt of a Claude Code session:

```
/plugin install done-sound --marketplace timourq/done-sound
```

Answer `y` to add the marketplace, then pick a scope. Or from a shell:

```
claude plugin install done-sound --marketplace timourq/done-sound
```

The sound starts in new sessions. To remove it: `/plugin uninstall done-sound`. Use either the plugin or the installer for Claude Code, not both.

## Change the sound or the volume

Replace `done.mp3` (keep the name) in `~/.done-sound/`, and in the installed plugin under `sounds/` if you use the plugin.

The sound plays at 30% volume. To change it, edit the number (`0.3` = 30%, `1` = full volume):

- Windows: `$p.Volume = 0.3` in `~/.done-sound/play.ps1` (plugin: `hooks/play.ps1`)
- macOS: `afplay -v 0.3` in `~/.done-sound/play.sh` (plugin: `hooks/hooks.json`)

## Not supported

Linux, and chat apps in the browser or on the phone (claude.ai, ChatGPT, Gemini): they cannot run commands on your computer.
