# Screenshots: capture the MAC1 window or the screen, or take a pasted image, then save the original
# and a copy with a caption band added below the image (the captured area itself is never changed).

Add-Type -AssemblyName System.Drawing
Add-Type -AssemblyName System.Windows.Forms
if (-not ('RRWin' -as [type])) {
  Add-Type -TypeDefinition @"
using System;
using System.Runtime.InteropServices;
public static class RRWin {
  [StructLayout(LayoutKind.Sequential)] public struct RECT { public int Left, Top, Right, Bottom; }
  [DllImport("user32.dll")] public static extern bool SetProcessDPIAware();
  [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
  [DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr h, int n);
  [DllImport("user32.dll")] public static extern bool IsIconic(IntPtr h);
  [DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow();
  [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr h, out RECT r);
  [DllImport("user32.dll")] public static extern void keybd_event(byte vk, byte scan, int flags, int extra);
  [DllImport("dwmapi.dll")] public static extern int DwmGetWindowAttribute(IntPtr h, int attr, out RECT r, int size);
}
"@
}
[void][RRWin]::SetProcessDPIAware()

function Get-RRWindowRect([IntPtr]$Handle) {
  $r = New-Object RRWin+RECT
  $ok = [RRWin]::DwmGetWindowAttribute($Handle, 9, [ref]$r, [System.Runtime.InteropServices.Marshal]::SizeOf($r))
  if ($ok -ne 0) { [void][RRWin]::GetWindowRect($Handle, [ref]$r) }
  $vs = [System.Windows.Forms.SystemInformation]::VirtualScreen
  $left = [Math]::Max($r.Left, $vs.Left); $top = [Math]::Max($r.Top, $vs.Top)
  $right = [Math]::Min($r.Right, $vs.Right); $bottom = [Math]::Min($r.Bottom, $vs.Bottom)
  return New-Object System.Drawing.Rectangle $left, $top, ($right - $left), ($bottom - $top)
}

function Copy-RRScreen([System.Drawing.Rectangle]$Rect) {
  if ($Rect.Width -lt 50 -or $Rect.Height -lt 50) { throw 'The window is too small to capture. Restore or maximize it first.' }
  $bmp = New-Object System.Drawing.Bitmap $Rect.Width, $Rect.Height
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  try { $g.CopyFromScreen($Rect.Location, [System.Drawing.Point]::Empty, $Rect.Size) } finally { $g.Dispose() }
  return $bmp
}

function Get-RRMac1Bitmap([string]$ProcessName) {
  $p = Get-Process -Name $ProcessName -ErrorAction SilentlyContinue | Where-Object { $_.MainWindowHandle -ne [IntPtr]::Zero } | Select-Object -First 1
  if (-not $p) { throw "MAC1 is not running (process $ProcessName). Open MAC1 and try again, or use Capture screen." }
  $h = $p.MainWindowHandle
  if ([RRWin]::IsIconic($h)) { [void][RRWin]::ShowWindow($h, 9); Start-Sleep -Milliseconds 400 }
  [RRWin]::keybd_event(0x12, 0, 0, 0); [RRWin]::keybd_event(0x12, 0, 2, 0)
  [void][RRWin]::SetForegroundWindow($h)
  Start-Sleep -Milliseconds 700
  if ([RRWin]::GetForegroundWindow() -ne $h) { throw 'MAC1 could not be brought to the front. Click on MAC1 once, come back and try again.' }
  return Copy-RRScreen (Get-RRWindowRect $h)
}

function Get-RRScreenBitmap([int]$DelaySeconds) {
  if ($DelaySeconds -gt 0) { Start-Sleep -Seconds ([Math]::Min($DelaySeconds, 15)) }
  $fg = [RRWin]::GetForegroundWindow()
  $screen = if ($fg -ne [IntPtr]::Zero) { [System.Windows.Forms.Screen]::FromHandle($fg) } else { [System.Windows.Forms.Screen]::PrimaryScreen }
  return Copy-RRScreen $screen.Bounds
}

function Add-RRCaptionBand([System.Drawing.Bitmap]$Source, [string[]]$Lines) {
  $width = [Math]::Max($Source.Width, 900)
  $px = [Math]::Max(15, [Math]::Min(26, [int]($width / 85)))
  $fontBold = New-Object System.Drawing.Font('Segoe UI', $px, [System.Drawing.FontStyle]::Bold, [System.Drawing.GraphicsUnit]::Pixel)
  $font = New-Object System.Drawing.Font('Segoe UI', $px, [System.Drawing.FontStyle]::Regular, [System.Drawing.GraphicsUnit]::Pixel)
  $pad = [int]($px * 0.8)
  $measure = New-Object System.Drawing.Bitmap 1, 1
  $mg = [System.Drawing.Graphics]::FromImage($measure)
  $heights = @()
  for ($i = 0; $i -lt $Lines.Count; $i++) {
    $f = if ($i -eq 0) { $fontBold } else { $font }
    $sz = $mg.MeasureString($Lines[$i], $f, ($width - 2 * $pad))
    $heights += [int][Math]::Ceiling($sz.Height) + 2
  }
  $mg.Dispose(); $measure.Dispose()
  $band = ($heights | Measure-Object -Sum).Sum + 2 * $pad
  $out = New-Object System.Drawing.Bitmap $width, ($Source.Height + $band)
  $g = [System.Drawing.Graphics]::FromImage($out)
  try {
    $g.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::AntiAliasGridFit
    $g.Clear([System.Drawing.Color]::FromArgb(255, 255, 255))
    $g.DrawImage($Source, 0, 0, $Source.Width, $Source.Height)
    $bandBrush = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(31, 41, 55))
    $g.FillRectangle($bandBrush, 0, $Source.Height, $width, $band)
    $accent = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(245, 158, 11))
    $g.FillRectangle($accent, 0, $Source.Height, $width, 4)
    $white = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::White)
    $grey = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(209, 213, 219))
    $y = $Source.Height + $pad
    for ($i = 0; $i -lt $Lines.Count; $i++) {
      $f = if ($i -eq 0) { $fontBold } else { $font }
      $b = if ($i -eq 0) { $white } else { $grey }
      $rect = New-Object System.Drawing.RectangleF $pad, $y, ($width - 2 * $pad), $heights[$i]
      $g.DrawString($Lines[$i], $f, $b, $rect)
      $y += $heights[$i]
    }
  } finally { $g.Dispose() }
  return $out
}

# Saves <base>_raw.png (original) and <base>.png (with caption). Returns the two relative names.
function Save-RREvidence([System.Drawing.Bitmap]$Bitmap, [string]$RunDir, [string]$CaseCode, [string[]]$CaptionLines) {
  $dir = Join-Path $RunDir 'evidence'
  if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Force -Path $dir | Out-Null }
  $safeCase = if (Test-RRSafeName $CaseCode) { $CaseCode } else { 'GENERAL' }
  $n = 1
  while (Test-Path (Join-Path $dir "$($safeCase)_ui_$n.png")) { $n++ }
  $name = "$($safeCase)_ui_$n"
  $Bitmap.Save((Join-Path $dir "$name`_raw.png"), [System.Drawing.Imaging.ImageFormat]::Png)
  $captioned = Add-RRCaptionBand $Bitmap $CaptionLines
  try { $captioned.Save((Join-Path $dir "$name.png"), [System.Drawing.Imaging.ImageFormat]::Png) } finally { $captioned.Dispose() }
  return @{ file = "evidence/$name.png"; raw = "evidence/$name`_raw.png"; width = $Bitmap.Width; height = $Bitmap.Height }
}

# Loads a PNG without keeping the file locked.
function Read-RRBitmap([string]$Path) {
  $bytes = [System.IO.File]::ReadAllBytes($Path)
  $ms = New-Object System.IO.MemoryStream (, $bytes)
  $img = [System.Drawing.Image]::FromStream($ms)
  $bmp = New-Object System.Drawing.Bitmap $img
  $img.Dispose(); $ms.Dispose()
  return $bmp
}

# Draws red boxes (x, y, w, h in image pixels) on a copy of the image.
function Add-RRHighlights([System.Drawing.Bitmap]$Source, $Rects) {
  $out = New-Object System.Drawing.Bitmap $Source
  $g = [System.Drawing.Graphics]::FromImage($out)
  try {
    $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $w = [Math]::Max(3, [int]($Source.Width / 400))
    $pen = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(230, 220, 38, 38)), $w
    foreach ($r in @($Rects)) {
      if ($null -eq $r) { continue }
      $x = [Math]::Max(0, [int]$r.x); $y = [Math]::Max(0, [int]$r.y)
      $rw = [Math]::Min([int]$r.w, $Source.Width - $x - 1); $rh = [Math]::Min([int]$r.h, $Source.Height - $y - 1)
      if ($rw -gt 2 -and $rh -gt 2) { $g.DrawRectangle($pen, $x, $y, $rw, $rh) }
    }
    $pen.Dispose()
  } finally { $g.Dispose() }
  return $out
}

function ConvertFrom-RRDataUrl([string]$DataUrl) {
  if ($DataUrl -notmatch '^data:image/(png|jpeg|jpg|bmp|gif|webp);base64,') { throw 'Only pasted images (PNG or JPEG) are accepted.' }
  $bytes = [Convert]::FromBase64String($DataUrl.Substring($DataUrl.IndexOf(',') + 1))
  $ms = New-Object System.IO.MemoryStream (, $bytes)
  $img = [System.Drawing.Image]::FromStream($ms)
  $bmp = New-Object System.Drawing.Bitmap $img
  $img.Dispose(); $ms.Dispose()
  return $bmp
}

# Caption lines for the band under a screenshot: case, what it shows, build, environment, time, tester, run.
function Get-RRCaption($Body, $Settings) {
  $case = [string]$Body.caseCode
  $lines = @()
  $first = "$case"
  if ($Body.devopsId) { $first += " (DevOps $($Body.devopsId))" }
  if ($Body.caseTitle) { $first += "  $($Body.caseTitle)" }
  $lines += $first
  if ($Body.caption) { $lines += "Shows / check: $($Body.caption)" }
  $when = if ($Body.capturedAt) { [string]$Body.capturedAt } else { (Get-Date).ToString('yyyy-MM-dd HH:mm') }
  $lines += ("Build $($Body.build)   |   $($Settings['environmentLabel']) environment, $($Settings['companyLabel']), branch $($Settings['branchLabel'])   |   " +
             $when + "   |   Tester $($Body.tester)   |   Run $($Body.runId)")
  return [string[]]$lines
}
