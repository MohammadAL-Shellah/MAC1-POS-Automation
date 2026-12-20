# Phase 2, step 2.1: situation analyser and Execution Intelligence Log (OBSERVE ONLY).
# Reads the MAC1 screen (the UI Automation list the caller already has), finds dialogs by their structure,
# classifies them with app\data\dialog-rules.json and writes one JSON line per event to <run>\auto\intel.jsonl.
# This file never clicks, types or changes a result (step 2.2 actions live in Dialogs.ps1). Screenshots are
# taken without bringing MAC1 to the front. Keep this file ASCII only.
#
# Future reasoning component: Register-RRAdvisor accepts a script block that gets the situation and may
# return a suggestion. A suggestion is recorded as advisory only; safety rules, not the advisor, decide.
# No advisor is registered in this version.

$script:RRIntel = @{ file = $null; shotDir = $null; shots = 0; maxShots = 80; seq = 0; recent = @{}; counts = @{}; advisor = $null; rules = $null }

function Initialize-RRIntel([string]$AutoDir) {
  $script:RRIntel.file = Join-Path $AutoDir 'intel.jsonl'
  $script:RRIntel.shotDir = Join-Path $AutoDir 'intel'
}

function Get-RRDialogRules {
  if (-not $script:RRIntel.rules) { $script:RRIntel.rules = (Read-RRText (Join-Path $script:DataDir 'dialog-rules.json')) | ConvertFrom-Json }
  return $script:RRIntel.rules
}

function Register-RRAdvisor([scriptblock]$Advisor) { $script:RRIntel.advisor = $Advisor }

# Group of a button name: safe, neutral, business or unknown.
function Get-RRButtonGroup([string]$Name) {
  $n = ([string]$Name).Trim()
  if (-not $n) { return 'safe' }   # the unnamed X of a dialog
  $b = (Get-RRDialogRules).buttons
  foreach ($g in @('safe', 'neutral', 'business')) { if (@($b.$g) -contains $n) { return $g } }
  return 'unknown'
}

# Class of a dialog text: @{ id; confidence; rule }.
function Get-RRMessageClass([string]$Text) {
  $t = ([string]$Text -replace '\s+', ' ').Trim()
  if (-not $t) { return @{ id = 'unknown'; confidence = 'Low'; rule = 'no text' } }
  $rules = Get-RRDialogRules
  foreach ($c in @($rules.classes)) {
    foreach ($e in @($c.exact)) { if ($e -and ($t -ieq $e -or $t.StartsWith($e, [StringComparison]::OrdinalIgnoreCase))) { return @{ id = $c.id; confidence = 'High'; rule = "exact '$e'" } } }
  }
  foreach ($c in @($rules.classes)) {
    if ($c.pattern -and $t -match $c.pattern) { return @{ id = $c.id; confidence = 'Medium'; rule = "pattern $($c.id): '$($Matches[0])'" } }
  }
  return @{ id = 'unknown'; confidence = 'Low'; rule = 'no rule matched' }
}

# Dialogs found by structure on a UI list (no new screen read). A dialog is a text in the centre of the
# window, among the last elements of the list (MAC1 draws its popups last), with a button below it or a
# small unnamed X above it; or a known side panel title. Returns a list of
# @{ kind; texts; text; buttons (@{ name; group; CX; CY }); class; confidence; rule; anchor }.
function Get-RRDialogs($Ui) {
  $all = @($Ui)
  $out = @()
  if (-not $all.Count) { return $out }
  $rules = Get-RRDialogRules
  $tailFrom = [Math]::Max(0, $all.Count - 30)
  $tail = @(); for ($i = $tailFrom; $i -lt $all.Count; $i++) { $tail += $all[$i] }
  $texts = @($tail | Where-Object { $_.Type -eq 'Text' -and $_.Name -and $_.Name.Trim().Length -ge 3 -and [Math]::Abs($_.CX - 960) -le 330 -and $_.CY -gt 280 -and $_.CY -lt 820 })
  $used = @{}
  foreach ($t in $texts) {
    if ($used.ContainsKey("$($t.CX),$($t.CY)")) { continue }
    $btnsBelow = @($tail | Where-Object { $_.Type -eq 'Button' -and $_.CY -gt $t.CY -and $_.CY -lt $t.CY + 240 -and [Math]::Abs($_.CX - $t.CX) -le 340 -and $_.H -ge 30 -and $_.H -le 70 })
    $xAbove = @($tail | Where-Object { $_.Type -eq 'Button' -and -not $_.Name -and $_.W -le 70 -and $_.H -le 70 -and $_.CY -lt $t.CY -and $_.CY -gt $t.CY - 200 -and $_.CX -ge $t.CX - 40 -and $_.CX -le $t.CX + 360 })
    if (-not $btnsBelow.Count -and -not $xAbove.Count) { continue }
    # The texts of the same dialog: centre texts of the tail between the X (or 200 px above) and the buttons.
    $top = if ($xAbove.Count) { ($xAbove | Measure-Object -Property CY -Minimum).Minimum } else { $t.CY - 200 }
    $bottom = if ($btnsBelow.Count) { ($btnsBelow | Measure-Object -Property CY -Maximum).Maximum } else { $t.CY + 60 }
    $group = @($texts | Where-Object { $_.CY -ge $top -and $_.CY -le $bottom -and [Math]::Abs($_.CX - $t.CX) -le 340 } | Sort-Object CY)
    foreach ($g in $group) { $used["$($g.CX),$($g.CY)"] = $true }
    $joined = (($group | ForEach-Object { ($_.Name -replace '\s+', ' ').Trim() }) -join ' | ')
    $cls = Get-RRMessageClass $joined
    $buttons = @(@($btnsBelow) + @($xAbove) | ForEach-Object { [ordered]@{ name = ([string]$_.Name).Trim(); group = (Get-RRButtonGroup $_.Name); CX = $_.CX; CY = $_.CY } })
    # Structure and words agree: one step more confidence; structure only: Low.
    $conf = $cls.confidence
    if ($cls.id -eq 'unknown') {
      # Structure only: a real dialog has its X, or a safe or neutral button (rows of a list with Select or
      # Apply buttons, as in the Discounts panel, are not dialogs).
      if (-not $xAbove.Count -and -not @($buttons | Where-Object { $_.group -in @('safe', 'neutral') }).Count) { continue }
      $conf = $(if ($btnsBelow.Count -and $xAbove.Count) { 'Medium' } else { 'Low' })
    }
    $out += [ordered]@{ kind = 'dialog'; texts = @($group | ForEach-Object { $_.Name }); text = $joined; buttons = $buttons; class = $cls.id; confidence = $conf; rule = $cls.rule; anchor = @{ CX = $t.CX; CY = $t.CY } }
  }
  foreach ($p in @($rules.panels)) {
    $hit = @($all | Where-Object { $_.Type -eq 'Text' -and $_.Name -and $_.Name.Trim() -ieq $p.title })[0]
    if ($hit) {
      $bd = Get-RRPanelBounds $hit $p
      # Only the buttons whose whole box lies inside the panel belong to it (the WO Payment button at the right
      # edge, outside the panel, is never one of them).
      $pb = @($all | Where-Object { $_.Type -eq 'Button' -and $_.Name -and (Test-RRInside $_ $bd) } | ForEach-Object { [ordered]@{ name = $_.Name.Trim(); group = (Get-RRButtonGroup $_.Name); CX = $_.CX; CY = $_.CY } })
      $out += [ordered]@{ kind = 'panel'; texts = @($p.title); text = $p.title; buttons = @($pb); class = 'panel'; confidence = $bd.confidence; rule = "panel '$($p.title)', bounds $($bd.left)-$($bd.right) x $($bd.top)-$($bd.bottom) ($($bd.how))"; anchor = @{ CX = $hit.CX; CY = $hit.CY }; bounds = $bd }
    }
  }
  return $out
}

# Bounds of a side panel from its title bar: the title text spans almost the panel width (Discounts, seen on
# MAC1 1.2.602: title at x 20 to 938, its Apply button box at x 712 to 951, the WO Payment button at x 1604
# to 1910). The panel is the title box plus a margin of 24 px on each side, down to the bottom of the window.
# A title narrower than 300 px gives no reliable width: then the rule's width (or 920 px) is used, Low.
function Get-RRPanelBounds($Title, $Panel) {
  $top = $Title.Y - 10; $m = 24
  if ($Title.W -ge 300) { return [ordered]@{ left = [Math]::Max(0, $Title.X - $m); right = $Title.X + $Title.W + $m; top = $top; bottom = 1040; how = 'title width + 24 px'; confidence = 'High' } }
  $w = if ($Panel.width) { [int]$Panel.width } else { 920 }
  return [ordered]@{ left = [Math]::Max(0, $Title.CX - [int]($w / 2)); right = $Title.CX + [int]($w / 2); top = $top; bottom = 1040; how = 'assumed width'; confidence = 'Low' }
}
function Test-RRInside($El, $B) {
  return ($El.X -ge $B.left -and ($El.X + $El.W) -le $B.right -and $El.Y -ge $B.top -and ($El.Y + $El.H) -le $B.bottom)
}

# The screen MAC1 shows, from a UI list (no new screen read). @{ screen; detail; confidence; evidence }.
function Get-RRScreenName($Ui) {
  $all = @($Ui)
  $r = (Get-RRDialogRules).screens
  if (@($all | Where-Object { $_.Name -match $r.signIn }).Count -or (@($all | Where-Object { $_.Type -eq 'Edit' -and $_.Name -match '(?i)password' }).Count -and @($all | Where-Object { $_.Type -eq 'Button' -and $_.Name -match '(?i)^\s*(log ?in|sign ?in)\b' }).Count)) {
    return @{ screen = 'SignIn'; detail = ''; confidence = 'High'; evidence = 'sign-in title or password field with Log In' }
  }
  $menu = @($all | Where-Object { $_.Id -in @('MenuCloseButton', 'MenuSearchEntry') }).Count
  if (@($all | Where-Object { $_.Type -eq 'Edit' -and $_.Name -like "$($r.workOrder)*" }).Count) {
    $pay = @($all | Where-Object { $_.Type -eq 'Button' -and $_.Name -eq $r.payment }).Count
    return @{ screen = $(if ($pay) { 'Payment' } else { 'WorkOrder' }); detail = $(if ($menu) { 'menu open' } else { '' }); confidence = 'High'; evidence = 'item search field' + $(if ($pay) { ' and Confirm Payment' } else { '' }) }
  }
  if (@($all | Where-Object { $_.Type -eq 'Button' -and $_.Name -eq $r.payment }).Count) { return @{ screen = 'Payment'; detail = ''; confidence = 'Medium'; evidence = 'Confirm Payment button' } }
  $tabs = @($all | Where-Object { $_.Type -eq 'Text' -and $_.Name -and $_.CY -lt 360 -and @($r.dashboardTabs) -contains $_.Name.Trim() } | ForEach-Object { $_.Name.Trim() } | Select-Object -Unique)
  if ($tabs.Count -ge 4) {
    $which = if (@($all | Where-Object { $_.Name -eq 'Executive Summary' }).Count) { 'Overview' } elseif (@($all | Where-Object { $_.Name -match '^(All|In Stock) \(\d+\)' }).Count) { 'Inventory' } else { 'another tab' }
    return @{ screen = 'Dashboard'; detail = "$which$(if ($menu) { ', menu open' })"; confidence = $(if ($which -eq 'another tab') { 'Medium' } else { 'High' }); evidence = "tabs $($tabs -join ', ')" }
  }
  if ($menu) { return @{ screen = 'Menu'; detail = ''; confidence = 'High'; evidence = 'menu close button or search field' } }
  $company = [string]$script:Settings['companyLabel']
  if ($company -and @($all | Where-Object { $_.Type -eq 'Text' -and $_.Name -eq $company -and $_.CY -gt 160 }).Count) { return @{ screen = 'CompanyChoice'; detail = $company; confidence = 'Medium'; evidence = 'company card below the header' } }
  $arabic = @($all | Where-Object { $_.Type -eq 'Text' -and $_.Name -match '[\u0600-\u06FF]{3,}' -and $_.Name -notmatch '[A-Za-z]' }).Count
  if ($arabic -ge 8) { return @{ screen = 'Arabic'; detail = ''; confidence = 'High'; evidence = "$arabic Arabic texts" } }
  return @{ screen = 'Unknown'; detail = ''; confidence = 'Low'; evidence = "$($all.Count) elements, no known screen" }
}

# The header company and branch shown by MAC1 (dashboard only). @{ company; branch }.
function Get-RRHeaderContext($Ui) {
  $hdr = @(@($Ui) | Where-Object { $_.Type -eq 'Text' -and $_.Name -and $_.CY -ge 60 -and $_.CY -le 200 -and $_.CX -ge 120 -and $_.CX -le 800 } | Sort-Object CX)
  $co = [string]$script:Settings['companyLabel']; $br = [string]$script:Settings['branchLabel']
  return @{ company = $(if (@($hdr | Where-Object { $_.Name.Trim() -ieq $co }).Count) { $co } else { '' }); branch = $(if (@($hdr | Where-Object { $_.Name.Trim() -ieq $br }).Count) { $br } else { '' }); texts = @($hdr | ForEach-Object { $_.Name.Trim() } | Select-Object -First 6) }
}

# Full analysis of the current state. $Ui may be given; otherwise the screen is read once.
function Get-RRSituation($Ui, [string]$Expected = '', [string]$ErrText = '') {
  $proc = $script:RRMac.proc
  if (-not $proc -or $proc.HasExited) { return [ordered]@{ situation = 'Mac1Closed'; screen = 'none'; dialogs = @(); confidence = 'High'; evidence = 'MAC1 process ended'; expected = $Expected; error = $ErrText } }
  try { $proc.Refresh(); if (-not $proc.Responding) { return [ordered]@{ situation = 'Mac1NotResponding'; screen = 'unknown'; dialogs = @(); confidence = 'Medium'; evidence = 'process not responding'; expected = $Expected; error = $ErrText } } } catch { }
  if (-not $Ui) { try { $Ui = Get-RRUi } catch { return [ordered]@{ situation = 'Unreadable'; screen = 'unknown'; dialogs = @(); confidence = 'Low'; evidence = $_.Exception.Message; expected = $Expected; error = $ErrText } } }
  $dlg = @(Get-RRDialogs $Ui)
  $scr = Get-RRScreenName $Ui
  $situation = 'KnownScreen'
  $real = @($dlg | Where-Object { $_.kind -eq 'dialog' })
  if ($real.Count) { $situation = $(if ($real[0].class -eq 'session') { 'SessionMessage' } else { 'Dialog' }) }
  elseif ($scr.screen -eq 'SignIn') { $situation = 'SignIn' }
  elseif ($scr.screen -eq 'CompanyChoice') { $situation = 'CompanyChoice' }
  elseif ($scr.screen -in @('Unknown', 'Arabic')) { $situation = 'NothingRecognised' }
  $busy = @(@($Ui) | Where-Object { $_.Type -in @((Get-RRDialogRules).busy.types) -or ($_.Name -and @((Get-RRDialogRules).busy.names) -contains $_.Name.Trim()) }).Count
  if ($busy -and $situation -in @('KnownScreen', 'NothingRecognised')) { $situation = 'Busy' }
  try { if ((Get-RRForegroundPid) -ne $script:RRMac.pid -and $situation -eq 'KnownScreen') { $situation = 'FocusLost' } } catch { }
  $conf = if ($real.Count) { $real[0].confidence } else { $scr.confidence }
  $res = [ordered]@{ situation = $situation; screen = "$($scr.screen)$(if ($scr.detail) { ' (' + $scr.detail + ')' })"; dialogs = $dlg; confidence = $conf; evidence = $scr.evidence; expected = $Expected; error = $ErrText }
  if ($scr.screen -eq 'Dashboard') { $res['header'] = Get-RRHeaderContext $Ui }
  return $res
}

# One record of the Execution Intelligence Log. Observe-only callers pass decision 'observe'.
# $Shot: save a raw screenshot of MAC1 for this record (deduplicated, at most maxShots per run).
# A screenshot for the log without bringing MAC1 to the front (PrintWindow). Returns the run-relative path,
# or '' when none could be taken (MAC1 minimised, limit reached).
function Save-RRIntelShot([string]$Tag) {
  if (-not $script:RRIntel.shotDir -or $script:RRIntel.shots -ge $script:RRIntel.maxShots) { return '' }
  try {
    $img = Get-RRMac1ImageQuiet
    if (-not $img) { return '' }
    if (-not (Test-Path -LiteralPath $script:RRIntel.shotDir)) { New-Item -ItemType Directory -Force -Path $script:RRIntel.shotDir | Out-Null }
    $script:RRIntel.seq++
    $name = ('{0:000}_{1}.png' -f $script:RRIntel.seq, ($Tag -replace '[^A-Za-z0-9]+', '-'))
    $img.Save((Join-Path $script:RRIntel.shotDir $name)); $img.Dispose()
    $script:RRIntel.shots++
    return "auto/intel/$name"
  } catch { return '' }
}

# Classification of a record for the reports. Only exploration records can be Confirmed Defect, and only when
# the Phase 3.3 decision engine found a written requirement violated (High confidence, reproduced, verified
# screen). Every other record never is: that needs a known requirement or business rule.
function Get-RRIntelClass([string]$Event, [string]$Result, [string]$Analysis) {
  switch -Regex ($Event) {
    '^(data risk|session paused|case blocked|end of run)$' { return 'Potential Risk' }
    '^(not found|case stopped|recovery budget)$' { return 'Unexpected Behavior' }
    '^unhandled dialog$' { if ($Analysis -match 'class (success|info|panel)') { return 'Exploratory Observation' }; return 'Unexpected Behavior' }
    '^second chance$' { if ($Analysis -match 'class (success|info)|the screen was busy|another window was in front') { return 'Exploratory Observation' }; return 'Unexpected Behavior' }
    '^message rule$' { if ($Result -like 'dialog gone*' -and $Result -notlike '*but MAC1 shows*') { return 'Verified' }; return 'Not Verified' }
    '^rule not applied$' { return 'Not Verified' }
    '^session check$' { if ($Result -eq 'verified') { return 'Verified' }; if ($Result -eq 'deferred') { return 'Not Verified' }; return 'Exploratory Observation' }
    '^session resumed$' { return 'Verified' }
    '^exploration$' {
      # Phase 3.3: the decision engine's class of the action (Confirmed Defect only from a requirement rule,
      # High confidence, reproduced, on a verified screen; see Decide.ps1).
      foreach ($c in @('Confirmed Defect', 'Unexpected Behavior', 'Potential Risk', 'Not Verified')) { if ($Result -like "*$c*") { return $c } }
      if ($Result -in @('skip', 'stop', 'skipped', 'wait', 'recover')) { return 'Not Verified' }
      if ($Result -eq 'Verified') { return 'Verified' }
      return 'Exploratory Observation'
    }
    '^smart recovery$' {
      # Phase 3.4: Recovered is verified on the screen; the other outcomes are kept apart, never a defect.
      switch ($Result) { 'Recovered' { return 'Verified' } 'RecoveryFailed' { return 'Unexpected Behavior' } 'UnknownState' { return 'Not Verified' } default { return 'Potential Risk' } }
    }
    '^business action$' { if ($Result -eq 'unknown') { return 'Potential Risk' }; if ($Result -in @('done', 'notDone')) { return 'Verified' }; return 'Exploratory Observation' }
    default { return 'Exploratory Observation' }
  }
}

function Write-RRIntel([string]$Event, [string]$Action, $Observed, [string]$Analysis, [string]$Decision, [string]$ActionTaken, [string]$Result, [string]$Confidence, [string]$Reason, [switch]$Shot, [string]$Key = '', [string[]]$Evidence = @()) {
  if (-not $script:RRIntel.file) { return $null }
  try {
    $script:RRIntel.seq++
    $now = Get-Date
    $evidence = @($Evidence | Where-Object { $_ })
    $k = if ($Key) { $Key } else { "$Event|$Analysis" }
    $last = $script:RRIntel.recent[$k]
    $dup = ($last -and ($now - $last).TotalSeconds -lt 30)
    if ($Shot -and -not $dup) {
      $f = Save-RRIntelShot $Event
      if ($f) { $evidence += $f } else { $evidence += '(no screenshot: MAC1 minimised or the limit of the run reached)' }
    }
    $script:RRIntel.recent[$k] = $now
    $advice = $null
    if ($script:RRIntel.advisor) { try { $advice = & $script:RRIntel.advisor $Observed } catch { $advice = "advisor error: $($_.Exception.Message)" } }
    $rec = [ordered]@{ seq = $script:RRIntel.seq; at = $now.ToString('yyyy-MM-dd HH:mm:ss'); mode = [string]$script:Mode
      case = $(if ($script:Cur) { [string]$script:Cur.code } else { '' }); action = $Action; event = $Event; observed = $Observed; analysis = $Analysis
      decision = $Decision; actionTaken = $ActionTaken; result = $Result; evidence = $evidence; confidence = $Confidence; reason = $Reason; repeat = [bool]$dup
      classification = (Get-RRIntelClass $Event $Result $Analysis) }
    if ($null -ne $advice) { $rec['advisory'] = $advice }
    [System.IO.File]::AppendAllText($script:RRIntel.file, (ConvertTo-Json -InputObject $rec -Depth 8 -Compress) + "`r`n", (New-Object System.Text.UTF8Encoding $false))
    $ck = "$Event"; if (-not $script:RRIntel.counts.ContainsKey($ck)) { $script:RRIntel.counts[$ck] = 0 }; $script:RRIntel.counts[$ck]++
    return $rec
  } catch { return $null }
}

# Compact text of a situation for the log record.
function ConvertTo-RRObserved($S) {
  if (-not $S) { return $null }
  $d = @($S.dialogs | ForEach-Object { [ordered]@{ kind = $_.kind; class = $_.class; confidence = $_.confidence; text = $_.text; buttons = @($_.buttons | ForEach-Object { "$($_.name) [$($_.group)]" }) } })
  $o = [ordered]@{ situation = $S.situation; screen = $S.screen; dialogs = $d; evidence = $S.evidence }
  if ($S.Contains('header')) { $o['header'] = $S.header }
  return $o
}

# Hook helpers (observe only): safe to call from any helper; they never throw.
function Watch-RRUnhandled($Ui, [string]$Where) {
  if (-not $script:RRIntel.file) { return }
  try {
    $dl = @(Get-RRDialogs $Ui | Where-Object { $_.kind -eq 'dialog' })
    foreach ($d in $dl) {
      Write-RRIntel 'unhandled dialog' $Where (ConvertTo-RRObserved ([ordered]@{ situation = 'Dialog'; screen = ''; dialogs = @($d); evidence = 'structure' })) "dialog class $($d.class) ($($d.rule))" 'observe' 'none' 'left as it is (step 2.1 observes only)' $d.confidence "A dialog is on the screen that the existing handlers did not close: '$($d.text)'." -Shot -Key "unhandled|$($d.text)" | Out-Null
    }
  } catch { }
}
function Watch-RRHandledMessage($Ui, [string]$Text, [string]$Button) {
  if (-not $script:RRIntel.file) { return }
  try {
    $c = Get-RRMessageClass $Text
    $grp = Get-RRButtonGroup $Button
    $flag = if ($Button -and $grp -eq 'business') { ' The existing handler pressed a business button: review for step 2.2.' } else { '' }
    Write-RRIntel 'message' 'existing message handler (Close-RRMessage)' ([ordered]@{ text = $Text; button = $Button; buttonGroup = $grp }) "class $($c.id) ($($c.rule))" 'observe' $(if ($Button) { "existing handler pressed '$Button'" } else { 'existing handler found no button' }) 'recorded' $c.confidence ("Message '$Text' handled by the existing rules." + $flag) -Shot -Key "msg|$Text" | Out-Null
  } catch { }
}
function Watch-RRSituation([string]$Event, [string]$Action, [string]$Expected, [string]$Err) {
  if (-not $script:RRIntel.file) { return $null }
  try {
    $s = Get-RRSituation $null $Expected $Err
    $d = @($s.dialogs | Where-Object { $_.kind -eq 'dialog' })[0]
    $an = "situation $($s.situation), screen $($s.screen)" + $(if ($d) { ", dialog class $($d.class): '$($d.text)'" } else { '' })
    Write-RRIntel $Event $Action (ConvertTo-RRObserved $s) $an 'observe' 'none' 'recorded' $s.confidence "Expected: $Expected. Error: $Err" -Shot -Key "$Event|$Expected|$($s.situation)" | Out-Null
    return $s
  } catch { return $null }
}
