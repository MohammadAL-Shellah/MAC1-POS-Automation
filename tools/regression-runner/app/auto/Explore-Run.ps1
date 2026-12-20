# Phase 3: safe exploration of MAC1 (Application Understanding -> Autonomous Exploration -> QA Decisions).
# Started by the tool server for a run folder. It runs only the actions of app\data\screen-catalog.json
# (dashboard tabs, filters, search fields, the menu): never a payment, invoice, return, void, Open or Close
# Day, Sync, save or delete. It makes no database connection in any mode (the Phase 1 switch is set).
# Files in <run>\auto: status.json (progress, as for the automatic cases), explore.json (scenarios and
# findings), intel.jsonl and intel\ (records and screenshots), run.log. Keep this file ASCII only.
param(
  [Parameter(Mandatory = $true)][string]$RunDir,
  [Parameter(Mandatory = $true)][string]$RunId,
  [string]$Build = '',
  [Parameter(Mandatory = $true)][ValidateSet('A', 'B')][string]$Mode,
  [int]$MaxActions = 50,
  [int]$BudgetSec = 600,
  [switch]$Force
)
$ErrorActionPreference = 'Stop'
$script:AppDir = Split-Path $PSScriptRoot -Parent
$script:Root = Split-Path $script:AppDir -Parent
$script:DataDir = Join-Path $script:AppDir 'data'
$script:ConfigDir = Join-Path $script:Root 'config'
. (Join-Path $script:AppDir 'lib\Common.ps1')
. (Join-Path $script:AppDir 'lib\Db.ps1')
. (Join-Path $script:AppDir 'lib\Capture.ps1')
. (Join-Path $script:AppDir 'lib\Mac1.ps1')
. (Join-Path $PSScriptRoot 'Mac1Screens.ps1')
. (Join-Path $PSScriptRoot 'Cases.ps1')
foreach ($f in @('Intel', 'Dialogs', 'Session', 'Recovery', 'Understand', 'Decide', 'Explore', 'SmartRecovery', 'Knowledge')) { . (Join-Path $PSScriptRoot "smart\$f.ps1") }
# Exploration never touches the database, also in mode A.
$script:RRNoDb = $true
$script:Mode = $Mode
$script:DbOk = $false; $script:DbWhy = 'exploration makes no database connection'

$Host.UI.RawUI.WindowTitle = 'MAC1 Regression Runner: safe exploration (do not use the PC)'
$script:AutoDir = Join-Path $RunDir 'auto'
if (-not (Test-Path $script:AutoDir)) { New-Item -ItemType Directory -Force -Path $script:AutoDir | Out-Null }
$script:StatusFile = Join-Path $script:AutoDir 'status.json'
$script:RRMac.stopFile = Join-Path $script:AutoDir 'stop.flag'
Remove-Item -LiteralPath $script:RRMac.stopFile -ErrorAction SilentlyContinue
Initialize-RRIntel $script:AutoDir
# A session of 50 actions needs about 2 screenshots per action, 10 for the tours and 2 per recovery.
$script:RRIntel.maxShots = 160
$script:Settings = Get-RRSettings
Initialize-RRLimits
$script:RunDoc = (Read-RRText (Join-Path $RunDir 'run.json')) | ConvertFrom-Json
$script:Ctx = @{ runStart = Get-Date; mac1Version = $Build }
$script:Cur = $null
$script:Status = [ordered]@{ state = 'running'; kind = 'explore'; pid = $PID; startedAt = (Get-Date).ToString('yyyy-MM-dd HH:mm:ss'); updatedAt = ''; current = 'exploration'; currentTitle = 'Safe exploration'
  total = $MaxActions; finished = 0; codes = @(); log = @(); message = ''; mode = $Mode }

function Save-RRStatus {
  $script:Status.updatedAt = (Get-Date).ToString('yyyy-MM-dd HH:mm:ss')
  if ($script:RRExplore) { $script:Status.finished = [int]$script:RRExplore.actions }
  Write-RRText "$($script:StatusFile).tmp" (ConvertTo-RRJson $script:Status 6)
  Move-Item -LiteralPath "$($script:StatusFile).tmp" -Destination $script:StatusFile -Force
}
function Add-RRLog([string]$Text) {
  $line = (Get-Date).ToString('HH:mm:ss') + '  ' + $Text
  Write-Host "  $line"
  $script:Status.log = @($script:Status.log + $line | Select-Object -Last 300)
  try { [System.IO.File]::AppendAllText((Join-Path $script:AutoDir 'run.log'), $line + "`r`n", (New-Object System.Text.UTF8Encoding $false)) } catch { }
  Save-RRStatus
}
$script:RRMac.onLog = { param($t) Add-RRLog $t }
Save-RRStatus

try {
  Add-RRLog "Safe exploration, mode $Mode (no database connection), at most $MaxActions actions in $BudgetSec s. Only dashboard tabs, filters, search fields and the menu are used."
  $found = Find-RRMac1Exe ([string]$script:Settings['mac1Process']) ([string]$script:Settings['mac1Exe'])
  if (-not $found.found -or -not $found.running) { throw 'RR-STOP: MAC1 is not open. Open MAC1 on the dashboard of your branch, then start the exploration again (the exploration does not start MAC1).' }
  $null = Connect-RRMac1 ([string]$script:Settings['mac1Process']) $found.path 60 ([string]$found.aumid)
  Show-RRMac1
  $sc = Assert-RRSession 'before the exploration' -Full
  if ($sc.state -eq 'Unknown') { $sc = Wait-RRSessionFix $sc 'before the exploration' }
  if ($sc.state -ne 'Authenticated') { throw "RR-STOP: the MAC1 session could not be proven ($($sc.reason))." }
  $x = Invoke-RRExploreSession (Join-Path $script:AutoDir 'explore.json') -MaxActions $MaxActions -BudgetSec $BudgetSec -Force:$Force -Build $Build
  $s = $x.summary
  $script:Status.state = 'done'
  $script:Status.message = "Exploration finished: $($s.executed) action(s) run, $($s.skipped) skipped, $($s.findings) finding(s) ($($s.newFindings) new)$(if ($s.notCompared) { "; $($s.notCompared) cross-tab check(s) not compared (a figure was not read; not counted as findings)" })$(if ($x.stoppedReason) { '; stopped: ' + $x.stoppedReason })."
  Add-RRLog $script:Status.message
} catch {
  $msg = $_.Exception.Message
  if ($msg -like 'RR-STOP:*') { $script:Status.state = 'stopped'; $script:Status.message = $msg.Substring(8).Trim() }
  else { $script:Status.state = 'error'; $script:Status.message = $msg }
  if ($script:RRExplore) { $script:RRExplore.stoppedReason = $script:Status.message; try { Save-RRExplore } catch { } }
  Add-RRLog "Stopped: $($script:Status.message)"
} finally {
  $script:Status.current = ''
  Save-RRStatus
  Remove-Item -LiteralPath $script:RRMac.stopFile -ErrorAction SilentlyContinue
}
