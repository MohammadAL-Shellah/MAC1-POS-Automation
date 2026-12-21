# MAC1 business flows used by the automatic cases: open the day, open a work order, add items, pay,
# return an invoice. Each function finds what it clicks by its text on the screen. Keep this file ASCII only.

function Get-RRSet([string]$Key, [string]$Default) {
  $v = [string]$script:Settings[$Key]
  if ($v) { return $v.Trim() }
  return $Default
}

# ---------------------------------------------------------------- day
# The business day as the dashboard Cash Register shows it: 'open' (an opening date is shown), 'closed'
# ('--'), or 'unknown' (the card was not found). Opens the Overview tab first when needed.
function Get-RRDayState {
  $l = Find-RRUi -Name 'Opening Date and Time' -Type Text
  if (-not $l) {
    $ov = Find-RRUi -Name 'Overview' -Type Text
    if ($ov) { Invoke-RRClickAt $ov.CX $ov.CY 1500; $l = Find-RRUi -Name 'Opening Date and Time' -Type Text }
  }
  if (-not $l) { return 'unknown' }
  $tol = [Math]::Max(12, $l.H)
  $vals = @(Get-RRUi | Where-Object { $_.Type -eq 'Text' -and $_.Name -and [Math]::Abs($_.CY - $l.CY) -le $tol -and $_.X -ge ($l.X + 10) -and $_.Name.Trim() -ne $l.Name.Trim() } | ForEach-Object { $_.Name.Trim() })
  if (@($vals | Where-Object { $_ -match '\d{1,4}[/\-.]\d{1,2}[/\-.]\d{1,4}|\d{1,2}:\d{2}' }).Count) { return 'open' }
  if (@($vals | Where-Object { $_ -match '^-+$' }).Count) { return 'closed' }
  return 'unknown'
}

# Returns the dashboard Opening Date and Time text ('--' when no day is open).
function Get-RRDayOpening {
  $l = Find-RRUi -Name 'Opening Date and Time' -Type Text
  if (-not $l) { return $null }
  $tol = [Math]::Max(12, $l.H)
  $v = @(Get-RRUi | Where-Object { $_.Type -eq 'Text' -and [Math]::Abs($_.CY - $l.CY) -le $tol -and $_.X -ge ($l.X + 10) -and $_.Name -and $_.Name.Trim() -ne $l.Name.Trim() } | Sort-Object { -$_.X })[0]
  if ($v) { return $v.Name.Trim() }
  return $null
}

function Test-RRDayOpen { return ((Get-RRDayState) -eq 'open') }

# Opens the business day with the given start cash (from the menu, or from the Open Day screen when it
# is already shown). Returns @{ note; typed; alreadyOpen }.
function Open-RRDay([string]$StartCash) {
  $note = ''
  if (-not (Find-RRUi -Name 'Start Cash Balance')) {
    Open-RRMenu
    $qa = Wait-RRUi -Name 'Quick Access'
    $item = @(Select-RRUi (Get-RRUi) -Name 'Open Day' -Type Text -Region @(0, $qa.CY, 380, 1040) | Sort-Object CY)[0]
    if (-not $item) { throw 'Open Day was not found in the menu.' }
    Write-RRAutoLog 'Menu: Open Day'
    Invoke-RRClickAt $item.CX $item.CY 2500
  }
  $deadline = (Get-Date).AddSeconds(20)
  $label = $null
  while ((Get-Date) -lt $deadline) {
    Assert-RRNotStopped
    $label = Find-RRUi -Name 'Start Cash Balance'
    if ($label) { break }
    if (Find-RRUi -Prefix 'Previous Day Not Closed') {
      # Closing an earlier day needs a manager decision (and a PIN); the run only continues without closing it.
      $note = 'MAC1 said: Previous Day Not Closed; the automatic run chose Continue without closing.'
      Invoke-RRClick -Name 'Continue without closing' -Type Button -WaitMs 2500 | Out-Null
      continue
    }
    $msg = Close-RRMessage
    if ($msg) {
      if ($msg -match '(?i)already|is open|opened') { Show-RRDashboard; return @{ note = "MAC1 said: $msg"; typed = $null; alreadyOpen = $true } }
      throw "MAC1 did not open the day: $msg"
    }
    Start-Sleep -Milliseconds 700
  }
  if (-not $label) { throw 'The Open Day screen (Start Cash Balance) did not open.' }
  Invoke-RRClickAt $label.CX $label.CY 400
  Set-RRKeypadValue $StartCash @(($label.X), ($label.CY + 60), 1920, 1040)
  $shown = Read-RRFieldAmount $label
  Invoke-RRClick -Name 'Open shift' -Type Button -WaitMs 4000 | Out-Null
  $msg = Close-RRMessage
  if ($msg -and $msg -notmatch '(?i)success|opened') { throw "MAC1 did not open the day: $msg" }
  for ($i = 0; $i -lt 15 -and -not (Test-RRDashboard); $i++) { Start-Sleep -Seconds 1 }
  $script:RRDayNeeded = $false
  return @{ note = $note; typed = $shown; alreadyOpen = $false }
}

# Makes sure a business day is open: opens it with the start cash of Settings when the dashboard shows no
# open day, or when MAC1 said the day is not open. Returns @{ opened; note }.
function Ensure-RRDayOpen {
  if (Find-RRUi -Name 'Start Cash Balance') { $r = Open-RRDay (Get-RRSet 'autoOpeningCash' '500'); return @{ opened = $true; note = $r.note } }
  Show-RRDashboard
  $state = Get-RRDayState
  if ($state -eq 'open' -and -not $script:RRDayNeeded) { return @{ opened = $false; note = '' } }
  # Not sure (the card was not read): do not open a second day; MAC1's own 'open the day' message, if it comes, opens it then.
  if ($state -eq 'unknown' -and -not $script:RRDayNeeded) { Write-RRAutoLog 'The business day state could not be read on the dashboard; continuing (the day is opened if MAC1 asks for it).'; return @{ opened = $false; note = '' } }
  Write-RRAutoLog "The business day is not open (dashboard: $state$(if ($script:RRDayNeeded) { ', MAC1 asked to open the day' })): opening it."
  $r = Open-RRDay (Get-RRSet 'autoOpeningCash' '500')
  $script:RRDayNeeded = $false
  Show-RRDashboard
  $after = Get-RRDayState
  if ($after -eq 'closed') { throw 'MAC1 still shows no open business day after Open Day.' }
  $txt = if ($r.alreadyOpen) { "MAC1 reported the day as already open ($($r.note))." } else { "The business day was not open; the automatic run opened it with start cash $(Get-RRSet 'autoOpeningCash' '500'). $($r.note)" }
  $script:Ctx.dayNote = $txt
  Add-RRLog $txt
  return @{ opened = (-not $r.alreadyOpen); note = $txt }
}
# The amount shown under a field label (for example Start Cash Balance): whole part and decimals.
function Read-RRFieldAmount($Label) {
  $parts = @(Get-RRUi | Where-Object { $_.Type -eq 'Text' -and $_.CY -gt $Label.CY + 15 -and $_.CY -lt $Label.CY + 90 -and $_.X -ge $Label.X - 40 -and $_.X -lt $Label.X + 300 -and
      $_.Name -match '^[\d,]+$|^\.\d+$' } | Sort-Object X)
  $txt = (($parts | ForEach-Object { $_.Name }) -join '') -replace ',', ''
  return $txt
}

# Clears a keypad entry and types a value with the on-screen keypad buttons inside Region.
function Set-RRKeypadValue([string]$Value, $Region) {
  $ui = Get-RRUi
  $zero = @(Select-RRUi $ui -Name '0' -Type Button -Region $Region)[0]
  if (-not $zero) { throw 'The keypad was not found.' }
  $back = @(Select-RRUi $ui -Type Button -Region $Region | Where-Object { -not $_.Name -and [Math]::Abs($_.CY - $zero.CY) -le 6 -and $_.CX -gt $zero.CX })[0]
  if ($back) { for ($i = 0; $i -lt 10; $i++) { Invoke-RRClickAt $back.CX $back.CY 120 } }
  foreach ($ch in $Value.ToCharArray()) {
    $k = @(Select-RRUi $ui -Name ([string]$ch) -Type Button -Region $Region)[0]
    if (-not $k) { throw "Keypad key $ch was not found." }
    Invoke-RRClickAt $k.CX $k.CY 220
  }
}

# ---------------------------------------------------------------- work order
# Opens a new work order for a plate. Returns @{ woNo; header elements } or throws.
function Open-RRWorkOrder([string]$Plate, [string]$Bay, [switch]$NoDayRetry) {
  $script:Ctx.bayUsed = $null
  $script:RRLastRuleId = ''; $mileageAsked = $false
  Open-RRMenu
  $qa = Wait-RRUi -Name 'Quick Access'
  $item = @(Select-RRUi (Get-RRUi) -Name 'Workorder' -Type Text -Region @(0, $qa.CY, 380, 1040) | Sort-Object CY)[0]
  if (-not $item) { throw 'Workorder was not found in the menu.' }
  Write-RRAutoLog 'Menu: Workorder'
  Invoke-RRClickAt $item.CX $item.CY 2500
  $msg = Close-RRMessage
  if ($msg -and $msg -match $script:RRDayPattern -and -not $NoDayRetry) {
    # MAC1 asks for an open day: open it, then start the work order again.
    Ensure-RRDayOpen | Out-Null
    return (Open-RRWorkOrder $Plate $Bay -NoDayRetry)
  }
  if ($msg) { Block "MAC1 did not open the work order screen: $msg" }
  Wait-RRUi -Name 'Vehicles List' -TimeoutSec 15 | Out-Null
  $tab = Find-RRUi -Name 'Plate Number' -Type Text -Region @(0, 120, 960, 200)
  if ($tab) { Invoke-RRClickAt $tab.CX $tab.CY 600 }
  $edit = Wait-RRUi -Type Edit -Region @(0, 400, 960, 760)
  Clear-RREdit $edit | Out-Null
  Send-RRText $Plate
  Invoke-RRClick -Name 'Search' -Type Button -WaitMs 2500 | Out-Null
  $hit = Wait-RRUi -Name $Plate -Type Text -Region @(960, 150, 1920, 900) -TimeoutSec 15 -Optional
  if (-not $hit) { Block "The vehicle $Plate was not found in MAC1 (Vehicles List, Plate Number). Set another QA vehicle in Settings." }
  Invoke-RRClickAt $hit.CX $hit.CY 2500
  # MAC1 1.2.605 asks the mileage first (Enter mileage, with Skip when the vehicle has a reading).
  $mp = Wait-RRUi -Match '^\s*(Enter mileage|Skip)\s*$' -TimeoutSec 6 -Optional
  if ($mp) { $mileageAsked = $true; if (-not (Complete-RRMileage)) { $skip = Find-RRUi -Name 'Skip' -Type Button; if ($skip) { Invoke-RRClickAt $skip.CX $skip.CY 1500 } } }
  Invoke-RRClick -Name 'Continue' -Type Button -WaitMs 3500 | Out-Null
  $deadline = (Get-Date).AddSeconds(20)
  $reusedOpen = $false
  while ((Get-Date) -lt $deadline) {
    # Straight to the work order (no bay asked): an open work order of the vehicle when MAC1 said so (its
    # open-WO box) or its cart has lines; a new one when MAC1 asked the mileage (2026-12-21, Demo Branch
    # opens a new work order without the bay screen and with no WO number yet).
    if (Find-RRUi -Prefix 'WO No.') {
      Start-Sleep -Milliseconds 800
      $hasLines = -not (Find-RRUi -Name 'There are no items added' -Type Text)
      $reusedOpen = ($script:RRLastRuleId -like 'open-wo*') -or $hasLines -or (-not $mileageAsked -and -not ($null -ne $script:RRBranchBays))
      break
    }
    if (Find-RRUi -Name 'Add Bay' -Type Button) { break }
    Start-Sleep -Milliseconds 700
  }
  if (Find-RRUi -Name 'Add Bay' -Type Button) {
    $reusedOpen = $false
    $ui = Get-RRUi
    $stateOf = { param($t) @($ui | Where-Object { $_.Type -eq 'Text' -and $_.Name -in @('Available', 'Occupied') -and $_.CY -gt $t.CY -and $_.CY -lt $t.CY + 60 -and [Math]::Abs($_.X - $t.X) -le 120 } | Select-Object -First 1 | ForEach-Object { $_.Name }) }
    $bays = @($ui | Where-Object { $_.Type -eq 'Text' -and $_.Name -match '^\s*Bay\b' -and $_.CY -gt 150 } | Sort-Object CY, CX)
    $b = @($bays | Where-Object { $_.Name.Trim().StartsWith($Bay) })[0]
    if ($b -and (& $stateOf $b) -eq 'Occupied') { Write-RRAutoLog "Bay '$Bay' is Occupied"; $b = $null }
    if (-not $b) {
      # The bay of Settings is not on this branch or is occupied: take the first available bay.
      $b = @($bays | Where-Object { (& $stateOf $_) -eq 'Available' })[0]
      if ($b) { Write-RRAutoLog "Using the available bay $($b.Name.Trim())" }
    }
    if (-not $b -and $bays.Count -and -not @($bays | Where-Object { & $stateOf $_ }).Count) {
      # The Bay screen of this branch shows no Available or Occupied state (Demo Branch, 1.2.605): the bay of
      # the run, else the first one.
      $b = @($bays | Where-Object { $_.Name.Trim().StartsWith($Bay) })[0]; if (-not $b) { $b = $bays[0] }
      Write-RRAutoLog "The Bay screen shows no bay state: using $($b.Name.Trim())"
    }
    if (-not $b) { Block "No available bay was found on the Bay screen$(if ($bays.Count) { " (bays: $((@($bays | ForEach-Object { "$($_.Name.Trim()) $(& $stateOf $_)" })) -join ', '))" })." }
    $script:Ctx.bayUsed = $b.Name.Trim()
    Invoke-RRClickAt $b.CX $b.CY 900
    Invoke-RRClick -Prefix 'Assign' -Type Button -WaitMs 4000 | Out-Null
  }
  $no = Wait-RRUi -Prefix 'WO No.' -TimeoutSec 20 -Optional
  if (-not $no) {
    # MAC1 refused the work order (for example: the vehicle already has an open work order). The case
    # moves on to the next QA vehicle instead of failing.
    $msg = Close-RRMessage
    if (-not $msg) { $msg = $script:RRLastMessage }
    Block "MAC1 did not open a work order for $Plate$(if ($msg) { ": $msg" } else { ' (no WO No. on the screen after 20 s)' })"
  }
  Start-Sleep -Seconds 1
  if ($reusedOpen) {
    # MAC1 opens the vehicle's open work order and tells so in a box with Continue: close it first.
    if (Wait-RRUi -Match 'already has an open work order' -TimeoutSec 4 -Optional) { Close-RRMessage | Out-Null; Start-Sleep -Milliseconds 800 }
  }
  return @{ woNo = (Get-RRWoNumber); reused = $reusedOpen }
}

function Get-RRWoNumber {
  $t = Find-RRUi -Prefix 'WO No.'
  if (-not $t) { return $null }
  $m = [regex]::Match($t.Name, '(WO\s*-\s*[A-Z]+_\d+)')
  if ($m.Success) { return ($m.Groups[1].Value -replace '\s*-\s*', ' - ') }
  # Other companies show the number without the 'WO - ' part ('WO No. #TO_1000023', Demo Company 1.2.605).
  $m = [regex]::Match($t.Name, '#\s*([A-Z]+_\d+)')
  if ($m.Success) { return $m.Groups[1].Value }
  return $null
}

$script:Cart = @(1390, 120, 1920, 760)

function ConvertTo-RRItemQty($Text) { $d = 0; if ([decimal]::TryParse([string]$Text, [ref]$d)) { return $d }; return 0 }

# Sets the item search of the work order screen to Text ('' clears it) and checks the field shows it.
# Ctrl+A does not always select the text there: the X at the right end of the field clears it, then
# Backspace for what is left.
function Set-RRItemSearch([string]$Text) {
  $v = $null
  for ($try = 0; $try -lt 3; $try++) {
    $s = Wait-RRUi -Type Edit -Prefix 'Search by item name'
    if ($s.Value) {
      Invoke-RRClickAt ($s.X + $s.W - 25) $s.CY 600
      $s = Wait-RRUi -Type Edit -Prefix 'Search by item name'
      if ($s.Value) {
        Invoke-RRClickAt $s.CX $s.CY 300
        Send-RRKeys '{END}'
        Send-RRKeys ('{BACKSPACE ' + ([string]$s.Value).Length + '}')
        Start-Sleep -Milliseconds 400
      }
    }
    if ($Text) {
      Invoke-RRClickAt $s.CX $s.CY 300
      Send-RRText $Text
    }
    Start-Sleep -Seconds 2
    $v = [string](Find-RRUi -Type Edit -Prefix 'Search by item name').Value
    if ($v -eq $Text) { Start-Sleep -Seconds 1; return }
  }
  throw "The item search could not be set to '$Text' (it shows '$v')."
}

# Adds an item from the catalog by its exact name (uses the item search when the card is not shown).
function Add-RRItem([string]$Name, [decimal]$CheapFallback = 0) {
  $card = Find-RRUi -Name $Name -Type Text -Region @(0, 250, 1390, 1032)
  if (-not $card) {
    Set-RRItemSearch $Name
    $card = Wait-RRUi -Name $Name -Type Text -Region @(0, 150, 1390, 1032) -TimeoutSec 10 -Optional
    if (-not $card -and $CheapFallback -gt 0) {
      # The item is not in this company: take the cheapest item that the case can use instead.
      Set-RRItemSearch ''
      $cheap = Find-RRCheapCard $CheapFallback
      if ($cheap) { Note "The item '$Name' is not in the catalog; '$($cheap.Title)' ($($cheap.Price)) was used instead."; $card = $cheap.El; $Name = $cheap.Title }
    }
    if (-not $card) { Block "The item '$Name' was not found in the work order catalog." }
  }
  Write-RRAutoLog "Add item $Name"
  $before = Get-RRCartLine $Name
  $q0 = if ($before) { ConvertTo-RRItemQty $before.Qty } else { 0 }
  Invoke-RRClickAt $card.CX $card.CY 2500
  # The first click on a card is sometimes not taken (the screen still loading): check the cart, then
  # click once more.
  $after = Get-RRCartLine $Name
  if (-not $after -or (ConvertTo-RRItemQty $after.Qty) -le $q0) {
    Start-Sleep -Seconds 2
    $after = Get-RRCartLine $Name
    if (-not $after -or (ConvertTo-RRItemQty $after.Qty) -le $q0) {
      Write-RRAutoLog "The cart did not take $Name`: clicking the card again"
      $card2 = Find-RRUi -Name $Name -Type Text -Region @(0, 150, 1390, 1032)
      if ($card2) { Invoke-RRClickAt $card2.CX $card2.CY 2500 }
    }
  }
  $s2 = Find-RRUi -Type Edit -Prefix 'Search by item name'
  if ($s2 -and $s2.Value) { Set-RRItemSearch '' }
}

# A cart line by item name: name element, unit price, quantity and unit, read from the line block.
function Get-RRCartLine([string]$Name) {
  $ui = Get-RRUi
  $n = @(Select-RRUi $ui -Name $Name -Type Text -Region $script:Cart)[0]
  if (-not $n) { return $null }
  $band = @($ui | Where-Object { $_.Type -eq 'Text' -and $_.CY -gt $n.CY + 25 -and $_.CY -lt $n.CY + 75 -and $_.CX -gt 1390 })
  $priceParts = @($band | Where-Object { $_.Name -match '^[\d,]+$|^\.\d+$' -and $_.CX -lt 1700 } | Sort-Object X)
  $qtyEl = @($band | Where-Object { $_.Name -match '^\d+(\.\d+)?$' -and $_.CX -ge 1760 } | Sort-Object X)[0]
  $unit = @($band | Where-Object { $_.Name -match '^[A-Za-z]' } | Sort-Object X)[0]
  $price = (($priceParts | ForEach-Object { $_.Name }) -join '') -replace ',', ''
  $box = $null
  if ($priceParts.Count) {
    $x1 = ($priceParts | Measure-Object -Property X -Minimum).Minimum - 30
    $x2 = @($band | Sort-Object X)[-1]
    $box = [pscustomobject]@{ X = [int]$x1; Y = [int]($n.Y - 6); W = [int](($x2.X + $x2.W) - $x1); H = [int](($n.CY + 70) - $n.Y) }
  }
  return [pscustomobject]@{ NameEl = $n; Price = $price; Qty = $(if ($qtyEl) { $qtyEl.Name } else { $null }); QtyEl = $qtyEl; Unit = $(if ($unit) { $unit.Name } else { '' }); Box = $box }
}

function Read-RRCartTotals {
  $r = @(1390, 820, 1920, 1032)
  $t = [ordered]@{ Total = (Read-RRAmount 'Total' $r); 'Sub-total' = (Read-RRAmount 'Sub-total' $r); Discount = (Read-RRAmount 'Discount' $r); Tax = (Read-RRAmount 'Tax' $r) }
  $t['els'] = @(Select-RRUi (Get-RRUi) -Type Text -Region $r | Where-Object { $_.Name -in @('Total', 'Sub-total', 'Tax') })
  return $t
}

# A highlight box around a label and its amount on the same row.
function Get-RRRowBox($LabelEl, [int]$RightEdge = 1915) {
  if (-not $LabelEl) { return $null }
  return [pscustomobject]@{ X = $LabelEl.X; Y = $LabelEl.Y - 4; W = ($RightEdge - $LabelEl.X); H = $LabelEl.H + 8 }
}

# ---------------------------------------------------------------- payment
function Open-RRPayment {
  # MAC1 sometimes ignores the first press on Payment; press again when the screen did not change.
  for ($i = 0; $i -lt 3; $i++) {
    Invoke-RRClick -Name 'Payment' -Type Button -WaitMs 2500 | Out-Null
    if (Wait-RRUi -Name 'Grand Total With Tax' -TimeoutSec 8 -Optional) { return }
    $msg = Close-RRMessage
    if ($msg) { Block "MAC1 did not open the payment screen: $msg" }
    Write-RRAutoLog 'The payment screen did not open; pressing Payment again.'
  }
  throw 'The payment screen did not open after pressing Payment 3 times.'
}

function Read-RRPaymentSummary {
  $r = @(0, 330, 600, 480)
  return [ordered]@{ grand = (Read-RRAmount 'Grand Total With Tax' $r); paid = (Read-RRAmount 'Total Paid' $r); remaining = (Read-RRAmount 'Remaining' $r) }
}

function Select-RRPaymentMethod([string]$Method) {
  $m = Wait-RRUi -Name $Method -Type Text -Region @(590, 130, 1920, 360) -TimeoutSec 8 -Optional
  if (-not $m) { Block "The payment method '$Method' is not on the payment screen." }
  Write-RRAutoLog "Payment method $Method"
  Invoke-RRClickAt $m.CX ($m.CY - 20) 1500
}

# Types the detail fields of a digital payment method (Tabby, Tamara and the others) in screen order:
# the unnamed fields under the method cards, row by row. Holder Mobile Number (named) is left as MAC1
# fills it from the customer. Returns the fields with what MAC1 now holds in each.
function Set-RRPaymentDetails([string[]]$Values) {
  $edits = @(Get-RRUi | Where-Object { $_.Type -eq 'Edit' -and $_.CX -gt 590 -and $_.CY -gt 370 -and $_.CY -lt 720 -and -not $_.Name } | Sort-Object CY, CX)
  if ($edits.Count -lt $Values.Count) { throw "Expected $($Values.Count) detail fields on the payment screen, found $($edits.Count)." }
  for ($i = 0; $i -lt $Values.Count; $i++) {
    Clear-RREdit $edits[$i] | Out-Null
    Send-RRText $Values[$i]
  }
  Start-Sleep -Milliseconds 600
  $now = @(Get-RRUi | Where-Object { $_.Type -eq 'Edit' -and $_.CX -gt 590 -and $_.CY -gt 370 -and $_.CY -lt 720 } | Sort-Object CY, CX)
  $mobile = @($now | Where-Object { $_.Name -like 'Holder Mobile*' })[0]
  $fields = @($now | Where-Object { -not $_.Name })
  return @{ fields = $fields; mobile = $(if ($mobile) { $mobile.Value } else { $null }); mobileEl = $mobile }
}
# Presses Confirm Payment and waits for Share Options. Returns the save message text when seen.
function Confirm-RRPayment {
  Invoke-RRClick -Name 'Confirm Payment' -Type Button -WaitMs 1500 | Out-Null
  $saved = $null
  $deadline = (Get-Date).AddSeconds(25)
  while ((Get-Date) -lt $deadline) {
    Assert-RRNotStopped
    $t = Find-RRUi -Prefix 'The invoice was saved'
    if ($t) { $saved = $t.Name }
    if (Find-RRUi -Name 'Share Options') { break }
    $msg = @(Get-RRUi | Where-Object { $_.Type -eq 'Text' -and $_.CX -gt 500 -and $_.CX -lt 1420 -and $_.CY -gt 300 -and $_.CY -lt 760 -and $_.H -ge 20 -and $_.Name -match '(not|error|failed|cannot|must|required|invalid|more than)' })[0]
    if ($msg) { return @{ ok = $false; message = $msg.Name; saved = $saved } }
    # A red error under a detail field (Invalid phone number format, ... is required): the payment is refused.
    if (((Get-Date) - $deadline).TotalSeconds -gt -21 -and (Get-Command Get-RRFieldErrors -ErrorAction SilentlyContinue)) {
      $fe = Get-RRFieldErrors
      if ($fe) { return @{ ok = $false; message = "Field error shown: $fe"; saved = $saved } }
    }
    Start-Sleep -Milliseconds 700
  }
  if (-not $saved) {
    $o = Find-RROcr 'invoice was saved'
    if ($o) { $saved = $o.Text }
  }
  return @{ ok = [bool](Find-RRUi -Name 'Share Options'); message = ''; saved = $saved }
}

# ---------------------------------------------------------------- return
# Full return of an invoice with a Cash refund and a reason. Leaves the Return Completed dialog open so the
# case can take its screenshot; Complete-RRReturnDialog closes it. Returns @{ ok; message; rtnNo; amount; total }.
function Invoke-RRFullReturn([string]$InvoiceNo, [string]$Reason, [switch]$ListMethods) {
  Open-RRMenuItem 'Operations' 'Return Invoice'
  Invoke-RRClick -Name 'Full Return' -Type Button -WaitMs 3000 | Out-Null
  $e = Wait-RRUi -Type Edit -Prefix 'Search by invoice' -TimeoutSec 15
  Invoke-RRClickAt $e.CX $e.CY 400
  Send-RRText ($InvoiceNo -replace '^INV\s*-\s*', '')
  Start-Sleep -Seconds 3
  $row = Wait-RRUi -Name $InvoiceNo -Type Text -Region @(640, 230, 1920, 960) -TimeoutSec 15 -Optional
  if (-not $row) { Block "The invoice $InvoiceNo was not found in Full Return." }
  Invoke-RRClickAt $row.CX $row.CY 2500
  $msg = Close-RRMessage
  if ($msg) { return @{ ok = $false; message = $msg } }
  Wait-RRUi -Name 'Select Return Method' -TimeoutSec 15 | Out-Null
  $methods = $null
  if ($ListMethods) {
    # Opens the refund method list to record what MAC1 offers, then picks Cash.
    $field = Find-RRUi -Type Text -Region @(0, 165, 640, 205)
    if ($field) {
      Invoke-RRClickAt $field.CX $field.CY 1500
      $methods = @(Get-RRUi | Where-Object { $_.Type -eq 'Text' -and $_.Name -and $_.CX -lt 640 -and $_.CY -gt 215 -and $_.CY -lt 420 -and $_.Name -notmatch '^(Return Reason|Select Reason|Returnable Items|Item Number|Qty|Total)$' -and $_.Name -notmatch '^TO_|^\d' } | ForEach-Object { $_.Name.Trim() } | Select-Object -Unique)
      $cash = Find-RRUi -Name 'Cash' -Type Text -Region @(0, 215, 640, 420)
      if ($cash) { Invoke-RRClickAt $cash.CX $cash.CY 1000 } else { Invoke-RRClickAt $field.CX $field.CY 1000 }
    }
  }
  $method = Find-RRUi -Type Text -Region @(0, 165, 640, 205)
  if ($method -and $method.Name -ne 'Cash') {
    Invoke-RRClickAt $method.CX $method.CY 1200
    Invoke-RRClick -Name 'Cash' -Type Text -Region @(0, 200, 640, 600) -WaitMs 1000 | Out-Null
  }
  for ($i = 0; $i -lt 3; $i++) {
    $field = Find-RRUi -Type Text -Region @(0, 265, 640, 305)
    if ($field -and $field.Name -eq $Reason) { break }
    if ($field) { Write-RRAutoLog 'Open the Return Reason list'; Invoke-RRClickAt $field.CX $field.CY 1500 }
    Invoke-RRClick -Name $Reason -Type Text -Region @(0, 300, 640, 700) -TimeoutSec 8 -WaitMs 1200 | Out-Null
  }
  $field = Find-RRUi -Type Text -Region @(0, 265, 640, 305)
  if (-not $field -or $field.Name -ne $Reason) { throw "The return reason '$Reason' could not be chosen." }
  Invoke-RRClick -Name 'Submit' -Type Button -WaitMs 2000 | Out-Null
  $confirm = Wait-RRUi -Name 'Confirm Return' -Type Button -TimeoutSec 15 -Optional
  if (-not $confirm) {
    $m = Close-RRMessage
    return @{ ok = $false; message = $(if ($m) { $m } else { 'The Confirm Return dialog did not open.' }) }
  }
  $total = Read-RRAmount 'Credit Note Total' @(500, 400, 1420, 800) 0 450
  Invoke-RRClickAt $confirm.CX $confirm.CY 2000
  $done = Wait-RRUi -Name 'Return Completed' -Type Text -TimeoutSec 25 -Optional
  if (-not $done) {
    $m = Close-RRMessage
    return @{ ok = $false; message = $(if ($m) { $m } else { 'MAC1 did not show Return Completed in 25 seconds.' }) }
  }
  Start-Sleep -Milliseconds 1500   # the dialog slides in
  $rtn = Find-RRUi -Match '^RTN\s*-\s*[A-Z]+_\d+$' -Type Text
  $amount = Read-RRAmount 'Returned Amount' @(500, 300, 1420, 800) 0 450
  return @{ ok = $true; message = ''; rtnNo = $(if ($rtn) { $rtn.Name.Trim() } else { $null }); amount = $amount; total = $total; methods = $methods }
}

function Complete-RRReturnDialog {
  $b = Find-RRUi -Name 'Done' -Type Button -Region @(500, 300, 1420, 800)
  if ($b) { Invoke-RRClickAt $b.CX $b.CY 2000 }
}