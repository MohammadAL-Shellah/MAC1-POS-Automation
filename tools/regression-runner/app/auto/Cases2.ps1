# Automatic cases written from the DevOps steps and the Run 84 notes, not tried on MAC1 yet
# (verified = $false). Until a case is verified, a mismatch is reported as Needs investigation, never
# as Failed, because it can come from the automation itself. Keep this file ASCII only.

. (Join-Path $PSScriptRoot 'Mac1Flows2.ps1')

# ---------------------------------------------------------------- shared steps of these cases
# The payment screen of a work order of this run with the service in the cart (reused when it is open).
function Enter-RRPayScreen {
  # The open payment screen is reused, unless a field shows an error left by a negative case.
  if ($script:Ctx.payWo -and (Find-RRUi -Name 'Grand Total With Tax') -and (Get-RRWoNumber) -eq $script:Ctx.payWo -and -not (Get-RRFieldErrors)) { return $script:Ctx.payWo }
  $wo = Start-RRRunWo
  Add-RRItem $script:Ctx.service
  Open-RRPayment
  $script:Ctx.payWo = $wo.woNo
  return $wo.woNo
}

# The cart work order of TC-WO-011 (Ctx.cartWo) on the screen. After a case that did not pass the tool goes
# back to the dashboard (the work order is kept as a draft): open it again from its vehicle.
function Enter-RRCartWo {
  if ((Get-RRWoNumber) -eq $script:Ctx.cartWo -and (Find-RRUi -Type Edit -Prefix 'Search by item name')) { return }
  Write-RRAutoLog "Back to the work order $($script:Ctx.cartWo) of this run"
  Show-RRDashboard
  $wo = Open-RRWorkOrder $script:Ctx.plate $script:Ctx.bay
  if ($wo.woNo -ne $script:Ctx.cartWo) { Block "The work order $($script:Ctx.cartWo) of TC-WO-011 could not be opened again (MAC1 opened $($wo.woNo))." }
}

# Pays what is left on the payment screen in Cash and closes Share Options. Returns the invoice record.
function Complete-RRCashPayment([string]$WoNo) {
  Select-RRPaymentMethod 'Cash'
  $left = (Read-RRPaymentSummary).remaining
  if ($left -and (Read-RRPayAmount) -ne $left) { Set-RRPayAmount $left | Out-Null }
  $c = Confirm-RRPayment
  if (-not $c.ok) { throw "The Cash payment that closes $WoNo was not accepted: $($c.message)" }
  Close-RRShareOptions
  if ($script:Ctx.payWo -eq $WoNo) { $script:Ctx.payWo = $null }
  return (Get-RRInvoiceRecord $WoNo)
}

# Rows of the Payment lines query for a work order, with the parsed PaymentInfoJson.
function Get-RRPayLines([string]$WoNo) {
  $pay = DbWait 'wo-payment' @{ WoNo = $WoNo } 2 25
  return @(DbRows $pay 2 | ForEach-Object {
      $info = $null
      try { $info = ([string]$_.PaymentInfoJson) | ConvertFrom-Json } catch { }
      $_ | Add-Member -NotePropertyName Info -NotePropertyValue $info -Force -PassThru
    })
}

# Checks that every typed value is saved in PaymentInfoJson, under its expected key when one is known.
function Test-RRInfoJson($Info, $Spec, $Typed) {
  foreach ($s in $Spec) {
    $v = [string]$Typed[$s.label]
    if (-not $v) { continue }
    if ($s.key) { Expect "DB PaymentInfoJson $($s.key)" $v $(if ($Info) { $Info.($s.key) }) | Out-Null }
    else {
      $hit = $null
      if ($Info) { $hit = @($Info.PSObject.Properties | Where-Object { [string]$_.Value -eq $v })[0] }
      ExpectTrue "DB PaymentInfoJson holds '$($s.label)'" ([bool]$hit) $(if ($hit) { "key $($hit.Name)" } else { 'not found' }) | Out-Null
    }
  }
}

# The six new methods: screen labels (regex) in screen order, the expected JSON key and a test value.
function Get-RRMethodSpec([string]$Method) {
  $st = (Get-Date).ToString('HHmmss')
  switch ($Method) {
    'Tabby' { return @(@{ label = 'Holder Name'; key = 'HolderName'; value = 'QA Auto Holder' }, @{ label = 'Email'; key = 'HolderEmail'; value = 'qa.auto@example.com' },
        @{ label = 'Tabby Payment'; key = 'TabbyPaymentNo'; value = "TB-$st" }, @{ label = 'Reference'; key = 'ReferenceNo'; value = "REF-$st" },
        @{ label = 'Approval'; key = 'ApprovalCode'; value = "AP$st" }, @{ label = 'Notes'; key = 'CashierNotes'; value = 'Regression Runner automatic run' }) }
    'Tamara' { return @(@{ label = 'Holder Name'; key = 'HolderName'; value = 'QA Auto Holder' }, @{ label = 'Email'; key = 'HolderEmail'; value = 'qa.auto@example.com' },
        @{ label = 'Order'; key = $null; value = "TM-$st" }, @{ label = 'Reference'; key = 'ReferenceNo'; value = "REF-$st" },
        @{ label = 'Approval'; key = 'ApprovalCode'; value = "AP$st" }, @{ label = 'Notes'; key = 'CashierNotes'; value = 'Regression Runner automatic run' }) }
    'MISPay' { return @(@{ label = 'Holder Name'; key = 'HolderName'; value = 'QA Auto Holder' }, @{ label = 'Transaction'; key = 'MISPayTransactionNo'; value = "MP-$st" },
        @{ label = 'Approval'; key = 'ApprovalCode'; value = "AP$st" }, @{ label = 'Reference'; key = 'ReferenceNo'; value = "REF-$st" },
        @{ label = 'Notes'; key = 'CashierNotes'; value = 'Regression Runner automatic run' }) }
    'stc Qitaf' { return @(@{ label = 'Member'; key = 'QitafMemberNumber'; value = "QM$st" }, @{ label = 'Holder Name'; key = 'HolderName'; value = 'QA Auto Holder' },
        @{ label = 'Transaction Reference'; key = 'TransactionReferenceNo'; value = "TR-$st" }, @{ label = 'Approval'; key = 'ApprovalCode'; value = "AP$st" },
        @{ label = 'Notes'; key = 'CashierNotes'; value = 'Regression Runner automatic run' }) }
    'Al Rajhi Mokafaa' { return @(@{ label = 'Holder Name'; key = 'HolderName'; value = 'QA Auto Holder' }, @{ label = 'Member'; key = 'MokafaaMemberNumber'; value = "MM$st" },
        @{ label = 'Transaction Reference'; key = 'TransactionReferenceNo'; value = "TR-$st" }, @{ label = 'Approval'; key = 'ApprovalCode'; value = "AP$st" },
        @{ label = 'Notes'; key = 'CashierNotes'; value = 'Regression Runner automatic run' }) }
    'Tasheel' { return @(@{ label = 'Holder Name'; key = 'HolderName'; value = 'QA Auto Holder' }, @{ label = 'National'; key = 'NationalIdIqama'; value = "1$((Get-Date).ToString('MMddHHmmss'))" },
        @{ label = 'Contract'; key = 'ContractNumber'; value = "CN-$st" }, @{ label = 'Approval'; key = 'ApprovalCode'; value = "AP$st" },
        @{ label = 'Notes'; key = 'CashierNotes'; value = 'Regression Runner automatic run' }) }
  }
  throw "No field list for the method $Method."
}

# A full payment of a new work order with one of the new methods, all fields filled (TC-PM-012 to 016).
function Invoke-RRNewMethodCase([string]$Method) {
  Show-RRDashboard
  $dd = Ensure-RRDayOpen; if ($dd.opened) { Note $dd.note }
  Step 1 $true
  $woNo = Enter-RRPayScreen
  Step 2 $true; Step 3 $true
  Select-RRPaymentMethod $Method
  Step 4 $true
  $spec = Get-RRMethodSpec $Method
  $want = [ordered]@{}
  foreach ($s in $spec) { $want[$s.label] = $s.value }
  $f = Set-RRFields $want
  foreach ($k in $want.Keys) { Expect "Screen field $k" $want[$k] $f.values[$k] | Out-Null }
  $mob = Find-RRUi -Type Edit -Prefix 'Holder Mobile'
  ExpectTrue 'Holder Mobile Number is filled' ([bool]($mob -and $mob.Value)) $(if ($mob) { [string]$mob.Value } else { 'field not found' }) | Out-Null
  Step 5 $true
  $sum = Read-RRPaymentSummary
  Expect 'Remaining before Confirm Payment' 0 $sum.remaining | Out-Null
  Shot "$Method with all detail fields filled, before Confirm Payment" (@($f.els) + @($mob))
  $c = Confirm-RRPayment
  Step 6 $c.ok
  if (-not $c.ok) { ExpectTrue 'Payment confirmed' $false $c.message | Out-Null; return }
  $lines = @(Get-RRPaymentLines)
  ExpectTrue "Payment line on the screen shows $Method" ([bool](@($lines | Where-Object { $_.Text -match [regex]::Escape($Method) }).Count)) ((@($lines | ForEach-Object { $_.Text })) -join ' / ') | Out-Null
  Shot "After Confirm Payment: $Method payment line and Share Options" @($lines | ForEach-Object { $_.El })
  Close-RRShareOptions
  $script:Ctx.payWo = $null
  Step 7 $true
  $pl = @(Get-RRPayLines $woNo)
  $line = @($pl | Where-Object { $_.PaymentMethodName -eq $Method })[0]
  ExpectTrue "DB payment line with method $Method" ([bool]$line) ((@($pl | ForEach-Object { "$($_.PaymentMethodName) $($_.PaymentAmount)" })) -join ', ') | Out-Null
  if (-not $line) { return }
  Expect 'DB receipt Remaining' 0 $line.Remaining | Out-Null
  Expect 'DB receipt Paid equals the payment amount' $line.PaymentAmount $line.Paid | Out-Null
  Test-RRInfoJson $line.Info $spec $want
  if ($mob -and $mob.Value -and $line.Info) {
    $digits = ([string]$mob.Value) -replace '\D', ''
    ExpectTrue 'DB PaymentInfoJson HolderMobileNumber holds the screen number' ([bool]([string]$line.Info.HolderMobileNumber).EndsWith($digits)) ([string]$line.Info.HolderMobileNumber) | Out-Null
  }
  Note "Paid $($line.PaymentAmount) with $Method on $woNo, invoice $($line.InvoiceNumber). Holder Mobile Number kept as MAC1 filled it from the customer."
}

# Overview payment method list: amount after a method name in the Value per payment method card.
function Read-RRMethodValue([string]$Method) {
  return (Read-RRAmount $Method @(780, 660, 1330, 1000) 0 120)
}

# Numbers on the row of a label (for tables of the Cash tab): whole part plus its decimals.
# Scrolls the screen down until a row label is shown (tables below the fold, such as the Payment Methods
# table of the Cash tab). Returns the label element or $null.
function Show-RRRow([string]$Label) {
  for ($i = 0; $i -lt 6; $i++) {
    $l = @(Get-RRUi | Where-Object { $_.Type -eq 'Text' -and $_.Name -and $_.Name.Trim() -ieq $Label -and $_.CY -lt 990 } | Sort-Object CY)[0]
    if ($l) { return $l }
    Invoke-RRWheel 960 800 -360
    Start-Sleep -Milliseconds 700
  }
  return $null
}

function Read-RRRowNumbers([string]$Label) {
  $ui = Get-RRUi
  $l = @($ui | Where-Object { $_.Type -eq 'Text' -and $_.Name.Trim() -ieq $Label } | Sort-Object CY)[0]
  if (-not $l) { return @() }
  $parts = @($ui | Where-Object { $_.Type -eq 'Text' -and [Math]::Abs($_.CY - $l.CY) -le 9 -and $_.X -gt $l.X + $l.W - 5 } | Sort-Object X)
  $nums = @(); $cur = ''
  foreach ($p in $parts) {
    if ($p.Name -match '^-?[\d,]+$') { if ($cur) { $nums += (ConvertTo-RRDecimal $cur) }; $cur = $p.Name }
    elseif ($p.Name -match '^\.\d+$' -and $cur) { $cur += $p.Name; $nums += (ConvertTo-RRDecimal $cur); $cur = '' }
  }
  if ($cur) { $nums += (ConvertTo-RRDecimal $cur) }
  return $nums
}

# Voids the work order on the screen: Cart Actions, Void work order, Confirm.
function Invoke-RRVoidWo {
  $voided = ''; try { $voided = [string](Get-RRWoNumber) } catch { }
  $script:RRLastVoidedWo = $voided
  Invoke-RRWoMenu 'Cart Actions' 'Void work order'
  $c = Confirm-RRDialog @('Confirm', 'Yes', 'Ok')
  if (-not $c) { throw 'The void confirmation did not appear.' }
  # MAC1 1.2.604 shows Loading for about 30 s after a void before the dashboard (seen 2026-12-20, every void).
  # After the void MAC1 goes to the dashboard, or, when other work orders are open in its tabs, it opens the
  # next one (seen 2026-12-20: TO_11000371 shown after voiding TO_11000488). Both end the wait; the other work
  # order is left as it is.
  $moved = { $n = ''; try { $n = [string](Get-RRWoNumber) } catch { }; [bool]($voided -and $n -and $n -ne $voided) }
  for ($i = 0; $i -lt 45 -and -not (Test-RRDashboard) -and -not (& $moved); $i++) { Start-Sleep -Seconds 1 }
  if (& $moved) { Write-RRAutoLog "After the void MAC1 shows the next open work order $(Get-RRWoNumber) (not touched)."; return }
  # Still not back: MAC1 may hang on Loading for minutes; wait for it (no click), then look again.
  if (-not (Test-RRDashboard) -and (Wait-RRMac1Responsive 'after the void')) {
    for ($i = 0; $i -lt 15 -and -not (Test-RRDashboard); $i++) { Start-Sleep -Seconds 1 }
  }
}

# Before the run ends: pay or void what this run left open.
function Complete-RRAutoRun {
  if ($script:Ctx.payWo) {
    try {
      Add-RRLog "Closing the open work order $($script:Ctx.payWo) of this run with a Cash payment."
      if (-not ((Find-RRUi -Name 'Grand Total With Tax') -and (Get-RRWoNumber) -eq $script:Ctx.payWo)) {
        Show-RRDashboard
        $wo = Open-RRWorkOrder $script:Ctx.plate $script:Ctx.bay
        if ($wo.woNo -ne $script:Ctx.payWo) { throw "MAC1 opened $($wo.woNo)." }
        Open-RRPayment
      }
      $inv = Complete-RRCashPayment $script:Ctx.payWo
      Add-RRLog "Closed with invoice $(if ($inv) { $inv.no })."
    } catch { Add-RRLog "The open work order $($script:Ctx.payWo) could not be closed: $($_.Exception.Message). Close it in MAC1." }
  }
  if ($script:Ctx.visWo) {
    try {
      Add-RRLog "Voiding the work order $($script:Ctx.visWo) of the VIS cases."
      if ((Get-RRWoNumber) -ne $script:Ctx.visWo) {
        Show-RRDashboard
        $wo = Open-RRWorkOrder $script:Ctx.visPlate $script:Ctx.bay
        if ($wo.woNo -ne $script:Ctx.visWo) { throw "MAC1 opened $($wo.woNo)." }
      }
      Invoke-RRVoidWo
      $script:Ctx.visWo = $null
    } catch { Add-RRLog "The VIS work order could not be voided: $($_.Exception.Message). Void or pay it in MAC1." }
  }
  try { Show-RRDashboard } catch { }
}

# Opens the Vehicle Advisory of the work order on the screen.
function Open-RRVehicleAdvisory {
  Invoke-RRWoMenu 'Cart Actions' 'Vehicle Advisory'
  Start-Sleep -Seconds 3
}

# Turns on Filter Items > Compatible with the vehicle > Apply.
function Set-RRCompatibleFilter {
  Invoke-RRClick -Name 'Filter Items' -Type Text -WaitMs 1800 | Out-Null
  $sw = Wait-RRUi -Name 'Compatible with the vehicle' -TimeoutSec 8
  $toggle = @(Get-RRUi | Where-Object { $_.Type -in @('Button', 'CheckBox') -and [Math]::Abs($_.CY - $sw.CY) -le 14 -and $_.CX -gt $sw.CX } | Sort-Object CX)[0]
  if ($toggle) { Invoke-RRClickAt $toggle.CX $toggle.CY 900 } else { Invoke-RRClickAt $sw.CX $sw.CY 900 }
  Invoke-RRClick -Name 'Apply' -WaitMs 2500 | Out-Null
  # Turning the last filter off leaves Apply disabled and the panel open (seen 2026-12-20): Reset clears the
  # catalog filter (screen only), then the panel is closed with its X if it is still open.
  if (Find-RRUi -Name 'Price Range' -Type Text -Region @(0, 80, 380, 140)) {
    $rs = Find-RRUi -Name 'Reset' -Type Button -Region @(0, 900, 380, 1032)
    if ($rs) { Write-RRAutoLog "Click 'Reset' (filter panel)"; Invoke-RRClickAt $rs.CX $rs.CY 2000 }
    if (Find-RRUi -Name 'Price Range' -Type Text -Region @(0, 80, 380, 140)) { Clear-RROverlays }
  }
}

# Titles of the item cards shown in the work order catalog.
function Get-RRCatalogTitles {
  $ui = Get-RRUi
  # The item code under each title: TO_11000006 style, or a part number such as 1520865F0E (Battery 70Ah,
  # seen live 2026-12-20) or QAINT1114S: one word of 5+ letters and digits with at least one digit.
  $codes = @($ui | Where-Object { $_.Type -eq 'Text' -and $_.CX -lt 1390 -and $_.CY -gt 250 -and $_.Name -and ($_.Name.Trim() -match '^[A-Z]{2}_\d+' -or ($_.Name.Trim() -match '^[A-Za-z0-9_-]{5,}$' -and $_.Name.Trim() -match '\d' -and $_.Name.Trim() -notmatch '^\d+$')) })
  return @($codes | ForEach-Object {
      $c = $_
      @($ui | Where-Object { $_.Type -eq 'Text' -and $_.Name -and [Math]::Abs($_.CX - $c.CX) -le 4 -and $_.CY -lt $c.CY -and $_.CY -gt $c.CY - 60 } | Sort-Object CY)[0]
    } | Where-Object { $_ } | ForEach-Object { $_.Name.Trim() })
}

function Start-RRVisWo {
  if (-not $script:Ctx.visPlate) { $script:Ctx.visPlate = Get-RRSet 'autoVisPlate' '1111BBB' }
  if ($script:Ctx.visWo -and (Get-RRWoNumber) -eq $script:Ctx.visWo) { return $script:Ctx.visWo }
  $wo = Start-RRRunWo $script:Ctx.visPlate
  $script:Ctx.visWo = $wo.woNo
  return $wo.woNo
}

# ---------------------------------------------------------------- the cases
function Get-RRAutoCases2 {
  return @(
    # ---------- payment methods (story 2469)
    @{ code = 'TC-PM-001'; flow = 'pm'; verified = $true; run = {
        Show-RRDashboard
        $dd = Ensure-RRDayOpen; if ($dd.opened) { Note $dd.note }
        Step 1 $true
        Enter-RRPayScreen | Out-Null
        Step 2 $true; Step 3 $true
        $want = @('Cash', 'Credit Card', 'Hala', 'MISPay', 'Tamara', 'Tabby', 'Al Rajhi Mokafaa', 'stc Qitaf', 'Tasheel')
        $ui = Get-RRUi
        $cards = @()
        foreach ($m in $want) { $e = @(Select-RRUi $ui -Name $m -Type Text -Region @(590, 130, 1920, 360))[0]; ExpectTrue "Payment card $m" ([bool]$e) $m | Out-Null; if ($e) { $cards += $e } }
        foreach ($m in @('Mada', 'Visa', 'Master', 'Mastercard')) { ExpectTrue "No separate card $m" (-not @(Select-RRUi $ui -Name $m -Type Text -Region @(590, 130, 1920, 360)).Count) $m | Out-Null }
        Shot 'Payment screen: the nine payment method cards' $cards
        Step 4 $true
      } }

    @{ code = 'TC-PM-002'; flow = 'pm'; verified = $true; run = {
        Enter-RRPayScreen | Out-Null
        Step 1 $true; Step 2 $true; Step 3 $true
        $ui = Get-RRUi
        $boxes = @()
        foreach ($m in @('Tabby', 'Tamara', 'MISPay', 'stc Qitaf', 'Al Rajhi Mokafaa', 'Tasheel')) {
          $t = @(Select-RRUi $ui -Name $m -Type Text -Region @(590, 130, 1920, 360))[0]
          $img = $null
          if ($t) { $img = @($ui | Where-Object { $_.Type -eq 'Image' -and [Math]::Abs($_.CX - $t.CX) -le 40 -and $_.CY -lt $t.CY -and $_.CY -gt $t.CY - 60 -and $_.W -ge 16 })[0] }
          ExpectTrue "Icon above $m" ([bool]$img) $(if ($img) { "$($img.W)x$($img.H)" } else { 'none' }) | Out-Null
          if ($img) { $boxes += $img }
        }
        Shot 'Payment screen: the icons of the six new methods' $boxes
        Step 4 $true
      } }

    @{ code = 'TC-PM-012'; flow = 'pm'; verified = $true; run = { Invoke-RRNewMethodCase 'Tamara' } }
    @{ code = 'TC-PM-013'; flow = 'pm'; verified = $true; run = { Invoke-RRNewMethodCase 'MISPay' } }
    @{ code = 'TC-PM-014'; flow = 'pm'; verified = $true; run = { Invoke-RRNewMethodCase 'stc Qitaf' } }
    @{ code = 'TC-PM-015'; flow = 'pm'; verified = $true; run = { Invoke-RRNewMethodCase 'Al Rajhi Mokafaa' } }
    @{ code = 'TC-PM-016'; flow = 'pm'; verified = $true; run = { Invoke-RRNewMethodCase 'Tasheel' } }

    @{ code = 'TC-PM-017'; flow = 'pm'; verified = $true; run = {
        Step 1 $true
        foreach ($m in @('Tamara', 'Tabby', 'MISPay', 'Tasheel', 'stc Qitaf', 'Al Rajhi Mokafaa')) {
          $woNo = Enter-RRPayScreen
          Select-RRPaymentMethod $m
          $nameOnly = $m -notin @('stc Qitaf', 'Al Rajhi Mokafaa')
          $want = [ordered]@{ 'Holder Name' = $(if ($nameOnly) { 'QA Required Only' } else { '' }) }
          Set-RRFields $want | Out-Null
          $c = Confirm-RRPayment
          ExpectTrue "$m accepted with the required fields only" $c.ok $(if ($c.ok) { 'accepted' } else { $c.message }) | Out-Null
          if (-not $c.ok) { continue }
          Shot "$m paid with the required fields only" @()
          Close-RRShareOptions
          $script:Ctx.payWo = $null
          $line = @(Get-RRPayLines $woNo | Where-Object { $_.PaymentMethodName -eq $m })[0]
          ExpectTrue "DB $m payment line" ([bool]$line) $woNo | Out-Null
          if ($line -and $line.Info) {
            $keys = @($line.Info.PSObject.Properties | Where-Object { [string]$_.Value } | ForEach-Object { $_.Name })
            $extra = @($keys | Where-Object { $_ -notin @('HolderName', 'HolderMobileNumber') })
            ExpectTrue "DB $m PaymentInfoJson holds only the filled fields" (-not $extra.Count) ($keys -join ', ') | Out-Null
            if (-not $nameOnly) { ExpectTrue "DB $m has no Holder Name" (-not [string]$line.Info.HolderName) ([string]$line.Info.HolderName) | Out-Null }
          }
        }
        Step 2 $true; Step 3 $true; Step 4 $true; Step 5 $true
      } }

    @{ code = 'TC-PM-019'; flow = 'pm'; verified = $true; run = {
        $woNo = Enter-RRPayScreen
        Step 1 $true; Step 2 $true; Step 3 $true
        foreach ($m in @('Tabby', 'Tamara', 'MISPay', 'stc Qitaf', 'Al Rajhi Mokafaa', 'Tasheel')) {
          Select-RRPaymentMethod $m
          $f = Set-RRFields ([ordered]@{ 'Holder Mobile' = ''; 'Holder Name' = 'Test' })
          $before = @(Get-RRPaymentLines).Count
          $c = Confirm-RRPartPayment
          $msg = if ($c.ok) { '' } else { $c.message }
          ExpectTrue "$m without Holder Mobile Number is refused" (-not $c.ok -and $msg -match 'mobile') $(if ($c.ok) { 'accepted' } else { $msg }) | Out-Null
          Shot "$m with Holder Mobile Number empty: $msg" @($f.els)
          Close-RRMessage | Out-Null
          Expect "$m no payment line added" $before @(Get-RRPaymentLines).Count | Out-Null
        }
        Step 4 $true; Step 5 $true
        Note "The work order $woNo stays on the payment screen; the run pays it in Cash at its end."
      } }

    @{ code = 'TC-PM-020'; flow = 'pm'; verified = $true; run = {
        $woNo = Enter-RRPayScreen
        Step 1 $true; Step 2 $true; Step 3 $true
        Select-RRPaymentMethod 'Tamara'
        foreach ($bad in @('abcd', '5')) {
          $f = Set-RRFields ([ordered]@{ 'Holder Name' = 'Test'; 'Holder Mobile' = $bad })
          $before = @(Get-RRPaymentLines).Count
          $c = Confirm-RRPartPayment
          ExpectTrue "Holder Mobile Number '$bad' is refused" (-not $c.ok) $(if ($c.ok) { 'accepted' } else { $c.message }) | Out-Null
          Shot "Tamara with Holder Mobile Number '$bad': $($c.message)" @($f.els)
          Close-RRMessage | Out-Null
          Expect "No payment line added for '$bad'" $before @(Get-RRPaymentLines).Count | Out-Null
          Note "Mobile '$bad': $(if ($c.ok) { 'accepted' } else { $c.message })."
        }
        Step 4 $true; Step 5 $true
        Note 'The exact mobile format and message are to be confirmed by the business (case note).'
      } }

    @{ code = 'TC-PM-022'; flow = 'pm'; verified = $true; run = {
        $woNo = Enter-RRPayScreen
        Step 1 $true; Step 2 $true; Step 3 $true
        Select-RRPaymentMethod 'Tasheel'
        $arabic = -join ([char[]](0x0627, 0x062E, 0x062A, 0x0628, 0x0627, 0x0631, 0x0020, 0x0622, 0x0644, 0x064A))
        $notes = 'Test #1 / A-B & C'
        $f = Set-RRFields ([ordered]@{ 'Holder Name' = $arabic; 'Notes' = $notes })
        Expect 'Screen Holder Name in Arabic' $arabic $f.values['Holder Name'] | Out-Null
        Expect 'Screen Cashier Notes with special characters' $notes $f.values['Notes'] | Out-Null
        Step 4 $true
        Shot 'Tasheel with an Arabic Holder Name and special characters in Cashier Notes' @($f.els)
        $c = Confirm-RRPayment
        Step 5 $c.ok
        if (-not $c.ok) { ExpectTrue 'Payment confirmed' $false $c.message | Out-Null; return }
        Close-RRShareOptions
        $script:Ctx.payWo = $null
        $line = @(Get-RRPayLines $woNo | Where-Object { $_.PaymentMethodName -eq 'Tasheel' })[0]
        ExpectTrue 'DB Tasheel payment line' ([bool]$line) $woNo | Out-Null
        if ($line -and $line.Info) {
          Expect 'DB HolderName reads back as typed' $arabic $line.Info.HolderName | Out-Null
          Expect 'DB CashierNotes reads back as typed' $notes $line.Info.CashierNotes | Out-Null
        }
      } }

    @{ code = 'TC-PM-023'; flow = 'pm'; verified = $true; run = {
        $woNo = Enter-RRPayScreen
        Step 1 $true; Step 2 $true; Step 3 $true
        Select-RRPaymentMethod 'MISPay'
        Set-RRFields ([ordered]@{ 'Holder Name' = 'QA Auto Holder' }) | Out-Null
        Expect 'Amount typed for MISPay' 60 (Set-RRPayAmount 60) | Out-Null
        $c1 = Confirm-RRPartPayment
        ExpectTrue 'MISPay 60.00 line added' ($c1.ok -and -not $c1.final) $(if ($c1.ok) { 'line added' } else { $c1.message }) | Out-Null
        Expect 'Remaining after MISPay' 40 (Read-RRPaymentSummary).remaining | Out-Null
        Step 4 $true
        Select-RRPaymentMethod 'Al Rajhi Mokafaa'
        $before = @(Get-RRPaymentLines).Count
        $c2 = Confirm-RRPartPayment
        ExpectTrue 'Al Rajhi Mokafaa as a second digital method is refused' (-not $c2.ok) $(if ($c2.ok) { 'accepted' } else { $c2.message }) | Out-Null
        Shot "Second digital method on the same invoice: $($c2.message)" @(Get-RRPaymentLines | ForEach-Object { $_.El })
        Close-RRMessage | Out-Null
        Expect 'No second digital line added' $before @(Get-RRPaymentLines).Count | Out-Null
        Note "Message: $($c2.message)"
        Step 5 $true
        $inv = Complete-RRCashPayment $woNo
        $pl = @(Get-RRPayLines $woNo)
        $digital = @($pl | Where-Object { $_.PaymentMethodName -notin @('Cash') })
        Expect 'DB digital payment lines on the invoice' 1 $digital.Count | Out-Null
        Note "Closed with Cash 40.00: invoice $(if ($inv) { $inv.no }), lines $((@($pl | ForEach-Object { "$($_.PaymentMethodName) $($_.PaymentAmount)" })) -join ', ')."
      } }

    @{ code = 'TC-PM-024'; flow = 'pm'; verified = $true; run = {
        $woNo = Enter-RRPayScreen
        Step 1 $true; Step 2 $true; Step 3 $true
        Select-RRPaymentMethod 'stc Qitaf'
        Expect 'Amount typed for stc Qitaf' 70 (Set-RRPayAmount 70) | Out-Null
        $c1 = Confirm-RRPartPayment
        ExpectTrue 'stc Qitaf 70.00 line added' ($c1.ok -and -not $c1.final) $(if ($c1.ok) { 'line added' } else { $c1.message }) | Out-Null
        $ui = Get-RRUi
        Shot 'stc Qitaf 70.00 accepted as a part payment: payment line and Remaining 30.00' (@(Get-RRPaymentLines | ForEach-Object { $_.El }) + @((Get-RRRowBox @(Select-RRUi $ui -Name 'Remaining')[0] 570)))
        Step 4 $true
        $inv = Complete-RRCashPayment $woNo
        Step 5 $true
        $pl = @(Get-RRPayLines $woNo)
        $q = @($pl | Where-Object { $_.PaymentMethodName -eq 'stc Qitaf' })[0]
        $cash = @($pl | Where-Object { $_.PaymentMethodName -eq 'Cash' })[0]
        Expect 'DB stc Qitaf line' 70 $(if ($q) { $q.PaymentAmount }) | Out-Null
        Expect 'DB Cash line' 30 $(if ($cash) { $cash.PaymentAmount }) | Out-Null
        Expect 'DB Cash line PaymentInfoJson' '{}' $(if ($cash) { ([string]$cash.PaymentInfoJson).Trim() }) | Out-Null
        Expect 'DB Remaining' 0 $(if ($cash) { $cash.Remaining }) | Out-Null
        Note "Invoice $(if ($inv) { $inv.no }) on $woNo."
      } }

    @{ code = 'TC-PM-026'; flow = 'pm'; verified = $true; run = {
        Step 1 $true
        Open-RRDashTab 'Cash'
        $daily = Find-RRUi -Name 'Daily' -Type Text
        if ($daily) { Invoke-RRClickAt $daily.CX $daily.CY 2000 }
        $n0 = @(Read-RRRowNumbers 'Net Electronic Payments Received')
        Show-RRRow 'Tamara'
        $t0 = @(Read-RRRowNumbers 'Tamara')
        Shot 'Dashboard Cash tab, Daily, before the Tamara payment' @((Find-RRUi -Name 'Tamara' -Type Text), (Find-RRUi -Name 'Net Electronic Payments Received' -Type Text))
        Step 2 $true
        $woNo = Enter-RRPayScreen
        Step 3 $true; Step 4 $true
        Select-RRPaymentMethod 'Tamara'
        Set-RRFields ([ordered]@{ 'Holder Name' = 'QA Auto Holder' }) | Out-Null
        $c = Confirm-RRPayment
        if (-not $c.ok) { ExpectTrue 'Tamara payment confirmed' $false $c.message | Out-Null; return }
        Close-RRShareOptions
        $script:Ctx.payWo = $null
        Step 5 $true
        Open-RRDashTab 'Cash'
        $daily = Find-RRUi -Name 'Daily' -Type Text
        if ($daily) { Invoke-RRClickAt $daily.CX $daily.CY 2000 }
        $n1 = @(Read-RRRowNumbers 'Net Electronic Payments Received')
        Show-RRRow 'Tamara'
        $t1 = @(Read-RRRowNumbers 'Tamara')
        ExpectTrue 'Cash tab shows a Tamara row' ([bool]$t1.Count) ($t1 -join ' ') | Out-Null
        if ($t0.Count -and $t1.Count) { Expect 'Tamara Received change' 100 ($t1[0] - $t0[0]) | Out-Null; Expect 'Tamara Net change' 100 ($t1[-1] - $t0[-1]) | Out-Null }
        if ($n0.Count -and $n1.Count) { Expect 'Net Electronic Payments Received change' 100 ($n1[0] - $n0[0]) | Out-Null }
        $d = Db 'day' @{ Day = (Get-Date).ToString('yyyy-MM-dd') }
        $tm = @(DbRows $d 4 | Where-Object { $_.PaymentMethodName -eq 'Tamara' })[0]
        if ($tm -and $t1.Count) { Expect 'DB Tamara Received equals the Cash tab' $tm.Received $t1[0] | Out-Null }
        Shot 'Dashboard Cash tab, Daily, after the Tamara payment' @((Find-RRUi -Name 'Tamara' -Type Text), (Find-RRUi -Name 'Net Electronic Payments Received' -Type Text))
        Step 6 $true
      } }

    @{ code = 'TC-PM-028'; flow = 'pm'; verified = $true; needsDb = $true; run = {
        Step 1 $true
        $f0 = Read-RRFigures 'before the Tasheel payment'
        Step 2 $true
        $woNo = Enter-RRPayScreen
        Step 3 $true; Step 4 $true
        Select-RRPaymentMethod 'Tasheel'
        Set-RRFields ([ordered]@{ 'Holder Name' = 'QA Auto Holder' }) | Out-Null
        $c = Confirm-RRPayment
        if (-not $c.ok) { ExpectTrue 'Tasheel payment confirmed' $false $c.message | Out-Null; return }
        Close-RRShareOptions
        $script:Ctx.payWo = $null
        Step 5 $true
        $inv = Get-RRInvoiceRecord $woNo
        $f1 = Read-RRFigures 'after the Tasheel payment'
        if ($inv) {
          Expect 'Daily Sales (Incl. VAT) change' $inv.total ($f1['Daily Sales (Incl. VAT)'] - $f0['Daily Sales (Incl. VAT)']) | Out-Null
          Expect 'Daily Net Sales (Excl. VAT) change' $inv.beforeTax ($f1['Daily Net Sales (Excl. VAT)'] - $f0['Daily Net Sales (Excl. VAT)']) | Out-Null
          Expect 'Output VAT change' $inv.tax ($f1['Output VAT'] - $f0['Output VAT']) | Out-Null
          Expect 'Gross Profit change (service, no cost)' $inv.beforeTax ($f1['Gross Profit (Excl. VAT)'] - $f0['Gross Profit (Excl. VAT)']) | Out-Null
        }
        Shot 'Executive Summary after the Tasheel invoice' (Get-RRFigureBoxes @('Daily Sales (Incl. VAT)', 'Daily Net Sales (Excl. VAT)', 'Gross Profit (Excl. VAT)', 'Output VAT'))
        Step 6 $true
      } }

    @{ code = 'TC-PM-029'; flow = 'pm'; verified = $false; needsDb = $true; run = {
        # Before the sale: without the database the invoice number of the sale cannot be found for the return.
        if (-not $script:DbOk) { throw 'RR-NOTRUN: Mode B (no database): the return needs the invoice number of its sale, which only the database gives. No sale was made.' }
        Step 1 $true
        $wo = Start-RRRunWo
        Add-RRItem $script:Ctx.returnItem 45
        Open-RRPayment
        Select-RRPaymentMethod 'Tabby'
        Set-RRFields ([ordered]@{ 'Holder Name' = 'QA Auto Holder' }) | Out-Null
        $c = Confirm-RRPayment
        if (-not $c.ok) { Block "The Tabby sale to return could not be made: $($c.message)" }
        Close-RRShareOptions
        $inv = Get-RRInvoiceRecord $wo.woNo
        if (-not $inv) { Block 'The Tabby invoice to return was not found in the database.' }
        Note "Sold $($script:Ctx.returnItem) for $($inv.total) with Tabby on $($wo.woNo), invoice $($inv.no) (MAC1 limits Cash refunds, so a low-price item is returned)."
        $ret = Invoke-RRFullReturn $inv.no 'Customer Return' -ListMethods
        Step 2 $true
        if ($ret.methods) { ExpectTrue 'Only Cash is offered as refund method' ((@($ret.methods) -join ',') -eq 'Cash') (@($ret.methods) -join ', ') | Out-Null }
        if (-not $ret.ok) { ExpectTrue 'Return confirmed' $false $ret.message | Out-Null; Shot "Return of $($inv.no) not confirmed: $($ret.message)"; return }
        Shot "Return Completed for the Tabby invoice: refund method" @((Get-RRRowBox (Find-RRUi -Name 'Refund Method') 1140))
        Complete-RRReturnDialog
        $find = DbWait 'return-by-invoice' @{ InvNo = $inv.no } 1 25
        $rr = @(DbRows $find 1)[0]
        if ($rr) {
          $rd = Db 'return' @{ RtnNo = $rr.ReturnNumber }
          $lines = @(DbRows $rd 2)
          ExpectTrue 'DB refund lines are Cash only' (-not @($lines | Where-Object { $_.PaymentMethodName -ne 'Cash' }).Count -and $lines.Count) ((@($lines | ForEach-Object { "$($_.PaymentMethodName) $($_.PaymentAmount)" })) -join ', ') | Out-Null
        } else { ExpectTrue 'DB return created' $false 'none' | Out-Null }
        Step 3 $true
      } }

    # ---------- work order (cart, discount, card, void, pending)
    @{ code = 'TC-WO-003'; flow = 'wo2'; verified = $true; run = {
        Show-RRDashboard
        Open-RRMenu
        $qa = Wait-RRUi -Name 'Quick Access'
        $item = @(Select-RRUi (Get-RRUi) -Name 'Workorder' -Type Text -Region @(0, $qa.CY, 380, 1040) | Sort-Object CY)[0]
        Invoke-RRClickAt $item.CX $item.CY 2500
        Wait-RRUi -Name 'Vehicles List' -TimeoutSec 15 | Out-Null
        Invoke-RRClick -Name 'VIN Number' -Type Text -WaitMs 1200 | Out-Null
        Step 1 $true
        $edit = Wait-RRUi -Type Edit -Region @(0, 400, 960, 760)
        Clear-RREdit $edit | Out-Null
        $vin = '12222223334H66888'
        Send-RRText $vin
        Step 2 $true
        Invoke-RRClick -Name 'Search' -Type Button -WaitMs 3000 | Out-Null
        $rows = @(Get-RRUi | Where-Object { $_.Type -eq 'ListItem' -and $_.CX -gt 960 -and $_.CY -gt 150 -and $_.CY -lt 900 })
        $hit = Find-RRUi -Match ([regex]::Escape($vin)) -Region @(960, 150, 1920, 900)
        ExpectTrue 'A vehicle with the VIN is listed' ([bool]$hit) $(if ($hit) { $hit.Name } else { 'none' }) | Out-Null
        Expect 'Number of vehicles listed' 1 $rows.Count | Out-Null
        $bmw = Find-RRUi -Name 'BMW' -Type Text -Region @(960, 150, 1920, 900)
        ExpectTrue 'The listed vehicle is the BMW' ([bool]$bmw) $(if ($bmw) { 'BMW' } else { 'not BMW' }) | Out-Null
        Shot "Vehicles List, VIN Number search $vin" @($rows)
        Step 3 $true
        Show-RRDashboard
      } }

    @{ code = 'TC-WO-011'; flow = 'wo2'; verified = $true; run = {
        Show-RRDashboard
        $dd = Ensure-RRDayOpen; if ($dd.opened) { Note $dd.note }
        $wo = Start-RRRunWo
        $script:Ctx.cartWo = $wo.woNo
        Add-RRItem $script:Ctx.product
        $line = Get-RRCartLine $script:Ctx.product
        $tot = Read-RRCartTotals
        ExpectTrue "Cart line $($script:Ctx.product)" ([bool]$line) $(if ($line) { "$($line.Price) x $($line.Qty)" } else { 'none' }) | Out-Null
        if ($line) { Expect 'Quantity' 1 $line.Qty | Out-Null; Expect 'Total equals the product price' $line.Price $tot.Total | Out-Null }
        if ($script:Ctx.product -eq 'Tire - Item') { Expect 'Total (case expected result)' 500 $tot.Total | Out-Null }
        Shot "Cart with $($script:Ctx.product): line and Total" @($(if ($line) { $line.Box }), (Get-RRRowBox @($tot.els | Where-Object { $_.Name -eq 'Total' })[0]))
        Step 1 $true
      } }

    @{ code = 'TC-WO-012'; flow = 'wo2'; verified = $true; run = {
        Need 'cartWo' 'Needs the work order of TC-WO-011 in the same automatic run.'
        Enter-RRCartWo
        Add-RRItem $script:Ctx.service
        $t0 = (Read-RRCartTotals).Total
        $price = ConvertTo-RRDecimal (Get-RRCartLine $script:Ctx.service).Price
        Set-RRLineStep $script:Ctx.service '+'
        $l1 = Get-RRCartLine $script:Ctx.service; $t1 = (Read-RRCartTotals).Total
        Expect 'Quantity after +' 2 $l1.Qty | Out-Null
        Expect 'Total after + rises by the line price' ($t0 + $price) $t1 | Out-Null
        Shot "Cart line $($script:Ctx.service) after +: quantity 2" @($l1.Box)
        Step 1 $true
        Set-RRLineStep $script:Ctx.service '-'
        $l2 = Get-RRCartLine $script:Ctx.service; $t2 = (Read-RRCartTotals).Total
        Expect 'Quantity after -' 1 $l2.Qty | Out-Null
        Expect 'Total after - is back' $t0 $t2 | Out-Null
        Shot "Cart line $($script:Ctx.service) after -: quantity 1" @($l2.Box)
        Step 2 $true
        Note "Totals: $t0, $t1 after +, $t2 after - (the case values 200.00 and 100.00 assume the service alone; the product of TC-WO-011 is also in the cart)."
      } }

    @{ code = 'TC-WO-013'; flow = 'wo2'; verified = $true; run = {
        Need 'cartWo' 'Needs the work order of TC-WO-011 in the same automatic run.'
        Enter-RRCartWo
        if (-not (Get-RRCartLine $script:Ctx.service)) { Add-RRItem $script:Ctx.service }
        Remove-RRCartLine $script:Ctx.service
        Start-Sleep -Seconds 1
        $p = Get-RRCartLine $script:Ctx.product
        $tot = Read-RRCartTotals
        ExpectTrue "$($script:Ctx.service) line removed" (-not (Get-RRCartLine $script:Ctx.service)) '' | Out-Null
        ExpectTrue "$($script:Ctx.product) line left" ([bool]$p) '' | Out-Null
        if ($p) { Expect 'Total equals the product line' $p.Price $tot.Total | Out-Null }
        Shot "Cart after removing $($script:Ctx.service): only $($script:Ctx.product) left" @($(if ($p) { $p.Box }), (Get-RRRowBox @($tot.els | Where-Object { $_.Name -eq 'Total' })[0]))
        Step 1 $true
      } }

    @{ code = 'TC-WO-014'; flow = 'wo2'; verified = $true; run = {
        Need 'cartWo' 'Needs the work order of TC-WO-011 in the same automatic run.'
        Enter-RRCartWo
        Set-RRItemSearch 'Brake'
        $titles = @(Get-RRCatalogTitles)
        ExpectTrue 'QA_SST Brake Check is shown' ($titles -contains 'QA_SST Brake Check') ($titles -join ', ') | Out-Null
        ExpectTrue 'Items without Brake are hidden' (-not @($titles | Where-Object { $_ -notmatch 'Brake' }).Count) ($titles -join ', ') | Out-Null
        Shot "Item search 'Brake'" @(Find-RRUi -Name 'QA_SST Brake Check' -Type Text -Region @(0, 150, 1390, 1032))
        Set-RRItemSearch ''
        Step 1 $true
      } }

    @{ code = 'TC-WO-022'; flow = 'wo2'; verified = $true; run = {
        Need 'cartWo' 'Needs the work order of TC-WO-011 in the same automatic run.'
        Enter-RRCartWo
        Clear-RRCart
        Add-RRItem $script:Ctx.service
        Invoke-RRClick -Name 'Discount' -Type Text -Region @(1600, 740, 1780, 820) -WaitMs 2000 | Out-Null
        Step 1 $true
        # The Discounts panel lists the discounts on the left. The discount of Settings (autoDiscount) is used,
        # else the first one listed (the QA data changes: QA_INT Disc 10 was replaced by Discount - Transaction).
        Wait-RRUi -Name 'Discounts' -TimeoutSec 8 | Out-Null
        Start-Sleep -Milliseconds 800
        $want = Get-RRSet 'autoDiscount' 'QA_INT Disc 10'
        $d = Find-RRUi -Name $want -Type Text -Region @(0, 80, 430, 1032)
        if (-not $d) {
          $d = @(Get-RRUi | Where-Object { $_.Type -eq 'Text' -and $_.Name -and $_.CX -lt 300 -and $_.CY -gt 90 -and $_.CY -lt 1000 -and $_.Name.Trim() -notmatch '^(Discounts|Exp.*|\d.*|%)$' } | Sort-Object CY)[0]
          if (-not $d) { Block 'No discount is listed in the Discounts panel of the work order.' }
          Note "The discount '$want' is not listed; '$($d.Name.Trim())', the first discount of the list, was used."
        }
        $discName = $d.Name.Trim()
        Write-RRAutoLog "Discount $discName"
        Invoke-RRClickAt $d.CX $d.CY 1200
        $sel = @(Get-RRUi | Where-Object { $_.Name -and $_.Name.Trim() -match '^\+?\s*Select$' -and $_.CX -gt 440 -and $_.CX -lt 970 })[0]
        if ($sel) { Invoke-RRClickAt $sel.CX $sel.CY 1500 }
        $reason = @(Get-RRUi | Where-Object { $_.Type -eq 'Edit' -and $_.CX -gt 440 -and $_.CX -lt 970 -and ($_.Name -match 'Reason' -or -not $_.Name) })[0]
        if ($reason -and -not $reason.Value) { Invoke-RRClickAt $reason.CX $reason.CY 300; Send-RRText 'Regression Runner' }
        $apply = @(Get-RRUi | Where-Object { $_.Type -eq 'Button' -and $_.Name -and $_.Name.Trim() -match '^(Apply|Save|Confirm|Ok|OK)$' -and $_.CX -lt 970 })[0]
        if (-not $apply) { Block 'The Apply button of the Discounts panel was not found.' }
        Invoke-RRClickAt $apply.CX $apply.CY 2000
        $msg = Get-RRMessageText
        if ($msg) { ExpectTrue 'Discount applied' $false $msg | Out-Null; Close-RRMessage | Out-Null; return }
        $tot = Read-RRCartTotals
        if ($script:Ctx.service -eq 'Car Wash') { Expect "Total after $discName (case expected result)" 90 $tot.Total | Out-Null } else { Note "The case values (90 after the discount) belong to Car Wash 100.00; this run uses '$($script:Ctx.service)', so only the rules are checked." }
        ExpectTrue 'Discount row shows a discount' ([bool]($tot.Discount -gt 0)) ([string]$tot.Discount) | Out-Null
        $wo = DbWait 'wo' @{ WoNo = $script:Ctx.cartWo } 1 20
        $h = @(DbRows $wo 1)[0]
        if ($h) { Expect 'DB WO Total' $tot.Total $h.Total | Out-Null }
        Shot "Cart after $discName`: Discount and Total" @((Get-RRRowBox (Find-RRUi -Name 'Discount' -Type Text -Region @(1600, 880, 1920, 915))), (Get-RRRowBox @($tot.els | Where-Object { $_.Name -eq 'Total' })[0]))
        Step 2 $true
        Note "Discount shown $($tot.Discount) (Run 84: 8.70 = 10 percent of the net 86.96; the case expects 10.00, business question open)."
      } }

    @{ code = 'TC-WO-033'; flow = 'wo2'; verified = $false; run = {
        Need 'cartWo' 'Needs the discounted cart of TC-WO-022 in the same automatic run.'
        Enter-RRCartWo
        $tot = Read-RRCartTotals
        if ($script:Ctx.service -eq 'Car Wash') {
          Expect 'Sub-total (case expected result)' 78.26 $tot.'Sub-total' | Out-Null
          Expect 'Tax (case expected result)' 11.74 $tot.Tax | Out-Null
          Expect 'Total (case expected result)' 90 $tot.Total | Out-Null
        } else { Note "The case values (78.26, 11.74, 90) belong to Car Wash 100.00; this run uses '$($script:Ctx.service)', so only the rules are checked." }
        Expect 'Tax is 15% of Sub-total after the discount' ([Math]::Round($tot.'Sub-total' * 0.15, 2)) $tot.Tax 0.02 | Out-Null
        Shot 'Totals after the discount' @($tot.els | ForEach-Object { Get-RRRowBox $_ })
        Step 1 $true
        Open-RRPayment
        $inv = Complete-RRCashPayment $script:Ctx.cartWo
        $script:Ctx.cartWo = $null
        Note "The work order was then paid in Cash to close it: invoice $(if ($inv) { $inv.no }) $(if ($inv) { $inv.total })."
      } }

    @{ code = 'TC-WO-041'; flow = 'wo2'; verified = $true; run = {
        $f0 = Read-RRFigures 'before the Credit Card sale'
        $cc0 = Read-RRMethodValue 'Credit Card'
        $wo = Start-RRRunWo
        Add-RRItem $script:Ctx.service
        Open-RRPayment
        $st = (Get-Date).ToString('HHmmss')
        $f = Set-RRCreditCard 'Mada' '1234' "TX$st"
        Step 1 $true
        $amt = Read-RRPayAmount
        Expect 'Amount filled with the Grand Total' (Read-RRPaymentSummary).grand $amt | Out-Null
        Step 2 $true
        Shot 'Credit Card, type Mada, with card and transaction numbers' @($f.els)
        $grand = (Read-RRPaymentSummary).grand
        $c = Confirm-RRPayment
        Step 3 $c.ok
        if (-not $c.ok) { ExpectTrue 'Payment confirmed' $false $c.message | Out-Null; return }
        Close-RRShareOptions
        $pl = @(Get-RRPayLines $wo.woNo)
        $card = @($pl | Where-Object { $_.PaymentMethodName -eq 'Credit Card' })[0]
        ExpectTrue 'DB Credit Card payment line' ([bool]$card) ((@($pl | ForEach-Object { $_.PaymentMethodName })) -join ', ') | Out-Null
        if ($card) { Expect 'DB card type' 'Mada' $card.Card_Type | Out-Null; Expect 'DB transaction number' "TX$st" $card.Transaction_No | Out-Null }
        $f1 = Read-RRFigures 'after the Credit Card sale'
        $cc1 = Read-RRMethodValue 'Credit Card'
        $total = if ($card) { ConvertTo-RRDecimal $card.PaymentAmount } else { $grand }
        Expect 'Overview Credit Card change' $total ($cc1 - $cc0) | Out-Null
        Expect 'Expected Cash Balance unchanged' $f0['Expected Cash Balance'] $f1['Expected Cash Balance'] | Out-Null
        $script:Ctx.cardSale = @{ total = $total; cash0 = $f0['Expected Cash Balance']; cash1 = $f1['Expected Cash Balance'] }
        Shot 'Overview after the Credit Card sale: Credit Card and Expected Cash Balance' (@(Get-RRFigureBoxes @('Expected Cash Balance')) + @((Get-RRRowBox (Find-RRUi -Name 'Credit Card' -Type Text -Region @(780, 660, 1330, 1000)) 1000)))
      } }

    @{ code = 'TC-POS-023'; flow = 'wo2'; verified = $true; run = {
        Need 'cardSale' 'Needs the Credit Card sale of TC-WO-041 in the same automatic run.'
        Step 1 $true
        Expect 'Expected Cash Balance unchanged by the Credit Card sale' $script:Ctx.cardSale.cash0 $script:Ctx.cardSale.cash1 | Out-Null
        $note = Find-RRUi -Prefix 'Credit Card, Hala and other electronic payments are excluded'
        ExpectTrue 'Note that electronic payments are excluded from physical cash' ([bool]$note) $(if ($note) { $note.Name } else { 'not shown' }) | Out-Null
        Shot 'Overview Cash Register: Expected Cash Balance and the electronic payments note' (@(Get-RRFigureBoxes @('Expected Cash Balance')) + @($note))
        Step 2 $true
        Note 'Electronic refunds are not made by the automatic run (refunds are Cash only).'
      } }

    @{ code = 'TC-WO-043'; flow = 'wo2'; verified = $true; run = {
        $f0 = Read-RRFigures 'before the split payment'
        $cash0 = Read-RRMethodValue 'Cash'; $cc0 = Read-RRMethodValue 'Credit Card'
        $wo = Start-RRRunWo
        Add-RRItem $script:Ctx.service
        Open-RRPayment
        Select-RRPaymentMethod 'Cash'
        Expect 'Cash amount typed' 40 (Set-RRPayAmount 40) | Out-Null
        $c1 = Confirm-RRPartPayment
        ExpectTrue 'Cash 40.00 line added' ($c1.ok -and -not $c1.final) $(if ($c1.ok) { 'line added' } else { $c1.message }) | Out-Null
        Expect 'Remaining after Cash 40' 60 (Read-RRPaymentSummary).remaining | Out-Null
        Step 1 $true
        $st = (Get-Date).ToString('HHmmss')
        Set-RRCreditCard 'Mada' '1234' "TX$st" | Out-Null
        Expect 'Credit Card amount filled with the remaining' 60 (Read-RRPayAmount) | Out-Null
        $c2 = Confirm-RRPayment
        if (-not $c2.ok) { ExpectTrue 'Payment confirmed' $false $c2.message | Out-Null; return }
        Shot 'Split payment Cash 40.00 and Credit Card 60.00 confirmed' @(Get-RRPaymentLines | ForEach-Object { $_.El })
        Close-RRShareOptions
        Step 2 $true
        $pl = @(Get-RRPayLines $wo.woNo)
        Expect 'DB Cash line' 40 (@($pl | Where-Object { $_.PaymentMethodName -eq 'Cash' })[0]).PaymentAmount | Out-Null
        Expect 'DB Credit Card line' 60 (@($pl | Where-Object { $_.PaymentMethodName -eq 'Credit Card' })[0]).PaymentAmount | Out-Null
        $f1 = Read-RRFigures 'after the split payment'
        Expect 'Overview Cash change' 40 ((Read-RRMethodValue 'Cash') - $cash0) | Out-Null
        Expect 'Overview Credit Card change' 60 ((Read-RRMethodValue 'Credit Card') - $cc0) | Out-Null
        Expect 'Expected Cash Balance change (cash part only)' 40 ($f1['Expected Cash Balance'] - $f0['Expected Cash Balance']) | Out-Null
      } }

    @{ code = 'TC-WO-047'; flow = 'wo2'; verified = $true; run = {
        $woNo = Enter-RRPayScreen
        Select-RRPaymentMethod 'Cash'
        Step 1 $true
        $sum = Read-RRPaymentSummary
        Select-RRPaymentMethod 'Credit Card'
        $amt = Read-RRPayAmount
        Expect 'Amount for Credit Card equals the remaining amount' $sum.grand $amt | Out-Null
        Shot 'Switching from Cash to Credit Card: the amount shows the remaining amount' @((Find-RRUi -Type Text -Region @(1380, 735, 1920, 780)))
        Step 2 $true
        $inv = Complete-RRCashPayment $woNo
        Note "Then paid in Cash to close the work order: invoice $(if ($inv) { $inv.no })."
      } }

    @{ code = 'TC-WO-060'; flow = 'wo2'; verified = $false; run = {
        $f0 = Read-RRFigures 'before the void'
        $v0 = Read-RRCountText 'Voided'
        $wo = Start-RRRunWo
        Add-RRItem $script:Ctx.product
        $st0 = Db 'item-stock' @{ Item = $script:Ctx.product }
        $script:Ctx.voidStock0 = @(DbRows $st0 1 | ForEach-Object { "$($_.StoreName)=$($_.Current_Quantity)" }) -join '; '
        Invoke-RRVoidWo
        Step 1 $true; Step 2 $true
        $script:Ctx.myWos = @($script:Ctx.myWos | Where-Object { $_ -ne $wo.woNo })
        $script:Ctx.voidWo = $wo.woNo
        $f1 = Read-RRFigures 'after the void'
        $v1 = Read-RRCountText 'Voided'
        if ($v0 -and $v1) { Expect 'Overview Voided change' 1 ($v1.Value - $v0.Value) | Out-Null }
        Expect 'Daily Sales unchanged' $f0['Daily Sales (Incl. VAT)'] $f1['Daily Sales (Incl. VAT)'] | Out-Null
        $d = DbWait 'wo' @{ WoNo = $wo.woNo } 1 20
        $h = @(DbRows $d 1)[0]
        Expect 'DB work order status' 'Cancelled' $(if ($h) { $h.WO_Status }) | Out-Null
        Expect 'DB invoices of the voided work order' 0 $(if ($h) { $h.Linked_Invoices }) | Out-Null
        Shot "Overview after voiding $($wo.woNo): Voided and Daily Sales" @($(if ($v1) { $v1.El }), (Get-RRFigureBoxes @('Daily Sales (Incl. VAT)')))
      } }

    @{ code = 'TC-WO-072'; flow = 'wo2'; verified = $true; needsDb = $true; run = {
        Need 'voidWo' 'Needs the voided work order of TC-WO-060 in the same automatic run.'
        $d = Db 'wo' @{ WoNo = $script:Ctx.voidWo }
        $h = @(DbRows $d 1)[0]
        Expect 'DB store rows on the voided work order' 0 $(if ($h) { $h.Store_Rows_On_WO }) | Out-Null
        $st1 = Db 'item-stock' @{ Item = $script:Ctx.product }
        $now = @(DbRows $st1 1 | ForEach-Object { "$($_.StoreName)=$($_.Current_Quantity)" }) -join '; '
        Expect "DB quantity of $($script:Ctx.product) unchanged" $script:Ctx.voidStock0 $now | Out-Null
        Step 1 $true
      } }

    @{ code = 'TC-WO-061'; flow = 'wo2'; verified = $true; run = {
        Read-RRFigures 'before the pending work order' | Out-Null
        $p0 = Read-RRCountText 'Pending'
        $wo = Start-RRRunWo
        Add-RRItem $script:Ctx.service
        Read-RRFigures 'with the pending work order' | Out-Null
        Step 1 $true
        $p1 = Read-RRCountText 'Pending'
        if ($p0 -and $p1) { Expect 'Overview Pending change' 1 ($p1.Value - $p0.Value) | Out-Null }
        Shot 'Overview with the pending work order' @($(if ($p1) { $p1.El }))
        $again = Open-RRWorkOrder $script:Ctx.plate $script:Ctx.bay
        Step 2 $true
        Expect 'MAC1 opens the same pending work order' $wo.woNo $again.woNo | Out-Null
        ExpectTrue "The pending work order keeps its $($script:Ctx.service) line" ([bool](Get-RRCartLine $script:Ctx.service)) '' | Out-Null
        Shot "Pending work order $($wo.woNo) opened again with its line" @((Get-RRCartLine $script:Ctx.service).Box)
        Step 3 $true
        Note 'The pending work order was opened again from the vehicle; the WO menu Pending WOs list was not used.'
        Open-RRPayment
        $inv = Complete-RRCashPayment $wo.woNo
        Note "Then paid in Cash to close it: invoice $(if ($inv) { $inv.no })."
      } }

    @{ code = 'TC-WO-021'; flow = 'wo2'; verified = $true; needsDb = $true; run = {
        $plate = Get-RRSet 'autoPricePlate' '4114BDR'
        $item = Get-RRSet 'autoPriceItem' 'QA_INT Service 1114'
        $wo = Start-RRRunWo $plate
        Step 1 $true
        Add-RRItem $item
        $line = Get-RRCartLine $item
        ExpectTrue "Cart line $item" ([bool]$line) $(if ($line) { $line.Price } else { 'none' }) | Out-Null
        $cu = Db 'customer' @{ Customer = ''; Plate = $plate }
        $veh = @(DbRows $cu 2 | Where-Object { $_.VehiclePlate -eq $plate })[0]
        $plist = if ($veh) { [string]$veh.Customer_Price_List } else { '' }
        ExpectTrue 'DB customer of the vehicle has a price list' ([bool]$plist) $plist | Out-Null
        $setup = Db 'item-setup' @{ Item = $item }
        $row = @(DbRows $setup 2 | Where-Object { $_.ItemName -eq $item -and [string]$_.PriceListID -eq $plist })[0]
        ExpectTrue "DB customer price list has $item" ([bool]$row) $(if ($row) { "incl. VAT $($row.Price_Incl_VAT_15)" } else { 'not on the list' }) | Out-Null
        if ($row -and $line) { Expect 'Screen price equals the customer price list price incl. 15% VAT' $row.Price_Incl_VAT_15 $line.Price | Out-Null }
        $wd = Db 'wo' @{ WoNo = $wo.woNo }
        $h = @(DbRows $wd 1)[0]
        if ($h -and $plist) { Expect 'DB work order uses the customer price list' $plist ([string]$h.PriceListID) | Out-Null }
        Shot "Cart price of $item on the customer of $plate" @($(if ($line) { $line.Box }))
        Step 2 $true
        Open-RRPayment
        $inv = Complete-RRCashPayment $wo.woNo
        Note "Then paid in Cash to close it: invoice $(if ($inv) { $inv.no })."
      } }

    # ---------- POS Dashboard (read only, compared with the QA database)
    @{ code = 'TC-POS-013'; flow = 'dash'; verified = $true; needsDb = $true; run = {
        Read-RRFigures 'for the counts' | Out-Null
        $n = Read-RRCardNumber 'Invoices Today'
        $paid = Read-RRAmount 'Fully Paid' @(340, 370, 680, 400) 0 60
        $d = Db 'day' @{ Day = (Get-Date).ToString('yyyy-MM-dd') }
        $inv = @(DbRows $d 1 | Where-Object { $_.Documents -eq 'Invoices' })[0]
        Expect 'Invoices Today equals the DB confirmed invoices of today' $(if ($inv) { $inv.Count_ }) $(if ($n) { $n.Value }) | Out-Null
        Shot 'Overview: Invoices Today and Fully Paid' @($(if ($n) { $n.El }), (Find-RRUi -Name 'Fully Paid' -Type Text))
        Step 1 $true; Step 2 $true
        Note "Fully Paid on screen: $paid (not compared: the DB check has no paid status per invoice)."
      } }

    @{ code = 'TC-POS-017'; flow = 'dash'; verified = $true; run = {
        Read-RRFigures 'for the work order counts' | Out-Null
        $t = Read-RRCardNumber 'Total Work Orders'
        $p = Read-RRCountText 'Pending'; $c = Read-RRCountText 'Completed'; $v = Read-RRCountText 'Voided'
        if ($t -and $p -and $c -and $v) { Expect 'Total equals Pending + Completed + Voided' $t.Value ($p.Value + $c.Value + $v.Value) | Out-Null }
        $d = Db 'day' @{ Day = (Get-Date).ToString('yyyy-MM-dd') }
        $sum = 0; foreach ($r in @(DbRows $d 3)) { $sum += (ConvertTo-RRDecimal $r.Work_Orders) }
        Expect 'DB work orders of the working day opened today equal Total Work Orders' $sum $(if ($t) { $t.Value }) | Out-Null
        Note ("DB by status: " + ((@(DbRows $d 3 | ForEach-Object { "$($_.WO_Status) $($_.Work_Orders)" })) -join ', '))
        Shot 'Overview: Total Work Orders, Pending, Completed, Voided' @($(if ($t) { $t.El }), $(if ($p) { $p.El }), $(if ($c) { $c.El }), $(if ($v) { $v.El }))
        Step 1 $true; Step 2 $true
      } }

    @{ code = 'TC-POS-071'; flow = 'dash'; verified = $true; run = {
        Read-RRFigures 'for the work order counts' | Out-Null
        $t = Read-RRCardNumber 'Total Work Orders'
        $p = Read-RRCountText 'Pending'; $c = Read-RRCountText 'Completed'; $v = Read-RRCountText 'Voided'
        if ($t -and $p -and $c -and $v) { Expect 'Total = Pending + Completed + Voided' $t.Value ($p.Value + $c.Value + $v.Value) | Out-Null }
        $d = Db 'day' @{ Day = (Get-Date).ToString('yyyy-MM-dd') }
        $sum = 0; foreach ($r in @(DbRows $d 3)) { $sum += (ConvertTo-RRDecimal $r.Work_Orders) }
        Expect 'DB work orders of the working day opened today equal Total (only today counted)' $sum $(if ($t) { $t.Value }) | Out-Null
        Shot 'Overview: work order counts by current status' @($(if ($t) { $t.El }), $(if ($p) { $p.El }), $(if ($c) { $c.El }), $(if ($v) { $v.El }))
        Step 1 $true; Step 2 $true
        Note 'Step 3 (open the Completed list) is not automated.'
      } }

    @{ code = 'TC-POS-019'; flow = 'dash'; verified = $false; needsDb = $true; run = {
        Read-RRFigures 'for the stock counts' | Out-Null
        $t = Read-RRCardNumber 'Total Inventory Items'
        $low = Read-RRCountText 'Low stock'; $out = Read-RRCountText 'Out of stock'; $neg = Read-RRCountText 'Negative Stock'
        $s = Db 'stock-status' @{}
        $rows = @(DbRows $s 1)
        $get = { param($n) $r = @($rows | Where-Object { $_.Status_Calc -eq $n })[0]; if ($r) { ConvertTo-RRDecimal $r.Item_Store_Rows } else { 0 } }
        Expect 'Total Inventory Items equals the DB item and store rows' (& $get 'Total') $(if ($t) { $t.Value }) | Out-Null
        Expect 'Low stock equals the DB' (& $get 'Low Stock') $(if ($low) { $low.Value }) | Out-Null
        Expect 'Out of stock equals the DB' (& $get 'Out of Stock') $(if ($out) { $out.Value }) | Out-Null
        Expect 'Negative Stock equals the DB' (& $get 'Negative') $(if ($neg) { $neg.Value }) | Out-Null
        Shot 'Overview: Total Inventory Items and stock states' @($(if ($t) { $t.El }), $(if ($low) { $low.El }), $(if ($out) { $out.El }), $(if ($neg) { $neg.El }))
        Step 1 $true; Step 2 $true
        Note 'The DB check counts item and store rows of the branch stores in Settings, by the rule of the case (negative, zero, at or below the minimum).'
      } }

    @{ code = 'TC-POS-027'; flow = 'dash'; verified = $true; needsDb = $true; run = {
        Read-RRFigures 'for the payment methods' | Out-Null
        $d = Db 'day' @{ Day = (Get-Date).ToString('yyyy-MM-dd') }
        $rows = @(DbRows $d 4)
        $boxes = @()
        foreach ($m in @('Cash', 'Credit Card', 'Al Rajhi Mokafaa', 'Tasheel', 'Hala', 'Tabby', 'Tamara', 'MISPay', 'stc Qitaf')) {
          $r = @($rows | Where-Object { $_.PaymentMethodName -eq $m })[0]
          $exp = if ($r) { (ConvertTo-RRDecimal $r.Received) - (ConvertTo-RRDecimal $r.Refunded) } else { 0 }
          Expect "Value per payment method: $m (received - refunded)" $exp (Read-RRMethodValue $m) | Out-Null
          $e = Find-RRUi -Name $m -Type Text -Region @(780, 660, 1330, 1000)
          if ($e) { $boxes += (Get-RRRowBox $e 1000) }
        }
        Shot 'Overview: Value per payment method' $boxes
        Step 1 $true; Step 2 $true
      } }

    @{ code = 'TC-POS-034'; flow = 'dash'; verified = $true; needsDb = $true; run = {
        $f = Read-RRFigures 'for Output VAT'
        $d = Db 'day' @{ Day = (Get-Date).ToString('yyyy-MM-dd') }
        $i = @(DbRows $d 1 | Where-Object { $_.Documents -eq 'Invoices' })[0]; $r = @(DbRows $d 1 | Where-Object { $_.Documents -eq 'Returns' })[0]
        $exp = (ConvertTo-RRDecimal $i.VAT) - $(if ($r -and $r.VAT) { ConvertTo-RRDecimal $r.VAT } else { 0 })
        Expect 'Output VAT = invoice VAT - sales return VAT of today' $exp $f['Output VAT'] 0.02 | Out-Null
        Shot 'Executive Summary: Output VAT' (Get-RRFigureBoxes @('Output VAT'))
        Step 1 $true; Step 2 $true
        Note 'The case value (1,400 JOD) belongs to prepared data; the run checks the rule with the documents of today.'
      } }

    @{ code = 'TC-POS-035'; flow = 'dash'; verified = $true; needsDb = $true; run = {
        $f = Read-RRFigures 'for Input VAT'
        $d = Db 'day' @{ Day = (Get-Date).ToString('yyyy-MM-dd') }
        $pi = @(DbRows $d 5 | Where-Object { $_.Documents -eq 'Purchase invoices' })[0]; $pr = @(DbRows $d 5 | Where-Object { $_.Documents -eq 'Purchase returns' })[0]
        $exp = $(if ($pi -and $pi.VAT) { ConvertTo-RRDecimal $pi.VAT } else { 0 }) - $(if ($pr -and $pr.VAT) { ConvertTo-RRDecimal $pr.VAT } else { 0 })
        Expect 'Input VAT = purchase invoice VAT - purchase return VAT of today' $exp $f['Input VAT'] 0.02 | Out-Null
        Shot 'Executive Summary: Input VAT' (Get-RRFigureBoxes @('Input VAT'))
        Step 1 $true; Step 2 $true
        Note 'The case value (650 JOD) belongs to prepared data; the run checks the rule with the documents of today.'
      } }

    @{ code = 'TC-POS-036'; flow = 'dash'; verified = $true; run = {
        $f = Read-RRFigures 'for Net VAT Payable'
        Expect 'Net VAT Payable = Output VAT - Input VAT' ($f['Output VAT'] - $f['Input VAT']) $f['Net VAT Payable'] | Out-Null
        Shot 'Executive Summary: Output VAT, Input VAT and Net VAT Payable' (Get-RRFigureBoxes @('Output VAT', 'Input VAT', 'Net VAT Payable'))
        Step 1 $true; Step 2 $true
      } }

    @{ code = 'TC-POS-009'; flow = 'dash'; verified = $true; needsDb = $true; run = {
        $y = Db 'day' @{ Day = (Get-Date).AddDays(-1).ToString('yyyy-MM-dd') }
        $yi = @(DbRows $y 1 | Where-Object { $_.Documents -eq 'Invoices' })[0]
        if ($yi -and (ConvertTo-RRDecimal $yi.Count_) -gt 0) { throw "RR-NOTRUN: The precondition is not met: yesterday has $($yi.Count_) confirmed invoice(s); the case needs a day after a day with no sales." }
        Read-RRFigures 'for the growth indicator' | Out-Null
        $ind = Find-RRUi -Match 'vs yesterday|New Sales' -Type Text -Region @(0, 340, 340, 380)
        ExpectTrue 'Growth indicator shows New Sales' ([bool]($ind -and $ind.Name -match 'New Sales')) $(if ($ind) { $ind.Name } else { 'none' }) | Out-Null
        Shot 'Overview: sales growth indicator' @($ind)
        Step 1 $true; Step 2 $true
      } }

    # ---------- Vehicle Advisory (story 1718, vehicle 1111BBB)
    @{ code = 'TC-VIS-014'; flow = 'vis'; verified = $true; run = {
        $woNo = Start-RRVisWo
        1..7 | ForEach-Object { Step $_ $true }
        Open-RRVehicleAdvisory
        Step 8 $true; Step 9 $true
        $item = Wait-RRUi -Prefix 'Battery 70Ah' -TimeoutSec 10
        $add = @(Get-RRUi | Where-Object { $_.Name -match '^Add' -and [Math]::Abs($_.CY - $item.CY) -le 40 -and $_.CX -gt $item.CX } | Sort-Object { [Math]::Abs($_.CY - $item.CY) })[0]
        if (-not $add) { throw 'Add + of Battery 70Ah was not found in Vehicle Advisory.' }
        Shot 'Vehicle Advisory: Battery 70Ah with Add +' @($item, $add)
        Invoke-RRClickAt $add.CX $add.CY 2000
        $back = Get-RRBackButton
        Invoke-RRClickAt $back.CX $back.CY 2500
        Step 10 $true
        $line = Get-RRCartLine 'Battery 70Ah'
        if (-not $line) { $line = @(Get-RRUi | Where-Object { $_.Type -eq 'Text' -and $_.Name -like 'Battery 70Ah*' -and $_.CX -gt 1390 })[0] }
        ExpectTrue 'Cart line Battery 70Ah' ([bool]$line) '' | Out-Null
        if ($line -and $line.Qty) { Expect 'Quantity' 1 $line.Qty | Out-Null; Expect 'Price (case expected result)' 97.75 $line.Price | Out-Null }
        $wo = DbWait 'wo' @{ WoNo = $woNo } 2 20
        $dl = @(DbRows $wo 2 | Where-Object { $_.ItemName -like 'Battery 70Ah*' })
        Expect 'DB work order lines of Battery 70Ah' 1 $dl.Count | Out-Null
        Shot 'Cart after Add + from Vehicle Advisory' @($(if ($line.Box) { $line.Box } else { $line }))
        Step 11 $true
      } }

    @{ code = 'TC-VIS-030'; flow = 'vis'; verified = $true; run = {
        Start-RRVisWo | Out-Null
        1..6 | ForEach-Object { Step $_ $true }
        Set-RRCompatibleFilter
        Step 7 $true; Step 8 $true; Step 9 $true
        $titles = @(Get-RRCatalogTitles)
        ExpectTrue 'Only Battery 70Ah is listed' (($titles.Count -eq 1) -and ($titles[0] -like 'Battery 70Ah*')) ($titles -join ', ') | Out-Null
        $tag = Find-RRUi -Name 'Compatible' -Type Text -Region @(0, 250, 1390, 1032)
        ExpectTrue 'The item has the Compatible tag' ([bool]$tag) '' | Out-Null
        Shot 'Filter Items, Compatible with the vehicle: listed items and tag' @($tag)
        Step 10 $true; Step 11 $true
        $script:Ctx.visFilterOn = $true
      } }

    @{ code = 'TC-VIS-037'; flow = 'vis'; verified = $true; run = {
        Start-RRVisWo | Out-Null
        1..6 | ForEach-Object { Step $_ $true }
        Open-RRVehicleAdvisory
        $vis = @(Get-RRUi | Where-Object { $_.Type -eq 'Text' -and $_.Name -match 'Battery 70Ah' } | ForEach-Object { $_.Name.Trim() } | Select-Object -Unique)
        $count = Find-RRUi -Match '^\d+\s+Compatible items'
        Shot 'Vehicle Advisory: compatible items' @($count)
        Step 7 $true; Step 8 $true; Step 9 $true
        $back = Get-RRBackButton
        Invoke-RRClickAt $back.CX $back.CY 2500
        Step 10 $true
        if (-not $script:Ctx.visFilterOn) { Set-RRCompatibleFilter }
        Step 11 $true; Step 12 $true; Step 13 $true
        $titles = @(Get-RRCatalogTitles)
        ExpectTrue 'Vehicle Advisory and the filtered list show the same items' ((@($titles | Sort-Object) -join ',') -eq (@($vis | Sort-Object) -join ',')) ("VIS: $($vis -join ', '); list: $($titles -join ', ')") | Out-Null
        Step 14 $true
      } }

    @{ code = 'TC-VIS-038'; flow = 'vis'; verified = $true; run = {
        Start-RRVisWo | Out-Null
        1..6 | ForEach-Object { Step $_ $true }
        if ($script:Ctx.visFilterOn) { Set-RRCompatibleFilter; $script:Ctx.visFilterOn = $false }
        $ui = Get-RRUi
        $boxes = @()
        foreach ($n in @($script:Ctx.service, $script:Ctx.product)) {
          $card = @(Select-RRUi $ui -Name $n -Type Text -Region @(0, 250, 1390, 1032))[0]
          if (-not $card) { continue }
          $tag = @($ui | Where-Object { $_.Type -eq 'Text' -and $_.Name -eq 'Compatible' -and [Math]::Abs($_.CX - $card.CX) -le 160 -and $_.CY -gt $card.CY -and $_.CY -lt $card.CY + 130 })[0]
          ExpectTrue "No Compatible tag on $n" (-not $tag) '' | Out-Null
          $boxes += $card
        }
        Shot 'Item cards without the Compatible tag' $boxes
        Step 7 $true
      } }

    @{ code = 'TC-VIS-046'; flow = 'vis'; verified = $true; run = {
        Start-RRVisWo | Out-Null
        1..6 | ForEach-Object { Step $_ $true }
        if ($script:Ctx.visFilterOn) { Set-RRCompatibleFilter; $script:Ctx.visFilterOn = $false }
        Add-RRItem 'RService'
        Step 7 $true
        Open-RRVehicleAdvisory
        Step 8 $true; Step 9 $true
        Invoke-RRClick -Name 'Maintenance' -WaitMs 2000 | Out-Null
        $r = Wait-RRUi -Name 'RService' -TimeoutSec 8 -Optional
        $st = $null
        if ($r) { $st = @(Get-RRUi | Where-Object { $_.Type -eq 'Text' -and $_.Name -match 'Added to Current WO' -and [Math]::Abs($_.CY - $r.CY) -le 40 })[0] }
        ExpectTrue 'RService shows Added to Current WO' ([bool]$st) $(if ($st) { $st.Name } else { 'not shown' }) | Out-Null
        Shot 'Vehicle Advisory, Maintenance: RService Added to Current WO' @($r, $st)
        Step 10 $true
        $back = Get-RRBackButton
        Invoke-RRClickAt $back.CX $back.CY 2500
        Note 'The green colour is seen on the screenshot; the automatic run checks the text.'
      } }
  )
}

# Cases that join the sale flow of Cases.ps1 (they use its work order and invoice).
function Get-RRSaleExtras {
  return @(
    @{ code = 'TC-WO-071'; flow = 'sale'; verified = $true; needsDb = $true; after = 'TC-WO-070'; run = {
        Need 'invNo' 'Needs the invoice of TC-WO-040 in the same automatic run.'
        Step 1 $true
        $st = Db 'invoice-stock' @{ InvNo = $script:Ctx.invNo }
        $rows = @(DbRows $st 1 | Where-Object { $_.ItemName -eq $script:Ctx.service })
        Expect "DB store transactions of the service $($script:Ctx.service) on the invoice" 0 $rows.Count | Out-Null
        Step 2 $true
        Note "Invoice $($script:Ctx.invNo) of TC-WO-040 sold $($script:Ctx.service) with $($script:Ctx.product)."
      } }
    @{ code = 'TC-SOC-039'; flow = 'sale'; verified = $false; after = 'TC-WO-050'; run = {
        Need 'saleDone' 'Needs the sale of TC-WO-040 in the same automatic run.'
        Use-RRPending
        ExpectTrue 'After Confirm Payment MAC1 opened Share Options (no automatic print)' ([bool]$script:Ctx.shareAfterSale) '' | Out-Null
        if ($null -ne $script:Ctx.printJobsAfterSale) { Expect 'New Windows print jobs right after Confirm Payment' 0 $script:Ctx.printJobsAfterSale | Out-Null }
        if ($script:Ctx.printJobsText) { Note "New print jobs after Confirm Payment: $($script:Ctx.printJobsText)." }
        Step 1 $true
        Note "Invoice $(if ($script:Ctx.invNo) { $script:Ctx.invNo } else { 'of TC-WO-040' }). The print queues of all printers of this PC were read before and 2 s after Confirm Payment; only new jobs count."
      } }
  )
}