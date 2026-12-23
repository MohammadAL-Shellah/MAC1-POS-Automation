# US-432 run 4 (2026-12-23, build 1.2.610): creates a manual Test Run on plan 1882 / suite 2398 for the executed cases,
# sets outcomes and comments, attaches the annotated screenshots to each Test Result and, as fixed reference images,
# to each Test Case work item that has no attachment yet. Run without -Apply for a dry run.
param([switch]$Apply)
$ErrorActionPreference = 'Stop'
$base = "https://devops2.minerets.com/DefaultCollection/Shop"
$plan = 1882; $suite = 2398; $build = '1.2.610'; $day = '2026-12-23'
$shots = "c:\Users\m.alshellah\MAC1-POS-Automation\QA-Database-Reference\Screenshots\US-432-Closing-Day"
$ids = [ordered]@{
  'TC-CD-050' = 2448
  'TC-CD-056' = 2454
  'TC-CD-057' = 2455
  'TC-CD-060' = 2458
  'TC-CD-069' = 3146
  'TC-CD-086' = 3163
  'TC-CD-087' = 3164
  'TC-CD-088' = 3165
  'TC-CD-089' = 3166
}

$results = [ordered]@{
  'TC-CD-050' = @('Failed', 'Day 23/12 closed. Workorder is blocked with ''Working day not opened''. A cash return is not blocked: Full Return of INV - TO_11000383 was completed at 15:50:02, after the close at 15:48:17. DB D38: RTN - TO_11000040 has no working day. Story 5.4 and 5.4.1. Bug draft e-20261223-015.')
  'TC-CD-056' = @('Inconclusive', 'Needs Investigation. The message of 6.1.4 appears (buttons Ok and Cancel), after Ok the day is open and DB D35 has the log row with user and time. Not found: the canceled/removed flag of 6.3 on the close before; SalWorkingDayLog has no column for it (DB D39). Waiting for question e-20261222-077.')
  'TC-CD-057' = @('Passed', 'Cancel on the reopen message: the day stays closed, Expected Cash is unchanged and DB D35 has no new row. The X of the message does the same (tried after a later close). The buttons are Ok and Cancel, the story says yes/no.')
  'TC-CD-060' = @('Passed', 'Second close of 23/12: system cash 360.00 = 100.00 left in the drawer + 210.00 + 50.00 of the new invoices. The Z-Report has the whole day (3 invoices, 1,440.00). DB D35: both closes with user and time, DB D37: the new invoices belong to the day.')
  'TC-CD-069' = @('Inconclusive', 'Needs Investigation. DB D35 has open, close, reopen and second close in the right order with user, time and amounts, and IsClosed is 0 after the reopen. The first close has no canceled/removed mark and SalWorkingDayLog has no column for it (DB D39). Waiting for question e-20261222-077.')
  'TC-CD-086' = @('Passed', 'After the reopen no Open Day or start balance is asked, the opening stays 10:10 AM and 500.00. WO - TO_11000549 was paid, INV - TO_11000382 belongs to TO_11000059 (DB D37). DB D35: one working day for the date.')
  'TC-CD-087' = @('Inconclusive', 'Needs Investigation of the text only. With no open day the Work Order is refused and nothing is saved (DB D34). The message is ''Working day not opened''; the case expects ''Operation not allowed: please open the day before proceeding'' (comment in story 431).')
  'TC-CD-088' = @('Inconclusive', 'Needs Investigation of the text only. With no open day the kept WO - TO_11000549 cannot be opened for payment: Workorder shows ''Working day not opened'' and Voucher Details has no payment. Its invoice was made only after the reopen (DB D37). The case expects the text of the comment in story 431.')
  'TC-CD-089' = @('Failed', 'With no open day the return is not refused: RTN - TO_11000040 of 50.00 cash was completed and has no working day (DB D38). With the day open again RTN - TO_11000041 of 40.00 is saved on TO_11000059 and Expected Cash goes from 23.00 to -17.00. Both invoices are of 23/12. Bug draft e-20261223-015.')
}

function Files($cid) { @(Get-ChildItem $shots -File | Where-Object { $_.Name -match "^$cid`_(ui|db)_run2312d_" -and $_.Extension -eq '.png' } | Sort-Object Name) }
foreach ($k in $results.Keys) { "{0} {1} {2}: {3}" -f $k, $ids[$k], $results[$k][0], ((Files $k).Name -join ', ') }
if (-not $Apply) { return }

$points = (Invoke-RestMethod -UseDefaultCredentials -Uri "$base/_apis/test/plans/$plan/suites/$suite/points?api-version=5.0").value
$want = @($ids.Values | ForEach-Object { [string]$_ })
$pointIds = @($points | Where-Object { $want -contains [string]$_.testCase.id } | ForEach-Object { $_.id })
if ($pointIds.Count -ne $ids.Count) { throw "expected $($ids.Count) points, found $($pointIds.Count)" }

$runBody = @{ name = "US-432 Closing Day run 4 - build $build - $day"; plan = @{ id = "$plan" }; pointIds = $pointIds; automated = $false; buildNumber = $build; state = 'InProgress' } | ConvertTo-Json -Depth 4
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
