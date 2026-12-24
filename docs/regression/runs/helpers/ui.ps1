# Small UI Automation helpers for driving MAC1 by hand (Run 90).
Add-Type -AssemblyName UIAutomationClient, UIAutomationTypes, System.Windows.Forms, System.Drawing
Add-Type @"
using System; using System.Runtime.InteropServices;
public class W32 {
  [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
  [DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr h, int c);
  [DllImport("user32.dll")] public static extern bool SetCursorPos(int x, int y);
  [DllImport("user32.dll")] public static extern void mouse_event(int f, int dx, int dy, int d, int e);
  [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr h, out RECT r);
  [DllImport("user32.dll")] public static extern bool SetProcessDPIAware();
  [StructLayout(LayoutKind.Sequential)] public struct RECT { public int L, T, R, B; }
}
"@ -ErrorAction SilentlyContinue
[W32]::SetProcessDPIAware() | Out-Null
$global:Ev = 'C:\Users\m.alshellah\MAC1-POS-Automation\QA-Database-Reference\Screenshots\Regression-Run91'
New-Item -ItemType Directory -Force $global:Ev | Out-Null
function Get-M { $p = Get-Process Minerets.Shop.MacOne -ErrorAction SilentlyContinue | Where-Object { $_.MainWindowHandle -ne 0 } | Select-Object -First 1; if (-not $p) { return $null }; [System.Windows.Automation.AutomationElement]::FromHandle($p.MainWindowHandle) }
function Show-M { $p = Get-Process Minerets.Shop.MacOne | Where-Object { $_.MainWindowHandle -ne 0 } | Select-Object -First 1; [W32]::ShowWindow($p.MainWindowHandle, 3) | Out-Null; [W32]::SetForegroundWindow($p.MainWindowHandle) | Out-Null; Start-Sleep -Milliseconds 400 }
# Two screens: all positions in the helpers are positions on the screen where MAC1 (or the dialog in $script:H) is now.
# Get-O gives the corner of that screen. Positions read from the window lose it (Get-Texts, Click-E), clicks add it again (Click-XY).
function Get-O { $h = $script:H; if (-not $h) { $h = (Get-Process Minerets.Shop.MacOne | Where-Object { $_.MainWindowHandle -ne 0 } | Select-Object -First 1).MainWindowHandle }; $b = [System.Windows.Forms.Screen]::FromHandle($h).Bounds; if ($b.Width -ne 1920 -or $b.Height -ne 1080) { throw "MAC1 is on a screen of $($b.Width)x$($b.Height), the click positions are for 1920x1080: stopped" }; $b }
function Get-All { $m = Get-M; $m.FindAll([System.Windows.Automation.TreeScope]::Descendants, [System.Windows.Automation.Condition]::TrueCondition) }
function Get-Texts([int]$Max = 400) { $i = 0; $o = Get-O; foreach ($e in Get-All) { $n = $e.Current.Name; if ($n -and $n.Trim()) { $r = $e.Current.BoundingRectangle; if ($r.IsEmpty -or [double]::IsInfinity($r.X)) { continue }; '{0}|{1}|{2},{3},{4},{5}|{6}' -f $e.Current.ControlType.ProgrammaticName.Replace('ControlType.', ''), $n, [int]($r.X - $o.X), [int]($r.Y - $o.Y), [int]$r.Width, [int]$r.Height, $e.Current.AutomationId; $i++; if ($i -ge $Max) { break } } } }
function Get-Region([int]$X1, [int]$Y1, [int]$X2, [int]$Y2) { Get-Texts 2000 | Where-Object { $p = ($_ -split '\|')[2] -split ','; [int]$p[0] -ge $X1 -and [int]$p[0] -le $X2 -and [int]$p[1] -ge $Y1 -and [int]$p[1] -le $Y2 } | ForEach-Object { ($_ -split '\|')[1] } }
function Find-E([string]$Text, [switch]$Like, [int]$Index = 0) { $hits = @(Get-All | Where-Object { if ($Like) { $_.Current.Name -like "*$Text*" } else { $_.Current.Name -eq $Text } }); if ($hits.Count -gt $Index) { return $hits[$Index] }; $null }
function Click-XY([int]$X, [int]$Y) { $o = Get-O; [W32]::SetCursorPos($X + $o.X, $Y + $o.Y) | Out-Null; Start-Sleep -Milliseconds 120; [W32]::mouse_event(2, 0, 0, 0, 0); Start-Sleep -Milliseconds 60; [W32]::mouse_event(4, 0, 0, 0, 0); Start-Sleep -Milliseconds 500 }
function Click-E($E) { $r = $E.Current.BoundingRectangle; $o = Get-O; Click-XY ([int]($r.X - $o.X + $r.Width / 2)) ([int]($r.Y - $o.Y + $r.Height / 2)) }
function Click-T([string]$Text, [switch]$Like, [int]$Index = 0, [int]$Wait = 8) { $t0 = Get-Date; do { $e = Find-E $Text -Like:$Like -Index $Index; if ($e) { Click-E $e; return $true }; Start-Sleep -Milliseconds 500 } while (((Get-Date) - $t0).TotalSeconds -lt $Wait); throw "Not found: $Text" }
function Wait-T([string]$Text, [switch]$Like, [int]$Wait = 20) { $t0 = Get-Date; do { if (Find-E $Text -Like:$Like) { return $true }; Start-Sleep -Milliseconds 700 } while (((Get-Date) - $t0).TotalSeconds -lt $Wait); return $false }
Add-Type @"
using System; using System.Runtime.InteropServices;
public class UK {
  [StructLayout(LayoutKind.Sequential)] public struct KI { public ushort wVk; public ushort wScan; public uint dwFlags; public uint time; public IntPtr ex; }
  [StructLayout(LayoutKind.Explicit, Size = 40)] public struct IN { [FieldOffset(0)] public uint type; [FieldOffset(8)] public KI ki; }
  [DllImport("user32.dll")] public static extern uint SendInput(uint n, IN[] i, int s);
  public static void Type(string t) { foreach (char c in t) { IN[] a = new IN[2]; a[0].type = 1; a[0].ki.wScan = c; a[0].ki.dwFlags = 4; a[1].type = 1; a[1].ki.wScan = c; a[1].ki.dwFlags = 6; SendInput(2, a, Marshal.SizeOf(typeof(IN))); System.Threading.Thread.Sleep(15); } }
}
"@ -ErrorAction SilentlyContinue
function Type-U([string]$S) { [UK]::Type($S); Start-Sleep -Milliseconds 300 }
function Type-S([string]$S) { [System.Windows.Forms.SendKeys]::SendWait($S); Start-Sleep -Milliseconds 300 }
function Shot([string]$Name) { $p = Get-Process Minerets.Shop.MacOne | Where-Object { $_.MainWindowHandle -ne 0 } | Select-Object -First 1; $r = New-Object W32+RECT; [W32]::GetWindowRect($p.MainWindowHandle, [ref]$r) | Out-Null; $w = $r.R - $r.L; $h = $r.B - $r.T; $b = New-Object System.Drawing.Bitmap($w, $h); $g = [System.Drawing.Graphics]::FromImage($b); $g.CopyFromScreen($r.L, $r.T, 0, 0, $b.Size); $f = Join-Path $global:Ev "$Name.png"; $b.Save($f); $g.Dispose(); $b.Dispose(); $f }
