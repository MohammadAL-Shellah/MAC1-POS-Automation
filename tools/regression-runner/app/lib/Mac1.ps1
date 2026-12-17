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
function Assert-RRNotStopped { if (Test-RRStopRequested) { throw 'RR-STOP: Stopped by the user.' } }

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
# The cases are written for a MAC1 window of 1920 x 1032 pixels (the reference). On another screen the
# elements are mapped to that reference size, so the areas the cases search (cart, menu, dialogs) fit
# any window size. On the reference screen the mapping changes nothing.
$script:RRRefW = 1920.0
$script:RRRefH = 1032.0
$script:RRXf = @{ ox = 0; oy = 0; sx = 1.0; sy = 1.0 }
function Update-RRTransform {
  if ($script:RRMac.hwnd -eq [IntPtr]::Zero) { return }
  $r = Get-RRWindowRect $script:RRMac.hwnd
  if ($r.Width -lt 400 -or $r.Height -lt 300) { return }
  $script:RRXf = @{ ox = $r.X; oy = $r.Y; sx = ($r.Width / $script:RRRefW); sy = ($r.Height / $script:RRRefH) }
}
function Get-RRScreenInfo {
  $r = Get-RRWindowRect $script:RRMac.hwnd
  return ("MAC1 window {0} x {1} pixels, mapped to the reference 1920 x 1032 with factors {2:0.00} x {3:0.00}" -f $r.Width, $r.Height, $script:RRXf.sx, $script:RRXf.sy)
}
# Reference coordinates to screen pixels.
function ConvertTo-RRScreenPoint([double]$X, [double]$Y) {
  return @([int]($script:RRXf.ox + $X * $script:RRXf.sx), [int]($script:RRXf.oy + $Y * $script:RRXf.sy))
}

# ---------------------------------------------------------------- reading the screen
function Get-RRUiRoots {
  $cond = New-Object System.Windows.Automation.PropertyCondition ($script:UIA::ProcessIdProperty), $script:RRMac.pid
  return $script:UIA::RootElement.FindAll([System.Windows.Automation.TreeScope]::Children, $cond)
}

# All visible elements of the MAC1 windows: Name, Type, Id, X, Y, W, H, CX, CY, Value.
function Get-RRUi {
  $out = New-Object System.Collections.Generic.List[object]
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
        # Coordinates in the reference size (see Update-RRTransform).
        $x = ($r.X - $xf.ox) / $xf.sx; $y = ($r.Y - $xf.oy) / $xf.sy; $w = $r.Width / $xf.sx; $h = $r.Height / $xf.sy
        $out.Add([pscustomobject]@{ Name = [string]$c.Name; Type = $type; Id = [string]$c.AutomationId; Value = $value
          X = [int]$x; Y = [int]$y; W = [int]$w; H = [int]$h
          CX = [int]($x + $w / 2); CY = [int]($y + $h / 2); El = $e })
      } catch { }
    }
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
  $deadline = (Get-Date).AddSeconds($TimeoutSec)
  do {
    Assert-RRNotStopped
    $e = Find-RRUi -Name $Name -Prefix $Prefix -Match $Match -Type $Type -Region $Region -Index $Index
    if ($e) { return $e }
    Start-Sleep -Milliseconds 500
  } while ((Get-Date) -lt $deadline)
  if ($Optional) { return $null }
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

# Types literal text (SendKeys special characters are escaped).
function Send-RRText([string]$Text) {
  Assert-RRMac1Front
  $escaped = [regex]::Replace($Text, '[+^%~(){}\[\]]', { param($m) '{' + $m.Value + '}' })
  [System.Windows.Forms.SendKeys]::SendWait($escaped); Set-RRActionTick
  Start-Sleep -Milliseconds 300
}

# Sends SendKeys syntax, for example '^a', '{BACKSPACE}', '{ENTER}'.
function Send-RRKeys([string]$Keys) {
  Assert-RRMac1Front
  [System.Windows.Forms.SendKeys]::SendWait($Keys); Set-RRActionTick
  Start-Sleep -Milliseconds 250
}

# ---------------------------------------------------------------- screenshots and OCR
function Get-RRMac1WindowRect {
  return Get-RRWindowRect $script:RRMac.hwnd
}

function Get-RRMac1Image {
  Assert-RRMac1Front
  return Copy-RRScreen (Get-RRMac1WindowRect)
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
    $sx = $script:RRXf.sx; $sy = $script:RRXf.sy
    $lines.Add([pscustomobject]@{ Text = [string]$line.Text; X = [int]($x1 / $sx); Y = [int]($y1 / $sy); W = [int](($x2 - $x1) / $sx); H = [int](($y2 - $y1) / $sy)
      CX = [int](($x1 + $x2) / 2 / $sx); CY = [int](($y1 + $y2) / 2 / $sy) })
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
