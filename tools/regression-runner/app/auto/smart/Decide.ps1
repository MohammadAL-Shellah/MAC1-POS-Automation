# Phase 3.3: Intelligent QA Decision Engine.
# Before an exploratory action: continue, wait, recover, skip or stop, from the application state and the
# safety rules. After it: the QA rules of app\data\qa-rules.json (each with its written source) compare the
# new state with what is written; nothing is invented. Classes:
#   Confirmed Defect        a 'requirement' rule violated, High confidence, seen again on a second read, on a
#                           verified screen. A bug DRAFT only: never saved on Azure DevOps.
#   Unexpected Behavior     a 'heuristic' rule violated, or a requirement violation without full confidence
#   Potential Risk          something that could hide or cause a wrong result (a stop, an unclear state)
#   Exploratory Observation what was seen, with no rule to judge it
#   Not Verified            the check could not be made (unverified screen, missing data)
# Known findings (qa-rules.json) and findings of earlier runs on this PC are not reported again.
# The safety decision never comes from an advisor or a model. Keep this file ASCII only.

# ---------------------------------------------------------------- before the action
function Find-RRTarget($Target, $Ui) {
  $all = @($Ui)
  $c = @($all | Where-Object {
      (-not $Target.type -or $_.Type -eq $Target.type) -and
      (-not $Target.name -or ($_.Name -and $_.Name.Trim() -eq $Target.name)) -and
      (-not $Target.match -or ($_.Name -and $_.Name.Trim() -match $Target.match)) -and
      (-not $Target.prefix -or ($_.Name -and $_.Name.TrimStart().StartsWith($Target.prefix))) -and
      (-not $Target.id -or $_.Id -eq $Target.id) -and
      (-not $Target.maxCY -or $_.CY -lt [int]$Target.maxCY) -and
      (-not $Target.region -or ($_.CX -ge $Target.region[0] -and $_.CY -ge $Target.region[1] -and $_.CX -le $Target.region[2] -and $_.CY -le $Target.region[3])) })
  return @($c | Sort-Object CY)[0]
}

function New-RRDecision([string]$Decision, [string]$Reason, [string]$Confidence, [string]$Rule) {
  return [ordered]@{ decision = $Decision; reason = $Reason; confidence = $Confidence; rule = $Rule }
}

# $Action: a catalog action of the CURRENT screen. Returns the decision and, on continue, the target element.
function Get-RRPreDecision($Action, $State, $Ui) {
  switch ($State.state) {
    'Closed' { return (New-RRDecision 'stop' 'MAC1 is not running' 'High' 'state') }
    'NotResponding' { return (New-RRDecision 'wait' 'MAC1 does not respond' 'Medium' 'state') }
    'Loading' { return (New-RRDecision 'wait' 'MAC1 shows a loading state' 'Medium' 'state') }
    'Blocked' {
      $d = @($State.dialogs | Where-Object { $_.kind -eq 'dialog' })[0]
      $rule = if ($d) { Get-RRMessageRule $d } else { $null }
      if ($rule -or ($d -and $d.class -in @('success', 'info'))) { return (New-RRDecision 'recover' "a $($d.class) message is in front: '$($d.text)'" 'High' 'dialog') }
      return (New-RRDecision 'stop' "a message of class $(if ($d) { $d.class } else { '?' }) is in front and no rule says how to answer it: '$(if ($d) { $d.text })'" 'High' 'dialog')
    }
    'Unexpected' { return (New-RRDecision 'recover' "the screen is not known ($($State.screen.evidence))" 'Medium' 'state') }
  }
  if (-not $Action) { return (New-RRDecision 'skip' 'no action given' 'High' 'catalog') }
  $cs = Get-RRCatalogScreen $State.screen.id
  $inScreen = ($cs -and @($cs.actions | Where-Object { $_.id -eq $Action.id }).Count)
  # The five dashboard tabs are approved on every screen that shows the dashboard tabs (cross-tab tour).
  $inGlobal = (@((Get-RRCatalog).globalActions | Where-Object { $_.id -eq $Action.id }).Count -and (Test-RRDashboardTabs $Ui))
  if (-not $inScreen -and -not $inGlobal) { return (New-RRDecision 'skip' "the action '$($Action.id)' is not in the approved catalog for $($State.screen.id)" 'High' 'catalog') }
  if ($Action.kind -notin @('navigation', 'filter', 'input', 'read')) { return (New-RRDecision 'skip' "the action kind '$($Action.kind)' is not allowed for exploration" 'High' 'safety') }
  $el = Find-RRTarget $Action.target $Ui
  if (-not $el) { return (New-RRDecision 'skip' "the target of '$($Action.label)' is not on the screen" 'High' 'screen') }
  $name = ([string]$el.Name).Trim()
  if ($el.Type -eq 'Button' -and $name -and (Get-RRButtonGroup $name) -eq 'business') { return (New-RRDecision 'skip' "the target '$name' is a business button" 'High' 'safety') }
  if ($name -and (Test-RRForbiddenName $name)) { return (New-RRDecision 'skip' "the target '$name' matches the forbidden names" 'High' 'safety') }
  $d = New-RRDecision 'continue' "catalog action '$($Action.id)' on $($State.screen.id)$(if (-not $State.screen.verified) { ' (screen not verified on this build)' })" $(if ($State.screen.verified) { 'High' } else { 'Medium' }) 'catalog'
  $d['target'] = $el
  return $d
}

# ---------------------------------------------------------------- after the action
function Get-RRRule([string]$Id) {
  $r = @((Get-RRQaRules).rules | Where-Object { $_.id -eq $Id })[0]
  if (-not $r -and (Get-RRQaRules).crossTab) { $r = @((Get-RRQaRules).crossTab.rules | Where-Object { $_.id -eq $Id })[0] }
  return $r
}

# ---------------------------------------------------------------- cross-tab figures and rules
function ConvertTo-RRNumber([string]$Text) {
  $t = ($Text -replace ',', '').Trim()
  $d = 0
  if ([decimal]::TryParse($t, [Globalization.NumberStyles]::Number, [Globalization.CultureInfo]::InvariantCulture, [ref]$d)) { return $d }
  return $null
}
# One figure of a tab, from a UI list (no new read). Kinds: row, card, textCount, chip (qa-rules.json crossTab).
function Get-RRFigure($Ui, $Spec) {
  $all = @($Ui)
  $num = '^[\d,]+$|^\.\d+$|^-[\d,]+$'
  $findLabel = { if ($Spec.label) { @($all | Where-Object { $_.Type -eq 'Text' -and $_.Name -and $_.Name.Trim() -ieq $Spec.label })[0] } else { @($all | Where-Object { $_.Type -eq 'Text' -and $_.Name -and $_.Name.Trim() -match $Spec.match })[0] } }
  switch ($Spec.kind) {
    'chip' { $c = @(Get-RRChips $all | Where-Object { $_.label -eq $Spec.label })[0]; if ($c) { return [decimal]$c.count }; return $null }
    'textCount' { $t = @($all | Where-Object { $_.Type -eq 'Text' -and $_.Name -and $_.Name.Trim() -match $Spec.match })[0]; if ($t) { return (ConvertTo-RRNumber ([regex]::Match($t.Name.Trim(), $Spec.match).Groups[1].Value)) }; return $null }
    'row' {
      $l = & $findLabel; if (-not $l) { return $null }
      $parts = @($all | Where-Object { $_.Type -eq 'Text' -and $_.Name -and [Math]::Abs($_.CY - $l.CY) -le 12 -and $_.CX -gt $l.CX -and $_.Name.Trim() -match $num } | Sort-Object X)
      if (-not $parts.Count) { return $null }
      return (ConvertTo-RRNumber (($parts | ForEach-Object { $_.Name.Trim() }) -join ''))
    }
    'card' {
      $l = & $findLabel; if (-not $l) { return $null }
      # The number under the label: the first row of numeric parts within 70 px below, inside the card width.
      $cand = @($all | Where-Object { $_.Type -eq 'Text' -and $_.Name -and $_.CY -gt $l.CY -and $_.CY -lt $l.CY + 70 -and $_.CX -ge ($l.X - 40) -and $_.CX -le ($l.X + $l.W + 40) -and $_.Name.Trim() -match $num } | Sort-Object CY, X)
      if (-not $cand.Count) { return $null }
      $row = @($cand | Where-Object { [Math]::Abs($_.CY - $cand[0].CY) -le 14 } | Sort-Object X)
      return (ConvertTo-RRNumber (($row | ForEach-Object { $_.Name.Trim() }) -join ''))
    }
  }
  return $null
}

# The cross-tab checks of one tour snapshot: @{ tabs = @{ <tab> = @{ reached; verified; figures } } }.
function Get-RRCrossChecks($Snap) {
  $out = @()
  $ct = (Get-RRQaRules).crossTab
  $spec = @{}; foreach ($f in @($ct.figures)) { $spec[$f.id] = $f }
  foreach ($r in @($ct.rules | Where-Object { $_.pairs })) {
    foreach ($pair in @($r.pairs)) {
      $a = $spec[$pair[0]]; $b = $spec[$pair[1]]
      $ta = $Snap.tabs[$a.tab]; $tb = $Snap.tabs[$b.tab]
      $va = if ($ta) { $ta.figures[$a.id] } else { $null }; $vb = if ($tb) { $tb.figures[$b.id] } else { $null }
      $sure = ($a.verified -and $b.verified -and $ta -and $tb -and $ta.verified -and $tb.verified)
      if ($null -eq $va -or $null -eq $vb) {
        $c = New-RRCheck $r.id $false "$($a.id) and $($b.id)" "$(if ($null -eq $va) { "$($a.id) not read" } else { "$($a.id)=$va" }); $(if ($null -eq $vb) { "$($b.id) not read" } else { "$($b.id)=$vb" })" "not compared: a figure could not be read (labels of $(@(@($a, $b) | Where-Object { -not $_.verified } | ForEach-Object { $_.tab }) -join ', ') not verified on this build)" 'Low'
        $c['notVerified'] = $true; $out += $c; continue
      }
      $c = New-RRCheck $r.id ([Math]::Abs($va - $vb) -le 0.01) "$($b.id) = $vb ($($b.tab))" "$($a.id) = $va ($($a.tab))" "$($a.tab) $($a.id) against $($b.tab) $($b.id)" $(if ($sure) { 'High' } else { 'Medium' })
      $c['verifiedScreens'] = $sure
      $out += $c
    }
  }
  return $out
}


function New-RRCheck([string]$RuleId, [bool]$Ok, [string]$Expected, [string]$Actual, [string]$Detail, [string]$Confidence) {
  $r = Get-RRRule $RuleId
  return [ordered]@{ ruleId = $RuleId; strength = $(if ($r) { $r.strength } else { 'heuristic' }); source = $(if ($r) { $r.source } else { '' }); ok = $Ok; expected = $Expected; actual = $Actual; detail = $Detail; confidence = $Confidence }
}

function Get-RRCardValue($Ui, [string]$Label) {
  $lab = @(@($Ui) | Where-Object { $_.Type -eq 'Text' -and $_.Name -and $_.Name.Trim() -eq $Label })[0]
  if (-not $lab) { return $null }
  $v = @(@($Ui) | Where-Object { $_.Type -eq 'Text' -and $_.Name -match '^\s*\d[\d,]*\s*$' -and [Math]::Abs($_.CX - $lab.CX) -le 160 -and $_.CY -gt $lab.CY -and $_.CY -lt $lab.CY + 70 } | Sort-Object CY)[0]
  if ($v) { return [int](($v.Name.Trim()) -replace ',', '') }
  return $null
}

# The checks of one state after one action. $Input is the typed text for input actions.
function Get-RRChecks($Action, [string]$Typed, $After, $Ui, $Before) {
  $out = @()
  $cs = Get-RRCatalogScreen $After.screen.id
  $conf = if ($After.screen.verified) { 'High' } else { 'Medium' }
  # The expected screen of the action.
  if ($Action.expect.screen) { $cmp = Compare-RRScreen $Action.expect.screen $After; $out += New-RRCheck 'UI-EXPECTED-SCREEN' $cmp.ok $Action.expect.screen $After.screen.id $cmp.reason 'High' }
  if ($Action.expect.screenNot) { $out += New-RRCheck 'UI-EXPECTED-SCREEN' ($After.screen.id -ne $Action.expect.screenNot -and $After.screen.overlay -ne $Action.expect.screenNot) "not $($Action.expect.screenNot)" $After.screen.id 'the screen should change' 'High' }
  # A message after a safe action.
  $bad = @($After.dialogs | Where-Object { $_.kind -eq 'dialog' -and $_.class -in @('error', 'validation', 'unknown', 'warning') })
  if ($bad.Count) { $out += New-RRCheck 'UI-ERROR-AFTER-SAFE-ACTION' $false 'no error message' $bad[0].text "class $($bad[0].class)" $bad[0].confidence }
  if (-not $cs) { return $out }
  $grid = $After.elements.grid
  if ($cs.grid -and $grid) {
    $rid = if ($After.screen.id -eq 'Dashboard.Sales') { 'SALES-COLUMNS' } else { 'INV-COLUMNS' }
    $out += New-RRCheck $rid (-not @($grid.missing).Count) ((@($cs.grid.columns)) -join ', ') ((@($grid.columns)) -join ', ') $(if (@($grid.missing).Count) { "missing column(s): $(@($grid.missing) -join ', ')" } else { 'all columns shown' }) $conf
  }
  $chips = @($After.elements.chips)
  if ($After.screen.id -eq 'Dashboard.Inventory') {
    $all = @($chips | Where-Object { $_.label -eq 'All' })[0]
    $parts = @($chips | Where-Object { $_.label -in @('In Stock', 'Low Stock', 'Out of Stock', 'Negative') })
    if ($all -and $parts.Count -eq 4) { $sum = ($parts | Measure-Object -Property count -Sum).Sum; $out += New-RRCheck 'INV-CHIP-SUM' ($all.count -eq $sum) "$sum (sum of the filters)" "$($all.count)" "All ($($all.count)) against $((@($parts | ForEach-Object { "$($_.label) $($_.count)" })) -join ' + ')" 'High' }
    foreach ($c in @($After.elements.cards)) {
      $ch = @($chips | Where-Object { $_.label -eq $c.chip })[0]
      if ($ch) { $out += New-RRCheck 'INV-CARD-CHIP' ($ch.count -eq $c.count) "$($ch.count) (filter $($c.chip))" "$($c.count) (card $($c.label))" "card $($c.label) against filter $($c.chip)" 'High' }
    }
    if ($Action.expect.rowsStatus -and $grid) {
      $want = [string]$Action.expect.rowsStatus
      $label = $want; $verified = $false
      if ($cs.grid.statusLabels -and $cs.grid.statusLabels.PSObject.Properties[$want]) { $label = [string]$cs.grid.statusLabels.$want }
      if (@($cs.grid.statusLabelsVerified) -contains $want) { $verified = $true }
      $rows = @($grid.rows)
      $chip = @($chips | Where-Object { $_.label -eq $want })[0]
      if (-not $rows.Count) {
        $out += New-RRCheck 'INV-CHIP-ROWS' ($chip -and $chip.count -eq 0) "rows with status $label$(if ($chip) { " ($($chip.count) by the filter)" })" '0 rows on the screen' $(if ($chip -and $chip.count -gt 0) { 'the filter shows a count but no row is visible' } else { 'no row expected' }) 'Medium'
      } else {
        $other = @($rows | Where-Object { [string]$_['Status'] -ne $label })
        $out += New-RRCheck 'INV-CHIP-ROWS' (-not $other.Count) "every visible row has status '$label'" $(if ($other.Count) { "$($other.Count) of $($rows.Count) rows with: $((@($other | ForEach-Object { $_['Status'] } | Select-Object -Unique)) -join ', ')" } else { "$($rows.Count) rows, all '$label'" }) $(if ($verified) { 'status label verified' } else { "the status label of '$want' rows is not verified on this build" }) $(if ($verified) { 'High' } else { 'Medium' })
      }
    }
    if ($Action.kind -eq 'input' -and $grid -and $null -ne $Typed) {
      $q = $Typed.Trim()
      $rows = @($grid.rows)
      $contains = { param($row, $text) foreach ($k in @($row.Keys)) { if ([string]$row[$k] -and ([string]$row[$k]).IndexOf($text, [StringComparison]::OrdinalIgnoreCase) -ge 0) { return $true } }; return $false }
      $unrelated = @($rows | Where-Object { -not (& $contains $_ $q) })
      if ($Typed -like 'QA_NO_MATCH*') {
        $out += New-RRCheck 'INV-SEARCH-NOMATCH' (-not $unrelated.Count) 'no unrelated item' "$($rows.Count) row(s), $($unrelated.Count) without '$q'" "search '$q'" 'High'
      } elseif ($script:RRExploreFacts -and $q -and $q -eq [string]$script:RRExploreFacts.firstItemNumber) {
        $out += New-RRCheck 'INV-SEARCH-MATCH' ($rows.Count -gt 0 -and -not $unrelated.Count) "rows that contain '$q'" "$($rows.Count) row(s), $($unrelated.Count) without it" "search by Item Number '$q'$(if ($Typed -ne $q) { ' with spaces around it' })" 'High'
      } elseif ($script:RRExploreFacts -and $q -and $q -eq [string]$script:RRExploreFacts.firstItemWord) {
        $out += New-RRCheck 'INV-SEARCH-MATCH' ($rows.Count -gt 0 -and -not $unrelated.Count) "rows that contain '$q'" "$($rows.Count) row(s), $($unrelated.Count) without it" "search by a word of the Item Name '$q'" 'High'
      }
    }
  }
  if ($After.screen.id -eq 'Dashboard.Sales') {
    $a = @($chips | Where-Object { $_.label -eq 'All' })[0]; $rf = @($chips | Where-Object { $_.label -eq 'Refunds' })[0]; $iv = @($chips | Where-Object { $_.label -eq 'Invoices' })[0]
    if ($a -and $rf -and $iv) { $out += New-RRCheck 'SALES-ALL-SUM' ($a.count -eq ($rf.count + $iv.count)) "$($rf.count + $iv.count) (Refunds + Invoices)" "$($a.count)" "All ($($a.count)), Refunds ($($rf.count)), Invoices ($($iv.count))" $conf }
    $no = Get-RRCardValue $Ui 'Invoices No'
    if ($null -ne $no -and $iv) { $out += New-RRCheck 'SALES-INVNO' ($no -eq $iv.count) "$($iv.count) (Invoices tab)" "$no (Invoices No card)" 'Invoices No card against the Invoices tab' $conf }
  }
  return $out
}

# A finding from a failed check: its class, whether it is a known or earlier finding, and the decision.
function Get-RRFinding($Check, $After, [bool]$Reproduced) {
  $known = $null
  foreach ($k in @((Get-RRQaRules).knownFindings)) {
    if ((-not $k.ruleId -or $k.ruleId -eq $Check.ruleId) -and $k.detailMatch -and ("$($Check.detail) $($Check.actual) $($Check.expected)").IndexOf($k.detailMatch, [StringComparison]::OrdinalIgnoreCase) -ge 0) { $known = $k; break }
  }
  $class = 'Unexpected Behavior'
  if ($Check.notVerified) { $class = 'Not Verified' }
  elseif ($Check.strength -eq 'observation') { $class = 'Exploratory Observation' }
  elseif ($Check.strength -eq 'requirement') {
    if (-not $After.screen.verified) { $class = 'Not Verified' }
    elseif ($Check.confidence -eq 'High' -and $Reproduced) { $class = 'Confirmed Defect' }
    else { $class = 'Unexpected Behavior' }
  }
  $fp = "$($Check.ruleId)|$($After.screen.id)|$(([string]$Check.detail) -replace '\d+', '#')"
  $earlier = Get-RRKnownFindingOnPc $fp
  return [ordered]@{ ruleId = $Check.ruleId; class = $class; screen = $After.screen.id; expected = $Check.expected; actual = $Check.actual; detail = $Check.detail; source = $Check.source; confidence = $Check.confidence; reproduced = $Reproduced
    known = $(if ($known) { "$($known.id): $($known.title) ($($known.source))" } else { '' }); earlier = $(if ($earlier) { "seen before on this PC $($earlier.firstSeen) ($($earlier.count) time(s))" } else { '' }); fingerprint = $fp
    report = (-not $known -and -not $earlier) }
}

# Findings memory of this PC (Machine layer, findings.json): fingerprint, first seen, count.
function Get-RRKnownFindingOnPc([string]$Fp) {
  $t = Read-RRText (Get-RRMachineFile 'findings.json')
  if (-not $t) { return $null }
  try { $o = $t | ConvertFrom-Json; return @(@($o) | Where-Object { $_.fingerprint -eq $Fp })[0] } catch { return $null }
}
function Save-RRFindingOnPc($Finding) {
  try {
    $f = Get-RRMachineFile 'findings.json'
    $list = @(); $t = Read-RRText $f; if ($t) { $o = $t | ConvertFrom-Json; $list = @($o) }
    $old = @($list | Where-Object { $_.fingerprint -eq $Finding.fingerprint })[0]
    $list = @($list | Where-Object { $_.fingerprint -ne $Finding.fingerprint })
    $list += [ordered]@{ fingerprint = $Finding.fingerprint; ruleId = $Finding.ruleId; class = $Finding.class; detail = $Finding.detail; firstSeen = $(if ($old) { $old.firstSeen } else { (Get-Date).ToString('yyyy-MM-dd HH:mm') }); lastSeen = (Get-Date).ToString('yyyy-MM-dd HH:mm'); count = $(if ($old) { [int]$old.count + 1 } else { 1 }) }
    $d = Split-Path -Parent $f; if (-not (Test-Path -LiteralPath $d)) { New-Item -ItemType Directory -Force -Path $d | Out-Null }
    [IO.File]::WriteAllText($f, (ConvertTo-Json -InputObject @($list | Select-Object -Last 500) -Depth 4), (New-Object Text.UTF8Encoding $false))
  } catch { }
}

# The decision after the action, from the new state and the failed checks.
function Get-RRPostDecision($After, $Findings) {
  if ($After.state -in @('Closed')) { return (New-RRDecision 'stop' 'MAC1 closed after the action' 'High' 'state') }
  if ($After.state -eq 'Blocked') {
    $d = @($After.dialogs | Where-Object { $_.kind -eq 'dialog' })[0]
    if ($d -and ((Get-RRMessageRule $d) -or $d.class -in @('success', 'info'))) { return (New-RRDecision 'recover' "close the $($d.class) message with its rule or the safe handler" 'High' 'dialog') }
    return (New-RRDecision 'stop' "a $(if ($d) { $d.class } else { '' }) message came after a safe action and no rule says how to answer it" 'High' 'dialog')
  }
  if ($After.state -eq 'Unexpected') { return (New-RRDecision 'recover' 'MAC1 shows an unknown screen after the action: back to the dashboard, this branch of exploration stops' 'Medium' 'state') }
  if (@($Findings | Where-Object { $_.ruleId -eq 'UI-EXPECTED-SCREEN' }).Count) { return (New-RRDecision 'recover' 'MAC1 is not on the expected screen: back to the dashboard' 'High' 'screen') }
  return (New-RRDecision 'continue' $(if (@($Findings).Count) { "$(@($Findings).Count) finding(s) recorded; the next independent action can run" } else { 'all checks of this action passed' }) 'High' 'checks')
}
