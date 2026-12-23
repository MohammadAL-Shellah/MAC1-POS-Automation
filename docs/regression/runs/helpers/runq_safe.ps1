param([string]$Q,[string]$Out,[int]$MaxWait=40,[int]$NeedIdle=12)
$ErrorActionPreference='Stop'
Add-Type -AssemblyName System.Windows.Forms,System.Drawing
Add-Type 'using System;using System.Runtime.InteropServices;public static class SG{[StructLayout(LayoutKind.Sequential)]struct L{public uint s;public uint t;}[DllImport("user32.dll")]static extern bool GetLastInputInfo(ref L l);public static int Idle(){L l=new L();l.s=8;GetLastInputInfo(ref l);return (int)((uint)Environment.TickCount-l.t)/1000;}[DllImport("user32.dll")]public static extern IntPtr GetForegroundWindow();[DllImport("user32.dll")]public static extern bool SetForegroundWindow(IntPtr h);[DllImport("user32.dll")]public static extern uint GetWindowThreadProcessId(IntPtr h,out uint p);[DllImport("user32.dll")]static extern bool AttachThreadInput(uint a,uint b,bool c);[DllImport("kernel32.dll")]static extern uint GetCurrentThreadId();public static uint Pid(IntPtr h){uint p;GetWindowThreadProcessId(h,out p);return p;}public static void Front(IntPtr h){uint p;uint a=GetWindowThreadProcessId(GetForegroundWindow(),out p);uint c=GetCurrentThreadId();AttachThreadInput(c,a,true);SetForegroundWindow(h);AttachThreadInput(c,a,false);}[DllImport("user32.dll")]public static extern bool ShowWindow(IntPtr h,int c);[DllImport("user32.dll")]public static extern void keybd_event(byte k,byte s,int f,int e);}'
$t0=Get-Date; while([SG]::Idle() -lt $NeedIdle){ if(((Get-Date)-$t0).TotalSeconds -gt $MaxWait){ "USER ACTIVE, nothing sent ($Q)"; return }; Start-Sleep 1 }
$f='C:\Users\m.alshellah\MAC1-POS-Automation\QA-Database-Reference\Database-Queries\US-432-Closing-Day.sql'
$L=@(Get-Content $f); $i=[array]::IndexOf($L,"-- $Q"); if($i -lt 0){throw 'no block'}
$from=$i+1; while($L[$from-1] -like '--*'){$from++}; $to=$from; while($L[$to-1] -ne 'GO'){$to++}; $to--
foreach($n in 1..12){ $p=Get-Process Ssms|? {$_.MainWindowHandle -ne 0 -and $_.MainWindowTitle}|select -First 1; if($p){break}; Start-Sleep 1 }; if(-not $p){ throw "SSMS has no titled window" }; $h=$p.MainWindowHandle
if($p.MainWindowTitle -notlike 'US-432-Closing-Day.sql*'){ throw "SSMS front tab: $($p.MainWindowTitle)" }
function G { if([SG]::GetForegroundWindow() -ne $h){ throw 'SSMS is not in front: stopped, no more keys sent' } }
function P([byte[]]$k){ G; foreach($x in $k){[SG]::keybd_event($x,0,0,0)}; Start-Sleep -Milliseconds 60; [array]::Reverse($k); foreach($x in $k){[SG]::keybd_event($x,0,2,0)}; Start-Sleep -Milliseconds 200 }
[SG]::ShowWindow($h,3)|Out-Null; [SG]::Front($h); Start-Sleep 1
Add-Type -AssemblyName UIAutomationClient,UIAutomationTypes
$AE=[Windows.Automation.AutomationElement]; $bc=New-Object Windows.Automation.PropertyCondition($AE::ControlTypeProperty,[Windows.Automation.ControlType]::Button)
foreach($w in 1..4){ $fg=[SG]::GetForegroundWindow(); $own=([SG]::Pid($fg) -eq $p.Id)
  "front: '$($AE::FromHandle($fg).Current.Name)' ssms-owned $own"
  foreach($win in @($fg,$h)){ if([SG]::Pid($win) -ne $p.Id){continue}; $y=$AE::FromHandle($win).FindAll('Descendants',$bc)|? {$_.Current.Name -in 'Yes','&Yes','Yes to All'}|select -First 1; if($y){ $y.GetCurrentPattern([Windows.Automation.InvokePattern]::Pattern).Invoke(); 'reloaded'; Start-Sleep 2; break } }
  if([SG]::GetForegroundWindow() -eq $h -and $w -ge 2){break}; if(-not $own){[SG]::Front($h)}; Start-Sleep 1 }
P @(0x1B); P @(0x11,0x47); Start-Sleep -Milliseconds 800
[Windows.Forms.SendKeys]::SendWait("$from"); [Windows.Forms.SendKeys]::SendWait('{ENTER}'); Start-Sleep -Milliseconds 500
P @(0x24); G; [Windows.Forms.SendKeys]::SendWait(('+{DOWN}'*($to-$from+1))); Start-Sleep -Milliseconds 400; G; [Windows.Forms.SendKeys]::SendWait('{F5}'); Start-Sleep 4; G
$s=[Windows.Forms.Screen]::FromHandle($h).Bounds; $b=New-Object Drawing.Bitmap $s.Width,$s.Height; $g=[Drawing.Graphics]::FromImage($b); $g.CopyFromScreen($s.X,$s.Y,0,0,$b.Size); $b.Save($Out); $g.Dispose(); $b.Dispose()
"$Q lines $from-$to at $(Get-Date -f HH:mm:ss)"



