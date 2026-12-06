<#  fluxer-acrylic-watch.ps1 — keeps ARGUS acrylic on Fluxer.
    Runs in the background, checks every 3 s, and re-applies
    fluxer-acrylic.ps1 whenever Fluxer starts or restarts (new window).
    Fluxer rebuilds its window a few times while booting, so one early
    shot could land on a half-built window and leave it solid grey. It
    now applies at +3 s, +8 s and +15 s after a new window shows up.
    Started at logon by install-fluxer-acrylic-autostart.ps1.
    Any args (e.g. -Light -Tint 60) are passed to fluxer-acrylic.ps1.
#>
param([switch]$Light, [ValidateRange(0,255)][int]$Tint = 40)
$apply = Join-Path $PSScriptRoot 'fluxer-acrylic.ps1'
$extra = @(); if ($Light) { $extra += '-Light'; $extra += '-Tint'; $extra += "$Tint" }
function Apply { & powershell.exe -NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File $apply @extra | Out-Null }
$seen = ''
while ($true) {
    $p = Get-Process -Name fluxer -ErrorAction SilentlyContinue | Where-Object { $_.MainWindowHandle -ne 0 }
    $key = ($p | ForEach-Object { "$($_.Id):$($_.MainWindowHandle)" }) -join ','
    if ($key -and $key -ne $seen) {
        Start-Sleep -Seconds 3; Apply
        Start-Sleep -Seconds 5; Apply
        Start-Sleep -Seconds 7; Apply
        # re-read: the handle may have changed while booting; that's fine, it is applied
        $p = Get-Process -Name fluxer -ErrorAction SilentlyContinue | Where-Object { $_.MainWindowHandle -ne 0 }
        $seen = ($p | ForEach-Object { "$($_.Id):$($_.MainWindowHandle)" }) -join ','
    } elseif (-not $key) { $seen = '' }
    Start-Sleep -Seconds 3
}
