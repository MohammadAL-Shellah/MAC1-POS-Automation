. "$PSScriptRoot\gui.ps1"
function Get-Cred($Who){ $L=@(Get-Content 'C:\Users\m.alshellah\MAC1-POS-Automation\.env')
  if($Who -eq 'QA'){ @((($L -match '^QA_USERNAME=')[0] -split '=',2)[1].Trim(), (($L -match '^QA_PASSWORD=')[0] -split '=',2)[1].Trim()) }
  else { $i=0; while($L[$i] -notmatch '^New_user_dont_have_role:'){ $i++ }; @(($L[$i] -split ':',2)[1].Trim(), ($L[$i+1] -split ':',2)[1].Trim()) } }
function Fill-Cred($Who,[int]$MaxX=9999){ $c=Get-Cred $Who
  $o=Get-O; $ed=@(Get-All | ? { $_.Current.ControlType -eq [Windows.Automation.ControlType]::Edit -and -not $_.Current.BoundingRectangle.IsEmpty -and $_.Current.BoundingRectangle.X-$o.X -lt $MaxX }); $pf=@($ed|?{$_.Current.IsPassword}); $uf=@($ed|?{-not $_.Current.IsPassword})
  if($pf.Count -ne 1 -or $uf.Count -ne 1){ throw 'unexpected form' }
  Click-E $uf[0]; Type-S '{END}{BACKSPACE 30}'; Type-U $c[0]; Click-E $pf[0]; Type-S '{END}{BACKSPACE 30}'; Type-U $c[1]
  $v=$null; $null=$uf[0].TryGetCurrentPattern([Windows.Automation.ValuePattern]::Pattern,[ref]$v); $w=$null; $null=$pf[0].TryGetCurrentPattern([Windows.Automation.ValuePattern]::Pattern,[ref]$w)
  if($v.Current.Value -cne $c[0] -or $w.Current.Value.Length -ne $c[1].Length){ throw 'fields not exact, not submitted' } }
function Switch-User($Who){ Click-XY 40 98; Start-Sleep 2; if(-not (Find-E 'Log out')){ Click-T 'System & Devices'|Out-Null; Start-Sleep 1 }; Click-T 'Log out'|Out-Null
  if(-not (Wait-T 'Login to MAC One' -Wait 12)){ throw 'login page not shown' }; Start-Sleep 1
  if(Find-E 'Login with username/Email'){ Click-T 'Login with username/Email'|Out-Null; Start-Sleep 2 }
  Fill-Cred $Who; Click-T 'Log In'|Out-Null; if(-not (Wait-T 'My companies' -Wait 18)){ Shot 'login_fail'; throw 'login did not finish' }
  Start-Sleep 1; Click-T 'QA - Company '|Out-Null; "company open: $(Wait-T 'Opening Cash Balance' -Wait 20)"; Start-Sleep 5 }
