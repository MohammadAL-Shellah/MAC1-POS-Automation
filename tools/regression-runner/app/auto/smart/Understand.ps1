# Phase 3.1: Application Understanding Engine.
# Turns one UI Automation read of MAC1 into a structured application state: the window, the screen (from
# app\data\screen-catalog.json, then from screens learned on this PC), the overlay (menu), dialogs and
# messages (Phase 2 analyser), the state (Idle, Loading, Blocked, Unexpected, NotResponding, Closed), and the
# visible elements: buttons (with their group and whether they are forbidden), fields, tabs, filter chips
# with counts, cards, and the grid (columns and rows). It reads only; it never clicks or types.
# Keep this file ASCII only.

$script:RRCatalog = $null
$script:RRQaRules = $null

function Get-RRCatalog { if (-not $script:RRCatalog) { $script:RRCatalog = (Read-RRText (Join-Path $script:DataDir 'screen-catalog.json')) | ConvertFrom-Json }; return $script:RRCatalog }
function Get-RRQaRules { if (-not $script:RRQaRules) { $script:RRQaRules = (Read-RRText (Join-Path $script:DataDir 'qa-rules.json')) | ConvertFrom-Json }; return $script:RRQaRules }
function Get-RRCatalogScreen([string]$Id) { return @((Get-RRCatalog).screens | Where-Object { $_.id -eq $Id })[0] }

# Is the name of a button forbidden for exploration and decisions (qa-rules.json forbidden.names)?
function Test-RRForbiddenName([string]$Name) { $p = (Get-RRQaRules).forbidden.names; return ([bool]$Name -and $Name -match $p) }

function Test-RRDashboardTabs($Ui) {
  $names = @(@($Ui) | Where-Object { $_.Type -eq 'Text' -and $_.Name -and $_.CY -lt 360 -and $_.Name.Trim() -in @('Overview', 'Sales', 'WO info', 'Cash', 'Inventory') } | ForEach-Object { $_.Name.Trim() } | Select-Object -Unique)
  return ($names.Count -ge 4)
}

# Score of one catalog signature on a UI list: @{ ok; matched; missing }.
function Test-RRSignature($Sig, $Ui) {
  $all = @($Ui); $matched = @(); $missing = @()
  if ($Sig.tabs) { if (Test-RRDashboardTabs $all) { $matched += 'dashboard tabs' } else { $missing += 'dashboard tabs' } }
  foreach ($n in @($Sig.allNames)) { if (-not $n) { continue }; if (@($all | Where-Object { $_.Name -and $_.Name.Trim() -eq $n }).Count) { $matched += "'$n'" } else { $missing += "'$n'" } }
  if ($Sig.anyMatch -and @($Sig.anyMatch | Where-Object { $_ }).Count) {
    $hit = $null
    foreach ($m in @($Sig.anyMatch)) { $hit = @($all | Where-Object { $_.Name -and $_.Name.Trim() -match $m })[0]; if ($hit) { break } }
    if ($hit) { $matched += "/$($hit.Name.Trim())/" } else { $missing += "one of $(@($Sig.anyMatch) -join ' | ')" }
  }
  if ($Sig.anyId -and @($Sig.anyId | Where-Object { $_ }).Count) { if (@($all | Where-Object { $_.Id -in @($Sig.anyId) }).Count) { $matched += 'id ' + (@($Sig.anyId) -join '/') } else { $missing += 'id ' + (@($Sig.anyId) -join '/') } }
  if ($Sig.editPrefix) { if (@($all | Where-Object { $_.Type -eq 'Edit' -and $_.Name -like "$($Sig.editPrefix)*" }).Count) { $matched += "field '$($Sig.editPrefix)'" } else { $missing += "field '$($Sig.editPrefix)'" } }
  if ($Sig.companyCard) {
    $co = [string]$script:Settings['companyLabel']
    if ($co -and @($all | Where-Object { $_.Type -eq 'Text' -and $_.Name -eq $co -and $_.CY -gt 160 }).Count -and -not @($all | Where-Object { $_.Id -in @('MenuCloseButton') }).Count -and -not (Test-RRDashboardTabs $all)) { $matched += 'company card' } else { $missing += 'company card' }
  }
  return @{ ok = (-not $missing.Count -and $matched.Count); matched = $matched; missing = $missing }
}

# The screen: catalog first (verified screens give High, unverified Medium), then screens learned on this PC
# (Medium), else Unknown. The menu is an overlay: the screen under it is still named.
function Get-RRScreenId($Ui) {
  $hits = @()
  foreach ($s in @((Get-RRCatalog).screens)) {
    if ($s.id -eq 'Menu') { continue }
    $t = Test-RRSignature $s.signature $Ui
    if ($t.ok) { $hits += @{ id = $s.id; verified = [bool]$s.verified; matched = $t.matched; weight = @($t.matched).Count; priority = [int]$s.priority } }
  }
  $menu = (Test-RRSignature (Get-RRCatalogScreen 'Menu').signature $Ui).ok
  if ($hits.Count) {
    $best = @($hits | Sort-Object { -$_.weight }, { -$_.priority }, { if ($_.verified) { 0 } else { 1 } })[0]
    return @{ id = $best.id; confidence = $(if ($best.verified) { 'High' } else { 'Medium' }); verified = $best.verified; evidence = ($best.matched -join ', '); overlay = $(if ($menu) { 'Menu' } else { '' }); source = 'catalog' }
  }
  $fp = Get-RRScreenFingerprint $Ui
  $learned = Get-RRLearnedScreens
  $l = @($learned | Where-Object { $_.fingerprint -eq $fp })[0]
  if ($l) { return @{ id = [string]$l.id; confidence = 'Medium'; verified = $false; evidence = "learned on this PC $($l.firstSeen)"; overlay = $(if ($menu) { 'Menu' } else { '' }); source = 'learned' } }
  if ($menu) { return @{ id = 'Menu'; confidence = 'High'; verified = $true; evidence = 'menu close button or search field'; overlay = ''; source = 'catalog' } }
  if (Test-RRDashboardTabs $Ui) { return @{ id = 'Dashboard.Other'; confidence = 'Medium'; verified = $false; evidence = 'dashboard tabs, no known tab content'; overlay = ''; source = 'catalog' } }
  return @{ id = 'Unknown'; confidence = 'Low'; verified = $false; evidence = "$(@($Ui).Count) elements"; overlay = ''; source = '' }
}

# A stable fingerprint of a screen: its label texts without numbers, sorted (numbers and values change).
function Get-RRScreenFingerprint($Ui) {
  $labels = @(@($Ui) | Where-Object { $_.Type -in @('Text', 'Button', 'Edit') -and $_.Name -and $_.Name.Trim() -notmatch '\d' -and $_.Name.Trim().Length -le 40 } | ForEach-Object { $_.Name.Trim() } | Sort-Object -Unique)
  $sha = [Security.Cryptography.SHA1]::Create()
  $bytes = $sha.ComputeHash([Text.Encoding]::UTF8.GetBytes(($labels -join '|')))
  return (($bytes | Select-Object -First 8 | ForEach-Object { $_.ToString('x2') }) -join '')
}

# Screens learned on this PC (Machine layer, learned-screens.json): fingerprint, id, labels, first and last seen.
function Get-RRLearnedScreens {
  $f = Get-RRMachineFile 'learned-screens.json'
  $t = Read-RRText $f
  if (-not $t) { return @() }
  try { $o = $t | ConvertFrom-Json; return @($o) } catch { return @() }
}
function Save-RRLearnedScreen($State) {
  if (-not $State -or $State.screen.id -in @('Unknown', 'Dashboard.Other') -or $State.screen.source -eq 'learned') { return }
  try {
    $f = Get-RRMachineFile 'learned-screens.json'
    $list = @(Get-RRLearnedScreens | Where-Object { $_.fingerprint -ne $State.fingerprint })
    $old = @(Get-RRLearnedScreens | Where-Object { $_.fingerprint -eq $State.fingerprint })[0]
    $list += [ordered]@{ fingerprint = $State.fingerprint; id = $State.screen.id; build = [string]$script:Ctx.mac1Version; firstSeen = $(if ($old) { $old.firstSeen } else { (Get-Date).ToString('yyyy-MM-dd HH:mm') }); lastSeen = (Get-Date).ToString('yyyy-MM-dd HH:mm'); labels = @($State.labels | Select-Object -First 60) }
    $list = @($list | Select-Object -Last 200)
    $d = Split-Path -Parent $f; if (-not (Test-Path -LiteralPath $d)) { New-Item -ItemType Directory -Force -Path $d | Out-Null }
    [IO.File]::WriteAllText($f, (ConvertTo-Json -InputObject $list -Depth 5), (New-Object Text.UTF8Encoding $false))
  } catch { }
}

# Filter chips such as 'All (402)' and their counts; cards such as 'In Stock' over '364 Items'.
function Get-RRChips($Ui) {
  return @(@($Ui) | Where-Object { $_.Type -eq 'Text' -and $_.Name -and $_.Name.Trim() -match '^(.+?) \((\d+)\)$' } | ForEach-Object { $m = [regex]::Match($_.Name.Trim(), '^(.+?) \((\d+)\)$'); [pscustomobject]@{ label = $m.Groups[1].Value; count = [int]$m.Groups[2].Value; CX = $_.CX; CY = $_.CY } })
}
function Get-RRCards($Ui, $CardMap) {
  $out = @()
  if (-not $CardMap) { return $out }
  foreach ($p in $CardMap.PSObject.Properties) {
    $lab = @(@($Ui) | Where-Object { $_.Type -eq 'Text' -and $_.Name -and $_.Name.Trim() -eq $p.Name -and $_.CY -lt 480 })[0]
    if (-not $lab) { continue }
    $val = @(@($Ui) | Where-Object { $_.Type -eq 'Text' -and $_.Name -match '^\s*([\d,]+)\s+Items?\s*$' -and [Math]::Abs($_.CX - $lab.CX) -le 220 -and $_.CY -gt $lab.CY -and $_.CY -lt $lab.CY + 60 } | Sort-Object CY)[0]
    if ($val) { $out += [pscustomobject]@{ label = $p.Name; chip = [string]$p.Value; count = [int](([regex]::Match($val.Name, '[\d,]+').Value) -replace ',', '') } }
  }
  return $out
}

# The grid: its header (the catalog columns found on one row) and its rows (list items with the texts inside
# them, each text given to the nearest column).
function Get-RRGrid($Ui, $Columns) {
  $all = @($Ui)
  if (-not @($Columns).Count) { return $null }
  $hdr = @()
  foreach ($c in @($Columns)) { $e = @($all | Where-Object { $_.Type -eq 'Text' -and $_.Name -and ($_.Name.Trim() -eq $c -or $_.Name.Trim().StartsWith("$c ")) } | Sort-Object CY)[0]; if ($e) { $hdr += [pscustomobject]@{ name = $c; CX = $e.CX; CY = $e.CY } } }
  $found = @($hdr | ForEach-Object { $_.name })
  $missing = @(@($Columns) | Where-Object { $found -notcontains $_ })
  $rows = @()
  if ($hdr.Count) {
    $hy = ($hdr | Measure-Object -Property CY -Average).Average
    $items = @($all | Where-Object { $_.Type -in @('ListItem', 'DataItem') -and $_.W -ge 900 -and $_.CY -gt $hy } | Sort-Object CY)
    foreach ($it in $items) {
      $cells = [ordered]@{}
      foreach ($t in @($all | Where-Object { $_.Type -eq 'Text' -and $_.Name -and $_.CY -ge $it.Y -and $_.CY -le ($it.Y + $it.H) })) {
        $col = @($hdr | Sort-Object { [Math]::Abs($_.CX - $t.CX) })[0]
        if ($col -and [Math]::Abs($col.CX - $t.CX) -le 160 -and -not $cells.Contains($col.name)) { $cells[$col.name] = $t.Name.Trim() }
      }
      if ($cells.Count) { $rows += $cells }
    }
  }
  return [ordered]@{ columns = $found; missing = $missing; rows = $rows }
}

# The structured application state of the current screen. $Ui may be given (no new read).
function Get-RRAppState($Ui) {
  $win = [ordered]@{ running = $false; responding = $false; foreground = $false; minimized = $false; pid = $script:RRMac.pid }
  $proc = $script:RRMac.proc
  if (-not $proc -or $proc.HasExited) { return [ordered]@{ at = (Get-Date).ToString('yyyy-MM-dd HH:mm:ss'); window = $win; state = 'Closed'; screen = @{ id = 'None'; confidence = 'High'; verified = $true; evidence = 'MAC1 is not running'; overlay = '' }; dialogs = @(); messages = @(); elements = $null; fingerprint = ''; labels = @() } }
  $win.running = $true
  try { $proc.Refresh(); $win.responding = [bool]$proc.Responding } catch { }
  try { $win.foreground = ((Get-RRForegroundPid) -eq $script:RRMac.pid) } catch { }
  try { if ('RRPw' -as [type]) { $win.minimized = [RRPw]::IsIconic($script:RRMac.hwnd) } } catch { }
  if (-not $Ui) { $Ui = Get-RRUi }
  $all = @($Ui)
  $scr = Get-RRScreenId $all
  $dlg = @(Get-RRDialogs $all)
  $real = @($dlg | Where-Object { $_.kind -eq 'dialog' })
  $busy = $false; try { $busy = Test-RRBusy $all } catch { }
  $state = if (-not $win.responding) { 'NotResponding' } elseif ($real.Count) { 'Blocked' } elseif ($busy) { 'Loading' } elseif ($scr.id -eq 'Unknown') { 'Unexpected' } else { 'Idle' }
  $cs = Get-RRCatalogScreen $scr.id
  $buttons = @($all | Where-Object { $_.Type -eq 'Button' -and $_.Name -and $_.Name.Trim() -notin @('Minimize', 'Restore', 'Maximize', 'Close') } | ForEach-Object { [ordered]@{ name = $_.Name.Trim(); group = (Get-RRButtonGroup $_.Name); forbidden = (Test-RRForbiddenName $_.Name); CX = $_.CX; CY = $_.CY } })
  $fields = @($all | Where-Object { $_.Type -eq 'Edit' } | ForEach-Object { [ordered]@{ name = [string]$_.Name; value = [string]$_.Value; CX = $_.CX; CY = $_.CY } })
  $tabs = @($all | Where-Object { $_.Type -eq 'Text' -and $_.Name -and $_.CY -lt 360 -and $_.Name.Trim() -in @('Overview', 'Sales', 'WO info', 'Cash', 'Inventory') } | ForEach-Object { $_.Name.Trim() } | Select-Object -Unique)
  $grid = $null; if ($cs -and $cs.grid) { $grid = Get-RRGrid $all $cs.grid.columns }
  $cards = @(); if ($cs -and $cs.cards) { $cards = Get-RRCards $all $cs.cards }
  $labels = @($all | Where-Object { $_.Type -in @('Text', 'Button', 'Edit') -and $_.Name -and $_.Name.Trim() -notmatch '\d' -and $_.Name.Trim().Length -le 40 } | ForEach-Object { $_.Name.Trim() } | Sort-Object -Unique)
  $msgs = @($real | ForEach-Object { [ordered]@{ text = $_.text; class = $_.class; confidence = $_.confidence; buttons = @($_.buttons | ForEach-Object { "$($_.name) [$($_.group)]" }) } })
  return [ordered]@{
    at = (Get-Date).ToString('yyyy-MM-dd HH:mm:ss'); window = $win; state = $state; screen = $scr
    dialogs = $dlg; messages = $msgs
    elements = [ordered]@{ count = $all.Count; buttons = $buttons; fields = $fields; tabs = $tabs; chips = @(Get-RRChips $all); cards = $cards; grid = $grid }
    fingerprint = (Get-RRScreenFingerprint $all); labels = $labels
  }
}

# Expected screen against the actual state: @{ ok; expected; actual; missing; reason }.
function Compare-RRScreen([string]$Expected, $State) {
  if (-not $Expected) { return @{ ok = $true; expected = ''; actual = $State.screen.id; missing = @(); reason = 'no expectation' } }
  if ($State.screen.id -eq $Expected) { return @{ ok = $true; expected = $Expected; actual = $State.screen.id; missing = @(); reason = 'expected screen shown' } }
  $cs = Get-RRCatalogScreen $Expected
  $miss = @(); if ($cs) { $miss = @((Test-RRSignature $cs.signature @()).missing) }
  return @{ ok = $false; expected = $Expected; actual = $State.screen.id; missing = $miss; reason = "expected $Expected, MAC1 shows $($State.screen.id)" }
}

# A short, readable summary of a state for the log.
function ConvertTo-RRStateSummary($S) {
  if (-not $S) { return $null }
  $e = $S.elements
  return [ordered]@{ state = $S.state; screen = $S.screen.id; confidence = $S.screen.confidence; verified = $S.screen.verified; overlay = $S.screen.overlay
    messages = $S.messages; tabs = $(if ($e) { $e.tabs }); chips = $(if ($e) { @($e.chips | ForEach-Object { "$($_.label) ($($_.count))" }) })
    rows = $(if ($e -and $e.grid) { @($e.grid.rows).Count }); fields = $(if ($e) { @($e.fields | ForEach-Object { "$($_.name)='$($_.value)'" }) }); fingerprint = $S.fingerprint }
}
