# done-sound

A Claude Code plugin that plays a short sound every time Claude finishes a response.

Works on **Windows** (built-in Windows media player via PowerShell) and **macOS** (built-in `afplay`). No extra software needed.

## Install

At the prompt of a Claude Code session:

```
/plugin install done-sound --marketplace timourq/done-sound
```

Answer `y` to add the marketplace, then pick a scope. Or from a shell:

```
claude plugin install done-sound --marketplace timourq/done-sound
```

The sound starts in new sessions.

## Change the sound

Replace `sounds/done.mp3` in the installed plugin with any mp3/wav (keep the name).

## Remove

```
/plugin uninstall done-sound
```
