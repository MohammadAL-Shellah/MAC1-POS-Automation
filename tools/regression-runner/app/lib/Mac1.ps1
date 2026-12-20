# MAC1 driver: finds, starts, focuses and drives the MAC1 desktop app (.NET MAUI, WinUI 3).
# MAC1 has no web view, so it is driven through Windows UI Automation (to read the screen) and the real
# mouse and keyboard (the UIA Invoke pattern does nothing on MAUI buttons).
# Safety: every click and key press first checks that MAC1 is the window in front. If another window
# comes to the front (the user clicked somewhere), the run stops instead of fighting for the focus.
# Keep this file ASCII only: Windows PowerShell 5.1 reads scripts as ANSI.

Add-Type -AssemblyName UIAutomationClient, UIAutomationTypes, System.Windows.Forms, System.Drawing
if (-not ('RRInput' -as [type])) {
  Add-Type -TypeDefinition @"
using System;
using System.Runtime.InteropServices;
public static class RRInput {
  [DllImport("user32.dll")] public static extern bool SetProcessDPIAware();
  [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
  [DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr h, int c);
  [DllImport("user32.dll")] public static extern bool IsIconic(IntPtr h);
  [DllImport("user32.dll")] public static extern bool IsZoomed(IntPtr h);
  [DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow();
  [DllImport("user32.dll")] public static extern uint GetWindowThreadProcessId(IntPtr h, out uint pid);
  [DllImport("user32.dll")] public static extern bool SetCursorPos(int x, int y);
  [DllImport("user32.dll")] public static extern void mouse_event(int f, int x, int y, int d, int e);
  [DllImport("user32.dll")] public static extern void keybd_event(byte k, byte s, int f, int e);
  [DllImport("user32.dll")] public static extern bool AttachThreadInput(uint a, uint b, bool attach);
  [DllImport("user32.dll")] public static extern bool BringWindowToTop(IntPtr h);
  [DllImport("kernel32.dll")] public static extern uint GetCurrentThreadId();
  [StructLayout(LayoutKind.Sequential)] public struct LASTINPUTINFO { public uint cbSize; public uint dwTime; }
  [DllImport("user32.dll")] static extern bool GetLastInputInfo(ref LASTINPUTINFO p);
  public static uint LastInputTick() { LASTINPUTINFO l = new LASTINPUTINFO(); l.cbSize = (uint)Marshal.SizeOf(l); GetLastInputInfo(ref l); return l.dwTime; }
  public static uint Now() { return (uint)Environment.TickCount; }
}
"@
}
[void][RRInput]::SetProcessDPIAware()

# lastAction: tick of the last mouse or key event sent by the tool. A newer real input means a person used the PC.
$script:RRMac = @{ proc = $null; pid = 0; hwnd = [IntPtr]::Zero; stopFile = $null; onLog = $null; clickDelay = 650; lastAction = [uint32]0; refocused = 0 }
$script:UIA = [System.Windows.Automation.AutomationElement]

function Write-RRAutoLog([string]$Text) { if ($script:RRMac.onLog) { & $script:RRMac.onLog $Text } }

function Test-RRStopRequested { return ($script:RRMac.stopFile -and (Test-Path -LiteralPath $script:RRMac.stopFile)) }
function Assert-RRNotStopped {
  if (Test-RRStopRequested) { throw 'RR-STOP: Stopped by the user.' }
  # Phase 2 step 2.6: the recovery budget of a case (set only while the runner recovers).
  if ($script:RRRecoveryDeadline -and (Get-Command Assert-RRRecoveryBudget -ErrorAction SilentlyContinue)) { Assert-RRRecoveryBudget }
}

function Get-RRForegroundPid {
  $fpid = [uint32]0
  [void][RRInput]::GetWindowThreadProcessId([RRInput]::GetForegroundWindow(), [ref]$fpid)
  return [int]$fpid
}

# Looks for MAC1 on this PC, wherever it was installed. Order: the running app, the program file saved
# in Settings, an installed app package (MSIX), Start menu and desktop shortcuts, the installed programs
# list, then a short search of the usual folders. Returns @{ found; path; how; running; aumid; searched }.
function Find-RRMac1Exe([string]$ProcessName = 'Minerets.Shop.MacOne', [string]$Saved) {
  $exeName = "$ProcessName.exe"
  $searched = @()
  $p = Get-Process -Name $ProcessName -ErrorAction SilentlyContinue | Select-Object -First 1
  if ($p) {
    $path = $null; try { $path = $p.Path } catch { }
    return @{ found = $true; path = $path; how = 'MAC1 is open'; running = $true }
  }
  $searched += 'running apps'
  if ($Saved -and (Test-Path -LiteralPath $Saved)) { return @{ found = $true; path = $Saved; how = 'program file in Settings'; running = $false } }
  if ($Saved) { $searched += "Settings ($Saved, not found)" }
  try {
    foreach ($pkg in @(Get-AppxPackage -ErrorAction Stop | Where-Object { $_.Name -match 'MacOne|Mac1|Minerets' })) {
      $exe = Get-ChildItem -LiteralPath $pkg.InstallLocation -Filter $exeName -Recurse -File -ErrorAction SilentlyContinue | Select-Object -First 1
      if (-not $exe) { continue }
      $appId = 'App'
      try { $appId = [string](@((Get-AppxPackageManifest $pkg).Package.Applications.Application)[0].Id) } catch { }
      return @{ found = $true; path = $exe.FullName; how = 'installed app package'; running = $false; aumid = "$($pkg.PackageFamilyName)!$appId" }
    }
  } catch { }
  $searched += 'app packages'
  try {
    $shell = New-Object -ComObject WScript.Shell
    $lnkDirs = @((Join-Path $env:APPDATA 'Microsoft\Windows\Start Menu\Programs'), (Join-Path $env:ProgramData 'Microsoft\Windows\Start Menu\Programs'),
                 [Environment]::GetFolderPath('Desktop'), (Join-Path $env:PUBLIC 'Desktop'))
    foreach ($d in $lnkDirs) {
      if (-not $d -or -not (Test-Path -LiteralPath $d)) { continue }
      foreach ($lnk in @(Get-ChildItem -LiteralPath $d -Filter '*.lnk' -Recurse -Depth 3 -File -ErrorAction SilentlyContinue)) {
        $target = $null; try { $target = $shell.CreateShortcut($lnk.FullName).TargetPath } catch { }
        if ($target -and $target -like "*\$exeName" -and (Test-Path -LiteralPath $target)) { return @{ found = $true; path = $target; how = "shortcut $($lnk.Name)"; running = $false } }
      }
    }
  } catch { }
  $searched += 'Start menu and desktop shortcuts'
  foreach ($key in @('HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*', 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*', 'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*')) {
    foreach ($app in @(Get-ItemProperty -Path $key -ErrorAction SilentlyContinue | Where-Object { $_.DisplayName -match 'Mac ?One|MAC ?1|Minerets' })) {
      $iconDir = $null
      $icon = ([string]$app.DisplayIcon -replace ',\d+$', '').Trim('"')
      if ($icon) { try { $iconDir = [System.IO.Path]::GetDirectoryName($icon) } catch { } }
      foreach ($loc in @($app.InstallLocation, $iconDir)) {
        if (-not $loc -or -not (Test-Path -LiteralPath $loc)) { continue }
        $exe = Get-ChildItem -LiteralPath $loc -Filter $exeName -Recurse -Depth 3 -File -ErrorAction SilentlyContinue | Select-Object -First 1
        if ($exe) { return @{ found = $true; path = $exe.FullName; how = "installed program $($app.DisplayName)"; running = $false } }
      }
    }
  }
  $searched += 'installed programs'
  $roots = @(@{ p = (Join-Path $env:LOCALAPPDATA 'Programs'); d = 4 }, @{ p = $env:ProgramFiles; d = 4 }, @{ p = ${env:ProgramFiles(x86)}; d = 4 },
             @{ p = (Join-Path $env:USERPROFILE 'Downloads'); d = 4 }, @{ p = [Environment]::GetFolderPath('Desktop'); d = 4 },
             @{ p = [Environment]::GetFolderPath('MyDocuments'); d = 4 }, @{ p = $env:USERPROFILE; d = 2 }, @{ p = $env:LOCALAPPDATA; d = 3 }, @{ p = $env:SystemDrive + '\'; d = 2 })
  foreach ($r in $roots) {
    if (-not $r.p -or -not (Test-Path -LiteralPath $r.p)) { continue }
    $hit = Get-ChildItem -LiteralPath $r.p -Filter $exeName -Recurse -Depth $r.d -File -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($hit) { return @{ found = $true; path = $hit.FullName; how = "found in $($r.p)"; running = $false } }
    $searched += $r.p
  }
  return @{ found = $false; path = $null; how = ''; running = $false; searched = $searched }
}

# Finds the running MAC1 or starts it (program file, or app package id), and waits for its main window.
function Connect-RRMac1([string]$ProcessName, [string]$ExePath, [int]$TimeoutSec = 180, [string]$Aumid) {
  $p = Get-Process -Name $ProcessName -ErrorAction SilentlyContinue | Where-Object { $_.MainWindowHandle -ne [IntPtr]::Zero } | Select-Object -First 1
  $started = $false
  if (-not $p) {
    if (-not (Get-Process -Name $ProcessName -ErrorAction SilentlyContinue)) {
      if ($Aumid) {
        Write-RRAutoLog "Starting MAC1 (app package $Aumid)"
        Start-Process -FilePath 'explorer.exe' -ArgumentList "shell:AppsFolder\$Aumid" | Out-Null
      } elseif ($ExePath -and (Test-Path -LiteralPath $ExePath)) {
        Write-RRAutoLog "Starting MAC1: $ExePath"
        Start-Process -FilePath $ExePath -WorkingDirectory ([System.IO.Path]::GetDirectoryName($ExePath)) | Out-Null
      } else {
        throw 'RR-NOAPP: MAC1 is not installed on this PC (it was not found). Install MAC1, or set its program file in Settings.'
      }
      $started = $true
    }
    $deadline = (Get-Date).AddSeconds($TimeoutSec)
    while (-not $p -and (Get-Date) -lt $deadline) {
      Assert-RRNotStopped
      Start-Sleep -Milliseconds 800
      $p = Get-Process -Name $ProcessName -ErrorAction SilentlyContinue | Where-Object { $_.MainWindowHandle -ne [IntPtr]::Zero } | Select-Object -First 1
    }
    if (-not $p) { throw 'MAC1 did not open its window in time.' }
  }
  $script:RRMac.proc = $p; $script:RRMac.pid = $p.Id; $script:RRMac.hwnd = $p.MainWindowHandle
  $exe = $null; try { $exe = $p.Path } catch { }
  return @{ pid = $p.Id; started = $started; exe = $exe }
}

# Brings MAC1 to the front and maximizes it. Used at the start of a case, not between clicks.
function Show-RRMac1 {
  if (-not $script:RRMac.proc) { throw 'MAC1 is not connected.' }
  $script:RRMac.proc.Refresh()
  if ($script:RRMac.proc.HasExited) { throw 'MAC1 was closed.' }
  $h = $script:RRMac.proc.MainWindowHandle
  if ($h -ne [IntPtr]::Zero) { $script:RRMac.hwnd = $h } else { $h = $script:RRMac.hwnd }
  if ([RRInput]::IsIconic($h)) { [void][RRInput]::ShowWindow($h, 9); Start-Sleep -Milliseconds 300 }
  if (-not [RRInput]::IsZoomed($h)) { [void][RRInput]::ShowWindow($h, 3); Start-Sleep -Milliseconds 400 }
  for ($i = 0; $i -lt 6; $i++) {
    if ((Get-RRForegroundPid) -eq $script:RRMac.pid) { Set-RRActionTick; Update-RRTransform; return }
    [RRInput]::keybd_event(0x12, 0, 0, 0); [RRInput]::keybd_event(0x12, 0, 2, 0)   # Alt tap lets focus move
    if ($i -ge 2) {
      $fgPid = [uint32]0
      $fgThread = [RRInput]::GetWindowThreadProcessId([RRInput]::GetForegroundWindow(), [ref]$fgPid)
      $me = [RRInput]::GetCurrentThreadId()
      [void][RRInput]::AttachThreadInput($me, $fgThread, $true)
      [void][RRInput]::BringWindowToTop($h)
      [void][RRInput]::SetForegroundWindow($h)
      [void][RRInput]::AttachThreadInput($me, $fgThread, $false)
    }
    [void][RRInput]::SetForegroundWindow($h)
    Start-Sleep -Milliseconds 400
  }
  if ((Get-RRForegroundPid) -ne $script:RRMac.pid) { throw 'MAC1 could not be brought to the front.' }
  Set-RRActionTick
  Update-RRTransform
}

function Assert-RRMac1Front {
  Assert-RRNotStopped
  # Someone uses the PC: wait until it is free, then go on from this step (only Stop ends the run).
  if (Test-RRUserInput) { Wait-RRUserIdle }
  for ($round = 0; $round -lt 4; $round++) {
    # The foreground can be empty for a moment while MAC1 opens a panel; wait a little before deciding.
    $fg = 0
    for ($i = 0; $i -lt 8; $i++) {
      $fg = Get-RRForegroundPid
      if ($fg -eq $script:RRMac.pid) { return }
      Start-Sleep -Milliseconds 250
    }
    $who = 'no window'
    if ($fg) { $fp = Get-Process -Id $fg -ErrorAction SilentlyContinue; if ($fp) { $who = $fp.ProcessName } }
    if ($script:RRMac.refocused -ge 5) {
      # A window keeps coming back (a person working, or a popup): wait for a free PC, then try again.
      Write-RRAutoLog "Another window ($who) keeps coming to the front of MAC1."
      Wait-RRUserIdle -Force
      $script:RRMac.refocused = 0
    }
    $script:RRMac.refocused++
    Write-RRAutoLog "Another window ($who) came to the front; bringing MAC1 back."
    try { Show-RRMac1 } catch { Write-RRAutoLog "MAC1 could not be brought to the front yet: $($_.Exception.Message)"; Start-Sleep -Seconds 3; continue }
    Start-Sleep -Milliseconds 400
    if ((Get-RRForegroundPid) -eq $script:RRMac.pid) { Set-RRActionTick; return }
  }
  throw "MAC1 could not be brought to the front of the other windows."
}

# Pauses while the mouse or keyboard is used (or when -Force), until the PC has been free for 20 seconds.
# Gives up after 30 minutes. The Stop button still ends the run at once.
function Wait-RRUserIdle([switch]$Force, [int]$QuietSec = 20, [int]$MaxMinutes = 30) {
  Write-RRAutoLog "Paused: the PC is being used. The run goes on by itself when the mouse and keyboard are left alone for $QuietSec seconds."
  $deadline = (Get-Date).AddMinutes($MaxMinutes)
  while ((Get-Date) -lt $deadline) {
    Assert-RRNotStopped
    $idle = ([int64][RRInput]::Now() - [int64][RRInput]::LastInputTick() + 4294967296) % 4294967296
    if ($idle -ge ($QuietSec * 1000) -and $idle -lt 2147483648) {
      Write-RRAutoLog 'The PC is free again: continuing.'
      Show-RRMac1
      return
    }
    Start-Sleep -Seconds 1
  }
  throw "RR-STOP: The PC was in use for $MaxMinutes minutes, so the automatic run stopped. Run the remaining cases again when the PC is free."
}
function Set-RRActionTick { $script:RRMac.lastAction = [RRInput]::Now() }

# True when the keyboard or mouse was used after the tool's own last action (1 s margin for its own events).
function Test-RRUserInput {
  if (-not $script:RRMac.lastAction) { return $false }
  $diff = ([int64][RRInput]::LastInputTick() - [int64]$script:RRMac.lastAction + 4294967296) % 4294967296
  return ($diff -gt 1000 -and $diff -lt 2147483648)
}

# ---------------------------------------------------------------- screen size
# The cases are written for a MAC1 window of 1920 x 1032 at display scale 100 percent (the reference).
# On another screen MAC1 lays itself out again: the left part (menu, catalog, lists) grows or shrinks,
# while the right panel (cart, payment summary) keeps its width at the right edge and the bottom band
# (keypad, Payment button) stays at the bottom. Every element is mapped to the reference like that:
#   1. Pixels are divided by the display scale (125 percent works like 100 percent on a smaller screen).
#   2. Left part: kept as it is (a wider screen is squeezed into the reference left part).
#   3. Right panel (the last 530 reference pixels): counted from the right edge.
#   4. Bottom band (the last 300 reference pixels): counted from the bottom edge.
# On the reference screen this changes nothing. Other sizes are not tried on MAC1 yet.
if (-not ('RRDpi' -as [type])) {
  Add-Type -TypeDefinition @"
using System;
using System.Runtime.InteropServices;
public static class RRDpi { [DllImport("user32.dll")] public static extern uint GetDpiForWindow(IntPtr h); }
"@
}
$script:RRRefW = 1920.0
$script:RRRefH = 1032.0
$script:RRRightW = 530.0      # width of the right panel in the reference (x from 1390 to 1920)
$script:RRBottomH = 300.0     # height of the bottom band in the reference (y from 732 to 1032)
$script:RRXf = @{ ox = 0; oy = 0; scale = 1.0; lw = 1920.0; lh = 1032.0; isRef = $true; mode = 'stretch' }
function Get-RRDpiScale([IntPtr]$Hwnd) {
  try { $d = [RRDpi]::GetDpiForWindow($Hwnd); if ($d -gt 0) { return [Math]::Round($d / 96.0, 3) } } catch { }
  try { $g = [System.Drawing.Graphics]::FromHwnd([IntPtr]::Zero); $v = [Math]::Round($g.DpiX / 96.0, 3); $g.Dispose(); return $v } catch { }
  return 1.0
}
function Update-RRTransform {
  if ($script:RRMac.hwnd -eq [IntPtr]::Zero) { return }
  $r = Get-RRWindowRect $script:RRMac.hwnd
  if ($r.Width -lt 400 -or $r.Height -lt 300) { return }
  $sc = Get-RRDpiScale $script:RRMac.hwnd
  $lw = $r.Width / $sc; $lh = $r.Height / $sc
  $isRef = ([Math]::Abs($lw - $script:RRRefW) -le 8 -and [Math]::Abs($lh - $script:RRRefH) -le 8)
  $mode = if ($script:RRXf.mode) { $script:RRXf.mode } else { 'stretch' }
  $script:RRXf = @{ ox = $r.X; oy = $r.Y; scale = $sc; lw = $lw; lh = $lh; isRef = $isRef; mode = $mode }
}
# Window pixels (from the window's top left corner) to reference coordinates. Two ways, chosen per screen
# by Get-RRUi: 'edges' on the work order screen (catalog on the left, cart panel fixed at the right edge,
# keypad and Payment fixed at the bottom), 'stretch' on the other screens (split in proportions).
function ConvertTo-RRRefX([double]$Px) {
  $xf = $script:RRXf; $lx = $Px / $xf.scale
  if ($xf.mode -ne 'edges') { return $lx * $script:RRRefW / $xf.lw }
  $split = $xf.lw - $script:RRRightW
  if ($lx -ge $split) { return $script:RRRefW - ($xf.lw - $lx) }
  $refSplit = $script:RRRefW - $script:RRRightW
  if ($split -gt $refSplit) { return $lx * $refSplit / $split }
  return $lx
}
function ConvertTo-RRRefY([double]$Py) {
  $xf = $script:RRXf; $ly = $Py / $xf.scale
  if ($xf.mode -ne 'edges') { return $ly * $script:RRRefH / $xf.lh }
  $split = $xf.lh - $script:RRBottomH
  if ($ly -ge $split) { return $script:RRRefH - ($xf.lh - $ly) }
  $refSplit = $script:RRRefH - $script:RRBottomH
  if ($split -gt $refSplit) { return $ly * $refSplit / $split }
  return $ly
}
# Reference coordinates to window pixels (the reverse of the two functions above).
function ConvertFrom-RRRefX([double]$X) {
  $xf = $script:RRXf
  if ($xf.mode -ne 'edges') { return $X * $xf.lw / $script:RRRefW * $xf.scale }
  $refSplit = $script:RRRefW - $script:RRRightW; $split = $xf.lw - $script:RRRightW
  if ($X -ge $refSplit) { $lx = $xf.lw - ($script:RRRefW - $X) }
  elseif ($split -gt $refSplit) { $lx = $X * $split / $refSplit }
  else { $lx = $X }
  return $lx * $xf.scale
}
function ConvertFrom-RRRefY([double]$Y) {
  $xf = $script:RRXf
  if ($xf.mode -ne 'edges') { return $Y * $xf.lh / $script:RRRefH * $xf.scale }
  $refSplit = $script:RRRefH - $script:RRBottomH; $split = $xf.lh - $script:RRBottomH
  if ($Y -ge $refSplit) { $ly = $xf.lh - ($script:RRRefH - $Y) }
  elseif ($split -gt $refSplit) { $ly = $Y * $split / $refSplit }
  else { $ly = $Y }
  return $ly * $xf.scale
}
# A rectangle in window pixels to reference coordinates (X, Y, W, H, CX, CY).
function ConvertTo-RRRefRect([double]$X, [double]$Y, [double]$W, [double]$H) {
  $x1 = ConvertTo-RRRefX $X; $y1 = ConvertTo-RRRefY $Y
  $x2 = ConvertTo-RRRefX ($X + $W); $y2 = ConvertTo-RRRefY ($Y + $H)
  # Edges: an element that crosses a zone border keeps its own size (scaled) from its top left corner.
  if ($script:RRXf.mode -eq 'edges') {
    if ($x2 -lt $x1 -or ($x2 - $x1) -gt ($W / $script:RRXf.scale) + 2) { $x2 = $x1 + $W / $script:RRXf.scale }
    if ($y2 -lt $y1 -or ($y2 - $y1) -gt ($H / $script:RRXf.scale) + 2) { $y2 = $y1 + $H / $script:RRXf.scale }
  }
  return @{ X = [int]$x1; Y = [int]$y1; W = [int]($x2 - $x1); H = [int]($y2 - $y1); CX = [int](($x1 + $x2) / 2); CY = [int](($y1 + $y2) / 2) }
}
# A reference rectangle (an element) to window pixels, for the highlight boxes of screenshots.
function ConvertFrom-RRRefRect($El) {
  $x1 = ConvertFrom-RRRefX $El.X; $y1 = ConvertFrom-RRRefY $El.Y
  if ($script:RRXf.mode -eq 'edges') { $w = $El.W * $script:RRXf.scale; $h = $El.H * $script:RRXf.scale }
  else { $w = (ConvertFrom-RRRefX ($El.X + $El.W)) - $x1; $h = (ConvertFrom-RRRefY ($El.Y + $El.H)) - $y1 }
  return @{ x = [int]$x1; y = [int]$y1; w = [int]$w; h = [int]$h }
}
function Get-RRScreenInfo {
  $r = Get-RRWindowRect $script:RRMac.hwnd
  $xf = $script:RRXf
  return ("MAC1 window {0} x {1} pixels, display scale {2:0} percent, layout {3:0} x {4:0}{5}" -f $r.Width, $r.Height, ($xf.scale * 100), $xf.lw, $xf.lh, $(if ($xf.isRef) { ' (the reference size)' } else { ': mapped to the reference 1920 x 1032 by edges (this size is not tried on MAC1 yet)' }))
}
# Screen size check before and during the run. The reference (Full HD at 100 percent) is tried on MAC1;
# other sizes down to 1280 x 700 run, mapped by edges, with a warning; smaller ones stop the run.
function Test-RRScreenSize {
  $scr = [System.Windows.Forms.Screen]::PrimaryScreen
  $hwnd = [IntPtr]::Zero
  if ($script:RRMac -and $script:RRMac.hwnd -and $script:RRMac.hwnd -ne [IntPtr]::Zero) { $hwnd = $script:RRMac.hwnd; $scr = [System.Windows.Forms.Screen]::FromHandle($hwnd) }
  $scale = Get-RRDpiScale $hwnd
  $w = [int]($scr.WorkingArea.Width / $scale); $hh = [int]($scr.WorkingArea.Height / $scale)
  $pct = [int]($scale * 100)
  $tried = ($w -ge 1900 -and $w -le 1940 -and $hh -ge 1010 -and $hh -le 1050)
  $ok = ($w -ge 1280 -and $hh -ge 700)
  $text = if ($tried) { "Screen $($scr.Bounds.Width) x $($scr.Bounds.Height), scale $pct percent: OK" }
    elseif ($ok) { "Screen $($scr.Bounds.Width) x $($scr.Bounds.Height), scale $pct percent (MAC1 gets $w x $hh). The automatic cases run, adapted to this size, but they were tried on MAC1 only on Full HD at scale 100 percent: check the screenshots of the results." }
    else { "Screen $($scr.Bounds.Width) x $($scr.Bounds.Height), scale $pct percent (MAC1 gets $w x $hh). This is too small for the automatic cases (at least 1280 x 700 is needed). Lower the scale (Settings > System > Display > Scale), or with Remote Desktop set the display of the connection to 1920 x 1080." }
  return @{ ok = $ok; tried = $tried; width = $scr.Bounds.Width; height = $scr.Bounds.Height; text = $text }
}
# Before a run: the things of this PC that slowed or stopped earlier runs. Read only; nothing is changed.
# Returns @{ items = @(@{ name; ok; text }) ; warnings = count }.
function Test-RRPcReady($Settings = $null, [string]$RunsDir = '') {
  $items = @()
  $get = { param($k, $d) $v = ''; if ($Settings) { try { $v = [string]$Settings[$k] } catch { } }; if ($v) { $v.Trim() } else { $d } }
  # 1. Print queue: MAC1 sends print jobs after every payment; a long queue (or an unplugged printer) slows MAC1.
  try {
    $jobs = @(Get-CimInstance -ClassName Win32_PrintJob -ErrorAction Stop -OperationTimeoutSec 5)
    $limit = 20; $lv = & $get 'printQueueWarn' '20'; if ($lv -match '^\d+$') { $limit = [int]$lv }
    $by = (@($jobs | ForEach-Object { ([string]$_.Name -split ',')[0] } | Group-Object | ForEach-Object { "$($_.Name) $($_.Count)" })) -join ', '
    if ($jobs.Count -gt $limit) { $items += @{ name = 'Print queue'; ok = $false; text = "$($jobs.Count) print job(s) are waiting ($by). MAC1 sends print jobs after every payment, and a long queue slows it: clear the queue (Settings > Printers) or switch the printer on before the run." } }
    else { $items += @{ name = 'Print queue'; ok = $true; text = "$($jobs.Count) print job(s) waiting$(if ($by) { " ($by)" }): OK" } }
  } catch { $items += @{ name = 'Print queue'; ok = $true; text = "The print queue could not be read ($($_.Exception.Message)); not checked." } }
  # 2. Keyboard layout: the runner types with Unicode input, so any layout works; it is shown for the record.
  try {
    $langs = @([System.Windows.Forms.InputLanguage]::InstalledInputLanguages | ForEach-Object { $_.Culture.Name }) -join ', '
    $items += @{ name = 'Keyboard'; ok = $true; text = "Layouts ${langs}: the runner types with Unicode input, so the active layout (also Arabic) does not change the text: OK" }
  } catch { }
  # 3. Free space for the screenshots of the run.
  try {
    $root = if ($RunsDir) { [System.IO.Path]::GetPathRoot($RunsDir) } else { [System.IO.Path]::GetPathRoot($script:AppDir) }
    $free = [Math]::Round((New-Object System.IO.DriveInfo $root).AvailableFreeSpace / 1GB, 1)
    $items += @{ name = 'Free disk space'; ok = ($free -ge 1); text = "$free GB free on $root$(if ($free -lt 1) { ': less than 1 GB, the screenshots of a full run may not fit' } else { ': OK' })" }
  } catch { }
  # 4. MAC1 window: the runner maximises it itself; a second MAC1 window would confuse it.
  try {
    $pn = [string](& $get 'mac1Process' 'Minerets.Shop.MacOne')
    $ps = @(Get-Process -Name $pn -ErrorAction SilentlyContinue | Where-Object { $_.MainWindowHandle -ne [IntPtr]::Zero })
    if ($ps.Count -gt 1) { $items += @{ name = 'MAC1 window'; ok = $false; text = "$($ps.Count) MAC1 windows are open: close all but one before the run." } }
    elseif ($ps.Count -eq 1) { $sc = [System.Windows.Forms.Screen]::FromHandle($ps[0].MainWindowHandle); $items += @{ name = 'MAC1 window'; ok = $true; text = "MAC1 is open on $($sc.DeviceName -replace '^\\\\\.\\', '') ($($sc.Bounds.Width) x $($sc.Bounds.Height)); the runner maximises it: OK" } }
    else { $items += @{ name = 'MAC1 window'; ok = $true; text = 'MAC1 is not open: the runner opens it.' } }
  } catch { }
  return @{ items = $items; warnings = @($items | Where-Object { -not $_.ok }).Count }
}

# The middle of the window where MAC1 shows its message boxes and dialogs (reference coordinates). They are
# centred, so on another size they move against the edge mapping: the band is wider there.
function Get-RRCenterBand([int]$X1, [int]$X2, [int]$Y1, [int]$Y2) {
  if ($script:RRXf.isRef) { return @($X1, $X2, $Y1, $Y2) }
  return @([Math]::Min($X1, 250), [Math]::Max($X2, 1700), [Math]::Min($Y1, 150), [Math]::Max($Y2, 930))
}
# Reference coordinates to screen pixels.
function ConvertTo-RRScreenPoint([double]$X, [double]$Y) {
  return @([int]($script:RRXf.ox + (ConvertFrom-RRRefX $X)), [int]($script:RRXf.oy + (ConvertFrom-RRRefY $Y)))
}

# ---------------------------------------------------------------- reading the screen
function Get-RRUiRoots {
  $cond = New-Object System.Windows.Automation.PropertyCondition ($script:UIA::ProcessIdProperty), $script:RRMac.pid
  return $script:UIA::RootElement.FindAll([System.Windows.Automation.TreeScope]::Children, $cond)
}

# All visible elements of the MAC1 windows: Name, Type, Id, X, Y, W, H, CX, CY, Value.
function Get-RRUi {
  $raw = New-Object System.Collections.Generic.List[object]
  $xf = $script:RRXf
  foreach ($w in (Get-RRUiRoots)) {
    $all = $w.FindAll([System.Windows.Automation.TreeScope]::Descendants, [System.Windows.Automation.Condition]::TrueCondition)
    foreach ($e in $all) {
      try {
        $c = $e.Current
        if ($c.IsOffscreen) { continue }
        $r = $c.BoundingRectangle
        if ($r.IsEmpty -or $r.Width -le 0 -or $r.Height -le 0) { continue }
        $type = $c.ControlType.ProgrammaticName -replace '^ControlType\.', ''
        $value = $null
        if ($type -eq 'Edit') {
          $vp = $null
          if ($e.TryGetCurrentPattern([System.Windows.Automation.ValuePattern]::Pattern, [ref]$vp)) { $value = [string]$vp.Current.Value }
        }
        $raw.Add(@{ Name = [string]$c.Name; Type = $type; Id = [string]$c.AutomationId; Value = $value; R = $r; El = $e })
      } catch { }
    }
  }
  # The work order screen (item search box) has the cart panel fixed at the right edge: map by edges there.
  $isWo = $false
  foreach ($q in $raw) { if ($q.Type -eq 'Edit' -and $q.Name -like 'Search by item name*') { $isWo = $true; break } }
  $script:RRXf.mode = $(if ($isWo) { 'edges' } else { 'stretch' })
  $identity = ($xf.isRef -and $xf.scale -eq 1)
  $out = New-Object System.Collections.Generic.List[object]
  foreach ($q in $raw) {
    $r = $q.R
    # Coordinates in the reference size (see Update-RRTransform).
    if ($identity) {
      $x = $r.X - $xf.ox; $y = $r.Y - $xf.oy
      $m = @{ X = [int]$x; Y = [int]$y; W = [int]$r.Width; H = [int]$r.Height; CX = [int]($x + $r.Width / 2); CY = [int]($y + $r.Height / 2) }
    } else { $m = ConvertTo-RRRefRect ($r.X - $xf.ox) ($r.Y - $xf.oy) $r.Width $r.Height }
    $out.Add([pscustomobject]@{ Name = $q.Name; Type = $q.Type; Id = $q.Id; Value = $q.Value
      X = $m.X; Y = $m.Y; W = $m.W; H = $m.H; CX = $m.CX; CY = $m.CY; El = $q.El })
  }
  return $out.ToArray()
}

# Filters elements. -Name exact (case-insensitive), -Prefix, -Match (regex), -Type, -Region @(x1, y1, x2, y2).
function Select-RRUi($Ui, [string]$Name, [string]$Prefix, [string]$Match, [string]$Type, $Region) {
  $r = @($Ui | Where-Object {
      ($null -eq $Name -or $Name -eq '' -or $_.Name.Trim() -ieq $Name) -and
      (-not $Prefix -or $_.Name.TrimStart().StartsWith($Prefix, [StringComparison]::OrdinalIgnoreCase)) -and
      (-not $Match -or $_.Name -match $Match) -and
      (-not $Type -or $_.Type -eq $Type) -and
      ($null -eq $Region -or ($_.CX -ge $Region[0] -and $_.CY -ge $Region[1] -and $_.CX -le $Region[2] -and $_.CY -le $Region[3]))
    })
  return $r
}

function Find-RRUi([string]$Name, [string]$Prefix, [string]$Match, [string]$Type, $Region, [int]$Index = 0) {
  $hits = @(Select-RRUi (Get-RRUi) $Name $Prefix $Match $Type $Region)
  if ($hits.Count -gt $Index) { return $hits[$Index] }
  return $null
}

function Get-RRUiLabel([string]$Name, [string]$Prefix, [string]$Match) {
  if ($Name) { return "'$Name'" }
  if ($Prefix) { return "'$Prefix...'" }
  return "/$Match/"
}

# Waits until an element shows up; throws a readable message when it does not.
function Wait-RRUi([string]$Name, [string]$Prefix, [string]$Match, [string]$Type, $Region, [int]$Index = 0, [int]$TimeoutSec = 20, [switch]$Optional) {
  for ($round = 0; $round -lt 2; $round++) {
    $deadline = (Get-Date).AddSeconds($TimeoutSec)
    do {
      Assert-RRNotStopped
      $e = Find-RRUi -Name $Name -Prefix $Prefix -Match $Match -Type $Type -Region $Region -Index $Index
      if ($e) { return $e }
      Start-Sleep -Milliseconds 500
    } while ((Get-Date) -lt $deadline)
    if ($Optional) { return $null }
    # Phase 2 step 2.4: one analysed second chance (a dialog in front, a busy screen, lost focus), never more.
    if ($round -eq 0 -and (Get-Command Invoke-RRWaitSecondChance -ErrorAction SilentlyContinue)) {
      if (-not (Invoke-RRWaitSecondChance (Get-RRUiLabel $Name $Prefix $Match) $TimeoutSec)) { break }
    } else { break }
  }
  # Phase 2 step 2.1 (observe only): record what the screen shows instead of the expected element.
  if (Get-Command Watch-RRSituation -ErrorAction SilentlyContinue) { Watch-RRSituation 'not found' "wait for $(Get-RRUiLabel $Name $Prefix $Match)" (Get-RRUiLabel $Name $Prefix $Match) "not found after $TimeoutSec s" | Out-Null }
  throw ("Not found on the MAC1 screen after {0} s: {1}" -f $TimeoutSec, (Get-RRUiLabel $Name $Prefix $Match))
}

function Wait-RRUiGone([string]$Name, [string]$Prefix, [string]$Match, [int]$TimeoutSec = 20) {
  $deadline = (Get-Date).AddSeconds($TimeoutSec)
  do {
    Assert-RRNotStopped
    if (-not (Find-RRUi -Name $Name -Prefix $Prefix -Match $Match)) { return $true }
    Start-Sleep -Milliseconds 500
  } while ((Get-Date) -lt $deadline)
  return $false
}

# ---------------------------------------------------------------- acting
function Invoke-RRClickAt([int]$X, [int]$Y, [int]$WaitMs = -1) {
  Assert-RRMac1Front
  $pt = ConvertTo-RRScreenPoint $X $Y
  [void][RRInput]::SetCursorPos($pt[0], $pt[1]); Set-RRActionTick
  Start-Sleep -Milliseconds 90
  [RRInput]::mouse_event(0x0002, 0, 0, 0, 0); [RRInput]::mouse_event(0x0004, 0, 0, 0, 0); Set-RRActionTick
  Start-Sleep -Milliseconds ($(if ($WaitMs -ge 0) { $WaitMs } else { $script:RRMac.clickDelay }))
}

function Invoke-RRClick([string]$Name, [string]$Prefix, [string]$Match, [string]$Type, $Region, [int]$Index = 0, [int]$TimeoutSec = 20, [int]$WaitMs = -1) {
  $e = Wait-RRUi -Name $Name -Prefix $Prefix -Match $Match -Type $Type -Region $Region -Index $Index -TimeoutSec $TimeoutSec
  Write-RRAutoLog ("Click {0}" -f (Get-RRUiLabel $Name $Prefix $Match))
  Invoke-RRClickAt $e.CX $e.CY $WaitMs
  return $e
}

function Invoke-RRWheel([int]$X, [int]$Y, [int]$Delta) {
  Assert-RRMac1Front
  $pt = ConvertTo-RRScreenPoint $X $Y
  [void][RRInput]::SetCursorPos($pt[0], $pt[1]); Set-RRActionTick; Start-Sleep -Milliseconds 80
  [RRInput]::mouse_event(0x0800, 0, 0, $Delta, 0); Set-RRActionTick; Start-Sleep -Milliseconds 500
}

# Types literal text as Unicode characters (SendInput KEYEVENTF_UNICODE), so the text arrives as written
# whatever keyboard layout Windows has for MAC1. SendKeys used the active layout: with Arabic active
# (seen live 2026-12-20, layout 0x0401) the plate 5281DRB arrived with Arabic letters and was not found.
if (-not ('RRUniInput' -as [type])) {
  Add-Type -TypeDefinition @"
using System;
using System.Runtime.InteropServices;
public static class RRUniInput {
  [StructLayout(LayoutKind.Sequential)] public struct KEYBDINPUT { public ushort wVk; public ushort wScan; public uint dwFlags; public uint time; public IntPtr dwExtraInfo; }
  [StructLayout(LayoutKind.Sequential)] public struct MOUSEINPUT { public int dx; public int dy; public uint mouseData; public uint dwFlags; public uint time; public IntPtr dwExtraInfo; }
  [StructLayout(LayoutKind.Explicit)] public struct INPUTUNION { [FieldOffset(0)] public MOUSEINPUT mi; [FieldOffset(0)] public KEYBDINPUT ki; }
  [StructLayout(LayoutKind.Sequential)] public struct INPUT { public uint type; public INPUTUNION u; }
  [DllImport("user32.dll", SetLastError = true)] public static extern uint SendInput(uint n, INPUT[] inputs, int size);
  public static uint TypeChar(char c) {
    INPUT[] a = new INPUT[2];
    a[0].type = 1; a[0].u.ki.wScan = (ushort)c; a[0].u.ki.dwFlags = 0x0004;
    a[1].type = 1; a[1].u.ki.wScan = (ushort)c; a[1].u.ki.dwFlags = 0x0004 | 0x0002;
    return SendInput(2, a, Marshal.SizeOf(typeof(INPUT)));
  }
}
"@
}
function Send-RRText([string]$Text) {
  Assert-RRMac1Front
  $sent = $true
  foreach ($ch in $Text.ToCharArray()) {
    if ([RRUniInput]::TypeChar($ch) -ne 2) { $sent = $false; break }
    Start-Sleep -Milliseconds 25
  }
  if (-not $sent) {
    # SendInput refused (another desktop or a blocked input): the old way, as before.
    $escaped = [regex]::Replace($Text, '[+^%~(){}\[\]]', { param($m) '{' + $m.Value + '}' })
    [System.Windows.Forms.SendKeys]::SendWait($escaped)
  }
  Set-RRActionTick
  Start-Sleep -Milliseconds 300
}

# Sends SendKeys syntax, for example '^a', '{BACKSPACE}', '{ENTER}'.
function Send-RRKeys([string]$Keys) {
  Assert-RRMac1Front
  # Ctrl + one letter (^a, ^v, ^c): SendKeys lets MAC1 see the letter without Ctrl, so the keys are pressed
  # with keybd_event, Ctrl held down around the letter.
  if ($Keys -cmatch '^\^([a-z])$') {
    $vk = [byte][char]$Matches[1].ToUpper()
    [RRInput]::keybd_event(0x11, 0, 0, 0); Start-Sleep -Milliseconds 40
    [RRInput]::keybd_event($vk, 0, 0, 0); Start-Sleep -Milliseconds 40
    [RRInput]::keybd_event($vk, 0, 2, 0); Start-Sleep -Milliseconds 40
    [RRInput]::keybd_event(0x11, 0, 2, 0)
    Set-RRActionTick
    Start-Sleep -Milliseconds 250
    return
  }
  [System.Windows.Forms.SendKeys]::SendWait($Keys); Set-RRActionTick
  Start-Sleep -Milliseconds 250
}

# Empties the text field El (clicked first) and checks it is empty: Ctrl+A and Backspace, then End and
# Backspace for any text left. Returns $true when the field is empty.
function Clear-RREdit($El) {
  Invoke-RRClickAt $El.CX $El.CY 300
  Send-RRKeys '^a'; Send-RRKeys '{BACKSPACE}'
  for ($i = 0; $i -lt 3; $i++) {
    $now = @(Get-RRUi | Where-Object { $_.Type -eq 'Edit' -and [Math]::Abs($_.CX - $El.CX) -le 8 -and [Math]::Abs($_.CY - $El.CY) -le 8 })[0]
    if (-not $now -or -not $now.Value) { return $true }
    Send-RRKeys '{END}'
    Send-RRKeys ('{BACKSPACE ' + ([string]$now.Value).Length + '}')
  }
  return $false
}

# ---------------------------------------------------------------- screenshots and OCR
function Get-RRMac1WindowRect {
  return Get-RRWindowRect $script:RRMac.hwnd
}

function Get-RRMac1Image {
  Assert-RRMac1Front
  return Copy-RRScreen (Get-RRMac1WindowRect)
}

# Phase 2 step 2.2: a picture of the MAC1 window WITHOUT bringing it to the front, moving or resizing it:
# PrintWindow with PW_RENDERFULLCONTENT (2) asks the window to draw itself into a bitmap, so the picture is
# right even when another window (VS Code) covers MAC1. Tried on MAC1 1.2.602 on 2026-12-19: the foreground
# window stayed the same. Returns $null when it cannot work (MAC1 minimised, or an empty picture), so the
# caller records "no screenshot" instead of stealing the focus. Used for the Execution Intelligence Log;
# the case screenshots (Shot) keep Get-RRMac1Image.
if (-not ('RRPw' -as [type])) {
  Add-Type @'
using System; using System.Runtime.InteropServices;
public static class RRPw {
  [DllImport("user32.dll")] public static extern bool PrintWindow(IntPtr h, IntPtr hdc, uint flags);
  [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr h, out RECT r);
  [DllImport("user32.dll")] public static extern bool IsIconic(IntPtr h);
  [DllImport("dwmapi.dll")] public static extern int DwmGetWindowAttribute(IntPtr h, int a, out RECT r, int size);
  [StructLayout(LayoutKind.Sequential)] public struct RECT { public int Left, Top, Right, Bottom; }
}
'@
}
function Get-RRMac1ImageQuiet {
  $h = $script:RRMac.hwnd
  if (-not $h -or $h -eq [IntPtr]::Zero -or [RRPw]::IsIconic($h)) { return $null }
  $wr = New-Object RRPw+RECT
  if (-not [RRPw]::GetWindowRect($h, [ref]$wr)) { return $null }
  $w = $wr.Right - $wr.Left; $hh = $wr.Bottom - $wr.Top
  if ($w -lt 50 -or $hh -lt 50) { return $null }
  $full = New-Object System.Drawing.Bitmap $w, $hh
  $g = [System.Drawing.Graphics]::FromImage($full); $hdc = $g.GetHdc()
  $ok = $false
  try { $ok = [RRPw]::PrintWindow($h, $hdc, 2) } finally { $g.ReleaseHdc($hdc); $g.Dispose() }
  if (-not $ok) { $full.Dispose(); return $null }
  # The window rectangle includes the invisible resize border: cut the picture to the visible frame (DWM).
  $fr = New-Object RRPw+RECT
  $crop = $null
  if ([RRPw]::DwmGetWindowAttribute($h, 9, [ref]$fr, [System.Runtime.InteropServices.Marshal]::SizeOf($fr)) -eq 0) {
    $cx = [Math]::Max(0, $fr.Left - $wr.Left); $cy = [Math]::Max(0, $fr.Top - $wr.Top)
    $cw = [Math]::Min($w - $cx, $fr.Right - $fr.Left); $ch = [Math]::Min($hh - $cy, $fr.Bottom - $fr.Top)
    if ($cw -gt 50 -and $ch -gt 50 -and ($cw -lt $w -or $ch -lt $hh)) { $crop = New-Object System.Drawing.Rectangle $cx, $cy, $cw, $ch }
  }
  $img = $full
  if ($crop) { $img = $full.Clone($crop, $full.PixelFormat); $full.Dispose() }
  # An empty picture (one colour) means the window did not draw itself: no screenshot.
  $set = @{}
  for ($x = 5; $x -lt $img.Width; $x += [Math]::Max(1, [int]($img.Width / 30))) { for ($y = 5; $y -lt $img.Height; $y += [Math]::Max(1, [int]($img.Height / 20))) { $set[$img.GetPixel($x, $y).ToArgb()] = 1 } }
  if ($set.Count -lt 4) { $img.Dispose(); return $null }
  return $img
}

$script:RROcr = $null
function Initialize-RROcr {
  if ($script:RROcr) { return }
  Add-Type -AssemblyName System.Runtime.WindowsRuntime
  $null = [Windows.Media.Ocr.OcrEngine, Windows.Foundation, ContentType = WindowsRuntime]
  $null = [Windows.Graphics.Imaging.BitmapDecoder, Windows.Graphics, ContentType = WindowsRuntime]
  $null = [Windows.Storage.StorageFile, Windows.Storage, ContentType = WindowsRuntime]
  $null = [Windows.Globalization.Language, Windows.Globalization, ContentType = WindowsRuntime]
  $script:RRAsTask = ([System.WindowsRuntimeSystemExtensions].GetMethods() | Where-Object {
      $_.Name -eq 'AsTask' -and $_.GetParameters().Count -eq 1 -and $_.GetParameters()[0].ParameterType.Name -eq 'IAsyncOperation`1' })[0]
  $lang = New-Object Windows.Globalization.Language 'en-US'
  if ([Windows.Media.Ocr.OcrEngine]::IsLanguageSupported($lang)) { $script:RROcr = [Windows.Media.Ocr.OcrEngine]::TryCreateFromLanguage($lang) }
  if (-not $script:RROcr) { $script:RROcr = [Windows.Media.Ocr.OcrEngine]::TryCreateFromUserProfileLanguages() }
  if (-not $script:RROcr) { throw 'Windows OCR is not available on this PC.' }
}
function Wait-RRWinRt($Operation, [type]$ResultType) {
  $task = $script:RRAsTask.MakeGenericMethod($ResultType).Invoke($null, @($Operation))
  [void]$task.Wait(-1)
  return $task.Result
}

# Reads the text in the MAC1 window as an image (for popups that UI Automation cannot see).
# Returns lines: Text, X, Y, W, H, CX, CY in screen pixels.
function Read-RROcr {
  Initialize-RROcr
  $rect = Get-RRMac1WindowRect
  $bmp = Get-RRMac1Image
  $file = Join-Path $env:TEMP ("rr-ocr-{0}.png" -f $PID)
  try { $bmp.Save($file, [System.Drawing.Imaging.ImageFormat]::Png) } finally { $bmp.Dispose() }
  try {
    $sf = Wait-RRWinRt ([Windows.Storage.StorageFile]::GetFileFromPathAsync($file)) ([Windows.Storage.StorageFile])
    $stream = Wait-RRWinRt ($sf.OpenAsync([Windows.Storage.FileAccessMode]::Read)) ([Windows.Storage.Streams.IRandomAccessStream])
    try {
      $decoder = Wait-RRWinRt ([Windows.Graphics.Imaging.BitmapDecoder]::CreateAsync($stream)) ([Windows.Graphics.Imaging.BitmapDecoder])
      $soft = Wait-RRWinRt ($decoder.GetSoftwareBitmapAsync()) ([Windows.Graphics.Imaging.SoftwareBitmap])
      $result = Wait-RRWinRt ($script:RROcr.RecognizeAsync($soft)) ([Windows.Media.Ocr.OcrResult])
    } finally { $stream.Dispose() }
  } finally { Remove-Item -LiteralPath $file -ErrorAction SilentlyContinue }
  $lines = New-Object System.Collections.Generic.List[object]
  foreach ($line in $result.Lines) {
    $x1 = [double]::MaxValue; $y1 = [double]::MaxValue; $x2 = 0; $y2 = 0
    foreach ($w in $line.Words) {
      $b = $w.BoundingRect
      $x1 = [Math]::Min($x1, $b.X); $y1 = [Math]::Min($y1, $b.Y); $x2 = [Math]::Max($x2, $b.X + $b.Width); $y2 = [Math]::Max($y2, $b.Y + $b.Height)
    }
    # OCR works on the window image: map it to the reference size like the UI elements.
    $q = ConvertTo-RRRefRect $x1 $y1 ($x2 - $x1) ($y2 - $y1)
    $lines.Add([pscustomobject]@{ Text = [string]$line.Text; X = $q.X; Y = $q.Y; W = $q.W; H = $q.H; CX = $q.CX; CY = $q.CY })
  }
  return ,$lines
}

function Find-RROcr([string]$Match) {
  foreach ($l in (Read-RROcr)) { if ($l.Text -match $Match) { return $l } }
  return $null
}

function Wait-RROcr([string]$Match, [int]$TimeoutSec = 15, [switch]$Optional) {
  $deadline = (Get-Date).AddSeconds($TimeoutSec)
  do {
    Assert-RRNotStopped
    $l = Find-RROcr $Match
    if ($l) { return $l }
    Start-Sleep -Milliseconds 700
  } while ((Get-Date) -lt $deadline)
  if ($Optional) { return $null }
  throw "Text not found on the MAC1 screen after $TimeoutSec s: /$Match/"
}
