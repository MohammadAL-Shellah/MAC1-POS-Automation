# Phase 3.5: QA Knowledge and Learning Engine.
#
# One knowledge store per PC (Machine layer, knowledge.json), written at the end of every exploration
# session from what the session SAW, and read by the reports. The decisions do not read it: the catalog,
# the QA rules and the current screen always win (historical knowledge never overrides current evidence or
# a written requirement). The older memory files stay as they are and are still used: learned-screens.json
# (screen ids), explored.json (skip what was explored on this build), findings.json (seen before).
#
# Entry kinds:
#   screen      a screen seen: its labels (no numbers, no values), tabs, filters, grid columns
#   navigation  from screen, action, to screen
#   scenario    a scenario explored on a build: decision and classes
#   finding     a finding: class, rule, source, runs and builds where it was seen, where it was NOT reproduced
#   behavior    an observation (no rule judges it). Never expected behaviour, never a business rule
#   catalog     a catalog definition that the current MAC1 contradicts (signature not matched, labels gone)
# Verification of an entry (one of):
#   'Verified (real MAC1)'       seen on the real MAC1 on the current build
#   'Verified (simulation)'      seen in an automated simulation only
#   'Inferred (requirement)'     from a written test case or requirement, not seen
#   'Historical (revalidate)'    seen on an older build, or contradicted later: check again
#   'Unknown'                    not verified (for example a screen known only by the tab clicked)
# Repetition never raises a verification level, and an observation never becomes a rule. No credential, no
# typed value, no figure value is stored: labels without digits only. Keep this file ASCII only.

$script:RRKnowledgeSession = $null
$script:RRKStatuses = @('Verified (real MAC1)', 'Verified (simulation)', 'Inferred (requirement)', 'Historical (revalidate)', 'Unknown')

function Get-RRKnowledgeFile { return (Get-RRMachineFile 'knowledge.json') }

function Read-RRKnowledge {
  $t = Read-RRText (Get-RRKnowledgeFile)
  if (-not $t) { return [ordered]@{ schemaVersion = 1; updatedAt = ''; entries = @() } }
  try {
    $o = $t | ConvertFrom-Json
    $list = @(); foreach ($e in @($o.entries)) { if ($e) { $list += $e } }
    return [ordered]@{ schemaVersion = 1; updatedAt = [string]$o.updatedAt; entries = $list }
  } catch { return [ordered]@{ schemaVersion = 1; updatedAt = ''; entries = @(); error = "knowledge.json could not be read: $($_.Exception.Message)" } }
}

function Save-RRKnowledge($Kn) {
  $f = Get-RRKnowledgeFile
  $d = Split-Path -Parent $f; if (-not (Test-Path -LiteralPath $d)) { New-Item -ItemType Directory -Force -Path $d | Out-Null }
  $Kn.updatedAt = (Get-Date).ToString('yyyy-MM-dd HH:mm:ss')
  $Kn.entries = @($Kn.entries | Sort-Object { [string]$_.lastSeen } | Select-Object -Last 3000)
  [IO.File]::WriteAllText($f, (ConvertTo-Json -InputObject $Kn -Depth 10), (New-Object Text.UTF8Encoding $false))
}

# Text that may be kept: no digits (values and figures change), no secret-looking text, at most 60 chars.
function Get-RRSafeLabels($Labels, [int]$Max = 60) {
  return @(@($Labels) | Where-Object { $_ -and ([string]$_) -notmatch '\d' -and ([string]$_) -notmatch '(?i)pass(word)?|secret|token|user ?name|e-?mail|@' -and ([string]$_).Length -le 60 } | ForEach-Object { [string]$_ } | Select-Object -Unique -First $Max)
}

function Start-RRKnowledgeSession([string]$Build) {
  $script:RRKnowledgeSession = [ordered]@{ build = $Build; startedAt = (Get-Date).ToString('yyyy-MM-dd HH:mm:ss'); before = @((Read-RRKnowledge).entries).Count }
}

# The verification of an entry as it stands today (an older build makes it historical).
function Get-RRKnowledgeStatus($Entry, [string]$Build) {
  $v = [string]$Entry.verification
  if (@($Entry.history | Where-Object { $_ -and $_.change -in @('contradicted', 'not reproduced') -and -not $_.resolved }).Count) { return 'Historical (revalidate)' }
  if ($v -in @('Verified (real MAC1)', 'Verified (simulation)') -and $Build -and $Entry.lastVerifiedBuild -and [string]$Entry.lastVerifiedBuild -ne $Build) { return 'Historical (revalidate)' }
  if ($v -in $script:RRKStatuses) { return $v }
  return 'Unknown'
}

# Merge one observation into the store. Verification: real evidence replaces simulation and unknown; a
# simulation never replaces real evidence; an observation of the same kind never raises its own level.
function Add-RRKnowledgeEntry($Kn, [string]$Key, [string]$Kind, [string]$Subject, $Facts, [string]$Verification, [string]$Source, [string[]]$Evidence, [string]$Build, [string]$RunId) {
  $now = (Get-Date).ToString('yyyy-MM-dd HH:mm')
  $old = @($Kn.entries | Where-Object { $_.key -eq $Key })[0]
  $rank = @{ 'Verified (real MAC1)' = 4; 'Verified (simulation)' = 2; 'Inferred (requirement)' = 1; 'Historical (revalidate)' = 1; 'Unknown' = 0 }
  if (-not $old) {
    $e = [ordered]@{ key = $Key; kind = $Kind; subject = $Subject; facts = $Facts; verification = $Verification; source = $Source
      evidence = @($Evidence | Where-Object { $_ } | Select-Object -First 6); builds = @($Build | Where-Object { $_ }); runs = @($RunId | Where-Object { $_ })
      firstSeen = $now; lastSeen = $now; lastVerifiedBuild = $(if ($Verification -like 'Verified*') { $Build } else { '' }); count = 1; history = @() }
    $Kn.entries = @($Kn.entries) + @([pscustomobject]$e)
    return @{ entry = $e; isNew = $true; changed = @() }
  }
  $changes = @()
  $e = [ordered]@{}; foreach ($p in $old.PSObject.Properties) { $e[$p.Name] = $p.Value }
  $e.history = @($e.history | Where-Object { $_ })
  $oldRank = [int]$rank[[string]$e.verification]; $newRank = [int]$rank[$Verification]
  if ($newRank -gt $oldRank -or ($Verification -eq 'Verified (real MAC1)' -and [string]$e.verification -eq 'Verified (real MAC1)')) {
    if ($Verification -ne [string]$e.verification) { $changes += "verification $($e.verification) -> $Verification" }
    $e.verification = $Verification
    if ($Verification -like 'Verified*') { $e.lastVerifiedBuild = $Build }
  }
  $e.facts = $Facts; $e.subject = $Subject; if ($Source) { $e.source = $Source }
  $e.evidence = @(@($Evidence | Where-Object { $_ }) + @($e.evidence) | Select-Object -Unique -First 6)
  if ($Build -and @($e.builds) -notcontains $Build) { $e.builds = @(@($e.builds) + $Build) }
  if ($RunId -and @($e.runs) -notcontains $RunId) { $e.runs = @(@($e.runs) + $RunId | Select-Object -Last 30) }
  $e.lastSeen = $now; $e.count = [int]$e.count + 1
  $Kn.entries = @(@($Kn.entries | Where-Object { $_.key -ne $Key }) + @([pscustomobject]$e))
  return @{ entry = $e; isNew = $false; changed = $changes }
}

# Marks the open history items of one change as resolved (for example a finding seen again).
function Resolve-RRKnowledgeHistory($Kn, [string]$Key, [string]$Change, [string]$Build) {
  $old = @($Kn.entries | Where-Object { $_.key -eq $Key })[0]
  if (-not $old -or -not @($old.history | Where-Object { $_ -and $_.change -eq $Change -and -not $_.resolved }).Count) { return $false }
  $e = [ordered]@{}; foreach ($p in $old.PSObject.Properties) { $e[$p.Name] = $p.Value }
  $e.history = @(foreach ($h in @($e.history | Where-Object { $_ })) { if ($h.change -eq $Change -and -not $h.resolved) { $c = [ordered]@{}; foreach ($p in $h.PSObject.Properties) { $c[$p.Name] = $p.Value }; $c.resolved = "seen again on build $Build"; [pscustomobject]$c } else { $h } })
  $Kn.entries = @(@($Kn.entries | Where-Object { $_.key -ne $Key }) + @([pscustomobject]$e))
  return $true
}

function Add-RRKnowledgeHistory($Kn, [string]$Key, $Item) {
  $old = @($Kn.entries | Where-Object { $_.key -eq $Key })[0]
  if (-not $old) { return }
  $e = [ordered]@{}; foreach ($p in $old.PSObject.Properties) { $e[$p.Name] = $p.Value }
  $e.history = @(@($e.history | Where-Object { $_ }) + @([pscustomobject]$Item) | Select-Object -Last 20)
  $Kn.entries = @(@($Kn.entries | Where-Object { $_.key -ne $Key }) + @([pscustomobject]$e))
}

# The scenarios and areas of the catalog that were not explored on this build (measured from the catalog
# and the explored memory, nothing estimated), and the areas the catalog leaves out on purpose.
function Get-RRUnexplored([string]$Build) {
  $explored = @(Get-RRExploredOnPc | ForEach-Object { [string]$_.key })
  $cat = Get-RRCatalog
  $all = @(); $done = @(); $open = @()
  foreach ($s in @($cat.screens)) {
    if (-not $s -or -not $s.actions) { continue }
    foreach ($sc in @(Get-RRExploreScenarios $s.id)) {
      $all += $sc.id
      if ($explored -contains "$Build|$($sc.id)") { $done += $sc.id } else { $open += [ordered]@{ id = $sc.id; screen = $s.id; testCases = @($sc.testCases) } }
    }
  }
  $noActions = @(@($cat.screens) | Where-Object { $_ -and $_.id -like 'Dashboard.*' -and -not @($_.actions).Count } | ForEach-Object { [ordered]@{ area = "$($_.id) content"; reason = 'no approved action in the catalog: only its figures are read by the cross-tab tour' } })
  $excl = @(@($cat.exclusions) | Where-Object { $_ } | ForEach-Object { [ordered]@{ area = [string]$_.area; reason = [string]$_.reason } })
  return [ordered]@{ build = $Build; catalogScenarios = $all.Count; exploredOnBuild = $done.Count; notExplored = $open; screensWithoutActions = $noActions; excluded = $excl
    note = 'Counted from the approved catalog only. Screens outside the catalog (work order, payment, returns, reports, settings) are never explored and are not part of these counts.' }
}

# The facts of one exploration session go into the store. Returns the summary of what was learned,
# reused, changed and contradicted (saved in explore.json as 'knowledge').
function Update-RRKnowledgeFromSession($X) {
  $Kn = Read-RRKnowledge
  $build = [string]$X.build
  $basis = if ($X.simulated) { 'Verified (simulation)' } else { 'Verified (real MAC1)' }
  $runId = ''; if ($X.file) { try { $runId = Split-Path -Leaf (Split-Path -Parent (Split-Path -Parent $X.file)) } catch { } }
  $sum = [ordered]@{ build = $build; basis = $basis; newEntries = @(); updated = 0; changed = @(); contradictions = @(); duplicates = @(); notReproduced = @(); reused = [ordered]@{} }
  # Screens seen (recognised by the catalog with High confidence; otherwise Unknown).
  $seen = @()
  foreach ($scr in @($X.screens)) { if ($scr -and $scr.reached -and $scr.state) { $seen += [ordered]@{ id = $scr.id; state = $scr.state } } }
  foreach ($t in @($X.tours)) { if (-not $t) { continue }; foreach ($k in @($t.tabs.Keys)) { $v = $t.tabs[$k]; if ($v.reached) { $seen += [ordered]@{ id = ([string]$v.screenId -replace ' \(by its tab\)$', ''); tab = $k; verifiedScreen = [bool]$v.verified; byTab = ([string]$v.screenId -like '*(by its tab)'); labels = @($v.labels) } } } }
  foreach ($s in $seen) {
    $id = [string]$s.id; if (-not $id) { continue }
    $cs = Get-RRCatalogScreen $id
    $labels = Get-RRSafeLabels $(if ($s.labels) { $s.labels } else { @() })
    $facts = [ordered]@{ labels = $labels; tabs = @($s.state.tabs); chips = @(@($s.state.chips) | ForEach-Object { ([string]$_) -replace '\s*\(\d+\)$', '' }); catalogVerified = [bool]($cs -and $cs.verified) }
    $ver = if ($s.byTab -or -not $cs) { 'Unknown' } elseif ($s.Contains('verifiedScreen') -and -not $s.verifiedScreen) { 'Unknown' } else { $basis }
    $key = "screen|$id"
    $prev = @($Kn.entries | Where-Object { $_.key -eq $key })[0]
    if ($prev -and @($prev.facts.labels).Count -and $labels.Count) {
      $gone = @(@($prev.facts.labels) | Where-Object { $labels -notcontains $_ })
      $newL = @($labels | Where-Object { @($prev.facts.labels) -notcontains $_ })
      if (($gone.Count -or $newL.Count) -and [string]$prev.lastVerifiedBuild -and [string]$prev.lastVerifiedBuild -ne $build) {
        $ch = [ordered]@{ at = (Get-Date).ToString('yyyy-MM-dd HH:mm'); build = $build; change = 'labels changed'; removed = @($gone | Select-Object -First 15); added = @($newL | Select-Object -First 15); oldBuild = [string]$prev.lastVerifiedBuild }
        Add-RRKnowledgeHistory $Kn $key $ch; $sum.changed += "screen $id`: labels changed since build $($prev.lastVerifiedBuild)"
      }
    }
    $r = Add-RRKnowledgeEntry $Kn $key 'screen' $id $facts $ver "exploration $($X.startedAt)" @() $build $runId
    if ($r.isNew) { $sum.newEntries += $key } else { $sum.updated++ }
    # A catalog screen named only by the tab that was clicked: its signature did not match this build.
    if ($s.byTab -and $cs) {
      $ck = "catalog|$id"
      $c = [ordered]@{ at = (Get-Date).ToString('yyyy-MM-dd HH:mm'); build = $build; change = 'contradicted'; detail = "the catalog signature of $id did not match; the screen was named by its tab"; resolved = $false }
      $null = Add-RRKnowledgeEntry $Kn $ck 'catalog' $id ([ordered]@{ signature = $cs.signature; catalogVerified = [bool]$cs.verified }) 'Historical (revalidate)' 'screen-catalog.json' @() $build $runId
      Add-RRKnowledgeHistory $Kn $ck $c; $sum.contradictions += $c.detail
    }
  }
  # Navigation paths: the tours (Overview tab bar to each tab) and the entered screens.
  foreach ($t in @($X.tours)) { if (-not $t) { continue }; foreach ($k in @($t.tabs.Keys)) { $v = $t.tabs[$k]; if ($v.reached) { $to = ([string]$v.screenId -replace ' \(by its tab\)$', ''); $null = Add-RRKnowledgeEntry $Kn "nav|Dashboard|tab $k|$to" 'navigation' "tab $k -> $to" ([ordered]@{ from = 'Dashboard (any tab)'; action = "tab-$($k -replace ' ', '' )".ToLower(); to = $to }) $(if ($v.verified) { $basis } else { 'Unknown' }) 'cross-tab tour' @($v.evidence) $build $runId } } }
  # Scenarios explored on this build.
  foreach ($sc in @($X.scenarios)) {
    if (-not $sc -or $sc.decision -ne 'continue') { continue }
    $cls = @($sc.findings | Where-Object { $_ } | ForEach-Object { $_.class } | Select-Object -Unique)
    $r = Add-RRKnowledgeEntry $Kn "scenario|$build|$($sc.id)" 'scenario' $sc.id ([ordered]@{ screen = $sc.screen; action = $sc.action; input = $sc.input; checks = @($sc.checks).Count; checksOk = @($sc.checks | Where-Object { $_.ok }).Count; classes = $(if ($cls.Count) { $cls } else { @('Verified') }); testCases = @($sc.testCases); beyond = [bool]$sc.beyond }) $basis "exploration $($X.startedAt)" @($sc.evidenceBefore, $sc.evidenceAfter) $build $runId
    if ($r.isNew) { $sum.newEntries += "scenario|$build|$($sc.id)" } else { $sum.updated++ }
  }
  # Findings: duplicates across runs; observations stored as behaviour, never as a rule.
  foreach ($f in @($X.findings)) {
    if (-not $f) { continue }
    $isObs = ($f.class -eq 'Exploratory Observation')
    $key = if ($isObs) { "behavior|$($f.fingerprint)" } else { "finding|$($f.fingerprint)" }
    $prev = @($Kn.entries | Where-Object { $_.key -eq $key })[0]
    if ($prev -and @($prev.runs | Where-Object { $_ -and $_ -ne $runId }).Count) { $sum.duplicates += [ordered]@{ fingerprint = $f.fingerprint; ruleId = $f.ruleId; class = $f.class; otherRuns = @($prev.runs | Where-Object { $_ -ne $runId }); firstSeen = $prev.firstSeen } }
    $facts = [ordered]@{ class = $f.class; ruleId = $f.ruleId; screen = $f.screen; detail = $f.detail; scenario = $f.scenario; known = $f.known; reproduced = [bool]$f.reproduced
      ruleStatus = $(if ($isObs) { 'observation only: not a rule and not expected behaviour' } else { "judged by rule $($f.ruleId) ($($f.source))" }) }
    $r = Add-RRKnowledgeEntry $Kn $key $(if ($isObs) { 'behavior' } else { 'finding' }) "$($f.ruleId) on $($f.screen)" $facts $basis ([string]$f.source) @() $build $runId
    if (Resolve-RRKnowledgeHistory $Kn $key 'not reproduced' $build) { $sum.changed += "finding $($f.ruleId) on $($f.screen) seen again after it was not reproduced" }
    if ($r.isNew) { $sum.newEntries += $key } else { $sum.updated++ }
  }
  # Earlier findings whose scenario ran again on this build without the same rule failing: not reproduced.
  $ranOk = @{}
  foreach ($sc in @($X.scenarios)) { if ($sc -and $sc.decision -eq 'continue') { $ranOk[[string]$sc.id] = @($sc.checks | Where-Object { -not $_.ok } | ForEach-Object { [string]$_.ruleId }) } }
  foreach ($e in @($Kn.entries | Where-Object { $_.kind -eq 'finding' })) {
    $scid = [string]$e.facts.scenario
    if (-not $scid -or -not $ranOk.ContainsKey($scid)) { continue }
    if (@($ranOk[$scid]) -contains [string]$e.facts.ruleId) { continue }
    if (@($e.history | Where-Object { $_ -and $_.change -eq 'not reproduced' -and $_.build -eq $build }).Count) { continue }
    Add-RRKnowledgeHistory $Kn $e.key ([ordered]@{ at = (Get-Date).ToString('yyyy-MM-dd HH:mm'); build = $build; change = 'not reproduced'; detail = "scenario $scid ran on build $build and rule $($e.facts.ruleId) passed (possibly fixed; a person decides)" })
    $sum.notReproduced += "$($e.facts.ruleId) on $scid"
  }
  # What was reused from earlier knowledge in this session.
  $sum.reused = [ordered]@{
    skippedAsExplored = @($X.scenarios | Where-Object { $_ -and $_.reason -eq 'already explored on this build on this PC' }).Count
    knownFindings = @($X.findings | Where-Object { $_ -and $_.known }).Count
    seenBeforeOnPc = @($X.findings | Where-Object { $_ -and $_.earlier }).Count
    learnedScreensUsed = @(@($X.screens) + @($X.tours | ForEach-Object { if ($_) { $_.tabs.Values } }) | Where-Object { $_ -and ([string]$_.screenId -like '*(by its tab)' -or ($_.state -and [string]$_.state.confidence -eq 'Medium')) }).Count }
  $sum.unexplored = Get-RRUnexplored $build
  Save-RRKnowledge $Kn
  $sum.totalEntries = @($Kn.entries).Count
  return $sum
}

# The knowledge as it stands, for the reports: counts per kind and verification (status of today), the
# entries that need revalidation, and the rules and screens of the catalog with their basis.
function Get-RRKnowledgeView([string]$Build) {
  $Kn = Read-RRKnowledge
  $rows = @(); foreach ($e in @($Kn.entries)) { $rows += [pscustomobject]@{ key = $e.key; kind = $e.kind; subject = $e.subject; status = (Get-RRKnowledgeStatus $e $Build); source = $e.source; builds = (@($e.builds) -join ', '); count = $e.count; lastSeen = $e.lastSeen } }
  $byKind = [ordered]@{}
  foreach ($k in @('screen', 'navigation', 'scenario', 'finding', 'behavior', 'catalog')) {
    $byKind[$k] = [ordered]@{}; foreach ($s in $script:RRKStatuses) { $byKind[$k][$s] = @($rows | Where-Object { $_.kind -eq $k -and $_.status -eq $s }).Count }
  }
  $rules = @()
  foreach ($r in @((Get-RRQaRules).rules) + @((Get-RRQaRules).crossTab.rules)) { if ($r) { $rules += [ordered]@{ id = $r.id; strength = $r.strength; status = $(if ($r.strength -eq 'requirement') { 'Inferred (requirement)' } elseif ($r.strength -eq 'observation') { 'Unknown' } else { 'Unknown' }); source = $r.source; note = [string]$r.note } } }
  return [ordered]@{ build = $Build; updatedAt = $Kn.updatedAt; total = $rows.Count; byKind = $byKind
    revalidate = @($rows | Where-Object { $_.status -eq 'Historical (revalidate)' } | Select-Object -First 40)
    rules = $rules; error = [string]$Kn['error'] }
}
