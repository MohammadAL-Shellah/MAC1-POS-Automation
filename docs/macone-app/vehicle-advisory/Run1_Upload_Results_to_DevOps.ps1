# US-1718 run 1 (2026-11-30, build 1.2.532): creates a manual Test Run on plan 1882 / suite 2321 for the executed cases,
# sets outcomes and comments, attaches the annotated screenshots to each Test Result and, as fixed reference images,
# to each Test Case work item that has no attachment yet. Run without -Apply for a dry run.
param([switch]$Apply)
$ErrorActionPreference = 'Stop'
$base = "https://devops2.minerets.com/DefaultCollection/Shop"
$plan = 1882; $suite = 2321; $build = '1.2.532'
$S = Split-Path $MyInvocation.MyCommand.Path
$shots = "c:\Users\m.alshellah\MAC1-POS-Automation\QA-Database-Reference\Screenshots\US-1718-Vehicle-Advisory-VIS"
$ids = Get-Content "$S\VIS_Test_Cases_DevOps_IDs.json" -Raw | ConvertFrom-Json

$P = 'Passed'; $I = 'Inconclusive'
$results = [ordered]@{
  'TC-VIS-001' = @($P, 'Vehicle Advisory is listed on the Cart Actions tab of WO TO_11000248 (1111BBB). No DB impact.')
  'TC-VIS-003' = @($P, 'VIS opened directly without a VIN prompt; header 1111BBB NISSAN NAVARA - 2019. DB C1/C1b: VIN VSKVD3C4XKA111192, NISSAN, NAVARA, 2019.')
  'TC-VIS-012' = @($P, 'Add + beside Battery 70Ah (1520865F0E) and engine oil - f (8847). DB C2: both codes exist once in InvItem.')
  'TC-VIS-014' = @($P, 'Battery 70Ah added once: qty 1, 97.75; Total 97.75 = 85.00 + Tax 12.75; VIS button changes to Remove. DB C4: one SalWorkOrderItem row, qty 1.')
  'TC-VIS-015' = @($I, 'Needs Investigation: after Add the VIS card shows Remove, so a second Add is impossible from VIS while the item list adds qty +1 (qty 2, 195.50). Remove in VIS deletes the whole line even at qty 2, without confirmation. Waiting for the business answer.')
  'TC-VIS-021' = @($P, 'DB C3: 507 items before and 507 after a VIS session on WO TO_11000249; C2 rows unchanged. No item created or changed.')
  'TC-VIS-023' = @($P, 'Cart empty, Total 0.00 before and after closing VIS without Add. DB C4: no extra line saved.')
  'TC-VIS-028' = @($P, 'Four quick clicks on Vehicle Advisory open one screen; one Back returns to the WO with an empty cart. No DB impact.')
  'TC-VIS-029' = @($P, 'Filter Items panel shows Compatible with the vehicle (off) with Price Range, Items with a discount, Sort By, Availability, Item Type, Reset and Apply. No DB impact.')
  'TC-VIS-030' = @($P, 'Filter on: only Battery 70Ah listed, tagged Compatible. DB C2: code 1520865F0E matches.')
  'TC-VIS-031' = @($P, 'Compatible + In Stock gives Battery 70Ah; switching Compatible off keeps In Stock (out-of-stock QA_SST Engine Oil not listed). No DB impact.')
  'TC-VIS-032' = @($P, 'Compatible + Price 90-100 + In Stock + Product + search Batt gives Battery 70Ah; Price 100-200 gives No items found. No DB impact.')
  'TC-VIS-036' = @($P, 'Compatible tag on Battery 70Ah in the filtered list and in the full list. No DB impact.')
  'TC-VIS-037' = @($P, 'VIS compatible list and the filtered item list both contain only Battery 70Ah. No DB impact.')
  'TC-VIS-038' = @($P, 'No Compatible tag on Battery 45Ah, 60Ah, 90Ah, Car Wash and Tire - Item. No DB impact.')
  'TC-VIS-046' = @($P, 'RService in the cart shows Added to Current WO in green in Maintenance. Note for Q6: its Next date changed to 30 Nov 2028 and Next mileage to -.')
  'TC-VIS-049' = @($I, 'Needs Investigation: WO TO_11000248 paid 97.75 Cash; qty 50 to 49; invoice INV - TO_11000173; Sales, Net and VAT match. Sale costed 55.00 (C5-C7) so Gross Profit 30.00 is consistent, but Stock Value fell only 10.00 (Branch Store received at 10.00). Inventory Value formula open since story 214.')
  'TC-VIS-050' = @($P, 'New WO TO_11000249: Vehicle History shows TO_11000248 on top (30 Nov 2026, 97.75, Battery 70Ah, m.alshellah). DB C8: list = Submitted WOs newest first.')
}

function Files($cid) { @(Get-ChildItem $shots -File -Filter "$cid`_*.png" | Sort-Object Name) }
foreach ($k in $results.Keys) { "{0} {1} {2} files={3}" -f $k, $ids.$k, $results[$k][0], (Files $k).Count }
if (-not $Apply) { return }

# points of the suite for the executed cases
$points = (Invoke-RestMethod -UseDefaultCredentials -Uri "$base/_apis/test/plans/$plan/suites/$suite/points?api-version=5.0").value
$want = @($results.Keys | ForEach-Object { [string]$ids.$_ })
$pointIds = @($points | Where-Object { $want -contains [string]$_.testCase.id } | ForEach-Object { $_.id })
"points: $($pointIds.Count)"

$runBody = @{ name = "US-1718 VIS run 1 - build $build - 2026-11-30"; plan = @{ id = "$plan" }; pointIds = $pointIds; automated = $false; buildNumber = $build; state = 'InProgress' } | ConvertTo-Json -Depth 4
$run = Invoke-RestMethod -UseDefaultCredentials -Method Post -Uri "$base/_apis/test/runs?api-version=5.0" -ContentType 'application/json' -Body ([Text.Encoding]::UTF8.GetBytes($runBody))
"run $($run.id)"
$res = (Invoke-RestMethod -UseDefaultCredentials -Uri "$base/_apis/test/runs/$($run.id)/results?api-version=5.0").value

$byCase = @{}; foreach ($k in $results.Keys) { $byCase[[string]$ids.$k] = $k }
$patch = @()
foreach ($r in $res) {
  $k = $byCase[[string]$r.testCase.id]
  $patch += @{ id = $r.id; outcome = $results[$k][0]; state = 'Completed'; comment = "Build $build, QA - Company, 2026-11-30. " + $results[$k][1] }
}
Invoke-RestMethod -UseDefaultCredentials -Method Patch -Uri "$base/_apis/test/runs/$($run.id)/results?api-version=5.0" -ContentType 'application/json' -Body ([Text.Encoding]::UTF8.GetBytes((ConvertTo-Json -Depth 4 @($patch)))) | Out-Null
"results updated: $($patch.Count)"

foreach ($r in $res) {
  $k = $byCase[[string]$r.testCase.id]; $wi = [string]$r.testCase.id
  $files = Files $k
  foreach ($f in $files) {
    $b64 = [Convert]::ToBase64String([IO.File]::ReadAllBytes($f.FullName))
    $body = @{ stream = $b64; fileName = $f.Name; comment = "$k evidence, build $build, 2026-11-30"; attachmentType = 'GeneralAttachment' } | ConvertTo-Json
    Invoke-RestMethod -UseDefaultCredentials -Method Post -Uri "$base/_apis/test/runs/$($run.id)/results/$($r.id)/attachments?api-version=5.0-preview.1" -ContentType 'application/json' -Body $body | Out-Null
  }
  # Test Case reference images: only when the work item has no attachment yet
  $w = Invoke-RestMethod -UseDefaultCredentials -Uri "$base/_apis/wit/workitems/$wi`?`$expand=relations&api-version=5.0"
  $has = @($w.relations | Where-Object { $_.rel -eq 'AttachedFile' }).Count
  if ($has -eq 0 -and $files.Count) {
    $ops = @()
    foreach ($f in $files) {
      $a = Invoke-RestMethod -UseDefaultCredentials -Method Post -Uri "$base/_apis/wit/attachments?fileName=$($f.Name)&api-version=5.0" -ContentType 'application/octet-stream' -Body ([IO.File]::ReadAllBytes($f.FullName))
      $ops += @{ op = 'add'; path = '/relations/-'; value = @{ rel = 'AttachedFile'; url = $a.url; attributes = @{ comment = "Reference image, first run with evidence: run $($run.id), build $build, 2026-11-30" } } }
    }
    Invoke-RestMethod -UseDefaultCredentials -Method Patch -Uri "$base/_apis/wit/workitems/$wi`?api-version=5.0" -ContentType 'application/json-patch+json' -Body ([Text.Encoding]::UTF8.GetBytes((ConvertTo-Json -Depth 6 @($ops)))) | Out-Null
  }
  "{0} {1}: {2} files on result, test case had {3} attachments" -f $k, $wi, $files.Count, $has
}
Invoke-RestMethod -UseDefaultCredentials -Method Patch -Uri "$base/_apis/test/runs/$($run.id)?api-version=5.0" -ContentType 'application/json' -Body (@{ state = 'Completed' } | ConvertTo-Json) | Out-Null
"run $($run.id) completed"
