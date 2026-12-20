# Phase 3.6: Advanced QA Reporting and Quality Intelligence.
#
# New-RRQuality reads one run folder (run.json, auto\explore.json, auto\intel.jsonl) and the knowledge of
# this PC, and returns one object. The HTML report (through /api/run/quality) and the PDF report use the same
# object, so they show the same figures. Rules of this file:
#   - every count is counted from the files; nothing is estimated. Coverage is "n of m catalog scenarios",
#     never a percentage of MAC1.
#   - automated test case results, exploration findings, verified defects, unverified observations,
#     simulated results and results of the real MAC1 are kept in separate parts, each with its basis.
#   - a recommendation names the fact it comes from.
# No database call. Keep this file ASCII only.

function Get-RRQProps($O) { if ($null -eq $O) { return @() }; if ($O -is [System.Collections.IDictionary]) { return @($O.Keys | ForEach-Object { [pscustomobject]@{ Name = $_; Value = $O[$_] } }) }; return @($O.PSObject.Properties) }

function Test-RRQShot([string]$RunDir, [string]$Rel) {
  if (-not $Rel -or $Rel -like '(*') { return $false }
  $p = if ([IO.Path]::IsPathRooted($Rel)) { $Rel } else { Join-Path $RunDir ($Rel -replace '/', '\') }
  if (Test-Path -LiteralPath $p) { return $true }
  return (Test-Path -LiteralPath (Join-Path (Join-Path $RunDir 'auto') ($Rel -replace '/', '\')))
}

function New-RRQuality([string]$RunDir) {
  $run = $null; $t = Read-RRText (Join-Path $RunDir 'run.json'); if ($t) { $run = $t | ConvertFrom-Json }
  $ex = $null; $t = Read-RRText (Join-Path $RunDir 'auto\explore.json'); if ($t) { try { $ex = $t | ConvertFrom-Json } catch { } }
  $intel = @(); $f = Join-Path $RunDir 'auto\intel.jsonl'
  if (Test-Path -LiteralPath $f) { foreach ($ln in [IO.File]::ReadAllLines($f)) { if ($ln.Trim().StartsWith('{')) { try { $intel += ($ln | ConvertFrom-Json) } catch { } } } }
  $build = if ($ex -and $ex.build) { [string]$ex.build } elseif ($run) { [string]$run.build } else { '' }
  $q = [ordered]@{ generatedAt = (Get-Date).ToString('yyyy-MM-dd HH:mm:ss'); run = $(if ($run) { [string]$run.id } else { '' }); build = $build; mode = $(if ($run) { [string]$run.mode } else { '' }) }

  # ---- 1. automated test case results (kept apart from the exploration)
  $names = @('Passed', 'Passed on UI, DB Not Verified', 'Failed', 'Blocked', 'Needs investigation', 'Not run')
  $res = @{}; if ($run -and $run.results) { foreach ($p in $run.results.PSObject.Properties) { $res[[string]$p.Name] = $p.Value } }
  $cases = @(); if ($run) { $cases = @($run.cases) }
  $byOut = [ordered]@{}; foreach ($n in $names) { $byOut[$n] = 0 }; $noResult = 0; $auto = 0; $manual = 0
  $failedCases = @(); $noEvidence = @()
  foreach ($c in $cases) {
    $r = $res[[string]$c.id]; $o = if ($r) { [string]$r.outcome } else { '' }
    if (-not $o) { $noResult++; continue }
    if ($byOut.Contains($o)) { $byOut[$o]++ }
    if ($r.auto) { $auto++ } else { $manual++ }
    if ($o -in @('Failed', 'Blocked', 'Needs investigation')) { $failedCases += [ordered]@{ code = $c.code; outcome = $o; reason = [string]$(if ($r.auto -and $r.auto.reason) { $r.auto.reason } else { $r.comment }) } }
    if ($o -like 'Passed*' -and -not @($r.evidence).Count) { $noEvidence += [ordered]@{ code = $c.code; outcome = $o; missing = 'no screenshot attached to the result' } }
  }
  $q.cases = [ordered]@{ basis = 'Automated and manual test case results of this run on the MAC1 it ran against (not the exploration, not a simulation)'; total = $cases.Count; withResult = $cases.Count - $noResult; noResult = $noResult; automatic = $auto; manual = $manual; byOutcome = $byOut; failedOrBlocked = $failedCases; passedWithoutEvidence = $noEvidence }

  # ---- 2. exploration
  $classes = @('Confirmed Defect', 'Unexpected Behavior', 'Potential Risk', 'Exploratory Observation', 'Not Verified')
  if (-not $ex) { $q.exploration = $null }
  else {
    $basis = if ($ex.evidenceBasis) { [string]$ex.evidenceBasis } elseif ($ex.simulated) { 'simulation' } else { 'real MAC1 (recorded before the evidence basis was stored)' }
    $sc = @($ex.scenarios | Where-Object { $_ })
    $fl = @($ex.findings | Where-Object { $_ })
    $dups = @(); if ($ex.knowledge -and $ex.knowledge.duplicates) { $dups = @($ex.knowledge.duplicates | Where-Object { $_ }) }
    $dupFp = @($dups | ForEach-Object { [string]$_.fingerprint })
    $fRows = @(foreach ($x in $fl) { [ordered]@{ class = [string]$x.class; ruleId = [string]$x.ruleId; screen = [string]$x.screen; detail = [string]$x.detail; expected = [string]$x.expected; actual = [string]$x.actual; source = [string]$x.source; confidence = [string]$x.confidence; reproduced = [bool]$x.reproduced
          status = $(if ($x.known) { 'known: ' + $x.known } elseif ($dupFp -contains [string]$x.fingerprint) { 'duplicate of another run' } elseif ($x.earlier) { [string]$x.earlier } else { 'new' }); scenario = [string]$x.scenario } })
    $byClass = [ordered]@{}; foreach ($c in $classes) { $byClass[$c] = @($fRows | Where-Object { $_.class -eq $c }).Count }
    $screens = @(foreach ($s in @($ex.screens | Where-Object { $_ })) { [ordered]@{ id = [string]$s.id; reached = [bool]$s.reached; recovery = [string]$s.recovery } })
    $tours = @(foreach ($tt in @($ex.tours | Where-Object { $_ })) { [ordered]@{ name = [string]$tt.name; tabs = @(foreach ($p in (Get-RRQProps $tt.tabs)) { [ordered]@{ tab = $p.Name; reached = [bool]$p.Value.reached; verified = [bool]$p.Value.verified; screen = [string]$p.Value.screenId } }); checks = @($tt.checks).Count; failed = @($tt.checks | Where-Object { $_ -and -not $_.ok }).Count } })
    $notRun = @(foreach ($x in $sc) { if ($x.decision -ne 'continue') { [ordered]@{ scenario = [string]$x.id; decision = [string]$x.decision; reason = [string]$x.reason } } })
    $q.exploration = [ordered]@{ basis = $basis; simulated = ($basis -eq 'simulation'); startedAt = [string]$ex.startedAt; finishedAt = [string]$ex.finishedAt; stoppedReason = [string]$ex.stoppedReason; actions = [int]$ex.actions
      scenarios = $sc.Count; executed = @($sc | Where-Object { $_.decision -eq 'continue' }).Count; skipped = @($sc | Where-Object { $_.decision -in @('skip', 'stop') }).Count; isolated = @($sc | Where-Object { $_.decision -eq 'isolated' }).Count
      screens = $screens; tours = $tours; findings = $fRows; byClass = $byClass; notRun = $notRun; isolatedAreas = @($ex.isolated | Where-Object { $_ } | ForEach-Object { [ordered]@{ screen = [string]$_.screen; reason = [string]$_.reason } })
      notCompared = @($ex.notCompared | Where-Object { $_ }).Count; known = @($fRows | Where-Object { $_.status -like 'known*' }).Count; duplicates = $dups.Count; seenBefore = @($fRows | Where-Object { $_.status -like 'seen before*' }).Count; new = @($fRows | Where-Object { $_.status -eq 'new' }).Count }
  }

  # ---- 3. coverage (measured from the catalog; null when no exploration)
  $q.coverage = $null
  if ($ex -and $ex.knowledge -and $ex.knowledge.unexplored) {
    $u = $ex.knowledge.unexplored
    $q.coverage = [ordered]@{ build = [string]$u.build; catalogScenarios = [int]$u.catalogScenarios; exploredOnBuild = [int]$u.exploredOnBuild
      text = "$([int]$u.exploredOnBuild) of $([int]$u.catalogScenarios) catalog scenarios explored on build $($u.build) on this PC (measured; the catalog covers the dashboard only)"
      notExplored = @($u.notExplored | Where-Object { $_ } | ForEach-Object { [ordered]@{ id = [string]$_.id; screen = [string]$_.screen; testCases = (@($_.testCases) -join ', ') } })
      screensWithoutActions = @($u.screensWithoutActions | Where-Object { $_ } | ForEach-Object { [ordered]@{ area = [string]$_.area; reason = [string]$_.reason } })
      excluded = @($u.excluded | Where-Object { $_ } | ForEach-Object { [ordered]@{ area = [string]$_.area; reason = [string]$_.reason } }); note = [string]$u.note }
  }

  # ---- 4. recovery: smart recovery of the exploration (3.4) and the second chances of the cases (Phase 2)
  $recs = @(); if ($ex) { $recs = @($ex.recoveries | Where-Object { $_ }) }
  $outcomes = @('Recovered', 'RecoveryFailed', 'NotSafe', 'UnknownState', 'NotResponding', 'SessionLost')
  $byRec = [ordered]@{}; foreach ($o in $outcomes) { $byRec[$o] = @($recs | Where-Object { $_.outcome -eq $o }).Count }
  $sec = @($intel | Where-Object { $_.event -eq 'second chance' })
  $q.recovery = [ordered]@{ attempts = $recs.Count; byOutcome = $byRec
    text = $(if ($recs.Count) { "$($byRec['Recovered']) of $($recs.Count) recovery attempt(s) recovered and verified" } else { 'no recovery was needed' })
    repeatRefused = @($recs | Where-Object { $_.repeatRefused }).Count
    list = @(foreach ($r in $recs) { [ordered]@{ at = [string]$r.at; context = [string]$r.context; cause = [string]$r.cause; strategy = [string]$r.strategy; done = [string]$r.done; outcome = [string]$r.outcome; confidence = [string]$r.confidence; after = $(if ($r.after) { "$($r.after.screen) ($($r.after.state))" } else { '' }); session = [string]$r.session } })
    caseSecondChances = $sec.Count; caseDataRisks = @($intel | Where-Object { $_.event -eq 'data risk' }).Count }

  # ---- 5. evidence quality (files checked on disk)
  $miss = @()
  if ($ex) {
    foreach ($x in @($ex.scenarios | Where-Object { $_ -and $_.decision -eq 'continue' })) {
      if (-not (Test-RRQShot $RunDir ([string]$x.evidenceBefore))) { $miss += [ordered]@{ item = "scenario $($x.id)"; missing = 'screenshot before the action' } }
      if (-not (Test-RRQShot $RunDir ([string]$x.evidenceAfter))) { $miss += [ordered]@{ item = "scenario $($x.id)"; missing = 'screenshot after the action' } }
    }
    foreach ($tt in @($ex.tours | Where-Object { $_ })) { foreach ($p in (Get-RRQProps $tt.tabs)) { if ($p.Value.reached -and -not (Test-RRQShot $RunDir ([string]$p.Value.evidence))) { $miss += [ordered]@{ item = "tour $($tt.name) tab $($p.Name)"; missing = 'screenshot of the tab' } } } }
    foreach ($r in $recs) { if (-not (Test-RRQShot $RunDir ([string]$r.evidenceBefore)) -or -not (Test-RRQShot $RunDir ([string]$r.evidenceAfter))) { $miss += [ordered]@{ item = "recovery $($r.context)"; missing = 'screenshot before or after the recovery' } } }
  }
  $expected = 0; if ($ex) { $expected = 2 * @($ex.scenarios | Where-Object { $_ -and $_.decision -eq 'continue' }).Count + 2 * $recs.Count; foreach ($tt in @($ex.tours | Where-Object { $_ })) { $expected += @((Get-RRQProps $tt.tabs) | Where-Object { $_.Value.reached }).Count } }
  $q.evidence = [ordered]@{ expectedShots = $expected; missingShots = $miss.Count; text = $(if ($expected) { "$($expected - $miss.Count) of $expected expected exploration screenshot(s) found on disk" } else { 'no exploration screenshot expected' }); missing = @($miss | Select-Object -First 60); casesPassedWithoutEvidence = $noEvidence.Count }

  # ---- 6. decision log (the decisions and their reasons, in order)
  $dl = @()
  if ($ex) {
    foreach ($x in @($ex.scenarios | Where-Object { $_ })) { $dl += [ordered]@{ what = "scenario $($x.id)"; decision = [string]$x.decision; reason = [string]$x.reason; after = $(if ($x.postDecision) { "$($x.postDecision): $($x.postReason)" } else { '' }); recovery = [string]$x.recovery } }
    foreach ($r in $recs) { $dl += [ordered]@{ what = "recovery $($r.context)"; decision = "strategy $($r.strategy)"; reason = [string]$r.cause; after = [string]$r.outcome; recovery = [string]$r.done } }
  }
  $q.decisions = @($dl | Select-Object -First 200)

  # ---- 7. knowledge reuse and learning
  $q.knowledge = $null
  if ($ex -and $ex.knowledge) {
    $k = $ex.knowledge
    $q.knowledge = [ordered]@{ basis = [string]$k.basis; reused = $k.reused; newEntries = @($k.newEntries).Count; newSample = @($k.newEntries | Select-Object -First 20); updated = [int]$k.updated
      changed = @($k.changed | Where-Object { $_ }); contradictions = @($k.contradictions | Where-Object { $_ }); notReproduced = @($k.notReproduced | Where-Object { $_ }); totalEntries = [int]$k.totalEntries; error = [string]$k.error }
  }
  $q.knowledgeView = $null
  if (Get-Command Get-RRKnowledgeView -ErrorAction SilentlyContinue) { try { $q.knowledgeView = Get-RRKnowledgeView $build } catch { } }

  # ---- 8. confidence explained
  $q.confidence = @(
    [ordered]@{ class = 'Confirmed Defect'; meaning = 'A written requirement (its source is shown) is broken, High confidence, seen again on a second read or tour, on a screen verified for this build. A bug draft only; a person saves it.' },
    [ordered]@{ class = 'Unexpected Behavior'; meaning = 'A consistency rule without a written source is broken, or a requirement break the tool is not fully sure of (not reproduced, Medium confidence).' },
    [ordered]@{ class = 'Potential Risk'; meaning = 'Something that could hide a wrong result: a recovery that was not safe, a lost session, MAC1 not responding, a business action with an unknown result.' },
    [ordered]@{ class = 'Exploratory Observation'; meaning = 'What was seen, with no rule to judge it. Never expected behaviour and never a business rule.' },
    [ordered]@{ class = 'Not Verified'; meaning = 'The check could not be made: a screen not verified on this build, a figure that could not be read, a database check not made in mode B.' },
    [ordered]@{ class = 'High / Medium / Low'; meaning = 'High: read from a verified screen or an exact rule. Medium: a screen known only from a test case or by the tab clicked, or a waiting state. Low: the screen could not be understood.' })

  # ---- 9. execution health (counted)
  $icls = [ordered]@{}; foreach ($c in @('Verified') + $classes) { $icls[$c] = @($intel | Where-Object { $_.classification -eq $c }).Count }
  $dur = ''; if ($ex -and $ex.startedAt -and $ex.finishedAt) { try { $dur = "$([int]((([datetime]$ex.finishedAt) - ([datetime]$ex.startedAt)).TotalSeconds)) s" } catch { } }
  $q.health = [ordered]@{ explorationDuration = $dur; explorationStopped = $(if ($ex) { [string]$ex.stoppedReason } else { '' }); intelRecords = $intel.Count; intelByClass = $icls
    sessionChecks = @($intel | Where-Object { $_.event -eq 'session check' }).Count; sessionPaused = @($intel | Where-Object { $_.event -eq 'session paused' }).Count
    notResponding = @($recs | Where-Object { $_.outcome -eq 'NotResponding' }).Count + @($intel | Where-Object { $_.analysis -like '*not responding*' }).Count
    secondChances = $sec.Count; dataRisks = $q.recovery.caseDataRisks; recoveries = $recs.Count; recovered = $byRec['Recovered'] }

  # ---- 10. risk-based recommendations (each from a counted fact)
  $rec = @()
  if ($q.exploration) {
    $e = $q.exploration
    if ($e.simulated) { $rec += [ordered]@{ priority = 1; text = 'Repeat this exploration on the real MAC1 before relying on it.'; from = 'the exploration ran on a simulation' } }
    foreach ($x in @($e.findings | Where-Object { $_.class -eq 'Confirmed Defect' -and $_.status -eq 'new' })) { $rec += [ordered]@{ priority = 1; text = "Prepare a bug draft for $($x.ruleId) on $($x.screen) (a person reviews and saves it)."; from = "Confirmed Defect: $($x.detail) ($($x.source))" } }
    foreach ($x in @($e.findings | Where-Object { $_.class -eq 'Unexpected Behavior' })) { $rec += [ordered]@{ priority = 2; text = "Check by hand: $($x.detail) on $($x.screen)."; from = "Unexpected Behavior ($($x.ruleId))" } }
    foreach ($x in @($e.findings | Where-Object { $_.class -eq 'Not Verified' } | Select-Object -First 10)) { $rec += [ordered]@{ priority = 3; text = "Verify $($x.screen) on this build so $($x.ruleId) can be judged."; from = "Not Verified: $($x.detail)" } }
    foreach ($i in @($e.isolatedAreas)) { $rec += [ordered]@{ priority = 2; text = "Look at $($i.screen): its scenarios were isolated."; from = $i.reason } }
    if ($e.stoppedReason) { $rec += [ordered]@{ priority = 2; text = 'Find out why the exploration stopped, then run it again.'; from = "stopped: $($e.stoppedReason)" } }
  }
  foreach ($r in @($q.recovery.list | Where-Object { $_.outcome -in @('NotSafe', 'SessionLost', 'NotResponding') })) { $rec += [ordered]@{ priority = 1; text = "Check MAC1 by hand: $($r.cause)."; from = "recovery $($r.outcome) during $($r.context)" } }
  if ($q.coverage -and @($q.coverage.notExplored).Count) { $rec += [ordered]@{ priority = 3; text = "Explore the $(@($q.coverage.notExplored).Count) catalog scenario(s) not explored on build $($q.coverage.build)."; from = $q.coverage.text } }
  if ($q.knowledge -and @($q.knowledge.contradictions).Count) { $rec += [ordered]@{ priority = 2; text = 'Revalidate the catalog definitions the current MAC1 contradicts.'; from = (@($q.knowledge.contradictions) -join '; ') } }
  if ($q.knowledge -and @($q.knowledge.notReproduced).Count) { $rec += [ordered]@{ priority = 3; text = 'Retest the earlier findings that were not reproduced (possibly fixed).'; from = (@($q.knowledge.notReproduced) -join '; ') } }
  foreach ($c in @($q.cases.failedOrBlocked)) { $rec += [ordered]@{ priority = 1; text = "Investigate $($c.code) ($($c.outcome))."; from = $(if ($c.reason) { $c.reason } else { 'case result' }) } }
  if ($q.cases.byOutcome['Passed on UI, DB Not Verified']) { $rec += [ordered]@{ priority = 2; text = "Run the $($q.cases.byOutcome['Passed on UI, DB Not Verified']) case(s) passed on the UI again in mode A, to check the database."; from = 'Passed on UI, DB Not Verified (mode B)' } }
  if ($q.evidence.missingShots) { $rec += [ordered]@{ priority = 3; text = 'Some exploration screenshots are missing: do not use those items as evidence.'; from = $q.evidence.text } }
  if ($q.health.dataRisks) { $rec += [ordered]@{ priority = 1; text = 'Check the documents behind the data risks by hand before another run.'; from = "$($q.health.dataRisks) data risk record(s)" } }
  $q.recommendations = @($rec | Sort-Object { $_.priority })
  return $q
}
