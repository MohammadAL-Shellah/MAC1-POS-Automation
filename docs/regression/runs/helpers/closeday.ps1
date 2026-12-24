. 'C:\Users\m.alshellah\MAC1-POS-Automation\docs\regression\runs\helpers\flow.ps1'
# US-432 Close Day helpers: open the sign-in panel, sign in as the QA user, print the visible texts
function T([int]$X1=0,[int]$X2=2000,[int]$Y1=33,[int]$Y2=1080){ Get-Texts 900 | ? { $q=($_ -split '\|')[2].Split(','); [int]$q[0] -ge $X1 -and [int]$q[0] -lt $X2 -and [int]$q[1] -ge $Y1 -and [int]$q[1] -lt $Y2 } | % { $a=$_ -split '\|'; "$($a[1]) @$($a[2])" } }
function Open-Panel { Click-XY 48 98; if(-not (Wait-T 'Close Day' -Wait 6)){ throw 'menu not open' }; Start-Sleep -Milliseconds 600; Click-T 'Close Day'|Out-Null; if(-not (Wait-T 'Sign In' -Wait 6)){ throw 'no sign-in panel' }; Start-Sleep -Milliseconds 600 }
function Enter-CloseDay { Open-Panel; Fill-Cred QA 460; Click-T 'Sign In'|Out-Null; if(-not (Wait-T 'Opened Working Days' -Wait 15)){ Shot 'enter_fail'; throw 'list not shown' }; Start-Sleep 1 }

# Close the oldest open day. -Date as on the list ('November 17, 2026'); -Count copy|denoms|<number>|+n|-n (delta to the system amount); -Left amount or ''.
# Stops before the confirm button when any value is not the expected one. Shots are named <Tag>_1 to <Tag>_6.
function Txt($x1,$x2,$y1,$y2){ (T $x1 $x2 $y1 $y2 | % { ($_ -split ' @')[0] } | ? { $_.Trim() }) -join ' ' }
function Num($s){ [decimal](($s -replace '[^\d\.\-]','')) }
function Close-WD([string]$Date,[string]$Tag,[string]$Count='copy',[string]$Left='',[string]$Note='',[switch]$StopAtPanel,[switch]$InList){
  if(-not $InList){ Enter-CloseDay }
  if((Txt 30 190 300 335) -notmatch [regex]::Escape($Date)){ throw "oldest day is not $Date" }
  Click-XY 700 320; if(-not (Wait-T 'Holding Vouchers' -Wait 8)){ throw 'day not open' }; Start-Sleep 1; Shot "${Tag}_1_holding"|Out-Null
  "holding: $(Txt 20 1640 225 700)"
  Click-T 'Next'|Out-Null; Start-Sleep 1
  $sys=Num (Txt 700 860 258 292); "system cash $sys"
  if($Count -eq 'copy'){ Click-XY 869 276; $c=$sys }
  elseif($Count -eq 'denoms'){ $c=$sys; Click-XY 1000 276; Start-Sleep -Milliseconds 500; Click-T 'Denominations'|Out-Null; Start-Sleep 1; $rest=$sys; $i=0
    foreach($d in 500,200,100,50,20,10,5,2,1,0.5){ $q=[int][math]::Floor($rest/$d); $rest-=$q*$d; if($q){ Click-XY 229 (312+65*$i); Type-S '{END}{BACKSPACE 4}'; Type-U "$q" }; $i++ }
    Start-Sleep 1; Shot "${Tag}_2a_denoms"|Out-Null; "denoms total: $(Txt 310 425 150 200) rest $rest"; Click-T 'Confirm'|Out-Null; $c=$sys-$rest }
  else { $c= if($Count -match '^[+-]'){ $sys+[decimal]$Count } else { [decimal]$Count }; Click-XY 1000 276; Start-Sleep -Milliseconds 500; Type-S '{END}{BACKSPACE 14}'; Type-U "$c" }
  Start-Sleep 1; Shot "${Tag}_2_counted"|Out-Null; "counted: $(Txt 20 1260 255 960)"; "foot: $(Txt 20 1260 960 1010)"
  Click-T 'Next'|Out-Null; Start-Sleep 1; $l=0
  if($Left){ $l=[decimal]$Left; Click-XY 1130 321; Start-Sleep -Milliseconds 600; Type-S '{END}{BACKSPACE 6}'; Type-U $Left; Start-Sleep 1 }
  Shot "${Tag}_3_deposit"|Out-Null; $tot=Num (Txt 1123 1240 215 255); $dep=Num (Txt 1085 1240 380 430); "total $tot left $l deposit $dep | $(Txt 20 1260 440 960)"
  if($tot -ne $c -or $dep -ne ($c-$l)){ throw "unexpected amounts, not closed (counted $c left $l)" }
  Confirm-WD -Tag $Tag -Note $Note -StopAtPanel:$StopAtPanel }
function Confirm-WD([string]$Tag,[string]$Note='',[switch]$StopAtPanel){
  Click-T 'Close Day'|Out-Null; Start-Sleep 2; Shot "${Tag}_4_lock_panel"|Out-Null; "panel: $(Txt 20 440 40 420)"
  if($StopAtPanel){ return }
  if(-not (Find-E '^Lock' -Like) -and -not (Find-E 'Lock ' -Like)){ throw 'no lock panel' }
  Click-XY 345 992; if(-not (Wait-T 'END OF DAY Z-REPORT SUMMARY' -Wait 15)){ Shot "${Tag}_fail"|Out-Null; throw 'no Z-Report' }
  Start-Sleep 1; Shot "${Tag}_5_zreport"|Out-Null; "z: $(Txt 20 1640 120 900)"
  if($Note){ Click-T 'Add note'|Out-Null; Start-Sleep 1; Click-XY 960 520; Type-U $Note; Click-T 'Save'|Out-Null; Start-Sleep 1 }
  Click-T 'Finish'|Out-Null; Wait-T 'Cash Register' -Wait 10|Out-Null; Start-Sleep 5; Shot "${Tag}_6_dashboard"|Out-Null; "dashboard: $(Txt 1340 1920 380 420)" }
# Choose an action (Keep for next day|Complete|Void) for one voucher on Holding Vouchers and answer Yes. Then Finish-WD goes on from there to the end.
function Act-Voucher([string]$Wo,[string]$Action,[string]$Tag){
  $e=Find-E $Wo; if(-not $e){ throw "voucher $Wo not listed" }; Click-XY 51 ([int]($e.Current.BoundingRectangle.Y-(Get-O).Y)+19); Start-Sleep 1; "sel: $(Txt 20 1640 205 260)"; Shot "${Tag}_select"|Out-Null
  Click-T $Action|Out-Null; Start-Sleep 2; Shot "${Tag}_question"|Out-Null; "question: $(Txt 690 1240 480 640)"; if(-not (Find-E 'Yes')){ throw 'no question' }
  Click-T 'Yes'|Out-Null; Start-Sleep 2; Shot "${Tag}_after"|Out-Null; "after: $(Txt 20 1640 205 700)"; "foot: $(Txt 20 1260 880 1010)" }
function Finish-WD([string]$Tag,[string]$Left=''){
  Click-XY 1535 993; Start-Sleep 2; if(-not (Find-E 'Total Counted Cash') -and -not (Find-E 'Open Cash Drawer')){ Click-XY 1535 993; Start-Sleep 2 }; if(-not (Find-E 'Open Cash Drawer')){ throw 'not on Counted Payment' }
  $sys=Num (Txt 700 860 258 292); "system cash $sys"; Click-XY 869 276; Start-Sleep 1; Shot "${Tag}_2_counted"|Out-Null; "counted: $(Txt 20 1260 255 960)"
  Click-T 'Next'|Out-Null; Start-Sleep 1; $l=0; if($Left){ $l=[decimal]$Left; Click-XY 1130 321; Start-Sleep -Milliseconds 600; Type-S '{END}{BACKSPACE 6}'; Type-U $Left; Start-Sleep 1 }
  Shot "${Tag}_3_deposit"|Out-Null; $tot=Num (Txt 1123 1240 215 255); $dep=Num (Txt 1085 1240 380 430); "total $tot deposit $dep"; if($tot -ne $sys -or $dep -ne ($sys-$l)){ throw 'unexpected amounts, not closed' }
  Confirm-WD -Tag $Tag }
# Save the printed document: types the full path in the 'Save Print Output As' dialog, only while that dialog is in front. -Name without extension.
function Save-Print([string]$Name){
  $f="C:\Users\m.alshellah\MAC1-POS-Automation\QA-Database-Reference\Screenshots\US-432-Closing-Day\raw\$Name.pdf"; $AE=[Windows.Automation.AutomationElement]; $main=$script:H
  $w=[IntPtr]::Zero; foreach($i in 1..30){ $g=[FG]::GetForegroundWindow(); if($AE::FromHandle($g).Current.Name -eq 'Save Print Output As'){ $w=$g; break }; Start-Sleep -Milliseconds 500 }
  if($w -eq [IntPtr]::Zero){ return 'print dialog is not in front' }
  $script:H=$w; try { Start-Sleep 1; $r=$AE::FromHandle($w).Current.BoundingRectangle; $o=Get-O; Click-XY ([int]($r.X-$o.X)+390) ([int]($r.Y-$o.Y)+397); Type-S '{END}{BACKSPACE 200}'; Type-U $f; Start-Sleep 1; Click-XY ([int]($r.X-$o.X)+783) ([int]($r.Y-$o.Y)+501) } finally { $script:H=$main }
  Start-Sleep 3; if(Test-Path $f){ "saved $((Get-Item $f).Length) bytes" } else { "not saved: $f" } }
# On the Payment screen: type a cash amount on the keypad and confirm. Stops when Total With VAT or the typed value differs. -Name of the saved receipt pdf.
function Pay-Cash([string]$Amount,[string]$Tag){
  $k=@{'7'=@(1467,830);'8'=@(1640,830);'9'=@(1813,830);'4'=@(1467,882);'5'=@(1640,882);'6'=@(1813,882);'1'=@(1467,934);'2'=@(1640,934);'3'=@(1813,934);'0'=@(1640,986);'.'=@(1813,986)}
  $tot=Num (Txt 450 575 205 230); if($tot -ne [decimal]$Amount){ throw "total is $tot" }
  foreach($c in $Amount.ToCharArray()){ Click-XY $k["$c"][0] $k["$c"][1]; Start-Sleep -Milliseconds 300 }
  Start-Sleep -Milliseconds 700; Shot "${Tag}_pay"|Out-Null; $v=Num (Txt 610 900 900 945); if($v -ne $tot){ throw "typed $v" }
  $script:H=(Get-Process Minerets.Shop.MacOne).MainWindowHandle; Click-XY 984 984; Start-Sleep 5; Save-Print "${Tag}_receipt" }

# After Pay-Cash: closes 'Printer Unavailable', Share Options and 'Printing failed', then goes back until the Dashboard is shown.
function End-Pay {
  foreach($i in 1..12){
    if(Find-E 'Printer Unavailable'){ Click-XY 812 651 } elseif(Find-E 'Printing failed' -Like){ Click-XY 1132 488 } elseif(Find-E 'Share Options'){ Click-XY 341 71 }
    elseif(Find-E 'Cash Register'){ return 'dashboard' } else { Start-Sleep 1; if($i -gt 4){ Click-XY 42 72 } }
    Start-Sleep 2 }
  Shot 'endpay_fail'|Out-Null; throw 'dashboard not reached' }
# New work order for a vehicle without an open one: stops on the WO screen (Bay-02). Use Add-Item '<search text>' then Click-XY 1757 1000.
function New-WO([string]$Plate){
  Click-XY 48 98; Start-Sleep 2; Click-XY 357 281; if(-not (Wait-T 'Vehicles List' -Wait 8)){ throw 'no vehicles list' }; Start-Sleep 1
  Click-XY 520 634; Type-U $Plate; Start-Sleep 1; Click-XY 486 959; Start-Sleep 3; if(-not (Find-E $Plate)){ throw 'vehicle not found' }; Click-XY 1400 230; Start-Sleep 1
  foreach($i in 1..2){ if(Find-E 'Vehicles List'){ Click-XY 1655 963; Start-Sleep 3 } }
  if(Find-E 'Assign Bay'){ Click-XY 480 343; Start-Sleep 1; Click-XY 1435 992; Start-Sleep 4 }
  "wo: $(Txt 0 260 50 100)" }

# From the Dashboard: Return Invoice > Full Return for one invoice (cash, Customer Return). Stops before Submit unless -Submit.
function Full-Return([string]$Inv,[string]$Tag,[switch]$Submit){
  Click-XY 48 98; Start-Sleep 2; if(-not (Find-E 'Return Invoice')){ Click-T 'Operations'|Out-Null; Start-Sleep 1 }; Click-T 'Return Invoice'|Out-Null; Start-Sleep 4
  Click-T 'Full Return'|Out-Null; Start-Sleep 3; Click-XY 1000 171; Type-U $Inv; Start-Sleep 3; Click-XY 320 285; Start-Sleep 1; Click-T 'Customer Return'|Out-Null; Start-Sleep 1; Click-XY 697 283; Start-Sleep 2
  Shot "${Tag}_ready"|Out-Null; $t=Txt 0 1940 33 340; "ready: $t"; if($t -notmatch $Inv -or $t -notmatch 'Customer Return'){ throw 'return not ready' }
  if($Submit){ Click-T 'Submit'|Out-Null; Start-Sleep 4; Shot "${Tag}_submit"|Out-Null; "after: $((Txt 0 1940 33 1040) -replace '^.*Cancel Submit','')" } }

# From the Dashboard with today closed: Open Day, check the reopen message, press Ok. Shots <Tag>_msg and <Tag>_open.
function Reopen-WD([string]$Tag){
  Click-XY 48 98; Start-Sleep 2; Click-XY 77 270; Start-Sleep 3; if(-not (Find-E 'are you sure you want to reopen it?' -Like)){ Shot "${Tag}_nomsg"|Out-Null; throw "no reopen message: $((Txt 0 1940 33 1040) -replace '^.*Net VAT','')" }
  Shot "${Tag}_msg"|Out-Null; Click-T 'Ok'|Out-Null; Start-Sleep 2; Shot "${Tag}_toast"|Out-Null; Start-Sleep 5; Shot "${Tag}_open"|Out-Null; "reopened: $(Txt 1340 1920 240 420)" }

# Split payment: replaces the filled amount on the keypad and adds this part with Confirm Payment. The method tile and its fields are chosen before.
function Add-Part([string]$Amount,[string]$Tag){
  $k=@{'7'=@(1467,830);'8'=@(1640,830);'9'=@(1813,830);'4'=@(1467,882);'5'=@(1640,882);'6'=@(1813,882);'1'=@(1467,934);'2'=@(1640,934);'3'=@(1813,934);'0'=@(1640,986);'.'=@(1813,986)}
  1..7 | % { Click-XY 1860 766 }; foreach($c in $Amount.ToCharArray()){ Click-XY $k["$c"][0] $k["$c"][1]; Start-Sleep -Milliseconds 250 }
  Start-Sleep 1; Shot "${Tag}_part"|Out-Null; $v=(Txt 1384 1850 740 772); if((Num $v) -ne [decimal]$Amount){ throw "typed $v" }
  Click-XY 984 984; Start-Sleep 3; Shot "${Tag}_added"|Out-Null; "remaining $(Txt 440 575 425 470)| lines $(Txt 60 575 473 800)" }

# Dashboard tabs Overview, WO info and Cash: one shot and the texts of each. Ends on Overview.
function Dash-Tabs([string]$Tag){ foreach($t in @(@('overview',58),@('wo',238),@('cash',328))){ Click-XY $t[1] 165; Start-Sleep 3; Shot "${Tag}_$($t[0])"|Out-Null; "[$($t[0])] $(Txt 0 1930 230 1040)" }; Click-XY 58 165; Start-Sleep 1 }

# Bring MAC1 to the front when another window took it (minimise, restore), only when the user is idle.
function Resume-M { $t=Get-Date; while([FG]::Idle() -lt 6){ if(((Get-Date)-$t).TotalSeconds -gt 40){ throw 'USER ACTIVE: nothing sent' }; Start-Sleep 1 }; if([FG]::GetForegroundWindow() -eq $script:H){ return }; [W32]::ShowWindow($script:H,6)|Out-Null; Start-Sleep -Milliseconds 700; [W32]::ShowWindow($script:H,9)|Out-Null; Start-Sleep -Milliseconds 700; Start-M }

# On POS Permissions with Branch Manager selected: tap the state of one permission until it is the wanted one (None > Allow > Access card > Deny).
function Set-Perm([string]$Name,[string]$Want){
  $e=Get-Texts 900 | ? { ($_ -split '\|')[1] -eq $Name -and [int](($_ -split '\|')[2].Split(',')[0]) -gt 300 } | select -First 1; if(-not $e){ throw "$Name not found" }
  $p=($e -split '\|')[2].Split(','); $x= if([int]$p[0] -lt 1000){1056}else{1845}; $y=[int]$p[1]+14
  foreach($i in 1..5){ $s=(Txt ($x-50) ($x+45) ($y-20) ($y+2)) -replace '[^\w ]',''; if($s.Trim() -eq $Want){ return "$Name = $Want" }; Click-XY $x $y; Start-Sleep -Milliseconds 900 }; throw "$Name stays $s" }

# From the Dashboard: menu group > entry. Then Open-Perm selects a POS screen by its list name and Branch Manager.
function Open-Menu([string]$Group,[string]$Item,[int]$Wait=4){ Click-XY 48 98; if(-not (Wait-T 'Quick Access' -Wait 6)){ throw 'no menu' }; Start-Sleep 1; if(-not (Find-E $Item)){ Click-T $Group|Out-Null; Start-Sleep 1 }; Click-T $Item|Out-Null; Start-Sleep $Wait }
function Open-Perm([string]$Screen){ $e=Get-Texts 900 | ? { ($_ -split '\|')[1] -eq $Screen -and [int](($_ -split '\|')[2].Split(',')[0]) -lt 200 } | select -First 1; if(-not $e){ throw "screen $Screen" }; $p=($e -split '\|')[2].Split(','); Click-XY 60 ([int]$p[1]+8); Start-Sleep 2; Click-T 'Branch Manager'|Out-Null; Start-Sleep 1; $h=Txt 330 900 170 200; if($h -notlike "*on $Screen*"){ throw "opened $h" }; $h }
function Save-Perm { Click-T 'Save changes'|Out-Null; Start-Sleep 3 }
# Sign in to Close Day as -Who, open the oldest day, give every pending voucher Keep, and stop on Counted Payment.
function To-Count([string]$Who='QA',[string]$Tag='tocount'){
  Open-Panel; Fill-Cred $Who 460; Click-T 'Sign In'|Out-Null; if(-not (Wait-T 'Opened Working Days' -Wait 15)){ throw 'no list' }; Start-Sleep 1; Click-XY 700 320; if(-not (Wait-T 'Holding Vouchers' -Wait 8)){ throw 'day not open' }; Start-Sleep 1; Shot "${Tag}_holding"|Out-Null
  if(-not (Find-E 'There is no pending voucher')){ Click-XY 51 238; Start-Sleep 1; Click-T 'Keep for next day'|Out-Null; Start-Sleep 2; Click-T 'Yes'|Out-Null; Start-Sleep 2 }
  foreach($i in 1..3){ if(Find-E 'Open Cash Drawer'){ break }; Click-XY 1535 993; Start-Sleep 2 }; if(-not (Find-E 'Open Cash Drawer')){ throw 'not on Counted Payment' }; "on Counted Payment" }
# Leave Close Day from any step without closing: arrow, discard Yes, list, Dashboard.
function Exit-CloseDay { foreach($i in 1..5){ if(Find-E 'Cash Register'){ return 'dashboard' }; if(Find-E 'You do not have permission to perform this action'){ Click-XY 1133 488 } elseif(Find-E 'Yes'){ Click-T 'Yes'|Out-Null } else { Click-XY 42 72 }; Start-Sleep 3 }; throw 'dashboard not reached' }

# Guard with memory of our own last input: a window that took the front without any user input is put back once; real user input still stops the script.
$script:LastIn=$null
function Guard {
  if([FG]::GetForegroundWindow() -eq $script:H){ $script:LastIn=Get-Date; return }
  $p=0; [FG]::GetWindowThreadProcessId([FG]::GetForegroundWindow(),[ref]$p)|Out-Null; $n=(Get-Process -Id $p -ErrorAction SilentlyContinue).ProcessName; $idle=[FG]::Idle()
  if($n -eq 'Code' -and $script:LastIn -and $idle -ge [math]::Floor(((Get-Date)-$script:LastIn).TotalSeconds)-1){
    [W32]::ShowWindow($script:H,6)|Out-Null; Start-Sleep -Milliseconds 500; [W32]::ShowWindow($script:H,3)|Out-Null; Start-Sleep -Milliseconds 500; [FG]::Front($script:H); Start-Sleep -Milliseconds 700
    if([FG]::GetForegroundWindow() -eq $script:H){ Write-Host "(front taken back from $n)"; $script:LastIn=Get-Date; return } }
  throw "MAC1 is not in front ($n, idle $idle): stopped" }

# Mouse wheel over a point (negative = down).
function Wheel([int]$X,[int]$Y,[int]$Clicks){ Guard; $o=Get-O; [W32]::SetCursorPos($X+$o.X,$Y+$o.Y)|Out-Null; Start-Sleep -Milliseconds 150; foreach($i in 1..[math]::Abs($Clicks)){ [WH]::Roll($(if($Clicks -lt 0){-120}else{120})); Start-Sleep -Milliseconds 80 }; Start-Sleep -Milliseconds 700 }
if(-not ('WH' -as [type])){ Add-Type 'using System;using System.Runtime.InteropServices;public static class WH{[DllImport("user32.dll")]static extern void mouse_event(int f,int x,int y,int d,int e);public static void Roll(int d){mouse_event(0x800,0,0,d,0);}}' }

# Operational Setting (from the Dashboard). Set-Op '<label>' '<option>' picks a radio under a label; Set-Tog '<label>' On|Off reads the colour of the switch first; Set-Num types a value. Save-Op saves.
function Open-Op { Open-Menu 'Administration' 'Operational Setting'; if(-not (Find-E 'Operational Setting')){ throw 'not on Operational Setting' }; Wheel 960 700 -8 }
function Lbl([string]$L){ $e=Get-Texts 900 | ? { ($_ -split '\|')[1] -eq $L -and [int](($_ -split '\|')[2].Split(',')[1]) -gt 100 -and [int](($_ -split '\|')[2].Split(',')[1]) -lt 900 } | select -First 1; if(-not $e){ throw "label $L not visible" }; [int](($e -split '\|')[2].Split(',')[1]) }
function Px([int]$X,[int]$Y){ $b=New-Object Drawing.Bitmap 1,1; $g=[Drawing.Graphics]::FromImage($b); $o=Get-O; $g.CopyFromScreen($X+$o.X,$Y+$o.Y,0,0,$b.Size); $c=$b.GetPixel(0,0); $g.Dispose(); $b.Dispose(); $c }
function Set-Op([string]$L,[string]$Opt){ $y=Lbl $L; $e=Get-Texts 900 | ? { $q=($_ -split '\|'); $p=$q[2].Split(','); $q[1] -eq $Opt -and [int]$p[1] -gt $y -and [int]$p[1] -lt $y+150 } | select -First 1; if(-not $e){ throw "option $Opt" }; $oy=[int]($e -split '\|')[2].Split(',')[1]+8; Click-XY 43 $oy; Start-Sleep 1; $c=Px 43 $oy; if($c.B -lt 180 -or $c.R -gt 130){ throw "$L not set ($c)" }; "$L = $Opt" }
function Tog([string]$L){ $y=(Lbl $L)+18; $c=Px 1853 $y; if($c.B -gt 180 -and $c.R -lt 130){ 'On' } else { 'Off' } }
function Set-Tog([string]$L,[string]$Want){ if((Tog $L) -ne $Want){ Click-XY 1866 ((Lbl $L)+18); Start-Sleep 1 }; if((Tog $L) -ne $Want){ throw "$L not $Want" }; "$L = $Want" }
function Set-Num([string]$L,[string]$V,[int]$Dy=62){ Click-XY 700 ((Lbl $L)+$Dy); Type-S '{END}{BACKSPACE 10}'; Type-U $V; Start-Sleep 1; "$L <- $V" }
function Save-Op([string]$Tag){ Shot "${Tag}_set"|Out-Null; Click-XY 1441 988; Start-Sleep 2; Shot "${Tag}_saved"|Out-Null; "save: $(Txt 0 1940 880 960) $(Txt 690 1240 430 660)"; Start-Sleep 2; foreach($i in 1..3){ if(Find-E 'Cash Register'){ break }; if(Find-E 'Yes'){ throw 'question on leaving' }; Click-XY 38 64; Start-Sleep 3 }; "dash $([bool](Find-E 'Cash Register'))" }

# Run one block of the story SQL file in SSMS: RQ C3 opA  -> mac1-shots\C3_opA.png
function RQ([string]$Q,[string]$Tag){ & 'C:\Users\m.alshellah\MAC1-POS-Automation\docs\regression\runs\helpers\runq_safe.ps1' -Q $Q -Out "$env:LOCALAPPDATA\Temp\mac1-shots\${Q}_$Tag.png" -NeedIdle 3 | select -Last 1 }

# System & Devices > Sync from the Dashboard, then close the message and the menu.
function Sync-M { Click-XY 48 98; Start-Sleep 2; if(-not (Find-E 'Sync')){ Click-T 'System & Devices'|Out-Null; Start-Sleep 2 }; Click-T 'Sync'|Out-Null; "sync $(Wait-T 'Sync Completed' -Wait 20)"; Click-XY 960 589; Start-Sleep 2; if(Find-E 'Quick Access'){ Click-XY 404 100; Start-Sleep 2 } }
