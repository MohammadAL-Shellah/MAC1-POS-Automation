# Phase 3.2: Autonomous Exploration Engine.
# Understanding (Understand.ps1) -> decision before (Decide.ps1) -> one catalog action -> understanding ->
# checks and findings (Decide.ps1) -> decision after -> the way back. Only the actions of
# app\data\screen-catalog.json run (navigation, filter, input, read); a business or forbidden control is never
# pressed, whatever the catalog says. Every action has a screenshot before and after and a record in the
# Execution Intelligence Log; the session result is auto\explore.json. Scenarios already explored on this
# build on this PC are skipped (Machine layer explored.json). No database call. Keep this file ASCII only.

$script:RRExplore = $null
$script:RRExploreFacts = $null

# Typed inputs: tokens from the catalog are filled from the screen, never invented as data.
function Resolve-RRExploreInput([string]$Token, $State) {
  $rows = @(); if ($State.elements.grid) { $rows = @($State.elements.grid.rows) }
  $first = if ($rows.Count) { $rows[0] } else { $null }
  if ($first) {
    $script:RRExploreFacts = [ordered]@{ firstItemNumber = [string]$first['Item Number']; firstItemWord = (@(([string]$first['Item Name']) -split '\s+' | Where-Object { $_ -match '^[A-Za-z]{3,}$' }) | Select-Object -Last 1) }
  }
  $ar = [string]::new([char[]]@(0x0641, 0x0644, 0x062A, 0x0631))   # an Arabic word, written as code points
  $v = $Token
  $v = $v.Replace('@long256', ('Q' * 256)).Replace('@arabic', $ar)
  if ($v -match '@firstItemNumber') { if (-not $script:RRExploreFacts -or -not $script:RRExploreFacts.firstItemNumber) { return $null }; $v = $v.Replace('@firstItemNumber', $script:RRExploreFacts.firstItemNumber) }
  if ($v -match '@firstItemWord') { if (-not $script:RRExploreFacts -or -not $script:RRExploreFacts.firstItemWord) { return $null }; $v = $v.Replace('@firstItemWord', $script:RRExploreFacts.firstItemWord) }
  return $v
}

# The scenarios of one screen: each catalog action, and each input of an input action.
function Get-RRExploreScenarios([string]$ScreenId) {
  $cs = Get-RRCatalogScreen $ScreenId
  $out = @()
  if (-not $cs) { return $out }
  foreach ($a in @($cs.actions)) {
    if ($a.kind -eq 'navigation') { continue }          # navigation is how the engine moves, not a scenario of the screen
    if ($a.kind -eq 'input') {
      foreach ($i in @($a.inputs)) {
        $beyond = ($i -notmatch '^@first|^QA_NO_MATCH')   # edge inputs: special characters, 256 characters, Arabic, spaces
        $out += [ordered]@{ id = "$ScreenId/$($a.id)/$i"; screen = $ScreenId; action = $a; input = $i; testCases = @($a.testCases); beyond = $beyond }
      }
    } else { $out += [ordered]@{ id = "$ScreenId/$($a.id)"; screen = $ScreenId; action = $a; input = $null; testCases = @($a.testCases); beyond = $false } }
  }
  return $out
}

function Get-RRExploredOnPc {
  $t = Read-RRText (Get-RRMachineFile 'explored.json'); if (-not $t) { return @() }
  try { $o = $t | ConvertFrom-Json; return @($o) } catch { return @() }
}
function Save-RRExploredOnPc([string]$Key, [string]$Result) {
  try {
    $f = Get-RRMachineFile 'explored.json'
    $list = @(Get-RRExploredOnPc | Where-Object { $_.key -ne $Key })
    $list += [ordered]@{ key = $Key; at = (Get-Date).ToString('yyyy-MM-dd HH:mm'); result = $Result }
    $d = Split-Path -Parent $f; if (-not (Test-Path -LiteralPath $d)) { New-Item -ItemType Directory -Force -Path $d | Out-Null }
    [IO.File]::WriteAllText($f, (ConvertTo-Json -InputObject @($list | Select-Object -Last 1000) -Depth 3), (New-Object Text.UTF8Encoding $false))
  } catch { }
}

function Save-RRExplore {
  if (-not $script:RRExplore -or -not $script:RRExplore.file) { return }
  $x = $script:RRExplore
  $x.summary = [ordered]@{ scenarios = @($x.scenarios).Count; executed = @($x.scenarios | Where-Object { $_.decision -eq 'continue' }).Count; skipped = @($x.scenarios | Where-Object { $_.decision -ne 'continue' }).Count
    findings = @($x.findings).Count; newFindings = @($x.findings | Where-Object { $_.report }).Count; notCompared = @($x.notCompared | Where-Object { $_ }).Count
    byClass = [ordered]@{}; actions = $x.actions
    recoveries = @($script:RRRecoveries).Count; recovered = @($script:RRRecoveries | Where-Object { $_.outcome -eq 'Recovered' }).Count; isolated = @($x.isolated).Count }
  $x.recoveries = @($script:RRRecoveries)
  foreach ($c in @('Confirmed Defect', 'Unexpected Behavior', 'Potential Risk', 'Exploratory Observation', 'Not Verified')) { $x.summary.byClass[$c] = @($x.findings | Where-Object { $_.class -eq $c }).Count }
  $copy = [ordered]@{}; foreach ($k in $x.Keys) { if ($k -ne 'file') { $copy[$k] = $x[$k] } }
  Write-RRText "$($x.file).tmp" (ConvertTo-Json -InputObject $copy -Depth 12)
  Move-Item -LiteralPath "$($x.file).tmp" -Destination $x.file -Force
}

# Clicks or types one catalog action on its target. The target comes from the decision (already checked).
function Invoke-RRExploreAct($Action, $Target, [string]$Typed) {
  if ($Action.kind -eq 'input') {
    Invoke-RRClickAt $Target.CX $Target.CY 500
    $el = Find-RRTarget $Action.target (Get-RRUi)
    if ($el) { [void](Clear-RREdit $el) }
    Send-RRText $Typed
    Start-Sleep -Milliseconds 1500
  } else { Invoke-RRClickAt $Target.CX $Target.CY 1500 }
}

# The way back of an action: the catalog revert action, or emptying the search field.
function Invoke-RRExploreRevert($Action, [string]$ScreenId) {
  if (-not $Action.revert) { return 'none' }
  $ui = Get-RRUi
  if ($Action.revert -eq 'inv-search-clear') {
    $el = Find-RRTarget $Action.target $ui
    if ($el) { Invoke-RRClickAt $el.CX $el.CY 400; $ok = Clear-RREdit $el; Start-Sleep -Milliseconds 1200; return $(if ($ok) { 'search emptied' } else { 'search could not be emptied' }) }
    return 'search field not found'
  }
  $cs = Get-RRCatalogScreen $ScreenId
  $rv = @($cs.actions | Where-Object { $_.id -eq $Action.revert })[0]
  if (-not $rv) { return "revert '$($Action.revert)' not in the catalog" }
  $st = Get-RRAppState $ui
  $d = Get-RRPreDecision $rv $st $ui
  if ($d.decision -ne 'continue') { return "revert skipped: $($d.reason)" }
  Invoke-RRClickAt $d.target.CX $d.target.CY 1500
  return "reverted with $($rv.id)"
}

# Brings MAC1 to a screen through the dashboard tabs (catalog navigation actions only).
function Enter-RRExploreScreen([string]$ScreenId) {
  # Phase 3.4: navigation starts only from a screen recovery may leave (dashboard family or the menu, idle).
  $cur = Get-RRAppState
  if ($cur.state -ne 'Idle' -or $cur.screen.id -notin $script:RRRecoverySafeScreens) { return $cur }
  Show-RRDashboard
  if ($ScreenId -eq 'Dashboard.Overview') { return (Get-RRAppState) }
  $ov = Get-RRCatalogScreen 'Dashboard.Overview'
  $nav = @($ov.actions | Where-Object { $_.kind -eq 'navigation' -and $_.expect.screen -eq $ScreenId })[0]
  if (-not $nav) { return $null }
  $ui = Get-RRUi; $st = Get-RRAppState $ui
  $d = Get-RRPreDecision $nav $st $ui
  if ($d.decision -ne 'continue') { return $null }
  Invoke-RRClickAt $d.target.CX $d.target.CY 2000
  $st2 = Get-RRAppState
  Save-RRLearnedScreen $st2
  return $st2
}

# The cross-tab tour: the five dashboard tabs one after the other (tab clicks only), the figures of each tab
# (qa-rules.json crossTab.figures), a screenshot of each tab. A tab whose content is not in the catalog is
# named by the tab that was clicked (Medium) and learned on this PC. Returns the snapshot.
function Invoke-RRDashboardTour([string]$Name) {
  $ct = (Get-RRQaRules).crossTab
  $snap = [ordered]@{ name = $Name; at = (Get-Date).ToString('yyyy-MM-dd HH:mm:ss'); tabs = [ordered]@{} }
  $cur = Get-RRAppState
  if ($cur.state -ne 'Idle' -or $cur.screen.id -notin $script:RRRecoverySafeScreens) {
    $rv = Invoke-RRSmartRecovery "tour $Name start" '' "MAC1 shows $($cur.screen.id) ($($cur.state)) before the tour"
    if ((Get-RRRecoveryConsequence $rv) -ne 'continue') { $snap['stopped'] = "recovery $($rv.outcome) before the tour: $($rv.cause)"; return $snap }
  }
  Show-RRDashboard
  foreach ($tab in @($ct.tabs)) {
    Assert-RRNotStopped
    $act = @((Get-RRCatalog).globalActions | Where-Object { $_.target.name -eq $tab })[0]
    $ui = Get-RRUi; $st = Get-RRAppState $ui
    $d = Get-RRPreDecision $act $st $ui
    $rec = [ordered]@{ reached = $false; verified = $false; screenId = ''; figures = [ordered]@{}; evidence = ''; reason = '' }
    if ($d.decision -in @('wait', 'recover')) {
      $rv = Invoke-RRSmartRecovery "tour $Name tab $tab" '' "decision before the tab: $($d.decision) ($($d.reason))"
      if ((Get-RRRecoveryConsequence $rv) -eq 'continue') { $ui = Get-RRUi; $st = Get-RRAppState $ui; $d = Get-RRPreDecision $act $st $ui }
      else { $rec.reason = "recovery $($rv.outcome): $($rv.cause)"; $snap.tabs[$tab] = $rec; $snap['stopped'] = $rec.reason; break }
    }
    if ($d.decision -ne 'continue') { $rec.reason = $d.reason; $snap.tabs[$tab] = $rec; continue }
    if ($script:RRExplore) { $script:RRExplore.actions++ }
    Invoke-RRClickAt $d.target.CX $d.target.CY 2000
    $ui2 = Get-RRUi; $st2 = Get-RRAppState $ui2
    $expected = [string]$act.expect.screen
    $rec.screenId = $st2.screen.id
    if ($st2.screen.id -eq $expected) { $rec.reached = $true; $rec.verified = [bool]$st2.screen.verified }
    elseif ($st2.screen.id -eq 'Dashboard.Other' -and $st2.state -eq 'Idle') {
      # The tab content is not in the catalog (not verified on this build): named by the tab clicked.
      $rec.reached = $true; $rec.verified = $false; $rec.screenId = "$expected (by its tab)"
      Save-RRLearnedScreen ([ordered]@{ fingerprint = $st2.fingerprint; screen = @{ id = $expected; source = 'tab' }; labels = $st2.labels })
    } else {
      $rec.reason = "MAC1 shows $($st2.screen.id) ($($st2.state))"
      # Phase 3.4: back to the dashboard only when it is safe; the rest of the tour stops otherwise.
      $rv = Invoke-RRSmartRecovery "tour $Name tab $tab" '' "the tab $tab did not show $expected"
      $rec['recovery'] = $rv.outcome
      if ((Get-RRRecoveryConsequence $rv) -ne 'continue') { $rec.evidence = Save-RRIntelShot "tour-$Name-$($tab -replace ' ', '')"; $snap.tabs[$tab] = $rec; $snap['stopped'] = "recovery $($rv.outcome) after the tab $tab"; break }
    }
    if ($rec.reached) { foreach ($f in @($ct.figures | Where-Object { $_.tab -eq $tab })) { $rec.figures[$f.id] = Get-RRFigure $ui2 $f } }
    $rec.evidence = Save-RRIntelShot "tour-$Name-$($tab -replace ' ', '')"
    $rec['labels'] = @($st2.labels | Select-Object -First 40)
    $snap.tabs[$tab] = $rec
    Write-RRIntel 'exploration' "tour $Name`: tab $tab" (ConvertTo-RRStateSummary $st2) "$(if ($rec.reached) { "reached ($($rec.screenId)); figures: $((@($rec.figures.Keys | ForEach-Object { "$_=$($rec.figures[$_])" })) -join ', ')" } else { "not reached: $($rec.reason)" })" 'continue (decision engine)' "navigation 'tab $tab'" $(if ($rec.reached -and $rec.verified) { 'Verified' } elseif ($rec.reached) { 'Not Verified' } else { 'Unexpected Behavior' }) $(if ($rec.verified) { 'High' } else { 'Medium' }) 'Cross-tab tour.' -Evidence @($rec.evidence) -Key "tour|$Name|$tab|$(Get-Date)" | Out-Null
  }
  if (-not $snap['stopped']) { try { Show-RRDashboard } catch { if ($_.Exception.Message -like 'RR-*') { throw } } }
  return $snap
}

# Findings of the cross-tab checks. The first tour only keeps its checks; the last tour decides: a failed
# check is reproduced when the same rule and figures failed in the first tour too. When there is no last tour
# (the session stopped), the first tour is decided alone (not reproduced).
function Add-RRTourFindings($Snap, $First, [switch]$Final) {
  $checks = @(Get-RRCrossChecks $Snap)
  if ($First) {
    foreach ($tab in @($Snap.tabs.Keys)) {
      $a = $First.tabs[$tab]; $b = $Snap.tabs[$tab]
      if (-not $a -or -not $b) { continue }
      foreach ($k in @($b.figures.Keys)) {
        $va = $a.figures[$k]; $vb = $b.figures[$k]
        if ($null -ne $va -and $null -ne $vb) { $c = New-RRCheck 'X-STABLE' ([Math]::Abs($va - $vb) -le 0.01) "$k = $va (first tour)" "$k = $vb (last tour)" "$tab $k between the first and the last tour" 'Medium'; $c['verifiedScreens'] = $true; $checks += $c }
      }
    }
  }
  $script:RRExplore.tours += [ordered]@{ name = $Snap.name; at = $Snap.at; tabs = $Snap.tabs; checks = $checks }
  $found = @()
  if ($Final) {
    $firstFailed = @()
    if ($First) { $t0 = @($script:RRExplore.tours | Where-Object { $_.name -eq $First.name })[0]; if ($t0) { $firstFailed = @($t0.checks | Where-Object { -not $_.ok } | ForEach-Object { "$($_.ruleId)|$($_.detail)" }) } }
    foreach ($c in @($checks | Where-Object { -not $_.ok })) {
      # A check that could not be compared (a figure was not read) is no finding: it is kept apart.
      if ($c.notVerified) { $script:RRExplore.notCompared += [ordered]@{ ruleId = [string]$c.ruleId; detail = [string]$c.detail; actual = [string]$c.actual; scenario = "tour/$($Snap.name)" }; continue }
      $after = @{ screen = @{ id = 'Dashboard (cross-tab)'; verified = [bool]$c.verifiedScreens } }
      $rep = ($First -and $firstFailed -contains "$($c.ruleId)|$($c.detail)") -or ($c.ruleId -eq 'X-STABLE')
      $f = Get-RRFinding $c $after $rep
      $f['scenario'] = "tour/$($Snap.name)"
      $found += $f
      Save-RRFindingOnPc $f
    }
    foreach ($f in $found) { $script:RRExplore.findings += $f }
  }
  Save-RRExplore
  return $found
}

# One exploration session. Returns the session record (also saved to auto\explore.json).
function Invoke-RRExploreSession([string]$OutFile, [string[]]$Screens = @('Dashboard.Overview', 'Dashboard.Inventory', 'Dashboard.Sales'), [int]$MaxActions = 50, [int]$BudgetSec = 600, [switch]$Force, [string]$Build = '', [switch]$NoTour) {
  $script:RRExplore = [ordered]@{ file = $OutFile; startedAt = (Get-Date).ToString('yyyy-MM-dd HH:mm:ss'); build = $Build; mode = [string]$script:Mode; maxActions = $MaxActions; budgetSec = $BudgetSec
    screens = @(); scenarios = @(); findings = @(); notCompared = @(); tours = @(); recoveries = @(); isolated = @(); actions = 0; stoppedReason = ''; finishedAt = ''
    simulated = [bool]$script:RRSimulated; evidenceBasis = $(if ($script:RRSimulated) { 'simulation' } else { 'real MAC1' }) }
  if (Get-Command Reset-RRSmartRecovery -ErrorAction SilentlyContinue) { Reset-RRSmartRecovery }
  if (Get-Command Start-RRKnowledgeSession -ErrorAction SilentlyContinue) { Start-RRKnowledgeSession $Build }
  $deadline = (Get-Date).AddSeconds($BudgetSec)
  # The dashboard tabs feed each other: a tour of all five tabs first, with the cross-tab checks.
  $firstTour = $null
  if (-not $NoTour) {
    $firstTour = Invoke-RRDashboardTour 'first'; $null = Add-RRTourFindings $firstTour $null
    if ($firstTour['stopped'] -and -not (Test-RRSafeToContinue)) { $script:RRExplore.stoppedReason = "first tour: $($firstTour['stopped'])" }
  }
  $explored = @(Get-RRExploredOnPc | ForEach-Object { $_.key })
  $problems = 0
  foreach ($sid in $Screens) {
    if ($script:RRExplore.stoppedReason) { break }
    Assert-RRNotStopped
    $st = Enter-RRExploreScreen $sid
    $screenRec = [ordered]@{ id = $sid; reached = [bool]($st -and $st.screen.id -eq $sid); state = $(if ($st) { ConvertTo-RRStateSummary $st }) }
    $script:RRExplore.screens += $screenRec
    if (-not $screenRec.reached) {
      Write-RRIntel 'exploration' "enter $sid" (ConvertTo-RRStateSummary $st) "the screen $sid was not reached (MAC1 shows $(if ($st) { $st.screen.id } else { '?' }))" 'smart recovery, then skip this screen' 'none' 'skipped' 'High' 'Not Verified: the scenarios of this screen were not run.' -Shot -Key "ex|enter|$sid" | Out-Null
      $rv = Invoke-RRSmartRecovery "enter $sid" '' "the screen $sid was not reached"
      $screenRec['recovery'] = $rv.outcome
      $script:RRExplore.isolated += [ordered]@{ screen = $sid; reason = "not reached (MAC1 showed $(if ($st) { $st.screen.id } else { '?' })); recovery $($rv.outcome)" }
      if ((Get-RRRecoveryConsequence $rv) -eq 'stop') { $script:RRExplore.stoppedReason = "recovery $($rv.outcome): $($rv.cause)"; break }
      continue
    }
    $isolatedHere = $false
    foreach ($sc in @(Get-RRExploreScenarios $sid)) {
      Assert-RRNotStopped
      $rec = [ordered]@{ id = $sc.id; screen = $sid; action = $sc.action.id; label = $sc.action.label; input = $sc.input; testCases = $sc.testCases; beyond = $sc.beyond
        decision = ''; reason = ''; checks = @(); findings = @(); revert = ''; evidenceBefore = ''; evidenceAfter = ''; ms = 0 }
      $key = "$Build|$($sc.id)"
      if (-not $Force -and $explored -contains $key) { $rec.decision = 'skip'; $rec.reason = 'already explored on this build on this PC'; $script:RRExplore.scenarios += $rec; continue }
      if ($script:RRExplore.actions -ge $MaxActions) { $script:RRExplore.stoppedReason = "the limit of $MaxActions actions was reached"; break }
      if ((Get-Date) -gt $deadline) { $script:RRExplore.stoppedReason = "the time budget of $BudgetSec s was used"; break }
      $sw = [Diagnostics.Stopwatch]::StartNew()
      $ui = Get-RRUi; $before = Get-RRAppState $ui
      if ($before.screen.id -ne $sid) { $before = Enter-RRExploreScreen $sid; $ui = Get-RRUi }
      $typed = $null
      if ($sc.action.kind -eq 'input') { $typed = Resolve-RRExploreInput $sc.input $before; if ($null -eq $typed) { $rec.decision = 'skip'; $rec.reason = "the input $($sc.input) needs a value from the screen that is not there (no invented data)"; $script:RRExplore.scenarios += $rec; continue } }
      $pre = Get-RRPreDecision $sc.action $before $ui
      if ($pre.decision -in @('wait', 'recover')) {
        # Phase 3.4: the smart recovery reads the state, picks one strategy, verifies; never a blind retry.
        $rv = Invoke-RRSmartRecovery $sc.id $sid "decision before the action: $($pre.decision) ($($pre.reason))"
        $rec['recovery'] = $rv.outcome
        $cq = Get-RRRecoveryConsequence $rv
        if ($cq -eq 'continue') { $ui = Get-RRUi; $before = Get-RRAppState $ui; $pre = Get-RRPreDecision $sc.action $before $ui }
        else {
          $rec.decision = 'isolated'; $rec.reason = "recovery $($rv.outcome): $($rv.cause)"
          $script:RRExplore.scenarios += $rec
          $script:RRExplore.isolated += [ordered]@{ screen = $sid; reason = "scenario $($sc.id): recovery $($rv.outcome) ($($rv.cause))" }
          if ($cq -eq 'stop') { $script:RRExplore.stoppedReason = "recovery $($rv.outcome): $($rv.cause)" }
          $isolatedHere = $true; break
        }
      }
      $rec.decision = $pre.decision; $rec.reason = $pre.reason
      if ($pre.decision -ne 'continue') {
        Write-RRIntel 'exploration' $sc.id (ConvertTo-RRStateSummary $before) $pre.reason "$($pre.decision) (decision engine)" 'none' $pre.decision $pre.confidence 'The action was not run.' -Key "ex|$($sc.id)|$($pre.decision)" | Out-Null
        $script:RRExplore.scenarios += $rec
        if ($pre.decision -eq 'stop') {
          # Phase 3.4: a stop with MAC1 still running goes through the recovery engine, which records why it is
          # not safe (it presses nothing on an unknown message) or recovers when a safe way exists.
          if ($before.state -ne 'Closed') { $rv = Invoke-RRSmartRecovery $sc.id $sid "decision before the action: stop ($($pre.reason))"; $rec['recovery'] = $rv.outcome; $script:RRExplore.isolated += [ordered]@{ screen = $sid; reason = "scenario $($sc.id): $($pre.reason); recovery $($rv.outcome)" }; $script:RRExplore.stoppedReason = "recovery $($rv.outcome): $($pre.reason)" }
          else { $script:RRExplore.stoppedReason = $pre.reason }
          break
        }
        $problems++; if ($problems -ge 3) { $script:RRExplore.stoppedReason = '3 actions in a row could not run'; break }
        continue
      }
      $rec.evidenceBefore = Save-RRIntelShot "explore-before-$($sc.action.id)"
      Invoke-RRExploreAct $sc.action $pre.target $typed
      $script:RRExplore.actions++
      $ui2 = Get-RRUi; $after = Get-RRAppState $ui2
      Save-RRLearnedScreen $after
      $checks = @(Get-RRChecks $sc.action $typed $after $ui2 $before)
      $failed = @($checks | Where-Object { -not $_.ok })
      $findings = @()
      if ($failed.Count) {
        # A second read 1 s later: a finding is reproduced only when the same rule fails again.
        Start-Sleep -Seconds 1
        $ui3 = Get-RRUi; $after3 = Get-RRAppState $ui3
        $again = @(Get-RRChecks $sc.action $typed $after3 $ui3 $before | Where-Object { -not $_.ok } | ForEach-Object { $_.ruleId })
        foreach ($c in $failed) {
          $f = Get-RRFinding $c $after ($again -contains $c.ruleId)
          $f['scenario'] = $sc.id
          $findings += $f
          Save-RRFindingOnPc $f
        }
      }
      $post = Get-RRPostDecision $after $findings
      $rec.evidenceAfter = Save-RRIntelShot "explore-after-$($sc.action.id)"
      $rec.checks = $checks; $rec.findings = $findings
      foreach ($f in $findings) { $script:RRExplore.findings += $f }
      $cls = if ($findings.Count) { (@($findings | ForEach-Object { $_.class }) | Select-Object -Unique) -join ', ' } else { 'Verified' }
      $null = Write-RRIntel 'exploration' "$($sc.action.label)$(if ($null -ne $typed) { " '$(if ($typed.Length -gt 40) { $typed.Substring(0, 40) + '...' } else { $typed })'" })" (ConvertTo-RRStateSummary $after) "$(@($checks).Count) check(s), $($failed.Count) failed$(if ($findings.Count) { ': ' + ((@($findings | ForEach-Object { "$($_.ruleId) $($_.class)$(if ($_.known) { ' (known ' + ($_.known -split ':')[0] + ')' } elseif ($_.earlier) { ' (seen before)' })" })) -join '; ') })" "$($post.decision) (decision engine)" "$($sc.action.kind) '$($sc.action.id)'" $cls $post.confidence $post.reason -Evidence @($rec.evidenceBefore, $rec.evidenceAfter) -Key "ex|$($sc.id)|$(Get-Date)"
      $rec.revert = Invoke-RRExploreRevert $sc.action $sid
      $rec.ms = $sw.ElapsedMilliseconds
      $rec.postDecision = $post.decision; $rec.postReason = $post.reason
      $script:RRExplore.scenarios += $rec
      Save-RRExploredOnPc $key $cls
      Save-RRExplore
      $problems = 0
      if ($post.decision -eq 'stop') {
        if ($after.state -ne 'Closed') {
          $rv = Invoke-RRSmartRecovery $sc.id $sid "decision after the action: stop ($($post.reason))"; $rec['recovery'] = $rv.outcome
          $script:RRExplore.isolated += [ordered]@{ screen = $sid; reason = "after $($sc.id): $($post.reason); recovery $($rv.outcome)" }
          if ((Get-RRRecoveryConsequence $rv) -eq 'continue') { $isolatedHere = $true; break }
          $script:RRExplore.stoppedReason = "recovery $($rv.outcome): $($post.reason)"
        } else { $script:RRExplore.stoppedReason = $post.reason }
        break
      }
      if ($post.decision -eq 'recover') {
        $rv = Invoke-RRSmartRecovery $sc.id $sid "decision after the action: $($post.reason)"
        $rec['recovery'] = $rv.outcome
        $cq = Get-RRRecoveryConsequence $rv
        if ($cq -ne 'continue') {
          $script:RRExplore.isolated += [ordered]@{ screen = $sid; reason = "after $($sc.id): recovery $($rv.outcome) ($($rv.cause))" }
          if ($cq -eq 'stop') { $script:RRExplore.stoppedReason = "recovery $($rv.outcome): $($rv.cause)" }
          $isolatedHere = $true; break
        }
      }
    }
    if ($isolatedHere -and -not $script:RRExplore.stoppedReason) { Save-RRExplore; continue }
  }
  # The last tour: the cross-tab checks again, and whether the figures stayed the same after the actions.
  if ($firstTour) {
    $last = $null
    if (-not $script:RRExplore.stoppedReason) { try { $last = Invoke-RRDashboardTour 'last' } catch { if ($_.Exception.Message -like 'RR-STOP:*') { throw } } }
    if ($last) { $null = Add-RRTourFindings $last $firstTour -Final } else { $null = Add-RRTourFindings $firstTour $null -Final }
  }
  # Back to the dashboard only when MAC1 is on a screen recovery may leave (never from a document or a sign-in).
  $endSt = Get-RRAppState
  if ($endSt.state -eq 'Idle' -and $endSt.screen.id -in $script:RRRecoverySafeScreens) { try { Show-RRDashboard } catch { if ($_.Exception.Message -like 'RR-*') { throw } } }
  $script:RRExplore.finishedAt = (Get-Date).ToString('yyyy-MM-dd HH:mm:ss')
  # Phase 3.5: the session's verified facts go to the knowledge of this PC (traceable, never a rule).
  if (Get-Command Update-RRKnowledgeFromSession -ErrorAction SilentlyContinue) { try { $script:RRExplore.knowledge = Update-RRKnowledgeFromSession $script:RRExplore } catch { $script:RRExplore.knowledge = [ordered]@{ error = $_.Exception.Message } } }
  Save-RRExplore
  return $script:RRExplore
}
