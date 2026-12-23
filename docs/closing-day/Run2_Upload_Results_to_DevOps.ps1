# US-432 run 2 (2026-12-23, build 1.2.610): creates a manual Test Run on plan 1882 / suite 2398 for the executed cases,
# sets outcomes and comments, attaches the annotated screenshots to each Test Result and, as fixed reference images,
# to each Test Case work item that has no attachment yet. Run without -Apply for a dry run.
param([switch]$Apply)
$ErrorActionPreference = 'Stop'
$base = "https://devops2.minerets.com/DefaultCollection/Shop"
$plan = 1882; $suite = 2398; $build = '1.2.610'; $day = '2026-12-23'
$shots = "c:\Users\m.alshellah\MAC1-POS-Automation\QA-Database-Reference\Screenshots\US-432-Closing-Day"
$ids = [ordered]@{
  'TC-CD-008' = 2406
  'TC-CD-009' = 2407
  'TC-CD-010' = 2408
  'TC-CD-011' = 2409
  'TC-CD-013' = 2411
  'TC-CD-025' = 2423
  'TC-CD-026' = 2424
  'TC-CD-027' = 2425
  'TC-CD-028' = 2426
  'TC-CD-029' = 2427
  'TC-CD-030' = 2428
  'TC-CD-032' = 2430
  'TC-CD-033' = 2431
  'TC-CD-034' = 2432
  'TC-CD-035' = 2433
  'TC-CD-036' = 2434
  'TC-CD-038' = 2436
  'TC-CD-039' = 2437
  'TC-CD-040' = 2438
  'TC-CD-041' = 2439
  'TC-CD-042' = 2440
  'TC-CD-043' = 2441
  'TC-CD-045' = 2443
  'TC-CD-047' = 2445
  'TC-CD-048' = 2446
  'TC-CD-049' = 2447
  'TC-CD-053' = 2451
  'TC-CD-061' = 2459
  'TC-CD-062' = 2460
  'TC-CD-067' = 3144
  'TC-CD-072' = 3149
  'TC-CD-083' = 3160
  'TC-CD-105' = 3182
}

$results = [ordered]@{
  'TC-CD-008' = @('Failed', 'The list is oldest first, the oldest day has the tag Close Day, the others a lock, badge 28 days open. Failed because the day of 19/11 opened 11:11 shows Completed 2 while it has only 3 cancelled Work Orders (DB D14). The 2 documents are returns of the other 19/11 day, opened 11:27 (DB D20). Bug draft e-20261223-004.')
  'TC-CD-009' = @('Passed', 'The list shows 28 open days, all of branch Alshellah, the same days as DB D13. No day of another branch.')
  'TC-CD-010' = @('Passed', 'Clicked 17/11 while 16/11 was open: ''Please close the working day of 2026/11/16 first.'' and the day did not open.')
  'TC-CD-011' = @('Passed', 'Back on Holding Vouchers returns to the full list (28 days). The back arrow on Cash Deposit returns to the Dashboard without the company screen. DB C7: the day stays open.')
  'TC-CD-013' = @('Passed', '16/11 has no pending documents: ''There is no pending voucher'' with Back and Next.')
  'TC-CD-025' = @('Passed', 'Methods with vouchers come first, the others under ''Show N methods with no vouchers''. All 9 methods follow the system order (DB D22), Credit Card is one line. Open question on the name only: the screen says STC Pay, the setup table says stc Qitaf (e-20261223-008).')
  'TC-CD-026' = @('Inconclusive', 'Needs Investigation. The screen works: quantities for 17/11 gave the right subtotals, Total counted 825.00, and Confirm wrote 825.00 in Counted of Cash. DB D18: no row is saved in SalWorkingDayCashCounted for the day, the table named in the case. Waiting for question e-20261222-078.')
  'TC-CD-027' = @('Passed', 'Typed 900 directly without denominations: accepted, Variance -10.00.')
  'TC-CD-028' = @('Inconclusive', 'Needs Investigation: the limits are not in the story (question e-20261207-016). Seen: the minus sign is not accepted, 910.129 is cut to 910.12, 99999999999 is accepted and shown as cash over.')
  'TC-CD-029' = @('Failed', 'Typed 25 for Tabby with System amount 0.00: accepted, Variance +25.00. Bug 1194 expects this to be blocked. Bug draft e-20261223-005.')
  'TC-CD-030' = @('Passed', 'HideNetCash = No: System amount, copy icon and Variance are shown.')
  'TC-CD-032' = @('Failed', '16/11 is right (Cash 910.00 = 100 opening + 810 receipts, Hala 30.00). Failed on 19/11 opened 11:11: Cash shows 25.10, the database gives 150.00 (opening 150.00, no documents). Returns of 124.90 from the other 19/11 day are deducted. DB D21: 171 rows checked, this is the only difference. Bug draft e-20261223-004.')
  'TC-CD-033' = @('Passed', 'Counted 900 of 910.00: Variance -10.00 in red, footer ''cash short 10.00''.')
  'TC-CD-034' = @('Passed', 'Counted 920 of 910.00: Variance +10.00 in green, footer ''cash over 10.00''.')
  'TC-CD-035' = @('Passed', 'Counted 910 of 910.00: Match, no warning in the footer.')
  'TC-CD-036' = @('Passed', 'The copy icon puts 910.00 in Counted and Variance shows Match.')
  'TC-CD-038' = @('Passed', 'Cash Deposit opens with Left in Drawer 0 and Cash to Deposit 910.00 = Total Counted Cash.')
  'TC-CD-039' = @('Passed', 'Left in Drawer 50: Cash to Deposit 860.00. DB D18: deposit 860 and left 50 are saved for 16/11.')
  'TC-CD-040' = @('Passed', 'Cleared Left in Drawer after 50: Cash to Deposit is 910.00 again. On 27/11 a value was cleared before closing: DB D18 saved deposit 514 and left 0.')
  'TC-CD-041' = @('Inconclusive', 'Needs Investigation. Above the total is refused: Left 600 of 500.00 counted on 14/12, ''Cash to deposit cannot be negative.'', the day stays open. Left equal to the total (248.05 on 25/11) is accepted with Cash to Deposit 0.00, while story 4.3 says it is always above 0. Waiting for question e-20261207-007.')
  'TC-CD-042' = @('Passed', '21/11 closed with Left in Drawer 0: accepted, Summary Z-Report opens.')
  'TC-CD-043' = @('Failed', 'All fields are shown, and 16/11 equals the database. Failed on 19/11 opened 11:11: Total Returned Amount 124.90, Number of Transactions 2 and Cash 25.10, but this day has no returns (DB D20: both belong to the day opened 11:27). Bug draft e-20261223-004.')
  'TC-CD-045' = @('Passed', '16/11 closed with a note. DB D18 and D19: IsClosed 1, system 910, counted 910, deposit 860, left 50, the note and the counted value per method are saved and equal to the screens.')
  'TC-CD-047' = @('Passed', 'The Dashboard shows 13,373.59. DB B5: the open days add up to the same amount when the days that were closed once and reopened (13, 14 and 15/12) are left out.')
  'TC-CD-048' = @('Inconclusive', 'Needs Investigation. After closing 16/11 (system cash 910.00, deposit 860.00, left 50.00) Expected Cash Balance went from 23,896.00 to 22,986.00: 910.00 less. The case expects 860.00 less, because 50.00 stays in the drawer. Waiting for question e-20261223-006.')
  'TC-CD-049' = @('Inconclusive', 'Needs Investigation. 17/11: 825.25 less, 18/11: 300.00 less although only 260.00 was deposited and 50.00 stayed in the drawer. The balance drops by the full system cash each time. Waiting for question e-20261223-006.')
  'TC-CD-053' = @('Passed', 'Left from Cash Deposit with the back arrow: the Dashboard opens. DB C7: IsClosed 0, close amounts 0, no counted or log row. The 5 drawer rows were made on purpose in TC-CD-062.')
  'TC-CD-061' = @('Passed', 'Five reasons, none selected. Open drawer without a reason: ''Please select a reason.'' and nothing is logged. The case text says no message appears; it is outdated.')
  'TC-CD-062' = @('Passed', 'Each of the five reasons was used once with a note. DB D15 and D17: five rows with the right reason, note, user M98 and day TO_11000027.')
  'TC-CD-067' = @('Passed', 'DB C6: a new row for 16/11 with IsClosed 1, the user, the time and the same amounts as the Z-Report.')
  'TC-CD-072' = @('Passed', 'Counted and Variance show two decimals (2967.03, 249.00, -0.25). DB D21: the amounts equal the database; the only difference in 171 rows is the 19/11 day of bug draft e-20261223-004.')
  'TC-CD-083' = @('Passed', '26/11 closed with Left in Drawer 30 while 23/12 was open. DB D18: the start balance of 23/12 stays 500.')
  'TC-CD-105' = @('Passed', 'Search ''Role User'' lists only 17/11. Filter 01/12 to 22/12 lists only days in the range, oldest first. Reset brings back all days.')
}

function Files($cid) { @(Get-ChildItem $shots -File | Where-Object { $_.Name -match "^$cid`_(ui|db)_run2312b_" -and $_.Extension -eq '.png' } | Sort-Object Name) }
foreach ($k in $results.Keys) { "{0} {1} {2}: {3}" -f $k, $ids[$k], $results[$k][0], ((Files $k).Name -join ', ') }
if (-not $Apply) { return }

$points = (Invoke-RestMethod -UseDefaultCredentials -Uri "$base/_apis/test/plans/$plan/suites/$suite/points?api-version=5.0").value
$want = @($ids.Values | ForEach-Object { [string]$_ })
$pointIds = @($points | Where-Object { $want -contains [string]$_.testCase.id } | ForEach-Object { $_.id })
if ($pointIds.Count -ne $ids.Count) { throw "expected $($ids.Count) points, found $($pointIds.Count)" }

$runBody = @{ name = "US-432 Closing Day run 2 - build $build - $day"; plan = @{ id = "$plan" }; pointIds = $pointIds; automated = $false; buildNumber = $build; state = 'InProgress' } | ConvertTo-Json -Depth 4
$run = Invoke-RestMethod -UseDefaultCredentials -Method Post -Uri "$base/_apis/test/runs?api-version=5.0" -ContentType 'application/json' -Body ([Text.Encoding]::UTF8.GetBytes($runBody))
"run $($run.id)"
$res = (Invoke-RestMethod -UseDefaultCredentials -Uri "$base/_apis/test/runs/$($run.id)/results?api-version=5.0").value

$byCase = @{}; foreach ($k in $ids.Keys) { $byCase[[string]$ids[$k]] = $k }
$patch = @(foreach ($r in $res) {
  $k = $byCase[[string]$r.testCase.id]
  @{ id = $r.id; outcome = $results[$k][0]; state = 'Completed'; comment = "Build $build (950), QA - Company, branch Alshellah, $day. " + $results[$k][1] }
})
Invoke-RestMethod -UseDefaultCredentials -Method Patch -Uri "$base/_apis/test/runs/$($run.id)/results?api-version=5.0" -ContentType 'application/json' -Body ([Text.Encoding]::UTF8.GetBytes((ConvertTo-Json -Depth 4 @($patch)))) | Out-Null

foreach ($r in $res) {
  $wi = [string]$r.testCase.id; $k = $byCase[$wi]; $files = Files $k
  foreach ($f in $files) {
    $body = @{ stream = [Convert]::ToBase64String([IO.File]::ReadAllBytes($f.FullName)); fileName = $f.Name; comment = "$k evidence, build $build, $day"; attachmentType = 'GeneralAttachment' } | ConvertTo-Json
    Invoke-RestMethod -UseDefaultCredentials -Method Post -Uri "$base/_apis/test/runs/$($run.id)/results/$($r.id)/attachments?api-version=5.0-preview.1" -ContentType 'application/json' -Body $body | Out-Null
  }
  # Test Case reference images: only when the work item has no attachment yet
  $w = Invoke-RestMethod -UseDefaultCredentials -Uri "$base/_apis/wit/workitems/$wi`?`$expand=relations&api-version=5.0"
  $has = @($w.relations | Where-Object { $_.rel -eq 'AttachedFile' }).Count
  if ($has -eq 0 -and $files.Count) {
    $ops = @(foreach ($f in $files) {
      $a = Invoke-RestMethod -UseDefaultCredentials -Method Post -Uri "$base/_apis/wit/attachments?fileName=$($f.Name)&api-version=5.0" -ContentType 'application/octet-stream' -Body ([IO.File]::ReadAllBytes($f.FullName))
      @{ op = 'add'; path = '/relations/-'; value = @{ rel = 'AttachedFile'; url = $a.url; attributes = @{ comment = "Reference image, first run with evidence: run $($run.id), build $build, $day" } } }
    })
    Invoke-RestMethod -UseDefaultCredentials -Method Patch -Uri "$base/_apis/wit/workitems/$wi`?api-version=5.0" -ContentType 'application/json-patch+json' -Body ([Text.Encoding]::UTF8.GetBytes((ConvertTo-Json -Depth 6 @($ops)))) | Out-Null
  }
  "{0} {1}: {2} files on result, test case had {3} attachments" -f $k, $wi, $files.Count, $has
}
Invoke-RestMethod -UseDefaultCredentials -Method Patch -Uri "$base/_apis/test/runs/$($run.id)?api-version=5.0" -ContentType 'application/json' -Body (@{ state = 'Completed' } | ConvertTo-Json) | Out-Null

# read back
$chk = (Invoke-RestMethod -UseDefaultCredentials -Uri "$base/_apis/test/runs/$($run.id)/results?api-version=5.0").value
foreach ($r in $chk) { $n = (Invoke-RestMethod -UseDefaultCredentials -Uri "$base/_apis/test/runs/$($run.id)/results/$($r.id)/attachments?api-version=5.0-preview.1").count; "check: case $($r.testCase.id) $($r.outcome) attachments $n" }
