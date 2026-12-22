# The tool's own customer and vehicle (Phase 4.2, decided by the user 2026-12-21): on any station the tool
# works on a vehicle it created itself, so it never touches the data of another person. Nothing is saved:
# the plate, VIN and customer name come from the PC name and the company, so every run finds them again in
# MAC1's local data (lib\Mac1Local.ps1) and creates them only when they are not there.
# Steps learned on MAC1 1.2.605 (2026-12-21): Menu > Customers & Vehicles > Customers > Add a new customer
# (only Customer Name is required) and > Add New Vehicle (plate search, Add a new vehicle, VIN required,
# make, model, engine, customer, year, Create; MAC1 then asks the mileage). Keep this file ASCII only.

function Get-RROwnIds([string]$Company) {
  $key = ("$($env:COMPUTERNAME)|$Company").ToUpperInvariant()
  $md5 = [System.Security.Cryptography.MD5]::Create()
  $h = [BitConverter]::ToString($md5.ComputeHash([Text.Encoding]::UTF8.GetBytes($key))) -replace '-', ''
  $digits = ([Convert]::ToUInt32($h.Substring(0, 8), 16) % 9000) + 1000
  $plate = "$($digits)RRT"
  return @{ plate = $plate; vin = "JTDBT$($plate)00001"; customer = "RR Auto $($env:COMPUTERNAME)"; year = '2024' }
}

# What MAC1's local data already has of the tool's own customer and vehicle.
function Get-RROwnState($Ids, [string]$File) {
  $v = [RRSqlite]::Query($File, 'select v.VehiclePlate, c.CustomerName from AutVehicle v left join SalCustomer c on c.ID = v.CustomerID where upper(v.VehiclePlate) = upper(?1)', [string[]]@($Ids.plate))
  $c = [RRSqlite]::Query($File, 'select count(*) from SalCustomer where trim(CustomerName) = ?1', [string[]]@($Ids.customer))
  return @{ vehicle = ($v.Count -gt 0); vehicleCustomer = $(if ($v.Count) { [string]$v[0][1] } else { '' }); customer = ([int]$c[0][0] -gt 0) }
}

function Open-RRMenuEntry([string]$Section, [string]$Entry) {
  Open-RRMenu
  $s = Wait-RRUi -Name $Section -Type Text -TimeoutSec 8
  $e = Find-RRUi -Name $Entry -Type Text
  if (-not $e) { Invoke-RRClickAt $s.CX $s.CY 1200; $e = Wait-RRUi -Name $Entry -Type Text -TimeoutSec 8 }
  Write-RRAutoLog "Menu: $Section > $Entry"
  Invoke-RRClickAt $e.CX $e.CY 3000
}

# The first entry of the list MAC1 opens on the right side of a form (make, model, engine).
function Select-RRFirstSideItem([string]$Why) {
  $deadline = (Get-Date).AddSeconds(8)
  while ((Get-Date) -lt $deadline) {
    $it = @(Get-RRUi | Where-Object { $_.Type -eq 'Text' -and $_.Name -and $_.CX -gt 1160 -and $_.CY -gt 170 -and $_.CY -lt 900 } | Sort-Object CY)[0]
    if ($it) { Write-RRAutoLog "$Why`: $($it.Name.Trim())"; Invoke-RRClickAt $it.CX $it.CY 1500; return $it.Name.Trim() }
    Start-Sleep -Milliseconds 500
  }
  throw "MAC1 showed no list for $Why."
}

function New-RROwnCustomer($Ids, [switch]$DryRun) {
  Open-RRMenuEntry 'Customers & Vehicles' 'Customers'
  Invoke-RRClick -Name 'Add a new customer' -WaitMs 3000 | Out-Null
  $f = Wait-RRUi -Prefix 'Customer Name' -Region @(600, 150, 1150, 260) -TimeoutSec 10
  Invoke-RRClickAt $f.CX ($f.CY + 8) 600
  Send-RRText $Ids.customer
  if ($DryRun) { Write-RRAutoLog 'Dry run: Cancel instead of Create Customer.'; Invoke-RRClick -Name 'Cancel' -Type Button -WaitMs 2500 | Out-Null }
  else { Invoke-RRClick -Name 'Create Customer' -Type Button -WaitMs 3000 | Out-Null; Write-RRAutoLog "Customer '$($Ids.customer)' created." }
  $back = @(Get-RRUi | Where-Object { $_.Id -eq 'BackIcon' })[0]; if ($back) { Invoke-RRClickAt $back.CX $back.CY 2500 }
}

function New-RROwnVehicle($Ids, [switch]$DryRun) {
  Open-RRMenuEntry 'Customers & Vehicles' 'Add New Vehicle'
  $edit = Wait-RRUi -Type Edit -Region @(0, 400, 960, 760) -TimeoutSec 10
  Invoke-RRClickAt $edit.CX $edit.CY 500; Send-RRText $Ids.plate
  Invoke-RRClick -Name 'Search' -Type Button -WaitMs 2500 | Out-Null
  Invoke-RRClick -Match '^\s*\+?\s*Add a new vehicle\s*$' -Type Button -WaitMs 3000 | Out-Null
  $vin = Wait-RRUi -Match '^X{3}-X{4}' -Type Edit -TimeoutSec 10
  Invoke-RRClickAt $vin.CX $vin.CY 500; Send-RRText $Ids.vin
  Invoke-RRClickAt 600 820 600
  foreach ($pair in @(@('Select Make', 'make'), @('Select Model', 'model'), @('Select Engine', 'engine'))) {
    $fld = Wait-RRUi -Name $pair[0] -Type Text -TimeoutSec 8
    Invoke-RRClickAt $fld.CX $fld.CY 1500
    $null = Select-RRFirstSideItem "Vehicle $($pair[1])"
  }
  $cu = @(Get-RRUi | Where-Object { $_.Type -eq 'Text' -and $_.Name -and $_.Name.Trim() -eq 'Customer' -and $_.CX -lt 600 } | Sort-Object CY)[0]
  if (-not $cu) { throw 'The Customer field of the vehicle form was not found.' }
  Invoke-RRClickAt $cu.CX $cu.CY 1500
  $se = Wait-RRUi -Name 'Select Customer' -Type Edit -TimeoutSec 8
  Invoke-RRClickAt $se.CX $se.CY 400; Send-RRText $Ids.customer; Start-Sleep -Seconds 2
  $hit = Wait-RRUi -Name $Ids.customer -Type Text -Region @(1160, 160, 1920, 900) -TimeoutSec 8
  Invoke-RRClickAt $hit.CX $hit.CY 1500
  $yr = Wait-RRUi -Name 'Year' -TimeoutSec 5 -Optional
  # The Year field moves down when the customer is chosen: click on the field itself (the label sits in it).
  if ($yr) { Invoke-RRClickAt $yr.CX ($yr.CY + 8) 500; Send-RRText $Ids.year; Invoke-RRClickAt 600 820 600 }
  if ($DryRun) { Write-RRAutoLog 'Dry run: Cancel instead of Create.'; Invoke-RRClick -Name 'Cancel' -Type Button -WaitMs 2500 | Out-Null; $b0 = @(Get-RRUi | Where-Object { $_.Id -eq 'BackIcon' } | Sort-Object CX)[0]; if ($b0) { Invoke-RRClickAt $b0.CX $b0.CY 2500 }; return }
  Invoke-RRClick -Name 'Create' -Type Button -WaitMs 4000 | Out-Null
  # Create does nothing while a required field is empty (no message, seen with an empty Year, 1.2.606): when
  # the form is still there, the + of the Year sets it and Create is pressed again.
  if ((Find-RRUi -Name 'Create' -Type Button) -and (Find-RRUi -Name 'Vehicle Make' -Type Text)) {
    $yr2 = @(Get-RRUi | Where-Object { $_.Name -and $_.Name.Trim() -eq 'Year' } | Sort-Object CY)[-1]
    $plus = $null; if ($yr2) { $plus = @(Get-RRUi | Where-Object { $_.Type -in @('Button', 'Text', 'Image') -and $_.CX -gt 1050 -and $_.CX -lt 1140 -and [Math]::Abs($_.CY - ($yr2.CY + 20)) -le 35 } | Sort-Object CX)[-1] }
    if ($plus) { Write-RRAutoLog 'Create did not save the vehicle: setting the Year with + and pressing Create again.'; Invoke-RRClickAt $plus.CX $plus.CY 800; Invoke-RRClick -Name 'Create' -Type Button -WaitMs 4000 | Out-Null }
  }
  $seen = $false; $t0 = Get-Date
  while (((Get-Date) - $t0).TotalSeconds -lt 30 -and -not $seen) {
    if ((Find-RRUi -Name $Ids.plate -Type Text) -or (Find-RRUi -Name 'Enter mileage' -Type Text)) { $seen = $true; break }
    try { $li0 = Get-RRMac1LocalInfo -CompanyName ([string]$script:Settings['companyLabel']); if ($li0.file -and (Get-RROwnState $Ids $li0.file).vehicle) { $seen = $true; break } } catch { }
    Start-Sleep -Seconds 2
  }
  if (-not $seen) {
    $msgs = (@(Get-RRUi | Where-Object { $_.Type -eq 'Text' -and $_.Name -match '(?i)required|invalid|exist|error|already' } | ForEach-Object { $_.Name.Trim() }) | Select-Object -First 3) -join ' | '
    if (Get-Command Save-RRIntelShot -ErrorAction SilentlyContinue) { try { $null = Save-RRIntelShot 'own-vehicle-create-failed' } catch { } }
    throw "MAC1 did not show the vehicle $($Ids.plate) within 30 s after Create$(if ($msgs) { ": $msgs" })."
  }
  Write-RRAutoLog "Vehicle $($Ids.plate) created for '$($Ids.customer)'."
  # MAC1 asks the mileage of the new vehicle at once: not needed here (the work order asks it again).
  $cancel = @(Get-RRUi | Where-Object { $_.Type -eq 'Button' -and $_.Name -eq 'Cancel' -and $_.CX -lt 440 })[0]
  if ($cancel) { Invoke-RRClickAt $cancel.CX $cancel.CY 1500 }
  $back = @(Get-RRUi | Where-Object { $_.Id -eq 'BackIcon' } | Sort-Object CX)[0]; if ($back) { Invoke-RRClickAt $back.CX $back.CY 2500 }
}

# Makes sure the tool's own customer and vehicle exist; returns the plate to use, or '' when they could not
# be made (the run then uses the team vehicles and says so).
function Initialize-RROwnVehicle([string]$Company) {
  $li = Get-RRMac1LocalInfo -CompanyName $Company
  if (-not $li.file) { Write-RRAutoLog "Own vehicle: MAC1's local data was not found ($($li.message))."; return '' }
  $ids = Get-RROwnIds $Company
  $st = Get-RROwnState $ids $li.file
  if ($st.vehicle) { Write-RRAutoLog "Own vehicle $($ids.plate) of '$($st.vehicleCustomer)' found in MAC1."; return $ids.plate }
  try {
    if (-not $st.customer) { New-RROwnCustomer $ids } else { Write-RRAutoLog "Own customer '$($ids.customer)' found in MAC1." }
    New-RROwnVehicle $ids
    $t0 = Get-Date
    while (((Get-Date) - $t0).TotalSeconds -lt 30) { if ((Get-RROwnState $ids $li.file).vehicle) { return $ids.plate }; Start-Sleep -Seconds 2 }
    Write-RRAutoLog "Own vehicle $($ids.plate): created on the screen but not yet in MAC1's local data; it is used."
    return $ids.plate
  } catch {
    if ($_.Exception.Message -like 'RR-STOP:*') { throw }
    Write-RRAutoLog "Own vehicle could not be created: $($_.Exception.Message)"
    try { Show-RRDashboard } catch { }
    return ''
  }
}

# MAC1 1.2.605 asks the current mileage before a work order of a vehicle (Enter mileage panel). A value above
# the last reading is entered: the last reading + 10 km, or 1000 km when the vehicle has none.
function Complete-RRMileage {
  if (-not (Find-RRUi -Name 'Enter mileage' -Type Text)) { return $false }
  $skip = Find-RRUi -Name 'Skip' -Type Button
  if ($skip) { Invoke-RRClickAt $skip.CX $skip.CY 1500; return $true }
  $ui = Get-RRUi
  $lab = @($ui | Where-Object { $_.Type -eq 'Text' -and $_.Name -and $_.Name.Trim() -eq 'Last mileage' })[0]
  $last = 0
  if ($lab) { $v = @($ui | Where-Object { $_.Type -eq 'Text' -and $_.CX -gt $lab.CX -and [Math]::Abs($_.CY - $lab.CY) -le 10 -and $_.Name -match '^\s*[\d,]+(\.\d+)?\s*(km)?\s*$' })[0]; if ($v) { $last = [int](([regex]::Match($v.Name, '[\d,]+')).Value -replace ',', '') } }
  $km = if ($last -gt 0) { $last + 10 } else { 1000 }
  $edit = @($ui | Where-Object { $_.Type -eq 'Edit' -and $_.CX -lt 440 -and $_.CY -gt 350 -and $_.CY -lt 500 })[0]
  if ($edit) { Invoke-RRClickAt $edit.CX $edit.CY 400 } else { Invoke-RRClickAt 200 413 400 }
  Send-RRText ([string]$km)
  Invoke-RRClick -Name 'Save Mileage' -Type Button -WaitMs 2500 | Out-Null
  Write-RRAutoLog "Mileage $km km entered (last reading $(if ($last) { $last } else { 'none' }))."
  return $true
}

# The tool's own vehicle must start the run with no open work order: one left by a stopped run (or by a test)
# is voided; a new empty one is deleted. Only the tool's own vehicle is touched.
function Clear-RROwnOpenWo([string]$Plate, [string]$Bay) {
  $w = Open-RRWorkOrder $Plate $Bay
  $lines = @(Get-RRUi | Where-Object { $_.Type -eq 'Text' -and $_.Name -eq 'There are no items added' }).Count -eq 0
  if ($w.reused -or $lines) {
    Write-RRAutoLog "Own vehicle $Plate had an open work order $($w.woNo) with items: voiding it."
    Invoke-RRVoidWo
  } else {
    $back = @(Get-RRUi | Where-Object { $_.Id -eq 'WorkOrderBackButton' })[0]
    if ($back) { Invoke-RRClickAt $back.CX $back.CY 2000 }
    $del = Wait-RRUi -Name 'Delete it' -Type Button -TimeoutSec 5 -Optional
    if ($del) { Invoke-RRClickAt $del.CX $del.CY 2500 }
  }
  Show-RRDashboard
}
