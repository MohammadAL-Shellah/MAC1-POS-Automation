# MAC1 screens: the steps the automatic cases use (menu, dashboard, work order, payment, return).
# Every step finds its button or field by the text MAC1 shows (UI Automation), not by fixed screen
# positions, so it works on another screen size. Keep this file ASCII only.

$script:Drawer = @(0, 40, 380, 1040)      # the side menu, left edge of the window

function Test-RRDashboard { return [bool](Find-RRUi -Name 'Executive Summary') -and [bool](Find-RRUi -Name 'Overview') }

# The dashboard on any of its tabs (Overview, Sales, WO info, Cash, Inventory): the tab row under the header
# (above y 360, as in Understand.ps1 and the catalog; on 1.2.602 maximised the tabs sit at y 248).
function Test-RRDashboardShell {
  $ui = Get-RRUi
  $tabs = @($ui | Where-Object { $_.Type -eq 'Text' -and $_.CY -lt 360 -and $_.Name -and $_.Name.Trim() -in @('Overview', 'Sales', 'WO info', 'Cash', 'Inventory') })
  return (@($tabs | ForEach-Object { $_.Name.Trim() } | Select-Object -Unique).Count -ge 4)
}
$script:RRCompanyClicks = 0

# The side menu is open: its Quick Access title, or its close button and search field. On a small or
# scaled screen the menu keeps its scroll position, so Quick Access can be scrolled out of view.
function Test-RRMenuOpen {
  $ui = Get-RRUi
  if (@(Select-RRUi $ui -Name 'Quick Access').Count) { return $true }
  return [bool](@($ui | Where-Object { $_.Id -in @('MenuCloseButton', 'MenuSearchEntry') }).Count)
}

# Scrolls the open menu back to its top, so Quick Access (Open Day, Close Day, Workorder) shows.
function Show-RRMenuTop {
  for ($i = 0; $i -lt 6; $i++) {
    if (Find-RRUi -Name 'Quick Access' -Region $script:Drawer) { return $true }
    $s = @(Get-RRUi | Where-Object { $_.Id -eq 'MenuSearchEntry' })[0]
    $y = if ($s) { $s.CY + 300 } else { 500 }
    Write-RRAutoLog 'Scroll the menu up'
    Invoke-RRWheel 190 $y 600
  }
  return [bool](Find-RRUi -Name 'Quick Access' -Region $script:Drawer)
}

# Side panels (Share Options, the Share result) and message boxes cover the screen while UI Automation
# still lists the elements behind them. Close them before clicking anything behind.
function Clear-RROverlays {
  $lastMsg = $null
  for ($i = 0; $i -lt 5; $i++) {
    $ui = Get-RRUi
    $done = @(Select-RRUi $ui -Name 'Done' -Type Button)[0]
    if ($done -and @(Select-RRUi $ui -Match '^Shared successfully|^Share$').Count) { Write-RRAutoLog 'Close the Share result'; Invoke-RRClickAt $done.CX $done.CY 1200; continue }
    if ($done -and @(Select-RRUi $ui -Name 'Return Completed').Count) { Write-RRAutoLog 'Close Return Completed'; Invoke-RRClickAt $done.CX $done.CY 1500; continue }
    if (@(Select-RRUi $ui -Name 'Share Options').Count) { Close-RRShareOptions; continue }
    if (Resolve-RRLeaveWo $ui) { continue }
    # The Filter Items panel of the work order catalog (left side, 'Price Range'): its X closes it without
    # changing the filter (seen 2026-12-20: left open, Back could not leave the work order).
    if (@(Select-RRUi $ui -Name 'Price Range' -Type Text -Region @(0, 80, 380, 140)).Count) {
      $fx = @($ui | Where-Object { $_.Type -eq 'Button' -and $_.CX -gt 300 -and $_.CX -lt 380 -and $_.CY -lt 90 } | Sort-Object CY)[0]
      if ($fx) { Write-RRAutoLog 'Close the Filter Items panel'; Invoke-RRClickAt $fx.CX $fx.CY 1000; continue }
    }
    # A side panel or dialog with Cancel (Discounts, Type list, confirmations): Cancel changes nothing.
    $cancel = @(Select-RRUi $ui -Name 'Cancel' -Type Button)[0]
    if ($cancel) { Write-RRAutoLog 'Cancel the open panel'; Invoke-RRClickAt $cancel.CX $cancel.CY 1200; continue }
    $m = Close-RRMessage
    if ($m) {
      if ($m -eq $lastMsg) {
        # The same message is still there after its X: X only hides it for a moment. Use a safe button.
        if (-not (Close-RRMessage -Named)) { Write-RRAutoLog 'Press Esc'; Send-RRKeys '{ESC}'; Start-Sleep -Milliseconds 800 }
      }
      $lastMsg = $m
      continue
    }
    # Phase 2 step 2.1 (observe only): a dialog the handlers above did not see is recorded, not touched.
    if (Get-Command Watch-RRUnhandled -ErrorAction SilentlyContinue) { Watch-RRUnhandled $ui 'Clear-RROverlays' }
    return
  }
}

# Leaving a work order asks 'You are leaving this WO, do you want to save it?' (Delete it, Save as Draft,
# X). X keeps the work order on the screen, so Back would loop. A work order an earlier automatic run left
# is deleted; the work order of this run and any other work order are kept with Save as Draft.
function Resolve-RRLeaveWo($Ui) {
  if (-not $Ui) { $Ui = Get-RRUi }
  $q = @(Select-RRUi $Ui -Match '^You are leaving this WO' -Type Text)[0]
  if (-not $q) { return $false }
  $wo = Get-RRWoNumber
  $mine = @(); if ($script:Ctx -and $script:Ctx.myWos) { $mine = @($script:Ctx.myWos) }
  $tool = @(); try { $tool = @(Get-RRToolWos) } catch { }
  $del = ($wo -and $tool -contains $wo -and $mine -notcontains $wo)
  # The tool's own vehicle (plate ####RRT) with an empty cart: nothing to keep, it is deleted.
  $ownPlate = @(Select-RRUi $Ui -Match '^\s*\d{4}RRT\s*$' -Type Text)[0]
  if ($ownPlate -and @(Select-RRUi $Ui -Name 'There are no items added' -Type Text).Count) { $del = $true }
  $name = if ($del) { 'Delete it' } else { 'Save as Draft' }
  $b = @(Select-RRUi $Ui -Name $name -Type Button)[0]
  if (-not $b) { $b = @(Select-RRUi $Ui -Name 'Save as Draft' -Type Button)[0]; $name = 'Save as Draft' }
  if (-not $b) { return $false }
  Write-RRAutoLog "Leaving the work order $wo`: $name"
  Invoke-RRClickAt $b.CX $b.CY 2000
  return $true
}

# MAC1 1.2.604 can hang on a Loading box for minutes after payments and voids (seen 2026-12-20: 6 min,
# 3 min; the header clock stops). Returns $true when MAC1 is responsive now: Loading gone and the header clock
# current. Waits up to hangCapSec (Settings, default 600) while it is not. Never clicks.
function Test-RRMac1Hung($Ui) {
  if (@(@($Ui) | Where-Object { $_.Name -and $_.Name.Trim() -in @('Loading', 'Please wait', 'Processing') }).Count) { return $true }
  $clock = @(@($Ui) | Where-Object { $_.Type -eq 'Text' -and $_.Name -and $_.CY -le 300 -and $_.Name.Trim() -match '^\d{1,2}:\d{2}\s*(AM|PM)$' })[0]
  if (-not $clock) { return $false }
  $t = [datetime]::MinValue
  if (-not [datetime]::TryParseExact($clock.Name.Trim(), 'h:mm tt', [Globalization.CultureInfo]::InvariantCulture, 'None', [ref]$t)) { return $false }
  $shown = (Get-Date).Date.Add($t.TimeOfDay)
  $lag = ((Get-Date) - $shown).TotalMinutes
  if ($lag -lt -720) { $lag += 1440 }
  return ($lag -ge 2)
}
function Wait-RRMac1Responsive([string]$Why = '') {
  $cap = 600; $v = [string]$script:Settings['hangCapSec']; if ($v -match '^\d+$') { $cap = [int]$v }
  if (-not (Test-RRMac1Hung (Get-RRUi))) { return $true }
  Write-RRAutoLog "MAC1 is busy (Loading, or its clock stopped)$(if ($Why) { " $Why" }): waiting up to $cap s without clicking."
  $t0 = Get-Date
  while (((Get-Date) - $t0).TotalSeconds -lt $cap) {
    Assert-RRNotStopped
    Start-Sleep -Seconds 5
    try { $script:RRMac.proc.Refresh(); if ($script:RRMac.proc.HasExited) { return $false } } catch { return $false }
    if (-not (Test-RRMac1Hung (Get-RRUi))) { Write-RRAutoLog "MAC1 is responsive again after $([int]((Get-Date) - $t0).TotalSeconds) s."; Start-Sleep -Seconds 2; return $true }
  }
  Write-RRAutoLog "MAC1 stayed busy for $cap s."
  return $false
}

function Open-RRMenu {
  # Navigation limit of Phase 2: at most 3 attempts. A hung MAC1 (Loading, clock stopped) is waited for first,
  # without clicking, and the clicks are not counted while it is hung.
  [void](Wait-RRMac1Responsive 'before opening the menu')
  for ($i = 0; $i -lt 3; $i++) {
    if (Test-RRMenuOpen) { [void](Show-RRMenuTop); return }
    Clear-RROverlays
    $icon = Find-RRUi -Type Image -Region @(0, 60, 90, 140)
    if (-not $icon) { $icon = Find-RRUi -Type Button -Region @(0, 40, 90, 140) }
    if (-not $icon) { throw 'The MAC1 menu icon was not found. Go to the dashboard and try again.' }
    Write-RRAutoLog 'Open the menu'
    Invoke-RRClickAt $icon.CX $icon.CY 1200
    if (Wait-RRUi -Name 'Quick Access' -TimeoutSec 4 -Optional) { return }
    if (Test-RRMenuOpen) { [void](Show-RRMenuTop); return }
  }
  # The hang may have started just before (the clock lags only after a minute): look for it for up to 75 s,
  # then wait for MAC1 and try the 3 attempts once more.
  $t0 = Get-Date; $hung = $false
  while (((Get-Date) - $t0).TotalSeconds -lt 75 -and -not $hung) { Assert-RRNotStopped; $hung = Test-RRMac1Hung (Get-RRUi); if (-not $hung) { Start-Sleep -Seconds 5 } }
  if ($hung -and (Wait-RRMac1Responsive 'after the menu did not open')) {
    for ($i = 0; $i -lt 3; $i++) {
      if (Test-RRMenuOpen) { [void](Show-RRMenuTop); return }
      Clear-RROverlays
      $icon = Find-RRUi -Type Image -Region @(0, 60, 90, 140)
      if (-not $icon) { $icon = Find-RRUi -Type Button -Region @(0, 40, 90, 140) }
      if (-not $icon) { break }
      Write-RRAutoLog 'Open the menu (after MAC1 was busy)'
      Invoke-RRClickAt $icon.CX $icon.CY 1200
      if (Wait-RRUi -Name 'Quick Access' -TimeoutSec 4 -Optional) { return }
      if (Test-RRMenuOpen) { [void](Show-RRMenuTop); return }
    }
  }
  throw 'The MAC1 menu did not open.'
}

# Opens a menu entry, for example Open-RRMenuItem 'Operations' 'Return Invoice'.
function Open-RRMenuItem([string]$Section, [string]$Item) {
  Open-RRMenu
  $top = Find-RRUi -Name $Section -Region $script:Drawer
  for ($i = 0; $i -lt 3 -and (-not $top -or $top.CY -gt 990); $i++) {
    # A section low in the menu can be cut by the window edge: scroll the menu down first.
    Invoke-RRWheel 190 700 -480
    $top = Find-RRUi -Name $Section -Region $script:Drawer
  }
  if (-not $top) { throw "Menu section '$Section' was not found." }
  $hit = Find-RRMenuEntry $top $Item
  if (-not $hit -and $top.CY -gt 500) {
    # The section is open but its entries are below the window edge (small or scaled screen).
    Invoke-RRWheel 190 700 -480
    $top = Find-RRUi -Name $Section -Region $script:Drawer
    if ($top) { $hit = Find-RRMenuEntry $top $Item }
  }
  if (-not $top) { throw "Menu section '$Section' was not found." }
  if (-not $hit) {
    Invoke-RRClick -Name $Section -Region $script:Drawer -WaitMs 1000 | Out-Null
    $top = Wait-RRUi -Name $Section -Region $script:Drawer
    $hit = Find-RRMenuEntry $top $Item
    if (-not $hit) { throw "Menu entry '$Section > $Item' was not found." }
  }
  Write-RRAutoLog "Menu: $Section > $Item"
  Invoke-RRClickAt $hit.CX $hit.CY 1500
}

# An entry of an open section: below the section header and above the next header. Headers have the
# same width as the section header text; entries are wider (their icon sits further left).
function Find-RRMenuEntry($Top, [string]$Item) {
  $ui = Get-RRUi
  $below = @(Select-RRUi $ui -Type Text -Region @(0, ($Top.CY + 15), 380, 1040))
  $nextHeader = @($below | Where-Object { [Math]::Abs($_.W - $Top.W) -le 3 -and $_.Name } | Sort-Object CY)[0]
  $limit = if ($nextHeader) { $nextHeader.CY } else { 1040 }
  return @($below | Where-Object { $_.Name.Trim() -ieq $Item -and $_.CY -lt $limit -and $_.W -gt $Top.W + 5 } | Sort-Object CY)[0]
}

function Get-RRBackButton { return (Find-RRUi -Type Button -Region @(0, 40, 110, 140)) }

# Goes back to the POS dashboard: closes popups and presses Back until the dashboard shows.
function Show-RRDashboard {
  for ($i = 0; $i -lt 8; $i++) {
    Clear-RROverlays
    if (Test-RRMenuOpen) {
      # The menu's own close button (UIA Id MenuCloseButton) first: on 1.2.604 the menu is wider and its X
      # sits at x 404 (seen 2026-12-20), outside the old region 300-380, so the menu stayed open.
      $menuClose = @(Get-RRUi | Where-Object { $_.Id -eq 'MenuCloseButton' })[0]
      if (-not $menuClose) { $menuClose = Find-RRUi -Type Button -Region @(300, 60, 470, 140) }
      if ($menuClose) { Write-RRAutoLog 'Close the menu'; Invoke-RRClickAt $menuClose.CX $menuClose.CY 900; continue }
      Write-RRAutoLog 'Press Esc (menu)'; Send-RRKeys '{ESC}'; Start-Sleep -Milliseconds 900; continue
    }
    if (Test-RRDashboard) {
      $script:RRCompanyClicks = 0
      # Figures hidden with Hide Data cannot be read: show them.
      $show = Find-RRUi -Name 'Show Data' -Type Text -Region @(380, 60, 900, 140)
      if ($show) { Write-RRAutoLog 'Show Data'; Invoke-RRClickAt $show.CX $show.CY 1200 }
      return
    }
    if (Test-RRDashboardShell) {
      # The dashboard on another tab (Cash, Sales, ...): go back to Overview.
      $ov = @(Select-RRUi (Get-RRUi) -Name 'Overview' -Type Text | Where-Object { $_.CY -lt 360 } | Sort-Object CY)[0]
      if ($ov) { Write-RRAutoLog 'Dashboard tab: Overview'; Invoke-RRClickAt $ov.CX $ov.CY 2000; continue }
    }
    if (Resolve-RRStartScreens) { continue }
    $back = Get-RRBackButton
    if ($back) { Write-RRAutoLog 'Back'; Invoke-RRClickAt $back.CX $back.CY 2000; continue }
    if ($i -ge 3) { Write-RRAutoLog 'Press Esc'; Send-RRKeys '{ESC}'; Start-Sleep -Seconds 1; continue }
    Start-Sleep -Seconds 2
  }
  if (-not (Test-RRDashboard)) { throw 'The MAC1 dashboard could not be reached (Back, Esc and closing the messages did not help).' }
}

# Closes a MAC1 message box (icon, text and an X button above it). Returns its text, or $null.
# -Named: only a safe button with a text (Ok, Close, Cancel, ...), for a message whose X did not close it.
function Close-RRMessage([switch]$Named) {
  $ui = Get-RRUi
  # Phase 2 step 2.2: a dialog that matches a message rule (exact text, one named button) is handled by its
  # rule, with screenshots before and after and a check of the result. The return value is the same.
  if (Get-Command Invoke-RRDialogRule -ErrorAction SilentlyContinue) {
    $rr = $null
    try { $rr = Invoke-RRDialogRule $ui } catch { if ($_.Exception.Message -like 'RR-*') { throw }; Write-RRAutoLog "Message rule not applied: $($_.Exception.Message)" }
    if ($rr) { $script:RRLastMessage = $rr.text; return $rr.text }
  }
  $b = Get-RRCenterBand 420 1500 220 840
  $msg = @($ui | Where-Object { $_.Type -eq 'Text' -and $_.Name -and $_.CX -gt $b[0] -and $_.CX -lt $b[1] -and $_.CY -gt $b[2] -and $_.CY -lt $b[3] -and $_.H -ge 20 -and
      ($_.Name -match $script:RRMessagePattern -or $_.Name -match $script:RRDayPattern) })[0]
  if (-not $msg) { return $null }
  if ($msg.Name -match $script:RRDayPattern) { $script:RRDayNeeded = $true }
  $script:RRLastMessage = $msg.Name
  # A safe button with a text below it (Ok, Close, Cancel, ...), else the X above it. Buttons with text come
  # first: behind a box on the work order screen the catalog cards have unnamed buttons that look like the X.
  # Buttons that change data are never pressed here.
  $x = $null
  # The Continue of the open work order box is pressed only by its message rule (open-wo-info in
  # dialog-rules.json, exact text). Without the rule engine the old behaviour stays.
  if ($msg.Name -match $script:RRInfoContinue -and -not (Get-Command Invoke-RRDialogRule -ErrorAction SilentlyContinue)) {
    $x = @($ui | Where-Object { $_.Type -eq 'Button' -and $_.Name -and $_.Name.Trim() -eq 'Continue' -and [Math]::Abs($_.CX - $msg.CX) -le 420 -and $_.CY -gt $msg.CY -and $_.CY -lt $msg.CY + 200 })[0]
  }
  if (-not $x) {
    $x = @($ui | Where-Object { $_.Type -eq 'Button' -and $_.Name -and $_.Name.Trim() -match $script:RRSafeButtons -and [Math]::Abs($_.CX - $msg.CX) -le 420 -and $_.CY -gt $msg.CY -and $_.CY -lt $msg.CY + 260 } | Sort-Object CY)[0]
  }
  # The open work order box has no X: when its rule did not apply, an X search would hit the catalog behind it.
  $noX = ($msg.Name -match $script:RRInfoContinue -and (Get-Command Invoke-RRDialogRule -ErrorAction SilentlyContinue))
  if (-not $x -and -not $Named -and -not $noX) {
    # The X: an unnamed button up to 170 px above the text and right of its centre, the nearest one.
    $x = @(Select-RRUi $ui -Type Button -Region @($msg.CX, ($msg.CY - 170), ($msg.CX + 340), ($msg.CY - 10)) | Where-Object { -not $_.Name -and $_.W -le 70 -and $_.H -le 70 } | Sort-Object { $msg.CY - $_.CY })[0]
  }
  # The policy: the generic handler never presses a business button (Delete, Confirm, Continue, Yes, ...).
  if ($x -and $x.Name -and (Get-Command Get-RRButtonGroup -ErrorAction SilentlyContinue) -and (Get-RRButtonGroup $x.Name) -eq 'business') {
    Write-RRAutoLog "Message '$($msg.Name)': button '$($x.Name)' not pressed (business button, no message rule)"
    $x = $null
  }
  # Phase 2 step 2.1 (observe only): record the message, its class and the button really pressed.
  if (Get-Command Watch-RRHandledMessage -ErrorAction SilentlyContinue) { Watch-RRHandledMessage $ui $msg.Name $(if ($x) { [string]$x.Name } else { '' }) }
  if ($x) { Write-RRAutoLog "Close message: $($msg.Name)"; Invoke-RRClickAt $x.CX $x.CY 900 }
  else { Write-RRAutoLog "Message without a close button: $($msg.Name)"; if ($Named) { return $null } }
  return $msg.Name
}

# Closes Share Options with its back arrow. On 1.2.602 closing it (X or back arrow) made MAC1 report the
# document as shared via email.
# When MAC1 still reports "Shared successfully", the result panel is closed with Done and the fact is
# kept in $script:RRShared for the case notes.
$script:RRShared = @()
function Close-RRShareOptions {
  $t = Wait-RRUi -Name 'Share Options' -TimeoutSec 2 -Optional
  if (-not $t) { return }
  $back = Find-RRUi -Type Button -Region @(0, ($t.CY - 25), ($t.X - 2), ($t.CY + 25))
  $x = Find-RRUi -Type Button -Region @(($t.X + $t.W - 80), ($t.CY - 25), ($t.X + $t.W + 80), ($t.CY + 25))
  $btn = if ($back) { $back } else { $x }
  if (-not $btn) { throw 'The close button of Share Options was not found.' }
  Write-RRAutoLog $(if ($back) { 'Close Share Options (back arrow)' } else { 'Close Share Options (X)' })
  Invoke-RRClickAt $btn.CX $btn.CY 1200
  $shared = Wait-RRUi -Name 'Shared successfully' -TimeoutSec 12 -Optional
  if ($shared) {
    $how = @(Get-RRUi | Where-Object { $_.Type -eq 'Text' -and $_.Name -match 'shared via' })[0]
    $script:RRShared += "Closing Share Options without choosing an option showed 'Shared successfully' ($(if ($how) { $how.Name } else { 'no detail' }))."
    Write-RRAutoLog 'MAC1 showed Shared successfully after Share Options was closed.'
    $done = Find-RRUi -Name 'Done' -Type Button
    if ($done) { Invoke-RRClickAt $done.CX $done.CY 1200 }
  }
}
# Reads an amount shown as separate texts (currency sign, whole part, ".00") on the row of a label.
# -Right limits to texts right of the label start; returns [decimal] or $null.
function Read-RRAmount([string]$Label, $Region, [int]$Index = 0, [int]$Reach = 60) {
  $ui = Get-RRUi
  $labels = @(Select-RRUi $ui -Name $Label -Type Text -Region $Region)
  if ($labels.Count -le $Index) { return $null }
  $l = $labels[$Index]
  $parts = @($ui | Where-Object { $_.Type -eq 'Text' -and [Math]::Abs($_.CY - $l.CY) -le 9 -and $_.X -gt $l.X -and $_.X -le ($l.X + $l.W + $Reach) -and
      $_.Name -match '^[\d,]+$|^\.\d+$|^-$' } | Sort-Object X)
  if (-not $parts.Count) { return $null }
  # The decimals (a smaller '.99' raised above the line) can start just past the reach: take the part that
  # touches the last digits too.
  $last = $parts[-1]
  if ($last.Name -notmatch '^\.\d+$') {
    $dec = @($ui | Where-Object { $_.Type -eq 'Text' -and $_.Name -match '^\.\d+$' -and [Math]::Abs($_.CY - $l.CY) -le 12 -and $_.X -ge ($last.X + $last.W - 4) -and $_.X -le ($last.X + $last.W + 12) } | Sort-Object X)[0]
    if ($dec) { $parts = @($parts) + @($dec) }
  }
  $txt = (($parts | ForEach-Object { $_.Name }) -join '') -replace ',', ''
  $d = 0
  if ([decimal]::TryParse($txt, [System.Globalization.NumberStyles]::Number, [System.Globalization.CultureInfo]::InvariantCulture, [ref]$d)) { return $d }
  return $null
}

# Reads the dashboard Executive Summary and Cash Register figures (Overview tab).
function Read-RRDashboardFigures {
  $names = @('Inventory Value', 'Daily Sales (Incl. VAT)', 'Daily Net Sales (Excl. VAT)', 'Gross Profit (Excl. VAT)', 'Output VAT', 'Input VAT', 'Net VAT Payable',
             'Opening Cash Balance', 'Expected Cash Balance')
  $ui = Get-RRUi
  $fig = [ordered]@{}
  foreach ($n in $names) {
    $l = @($ui | Where-Object { $_.Type -eq 'Text' -and $_.Name.Trim() -ieq $n })[0]
    if (-not $l) { $fig[$n] = $null; continue }
    $parts = @($ui | Where-Object { $_.Type -eq 'Text' -and [Math]::Abs($_.CY - $l.CY) -le 9 -and $_.CX -gt $l.CX -and $_.Name -match '^[\d,]+$|^\.\d+$' } | Sort-Object X)
    $txt = (($parts | ForEach-Object { $_.Name }) -join '') -replace ',', ''
    $d = 0
    $fig[$n] = if ([decimal]::TryParse($txt, [System.Globalization.NumberStyles]::Number, [System.Globalization.CultureInfo]::InvariantCulture, [ref]$d)) { $d } else { $null }
  }
  $gm = @($ui | Where-Object { $_.Type -eq 'Text' -and $_.Name -match '^-?[\d.]+%$' -and $_.CX -gt 1500 })[0]
  $fig['Gross Margin'] = if ($gm) { $gm.Name } else { $null }
  return $fig
}

# A branch that works with a local database has Sync under System & Devices; an online branch has not.
# Returns $true (offline, Sync shown), $false (online) or $null (the menu could not be read). Leaves the menu open.
function Test-RRBranchOffline {
  Open-RRMenu
  $top = Find-RRUi -Name 'System & Devices' -Region $script:Drawer
  if (-not $top) { return $null }
  $sync = Find-RRMenuEntry $top 'Sync'
  if (-not $sync) {
    Invoke-RRClickAt $top.CX $top.CY 1200
    $top = Find-RRUi -Name 'System & Devices' -Region $script:Drawer
    if (-not $top) { return $null }
    $sync = Find-RRMenuEntry $top 'Sync'
    # Close the section again, so the menu looks as before.
    $about = Find-RRMenuEntry $top 'About'
    if ($about) { Invoke-RRClickAt $top.CX $top.CY 800 }
    elseif (-not $sync) { return $null }
  }
  return [bool]$sync
}

# Presses Sync (System & Devices) and waits for its result, up to TimeoutSec.
# Returns @{ ok = $true/$false/$null (no message); message }. The message box is closed and the dashboard shown.
function Invoke-RRMac1Sync([int]$TimeoutSec = 120) {
  Open-RRMenuItem 'System & Devices' 'Sync'
  $deadline = (Get-Date).AddSeconds($TimeoutSec)
  $res = @{ ok = $null; message = '' }
  while ((Get-Date) -lt $deadline) {
    Assert-RRNotStopped
    Start-Sleep -Seconds 2
    $b = Get-RRCenterBand 420 1500 220 840
    $texts = @(Get-RRUi | Where-Object { $_.Type -eq 'Text' -and $_.Name -and $_.H -ge 18 -and $_.CX -gt $b[0] -and $_.CX -lt $b[1] -and $_.CY -gt $b[2] -and $_.CY -lt $b[3] -and $_.Name -match $script:RRMessagePattern } | Sort-Object CY)
    if (-not $texts.Count) { continue }
    $res.message = (($texts | ForEach-Object { ($_.Name -replace '\s+', ' ').Trim() }) -join ' ')
    $res.ok = -not ($res.message -match '(error|failed|unable|cannot|can not|went wrong|try again|no internet|connection)')
    break
  }
  Write-RRAutoLog ("Sync: " + $(if ($null -eq $res.ok) { 'no message from MAC1' } elseif ($res.ok) { "done ($($res.message))" } else { "failed ($($res.message))" }))
  if (Get-Command Watch-RRSituation -ErrorAction SilentlyContinue) { Watch-RRSituation 'sync result' 'Menu > System & Devices > Sync' 'a Sync result message' $(if ($null -eq $res.ok) { 'no message read' } else { $res.message }) | Out-Null }
  Show-RRDashboard
  return $res
}

# Words of the messages MAC1 shows, the day-not-open texts, and the buttons that only close a message.
$script:RRMessagePattern = '(not allowed|is allowed|only one|Please|sure|error|failed|success|complete|saved|cannot|can not|must|required|invalid|unable|not available|unavailable|denied|permission|exceed|already|warning|no internet|connection|try again|went wrong|want to|print|update|new version|environment)'
$script:RRDayPattern = '(open the day|open a day|open day first|day is not open|day not open|day is closed|not opened|no (open|active) (working |business )?day|working day is not|business day is not|shift is not open|open (a|the) shift)'
$script:RRInfoContinue = '(already has an open work order)'
$script:RRSafeButtons = '^(Ok|OK|Close|Cancel|No|Later|Not now|Skip|Dismiss|Back)$'
$script:RRDayNeeded = $false
$script:RRLastMessage = $null
$script:RRLoginTried = 0

# Screens before the dashboard: the company cards (the card of the company in Settings is clicked) and
# the sign-in screen (the run stops: the tool does not know the password).
function Resolve-RRStartScreens {
  $ui = Get-RRUi
  if ((Test-RRDashboard) -or (Test-RRDashboardShell)) { return $false }
  # The sign-in screen: its title or its username switch, or a password field together with a Log In button.
  $title = @($ui | Where-Object { $_.Name -match '(?i)^\s*Login to MAC ?One|^\s*Login with username' }).Count
  $pwd = @($ui | Where-Object { $_.Type -eq 'Edit' -and $_.Name -match '(?i)password' }).Count
  $btn = @($ui | Where-Object { $_.Type -eq 'Button' -and $_.Name -match '(?i)^\s*(log ?in|sign ?in)\b' }).Count
  if ($title -or ($pwd -and $btn)) { Invoke-RRMac1Login; return $true }
  # The cases read the English screen texts: a MAC1 shown in Arabic cannot be driven.
  $arabic = @($ui | Where-Object { $_.Type -eq 'Text' -and $_.Name -match '[\u0600-\u06FF]{3,}' -and $_.Name -notmatch '[A-Za-z]' })
  if ($arabic.Count -ge 8 -and -not (Get-RRBackButton)) { throw 'RR-STOP: MAC1 is shown in Arabic. Switch MAC1 to English (Menu > System & Devices > App Setting), then run the automatic cases again.' }
  $company = [string]$script:Settings['companyLabel']
  if ($company) {
    # Company cards sit below the header; the company name in the dashboard header is not a card.
    # A card that does not open after 3 clicks is left alone, so the run moves on instead of looping.
    $card = @(Select-RRUi $ui -Name $company -Type Text | Where-Object { $_.CY -gt 160 } | Sort-Object CY)[0]
    if ($card -and $script:RRCompanyClicks -lt 3 -and -not (Get-RRBackButton) -and -not (Find-RRUi -Name 'Quick Access')) {
      $script:RRCompanyClicks++
      Write-RRAutoLog "Company cards: open $company"
      Invoke-RRClickAt $card.CX $card.CY 5000
      return $true
    }
  }
  return $false
}

# After MAC1 was started again: wait until its window has a real size and UI Automation can read it (a new
# MAC1 first shows a splash window; reading it too early gave 0 x 0 and E_UNEXPECTED on 2026-12-20).
function Wait-RRMac1Window([int]$TimeoutSec = 120) {
  $t0 = Get-Date; $last = ''
  while (((Get-Date) - $t0).TotalSeconds -lt $TimeoutSec) {
    Assert-RRNotStopped
    try {
      $p = Get-Process -Name ([string]$script:Settings['mac1Process']) -ErrorAction SilentlyContinue | Where-Object { $_.MainWindowHandle -ne [IntPtr]::Zero } | Select-Object -First 1
      if ($p) {
        $script:RRMac.proc = $p; $script:RRMac.pid = $p.Id; $script:RRMac.hwnd = $p.MainWindowHandle
        Show-RRMac1
        $scr = Test-RRScreenSize
        $n = @(Get-RRUi).Count
        if ([int]$scr.width -gt 0 -and $n -gt 5) { Write-RRAutoLog "MAC1 window is up ($($scr.width) x $($scr.height), $n elements) after $([int]((Get-Date) - $t0).TotalSeconds) s."; return }
        $last = "window $($scr.width) x $($scr.height), $n elements"
      } else { $last = 'no MAC1 window yet' }
    } catch { $last = $_.Exception.Message; if ($last -like 'RR-STOP:*') { throw } }
    Start-Sleep -Seconds 3
  }
  throw "MAC1 did not show a usable window within $TimeoutSec s ($last)."
}

# Puts MAC1 in a clean state after a case that did not finish: MAC1 running, no message or panel open,
# the dashboard shown, the business day open. Returns what it did, for the log.
function Resolve-RRScreen {
  $did = @()
  if (-not $script:RRMac.proc -or $script:RRMac.proc.HasExited -or (& { $script:RRMac.proc.Refresh(); $script:RRMac.proc.HasExited })) {
    $did += 'MAC1 was closed: started it again'
    $f = Find-RRMac1Exe ([string]$script:Settings['mac1Process']) ([string]$script:Settings['mac1Exe'])
    Connect-RRMac1 ([string]$script:Settings['mac1Process']) $f.path 180 ([string]$f.aumid) | Out-Null
    Wait-RRMac1Window
    $did += "MAC1 ready: $(Wait-RRMac1Ready 90)"
  }
  Show-RRMac1
  Show-RRDashboard
  if ($script:RRLastMessage) { $did += "message closed: $($script:RRLastMessage)" }
  $d = Ensure-RRDayOpen
  if ($d.opened) { $did += 'business day opened' }
  return ($did -join '; ')
}

# After MAC1 was started: waits until it shows the dashboard, the company cards or the sign-in screen.
function Wait-RRMac1Ready([int]$TimeoutSec = 90) {
  $deadline = (Get-Date).AddSeconds($TimeoutSec)
  while ((Get-Date) -lt $deadline) {
    Assert-RRNotStopped
    $ui = Get-RRUi
    if (@(Select-RRUi $ui -Name 'Executive Summary').Count) { return 'dashboard' }
    if (@($ui | Where-Object { ($_.Type -eq 'Edit' -and $_.Name -match '(?i)password|user ?name') -or $_.Name -match '(?i)^Login to MAC ?One|^\s*Login with username' }).Count) { return 'sign-in' }
    $company = [string]$script:Settings['companyLabel']
    if ($company -and @(Select-RRUi $ui -Name $company -Type Text).Count -and -not (Get-RRBackButton)) { return 'company cards' }
    if (Close-RRMessage) { continue }
    Start-Sleep -Seconds 2
  }
  return 'not ready'
}

# ---------------------------------------------------------------- sign-in screen
# The environment MAC1 shows next to its version on the sign-in screen, for example
# 'V (1.2.602) core (1.2.602) QA'. Returns @{ env; version; el } (env $null when not shown).
function Get-RRLoginEnv {
  $ui = Get-RRUi
  $v = @($ui | Where-Object { $_.Type -eq 'Text' -and $_.Name -match '(?i)^\s*V\s*\(\s*\d+\.\d+' })[0]
  if (-not $v) { return @{ env = $null; version = $null; el = $null } }
  $env = $null
  $m = [regex]::Match($v.Name, '(?i)core\s*\([^)]*\)\s*([A-Za-z][\w\-]*)\s*$')
  if (-not $m.Success) { $m = [regex]::Match($v.Name, '\)\s*([A-Za-z][\w\-]*)\s*$') }
  if ($m.Success) { $env = $m.Groups[1].Value }
  if (-not $env) {
    # The environment can be its own text right of the version.
    $e = @($ui | Where-Object { $_.Type -eq 'Text' -and [Math]::Abs($_.CY - $v.CY) -le 10 -and $_.X -gt $v.X -and $_.Name -match '^[A-Za-z][\w\-]{0,15}$' -and $_.Name -notmatch '(?i)help' } | Sort-Object X)[0]
    if ($e) { $env = $e.Name.Trim() }
  }
  $ver = [regex]::Match($v.Name, '\((\d+(\.\d+)+)\)').Groups[1].Value
  return @{ env = $env; version = $ver; el = $v }
}

# Puts the sign-in screen on the environment of Settings: five taps on the version change the environment;
# repeated until the expected one shows (or a list of environments opens and the expected one is picked).
function Set-RRLoginEnv([string]$Want) {
  if (-not $Want) { return }
  for ($round = 0; $round -lt 8; $round++) {
    $cur = Get-RRLoginEnv
    if (-not $cur.el) { Write-RRAutoLog 'The version and environment are not shown on the sign-in screen.'; return }
    if ($cur.env -and $cur.env -ieq $Want) { Write-RRAutoLog "Sign-in screen environment: $($cur.env) (MAC1 $($cur.version))."; return }
    $pick = @(Get-RRUi | Where-Object { $_.Name -and $_.Name.Trim() -ieq $Want -and $_.Type -in @('Text', 'Button', 'ListItem', 'RadioButton') -and [Math]::Abs($_.CY - $cur.el.CY) -gt 20 })[0]
    if ($pick) { Write-RRAutoLog "Environment list: choose $Want"; Invoke-RRClickAt $pick.CX $pick.CY 2000; Close-RRMessage | Out-Null; continue }
    Write-RRAutoLog "Sign-in screen shows environment '$($cur.env)', Settings say '$Want': tapping the version 5 times."
    for ($k = 0; $k -lt 5; $k++) { Invoke-RRClickAt $cur.el.CX $cur.el.CY 150 }
    Start-Sleep -Seconds 2
    Close-RRMessage | Out-Null
  }
  $last = Get-RRLoginEnv
  throw "RR-STOP: MAC1 could not be set to the $Want environment on the sign-in screen (it shows '$($last.env)'). Choose $Want by hand (tap the version 5 times), sign in, then run again."
}

# Signs in on the MAC1 sign-in screen with the MAC1 user of Settings (or of this run): checks the
# environment first, switches to 'Login with username/Email', fills user name and password, presses Log In.
function Invoke-RRMac1Login {
  $user = [string]$script:Settings['mac1User']
  $pass = Get-RRSqlPassword $script:Settings 'mac1PasswordEnc'
  Set-RRLoginEnv ([string]$script:Settings['environmentLabel'])
  if (-not $user -or -not $pass) { throw 'RR-STOP: MAC1 shows the sign-in screen and no MAC1 user was given. Start the automatic run again and enter the MAC1 user name and password.' }
  if ($script:RRLoginTried -ge 2) { throw 'RR-STOP: MAC1 still shows the sign-in screen after signing in twice. Check the MAC1 user name and password, then run again.' }
  $script:RRLoginTried++
  $ui = Get-RRUi
  $switch = @($ui | Where-Object { $_.Name -match '(?i)^\s*Login with username' })[0]
  if ($switch) { Write-RRAutoLog 'Click Login with username/Email'; Invoke-RRClickAt $switch.CX $switch.CY 1500; $ui = Get-RRUi }
  $edits = @($ui | Where-Object { $_.Type -eq 'Edit' } | Sort-Object CY)
  $pf = @($edits | Where-Object { $_.Name -match '(?i)password' })[0]
  $uf = @($edits | Where-Object { $_.Name -match '(?i)user|e-?mail|login' -and $_.Name -notmatch '(?i)password' })[0]
  if (-not $pf -and $edits.Count -ge 2) { $pf = $edits[-1] }
  if (-not $uf) { $uf = @($edits | Where-Object { -not $pf -or $_.CY -lt $pf.CY } | Sort-Object CY | Select-Object -Last 1)[0] }
  if (-not $uf -or -not $pf -or $uf.CY -eq $pf.CY) { throw 'The user name and password fields were not found on the sign-in screen (after Login with username/Email).' }
  Write-RRAutoLog "Sign in as $user"
  Invoke-RRClickAt $uf.CX $uf.CY 400; Send-RRKeys '^a'; Send-RRKeys '{BACKSPACE}'; Send-RRText $user
  Invoke-RRClickAt $pf.CX $pf.CY 400; Send-RRKeys '^a'; Send-RRKeys '{BACKSPACE}'; Send-RRText $pass
  $pass = $null
  $btn = @(Get-RRUi | Where-Object { $_.Type -eq 'Button' -and $_.Name -match '(?i)^\s*(log ?in|sign ?in)\b' -and $_.Name -notmatch '(?i)with' })[0]
  if ($btn) { Invoke-RRClickAt $btn.CX $btn.CY 1500 } else { Send-RRKeys '{ENTER}' }
  $deadline = (Get-Date).AddSeconds(40)
  while ((Get-Date) -lt $deadline) {
    Start-Sleep -Seconds 2
    $m = Close-RRMessage
    if ($m) { throw "RR-STOP: MAC1 did not accept the sign-in: $m" }
    if (-not @(Get-RRUi | Where-Object { $_.Name -match '(?i)^Login to MAC ?One' }).Count) { Write-RRAutoLog 'Signed in.'; return }
  }
  throw 'MAC1 still shows the sign-in screen 40 seconds after Log In.'
}