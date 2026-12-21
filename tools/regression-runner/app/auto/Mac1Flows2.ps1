# More MAC1 steps, used by the automatic cases in Cases2.ps1 (written from the case steps and the
# Run 84 notes, to be confirmed on MAC1 at their first run). Keep this file ASCII only.

# The QA vehicles of Settings, first the one in use.
function Get-RRPlates {
  # The tool's own vehicle when it has one (2026-12-21): the team vehicles may belong to other customers on
  # another company, so they are not tried then.
  if ($script:Ctx.ownPlate) { return @([string]$script:Ctx.ownPlate) }
  $list = @()
  foreach ($p in @(@($script:Ctx.plate) + @((Get-RRSet 'autoPlate' '5281DRB') -split '[,;\s]+') + @((Get-RRSet 'autoPlate2' '5282GZT') -split '[,;\s]+'))) {
    if ($p -and $list -notcontains $p) { $list += $p }
  }
  return $list
}

# Work orders made by the tool, kept across runs in auto-wos.json of the Machine settings folder
# (%LOCALAPPDATA%\MAC1RegressionRunner, see Get-RRMachineFile): an open one found later on a QA
# vehicle (left by a stopped run) is voided so the vehicle can be used again. Others are never touched.
# The entries of the file. Windows PowerShell 5 can nest arrays in the file ({"value": [...], "Count": n});
# every object with a woNo is found at any depth, so an older file still reads.
function Read-RRToolWoList {
  $f = Get-RRMachineFile 'auto-wos.json'
  $out = New-Object System.Collections.ArrayList
  if (-not (Test-Path -LiteralPath $f)) { return ,$out }
  $raw = $null
  try { $raw = [System.IO.File]::ReadAllText($f) } catch { return ,$out }
  # Also older entries written as text ("@{woNo=...; plate=...}").
  foreach ($m in [regex]::Matches($raw, '"woNo"\s*:\s*"([^"]+)"\s*,\s*"plate"\s*:\s*"?([^",}]*)"?(?:\s*,\s*"run"\s*:\s*"?([^",}]*)"?)?(?:\s*,\s*"at"\s*:\s*"([^"]*)")?|@\{woNo=([^;]+);\s*plate=([^;]*);\s*run=([^;]*);\s*at=([^}]*)\}')) {
    $wo = if ($m.Groups[1].Success) { $m.Groups[1].Value } else { $m.Groups[5].Value }
    $pl = if ($m.Groups[1].Success) { $m.Groups[2].Value } else { $m.Groups[6].Value }
    $rn = if ($m.Groups[1].Success) { $m.Groups[3].Value } else { $m.Groups[7].Value }
    $at = if ($m.Groups[1].Success) { $m.Groups[4].Value } else { $m.Groups[8].Value }
    $wo = ($wo.Trim() -replace '\s*-\s*', ' - ')
    if (-not $wo) { continue }
    foreach ($e in @($out)) { if ($e.woNo -eq $wo) { $out.Remove($e) } }
    [void]$out.Add([pscustomobject]@{ woNo = $wo; plate = $pl.Trim(); run = $rn.Trim(); at = $at.Trim() })
  }
  return ,$out
}
function Get-RRToolWos { return @((Read-RRToolWoList) | ForEach-Object { [string]$_.woNo }) }
function Add-RRToolWo([string]$WoNo, [string]$Plate) {
  if (-not $WoNo) { return }
  $f = Get-RRMachineFile 'auto-wos.json'
  $fd = Split-Path -Parent $f
  if (-not (Test-Path -LiteralPath $fd)) { New-Item -ItemType Directory -Force -Path $fd | Out-Null }
  $WoNo = ($WoNo.Trim() -replace '\s*-\s*', ' - ')
  $list = Read-RRToolWoList
  foreach ($e in @($list)) { if ($e.woNo -eq $WoNo) { $list.Remove($e) } }
  [void]$list.Add([pscustomobject]@{ woNo = $WoNo; plate = $Plate; run = [string]$script:RunId; at = (Get-Date).ToString('yyyy-MM-dd HH:mm') })
  while ($list.Count -gt 300) { $list.RemoveAt(0) }
  # One flat array, written line by line (ConvertTo-Json of a whole array nests it on PowerShell 5).
  $lines = @($list | ForEach-Object { '  ' + (ConvertTo-Json -InputObject $_ -Compress) })
  try { [System.IO.File]::WriteAllText($f, "[`r`n" + ($lines -join ",`r`n") + "`r`n]`r`n", (New-Object System.Text.UTF8Encoding $false)) } catch { }
}

# After the first new work order of a run: does MAC1 data reach the QA database (Test-RRDbFresh in Run-Auto)?
function Test-RRWoReachesDb([string]$WoNo) {
  if (Get-Command Test-RRDbFresh -ErrorAction SilentlyContinue) { Test-RRDbFresh $WoNo }
}

# A new work order on the first QA vehicle that can take one. A vehicle that is not found, or that has an
# open work order this run did not make, is left untouched and the next vehicle is tried.
# -AllowMine: an open work order made by this run is reused (returned with reused = $true).
function Open-RRFreeWo([switch]$AllowMine) {
  if (-not $script:Ctx.myWos) { $script:Ctx.myWos = @() }
  $tried = @()
  foreach ($pl in (Get-RRPlates)) {
    Show-RRDashboard
    try { $wo = Open-RRWorkOrder $pl $script:Ctx.bay }
    catch {
      if ($_.Exception.Message -like 'RR-BLOCKED:*') { $tried += "$pl ($($_.Exception.Message.Substring(11).Trim()))"; Write-RRAutoLog "Vehicle $pl cannot be used; trying the next one."; continue }
      throw
    }
    if (-not $wo.reused) {
      if ($script:Ctx.plate -ne $pl) { Note "Vehicle $pl was used ($($tried -join '; '))."; $script:Ctx.plate = $pl }
      $script:Ctx.myWos += $wo.woNo
      Add-RRToolWo $wo.woNo $pl
      Test-RRWoReachesDb $wo.woNo
      return $wo
    }
    if ($AllowMine -and $script:Ctx.myWos -contains $wo.woNo) { $script:Ctx.plate = $pl; return $wo }
    # A work order the tool made and no later case of this run still uses (the cart of TC-WO-011, the payment
    # work order, the VIS work order): left by an earlier run or by a case of this run that did not finish.
    $mine = $script:Ctx.myWos -contains $wo.woNo
    $inUse = @($script:Ctx.cartWo, $script:Ctx.payWo, $script:Ctx.visWo) -contains $wo.woNo
    if ((Get-RRToolWos) -contains $wo.woNo -and -not $inUse) {
      # Void it, then open a new work order on the same vehicle.
      try {
        $who = if ($mine) { 'an earlier case of this run' } else { 'an earlier automatic run' }
        Write-RRAutoLog "Vehicle $pl has the open work order $($wo.woNo) left by $who`: voiding it."
        Invoke-RRVoidWo
        if ($script:Ctx.woNo -eq $wo.woNo) { $script:Ctx.woNo = $null }
        Note "Voided the work order $($wo.woNo) that $who left open on $pl."
        Show-RRDashboard
        $wo2 = Open-RRWorkOrder $pl $script:Ctx.bay
        if (-not $wo2.reused) {
          if ($script:Ctx.plate -ne $pl) { $script:Ctx.plate = $pl }
          $script:Ctx.myWos += $wo2.woNo
          Add-RRToolWo $wo2.woNo $pl
          Test-RRWoReachesDb $wo2.woNo
          return $wo2
        }
      } catch {
        if ($_.Exception.Message -like 'RR-STOP:*') { throw }
        Write-RRAutoLog "Could not void $($wo.woNo): $($_.Exception.Message)"
      }
    }
    $tried += "$pl has the open work order $($wo.woNo)$(if ($inUse) { ', still used by this run' } elseif (-not $mine) { ', not made by the tool' })"
    Write-RRAutoLog "Vehicle $pl has the open work order $($wo.woNo); it is left as it is and the next vehicle is tried."
    Show-RRDashboard
  }
  Block "No QA vehicle could take a new work order: $($tried -join '; '). Finish or void those work orders, or set other QA vehicles in Settings."
}

# A work order of this run. Without -Plate: the first free QA vehicle (a work order this run left open is
# reused with its cart cleared). With -Plate (a vehicle a case needs): its own open work order is reused
# only when this run made it; another open work order stops the case.
function Start-RRRunWo([string]$Plate) {
  if (-not $script:Ctx.myWos) { $script:Ctx.myWos = @() }
  if (-not $Plate -or $Plate -eq $script:Ctx.plate) {
    $wo = Open-RRFreeWo -AllowMine
    if ($wo.reused) { Clear-RRCart; Note "Reused the open work order $($wo.woNo) left by an earlier case of this run (cart cleared)." }
    return $wo
  }
  Show-RRDashboard
  $wo = Open-RRWorkOrder $Plate $script:Ctx.bay
  if ($wo.reused) {
    if ($script:Ctx.myWos -contains $wo.woNo) {
      Clear-RRCart
      Note "Reused the open work order $($wo.woNo) left by an earlier case of this run (cart cleared)."
    } else {
      Block "The vehicle $Plate already has an open work order ($($wo.woNo)) that this run did not make. Finish or void it in MAC1, or set another vehicle in Settings."
    }
  } else { $script:Ctx.myWos += $wo.woNo; Add-RRToolWo $wo.woNo $Plate; Test-RRWoReachesDb $wo.woNo }
  return $wo
}

# The cheapest item card of the catalog priced up to Max (incl. VAT) and not Out of Stock.
function Find-RRCheapCard([decimal]$Max) {
  $ui = Get-RRUi
  $best = $null
  foreach ($code in @($ui | Where-Object { $_.Type -eq 'Text' -and $_.CX -lt 1390 -and $_.CY -gt 250 -and $_.Name -match '^[A-Z]{2}_\d+' })) {
    $title = @($ui | Where-Object { $_.Type -eq 'Text' -and $_.Name -and [Math]::Abs($_.CX - $code.CX) -le 4 -and $_.CY -lt $code.CY -and $_.CY -gt $code.CY - 60 } | Sort-Object CY)[0]
    if (-not $title) { continue }
    $parts = @($ui | Where-Object { $_.Type -eq 'Text' -and $_.CY -gt $code.CY + 10 -and $_.CY -lt $code.CY + 40 -and $_.X -ge $code.X - 80 -and $_.X -lt $code.X + 100 -and $_.Name -match '^[\d,]+$|^\.\d+$' } | Sort-Object X)
    $price = ConvertTo-RRDecimal ((($parts | ForEach-Object { $_.Name }) -join '') -replace ',', '')
    $oos = @($ui | Where-Object { $_.Type -eq 'Text' -and $_.Name -eq 'Out of Stock' -and $_.CY -gt $code.CY -and $_.CY -lt $code.CY + 70 -and [Math]::Abs($_.X - $code.X) -le 60 }).Count
    if ($null -eq $price -or $price -le 0 -or $price -gt $Max -or $oos) { continue }
    if (-not $best -or $price -lt $best.Price) { $best = [pscustomobject]@{ Title = $title.Name.Trim(); Price = $price; El = $title } }
  }
  return $best
}
# Clicks a confirmation button of a MAC1 dialog (center of the window). Returns its name or $null.
function Confirm-RRDialog([string[]]$Names = @('Yes', 'Confirm', 'Ok', 'OK', 'Delete', 'Continue')) {
  for ($i = 0; $i -lt 6; $i++) {
    $band = Get-RRCenterBand 480 1440 250 850
    $inBand = @(Get-RRUi | Where-Object { $_.Type -eq 'Button' -and $_.Name -and $_.CX -gt $band[0] -and $_.CX -lt $band[1] -and $_.CY -gt $band[2] -and $_.CY -lt $band[3] })
    $b = $null
    foreach ($n in $Names) { $b = @($inBand | Where-Object { $_.Name.Trim() -ieq $n })[0]; if ($b) { break } }
    if (-not $b) {
      # A dialog whose action button has another text (for example 'Clear cart' next to 'Cancel'): the
      # button on the same row as Cancel or No.
      $cancel = @($inBand | Where-Object { $_.Name.Trim() -match '^(Cancel|No)$' })[0]
      if ($cancel) { $b = @($inBand | Where-Object { $_.Name.Trim() -notmatch '^(Cancel|No|Close)$' -and [Math]::Abs($_.CY - $cancel.CY) -le 15 } | Sort-Object { [Math]::Abs($_.CX - $cancel.CX) })[0] }
    }
    if ($b) { Write-RRAutoLog "Click '$($b.Name.Trim())'"; Invoke-RRClickAt $b.CX $b.CY 1500; return $b.Name.Trim() }
    Start-Sleep -Milliseconds 500
  }
  return $null
}

# The text of a message shown by MAC1 (box in the middle or bar at the bottom), without closing it.
function Get-RRMessageText {
  $m = @(Get-RRUi | Where-Object { $_.Type -eq 'Text' -and $_.Name -and $_.H -ge 14 -and (
        ($_.CX -gt 500 -and $_.CX -lt 1420 -and $_.CY -gt 300 -and $_.CY -lt 760 -and $_.H -ge 20) -or ($_.CY -gt 880 -and $_.CY -lt 960 -and $_.CX -lt 1400)) -and
      $_.Name -match '(not|error|failed|cannot|must|required|invalid|more than|allowed|already|exceed|please|only)' })[0]
  if ($m) { return $m.Name }
  return $null
}

function Clear-RRCart {
  if (Find-RRUi -Name 'There are no items added') { return }
  # The 'Clear cart' key under the cart (a text at the bottom right), then the dialog 'Are you sure you want
  # to clear all items from the cart?' with Cancel and Clear cart (a button).
  $key = @(Select-RRUi (Get-RRUi) -Name 'Clear cart' -Type Text | Sort-Object CY -Descending)[0]
  if (-not $key) { throw 'The Clear cart key was not found under the cart.' }
  Write-RRAutoLog 'Clear cart'
  Invoke-RRClickAt $key.CX $key.CY 1500
  $c = Confirm-RRDialog @('Clear cart', 'Yes', 'Confirm', 'Ok')
  if (-not $c) { throw 'The cart could not be cleared: the confirmation (Clear cart) did not appear.' }
  if (-not (Wait-RRUi -Name 'There are no items added' -TimeoutSec 8 -Optional)) { throw 'The cart could not be cleared: items are still in the cart after Clear cart was confirmed.' }
}

# Types text through the clipboard (for Arabic and other text the keyboard layout cannot send).
function Send-RRPaste([string]$Text) {
  Assert-RRMac1Front
  $old = $null
  try { $old = Get-Clipboard -Raw -ErrorAction Stop } catch { }
  Set-Clipboard -Value $Text
  Send-RRKeys '^v'
  Start-Sleep -Milliseconds 300
  if ($null -ne $old) { Set-Clipboard -Value $old }
}

# The detail fields of the payment screen with their label: the field name, or the placeholder read by OCR.
function Get-RRFieldEdits {
  $edits = @(Get-RRUi | Where-Object { $_.Type -eq 'Edit' -and $_.CX -gt 590 -and $_.CY -gt 340 -and $_.CY -lt 780 })
  $ocr = $null
  $out = @()
  foreach ($e in ($edits | Sort-Object CY, CX)) {
    $label = $e.Name
    if (-not $label) {
      if ($null -eq $ocr) { $ocr = (Read-RROcr).ToArray() }   # Read-RROcr returns its List as one object
      # The label: the small text above a filled field, or the placeholder inside an empty one. The value
      # typed in the field is never its label.
      $near = @($ocr | Where-Object { $_.CY -ge ($e.Y - 30) -and $_.CY -le ($e.Y + $e.H + 4) -and $_.CX -ge ($e.X - 10) -and $_.CX -le ($e.X + $e.W) -and
          -not ($e.Value -and $_.Text.Trim() -eq ([string]$e.Value).Trim()) })
      $l = @($near | Where-Object { $_.CY -lt ($e.CY - 6) } | Sort-Object { $e.CY - $_.CY })[0]
      if ($e.Value -and $l) { } elseif (-not $e.Value) { $l = @($near | Sort-Object { [Math]::Abs($_.CY - $e.CY) })[0] } else { $l = $null }
      if ($l) { $label = $l.Text }
    }
    $out += [pscustomobject]@{ Label = (($label -replace '\*', '') -replace '\s+', ' ').Trim(); El = $e }
  }
  return $out
}

# Fills payment detail fields by label (an ordered table label = value; a label can be a regex).
# An empty value clears the field. Returns @{ values (what MAC1 holds); els; labels (all seen) }.
function Set-RRFields($Wanted) {
  $map = @(Get-RRFieldEdits)
  $done = [ordered]@{}
  foreach ($k in $Wanted.Keys) {
    $f = @($map | Where-Object { $_.Label -like "$k*" })[0]
    if (-not $f) { $f = @($map | Where-Object { $_.Label -match $k })[0] }
    if (-not $f) { throw "The field '$k' was not found on the payment screen (fields seen: $((@($map | ForEach-Object { $_.Label }) -join ', '))." }
    if (-not (Clear-RREdit $f.El)) { throw "The field '$k' could not be emptied before typing." }
    $v = [string]$Wanted[$k]
    for ($try = 0; $try -lt 2 -and $v; $try++) {
      if ($v -match '[^\x00-\x7F]') { Send-RRPaste $v } else { Send-RRText $v }
      # Typing is sometimes lost (focus moved while MAC1 redraws): check the field and type again once.
      Start-Sleep -Milliseconds 300
      $now1 = @(Get-RRUi | Where-Object { $_.Type -eq 'Edit' -and [Math]::Abs($_.CX - $f.El.CX) -le 8 -and [Math]::Abs($_.CY - $f.El.CY) -le 8 })[0]
      # A number field shows the value formatted (11,218,051,004.00): compare its digits.
      $same = ([string]$now1.Value -eq $v) -or ($v -match '^\d+$' -and ((([string]$now1.Value) -replace '\.0+$', '') -replace '[^\d]', '') -eq $v)
      if (-not $now1 -or $same) { break }
      Write-RRAutoLog "The field '$k' shows '$($now1.Value)': typing again"
      Clear-RREdit $f.El | Out-Null
    }
    $done[$k] = $f.El
  }
  Start-Sleep -Milliseconds 500
  $now = @(Get-RRUi | Where-Object { $_.Type -eq 'Edit' -and $_.CX -gt 590 -and $_.CY -gt 340 -and $_.CY -lt 780 })
  $vals = [ordered]@{}
  foreach ($k in $done.Keys) {
    $el = $done[$k]
    $n = @($now | Where-Object { [Math]::Abs($_.CX - $el.CX) -le 6 -and [Math]::Abs($_.CY - $el.CY) -le 6 })[0]
    $vals[$k] = $(if ($n) { $n.Value } else { $null })
  }
  return @{ values = $vals; els = @($done.Values); labels = @($map | ForEach-Object { $_.Label }) }
}

function Read-RRPayAmount {
  $t = @(Get-RRUi | Where-Object { $_.Type -eq 'Text' -and $_.CX -gt 1380 -and $_.CY -gt 735 -and $_.CY -lt 780 -and $_.Name -match '^[\d,]+(\.\d+)?$' })[0]
  if ($t) { return (ConvertTo-RRDecimal $t.Name) }
  return $null
}

# Types an amount with the payment keypad (its backspace key is above the keypad, right).
function Set-RRPayAmount([decimal]$Amount) {
  $ui = Get-RRUi
  $back = @($ui | Where-Object { $_.Type -eq 'Button' -and -not $_.Name -and $_.CX -gt 1780 -and $_.CY -gt 730 -and $_.CY -lt 800 })[0]
  if (-not $back) { throw 'The backspace key of the payment keypad was not found.' }
  for ($i = 0; $i -lt 10; $i++) { Invoke-RRClickAt $back.CX $back.CY 100 }
  foreach ($ch in ($Amount.ToString('0.##', [System.Globalization.CultureInfo]::InvariantCulture)).ToCharArray()) {
    $k = @($ui | Where-Object { $_.Type -eq 'Button' -and $_.Name -eq [string]$ch -and $_.CX -gt 1380 -and $_.CY -gt 800 })[0]
    if (-not $k) { throw "Payment keypad key $ch was not found." }
    Invoke-RRClickAt $k.CX $k.CY 200
  }
  Start-Sleep -Milliseconds 400
  return (Read-RRPayAmount)
}

# Payment lines already added on the payment screen (left panel).
function Get-RRPaymentLines {
  $items = @(Get-RRUi | Where-Object { $_.Type -eq 'ListItem' -and $_.CX -lt 590 -and $_.CY -gt 470 })
  $ui = Get-RRUi
  return @($items | ForEach-Object {
      $li = $_
      $txt = (@($ui | Where-Object { $_.Type -eq 'Text' -and $_.Name -and [Math]::Abs($_.CY - $li.CY) -le ($li.H / 2) -and $_.CX -lt 590 } | Sort-Object X | ForEach-Object { $_.Name }) -join ' ')
      [pscustomobject]@{ El = $li; Text = $txt }
    })
}

# Presses Confirm Payment for a part of the amount: waits for a new payment line, Share Options or a message.
# The red texts MAC1 shows under payment detail fields (for example 'Holder mobile number is required').
function Get-RRFieldErrors {
  $e = @(Get-RRUi | Where-Object { $_.Type -eq 'Text' -and $_.Name -and $_.CX -gt 590 -and $_.CY -gt 340 -and $_.CY -lt 800 -and $_.H -le 20 -and
      $_.Name -match '(required|incorrect|invalid|not valid|must|digits|allowed|format)' } | ForEach-Object { $_.Name.Trim() } | Select-Object -Unique)
  return ($e -join '; ')
}

function Confirm-RRPartPayment {
  $before = @(Get-RRPaymentLines).Count
  Invoke-RRClick -Name 'Confirm Payment' -Type Button -WaitMs 1200 | Out-Null
  $deadline = (Get-Date).AddSeconds(15)
  while ((Get-Date) -lt $deadline) {
    Assert-RRNotStopped
    if (Find-RRUi -Name 'Share Options') { return @{ ok = $true; final = $true; message = '' } }
    $msg = Get-RRMessageText
    if ($msg) { return @{ ok = $false; final = $false; message = $msg } }
    if (@(Get-RRPaymentLines).Count -gt $before) { return @{ ok = $true; final = $false; message = '' } }
    $fe = Get-RRFieldErrors
    if ($fe) { return @{ ok = $false; final = $false; message = "Field error shown: $fe" } }
    Start-Sleep -Milliseconds 600
  }
  return @{ ok = $false; final = $false; message = 'Confirm Payment added no payment line and showed no message.' }
}

# Credit Card: picks the card type and fills the card fields.
function Set-RRCreditCard([string]$Type, [string]$Number, [string]$Txn) {
  Select-RRPaymentMethod 'Credit Card'
  # The Type field ('Type *', with an arrow) opens a side list on the left (Visa, MasterCard, Mada, ...):
  # the types are kept on the Portal (Credit Card Type List).
  $dd = @(Get-RRUi | Where-Object { ($_.Type -eq 'ComboBox') -or ($_.Type -eq 'Text' -and $_.Name -match '^\s*(Card Type|Type|Select)') } | Where-Object { $_.CX -gt 590 -and $_.CY -gt 340 -and $_.CY -lt 800 })[0]
  if (-not $dd) { throw 'The Type field was not found on the Credit Card payment.' }
  Invoke-RRClickAt $dd.CX $dd.CY 1500
  $t = Wait-RRUi -Name $Type -Type Text -Region @(0, 80, 580, 1032) -TimeoutSec 8 -Optional
  if (-not $t) {
    $seen = @(Get-RRUi | Where-Object { $_.Type -eq 'Text' -and $_.Name -and $_.CX -lt 580 -and $_.CY -gt 80 } | ForEach-Object { $_.Name.Trim() }) -join ', '
    $close = Find-RRUi -Type Button -Region @(330, 30, 480, 90)
    if ($close) { Invoke-RRClickAt $close.CX $close.CY 800 }
    throw "The card type '$Type' is not in the Type list of the Credit Card payment (list: $seen). Add it on the Portal (Credit Card Type List) and Sync MAC1, or use another type."
  }
  Write-RRAutoLog "Card type $Type"
  Invoke-RRClickAt $t.CX $t.CY 1000
  return (Set-RRFields ([ordered]@{ '(Card|Credit) Number' = $Number; 'Transaction' = $Txn }))
}

# Work order menu (three dots next to the WO number), then a tab and an action.
function Invoke-RRWoMenu([string]$Tab, [string]$Action) {
  $dots = Find-RRUi -Type Button -Region @(200, 40, 275, 100)
  if (-not $dots) { throw 'The work order menu (three dots next to the WO number) was not found.' }
  Write-RRAutoLog 'Open the work order menu'
  Invoke-RRClickAt $dots.CX $dots.CY 1800
  if ($Tab) {
    $t = Wait-RRUi -Name $Tab -TimeoutSec 8 -Optional
    if (-not $t) {
      # The first press is sometimes not taken: press the three dots again.
      Write-RRAutoLog 'The work order menu did not open: pressing again'
      Invoke-RRClickAt $dots.CX $dots.CY 2500
      $t = Wait-RRUi -Name $Tab -TimeoutSec 8
    }
    Invoke-RRClickAt $t.CX $t.CY 1200
  }
  if ($Action) {
    $a = Wait-RRUi -Name $Action -TimeoutSec 8
    Write-RRAutoLog "Work order menu: $Action"
    Invoke-RRClickAt $a.CX $a.CY 2000
  }
}

# Removes a cart line through its own menu (three dots on the line, Remove Item, Delete).
function Remove-RRCartLine([string]$Name) {
  $line = Get-RRCartLine $Name
  if (-not $line) { throw "Cart line $Name not found." }
  $dots = @(Get-RRUi | Where-Object { $_.Type -eq 'Button' -and $_.CX -gt 1860 -and [Math]::Abs($_.CY - $line.NameEl.CY) -le 12 })[0]
  if (-not $dots) { throw "The menu of the cart line $Name was not found." }
  Invoke-RRClickAt $dots.CX $dots.CY 1200
  Invoke-RRClick -Prefix 'Remove' -WaitMs 1200 | Out-Null
  Confirm-RRDialog | Out-Null
}

# Presses + or - on a cart line.
function Set-RRLineStep([string]$Name, [string]$Which) {
  $line = Get-RRCartLine $Name
  if (-not $line -or -not $line.QtyEl) { throw "Cart line $Name not found." }
  $btns = @(Get-RRUi | Where-Object { $_.Type -eq 'Button' -and -not $_.Name -and [Math]::Abs($_.CY - $line.QtyEl.CY) -le 10 -and $_.CX -gt 1780 -and $_.CX -lt 1915 } | Sort-Object CX)
  if ($btns.Count -lt 2) { throw "The + and - keys of the cart line $Name were not found." }
  $b = if ($Which -eq '+') { $btns[-1] } else { $btns[0] }
  Write-RRAutoLog "Cart line $Name $Which"
  Invoke-RRClickAt $b.CX $b.CY 1500
}

# Dashboard tab (Overview, Sales, WO info, Cash, Inventory).
function Open-RRDashTab([string]$Tab) {
  Show-RRDashboard
  $t = Find-RRUi -Name $Tab -Type Text -Region @(0, 175, 700, 215)
  if (-not $t) { throw "Dashboard tab $Tab not found." }
  Invoke-RRClickAt $t.CX $t.CY 2500
}

# A big number under a card title of the Overview (Invoices Today, Total Work Orders ...).
function Read-RRCardNumber([string]$Label) {
  $ui = Get-RRUi
  $l = @($ui | Where-Object { $_.Type -eq 'Text' -and $_.Name.Trim() -ieq $Label })[0]
  if (-not $l) { return $null }
  $n = @($ui | Where-Object { $_.Type -eq 'Text' -and [Math]::Abs($_.CX - $l.CX) -le 8 -and $_.CY -gt $l.CY + 12 -and $_.CY -lt $l.CY + 60 -and $_.Name -match '^[\d,]+$' })[0]
  if ($n) { return [pscustomobject]@{ Value = (ConvertTo-RRDecimal $n.Name); El = $n; LabelEl = $l } }
  return $null
}

# A count written in front of a word, for example '3 Pending' or '35 Out of stock'.
function Read-RRCountText([string]$Word) {
  $t = @(Get-RRUi | Where-Object { $_.Type -eq 'Text' -and $_.Name -match ('^\s*(\d+)\s+' + [regex]::Escape($Word)) })[0]
  if ($t) { return [pscustomobject]@{ Value = [int]([regex]::Match($t.Name, '^\s*(\d+)').Groups[1].Value); El = $t } }
  return $null
}

# The amount after a label on the same row (any distance to the right).
function Read-RRRowAmount([string]$Label, $Region) {
  return (Read-RRAmount $Label $Region 0 700)
}

# Reads Application version and Build number from Menu > System & Devices > About, then goes back.
function Read-RRMac1Version {
  Show-RRDashboard
  Open-RRMenuItem 'System & Devices' 'About'
  $l = Wait-RRUi -Name 'Application version' -Type Text -TimeoutSec 10 -Optional
  $ver = $null; $bn = $null
  if ($l) {
    $ui = Get-RRUi
    $v = @($ui | Where-Object { $_.Type -eq 'Text' -and [Math]::Abs($_.CX - $l.CX) -le 6 -and $_.CY -gt $l.CY + 8 -and $_.CY -lt $l.CY + 40 })[0]
    if ($v) { $ver = $v.Name.Trim() }
    $b = @($ui | Where-Object { $_.Type -eq 'Text' -and $_.Name -eq 'Build number' })[0]
    if ($b) { $bv = @($ui | Where-Object { $_.Type -eq 'Text' -and [Math]::Abs($_.CX - $b.CX) -le 6 -and $_.CY -gt $b.CY + 8 -and $_.CY -lt $b.CY + 40 })[0]; if ($bv) { $bn = $bv.Name.Trim() } }
  }
  Show-RRDashboard
  return @{ version = $ver; build = $bn }
}