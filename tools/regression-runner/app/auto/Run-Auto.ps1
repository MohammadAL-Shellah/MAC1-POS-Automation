# Automatic run: drives MAC1 through the automatic cases and writes their results for the tool page.
# Started by the tool server in its own PowerShell process, so the page stays responsive.
# Files in <run>\auto: status.json (progress and log), results.json (one result per case), stop.flag (Stop button).
# Keep this file ASCII only.
param(
  [Parameter(Mandatory = $true)][string]$RunDir,
  [Parameter(Mandatory = $true)][string]$RunId,
  [string]$Build = '',
  [string]$Tester = '',
  [Parameter(Mandatory = $true)][string]$Codes,
  # A = Execute Full Regression (UI and DB checks), B = Execute Without DB Checks (no database connection).
  [Parameter(Mandatory = $true)][ValidateSet('A', 'B')][string]$Mode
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
. (Join-Path $script:AppDir 'lib\Mac1Local.ps1')
. (Join-Path $PSScriptRoot 'Mac1Screens.ps1')
. (Join-Path $PSScriptRoot 'Cases.ps1')
# Phase 2 step 2.1: situation analyser and Execution Intelligence Log (observe only, auto\intel.jsonl).
. (Join-Path $PSScriptRoot 'smart\Intel.ps1')
# Phase 2 step 2.2: message-specific dialog actions (only the rules of dialog-rules.json messageRules).
. (Join-Path $PSScriptRoot 'smart\Dialogs.ps1')
# Phase 2 steps 2.3 to 2.6: Session Manager, Wait and Verify, Business Action Guard, Recovery Engine.
. (Join-Path $PSScriptRoot 'smart\Session.ps1')
. (Join-Path $PSScriptRoot 'smart\Recovery.ps1')

$Host.UI.RawUI.WindowTitle = 'MAC1 Regression Runner: automatic run (do not use the PC)'
$script:AutoDir = Join-Path $RunDir 'auto'
if (-not (Test-Path $script:AutoDir)) { New-Item -ItemType Directory -Force -Path $script:AutoDir | Out-Null }
$script:StatusFile = Join-Path $script:AutoDir 'status.json'
$script:ResultsFile = Join-Path $script:AutoDir 'results.json'
$script:RRMac.stopFile = Join-Path $script:AutoDir 'stop.flag'
Initialize-RRIntel $script:AutoDir
Remove-Item -LiteralPath $script:RRMac.stopFile -ErrorAction SilentlyContinue

$script:Settings = Get-RRSettings
$script:Settings['teamCompanyLabel'] = [string]$script:Settings['companyLabel']   # the company of the QA database (team)
# A MAC1 user given for this run only: kept in memory, the file is deleted at once.
$loginFile = Join-Path $script:AutoDir 'login.json'
if (Test-Path -LiteralPath $loginFile) {
  try {
    $lg = (Read-RRText $loginFile) | ConvertFrom-Json
    if ($lg.user) { $script:Settings['mac1User'] = [string]$lg.user; $script:Settings['mac1PasswordEnc'] = [string]$lg.passwordEnc }
  } catch { }
  Remove-Item -LiteralPath $loginFile -Force -ErrorAction SilentlyContinue
}$script:Checks = (Read-RRText (Join-Path $script:DataDir 'checks.json')) | ConvertFrom-Json
$script:CaseInfo = @{}
$casesDoc = (Read-RRText (Join-Path $RunDir 'run.json')) | ConvertFrom-Json
foreach ($c in @($casesDoc.cases)) { $script:CaseInfo[[string]$c.code] = $c }
$script:RunDoc = $casesDoc
# The business helpers get their guards (same names, same parameters; the helpers themselves are unchanged).
Initialize-RRLimits
Enable-RRBusinessGuards
$script:RRMac1Restarts = 0

$script:Status = [ordered]@{ state = 'running'; pid = $PID; startedAt = (Get-Date).ToString('yyyy-MM-dd HH:mm:ss'); updatedAt = ''; current = ''; currentTitle = ''
  total = 0; finished = 0; codes = @(); log = @(); message = ''; mode = $Mode }
# Mode B: no database connection at all. The switch in lib\Db.ps1 refuses every connection of this process.
$script:Mode = $Mode
if ($Mode -eq 'B') { $script:RRNoDb = $true }
$script:Results = [ordered]@{}
$prev = Read-RRText $script:ResultsFile
if ($prev) {
  # Keep the results of earlier automatic runs of this run; a case run again replaces its own entry.
  $old = $prev | ConvertFrom-Json
  foreach ($p in $old.PSObject.Properties) { $script:Results[$p.Name] = (ConvertTo-RRJson $p.Value 20) }
}

function Save-RRStatus {
  $script:Status.updatedAt = (Get-Date).ToString('yyyy-MM-dd HH:mm:ss')
  Write-RRText "$($script:StatusFile).tmp" (ConvertTo-RRJson $script:Status 6)
  Move-Item -LiteralPath "$($script:StatusFile).tmp" -Destination $script:StatusFile -Force
}
function Save-RRResults {
  $parts = foreach ($k in $script:Results.Keys) { (ConvertTo-RRJsonString $k) + ':' + $script:Results[$k] }
  Write-RRText "$($script:ResultsFile).tmp" ('{' + ($parts -join ',') + '}')
  Move-Item -LiteralPath "$($script:ResultsFile).tmp" -Destination $script:ResultsFile -Force
}
function Add-RRLog([string]$Text) {
  $line = (Get-Date).ToString('HH:mm:ss') + '  ' + $Text
  Write-Host "  $line"
  $script:Status.log = @($script:Status.log + $line | Select-Object -Last 300)
  # The whole log also goes to auto\run.log (the page shows the last 300 lines only).
  try { [System.IO.File]::AppendAllText((Join-Path $script:AutoDir 'run.log'), $line + "`r`n", (New-Object System.Text.UTF8Encoding $false)) } catch { }
  Save-RRStatus
}
$script:RRMac.onLog = { param($t) Add-RRLog $t }

# ---------------------------------------------------------------- helpers used by Cases.ps1
$script:Ctx = @{ runStart = Get-Date }
$script:Cur = $null

function Step([int]$N, [bool]$Ok = $true) { if ($script:Cur) { $script:Cur.steps[[string]($N - 1)] = $(if ($Ok) { 'pass' } else { 'fail' }) } }
function Note([string]$Text) { if ($script:Cur -and $Text) { $script:Cur.notes += $Text } }
function Block([string]$Why) { throw "RR-BLOCKED: $Why" }
function Need([string]$Key, [string]$Why) { if (-not $script:Ctx[$Key]) { Block $Why } }

function ConvertTo-RRDecimal($Value) {
  if ($null -eq $Value) { return $null }
  if ($Value -is [decimal] -or $Value -is [double] -or $Value -is [int]) { return [decimal]$Value }
  $s = ([string]$Value) -replace '[,\s]', ''
  $d = 0
  if ([decimal]::TryParse($s, [System.Globalization.NumberStyles]::Number, [System.Globalization.CultureInfo]::InvariantCulture, [ref]$d)) { return $d }
  return $null
}
function Format-RRValue2($Value) {
  $d = ConvertTo-RRDecimal $Value
  if ($null -ne $d) { return $d.ToString('#,0.00', [System.Globalization.CultureInfo]::InvariantCulture) }
  if ($null -eq $Value) { return '(none)' }
  return [string]$Value
}

# Without the QA database (not reachable from this PC) the DB checks are skipped, not failed.
$script:DbOk = $true
$script:DbWhy = ''
if ($Mode -eq 'B') { $script:DbOk = $false; $script:DbWhy = 'mode B, Execute Without DB Checks: no database connection is made' }
function Skip-RRDbCheck([string]$What) {
  if ($script:DbOk -or $What -notlike 'DB *') { return $false }
  $script:Cur.skipped += $What
  Add-RRLog "  SKIPPED (no database): $What"
  return $true
}
function Skip-RRDbQuery([string]$CheckId) {
  if ($script:Cur -and $script:Cur.skipped -notcontains "DB check $CheckId") { $script:Cur.skipped += "DB check $CheckId" }
  Add-RRLog "  DB check $CheckId skipped: $($script:DbWhy)."
  return $null
}

# Once per run, after the first new work order: is it in the QA database? If not within 30 s, MAC1 data
# does not reach the database (sync or branch setting), and the DB checks of the run are skipped with that
# reason: comparing with a database that misses the run's data would only give false failures.
$script:DbFreshChecked = $false
function Test-RRDbFresh([string]$WoNo) {
  if (-not $script:DbOk -or $script:DbFreshChecked -or -not $WoNo) { return }
  $script:DbFreshChecked = $true
  $deadline = (Get-Date).AddSeconds(30)
  try {
    while ($true) {
      if (Test-RRWoInDb $script:Settings $WoNo) { Add-RRLog "The new work order $WoNo is in the QA database: MAC1 data reaches it."; return }
      if ((Get-Date) -gt $deadline) { break }
      Assert-RRNotStopped
      Start-Sleep -Seconds 3
    }
  } catch {
    if ($_.Exception.Message -like 'RR-STOP:*') { throw }
    Add-RRLog "The QA database could not be asked for $WoNo ($($_.Exception.Message))."
    return
  }
  $script:DbOk = $false
  $how = if ($script:Ctx.offline) { " This branch works with a local database (Sync: $($script:Ctx.syncResult))." } else { '' }
  $script:DbWhy = "MAC1 data does not reach the QA database: the new work order $WoNo was not in it 30 s after MAC1 created it.$how Ask for the sync of the branch to be checked"
  $script:Status.dbOk = $false
  Add-RRLog "DB checks are skipped from here on: $($script:DbWhy)."
}

# Records one comparison. Numbers are compared with a tolerance (default 0.01); text is compared without case.
function Expect([string]$What, $Expected, $Actual, [decimal]$Tolerance = 0.01) {
  if (Skip-RRDbCheck $What) { return $true }
  $e = ConvertTo-RRDecimal $Expected; $a = ConvertTo-RRDecimal $Actual
  if ($null -ne $e -and $null -ne $a) { $ok = [Math]::Abs($e - $a) -le $Tolerance }
  else { $ok = ($null -ne $Actual) -and (([string]$Expected).Trim() -ieq ([string]$Actual).Trim()) }
  $script:Cur.checks += [ordered]@{ what = $What; expected = (Format-RRValue2 $Expected); actual = (Format-RRValue2 $Actual); ok = $ok }
  Add-RRLog ("  {0}: {1}  expected {2}, actual {3}" -f $(if ($ok) { 'OK' } else { 'MISMATCH' }), $What, (Format-RRValue2 $Expected), (Format-RRValue2 $Actual))
  return $ok
}
function ExpectTrue([string]$What, [bool]$Condition, [string]$Actual = '') {
  if (Skip-RRDbCheck $What) { return $true }
  $script:Cur.checks += [ordered]@{ what = $What; expected = 'yes'; actual = $(if ($Actual) { $Actual } elseif ($Condition) { 'yes' } else { 'no' }); ok = $Condition }
  Add-RRLog ("  {0}: {1} {2}" -f $(if ($Condition) { 'OK' } else { 'MISMATCH' }), $What, $Actual)
  return $Condition
}

# Screenshot of the MAC1 window: original (_raw) plus a copy with red boxes around the given elements
# (or OCR lines) and the caption band. The captured area itself is never changed.
function Shot([string]$Caption, $Highlight = @()) {
  $rect = Get-RRMac1WindowRect
  $bmp = Get-RRMac1Image
  try {
    $dir = Join-Path $RunDir 'evidence'
    if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Force -Path $dir | Out-Null }
    $code = $script:Cur.code
    $n = 1
    while (Test-Path (Join-Path $dir "$($code)_ui_$n.png")) { $n++ }
    $name = "$($code)_ui_$n"
    $bmp.Save((Join-Path $dir "$name`_raw.png"), [System.Drawing.Imaging.ImageFormat]::Png)
    $rects = @()
    foreach ($el in @($Highlight)) {
      if ($null -eq $el) { continue }
      # Element coordinates are in the reference size; the image has the real window pixels.
      $pr = ConvertFrom-RRRefRect $el
      $rects += [pscustomobject]@{ x = $pr.x - 5; y = $pr.y - 4; w = $pr.w + 10; h = $pr.h + 8 }
    }
    $marked = Add-RRHighlights $bmp $rects
    try {
      $info = $script:CaseInfo[$code]
      $body = [pscustomobject]@{ caseCode = $code; devopsId = $(if ($info) { $info.id } else { '' }); caseTitle = $(if ($info) { $info.title } else { '' })
        caption = "$Caption (automatic run)"; build = $Build; tester = $Tester; runId = $RunId }
      $cap = Add-RRCaptionBand $marked (Get-RRCaption $body $script:Settings)
      try { $cap.Save((Join-Path $dir "$name.png"), [System.Drawing.Imaging.ImageFormat]::Png) } finally { $cap.Dispose() }
    } finally { $marked.Dispose() }
    $script:Cur.evidence += [ordered]@{ file = "evidence/$name.png"; raw = "evidence/$name`_raw.png"; caption = $Caption; at = (Get-Date).ToString('yyyy-MM-dd HH:mm:ss')
      source = 'auto'; rects = @($rects | ForEach-Object { [ordered]@{ x = $_.x; y = $_.y; w = $_.w; h = $_.h } }) }
    Add-RRLog "  Screenshot $name.png: $Caption"
  } finally { $bmp.Dispose() }
}

# Runs a read-only DB check of checks.json for the current case; returns the parsed result.
function Db([string]$CheckId, [hashtable]$Params = @{}) {
  if (-not $script:DbOk) { return (Skip-RRDbQuery $CheckId) }
  $check = @($script:Checks.checks | Where-Object { $_.id -eq $CheckId })[0]
  if (-not $check) { throw "Unknown DB check $CheckId." }
  $json = Invoke-RRCheck $script:Settings $check ([pscustomobject]$Params) $RunDir $script:Cur.code ([pscustomobject]@{ runId = $RunId; build = $Build; tester = $Tester })
  $obj = $json | ConvertFrom-Json
  $obj | Add-Member -NotePropertyName title -NotePropertyValue $check.title -Force
  $script:Cur.db += ,$obj
  Add-RRLog ("  DB check {0}: {1}" -f $CheckId, (($obj.queries | ForEach-Object { "$($_.total) row(s)" }) -join ', '))
  return $obj
}

# Rows of query N (1-based) of a DB result as objects with column names.
function DbRows($Res, [int]$Query = 1) {
  if (-not $Res -or -not $Res.queries) { return @() }
  $q = @($Res.queries)[$Query - 1]
  if (-not $q -or -not $q.rows) { return @() }
  $out = @()
  foreach ($r in @($q.rows)) {
    $o = [ordered]@{}
    for ($i = 0; $i -lt $q.columns.Count; $i++) { $o[[string]$q.columns[$i]] = @($r)[$i] }
    $out += [pscustomobject]$o
  }
  return $out
}

# Runs a DB check until query N returns rows (MAC1 saves in the background), up to TimeoutSec.
function DbWait([string]$CheckId, [hashtable]$Params, [int]$Query = 1, [int]$TimeoutSec = 20) {
  if (-not $script:DbOk) { return (Skip-RRDbQuery $CheckId) }
  $deadline = (Get-Date).AddSeconds($TimeoutSec)
  while ($true) {
    $check = @($script:Checks.checks | Where-Object { $_.id -eq $CheckId })[0]
    $json = Invoke-RRCheck $script:Settings $check ([pscustomobject]$Params) (Join-Path $script:AutoDir 'probe') $script:Cur.code ([pscustomobject]@{ runId = $RunId; build = $Build; tester = $Tester })
    $probe = $json | ConvertFrom-Json
    if (@($probe.queries)[$Query - 1].total -gt 0 -or (Get-Date) -gt $deadline) { break }
    Assert-RRNotStopped
    Start-Sleep -Seconds 2
  }
  return (Db $CheckId $Params)
}

# ---------------------------------------------------------------- running the cases
function Complete-RRCase($Result, [string]$Outcome, [string]$Reason, [bool]$Verified = $true) {
  $checks = @($Result.checks)
  $bad = @($checks | Where-Object { -not $_.ok })
  $Result.verified = $Verified
  if (-not $Outcome) {
    if ($bad.Count -and -not $Verified) { $Outcome = 'Needs investigation'; $Reason = 'This automatic case was not tried on MAC1 yet, so a mismatch can come from the automation itself: check it by hand.' }
    elseif ($bad.Count) { $Outcome = 'Failed' }
    # Mode B and only database checks: nothing was wrong on the screen and nothing could be verified, so the
    # case is Not run in this mode (it was 'Needs investigation', which read like a problem; changed 2026-12-20).
    elseif (-not $checks.Count -and $script:Mode -eq 'B' -and $Result.skipped.Count) { $Outcome = 'Not run'; $Reason = "Mode B: every check of this case is a database check, so it needs mode A. Not Verified: $(@($Result.skipped) -join ', ')." }
    elseif (-not $checks.Count) { $Outcome = 'Needs investigation'; $Reason = 'The automatic case made no check.' }
    elseif (-not $Result.evidence.Count -and -not $Result.db.Count) { $Outcome = 'Needs investigation'; $Reason = 'No evidence was collected.' }
    elseif ($Result.skipped.Count -and $script:Mode -eq 'B') { $Outcome = 'Passed on UI, DB Not Verified'; $Reason = "Mode B: every screen check passed. $(@($Result.skipped).Count) database validation(s) are Not Verified, because mode B makes no database connection: $(@($Result.skipped) -join ', ')." }
    elseif ($Result.skipped.Count) { $Outcome = 'Needs investigation'; $Reason = 'The screen checks passed, but the DB checks could not be made, so the case is not verified (a Pass needs the database too).' }
    else { $Outcome = 'Passed' }
  }
  # Phase 2: recovery never turns a case into Passed. An uncertain business action, or a non-benign message
  # closed by the second chance during the case, leaves the case at Needs investigation at best.
  if ($Result.Contains('dataRisk') -and @($Result.dataRisk).Count -and $Outcome -notin @('Not run', 'Blocked')) {
    $Outcome = 'Needs investigation'; $Reason = "Data risk: $(@($Result.dataRisk) -join '; '). The action was not repeated. Check the document in MAC1 before running this flow again."
  } elseif ($Result.Contains('unexpected') -and @($Result.unexpected).Count -and $Outcome -in @('Passed', 'Passed on UI, DB Not Verified')) {
    $Outcome = 'Needs investigation'; $Reason = "Unexpected Behavior: a message appeared during the case and was closed by the recovery ($(@($Result.unexpected) -join '; ')). The case is not counted as Passed."
  }
  if ($Outcome -eq 'partial') { $Outcome = '' }
  $lines = @("Automatic run $((Get-Date).ToString('yyyy-MM-dd HH:mm')), build $Build." + $(if ($script:Ctx.mac1Version -and $script:Ctx.mac1Version -ne $Build) { " MAC1 About shows $($script:Ctx.mac1Version), not $Build." } else { '' }))
  if ($Reason) { $lines += $Reason }
  if ($Result.notes.Count) { $lines += ($Result.notes -join ' ') }
  if ($Result.skipped.Count) { $lines += "$($Result.skipped.Count) DB check(s) were not made: $($script:DbWhy). Screen checks only." }
  # Database validation coverage of the case, kept apart from the screen result.
  $dbCmp = @($checks | Where-Object { ([string]$_.what) -match '^DB ' })
  $Result.coverage = [ordered]@{ mode = $script:Mode; uiChecks = ($checks.Count - $dbCmp.Count); uiChecksOk = @($checks | Where-Object { $_.ok -and ([string]$_.what) -notmatch '^DB ' }).Count
    dbQueries = @($Result.db).Count; dbChecks = $dbCmp.Count; dbChecksOk = @($dbCmp | Where-Object { $_.ok }).Count; notVerified = @($Result.skipped); uiReplaced = 0 }
  if ($bad.Count) { $lines += 'Mismatch: ' + (($bad | ForEach-Object { "$($_.what): expected $($_.expected), actual $($_.actual)" }) -join '; ') + '.' }
  $good = @($checks | Where-Object { $_.ok })
  if ($good.Count) { $lines += 'Checked OK: ' + (($good | ForEach-Object { "$($_.what) $($_.actual)" }) -join '; ') + '.' }
  if ($Result.Contains('secondChances') -and $Result.secondChances) { $lines += "Recovery: $($Result.secondChances) analysed second chance(s) during the case (see the Execution intelligence log)." }
  $Result.outcome = $Outcome
  $Result.comment = ($lines -join "`n")   # one fact per line: easier to read on the page and in the report
  $Result.finishedAt = (Get-Date).ToString('yyyy-MM-dd HH:mm:ss')
  if ($Outcome -eq 'Failed') {
    $info = $script:CaseInfo[$Result.code]
    $first = $bad | Select-Object -First 1
    $Result.bug = [ordered]@{ title = "MAC1 - $($Result.code) | $($first.what): expected $($first.expected), actual $($first.actual)"; severity = $(if ($info -and $info.level -eq 'Smoke') { '2 - High' } else { '3 - Medium' }) }
  }
  $dbRaw = @($Result.db | ForEach-Object { ConvertTo-RRJson $_ 20 })
  $copy = [ordered]@{}
  foreach ($k in $Result.Keys) { if ($k -ne 'db') { $copy[$k] = $Result[$k] } }
  $copy['db'] = '__RRDB__'
  $json = (ConvertTo-RRJson $copy 20).Replace('"__RRDB__"', '[' + ($dbRaw -join ',') + ']')
  $script:Results[$Result.code] = $json
  Save-RRResults
  $script:Status.finished++
  Add-RRLog ("Result {0}: {1}" -f $Result.code, $(if ($Outcome) { $Outcome } else { 'automatic part done, finish by hand' }))
}

function Invoke-RRAutoCase($Def) {
  $code = $Def.code
  $info = $script:CaseInfo[$code]
  $script:Cur = [ordered]@{ code = $code; devopsId = $(if ($info) { $info.id } else { '' }); auto = $true; startedAt = (Get-Date).ToString('yyyy-MM-dd HH:mm:ss')
    outcome = ''; comment = ''; steps = [ordered]@{}; evidence = @(); db = @(); checks = @(); notes = @(); skipped = @() }
  $script:Status.current = $code
  $script:Status.currentTitle = $(if ($info) { $info.title } else { '' })
  Add-RRLog "Case $code $($script:Status.currentTitle)"
  $outcome = ''; $reason = ''
  # Phase 2 step 2.5: a flow with an uncertain business action is not continued (no duplicate documents).
  $risk = @($script:RRDataRisks | Where-Object { $_.flow -and $_.flow -eq $Def.flow })[0]
  if ($risk) {
    Add-RRLog "  Blocked: the flow '$($Def.flow)' has an uncertain business action ($($risk.action) in $($risk.case))."
    Write-RRIntel 'case blocked' "case $code" ([ordered]@{ flow = $Def.flow; risk = $risk }) 'an earlier case of this flow left an uncertain business action' 'block the case' 'none' 'blocked' 'High' 'Continuing could repeat or build on an unknown result.' | Out-Null
    Complete-RRCase $script:Cur 'Blocked' "An earlier case of this flow ($($risk.case)) ended with an uncertain business action: $($risk.action), $($risk.detail). This case is not run, to avoid a duplicate or a result built on an unknown document." ($Def.verified -ne $false)
    return
  }
  # Mode B runs every case through the screen; only mode A keeps the rule that a database case needs the database.
  if ($Def.needsDb -and -not $script:DbOk -and $script:Mode -ne 'B') {
    Add-RRLog '  Not run: this case needs the QA database.'
    Complete-RRCase $script:Cur 'Not run' "This case needs the QA database: $($script:DbWhy)." ($Def.verified -ne $false)
    return
  }
  try {
    & $Def.run
    if ($Def.partial) { $outcome = 'partial' }
  } catch {
    $msg = $_.Exception.Message
    if ($msg -like 'RR-STOP:*') { $script:Cur.notes += 'Stopped before the case finished.'; Complete-RRCase $script:Cur 'Not run' ($msg.Substring(8).Trim()); throw }
    if ($script:RRLastMessage -and $msg -notlike 'RR-*') { $script:Cur.notes += "Last MAC1 message: $($script:RRLastMessage)" }
    if ($msg -like 'RR-BLOCKED:*') { $outcome = 'Blocked'; $reason = $msg.Substring(11).Trim() }
    elseif ($msg -like 'RR-NOTRUN:*') { $outcome = 'Not run'; $reason = $msg.Substring(10).Trim() }
    else {
      $outcome = 'Needs investigation'
      $reason = "The automatic run could not finish the case: $msg"
      if ($Def.verified -eq $false) { $reason += ' (this automatic case was not tried on MAC1 yet)' }
      if ($script:Mode -eq 'B' -and @($script:Cur.skipped).Count) { $reason += " Mode B: this case reads data that only the database gives ($(@($script:Cur.skipped) -join ', ')), so the stop can come from the missing data: Not Verified." }
      $where = ($_.ScriptStackTrace -split "`n" | Select-Object -First 3) -join ' | '
      Add-RRLog "  Script position: $where"
      Watch-RRSituation 'case stopped' "case $code" 'the next step of the case' $msg | Out-Null
      try { Shot "Screen when the automatic run stopped: $msg" } catch { }
    }
    Add-RRLog "  $outcome : $reason"
  }
  Complete-RRCase $script:Cur $outcome $reason ($Def.verified -ne $false)
}

# ---------------------------------------------------------------- context (to continue a stopped run)
$script:CtxFile = Join-Path $script:AutoDir 'context.json'
function Save-RRContext {
  $keep = [ordered]@{ savedAt = (Get-Date).ToString('yyyy-MM-dd HH:mm:ss'); runStart = $script:Ctx.runStart.ToString('yyyy-MM-dd HH:mm:ss') }
  foreach ($k in @('woNo', 'servicePrice', 'woTotal', 'invNo', 'returnInvoice', 'fig0', 'fig1', 'fig3', 'pending', 'myWos', 'payWo', 'visWo', 'visPlate', 'cartWo', 'voidWo', 'voidStock0', 'cardSale', 'shareAfterSale', 'printJobsAfterSale', 'printJobsText', 'visFilterOn', 'saleDone', 'woSubTotal', 'woTax', 'mac1Version', 'plate')) { if ($null -ne $script:Ctx[$k]) { $keep[$k] = $script:Ctx[$k] } }
  $keep['invoices'] = @($script:Ctx.invoices | ForEach-Object { [ordered]@{ no = $_.no; total = $_.total; beforeTax = $_.beforeTax; tax = $_.tax; cash = $_.cash; date = [string]$_.date; cogs = $_.cogs } })
  $keep['returns'] = @($script:Ctx.returns | ForEach-Object { [ordered]@{ no = $_.no; total = $_.total; beforeTax = $_.beforeTax; cash = $_.cash; cogs = $_.cogs } })
  Write-RRText $script:CtxFile (ConvertTo-RRJson $keep 12)
}
function ConvertTo-RRHashtable($Obj) {
  if ($null -eq $Obj) { return $null }
  $h = [ordered]@{}
  foreach ($p in $Obj.PSObject.Properties) { $h[$p.Name] = $p.Value }
  return $h
}
function Import-RRContext {
  $txt = Read-RRText $script:CtxFile
  if (-not $txt) { return $false }
  $c = $txt | ConvertFrom-Json
  foreach ($k in @('woNo', 'servicePrice', 'woTotal', 'invNo', 'returnInvoice', 'payWo', 'visWo', 'visPlate', 'cartWo', 'voidWo', 'voidStock0', 'shareAfterSale', 'printJobsAfterSale', 'printJobsText', 'visFilterOn', 'saleDone', 'woSubTotal', 'woTax', 'mac1Version', 'plate')) { if ($null -ne $c.$k) { $script:Ctx[$k] = $c.$k } }
  if ($c.myWos) { $script:Ctx.myWos = @($c.myWos) }
  if ($c.cardSale) { $script:Ctx.cardSale = ConvertTo-RRHashtable $c.cardSale }
  foreach ($k in @('fig0', 'fig1', 'fig3')) { if ($c.$k) { $script:Ctx[$k] = ConvertTo-RRHashtable $c.$k } }
  if ($c.runStart) { $script:Ctx.runStart = [datetime]$c.runStart }
  $script:Ctx.invoices = @($c.invoices | Where-Object { $_ } | ForEach-Object { ConvertTo-RRHashtable $_ })
  $script:Ctx.returns = @($c.returns | Where-Object { $_ } | ForEach-Object { ConvertTo-RRHashtable $_ })
  $script:Ctx.pending = @{}
  if ($c.pending) { foreach ($p in $c.pending.PSObject.Properties) { $script:Ctx.pending[$p.Name] = @($p.Value) } }
  Add-RRLog "Continuing from the saved context of $($c.savedAt): WO $($c.woNo), invoice $($c.invNo)."
  return $true
}

# ---------------------------------------------------------------- main
$wanted = @($Codes -split ',' | ForEach-Object { $_.Trim() } | Where-Object { $_ })
$plan = @(Get-RRAutoCases | Where-Object { $wanted -contains $_.code })
$script:Status.total = $plan.Count
$script:Status.codes = @($plan | ForEach-Object { $_.code })
Save-RRStatus
Add-RRLog "Automatic run of $($plan.Count) case(s): $($script:Status.codes -join ', ')"
if (-not $plan.Count) { $script:Status.state = 'error'; $script:Status.message = 'None of the chosen cases is an automatic case.'; Save-RRStatus; exit 1 }

try {
  # The settings this mode needs, checked before MAC1 is touched.
  Add-RRLog $(if ($Mode -eq 'B') { 'Execution mode B: Execute Without DB Checks. No database connection is made; database validations are reported as Not Verified.' } else { 'Execution mode A: Execute Full Regression (screen and database checks).' })
  # Never on another environment than the team's (QA): MAC1's own preference says where it points.
  $envNow = Get-RRMac1Environment; $envWant = [string]$script:Settings['environmentLabel']
  if ($envNow -and $envWant -and $envNow -ne $envWant) { throw "RR-STOP: MAC1 on this PC points to the $envNow environment, not $envWant. The automatic run works only on $envWant." }
  if ($envNow) { Add-RRLog "MAC1 environment on this PC: $envNow." }
  # The tester's settings from what MAC1 itself knows on this PC (its local company data, read only; 2026-12-21).
  try {
    $bl = [string]$script:Settings['branchLabel']
    # Where MAC1 is now (its header) decides the company and branch of the run (2026-12-21: the tool works on
    # any station and company); a change during the run still pauses it.
    if (Get-Process -Name ([string]$script:Settings['mac1Process']) -ErrorAction SilentlyContinue) {
      try {
        Connect-RRMac1 ([string]$script:Settings['mac1Process']) '' 10 '' | Out-Null
        # Only the dashboard header names the company and branch (other screens put their titles there).
        $h0 = $null; if (Test-RRDashboardShell) { $h0 = Get-RRHeaderActual (Get-RRUi) }
        if ($h0 -and $h0.company -and $h0.branch) {
          $teamCo = [string]$script:Settings['companyLabel']
          if ($h0.company -ne $teamCo -or $h0.branch -ne $bl) { Add-RRLog "MAC1 is on company '$($h0.company)', branch '$($h0.branch)': the run works there (the settings say '$teamCo', '$bl')." }
          if ($h0.company -ne $teamCo -and $script:DbOk) { $script:DbOk = $false; $script:DbWhy = "the QA database of the settings belongs to '$teamCo', and MAC1 is on '$($h0.company)'"; Add-RRLog "DB checks are skipped in this run: $($script:DbWhy)." }
          $script:Settings['companyLabel'] = $h0.company; $script:Settings['branchLabel'] = $h0.branch; $bl = $h0.branch
          if ($script:RunDoc) { try { $script:RunDoc.company = $h0.company; $script:RunDoc.branch = $h0.branch } catch { } }
        }
      } catch { }
    }
    $li = Get-RRMac1LocalInfo -BranchName $bl -CompanyName ([string]$script:Settings['companyLabel'])
    Set-RRSettingsFromMac1 $li
    # The test data for this branch (items, bay, payment methods), chosen again in every run, never saved.
    if ($li.ok) { $script:RRBranchBays = @($li.bays); if (-not $li.bays.Count) { Add-RRLog "Branch $($li.branchName) has no bays in MAC1: work orders open without a bay." } }
    $rd = Resolve-RRRunData $li $script:Settings
    foreach ($k in $rd.changes.Keys) { $script:Settings[$k] = $rd.changes[$k] }
    foreach ($n in @($rd.notes)) { Add-RRLog "Test data: $n." }
    Add-RRLog ("Test data of this run: service '{0}', product '{1}', return item '{2}', bay '{3}'; payment methods of the branch: {4}." -f $script:Settings['autoService'], $script:Settings['autoProduct'], $script:Settings['autoReturnItem'], $script:Settings['autoBay'], $(if ($script:Settings['branchPaymentMethods']) { $script:Settings['branchPaymentMethods'] } else { 'not read' }))
  } catch { Add-RRLog "The settings were not read from MAC1: $($_.Exception.Message)" }
  $cfg = Test-RRConfig $script:Settings $Mode
  foreach ($w in @($cfg.warnings)) { Add-RRLog "Settings warning: $w" }
  if (-not $cfg.ok) { throw ("RR-STOP: The settings are not complete for mode $Mode`: " + (@($cfg.errors) -join ' ')) }
  $found = Find-RRMac1Exe ([string]$script:Settings['mac1Process']) ([string]$script:Settings['mac1Exe'])
  if (-not $found.found) { throw "RR-NOAPP: MAC1 is not installed on this PC. The tool looked in: $($found.searched -join ', ')." }
  Add-RRLog "MAC1 found ($($found.how)): $($found.path)"
  if ($found.path -and $found.path -ne [string]$script:Settings['mac1Exe']) { try { Save-RRSettings ([pscustomobject]@{ mac1Exe = $found.path }) } catch { } }
  if ($Mode -eq 'A' -and -not $script:DbOk) {
    Add-RRLog "Mode A, but the DB checks are off in this run ($($script:DbWhy)): every case runs through MAC1; database validations are Not Verified."
  } elseif ($Mode -eq 'A') {
    # Mode A needs the database: without it the run does not start (choose mode B for a run without it).
    try { $db = Test-RRConnection $script:Settings 8 }
    catch { throw ("RR-STOP: Mode A needs the QA database, and it is not reachable from this PC (" + (Get-RRDbErrorText $_.Exception.Message) + '). Start a new run in mode B (Execute Without DB Checks), or fix the database settings.') }
    Add-RRLog "QA database: $($db.database) on $($db.server)."
    # The stores of the tester must belong to the tester's branch (InvStoreBranch).
    $bs = Test-RRBranchStores $script:Settings
    foreach ($w in @($bs.warnings)) { Add-RRLog "Settings warning: $w" }
    if (@($bs.errors).Count) { throw ('RR-STOP: ' + (@($bs.errors) -join ' ') + ' Fix the branch and stores in Settings, then run again.') }
    Add-RRLog "Branch $($bs.info.branchName): $(@($bs.info.stores).Count) store(s) linked in the database; the settings use $(@(([string]$script:Settings['storeIds']) -split '[,;\s]+' | Where-Object { $_ }).Count)."
  } else {
    Add-RRLog 'Mode B: the QA database is not used. DB checks are Not Verified; every case still runs through MAC1.'
    $dbCases = @($plan | Where-Object { $_.needsDb } | ForEach-Object { $_.code })
    if ($dbCases.Count) { Add-RRLog "Mode B: these cases depend on the database and end Not run or partly checked: $($dbCases -join ', '). Run them in mode A for a full result." }
  }
  $script:Status.dbOk = $script:DbOk
  # The PC check (print queue, free space, MAC1 windows): warnings are logged, the run goes on.
  try { foreach ($it in @((Test-RRPcReady $script:Settings $RunDir).items)) { Add-RRLog "$(if ($it.ok) { 'PC check' } else { 'WARNING, PC check' }), $($it.name): $($it.text)" } } catch { Add-RRLog "The PC check was not made: $($_.Exception.Message)" }
  $info = Connect-RRMac1 ([string]$script:Settings['mac1Process']) $found.path 180 ([string]$found.aumid)
  if ($info.started) { Add-RRLog 'MAC1 was started. Waiting for it to load.'; Show-RRMac1; Add-RRLog ("MAC1 is ready: " + (Wait-RRMac1Ready 90)) }
  Show-RRMac1
  # A plan that starts in the middle of a flow continues from the saved context of this run.
  $all = @(Get-RRAutoCases)
  $first = $plan | Select-Object -First 1
  $flowStart = @($all | Where-Object { $_.flow -eq $first.flow } | Select-Object -First 1)[0]
  $resume = $first -and $flowStart -and ($first.code -ne $flowStart.code) -and (Test-Path -LiteralPath $script:CtxFile)
  Initialize-RRAutoRun -KeepScreen:$resume -DayInPlan:(@($plan | ForEach-Object { $_.code }) -contains 'REG-APP-002')
  if ($resume -and -not (Import-RRContext)) { Add-RRLog "No saved context: the cases need the start of their flow ($($flowStart.code))." }
  # Phase 2 step 2.1: the state at the start of the cases, with the header company and branch.
  $s0 = Watch-RRSituation 'run start' 'before the first case' "dashboard of $($script:Settings['companyLabel']), branch $($script:Settings['branchLabel'])" ''
  if ($s0 -and $s0.Contains('header')) { Add-RRLog ("Header now: company '{0}', branch '{1}' (expected '{2}', '{3}')." -f $s0.header.company, $s0.header.branch, $script:Settings['companyLabel'], $script:Settings['branchLabel']) }
  # The MAC1 user from the dashboard Cash Register ('<terminal> . <user name>'), for a sign-in later in the run.
  try {
    $cr = @(Get-RRUi | Where-Object { $_.Type -eq 'Text' -and $_.Name -match '^\s*TO_\d+\s*[\u00B7\u2022]\s*(\S.*)$' })[0]
    if ($cr) { $cn = ([regex]::Match($cr.Name, '[\u00B7\u2022]\s*(\S.*)$')).Groups[1].Value.Trim(); $lu = Get-RRMac1LocalInfo -BranchName ([string]$script:Settings['branchLabel']) -CompanyName ([string]$script:Settings['companyLabel']) -CashierName $cn; if ($lu.user) { Set-RRSettingsFromMac1 $lu -Quiet } }
  } catch { }
  # Phase 2 step 2.3: prove the session before the run (sign-in, company and branch of the run).
  $sc = Assert-RRSession 'before the run' -Full
  if ($sc.state -eq 'Unknown') { $sc = Wait-RRSessionFix $sc 'before the run' }
  if ($sc.state -eq 'Mac1Closed') { throw 'RR-STOP: MAC1 closed before the first case.' }
  $stuck = 0
  foreach ($def in $plan) {
    Assert-RRNotStopped
    $scrNow = Test-RRScreenSize
    if (-not $scrNow.ok -and [int]$scrNow.width -le 0) {
      # 0 x 0: MAC1 was just started again and its window is not up yet (2026-12-20). Wait for it, not a stop.
      Add-RRLog 'The MAC1 window is not up yet (screen read as 0 x 0): waiting for MAC1.'
      Wait-RRMac1Window
      $scrNow = Test-RRScreenSize
    }
    if (-not $scrNow.ok) { throw "RR-STOP: The screen changed during the run. $($scrNow.text)" }
    $script:RRMac.refocused = 0
    try { Show-RRMac1 }
    catch {
      if ($_.Exception.Message -like 'RR-STOP:*') { throw }
      Add-RRLog "MAC1 is not ready ($($_.Exception.Message)): recovering."
      try { Add-RRLog ("Recovered: " + (Resolve-RRScreen)) }
      catch { if ($_.Exception.Message -like 'RR-STOP:*') { throw }; Add-RRLog "Recovery did not work ($($_.Exception.Message)); the case is tried anyway." }
    }
    $script:RRLastMessage = $null
    # Phase 2 step 2.3: the session before each case (company and branch; a wrong one pauses the run).
    $sc = Assert-RRSession "before $($def.code)"
    if ($sc.state -eq 'Unknown') { $sc = Wait-RRSessionFix $sc "before $($def.code)" }
    Invoke-RRAutoCase $def
    if ($script:Cur.outcome -notin @('Passed', 'Passed on UI, DB Not Verified', '', 'Not run')) {
      # The case did not pass: put MAC1 back in a clean state so the next case does not fail for the same reason.
      # Phase 2 step 2.6: the recovery has a budget of 3 minutes; afterwards the session is proven again.
      try {
        Start-RRRecoveryBudget
        $did = Resolve-RRScreen; Add-RRLog ("Screen made ready for the next case" + $(if ($did) { ": $did" } else { '.' })); $stuck = 0
        if ($did -match 'MAC1 was closed') {
          $script:RRMac1Restarts++
          if ($script:RRMac1Restarts -ge $script:RRLimits.mac1RestartPerRun) { throw "RR-STOP: MAC1 closed $($script:RRMac1Restarts) times in this run. Look at MAC1 before running again." }
        }
        Watch-RRSituation 'after recovery' 'Resolve-RRScreen (existing recovery)' 'the dashboard' $(if ($did) { $did } else { 'nothing to do' }) | Out-Null
        Stop-RRRecoveryBudget
        $sc = Assert-RRSession "after the recovery of $($def.code)" -Full
        if ($sc.state -eq 'Unknown') { $null = Wait-RRSessionFix $sc "after the recovery of $($def.code)" }
      }
      catch {
        Stop-RRRecoveryBudget
        if ($_.Exception.Message -like 'RR-STOP:*') { throw }
        if ($_.Exception.Message -like 'RR-BUDGET:*') { Write-RRIntel 'recovery budget' "recovery after $($def.code)" $null $_.Exception.Message 'give up this recovery; the next case starts' 'none' 'not recovered' 'High' 'The recovery budget of the case was used.' -Shot | Out-Null }
        $stuck++
        Add-RRLog "The screen could not be made ready: $($_.Exception.Message)"
        # Three cases in a row on a screen the tool cannot leave: stop, so the other cases are not spent on it.
        if ($stuck -ge 3) { throw "RR-STOP: MAC1 could not be brought back to the dashboard after 3 cases in a row ($($_.Exception.Message)). Look at the MAC1 screen, bring it to the dashboard, then press Run automatic cases again." }
      }
    } else { $stuck = 0 }
    try { Save-RRContext } catch { Add-RRLog "Context not saved: $($_.Exception.Message)" }
    # Phase 2 step 2.6: two uncertain business actions make the results of the run untrustworthy.
    if (@($script:RRDataRisks).Count -ge $script:RRLimits.dataRiskStop) { throw "RR-STOP: $(@($script:RRDataRisks).Count) business actions in this run have an unknown result ($((@($script:RRDataRisks | ForEach-Object { "$($_.action) in $($_.case)" })) -join '; ')). Check these documents in MAC1 before running again." }
  }
  if (Get-Command Complete-RRAutoRun -ErrorAction SilentlyContinue) { try { Complete-RRAutoRun } catch { Add-RRLog "Closing step: $($_.Exception.Message)" } }
  try { Save-RRContext } catch { }
  $script:Status.state = 'done'
  $script:Status.message = "Finished $($script:Status.finished) of $($script:Status.total) automatic case(s)."
} catch {
  $msg = $_.Exception.Message
  if ($msg -like 'RR-STOP:*') { $script:Status.state = 'stopped'; $script:Status.message = $msg.Substring(8).Trim() }
  elseif ($msg -like 'RR-NOAPP:*') { $script:Status.state = 'noapp'; $script:Status.message = $msg.Substring(9).Trim() }
  else { $script:Status.state = 'error'; $script:Status.message = $msg }
  Add-RRLog "Stopped: $($script:Status.message)"
} finally {
  $script:Status.current = ''
  try { if ($script:RRIntel.file -and $script:RRIntel.counts.Count) { Add-RRLog ('Execution intelligence (observe only): ' + (($script:RRIntel.counts.GetEnumerator() | Sort-Object Name | ForEach-Object { "$($_.Name) $($_.Value)" }) -join ', ') + ". Records in auto\intel.jsonl, screenshots in auto\intel.") } } catch { }
  Save-RRStatus
  Remove-Item -LiteralPath $script:RRMac.stopFile -ErrorAction SilentlyContinue
}
