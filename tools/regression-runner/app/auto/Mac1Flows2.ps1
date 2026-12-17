# More MAC1 steps, used by the automatic cases in Cases2.ps1 (written from the case steps and the
# Run 84 notes, to be confirmed on MAC1 at their first run). Keep this file ASCII only.

# The QA vehicles of Settings, first the one in use.
function Get-RRPlates {
  $list = @()
  foreach ($p in @(@($script:Ctx.plate) + @((Get-RRSet 'autoPlate' '5281DRB') -split '[,;\s]+') + @((Get-RRSet 'autoPlate2' '5282GZT') -split '[,;\s]+'))) {
    if ($p -and $list -notcontains $p) { $list += $p }
  }
  return $list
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
      return $wo
    }
    if ($AllowMine -and $script:Ctx.myWos -contains $wo.woNo) { $script:Ctx.plate = $pl; return $wo }
    $tried += "$pl has the open work order $($wo.woNo), not made by this run"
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
  } else { $script:Ctx.myWos += $wo.woNo }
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
    $b = @(Get-RRUi | Where-Object { $_.Type -eq 'Button' -and $_.Name -and ($Names -contains $_.Name.Trim()) -and $_.CX -gt 480 -and $_.CX -lt 1440 -and $_.CY -gt 250 -and $_.CY -lt 850 })[0]
    if ($b) { Write-RRAutoLog "Click '$($b.Name)'"; Invoke-RRClickAt $b.CX $b.CY 1500; return $b.Name }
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
  Invoke-RRClick -Name 'Clear cart' -Type Text -WaitMs 1500 | Out-Null
  Confirm-RRDialog | Out-Null
  if (-not (Wait-RRUi -Name 'There are no items added' -TimeoutSec 8 -Optional)) { throw 'The cart could not be cleared.' }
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
      if ($null -eq $ocr) { $ocr = @(Read-RROcr) }
      $l = @($ocr | Where-Object { $_.CY -ge ($e.Y - 30) -and $_.CY -le ($e.Y + $e.H + 4) -and $_.CX -ge ($e.X - 10) -and $_.CX -le ($e.X + $e.W) } | Sort-Object { [Math]::Abs($_.CY - $e.CY) })[0]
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
    Invoke-RRClickAt $f.El.CX $f.El.CY 350
    Send-RRKeys '^a'; Send-RRKeys '{BACKSPACE}'
    $v = [string]$Wanted[$k]
    if ($v) { if ($v -match '[^\x00-\x7F]') { Send-RRPaste $v } else { Send-RRText $v } }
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
    Start-Sleep -Milliseconds 600
  }
  return @{ ok = $false; final = $false; message = 'Confirm Payment added no payment line and showed no message.' }
}

# Credit Card: picks the card type and fills the card fields.
function Set-RRCreditCard([string]$Type, [string]$Number, [string]$Txn) {
  Select-RRPaymentMethod 'Credit Card'
  $t = Find-RRUi -Name $Type -Region @(590, 340, 1920, 800)
  if (-not $t) {
    $dd = @(Get-RRUi | Where-Object { ($_.Type -eq 'ComboBox') -or ($_.Type -eq 'Text' -and $_.Name -match '(Card Type|Select)') } | Where-Object { $_.CX -gt 590 -and $_.CY -gt 340 -and $_.CY -lt 800 })[0]
    if ($dd) { Invoke-RRClickAt $dd.CX $dd.CY 1200 }
    $t = Wait-RRUi -Name $Type -TimeoutSec 6 -Optional
  }
  if (-not $t) { throw "The card type '$Type' was not found on the Credit Card payment." }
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
    $t = Wait-RRUi -Name $Tab -TimeoutSec 8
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