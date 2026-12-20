# Phase 2, steps 2.4 to 2.6: Wait and Verify, Business Action Guard, Recovery Engine.
#
# 2.4  One analysed second chance for a wait that did not find its element (Wait-RRUi in lib\Mac1.ps1):
#      a dialog in front is handled by Close-RRMessage (rules, then the safe generic handler), a busy screen is
#      waited for, lost focus is restored; then the same wait runs once more. Anything else fails as before.
#      A dialog of class error, validation, warning, confirmation or unknown closed this way marks the case:
#      it can no longer end Passed (Unexpected Behavior).
# 2.5  Guards around the business helpers (payment, part payment, return, void, Open Day, Sync, clear cart,
#      remove line). The helpers are not edited: the guard keeps the original function and wraps it with the
#      same name and parameters. A guard never repeats the action. When the original reports no result, the
#      guard looks on the screen whether the action happened (done, not done, unknown). Unknown is a data
#      risk: the case cannot pass, the rest of its flow is blocked, and two data risks stop the run.
# 2.6  Recovery budget (3 minutes per case, checked in Assert-RRNotStopped) and the counters of the run.
# No database call anywhere in this file (mode A probes use the screen too). Keep this file ASCII only.

$script:RROrig = @{}
$script:RRDataRisks = @()
$script:RRRecoveryDeadline = $null
$script:RRInSecondChance = $false
$script:RRLimits = @{ busyCapSec = 90; recoveryBudgetSec = 180; dataRiskStop = 2; mac1RestartPerRun = 3; secondChancePerCase = 6 }

function Initialize-RRLimits {
  foreach ($k in @('busyCapSec', 'recoveryBudgetSec', 'dataRiskStop', 'mac1RestartPerRun', 'secondChancePerCase')) {
    $v = [string]$script:Settings[$k]
    if ($v -match '^\d+$') { $script:RRLimits[$k] = [int]$v }
  }
}

# ---------------------------------------------------------------- 2.4 wait and verify
function Test-RRBusy($Ui) {
  $b = (Get-RRDialogRules).busy
  return [bool](@(@($Ui) | Where-Object { $_.Type -in @($b.types) -or ($_.Name -and @($b.names) -contains $_.Name.Trim()) }).Count)
}

# Called by Wait-RRUi (not -Optional) when the element was not found. Returns $true when the wait should run
# once more. Never presses a business button (Close-RRMessage follows the rules and the policy).
function Invoke-RRWaitSecondChance([string]$Label, [int]$TimeoutSec) {
  if ($script:RRInSecondChance -or -not $script:Cur) { return $false }
  if (-not $script:Cur.Contains('secondChances')) { $script:Cur['secondChances'] = 0 }
  if ($script:Cur.secondChances -ge $script:RRLimits.secondChancePerCase) { return $false }
  $script:RRInSecondChance = $true
  try {
    $s = Get-RRSituation $null $Label 'not found'
    $d = @($s.dialogs | Where-Object { $_.kind -eq 'dialog' })[0]
    switch ($s.situation) {
      { $_ -in @('Dialog', 'SessionMessage') } {
        $before = Save-RRIntelShot 'second-chance-dialog'
        $closed = Close-RRMessage
        $benign = ($d -and $d.class -in @('success', 'info'))
        if (-not $benign) {
          if (-not $script:Cur.Contains('unexpected')) { $script:Cur['unexpected'] = @() }
          $script:Cur.unexpected += "'$($d.text)' (class $($d.class)) while waiting for $Label"
        }
        $script:Cur.secondChances++
        Write-RRIntel 'second chance' "wait for $Label" (ConvertTo-RRObserved $s) "a dialog was in front: class $($d.class) ($($d.rule))" 'close it with the rules or the safe generic handler, then wait once more' $(if ($closed) { "closed '$closed'" } else { 'no button pressed' }) 'retry the wait' $d.confidence $(if ($benign) { 'Benign message.' } else { 'Unexpected Behavior: the case cannot end Passed.' }) -Evidence @($before) | Out-Null
        return [bool]$closed
      }
      'Busy' {
        $deadline = (Get-Date).AddSeconds($script:RRLimits.busyCapSec)
        $n = 0
        while ((Get-Date) -lt $deadline -and (Test-RRBusy (Get-RRUi))) { Assert-RRNotStopped; Start-Sleep -Seconds 1; $n++ }
        $script:Cur.secondChances++
        Write-RRIntel 'second chance' "wait for $Label" (ConvertTo-RRObserved $s) 'the screen was busy' "wait while busy (up to $($script:RRLimits.busyCapSec) s), then wait once more" "waited $n s" 'retry the wait' $s.confidence 'Loading indicator seen.' -Key "busy|$Label" | Out-Null
        return $true
      }
      'FocusLost' {
        $script:Cur.secondChances++
        Show-RRMac1
        Write-RRIntel 'second chance' "wait for $Label" (ConvertTo-RRObserved $s) 'another window was in front' 'bring MAC1 back, then wait once more' 'MAC1 brought to the front' 'retry the wait' $s.confidence 'Lost focus.' -Key "focus|$Label" | Out-Null
        return $true
      }
      default { return $false }
    }
  } catch {
    if ($_.Exception.Message -like 'RR-*') { throw }
    return $false
  } finally { $script:RRInSecondChance = $false }
}

# ---------------------------------------------------------------- 2.6 recovery budget
function Start-RRRecoveryBudget { $script:RRRecoveryDeadline = (Get-Date).AddSeconds($script:RRLimits.recoveryBudgetSec) }
function Stop-RRRecoveryBudget { $script:RRRecoveryDeadline = $null }
function Assert-RRRecoveryBudget {
  if ($script:RRRecoveryDeadline -and (Get-Date) -gt $script:RRRecoveryDeadline) {
    $script:RRRecoveryDeadline = $null
    throw "RR-BUDGET: the recovery took more than $($script:RRLimits.recoveryBudgetSec) seconds."
  }
}

# ---------------------------------------------------------------- 2.5 business action guard
function Add-RRDataRisk([string]$Action, [string]$Detail, [string]$WoNo = '') {
  $flow = ''
  if ($script:Cur) { $def = @(Get-RRAutoCases | Where-Object { $_.code -eq $script:Cur.code })[0]; if ($def) { $flow = [string]$def.flow } }
  $risk = [ordered]@{ at = (Get-Date).ToString('yyyy-MM-dd HH:mm:ss'); case = $(if ($script:Cur) { [string]$script:Cur.code } else { '' }); flow = $flow; action = $Action; detail = $Detail; wo = $WoNo }
  $script:RRDataRisks += $risk
  if ($script:Cur) { if (-not $script:Cur.Contains('dataRisk')) { $script:Cur['dataRisk'] = @() }; $script:Cur.dataRisk += "$Action`: $Detail" }
  Add-RRLog "DATA RISK: $Action - $Detail. Not repeated, to avoid a duplicate."
  Write-RRIntel 'data risk' $Action ([ordered]@{ wo = $WoNo; flow = $flow }) $Detail 'do not repeat; the case cannot pass; the rest of its flow is blocked' 'none' 'case isolated' 'High' 'The result of a business action could not be proven on the screen.' -Shot -Key "risk|$Action|$WoNo|$(Get-Date)" | Out-Null
}

# The guard around one business action: screenshot and record before, the original, screenshot and record
# after. $Probe gets the original's result and returns @{ state = 'done'|'notDone'|'unknown'|'reported'; note; result }.
function Invoke-RRGuarded([string]$Name, [string]$Action, [scriptblock]$Call, [scriptblock]$Probe) {
  $wo = ''; try { $wo = [string](Get-RRWoNumber) } catch { }
  $before = Save-RRIntelShot "before-$Name"
  Write-RRIntel 'business action' $Action ([ordered]@{ wo = $wo }) 'a business action starts' 'run it once (never repeated by the guard)' 'none' 'started' 'High' 'Evidence before the action.' -Evidence @($before) -Key "ba|$Name|$(Get-Date)" | Out-Null
  $err = $null; $r = $null
  try { $r = & $Call } catch { $err = $_ }
  $p = @{ state = 'reported'; note = ''; result = $r }
  if ($Probe) { try { $p = & $Probe $r $err $wo } catch { if ($_.Exception.Message -like 'RR-*') { throw }; $p = @{ state = 'unknown'; note = "the check failed: $($_.Exception.Message)"; result = $r } } }
  $after = Save-RRIntelShot "after-$Name"
  $cls = switch ($p.state) { 'done' { 'verified on the screen' } 'notDone' { 'not done (proven on the screen)' } 'unknown' { 'UNKNOWN' } default { 'as reported by the step' } }
  Write-RRIntel 'business action' $Action ([ordered]@{ wo = $wo; error = $(if ($err) { $err.Exception.Message } else { '' }) }) "result $cls$(if ($p.note) { ': ' + $p.note })" 'no repeat' 'none' $p.state $(if ($p.state -eq 'unknown') { 'Low' } else { 'High' }) 'Evidence after the action.' -Evidence @($after) -Key "ba2|$Name|$(Get-Date)" | Out-Null
  if ($p.state -eq 'unknown') { Add-RRDataRisk $Action $p.note $wo }
  if ($err) { throw $err }
  return $p.result
}

# Waits up to $Sec for a condition on the screen; returns the first truthy result of $Test.
function Wait-RRScreenFor([int]$Sec, [scriptblock]$Test) {
  $deadline = (Get-Date).AddSeconds($Sec)
  do { Assert-RRNotStopped; $v = & $Test; if ($v) { return $v }; Start-Sleep -Milliseconds 700 } while ((Get-Date) -lt $deadline)
  return $null
}

function Enable-RRBusinessGuards {
  foreach ($n in @('Confirm-RRPayment', 'Confirm-RRPartPayment', 'Invoke-RRFullReturn', 'Invoke-RRVoidWo', 'Open-RRDay', 'Invoke-RRMac1Sync', 'Clear-RRCart', 'Remove-RRCartLine', 'Complete-RRAutoRun')) {
    $c = Get-Command $n -CommandType Function -ErrorAction SilentlyContinue
    if ($c -and -not $script:RROrig.ContainsKey($n)) { $script:RROrig[$n] = $c.ScriptBlock }
  }

  if ($script:RROrig['Confirm-RRPayment']) {
    Set-Item -Path 'function:script:Confirm-RRPayment' -Value {
      $rem0 = $null; try { $rem0 = (Read-RRPaymentSummary).remaining } catch { }
      Invoke-RRGuarded 'payment' 'Confirm Payment' { & $script:RROrig['Confirm-RRPayment'] } {
        param($r, $err, $wo)
        if ($err -or $r.ok -or $r.message) { return @{ state = 'reported'; note = $(if ($r.ok) { 'Share Options shown' } elseif ($r.message) { "MAC1: $($r.message)" } else { '' }); result = $r } }
        # No Share Options and no message in 25 s: look again for 10 s before deciding.
        $late = Wait-RRScreenFor 10 { if (Find-RRUi -Name 'Share Options') { 'share' } elseif (Find-RRUi -Prefix 'The invoice was saved') { 'saved' } else { $null } }
        if ($late) { $r.ok = $true; $r.message = ''; return @{ state = 'done'; note = "MAC1 showed $late after the 25 s wait"; result = $r } }
        $still = (Find-RRUi -Name 'Confirm Payment' -Type Button) -and ((Get-RRWoNumber) -eq $wo)
        $rem1 = $null; try { $rem1 = (Read-RRPaymentSummary).remaining } catch { }
        if ($still -and $null -ne $rem0 -and $rem1 -eq $rem0) { $r.message = 'Confirm Payment showed nothing in 35 s; the payment screen is unchanged (not paid).'; return @{ state = 'notDone'; note = "same payment screen, Remaining $rem1"; result = $r } }
        $r.message = 'The result of Confirm Payment is unknown (no Share Options, no message, and the payment screen changed). It is not repeated, to avoid a second payment.'
        return @{ state = 'unknown'; note = "no Share Options, no message; payment screen shown: $([bool]$still), Remaining before $rem0, now $rem1"; result = $r }
      }
    }
  }

  if ($script:RROrig['Confirm-RRPartPayment']) {
    Set-Item -Path 'function:script:Confirm-RRPartPayment' -Value {
      $n0 = $null; try { $n0 = @(Get-RRPaymentLines).Count } catch { }
      Invoke-RRGuarded 'part-payment' 'Confirm Payment (part payment)' { & $script:RROrig['Confirm-RRPartPayment'] } {
        param($r, $err, $wo)
        if ($err -or $r.ok -or ($r.message -and $r.message -notlike 'Confirm Payment added no payment line*')) { return @{ state = 'reported'; note = $r.message; result = $r } }
        $late = Wait-RRScreenFor 8 { if (Find-RRUi -Name 'Share Options') { 'final' } elseif ($null -ne $n0 -and @(Get-RRPaymentLines).Count -gt $n0) { 'line' } else { $null } }
        if ($late) { $r.ok = $true; $r.final = ($late -eq 'final'); $r.message = ''; return @{ state = 'done'; note = "late: $late"; result = $r } }
        if ($null -ne $n0 -and @(Get-RRPaymentLines).Count -eq $n0 -and (Find-RRUi -Name 'Confirm Payment' -Type Button)) { return @{ state = 'notDone'; note = "payment lines still $n0"; result = $r } }
        $r.message = 'The result of the part payment is unknown. It is not repeated, to avoid a second payment line.'
        return @{ state = 'unknown'; note = 'payment lines could not be compared'; result = $r }
      }
    }
  }

  if ($script:RROrig['Invoke-RRFullReturn']) {
    Set-Item -Path 'function:script:Invoke-RRFullReturn' -Value {
      param([string]$InvoiceNo, [string]$Reason, [switch]$ListMethods)
      $a = @{ InvoiceNo = $InvoiceNo; Reason = $Reason; ListMethods = $ListMethods }
      Invoke-RRGuarded 'return' "Full Return of $InvoiceNo" { & $script:RROrig['Invoke-RRFullReturn'] @a } {
        param($r, $err, $wo)
        if ($err -or $r.ok -or $r.message -notlike '*did not show Return Completed*') { return @{ state = 'reported'; note = $r.message; result = $r } }
        $late = Wait-RRScreenFor 10 { Find-RRUi -Name 'Return Completed' -Type Text }
        if ($late) {
          Start-Sleep -Milliseconds 1500
          $rtn = Find-RRUi -Match '^RTN\s*-\s*[A-Z]+_\d+$' -Type Text
          $r.ok = $true; $r.message = ''; $r.rtnNo = $(if ($rtn) { $rtn.Name.Trim() } else { $null }); $r.amount = (Read-RRAmount 'Returned Amount' @(500, 300, 1420, 800) 0 450)
          return @{ state = 'done'; note = "Return Completed shown after the 25 s wait$(if ($r.rtnNo) { ': ' + $r.rtnNo })"; result = $r }
        }
        $r.message = "The result of the return of $InvoiceNo is unknown (Confirm Return was pressed, no Return Completed). It is not repeated, to avoid a second return."
        return @{ state = 'unknown'; note = 'Confirm Return pressed, no Return Completed in 35 s'; result = $r }
      }
    }
  }

  if ($script:RROrig['Invoke-RRVoidWo']) {
    Set-Item -Path 'function:script:Invoke-RRVoidWo' -Value {
      Invoke-RRGuarded 'void' 'Void work order' { & $script:RROrig['Invoke-RRVoidWo'] } {
        param($r, $err, $wo)
        if ($err) { return @{ state = 'reported'; note = $err.Exception.Message; result = $r } }
        if (Test-RRDashboard) { return @{ state = 'done'; note = 'MAC1 went back to the dashboard'; result = $r } }
        $now = ''; try { $now = [string](Get-RRWoNumber) } catch { }
        if ($wo -and $now -eq $wo) { return @{ state = 'unknown'; note = "the work order $wo is still on the screen after the void"; result = $r } }
        # Other work orders open in MAC1's tabs: after the void MAC1 shows the next one instead of the dashboard.
        if ($wo -and $now -and $now -ne $wo) { return @{ state = 'done'; note = "MAC1 left $wo and shows the next open work order $now"; result = $r } }
        return @{ state = 'unknown'; note = 'MAC1 did not go back to the dashboard after the void'; result = $r }
      }
    }
  }

  if ($script:RROrig['Open-RRDay']) {
    Set-Item -Path 'function:script:Open-RRDay' -Value {
      param([string]$StartCash)
      Invoke-RRGuarded 'open-day' 'Open Day' { & $script:RROrig['Open-RRDay'] $StartCash } {
        param($r, $err, $wo)
        if (-not $err) { return @{ state = 'reported'; note = $(if ($r.alreadyOpen) { 'MAC1 said the day is already open' } else { 'day opened' }); result = $r } }
        # The step failed: record what the dashboard shows; the error goes on unchanged (the day is never opened twice).
        $st = 'not read'; try { Show-RRDashboard; $st = Get-RRDayState } catch { if ($_.Exception.Message -like 'RR-*') { throw } }
        return @{ state = $(if ($st -eq 'open') { 'done' } elseif ($st -eq 'closed') { 'notDone' } else { 'unknown' }); note = "Open Day failed ($($err.Exception.Message)); the dashboard shows the day $st"; result = $r }
      }
    }
  }

  if ($script:RROrig['Invoke-RRMac1Sync']) {
    Set-Item -Path 'function:script:Invoke-RRMac1Sync' -Value {
      param([int]$TimeoutSec = 120)
      Invoke-RRGuarded 'sync' 'Sync (MAC1 menu)' { & $script:RROrig['Invoke-RRMac1Sync'] $TimeoutSec } {
        param($r, $err, $wo)
        # Sync is never repeated by the tool; a missing result is recorded as Not Verified, not as a data risk
        # (MAC1 sends its own data again on the next Sync).
        return @{ state = 'reported'; note = $(if ($err) { $err.Exception.Message } elseif ($null -eq $r.ok) { 'no Sync result read on the screen: Not Verified' } elseif ($r.ok) { "done: $($r.message)" } else { "failed: $($r.message)" }); result = $r }
      }
    }
  }

  if ($script:RROrig['Clear-RRCart']) {
    Set-Item -Path 'function:script:Clear-RRCart' -Value { Invoke-RRGuarded 'clear-cart' 'Clear cart' { & $script:RROrig['Clear-RRCart'] } $null }
  }
  if ($script:RROrig['Remove-RRCartLine']) {
    # The line name gets its own variable: inside Invoke-RRGuarded, $Name is the guard's own parameter
    # ('remove-line'), and the call block would pass that instead (seen live 2026-12-20, TC-WO-013).
    Set-Item -Path 'function:script:Remove-RRCartLine' -Value { param([string]$Name) $rrLineName = $Name; Invoke-RRGuarded 'remove-line' "Remove cart line $rrLineName" { & $script:RROrig['Remove-RRCartLine'] $rrLineName } $null }
  }

  if ($script:RROrig['Complete-RRAutoRun']) {
    Set-Item -Path 'function:script:Complete-RRAutoRun' -Value {
      # A work order with an uncertain payment or void is not paid or voided again at the end of the run.
      foreach ($k in @('payWo', 'visWo')) {
        $w = $script:Ctx[$k]
        if ($w -and @($script:RRDataRisks | Where-Object { $_.wo -eq $w }).Count) {
          Add-RRLog "The work order $w has an uncertain business action in this run: it is not paid or voided again. Check it in MAC1."
          Write-RRIntel 'end of run' 'Complete-RRAutoRun' ([ordered]@{ wo = $w }) 'data risk on this work order' 'skip the closing payment or void' 'skipped' 'skipped' 'High' 'No duplicate payment or void.' | Out-Null
          $script:Ctx[$k] = $null
        }
      }
      & $script:RROrig['Complete-RRAutoRun']
    }
  }
}
