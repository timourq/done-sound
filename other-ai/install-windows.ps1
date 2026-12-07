# Installs the done sound for Claude Code, Cursor, OpenAI Codex CLI and Gemini CLI on Windows.
# Only tools that are present (their config folder exists) are set up.
# Existing settings are kept (a .bak copy is made); running it again changes nothing.
#
#   powershell -NoProfile -ExecutionPolicy Bypass -File other-ai\install-windows.ps1
param([string]$HomeDir = $env:USERPROFILE)

$ErrorActionPreference = 'Stop'
$enc = New-Object System.Text.UTF8Encoding($false)

# 1. Sound + player in ~/.done-sound
$repo = Split-Path $PSScriptRoot -Parent
$dest = Join-Path $HomeDir '.done-sound'
New-Item -ItemType Directory -Force $dest | Out-Null
Copy-Item (Join-Path $repo 'sounds\done.mp3') (Join-Path $dest 'done.mp3') -Force
Copy-Item (Join-Path $PSScriptRoot 'play.ps1') (Join-Path $dest 'play.ps1') -Force
$player = Join-Path $dest 'play.ps1'
$cmd = "powershell.exe -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File `"$player`""

function Read-Json([string]$path) {
    if (Test-Path $path) {
        $raw = [IO.File]::ReadAllText($path)
        if ($raw.Trim()) { return ($raw | ConvertFrom-Json) }
    }
    return (New-Object PSObject)
}
function Save-Json([string]$path, $obj) {
    if (Test-Path $path) { Copy-Item $path "$path.bak" -Force }
    [IO.File]::WriteAllText($path, ($obj | ConvertTo-Json -Depth 50), $enc)
}
function Add-HookEntry($obj, [string]$event, $entry) {
    # Appends $entry to $obj.hooks.<event> unless done-sound is already there.
    if (-not $obj.PSObject.Properties['hooks']) {
        $obj | Add-Member -NotePropertyName hooks -NotePropertyValue (New-Object PSObject)
    }
    $existing = @()
    if ($obj.hooks.PSObject.Properties[$event]) { $existing = @($obj.hooks.$event) }
    if (($existing | ConvertTo-Json -Depth 20 -Compress) -match '\.done-sound') { return $false }
    $list = @($existing) + $entry
    if ($obj.hooks.PSObject.Properties[$event]) { $obj.hooks.$event = $list }
    else { $obj.hooks | Add-Member -NotePropertyName $event -NotePropertyValue $list }
    return $true
}

$report = @()

# 2. Claude Code: ~/.claude/settings.json -> hooks.Stop
#    (skipped when the done-sound plugin is installed, so the sound does not play twice)
$dir = Join-Path $HomeDir '.claude'
if (-not (Test-Path $dir)) { $report += 'Claude Code: not found, skipped' }
else {
    $path = Join-Path $dir 'settings.json'
    try {
        $j = Read-Json $path
        $plugin = $false
        if ($j.PSObject.Properties['enabledPlugins']) {
            foreach ($p in $j.enabledPlugins.PSObject.Properties) {
                if ($p.Name -like 'done-sound@*' -and $p.Value -eq $true) { $plugin = $true }
            }
        }
        $existing = ''
        if ($j.PSObject.Properties['hooks'] -and $j.hooks.PSObject.Properties['Stop']) {
            $existing = @($j.hooks.Stop) | ConvertTo-Json -Depth 20 -Compress
        }
        if ($plugin) { $report += 'Claude Code: the done-sound plugin is already installed, nothing to add' }
        elseif ($existing -match 'play-done\.ps1') { $report += 'Claude Code: already has a done-sound hook' }
        else {
            $entry = [pscustomobject]@{
                hooks = @([pscustomobject]@{
                    type    = 'command'
                    command = 'powershell.exe'
                    args    = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-WindowStyle', 'Hidden', '-File', $player)
                    async   = $true
                    timeout = 30
                })
            }
            if (Add-HookEntry $j 'Stop' $entry) {
                Save-Json $path $j; $report += "Claude Code: installed ($path)"
            } else { $report += 'Claude Code: already installed' }
        }
    } catch { $report += "Claude Code: $path is not valid JSON, left unchanged" }
}

# 3. Cursor: ~/.cursor/hooks.json -> hooks.stop
$dir = Join-Path $HomeDir '.cursor'
if (-not (Test-Path $dir)) { $report += 'Cursor:     not found, skipped' }
else {
    $path = Join-Path $dir 'hooks.json'
    try {
        $j = Read-Json $path
        if (-not $j.PSObject.Properties['version']) { $j | Add-Member -NotePropertyName version -NotePropertyValue 1 }
        if (Add-HookEntry $j 'stop' ([pscustomobject]@{ command = $cmd })) {
            Save-Json $path $j; $report += "Cursor:     installed ($path)"
        } else { $report += 'Cursor:     already installed' }
    } catch { $report += "Cursor:     $path is not valid JSON, left unchanged" }
}

# 4. Gemini CLI: ~/.gemini/settings.json -> hooks.AfterAgent
$dir = Join-Path $HomeDir '.gemini'
if (-not (Test-Path $dir)) { $report += 'Gemini CLI: not found, skipped' }
else {
    $path = Join-Path $dir 'settings.json'
    try {
        $j = Read-Json $path
        $entry = [pscustomobject]@{
            matcher = '*'
            hooks   = @([pscustomobject]@{ name = 'done-sound'; type = 'command'; command = $cmd })
        }
        if (Add-HookEntry $j 'AfterAgent' $entry) {
            Save-Json $path $j; $report += "Gemini CLI: installed ($path)"
        } else { $report += 'Gemini CLI: already installed' }
        if ($j.PSObject.Properties['hooksConfig'] -and $j.hooksConfig.enabled -eq $false) {
            $report += '            note: hooks are turned off in Gemini (hooksConfig.enabled = false)'
        }
    } catch { $report += "Gemini CLI: $path could not be read as JSON (comments?), left unchanged" }
}

# 5. Codex CLI: ~/.codex/config.toml -> notify
$dir = Join-Path $HomeDir '.codex'
if (-not (Test-Path $dir)) { $report += 'Codex CLI:  not found, skipped' }
else {
    $path = Join-Path $dir 'config.toml'
    $raw = ''
    if (Test-Path $path) { $raw = [IO.File]::ReadAllText($path) }
    $line = "notify = ['powershell.exe', '-NoProfile', '-ExecutionPolicy', 'Bypass', '-WindowStyle', 'Hidden', '-File', '$player']"
    if ($raw -match '\.done-sound') { $report += 'Codex CLI:  already installed' }
    elseif ($raw -match '(?m)^\s*notify\s*=') {
        $report += 'Codex CLI:  config.toml already has a notify command, left unchanged. To use done-sound instead, replace it with:'
        $report += "            $line"
    } else {
        if (Test-Path $path) { Copy-Item $path "$path.bak" -Force }
        # notify is a top-level key, so it goes before any [table].
        $new = "# done-sound: play a sound when Codex finishes a turn`n$line`n`n" + $raw
        [IO.File]::WriteAllText($path, $new, $enc)
        $report += "Codex CLI:  installed ($path)"
    }
}

$report
'Restart the tools that were set up so they load the new settings.'
