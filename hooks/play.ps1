# Plays sounds/done.mp3 (next to this plugin) when Claude finishes a response.
$file = Join-Path (Split-Path $PSScriptRoot -Parent) 'sounds\done.mp3'
if (-not (Test-Path -LiteralPath $file)) { exit 0 }
Add-Type -AssemblyName PresentationCore
$p = New-Object System.Windows.Media.MediaPlayer
$p.Open([uri]$file)
$p.Volume = 0.3   # 30%; 1.0 = full volume
$p.Play()
$t = 0
while (-not $p.NaturalDuration.HasTimeSpan -and $t -lt 30) { Start-Sleep -Milliseconds 100; $t++ }
$len = 3
if ($p.NaturalDuration.HasTimeSpan) { $len = [math]::Min($p.NaturalDuration.TimeSpan.TotalSeconds, 15) }
Start-Sleep -Milliseconds ([int]($len * 1000) + 200)
$p.Close()
