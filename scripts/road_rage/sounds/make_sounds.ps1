# Road Rage: makes the banner sounds from your own files. None of them comes with the mod. Needs ffmpeg (on the PATH, or ffmpeg.exe next to this file).
# Usage: make_sounds.ps1 <folder with sounds or videos> [folder for the result]
param([string]$From = '', [string]$To = '')
if (-not $To) { $To = $PSScriptRoot }
if (-not $From -or -not (Test-Path -LiteralPath $From)) { Write-Host 'Drag a folder with sounds or videos onto make_sounds.bat.'; exit 1 }
$ffmpeg = Join-Path $PSScriptRoot 'ffmpeg.exe'
if (-not (Test-Path -LiteralPath $ffmpeg)) {
    $found = Get-Command ffmpeg -ErrorAction SilentlyContinue
    if (-not $found) { Write-Host 'ffmpeg not found. Get it from ffmpeg.org and put ffmpeg.exe next to this file.'; exit 1 }
    $ffmpeg = $found.Source
}
# Each sound: the file names it is looked for under (letters and digits only), and its longest length in seconds.
$sounds = @(
    @{ To = 'light'; Names = 'light', 'air', 'nearmiss'; Max = 2.0 },
    @{ To = 'hurt'; Names = 'hurt'; Max = 2.0 },
    @{ To = 'hit'; Names = 'hit', 'slam'; Max = 2.0 },
    @{ To = 'wrecked'; Names = 'wrecked', 'crashed'; Max = 3.0 },
    @{ To = 'takedown'; Names = , 'takedown'; Max = 2.0 }
)
$files = Get-ChildItem -LiteralPath $From -File | Where-Object { $_.Extension -in '.wav', '.mp3', '.ogg', '.flac', '.m4a', '.mp4', '.mov', '.mkv', '.webm', '.avi' }
$inv = [Globalization.CultureInfo]::InvariantCulture
$made = 0
foreach ($s in $sounds) {
    $file = $null
    foreach ($name in $s.Names) { if (-not $file) { $file = $files | Where-Object { ($_.BaseName.ToLowerInvariant() -replace '[^a-z0-9]', '') -eq $name } | Select-Object -First 1 } }
    if (-not $file) { Write-Host "$($s.To): no file ($($s.Names -join ', '))"; continue }
    # How loud it is (LUFS) and its highest peak. Very short sounds have no loudness: those go by the peak.
    $trim = "aresample=48000,silenceremove=start_periods=1:start_threshold=-38dB,atrim=0:$($s.Max.ToString('0.00', $inv))"
    $text = (& $ffmpeg -hide_banner -nostdin -nostats -t 8 -i $file.FullName -vn -af "$trim,ebur128=peak=true" -f null - 2>&1 | Out-String)
    $peaks = [regex]::Matches($text, 'Peak:\s+(-?[\d.]+) dBFS'); $louds = [regex]::Matches($text, 'I:\s+(-?[\d.]+) LUFS')
    if ($peaks.Count -eq 0) { Write-Host "$($s.To): no sound in $($file.Name)"; continue }
    $peak = [double]::Parse($peaks[$peaks.Count - 1].Groups[1].Value, $inv)
    $loud = if ($louds.Count -gt 0) { [double]::Parse($louds[$louds.Count - 1].Groups[1].Value, $inv) } else { -70 }
    $gain = if ($loud -gt -60) { [Math]::Min(-15.5 - $loud, -1 - $peak) } else { -6 - $peak }
    $gain = $gain.ToString('0.0', $inv)
    # Equally loud, without the silence in front, faded out at the end. A takedown is made four times, two semitones higher each time.
    $steps = if ($s.To -eq 'takedown') { 0, 2, 4, 6 } else { , 0 }
    $n = 0
    foreach ($step in $steps) {
        $n++
        $name = if ($steps.Count -gt 1) { "$($s.To)$n.wav" } else { "$($s.To).wav" }
        $rate = [int](48000 * [Math]::Pow(2, $step / 12))
        $fade = ($s.Max * 0.5).ToString('0.00', $inv); $max = $s.Max.ToString('0.00', $inv)
        $af = "aresample=48000,volume=${gain}dB,silenceremove=start_periods=1:start_threshold=-38dB,atrim=0:$max,afade=t=out:st=${fade}:d=${fade},areverse,silenceremove=start_periods=1:start_threshold=-55dB,areverse,asetrate=$rate,aresample=48000"
        & $ffmpeg -v error -nostdin -y -t 8 -i $file.FullName -vn -af $af -ac 2 -c:a pcm_s16le (Join-Path $To $name)
        if ($LASTEXITCODE -eq 0) { Write-Host "$name  from  $($file.Name)"; $made++ } else { Write-Host "$name failed" }
    }
}
Write-Host "$made sounds made in $To"
