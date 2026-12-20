# Phase 3.4: Smart Recovery Engine (exploration side; the automatic cases keep the Phase 2 recovery of
# Recovery.ps1, unchanged).
#
# Invoke-RRSmartRecovery reads the state first (Understand.ps1), names the cause, picks ONE strategy from a
# fixed table, runs it once, reads the state again and verifies the result: the expected screen, the header
# company and branch (Session.ps1). It never repeats a strategy on the same screen (same fingerprint), and
# it never presses anything but:
#   - the button of an exact message rule (dialog-rules.json), or the safe generic handler for a success or
#     info message (Close-RRMessage, Phase 2),
#   - the menu close button, the dashboard tabs and Back on dashboard screens (Show-RRDashboard),
#   - the catalog navigation of the dashboard (Enter-RRExploreScreen).
# It never signs in, never answers an unknown or a business dialog, never leaves a work order or a payment
# screen (that could lose or change a document), and never repeats a business action.
#
# Outcomes:
#   Recovered          the expected screen is back, the header matches the run
#   RecoveryFailed     a strategy ran but the result is not the expected screen
#   NotSafe            no strategy may run safely here (unknown or business dialog, business screen)
#   UnknownState       the screen could not be understood, nothing was pressed
#   NotResponding      MAC1 did not respond within the wait limit (busyCapSec)
#   SessionLost        sign-in or company screen, wrong company or branch, or MAC1 closed
# Every attempt is a record in the Execution Intelligence Log (event 'smart recovery') with screenshots
# before and after, and an entry of $script:RRRecoveries (saved in auto\explore.json). No database call.
# Keep this file ASCII only.

$script:RRRecoveries = @()
$script:RRRecoveryTried = @{}

# Screens where recovery may navigate (dashboard family and the menu over it).
$script:RRRecoverySafeScreens = @('Dashboard.Overview', 'Dashboard.Inventory', 'Dashboard.Sales', 'Dashboard.WOinfo', 'Dashboard.Cash', 'Dashboard.Other', 'Menu')
# Screens that hold a document or a sign-in: never left by recovery.
$script:RRRecoveryBusinessScreens = @('WorkOrder', 'Payment', 'Return', 'Invoice')

function Reset-RRSmartRecovery { $script:RRRecoveries = @(); $script:RRRecoveryTried = @{} }

# The cause of a state that needs recovery, and the strategy of the fixed table.
# Returns @{ cause; strategy; outcomeIfNone; confidence; detail }.
function Get-RRRecoveryPlan($State, [string]$Expected) {
  $sid = [string]$State.screen.id
  switch ($State.state) {
    'Closed' { return @{ cause = 'MAC1 is not running'; strategy = 'none'; outcomeIfNone = 'SessionLost'; confidence = 'High'; detail = 'the process ended; the engine never starts MAC1 during exploration' } }
    'NotResponding' { return @{ cause = 'MAC1 does not respond'; strategy = 'wait-responsive'; confidence = 'Medium'; detail = "wait up to $($script:RRLimits.busyCapSec) s, nothing pressed" } }
    'Loading' { return @{ cause = 'a loading state is shown'; strategy = 'wait-idle'; confidence = 'Medium'; detail = "wait while busy, up to $($script:RRLimits.busyCapSec) s" } }
    'Blocked' {
      $d = @($State.dialogs | Where-Object { $_.kind -eq 'dialog' })[0]
      if (-not $d) { return @{ cause = 'blocked without a readable message'; strategy = 'none'; outcomeIfNone = 'UnknownState'; confidence = 'Low'; detail = 'nothing pressed' } }
      if ($d.class -eq 'session') { return @{ cause = "session message '$($d.text)'"; strategy = 'none'; outcomeIfNone = 'SessionLost'; confidence = 'High'; detail = 'the engine never signs in' } }
      $rule = Get-RRMessageRule $d
      if ($rule) { return @{ cause = "message '$($d.text)' (class $($d.class))"; strategy = 'dialog-rule'; confidence = 'High'; detail = "exact message rule '$($rule.id)'" } }
      if ($d.class -in @('success', 'info')) { return @{ cause = "message '$($d.text)' (class $($d.class))"; strategy = 'dialog-safe'; confidence = 'High'; detail = 'safe generic handler (Ok, Close or the X; never a business button)' } }
      return @{ cause = "message '$($d.text)' of class $($d.class), with no rule"; strategy = 'none'; outcomeIfNone = 'NotSafe'; confidence = 'High'; detail = 'an unknown, error, confirmation or business message is never answered by the engine' }
    }
  }
  if ($sid -in @('SignIn', 'CompanyChoice')) { return @{ cause = "MAC1 shows $sid"; strategy = 'none'; outcomeIfNone = 'SessionLost'; confidence = 'High'; detail = 'the engine never signs in or chooses a company' } }
  if ($sid -in $script:RRRecoveryBusinessScreens) { return @{ cause = "MAC1 shows the business screen $sid"; strategy = 'none'; outcomeIfNone = 'NotSafe'; confidence = 'High'; detail = 'leaving it could lose or change a document; left for a person' } }
  if ($sid -eq 'Unknown') { return @{ cause = "the screen is not known ($($State.screen.evidence))"; strategy = 'none'; outcomeIfNone = 'UnknownState'; confidence = 'Medium'; detail = 'nothing is pressed on a screen the engine does not understand' } }
  if ($State.window -and $State.window.running -and -not $State.window.foreground) {
    if ($sid -in $script:RRRecoverySafeScreens) { return @{ cause = 'another window is in front'; strategy = 'focus'; confidence = 'High'; detail = 'bring MAC1 back, then check the screen' } }
  }
  if ($sid -eq 'Menu' -or $State.screen.overlay -eq 'Menu') { return @{ cause = 'the menu is open'; strategy = 'dashboard'; confidence = 'High'; detail = 'close the menu' } }
  if ($sid -in $script:RRRecoverySafeScreens) {
    if ($Expected -and $sid -ne $Expected) { return @{ cause = "MAC1 shows $sid instead of $Expected"; strategy = 'navigate'; confidence = $(if ($State.screen.verified) { 'High' } else { 'Medium' }); detail = 'dashboard, then the catalog tab of the expected screen' } }
    return @{ cause = 'no problem seen on the screen'; strategy = 'verify'; confidence = 'High'; detail = 'check only' }
  }
  return @{ cause = "MAC1 shows $sid, which recovery does not navigate from"; strategy = 'none'; outcomeIfNone = 'NotSafe'; confidence = 'Medium'; detail = 'not in the dashboard family' }
}

# Runs one strategy once. Returns a short text of what was done.
function Invoke-RRRecoveryStrategy([string]$Strategy, [string]$Expected) {
  switch ($Strategy) {
    'wait-responsive' {
      $deadline = (Get-Date).AddSeconds($script:RRLimits.busyCapSec); $n = 0
      while ((Get-Date) -lt $deadline) {
        Assert-RRNotStopped
        $p = $script:RRMac.proc; $ok = $false
        try { if ($p -and -not $p.HasExited) { $p.Refresh(); $ok = [bool]$p.Responding } } catch { }
        if ($ok) { break }
        Start-Sleep -Seconds 1; $n++
      }
      return "waited $n s for MAC1 to respond"
    }
    'wait-idle' {
      $deadline = (Get-Date).AddSeconds($script:RRLimits.busyCapSec); $n = 0
      while ((Get-Date) -lt $deadline -and (Test-RRBusy (Get-RRUi))) { Assert-RRNotStopped; Start-Sleep -Seconds 1; $n++ }
      return "waited $n s while busy"
    }
    { $_ -in @('dialog-rule', 'dialog-safe') } { $t = Close-RRMessage; return $(if ($t) { "closed '$t'" } else { 'no button pressed' }) }
    'focus' { Show-RRMac1; return 'MAC1 brought to the front' }
    'dashboard' { Show-RRDashboard; return 'back to the dashboard' }
    'navigate' {
      if ($Expected) { $st = Enter-RRExploreScreen $Expected; return "dashboard, then the tab of $Expected$(if ($st) { ' (MAC1 shows ' + $st.screen.id + ')' })" }
      Show-RRDashboard; return 'back to the dashboard'
    }
    default { return 'nothing done' }
  }
}

# One recovery. $Context: a short text (scenario or step); $Expected: the screen to come back to ('' = any
# dashboard screen). Returns the record @{ outcome; cause; strategy; ... }.
function Invoke-RRSmartRecovery([string]$Context, [string]$Expected = '', [string]$Why = '') {
  $sw = [Diagnostics.Stopwatch]::StartNew()
  $ui = Get-RRUi; $st = Get-RRAppState $ui
  $plan = Get-RRRecoveryPlan $st $Expected
  $rec = [ordered]@{ at = (Get-Date).ToString('yyyy-MM-dd HH:mm:ss'); context = $Context; why = $Why; expected = $Expected
    before = (ConvertTo-RRStateSummary $st); cause = $plan.cause; strategy = $plan.strategy; detail = $plan.detail; done = ''
    after = $null; outcome = ''; verified = $false; session = ''; confidence = $plan.confidence; evidenceBefore = ''; evidenceAfter = ''; ms = 0; repeatRefused = $false }
  $rec.evidenceBefore = Save-RRIntelShot 'recovery-before'
  # No blind retry: the same strategy on the same screen fingerprint runs once per session.
  $tryKey = "$($plan.strategy)|$($st.fingerprint)|$Expected"
  if ($plan.strategy -notin @('none', 'verify') -and $script:RRRecoveryTried.ContainsKey($tryKey)) {
    $rec.repeatRefused = $true; $rec.outcome = 'RecoveryFailed'; $rec.done = 'not run again: the same strategy already ran on this screen in this session'
  } elseif ($plan.strategy -eq 'none') {
    $rec.outcome = $plan.outcomeIfNone; $rec.done = 'nothing pressed'
  } else {
    $script:RRRecoveryTried[$tryKey] = (Get-Date)
    try { $rec.done = Invoke-RRRecoveryStrategy $plan.strategy $Expected }
    catch { if ($_.Exception.Message -like 'RR-*') { throw }; $rec.done = "the strategy failed: $($_.Exception.Message)" }
    # One follow-up step, never the same strategy twice: after a message, a wait or the focus, MAC1 may be idle
    # on another dashboard screen; the catalog navigation then brings it to the expected screen.
    if ($Expected -and $plan.strategy -ne 'navigate') {
      $mid = Get-RRAppState
      $navKey = "navigate|$($mid.fingerprint)|$Expected"
      if ($mid.state -eq 'Idle' -and $mid.screen.id -in $script:RRRecoverySafeScreens -and $mid.screen.id -ne $Expected -and -not $script:RRRecoveryTried.ContainsKey($navKey)) {
        $script:RRRecoveryTried[$navKey] = (Get-Date)
        try { $rec.done += '; then ' + (Invoke-RRRecoveryStrategy 'navigate' $Expected); $rec.strategy = "$($plan.strategy)+navigate" }
        catch { if ($_.Exception.Message -like 'RR-*') { throw }; $rec.done += "; the navigation failed: $($_.Exception.Message)" }
      }
    }
  }
  # Verify: read again; the expected screen and the header context.
  $ui2 = Get-RRUi; $st2 = Get-RRAppState $ui2
  $rec.after = ConvertTo-RRStateSummary $st2
  if (-not $rec.outcome) {
    if ($st2.state -eq 'Closed') { $rec.outcome = 'SessionLost' }
    elseif ($st2.state -eq 'NotResponding') { $rec.outcome = 'NotResponding' }
    elseif ($st2.screen.id -in @('SignIn', 'CompanyChoice')) { $rec.outcome = 'SessionLost' }
    else {
      $want = if ($Expected) { $st2.screen.id -eq $Expected } else { $st2.screen.id -like 'Dashboard.*' -and $st2.screen.id -ne 'Dashboard.Other' }
      if ($st2.state -eq 'Idle' -and $want) {
        # Company and branch must still be those of the run (header only: the menu is not opened here).
        $sc = $null; try { $sc = Test-RRSession } catch { if ($_.Exception.Message -like 'RR-*') { throw } }
        $rec.session = if ($sc) { "$($sc.state): $($sc.reason)" } else { 'not checked' }
        if ($sc -and $sc.state -eq 'WrongContext') { $rec.outcome = 'SessionLost' }
        elseif ($sc -and $sc.state -eq 'Authenticated') { $rec.outcome = 'Recovered'; $rec.verified = $true }
        else { $rec.outcome = 'RecoveryFailed'; $rec.done += '; the header context could not be proven' }
      } else { $rec.outcome = 'RecoveryFailed' }
    }
  }
  $rec.evidenceAfter = Save-RRIntelShot 'recovery-after'
  $rec.ms = $sw.ElapsedMilliseconds
  $script:RRRecoveries += $rec
  $conf = if ($rec.outcome -eq 'Recovered') { 'High' } elseif ($rec.outcome -in @('NotSafe', 'SessionLost')) { 'High' } else { $plan.confidence }
  $null = Write-RRIntel 'smart recovery' $Context (ConvertTo-RRStateSummary $st) "cause: $($plan.cause)$(if ($Why) { ' (' + $Why + ')' })" "strategy $($plan.strategy): $($plan.detail)" $rec.done $rec.outcome $conf "after: $($st2.screen.id) ($($st2.state))$(if ($rec.session) { '; session ' + $rec.session })" -Evidence @($rec.evidenceBefore, $rec.evidenceAfter) -Key "rec|$Context|$(Get-Date)"
  return $rec
}

# What the exploration does after a recovery:
#   continue  the scenario's screen is back; the next scenario may run
#   isolate   this screen's remaining scenarios stop; independent screens run only because MAC1 is
#             proven to be on a dashboard screen, idle, with the run's company and branch
#   stop      the session ends (MAC1 not responding, session or context lost, or MAC1 left on a screen
#             that recovery may not leave: an independent scenario would need it to navigate)
function Get-RRRecoveryConsequence($Rec) {
  if ($Rec.outcome -eq 'Recovered') { return 'continue' }
  if ($Rec.outcome -in @('NotResponding', 'SessionLost')) { return 'stop' }
  if (Test-RRSafeToContinue) { return 'isolate' }
  return 'stop'
}

# MAC1 is on a dashboard screen (not Dashboard.Other), idle, header of the run: safe for an independent scenario.
function Test-RRSafeToContinue {
  $st = Get-RRAppState
  if ($st.state -ne 'Idle' -or $st.screen.id -notlike 'Dashboard.*' -or $st.screen.id -eq 'Dashboard.Other') { return $false }
  $sc = $null; try { $sc = Test-RRSession } catch { if ($_.Exception.Message -like 'RR-*') { throw }; return $false }
  return ($sc -and $sc.state -eq 'Authenticated')
}
