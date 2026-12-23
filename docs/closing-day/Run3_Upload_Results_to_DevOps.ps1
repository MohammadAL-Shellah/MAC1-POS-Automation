# US-432 run 3 (2026-12-23, build 1.2.610): creates a manual Test Run on plan 1882 / suite 2398 for the executed cases,
# sets outcomes and comments, attaches the annotated screenshots to each Test Result and, as fixed reference images,
# to each Test Case work item that has no attachment yet. Run without -Apply for a dry run.
param([switch]$Apply)
$ErrorActionPreference = 'Stop'
$base = "https://devops2.minerets.com/DefaultCollection/Shop"
$plan = 1882; $suite = 2398; $build = '1.2.610'; $day = '2026-12-23'
$shots = "c:\Users\m.alshellah\MAC1-POS-Automation\QA-Database-Reference\Screenshots\US-432-Closing-Day"
$ids = [ordered]@{
  'TC-CD-012' = 2410
  'TC-CD-014' = 2412
  'TC-CD-015' = 2413
  'TC-CD-016' = 2414
  'TC-CD-018' = 2416
  'TC-CD-019' = 2417
  'TC-CD-021' = 2419
  'TC-CD-070' = 3147
  'TC-CD-071' = 3148
  'TC-CD-091' = 3168
  'TC-CD-092' = 3169
  'TC-CD-094' = 3171
  'TC-CD-096' = 3173
}

$results = [ordered]@{
  'TC-CD-012' = @('Inconclusive', 'Needs Investigation: partly covered. 23/12: number, type, customer, plate, items, value, date and user are shown for WO - TO_11000549 and 550 and match DB D34. Not checked: a pending invoice and a document with a Contract Number, no such data on the open days.')
  'TC-CD-014' = @('Passed', 'WO - TO_11000373: question ''Are you sure you want to delete the selected vouchers?'', after Yes the label Voided. DB D28: New until Close Day, Cancelled when 22/12 was closed (15:12:03). DB D31: no stock movement. This single Void was first undone with Back, then saved together with WO 547.')
  'TC-CD-015' = @('Passed', 'WO - TO_11000371: Void, then No. The voucher stays on the list and DB D28 is unchanged.')
  'TC-CD-016' = @('Passed', '22/12 had two holding vouchers. Both selected and voided in one step: label Voided on both, footer ''0 keep, 2 void''. DB D28: both Cancelled when the day was closed. Two vouchers were available, not three.')
  'TC-CD-018' = @('Passed', 'WO - TO_11000377 of 21/12: question text as in the story, after Yes the Work Order opens for payment, 5,320.00 paid in Cash. DB D30: INV - TO_11000380 is Submitted on working day 21/12. The stock quantity of the package is a separate finding, see TC-CD-094.')
  'TC-CD-019' = @('Failed', 'Two vouchers selected on 22/12: only Keep for next day and Void are shown, no Complete button. With one voucher Complete is offered. Same as closed Bug 1283. Bug draft e-20261223-011.')
  'TC-CD-021' = @('Failed', 'WO - TO_11000371 kept when 20/12 was closed. Question and label Kept are right, and it is saved only at Close Day. Failed because it did not move to the next working day: DB D28 has IsShiftedEOD 1 and ShiftedFrom TO_11000056, but WorkingDay is still TO_11000056 while 21/12 was open. No label in the Vouchers List or on the Workorder screen. Story 1.3.7.1. Bug draft e-20261223-013.')
  'TC-CD-070' = @('Inconclusive', 'Needs Investigation. Keep and Void are saved only at Close Day (DB D28 before and after). Complete is saved at payment: WO - TO_11000377 was Submitted at 15:03:58, before 21/12 was closed at 3:09 PM. Waiting for question e-20261223-012. The three actions were done on three days, not on one.')
  'TC-CD-071' = @('Passed', 'Back after Keep shows the warning that the action is only applied when the day is closed. After Yes the action is gone. DB D28 is unchanged.')
  'TC-CD-091' = @('Passed', 'Deposit TO_11000009 (slip QA091-2312) of 260.00 for 18/11. 300 typed goes back to 260.00, the Cash to Deposit of that day, without a message. DB D26: linked to TO_11000029 with 260. Expected Cash Balance stays 14,283.00. The case says 300, but 18/11 was closed with 260.00 to deposit.')
  'TC-CD-092' = @('Failed', 'Vouchers List: WO 373 is Cancelled, WO 377 is Submitted with its invoice, both match DB D28. Failed on the kept WO 371: New, but without a shifted label and still on the closed day. Bug draft e-20261223-013.')
  'TC-CD-094' = @('Failed', 'The voided WO moved no stock and the completed one moved it once. Failed on the quantity: WO - TO_11000550 sold Package 1 with quantity 2 for 1,180.00, but the parts of one package went out (DB D31, D33). Same on WO - TO_11000377 with 8 packages. Executive Summary fits the movement: Net 1,026.09, cost 1,132.00, Gross Profit -105.91. Bug draft e-20261223-010.')
  'TC-CD-096' = @('Failed', 'End of Day report 23/11 to 23/12 against DB D23. 30/11 shows Expected Cash 197.75 (DB 697.75) and 01/12 shows 600.00 (DB 100.00): INV - TO_11000174 is counted by its date, not by its working day (DB D25). The 9 open days are shown as Submitted with a closing time. No Deposit and Left in Drawer columns. Existing Bug 3086.')
}

function Files($cid) { @(Get-ChildItem $shots -File | Where-Object { $_.Name -match "^$cid`_(ui|db)_run2312c_" -and $_.Extension -eq '.png' } | Sort-Object Name) }
foreach ($k in $results.Keys) { "{0} {1} {2}: {3}" -f $k, $ids[$k], $results[$k][0], ((Files $k).Name -join ', ') }
if (-not $Apply) { return }

$points = (Invoke-RestMethod -UseDefaultCredentials -Uri "$base/_apis/test/plans/$plan/suites/$suite/points?api-version=5.0").value
$want = @($ids.Values | ForEach-Object { [string]$_ })
$pointIds = @($points | Where-Object { $want -contains [string]$_.testCase.id } | ForEach-Object { $_.id })
if ($pointIds.Count -ne $ids.Count) { throw "expected $($ids.Count) points, found $($pointIds.Count)" }

$runBody = @{ name = "US-432 Closing Day run 3 - build $build - $day"; plan = @{ id = "$plan" }; pointIds = $pointIds; automated = $false; buildNumber = $build; state = 'InProgress' } | ConvertTo-Json -Depth 4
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
