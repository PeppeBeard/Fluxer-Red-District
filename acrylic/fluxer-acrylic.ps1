<#  fluxer-acrylic.ps1 — give Fluxer the same Windows acrylic ARGUS uses.
    Mirrors ARGUS's apply_glass:
      DwmExtendFrameIntoClientArea(-1), dark title bar (attr 20),
      DWMWA_SYSTEMBACKDROP_TYPE (38) = 3 (acrylic); pre-22H2 fallback =
      SetWindowCompositionAttribute legacy acrylic accent.
    Needs: Fluxer running, Settings > Allow Transparency ON, Windows
    "Transparency effects" ON. Re-run after each Fluxer restart.
    Undo: just restart Fluxer.  Run:  powershell -ExecutionPolicy Bypass -File .\fluxer-acrylic.ps1
    -Light : skip Windows 11's own (dark, heavy) acrylic material and use the
             legacy acrylic blur with a tint you choose. -Tint 0-255 sets its
             darkness (default 40 = mostly see-through, still frosted).
#>
param([switch]$Light, [ValidateRange(0,255)][int]$Tint = 40)
Add-Type @"
using System;
using System.Text;
using System.Runtime.InteropServices;
public static class Glass {
  [StructLayout(LayoutKind.Sequential)] public struct MARGINS { public int l, r, t, b; }
  [StructLayout(LayoutKind.Sequential)] public struct ACCENT { public int state, flags; public uint color; public int anim; }
  [StructLayout(LayoutKind.Sequential)] public struct WCAD { public int attr; public IntPtr data; public IntPtr size; }
  public delegate bool EnumProc(IntPtr h, IntPtr p);
  [DllImport("user32.dll")] public static extern bool EnumWindows(EnumProc cb, IntPtr p);
  [DllImport("user32.dll")] public static extern uint GetWindowThreadProcessId(IntPtr h, out uint pid);
  [DllImport("user32.dll")] public static extern bool IsWindowVisible(IntPtr h);
  [DllImport("user32.dll", CharSet=CharSet.Unicode)] public static extern int GetClassName(IntPtr h, StringBuilder s, int n);
  [DllImport("user32.dll")] public static extern int GetWindowLong(IntPtr h, int i);
  [DllImport("user32.dll")] public static extern int SetWindowLong(IntPtr h, int i, int v);
  [DllImport("user32.dll")] public static extern bool SetWindowCompositionAttribute(IntPtr h, ref WCAD d);
  [DllImport("dwmapi.dll")] public static extern int DwmExtendFrameIntoClientArea(IntPtr h, ref MARGINS m);
  [DllImport("dwmapi.dll")] public static extern int DwmSetWindowAttribute(IntPtr h, int a, ref int v, int s);
}
"@

$pids = @(Get-Process -Name fluxer, Fluxer -ErrorAction SilentlyContinue | ForEach-Object Id)
if (-not $pids) { Write-Host "Fluxer isn't running. Start it, then run this again." -ForegroundColor Yellow; exit 1 }

$targets = New-Object System.Collections.Generic.List[IntPtr]
[Glass]::EnumWindows({ param($h, $p)
    $wpid = 0; [void][Glass]::GetWindowThreadProcessId($h, [ref]$wpid)
    if ($pids -contains [int]$wpid -and [Glass]::IsWindowVisible($h)) {
        $sb = New-Object System.Text.StringBuilder 256
        [void][Glass]::GetClassName($h, $sb, 256)
        if ($sb.ToString() -like 'Chrome_WidgetWin_*') { $targets.Add($h) }
    }
    return $true }, [IntPtr]::Zero) | Out-Null

if ($targets.Count -eq 0) { Write-Host "Found Fluxer but no visible window." -ForegroundColor Yellow; exit 1 }

$build = [int](Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion').CurrentBuild
foreach ($h in $targets) {
    $st = [Glass]::GetWindowLong($h, -20)
    [void][Glass]::SetWindowLong($h, -20, ($st -band (-bnot 0x00080000)))   # no WS_EX_LAYERED
    $m = New-Object Glass+MARGINS; $m.l = -1; $m.r = -1; $m.t = -1; $m.b = -1
    [void][Glass]::DwmExtendFrameIntoClientArea($h, [ref]$m)
    $dark = 1; $attr = if ($build -ge 18985) { 20 } else { 19 }
    [void][Glass]::DwmSetWindowAttribute($h, $attr, [ref]$dark, 4)
    $bd = if ($Light) { 1 } else { 3 }     # 1 = none (accent draws instead), 3 = acrylic
    $hr = [Glass]::DwmSetWindowAttribute($h, 38, [ref]$bd, 4)
    $how = "DWM system backdrop"
    if ($Light -or $hr -ne 0) {
        $how = "legacy acrylic accent, tint $Tint"
        $acc = New-Object Glass+ACCENT; $acc.state = 4; $acc.flags = 2; $acc.color = [uint32](([uint32]$Tint -shl 24) -bor 0x0A0608); $acc.anim = 0
        $size = [Runtime.InteropServices.Marshal]::SizeOf($acc)
        $ptr = [Runtime.InteropServices.Marshal]::AllocHGlobal($size)
        [Runtime.InteropServices.Marshal]::StructureToPtr($acc, $ptr, $false)
        $d = New-Object Glass+WCAD; $d.attr = 19; $d.data = $ptr; $d.size = [IntPtr]$size
        if (-not [Glass]::SetWindowCompositionAttribute($h, [ref]$d)) { $how += " FAILED" }
        [Runtime.InteropServices.Marshal]::FreeHGlobal($ptr)
    }
    Write-Host ("Fluxer window 0x{0:X}: acrylic via {1} (hr=0x{2:X8})" -f $h.ToInt64(), $how, $hr) -ForegroundColor Magenta
}
