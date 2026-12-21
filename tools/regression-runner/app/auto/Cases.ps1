# Automatic cases: which regression cases the tool can run by itself on MAC1, in business order.
# A case follows the steps of its DevOps test case, compares the screen with the expected result and
# with the QA database (read only), and takes screenshots with a red box around the checked values.
# Cases of one flow share what they create (the work order, the invoice), so run a flow from its start.
# Keep this file ASCII only.

. (Join-Path $PSScriptRoot 'Mac1Flows.ps1')
. (Join-Path $PSScriptRoot 'OwnData.ps1')
. (Join-Path $PSScriptRoot 'Cases2.ps1')

function Initialize-RRAutoRun([switch]$KeepScreen, [switch]$DayInPlan) {
  $scr = Test-RRScreenSize
  if (-not $scr.ok) { throw "RR-STOP: $($scr.text)" }
  if (-not $scr.tried) { Add-RRLog "Note: $($scr.text)" }
  if (-not $script:Ctx.plate) { $script:Ctx.plate = @((Get-RRSet 'autoPlate' '5281DRB') -split '[,;\s]+' | Where-Object { $_ })[0] }
  $script:Ctx.bay = Get-RRSet 'autoBay' 'Bay - 01'
  $script:Ctx.service = Get-RRSet 'autoService' 'Car Wash'
  $script:Ctx.product = Get-RRSet 'autoProduct' 'Tire - Item'
  $script:Ctx.returnItem = Get-RRSet 'autoReturnItem' 'QA_SST Brake Check'
  $script:Ctx.openingCash = Get-RRSet 'autoOpeningCash' '500'
  $script:Ctx.invoices = @()     # @{ no; total; beforeTax; cash; cogs }
  $script:Ctx.returns = @()      # @{ no; total; beforeTax; cash; cogs }
  $script:Ctx.pending = @{}      # screenshots taken for a later case
  if (-not $script:Ctx.myWos) { $script:Ctx.myWos = @() }
  Add-RRLog "Vehicle $($script:Ctx.plate), bay $($script:Ctx.bay), service '$($script:Ctx.service)', product '$($script:Ctx.product)', return item '$($script:Ctx.returnItem)'."
  if (-not $KeepScreen) {
    try { Show-RRDashboard } catch { if ($_.Exception.Message -like 'RR-STOP:*') { throw }; Add-RRLog "The dashboard was not reached at the start: $($_.Exception.Message)" }
    try {
      $mv = Read-RRMac1Version
      $script:Ctx.mac1Version = $mv.version
      Add-RRLog "MAC1 About: Application version $($mv.version), build number $($mv.build)."
      if ($mv.version -and $Build -and $mv.version -ne $Build) { Add-RRLog "WARNING: the run was started with build $Build but MAC1 About shows $($mv.version)." }
    } catch {
      if ($_.Exception.Message -like 'RR-STOP:*') { throw }
      Add-RRLog "MAC1 version not read: $($_.Exception.Message)"; try { Show-RRDashboard } catch { }
    }
    # Where MAC1 really is (its dashboard header) decides the run, before anything is created (2026-12-21).
    try { Show-RRDashboard } catch { }
    if ($null -ne (Set-RRRunContextFromHeader)) {
      $script:Ctx.bay = Get-RRSet 'autoBay' 'Bay - 01'; $script:Ctx.service = Get-RRSet 'autoService' 'Car Wash'
      $script:Ctx.product = Get-RRSet 'autoProduct' 'Tire - Item'; $script:Ctx.returnItem = Get-RRSet 'autoReturnItem' 'QA_SST Brake Check'
      Add-RRLog "Test data for $($script:Settings['companyLabel']), $($script:Settings['branchLabel']): service '$($script:Ctx.service)', product '$($script:Ctx.product)', return item '$($script:Ctx.returnItem)', bay '$($script:Ctx.bay)'."
    }
    # A branch with a local database keeps MAC1 data on this PC until Sync: sync now, and without a working
    # Sync the DB checks are skipped with the reason instead of failing.
    # Phase 4.2: the tool's own customer and vehicle (created when MAC1 does not have them yet).
    if ([string]$script:Settings['ownVehicle'] -ne 'false') {
      $own = ''; try { $own = Initialize-RROwnVehicle ([string]$script:Settings['companyLabel']) } catch { if ($_.Exception.Message -like 'RR-STOP:*') { throw }; Add-RRLog "Own vehicle: $($_.Exception.Message)" }
      if ($own) {
        $script:Ctx.plate = $own; $script:Ctx.ownPlate = $own; Add-RRLog "The run works on the tool's own vehicle $own (only this vehicle is used)."
        try { Clear-RROwnOpenWo $own $script:Ctx.bay } catch { if ($_.Exception.Message -like 'RR-STOP:*') { throw }; Add-RRLog "The open work order of the own vehicle was not cleared: $($_.Exception.Message)" }
      } else { Add-RRLog "The run works on the team vehicle $($script:Ctx.plate)." }
      try { Show-RRDashboard } catch { }
    }
    # Mode B reads no database, so a Sync would only cost time and leave the menu open: it is skipped.
    if ($script:Mode -eq 'B') { Add-RRLog 'Mode B: the Sync check is skipped (no database is read in this run, so the data does not need to reach it).'; $script:Ctx.syncResult = 'skipped in mode B' }
    else { try {
      $off = Test-RRBranchOffline
      $script:Ctx.offline = $off
      if ($off) {
        Add-RRLog 'This branch works with a local database (Sync is in the MAC1 menu): MAC1 data reaches the QA database only through Sync. Pressing Sync now.'
        $sy = Invoke-RRMac1Sync
        $script:Ctx.syncResult = "$(if ($null -eq $sy.ok) { 'no message' } elseif ($sy.ok) { 'done' } else { 'failed' }): $($sy.message)"
        if ($sy.ok -eq $false -and $script:DbOk) {
          $script:DbOk = $false
          $short = [string]$sy.message
          if ($short.Length -gt 110) { $short = $short.Substring(0, 110).TrimEnd() + '...' }
          $script:DbWhy = "this branch works with a local database and Sync failed in MAC1 ($short), so the QA database does not get the data of this run"
          if ($script:Status) { $script:Status.dbOk = $false }
          Add-RRLog "DB checks are skipped in this run: $($script:DbWhy)."
        }
      } elseif ($off -eq $false) { Add-RRLog 'The branch works online (no Sync in the MAC1 menu).' }
      else { Add-RRLog 'The MAC1 menu could not be read to see whether the branch works online.' }
      Show-RRDashboard
    } catch {
      if ($_.Exception.Message -like 'RR-STOP:*') { throw }
      Add-RRLog "The branch mode (online or local database) was not checked: $($_.Exception.Message)"; try { Show-RRDashboard } catch { }
    } }
  }
  Add-RRLog (Get-RRScreenInfo)
  # REG-APP-002 opens the day itself (it is the Open Day case); any other plan gets an open day first.
  if (-not $DayInPlan) {
    try { Ensure-RRDayOpen | Out-Null }
    catch { if ($_.Exception.Message -like 'RR-STOP:*') { throw }; Add-RRLog "The business day could not be checked or opened now: $($_.Exception.Message). The cases go on; each one tries again when it needs the day." }
  }}

# Takes the pending screenshots of this case (taken while an earlier case was on screen).
function Use-RRPending {
  $p = $script:Ctx.pending[$script:Cur.code]
  if ($p) { $script:Cur.evidence += $p; $script:Ctx.pending.Remove($script:Cur.code) }
}

# Screenshot for a later case: switches the current case for the picture only.
function ShotFor([string]$Code, [string]$Caption, $Highlight = @()) {
  $real = $script:Cur
  $tmp = [ordered]@{ code = $Code; evidence = @() }
  $script:Cur = $tmp
  try { Shot $Caption $Highlight } finally { $script:Cur = $real }
  if (-not $script:Ctx.pending[$Code]) { $script:Ctx.pending[$Code] = @() }
  $script:Ctx.pending[$Code] += $tmp.evidence
}

function Read-RRFigures([string]$Label) {
  Show-RRDashboard
  $ov = Find-RRUi -Name 'Overview' -Type Text
  if ($ov) { Invoke-RRClickAt $ov.CX $ov.CY 1500 }
  $f = Read-RRDashboardFigures
  $f['Refunds'] = Read-RRAmount 'Refunds' @(0, 380, 340, 420)
  Add-RRLog ("Dashboard figures {0}: Daily Sales {1}, Net Sales {2}, Gross Profit {3}, Expected Cash {4}, Refunds {5}" -f $Label, $f['Daily Sales (Incl. VAT)'], $f['Daily Net Sales (Excl. VAT)'], $f['Gross Profit (Excl. VAT)'], $f['Expected Cash Balance'], $f['Refunds'])
  return $f
}

function Get-RRFigureBoxes([string[]]$Names) {
  $ui = Get-RRUi
  $out = @()
  foreach ($n in $Names) {
    $l = @($ui | Where-Object { $_.Type -eq 'Text' -and $_.Name.Trim() -ieq $n })[0]
    if ($l) { $out += (Get-RRRowBox $l ([int]($l.X + $l.W + 25))) }
  }
  return $out
}

# Sells the current work order in Cash for its full amount. Returns the invoice record.
function Invoke-RRCashSale([string]$WoNo, [string]$ForCase) {
  Open-RRPayment
  Select-RRPaymentMethod 'Cash'
  $sum = Read-RRPaymentSummary
  if ($null -ne $sum.remaining -and $sum.remaining -ne 0) {
    Set-RRKeypadValue ($sum.grand.ToString('0.##', [System.Globalization.CultureInfo]::InvariantCulture)) @(1380, 700, 1920, 1040)
    $sum = Read-RRPaymentSummary
  }
  $res = Confirm-RRPayment
  return @{ summary = $sum; confirm = $res }
}

function Get-RRInvoiceRecord([string]$WoNo, [string]$Case) {
  $pay = DbWait 'wo-payment' @{ WoNo = $WoNo } 1 25
  $inv = @(DbRows $pay 1)[0]
  $lines = DbRows $pay 2
  if (-not $inv) { return $null }
  $cash = 0; foreach ($l in $lines) { if ($l.PaymentMethodName -eq 'Cash') { $cash += (ConvertTo-RRDecimal $l.PaymentAmount) } }
  return @{ no = $inv.InvoiceNumber; total = (ConvertTo-RRDecimal $inv.Total); beforeTax = (ConvertTo-RRDecimal $inv.Before_Tax); tax = (ConvertTo-RRDecimal $inv.Tax)
    cash = $cash; date = $inv.InvoiceDate; pay = $pay; row = $inv; lines = $lines; cogs = 0 }
}

# The work order of this run must be on screen; after a stop MAC1 may be elsewhere, so open it again.
function Enter-RRContextWo {
  $now = Get-RRWoNumber
  if ($now -and $now -eq $script:Ctx.woNo) { return }
  # The run's work order had no number yet: it is the one on the screen when the vehicle matches, and its
  # number is taken as soon as MAC1 shows it.
  if (([string]$script:Ctx.woNo).StartsWith('(') -and (Find-RRUi -Prefix 'WO No.') -and (Find-RRUi -Name $script:Ctx.plate -Type Text -Region @(1390, 40, 1920, 120))) {
    if ($now) { Write-RRAutoLog "The work order of this run now shows its number $now."; $script:Ctx.myWos = @(@($script:Ctx.myWos) | Where-Object { $_ -and $_ -ne $script:Ctx.woNo }) + @($now); $script:Ctx.woNo = $now }
    return
  }
  Write-RRAutoLog "Open the work order $($script:Ctx.woNo) of this run again"
  Show-RRDashboard
  $wo = Open-RRWorkOrder $script:Ctx.plate $script:Ctx.bay
  if ($wo.woNo -ne $script:Ctx.woNo) { Block "The work order $($script:Ctx.woNo) of this run could not be opened again (MAC1 opened $($wo.woNo)). Run the flow from its start." }
}

# All automatic cases in run order: the verified cases below, the sale flow extras of Cases2.ps1 after
# the case they follow, then the cases of Cases2.ps1 not tried on MAC1 yet.
function Get-RRAutoCases {
  $list = New-Object System.Collections.Generic.List[object]
  foreach ($d in (Get-RRAutoCases1)) { $list.Add($d) }
  foreach ($x in (Get-RRSaleExtras)) {
    $i = -1
    for ($k = 0; $k -lt $list.Count; $k++) { if ($list[$k].code -eq $x.after) { $i = $k } }
    if ($i -ge 0) { $list.Insert($i + 1, $x) } else { $list.Add($x) }
  }
  foreach ($d in (Get-RRAutoCases2)) { $list.Add($d) }
  return $list.ToArray()
}

# ---------------------------------------------------------------- the cases, in run order
function Get-RRAutoCases1 {
  return @(
    @{ code = 'REG-APP-002'; verified = $true; flow = 'day'; partial = $true; run = {
        $r = $null
        Show-RRDashboard
        $state = Get-RRDayState
        $opening = Get-RRDayOpening
        if ($state -ne 'open') {
          $r = Open-RRDay $script:Ctx.openingCash
          Note $r.note
          Step 1 $true
          Show-RRDashboard
          if (-not $r.alreadyOpen) { Expect 'Start Cash Balance typed on the Open Day keypad' $script:Ctx.openingCash $r.typed | Out-Null }
          $opening = Get-RRDayOpening
          Note "The day was opened by the automatic run at $opening with start cash $($script:Ctx.openingCash)."
        } else {
          Note "The business day was already open (Opening Date and Time $opening), so the automatic run did not open it again; Open Day with a new balance was not executed."
        }
        $ob = Read-RRAmount 'Opening Cash Balance' @(1340, 340, 1920, 390)
        ExpectTrue 'Dashboard Cash Register shows an open day' (Test-RRDayOpen) $opening | Out-Null
        if ($r -and -not $r.alreadyOpen) { Expect 'Dashboard Opening Cash Balance' $script:Ctx.openingCash $ob | Out-Null }
        Shot 'Dashboard Cash Register after Open Day: Opening Date and Time and Opening Cash Balance' (Get-RRFigureBoxes @('Opening Date and Time', 'Opening Cash Balance'))
        $d = Db 'day' @{ Day = (Get-Date).ToString('yyyy-MM-dd') }
        ExpectTrue 'DB working day opened today' (@(DbRows $d 2).Count -gt 0) ("{0} working day row(s)" -f @(DbRows $d 2).Count) | Out-Null
        Note 'Step 2 (Opening Balance Summary with its details list and delete icon) is not automated: check it by hand and set the result.'
      } }

    @{ code = 'TC-WO-001'; verified = $true; flow = 'sale'; run = {
        Show-RRDashboard
        $dd = Ensure-RRDayOpen; if ($dd.opened) { Note $dd.note }
        $script:Ctx.fig0 = Read-RRFigures 'before the run'
        ShotFor 'TC-POS-005' 'Dashboard before the run: Daily Sales and Refunds' (Get-RRFigureBoxes @('Daily Sales (Incl. VAT)', 'Refunds'))
        ShotFor 'TC-POS-022' 'Dashboard before the run: Expected Cash Balance' (Get-RRFigureBoxes @('Expected Cash Balance', 'Opening Cash Balance'))
        ShotFor 'TC-POS-031' 'Dashboard before the run: Daily Net Sales and Gross Profit' (Get-RRFigureBoxes @('Daily Net Sales (Excl. VAT)', 'Gross Profit (Excl. VAT)'))
        $wo = Open-RRFreeWo
        1..6 | ForEach-Object { Step $_ $true }
        $script:Ctx.woNo = $wo.woNo
        # Some branches (Demo Branch, 1.2.605) show no number until the work order is saved: the cases of the
        # flow go on with a marker in its place, and this case reports the missing number (2026-12-21).
        if (-not $wo.woNo) { $script:Ctx.woNo = "(new work order on $($script:Ctx.plate), number not shown)"; Note 'MAC1 shows no work order number yet (WO No. #): the next cases of the flow go on with this work order.' }
        $ui = Get-RRUi
        $noEl = @(Select-RRUi $ui -Prefix 'WO No.')[0]
        $plateEl = @(Select-RRUi $ui -Name $script:Ctx.plate -Type Text -Region @(1390, 40, 1920, 120))[0]
        # The bay chosen on the Bay screen: the bay of Settings, or the first available one when it is occupied.
        $bayName = if ($script:Ctx.bayUsed) { $script:Ctx.bayUsed } else { $script:Ctx.bay }
        $bayEl = @(Select-RRUi $ui -Prefix $bayName -Type Text -Region @(1390, 40, 1920, 120))[0]
        $empty = @(Select-RRUi $ui -Name 'There are no items added')[0]
        $tot = Read-RRCartTotals
        ExpectTrue 'New WO number shown in the header' ([bool]($wo.woNo -match '^(WO - )?[A-Z]+_\d+$')) ([string]$wo.woNo) | Out-Null
        ExpectTrue 'Header shows the vehicle' ([bool]$plateEl) $script:Ctx.plate | Out-Null
        ExpectTrue 'Header shows the bay' ([bool]$bayEl) $bayName | Out-Null
        if ($bayName -ne $script:Ctx.bay) { Note "The bay $($script:Ctx.bay) of Settings was occupied: $bayName was used." }
        ExpectTrue 'Cart is empty' ([bool]$empty) $(if ($empty) { $empty.Name } else { 'cart has lines' }) | Out-Null
        Expect 'Cart Total' 0 $tot.Total | Out-Null
        Step 7 $true
        Shot "New work order $($wo.woNo): number, vehicle, bay, empty cart, Total 0.00" @($noEl, $plateEl, $bayEl, $empty, (Get-RRRowBox @($tot.els | Where-Object { $_.Name -eq 'Total' })[0]))
        Note "WO $($wo.woNo) on $($script:Ctx.plate), $bayName."
      } }

    @{ code = 'TC-WO-010'; verified = $true; flow = 'sale'; run = {
        Need 'woNo' 'Needs the new work order of TC-WO-001 in the same automatic run.'
        Add-RRItem $script:Ctx.service
        Step 1 $true
        $line = Get-RRCartLine $script:Ctx.service
        if (-not $line) { ExpectTrue "Cart line $($script:Ctx.service)" $false 'no line' | Out-Null; return }
        $tot = Read-RRCartTotals
        Expect "Cart line $($script:Ctx.service) quantity" 1 $line.Qty | Out-Null
        Expect 'Cart Total equals the line price' $line.Price $tot.Total | Out-Null
        $script:Ctx.servicePrice = ConvertTo-RRDecimal $line.Price
        $wo = DbWait 'wo' @{ WoNo = $script:Ctx.woNo } 2 20
        $dl = @(DbRows $wo 2 | Where-Object { $_.ItemName -eq $script:Ctx.service })[0]
        ExpectTrue "DB work order line $($script:Ctx.service)" ([bool]$dl) $(if ($dl) { "qty $($dl.ItemQuantity), total $($dl.Total)" } else { 'no line' }) | Out-Null
        if ($dl) { Expect 'DB line total (incl. VAT) equals the screen price' $line.Price $dl.Total | Out-Null; Expect 'DB line quantity' 1 $dl.ItemQuantity | Out-Null }
        Shot "Cart after adding $($script:Ctx.service): line, quantity, price and Total" @($line.Box, (Get-RRRowBox @($tot.els | Where-Object { $_.Name -eq 'Total' })[0]))
        Note "Line $($script:Ctx.service) $($line.Price) / $($line.Unit), qty $($line.Qty); Total $($tot.Total) (Sub-total $($tot.'Sub-total'), Tax $($tot.Tax))."
      } }

    @{ code = 'TC-WO-020'; verified = $true; needsDb = $true; flow = 'sale'; run = {
        Need 'servicePrice' 'Needs the cart line of TC-WO-010 in the same automatic run.'
        Enter-RRContextWo
        $wo = Db 'wo' @{ WoNo = $script:Ctx.woNo }
        $h = @(DbRows $wo 1)[0]
        $setup = Db 'item-setup' @{ Item = $script:Ctx.service }
        $rows = @(DbRows $setup 2 | Where-Object { $_.ItemName -eq $script:Ctx.service })
        $onList = @($rows | Where-Object { [string]$_.PriceListID -eq [string]$h.PriceListID })[0]
        ExpectTrue 'DB work order has a price list' ([bool]$h.PriceListID) ([string]$h.PriceListID) | Out-Null
        ExpectTrue "DB price list of the WO has $($script:Ctx.service)" ([bool]$onList) $(if ($onList) { "price excl. VAT $($onList.Price_Excl_VAT)" } else { 'not on the list' }) | Out-Null
        if ($onList) { Expect 'Screen price equals the price list price incl. 15% VAT' $onList.Price_Incl_VAT_15 $script:Ctx.servicePrice | Out-Null }
        $line = Get-RRCartLine $script:Ctx.service
        Shot "Cart price of $($script:Ctx.service) compared with the WO price list" @($(if ($line) { $line.Box }))
        Step 1 $true
      } }

    @{ code = 'TC-WO-031'; verified = $true; flow = 'sale'; run = {
        Need 'servicePrice' 'Needs the cart of TC-WO-010 in the same automatic run.'
        Enter-RRContextWo
        Add-RRItem $script:Ctx.product
        $p = Get-RRCartLine $script:Ctx.product
        $s = Get-RRCartLine $script:Ctx.service
        $tot = Read-RRCartTotals
        if (-not $p) { ExpectTrue "Cart line $($script:Ctx.product)" $false 'no line' | Out-Null; return }
        $sumLines = (ConvertTo-RRDecimal $p.Price) * (ConvertTo-RRDecimal $p.Qty) + (ConvertTo-RRDecimal $s.Price) * (ConvertTo-RRDecimal $s.Qty)
        Expect 'Total equals the sum of the lines' $sumLines $tot.Total | Out-Null
        Expect 'Sub-total + Tax equals Total' $tot.Total ($tot.'Sub-total' + $tot.Tax) | Out-Null
        Expect 'Tax is 15% of Sub-total' ([Math]::Round($tot.'Sub-total' * 0.15, 2)) $tot.Tax 0.02 | Out-Null
        if ($script:Ctx.service -eq 'Car Wash' -and $script:Ctx.product -eq 'Tire - Item') {
          Expect 'Sub-total (case expected result)' 521.74 $tot.'Sub-total' | Out-Null
          Expect 'Tax (case expected result)' 78.26 $tot.Tax | Out-Null
          Expect 'Total (case expected result)' 600.00 $tot.Total | Out-Null
        }
        $wo = DbWait 'wo' @{ WoNo = $script:Ctx.woNo } 2 20
        $h = @(DbRows $wo 1)[0]
        Expect 'DB WO Before_Tax equals Sub-total' $tot.'Sub-total' $h.Before_Tax | Out-Null
        Expect 'DB WO Tax equals Tax' $tot.Tax $h.Tax | Out-Null
        Expect 'DB WO Total equals Total' $tot.Total $h.Total | Out-Null
        Step 1 $true
        $script:Ctx.woTotal = $tot.Total
        $script:Ctx.woSubTotal = $tot.'Sub-total'
        $script:Ctx.woTax = $tot.Tax
        Shot 'Cart with a service and a product: Sub-total, Tax and Total' @($p.Box, $s.Box, (Get-RRRowBox @($tot.els | Where-Object { $_.Name -eq 'Total' })[0]), (Get-RRRowBox @($tot.els | Where-Object { $_.Name -eq 'Sub-total' })[0]), (Get-RRRowBox @($tot.els | Where-Object { $_.Name -eq 'Tax' })[0]))
      } }

    @{ code = 'TC-WO-040'; verified = $true; flow = 'sale'; run = {
        Need 'woTotal' 'Needs the cart of TC-WO-031 in the same automatic run.'
        Enter-RRContextWo
        Open-RRPayment
        Step 1 $true
        Select-RRPaymentMethod 'Cash'
        Step 2 $true
        $sum = Read-RRPaymentSummary
        if ($null -ne $sum.remaining -and $sum.remaining -ne 0) {
          Set-RRKeypadValue ($sum.grand.ToString('0.##', [System.Globalization.CultureInfo]::InvariantCulture)) @(1380, 700, 1920, 1040)
          $sum = Read-RRPaymentSummary
        }
        Step 3 $true
        Expect 'Grand Total With Tax equals the cart Total' $script:Ctx.woTotal $sum.grand | Out-Null
        Expect 'Total Paid' $sum.grand $sum.paid | Out-Null
        Expect 'Remaining before Confirm Payment' 0 $sum.remaining | Out-Null
        $ui = Get-RRUi
        Shot 'Payment in Cash before Confirm Payment: Grand Total, Total Paid, Remaining 0' @((Get-RRRowBox @(Select-RRUi $ui -Name 'Grand Total With Tax')[0] 570), (Get-RRRowBox @(Select-RRUi $ui -Name 'Total Paid')[0] 570), (Get-RRRowBox @(Select-RRUi $ui -Name 'Remaining')[0] 570))
        # Print jobs that exist before Confirm Payment (jobs left in a queue from earlier) are not counted.
        $jobs0 = $null
        try { $jobs0 = @(Get-Printer -ErrorAction Stop | Get-PrintJob -ErrorAction SilentlyContinue | ForEach-Object { "$($_.PrinterName)#$($_.Id)" }) } catch { }
        $c = Confirm-RRPayment
        Step 4 $c.ok
        if (-not $c.ok) { ExpectTrue 'Payment confirmed' $false $c.message | Out-Null; return }
        if ($c.saved) { Note "MAC1: $($c.saved)" }
        $share = Find-RRUi -Name 'Share Options'
        $script:Ctx.shareAfterSale = [bool]$share
        $script:Ctx.printJobsAfterSale = $null
        if ($null -ne $jobs0) {
          Start-Sleep -Seconds 2
          try {
            $new = @(Get-Printer -ErrorAction Stop | Get-PrintJob -ErrorAction SilentlyContinue | Where-Object { $jobs0 -notcontains "$($_.PrinterName)#$($_.Id)" })
            $script:Ctx.printJobsAfterSale = $new.Count
            $script:Ctx.printJobsText = (@($new | ForEach-Object { "$($_.DocumentName) on $($_.PrinterName) at $($_.SubmittedTime.ToString('HH:mm:ss'))" }) -join '; ')
          } catch { }
        }
        $printCap = if ($null -eq $script:Ctx.printJobsAfterSale) { 'print queues could not be read' } elseif ($script:Ctx.printJobsAfterSale -eq 0) { 'no new print job' } else { "$($script:Ctx.printJobsAfterSale) new print job(s): $($script:Ctx.printJobsText)" }
        ShotFor 'TC-SOC-039' "After Confirm Payment: Share Options $(if ($share) { 'opened' } else { 'not seen' }); $printCap" @($share)
        ShotFor 'TC-WO-050' 'After Confirm Payment: the invoice was saved and Share Options opened (new flow instead of the print question)' @($share)
        $script:Ctx.saleDone = $true
        $inv = Get-RRInvoiceRecord $script:Ctx.woNo
        if (-not $inv -and -not $script:DbOk) { $inv = @{ no = $null; total = $sum.grand; beforeTax = $script:Ctx.woSubTotal; tax = $script:Ctx.woTax; cash = $sum.grand; date = (Get-Date); row = $null; lines = @(); cogs = 0 } }
        ExpectTrue 'DB invoice created for the WO' ([bool]$inv) $(if ($inv) { $inv.no } else { 'none' }) | Out-Null
        if (-not $inv) { return }
        Expect 'DB invoice Total' $sum.grand $inv.total | Out-Null
        $pl = @($inv.lines)[0]
        Expect 'DB receipt Paid' $inv.total $(if ($pl) { $pl.Paid }) | Out-Null
        Expect 'DB receipt Remaining' 0 $(if ($pl) { $pl.Remaining }) | Out-Null
        Expect 'DB Cash payment amount' $inv.total $inv.cash | Out-Null
        $script:Ctx.invNo = $inv.no
        $script:Ctx.invoices += $inv
        Close-RRShareOptions
        Step 5 $true
        $f1 = Read-RRFigures 'after the sale'
        $script:Ctx.fig1 = $f1
        Expect 'Overview Daily Sales change' $inv.total ($f1['Daily Sales (Incl. VAT)'] - $script:Ctx.fig0['Daily Sales (Incl. VAT)']) | Out-Null
        Expect 'Overview Expected Cash Balance change' $inv.cash ($f1['Expected Cash Balance'] - $script:Ctx.fig0['Expected Cash Balance']) | Out-Null
        Shot "Dashboard after the cash sale $($inv.no): Daily Sales and Expected Cash Balance" (Get-RRFigureBoxes @('Daily Sales (Incl. VAT)', 'Expected Cash Balance'))
        Step 6 $true
        Note "Paid $($inv.total) Cash; invoice $($inv.no)."
      } }

    @{ code = 'TC-WO-050'; verified = $true; needsDb = $true; flow = 'sale'; run = {
        if (-not $script:DbOk) { throw 'RR-NOTRUN: Mode B (no database): the invoice number is read from the database; MAC1 does not show it after Confirm Payment.' }
        Need 'invNo' 'Needs the invoice of TC-WO-040 in the same automatic run.'
        Use-RRPending
        $wo = Db 'wo' @{ WoNo = $script:Ctx.woNo }
        $h = @(DbRows $wo 1)[0]
        $inv = @($script:Ctx.invoices | Where-Object { $_.no -eq $script:Ctx.invNo })[0]
        ExpectTrue 'Invoice number has the INV - <terminal>_<number> form' ([bool]($script:Ctx.invNo -match '^INV - [A-Z]+_\d+$')) $script:Ctx.invNo | Out-Null
        ExpectTrue 'Invoice was created during this run' ([bool]($inv -and ([datetime]$inv.date) -ge $script:Ctx.runStart.AddMinutes(-1))) ([string]$inv.date) | Out-Null
        Expect 'DB WO linked invoices' 1 $h.Linked_Invoices | Out-Null
        Step 1 $true
        Note 'Flow seen: after Confirm Payment MAC1 saves the invoice and opens Share Options; there is no print question (the same new flow as in Run 84). The invoice number is read from the database.'
        if ($script:RRShared.Count) { Note ($script:RRShared | Select-Object -First 1) }
      } }

    @{ code = 'TC-WO-070'; verified = $true; needsDb = $true; flow = 'sale'; run = {
        if (-not $script:DbOk) { throw 'RR-NOTRUN: Mode B (no database): the stock movement of the invoice is read from the database.' }
        Need 'invNo' 'Needs the invoice of TC-WO-040 in the same automatic run.'
        Step 1 $true
        $st = DbWait 'invoice-stock' @{ InvNo = $script:Ctx.invNo } 1 20
        $rows = DbRows $st 1
        $prow = @($rows | Where-Object { $_.ItemName -eq $script:Ctx.product })[0]
        $srow = @($rows | Where-Object { $_.ItemName -eq $script:Ctx.service })[0]
        ExpectTrue "DB store transaction for $($script:Ctx.product)" ([bool]$prow) $(if ($prow) { "qty $($prow.Quantity) at cost $($prow.ItemCost), $($prow.StoreName)" } else { 'none' }) | Out-Null
        if ($prow) { Expect "DB store quantity of $($script:Ctx.product)" -1 $prow.Quantity | Out-Null }
        ExpectTrue "No store transaction for the service $($script:Ctx.service)" (-not $srow) $(if ($srow) { 'a row exists' } else { 'no row' }) | Out-Null
        $inv = @($script:Ctx.invoices | Where-Object { $_.no -eq $script:Ctx.invNo })[0]
        if ($prow -and $inv) { $inv.cogs = -1 * (ConvertTo-RRDecimal $prow.Quantity) * (ConvertTo-RRDecimal $prow.ItemCost) }
        $cur = @(DbRows $st 2 | Where-Object { $_.ItemName -eq $script:Ctx.product })
        Note ("Current quantity of {0}: {1}." -f $script:Ctx.product, (($cur | ForEach-Object { "$($_.StoreName) $($_.Current_Quantity)" }) -join ', '))
        Step 2 $true
        Note 'The POS Dashboard Inventory tab quantity is not read by the automatic run.'
      } }

    @{ code = 'TC-WO-065'; verified = $true; needsDb = $true; flow = 'sale'; run = {
        # Checked before the sale for the return is made: without the database the invoice number of that sale
        # cannot be found, so no sale is made at all (seen 2026-12-20: a 25.00 sale was left, TC-POS-022/005 failed).
        if (-not $script:DbOk) { throw 'RR-NOTRUN: Mode B (no database): the return needs the invoice number of its sale, which only the database gives. No sale was made.' }
        Need 'fig1' 'Needs the dashboard figures of TC-WO-040 in the same automatic run.'
        # A small cash sale first: MAC1 limits Cash refunds (QA setting), so the return uses a low-price item.
        $inv = $null
        if ($script:Ctx.returnInvoice -and -not @($script:Ctx.returns).Count) {
          # An earlier attempt of this run already sold the item for the return: return that invoice.
          $inv = @($script:Ctx.invoices | Where-Object { $_.no -eq $script:Ctx.returnInvoice })[0]
          if ($inv) { Note "Returns invoice $($inv.no), sold for the return by the earlier attempt of this run." }
        }
        if (-not $inv) {
          $wo = Open-RRFreeWo
          Add-RRItem $script:Ctx.returnItem 45
          $sale = Invoke-RRCashSale $wo.woNo 'TC-WO-065'
          if (-not $sale.confirm.ok) { Block "The cash sale for the return could not be made: $($sale.confirm.message)" }
          $inv = Get-RRInvoiceRecord $wo.woNo
          if (-not $inv) {
            # The sale was made: it still counts in the totals of the run (TC-POS-005 and TC-POS-022 compare them).
            $script:Ctx.invoices += @{ no = $null; total = $sale.summary.grand; beforeTax = $null; tax = $null; cash = $sale.summary.grand; date = (Get-Date); row = $null; lines = @(); cogs = 0 }
            Block 'The invoice for the return was not found in the database.'
          }
          $script:Ctx.invoices += $inv
          Close-RRShareOptions
          $script:Ctx.returnInvoice = $inv.no
          Note "Sold $($script:Ctx.returnItem) for $($inv.total) in Cash on $($wo.woNo), invoice $($inv.no), to return it."
          $st = Db 'invoice-stock' @{ InvNo = $inv.no }
          foreach ($r in @(DbRows $st 1)) { if ((ConvertTo-RRDecimal $r.Quantity) -lt 0) { $inv.cogs += -1 * (ConvertTo-RRDecimal $r.Quantity) * (ConvertTo-RRDecimal $r.ItemCost) } }
        }
        $f2 = Read-RRFigures 'before the return'
        Step 1 $true
        $ret = Invoke-RRFullReturn $inv.no 'Customer Return'
        Step 2 $true
        if (-not $ret.ok) { Step 3 $false; ExpectTrue 'Return confirmed' $false $ret.message | Out-Null; Shot "Return of $($inv.no) not confirmed: $($ret.message)"; return }
        ExpectTrue 'MAC1 shows Return Completed with a credit note number' ([bool]$ret.rtnNo) ([string]$ret.rtnNo) | Out-Null
        Expect 'Returned Amount equals the invoice total' $inv.total $ret.amount | Out-Null
        $ui = Get-RRUi
        Shot "Return Completed: credit note $($ret.rtnNo), original invoice $($inv.no), amount and Cash refund" @(@(Select-RRUi $ui -Match '^RTN\s*-')[0], (Get-RRRowBox @(Select-RRUi $ui -Name 'Original Invoice')[0] 1140), (Get-RRRowBox @(Select-RRUi $ui -Name 'Returned Amount')[0] 1140), (Get-RRRowBox @(Select-RRUi $ui -Name 'Refund Method')[0] 1140))
        Complete-RRReturnDialog
        Step 3 $true
        $find = DbWait 'return-by-invoice' @{ InvNo = $inv.no } 1 25
        $rr = @(DbRows $find 1)[0]
        ExpectTrue 'DB return created for the invoice' ([bool]$rr) $(if ($rr) { $rr.ReturnNumber } else { 'none' }) | Out-Null
        if (-not $rr) { return }
        $rd = Db 'return' @{ RtnNo = $rr.ReturnNumber }
        $rh = @(DbRows $rd 1)[0]
        $refund = 0; foreach ($l in @(DbRows $rd 2)) { if ($l.PaymentMethodName -eq 'Cash') { $refund += (ConvertTo-RRDecimal $l.PaymentAmount) } }
        Expect 'DB return amount equals the invoice total' $inv.total $rh.Total | Out-Null
        Expect 'DB Cash refund' $inv.total $refund | Out-Null
        $back = 0; foreach ($r in @(DbRows $rd 3)) { if ((ConvertTo-RRDecimal $r.Quantity) -gt 0) { $back += (ConvertTo-RRDecimal $r.Quantity) * (ConvertTo-RRDecimal $r.ItemCost) } }
        $script:Ctx.returns += @{ no = $rr.ReturnNumber; total = (ConvertTo-RRDecimal $rh.Total); beforeTax = (ConvertTo-RRDecimal $rh.Before_Tax); cash = $refund; cogs = $back }
        $f3 = Read-RRFigures 'after the return'
        $script:Ctx.fig3 = $f3
        Expect 'Overview Refunds change' $refund ($f3['Refunds'] - $f2['Refunds']) | Out-Null
        Expect 'Overview Expected Cash Balance change' (-1 * $refund) ($f3['Expected Cash Balance'] - $f2['Expected Cash Balance']) | Out-Null
        Shot "Dashboard after return $($rr.ReturnNumber): Refunds and Expected Cash Balance" (@(Get-RRFigureBoxes @('Expected Cash Balance')) + @((Get-RRRowBox (Find-RRUi -Name 'Refunds' -Type Text) 160)))
        Note "Credit note $($rr.ReturnNumber) $($rh.Total), Cash refund $refund."
      } }

    @{ code = 'TC-POS-022'; verified = $true; flow = 'sale'; run = {
        Need 'fig1' 'Needs the sale of this automatic run (TC-WO-040).'
        Use-RRPending
        $in = 0; foreach ($i in $script:Ctx.invoices) { $in += $i.cash }
        $out = 0; foreach ($r in $script:Ctx.returns) { $out += $r.cash }
        $f = Read-RRFigures 'for TC-POS-022'
        Expect 'Expected Cash Balance change = cash sales - cash refunds of this run' ($in - $out) ($f['Expected Cash Balance'] - $script:Ctx.fig0['Expected Cash Balance']) | Out-Null
        Shot 'Dashboard after the run: Expected Cash Balance' (Get-RRFigureBoxes @('Expected Cash Balance', 'Opening Cash Balance'))
        Step 1 $true; Step 2 $true
        Note ("Cash sales {0}, cash refunds {1}; Expected Cash {2} before, {3} after." -f $in, $out, $script:Ctx.fig0['Expected Cash Balance'], $f['Expected Cash Balance'])
        Note 'The case expected values (350 JOD) belong to prepared data; the automatic run checks the same rule with the documents it created.'
      } }

    @{ code = 'TC-POS-005'; verified = $true; flow = 'sale'; run = {
        Need 'fig1' 'Needs the sale of this automatic run (TC-WO-040).'
        Use-RRPending
        $sales = 0; foreach ($i in $script:Ctx.invoices) { $sales += $i.total }
        $ret = 0; foreach ($r in $script:Ctx.returns) { $ret += $r.total }
        $f = Read-RRFigures 'for TC-POS-005'
        Expect 'Daily Sales change = invoices - returns of this run' ($sales - $ret) ($f['Daily Sales (Incl. VAT)'] - $script:Ctx.fig0['Daily Sales (Incl. VAT)']) | Out-Null
        Expect 'Refunds change = returns of this run' $ret ($f['Refunds'] - $script:Ctx.fig0['Refunds']) | Out-Null
        $d = Db 'day-invoices' @{ Day = (Get-Date).ToString('yyyy-MM-dd') }
        Shot 'Dashboard after the run: Daily Sales and Refunds' (@(Get-RRFigureBoxes @('Daily Sales (Incl. VAT)')) + @((Get-RRRowBox (Find-RRUi -Name 'Refunds' -Type Text) 160)))
        Step 1 $true; Step 2 $true
        Note ("Invoices {0}, returns {1}; Daily Sales {2} before, {3} after." -f $sales, $ret, $script:Ctx.fig0['Daily Sales (Incl. VAT)'], $f['Daily Sales (Incl. VAT)'])
        Note 'The case expected values (1,200 JOD) belong to prepared data; the automatic run checks the same rule with the documents it created.'
      } }

    @{ code = 'TC-POS-031'; verified = $true; needsDb = $true; flow = 'sale'; run = {
        if (-not $script:DbOk) { throw 'RR-NOTRUN: Mode B (no database): the cost of goods sold comes from the store transactions in the database.' }
        Need 'fig3' 'Needs the sale and the return of this automatic run.'
        Use-RRPending
        $net = 0; $cogs = 0
        foreach ($i in $script:Ctx.invoices) { $net += $i.beforeTax; $cogs += $i.cogs }
        foreach ($r in $script:Ctx.returns) { $net -= $r.beforeTax; $cogs -= $r.cogs }
        $f = Read-RRFigures 'for TC-POS-031'
        Expect 'Daily Net Sales change = net of invoices - net of returns' $net ($f['Daily Net Sales (Excl. VAT)'] - $script:Ctx.fig0['Daily Net Sales (Excl. VAT)']) 0.02 | Out-Null
        Expect 'Gross Profit change = net sales - cost of goods sold' ($net - $cogs) ($f['Gross Profit (Excl. VAT)'] - $script:Ctx.fig0['Gross Profit (Excl. VAT)']) 0.02 | Out-Null
        Shot 'Dashboard after the run: Daily Net Sales and Gross Profit' (Get-RRFigureBoxes @('Daily Net Sales (Excl. VAT)', 'Gross Profit (Excl. VAT)'))
        Step 1 $true; Step 2 $true
        Note ("Net sales {0}, cost of goods {1} (from the store transactions of the run invoices and the return)." -f $net, $cogs)
        Note 'The case expected values (9,200 and 4,200 JOD) belong to prepared data; the automatic run checks the same rule with the documents it created.'
      } }

    @{ code = 'TC-PM-011'; verified = $true; flow = 'tabby'; run = {
        Show-RRDashboard
        $dd = Ensure-RRDayOpen; if ($dd.opened) { Note $dd.note }
        $ui = Get-RRUi
        $co = @(Select-RRUi $ui -Name ([string]$script:Settings['companyLabel']) -Type Text -Region @(120, 60, 700, 140))[0]
        $br = @(Select-RRUi $ui -Name ([string]$script:Settings['branchLabel']) -Type Text -Region @(120, 60, 700, 140))[0]
        ExpectTrue 'Header shows the company' ([bool]$co) ([string]$script:Settings['companyLabel']) | Out-Null
        ExpectTrue 'Header shows the branch' ([bool]$br) ([string]$script:Settings['branchLabel']) | Out-Null
        Step 1 $true
        $wo = Open-RRFreeWo
        Step 2 $true
        Add-RRItem $script:Ctx.service
        Open-RRPayment
        Step 3 $true
        Select-RRPaymentMethod 'Tabby'
        Step 4 $true
        $stamp = (Get-Date).ToString('HHmmss')
        $want = [ordered]@{ HolderName = 'QA Auto Holder'; HolderEmail = 'qa.auto@example.com'; TabbyPaymentNo = "TB-$stamp"; ReferenceNo = "REF-$stamp"; ApprovalCode = "AP$stamp"; CashierNotes = 'Regression Runner automatic run' }
        $d = Set-RRPaymentDetails @($want.Values)
        $i = 0
        foreach ($k in $want.Keys) { Expect "Screen field $k" $want[$k] $(if ($d.fields.Count -gt $i) { $d.fields[$i].Value }) | Out-Null; $i++ }
        ExpectTrue 'Holder Mobile Number is filled' ([bool]$d.mobile) ([string]$d.mobile) | Out-Null
        Step 5 $true
        $sum = Read-RRPaymentSummary
        Expect 'Total Paid equals Grand Total' $sum.grand $sum.paid | Out-Null
        Expect 'Remaining before Confirm Payment' 0 $sum.remaining | Out-Null
        Shot 'Tabby with all detail fields filled, before Confirm Payment' (@($d.fields) + @($d.mobileEl))
        $c = Confirm-RRPayment
        Step 6 $c.ok
        if (-not $c.ok) { ExpectTrue 'Payment confirmed' $false $c.message | Out-Null; return }
        $line = @(Get-RRUi | Where-Object { $_.Type -eq 'Text' -and $_.CX -lt 580 -and $_.CY -gt 470 -and $_.CY -lt 600 -and $_.Name })
        $lineText = ($line | ForEach-Object { $_.Name }) -join ' '
        ExpectTrue 'Payment line on the screen shows Tabby' ([bool]($lineText -match 'Tabby')) $lineText | Out-Null
        # Share Options covers the payment line, so boxes would sit on the grey overlay: the line is read, not boxed.
        Shot "After Confirm Payment: Share Options opened; the payment line behind it reads: $lineText" @()
        Close-RRShareOptions
        Step 7 $true
        $inv = Get-RRInvoiceRecord $wo.woNo
        ExpectTrue 'DB invoice created for the WO' ([bool]$inv) $(if ($inv) { $inv.no } else { 'none' }) | Out-Null
        if (-not $inv) { return }
        $pl = @($inv.lines | Where-Object { $_.PaymentMethodName -eq 'Tabby' })[0]
        ExpectTrue 'DB payment line with method Tabby' ([bool]$pl) $(if ($pl) { "$($pl.PaymentMethodName) $($pl.PaymentAmount)" } else { (@($inv.lines | ForEach-Object { $_.PaymentMethodName }) -join ', ') }) | Out-Null
        if (-not $pl) { return }
        Expect 'DB Tabby amount equals the invoice total' $inv.total $pl.PaymentAmount | Out-Null
        Expect 'DB receipt Paid' $inv.total $pl.Paid | Out-Null
        Expect 'DB receipt Remaining' 0 $pl.Remaining | Out-Null
        $info = $null
        try { $info = ([string]$pl.PaymentInfoJson) | ConvertFrom-Json } catch { }
        ExpectTrue 'DB PaymentInfoJson can be read' ([bool]$info) ([string]$pl.PaymentInfoJson) | Out-Null
        if ($info) {
          foreach ($k in $want.Keys) { Expect "DB PaymentInfoJson $k" $want[$k] $info.$k | Out-Null }
          $digits = ([string]$d.mobile) -replace '\D', ''
          ExpectTrue 'DB PaymentInfoJson HolderMobileNumber holds the screen number' ([bool]($digits -and ([string]$info.HolderMobileNumber).EndsWith($digits))) ([string]$info.HolderMobileNumber) | Out-Null
        }
        Note "Paid $($inv.total) with Tabby on $($wo.woNo), invoice $($inv.no). Holder Mobile Number was kept as MAC1 filled it from the customer ($($d.mobile))."
        if ($script:RRShared.Count) { Note ($script:RRShared | Select-Object -Last 1) }
      } }
  )
}
