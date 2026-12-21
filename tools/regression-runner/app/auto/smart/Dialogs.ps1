# Phase 2, step 2.2: message-specific dialog actions.
# The engine acts ONLY on a dialog that matches a rule of app\data\dialog-rules.json "messageRules": the exact
# text (or its fixed start) and the one button that rule names. Every action has a screenshot before and
# after, a check that the dialog went away and, when the rule says so, that MAC1 shows the expected screen.
# Any other dialog is left to the existing handler (Close-RRMessage), which never presses a business button.
# Keep this file ASCII only.

$script:RRDialogTries = @{}   # rule id + text -> @{ n; at } (at most 2 tries in 60 s for the same dialog)

function Get-RRMessageRule($Dialog) {
  $t = ([string]$Dialog.text -replace '\s+', ' ').Trim()
  foreach ($r in @((Get-RRDialogRules).messageRules)) {
    if ($r.enabled -eq $false) { continue }
    if ($r.exact -and $t -ceq $r.exact) { return $r }
    if ($r.startsWith -and $t.StartsWith($r.startsWith, [StringComparison]::Ordinal)) { return $r }
  }
  return $null
}

# The button the rule names, inside the dialog: an exact name, or 'X' for the unnamed close button above.
function Find-RRRuleButton($Dialog, $Rule) {
  $want = [string]$Rule.button
  foreach ($b in @($Dialog.buttons)) {
    if ($want -eq 'X' -and -not $b.name) { return $b }
    if ($want -ne 'X' -and $b.name -ceq $want) { return $b }
  }
  return $null
}

# Applies the rule of the first matching dialog on $Ui. Returns $null when no rule applies, else
# @{ text; rule; button; verified; result }.
function Invoke-RRDialogRule($Ui) {
  $dlg = @(Get-RRDialogs $Ui | Where-Object { $_.kind -eq 'dialog' })
  foreach ($d in $dlg) {
    $rule = Get-RRMessageRule $d
    if (-not $rule) { continue }
    $key = "$($rule.id)|$($d.text)"
    $tr = $script:RRDialogTries[$key]
    if ($tr -and ((Get-Date) - $tr.at).TotalSeconds -lt 60 -and $tr.n -ge 2) {
      Write-RRIntel 'rule not applied' "rule $($rule.id)" ([ordered]@{ text = $d.text }) "the same dialog came back after 2 tries" 'leave it to the existing handler' 'none' 'skipped' 'High' "Rule $($rule.id) was applied twice in 60 s and the dialog is still there." -Key "skip|$key" | Out-Null
      return $null
    }
    $btn = Find-RRRuleButton $d $rule
    if (-not $btn) {
      Write-RRIntel 'rule not applied' "rule $($rule.id)" ([ordered]@{ text = $d.text; buttons = @($d.buttons | ForEach-Object { $_.name }) }) "the button '$($rule.button)' of the rule is not in this dialog" 'no action' 'none' 'skipped' 'High' "Rule $($rule.id) matched the text but its button is missing: nothing pressed." -Shot -Key "nobtn|$key" | Out-Null
      return $null
    }
    $script:RRDialogTries[$key] = @{ n = $(if ($tr -and ((Get-Date) - $tr.at).TotalSeconds -lt 60) { $tr.n + 1 } else { 1 }); at = (Get-Date) }
    $before = Save-RRIntelShot "before-$($rule.id)"
    $script:RRLastRuleId = [string]$rule.id
    Write-RRAutoLog "Message rule $($rule.id): press '$($rule.button)' on '$($d.text)'"
    Invoke-RRClickAt $btn.CX $btn.CY 900
    # Verify: the dialog text is gone (up to 4 s), then the expected screen when the rule names one.
    $gone = $false; $ui2 = $null
    $deadline = (Get-Date).AddSeconds(4)
    while ((Get-Date) -lt $deadline) {
      $ui2 = Get-RRUi
      $still = @(Get-RRDialogs $ui2 | Where-Object { $_.kind -eq 'dialog' -and $_.text -eq $d.text }).Count
      if (-not $still) { $gone = $true; break }
      Start-Sleep -Milliseconds 400
    }
    $screenOk = $true; $screenNow = ''
    if ($gone -and $rule.expectScreen) {
      $screenOk = $false
      $deadline = (Get-Date).AddSeconds(8)
      while ((Get-Date) -lt $deadline) {
        $sn = Get-RRScreenName $ui2
        $screenNow = $sn.screen
        if ($sn.screen -like "$($rule.expectScreen)*") { $screenOk = $true; break }
        Start-Sleep -Milliseconds 500
        $ui2 = Get-RRUi
      }
    }
    $after = Save-RRIntelShot "after-$($rule.id)"
    $verified = ($gone -and $screenOk)
    $res = if (-not $gone) { 'dialog still shown' } elseif (-not $screenOk) { "dialog gone, but MAC1 shows $screenNow, not $($rule.expectScreen)" } else { 'dialog gone' + $(if ($rule.expectScreen) { ", $($rule.expectScreen) shown" } else { '' }) }
    Write-RRIntel 'message rule' "rule $($rule.id): press '$($rule.button)'" ([ordered]@{ text = $d.text; class = $d.class; buttons = @($d.buttons | ForEach-Object { "$($_.name) [$($_.group)]" }) }) "rule $($rule.id) ($($rule.source))" "press '$($rule.button)' (message-specific permission)" "pressed '$($rule.button)'" $res $(if ($verified) { 'High' } else { 'Medium' }) "The text matches rule $($rule.id) exactly." -Evidence @($before, $after) | Out-Null
    return @{ text = $d.text; rule = $rule.id; button = $rule.button; verified = $verified; result = $res }
  }
  return $null
}
