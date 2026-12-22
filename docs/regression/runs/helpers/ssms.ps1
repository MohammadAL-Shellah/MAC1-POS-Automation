# Run a block of the story SQL file in SSMS (the file is already open there) and take a screenshot of the result.
param([int]$From, [int]$To, [string]$Shot, [switch]$Reload)
Add-Type -AssemblyName System.Windows.Forms, System.Drawing
Add-Type @"
using System; using System.Runtime.InteropServices;
public class K {
  [DllImport("user32.dll")] public static extern void keybd_event(byte k, byte s, int f, int e);
  [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
  [DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr h, int c);
  [DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow();
  [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr h, out R r);
  [StructLayout(LayoutKind.Sequential)] public struct R { public int L, T, Ri, B; }
}
"@ -ErrorAction SilentlyContinue
function Press([byte[]]$keys) { foreach ($k in $keys) { [K]::keybd_event($k, 0, 0, 0) }; Start-Sleep -Milliseconds 60; [array]::Reverse($keys); foreach ($k in $keys) { [K]::keybd_event($k, 0, 2, 0) }; Start-Sleep -Milliseconds 200 }
$p = Get-Process Ssms | Where-Object { $_.MainWindowHandle -ne 0 } | Select-Object -First 1
[K]::ShowWindow($p.MainWindowHandle, 3) | Out-Null; [K]::SetForegroundWindow($p.MainWindowHandle) | Out-Null; Start-Sleep 1
Add-Type -AssemblyName UIAutomationClient, UIAutomationTypes
for ($w = 0; $w -lt 6; $w++) {
  $root = [System.Windows.Automation.AutomationElement]::FromHandle($p.MainWindowHandle)
  $yes = $root.FindAll([System.Windows.Automation.TreeScope]::Descendants, (New-Object System.Windows.Automation.PropertyCondition([System.Windows.Automation.AutomationElement]::ControlTypeProperty, [System.Windows.Automation.ControlType]::Button))) | Where-Object { $_.Current.Name -in @('Yes', '&Yes', 'Yes to All') } | Select-Object -First 1
  if ($yes) { ($yes.GetCurrentPattern([System.Windows.Automation.InvokePattern]::Pattern)).Invoke(); Start-Sleep 2; 'reloaded'; break }
  Start-Sleep 1
}
Press @(0x1B)                         # Esc
Press @(0x11, 0x47); Start-Sleep 1    # Ctrl+G
[System.Windows.Forms.SendKeys]::SendWait("$From"); Start-Sleep 0.3; [System.Windows.Forms.SendKeys]::SendWait('{ENTER}'); Start-Sleep 0.5
Press @(0x24)                         # Home
$n = $To - $From + 1; [System.Windows.Forms.SendKeys]::SendWait(('+{DOWN}' * $n)); Start-Sleep 0.5
[System.Windows.Forms.SendKeys]::SendWait('{F5}'); Start-Sleep 7
if ($Shot) {
  $r = New-Object K+R; [K]::GetWindowRect($p.MainWindowHandle, [ref]$r) | Out-Null
  $sc = [System.Windows.Forms.Screen]::FromHandle($p.MainWindowHandle).Bounds
  $b = New-Object System.Drawing.Bitmap($sc.Width, $sc.Height); $g = [System.Drawing.Graphics]::FromImage($b); $g.CopyFromScreen($sc.X, $sc.Y, 0, 0, $b.Size)
  $f = "C:\Users\m.alshellah\MAC1-POS-Automation\QA-Database-Reference\Screenshots\Regression-Run91\$Shot.png"; $b.Save($f); $g.Dispose(); $b.Dispose(); $f
}
