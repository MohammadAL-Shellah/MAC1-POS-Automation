# US-432 run 7 (2026-12-24, build 1.2.610): next working day, Open Day and kept vouchers.
# Creates a manual Test Run on plan 1882 / suite 2398, sets outcomes and comments, attaches the annotated screenshots to each
# Test Result and to each Test Case work item that has no attachment yet. Run without -Apply for a dry run.
param([switch]$Apply)
$ErrorActionPreference = 'Stop'
$base = "https://devops2.minerets.com/DefaultCollection/Shop"
$plan = 1882; $suite = 2398; $build = '1.2.610'; $day = '2026-12-24'
$shots = "c:\Users\m.alshellah\MAC1-POS-Automation\QA-Database-Reference\Screenshots\US-432-Closing-Day"

$results = [ordered]@{
  'TC-CD-022' = @('Failed', 'Holding Vouchers of 23/12: five Work Orders (562 to 566) selected together, Keep, Yes: all five get the label Kept and are saved at Close Day. After Open Day of 24/12 they belong to the new day (DB D56). Failed on one part: no shifted label on the new day in WO info, Vouchers List or the Workorder screen (story 1.3.7.1), draft e-20261223-013. A pending invoice was not available, only Work Orders were kept.')
  'TC-CD-024' = @('Failed', 'WO - TO_11000556, kept from 23/12, was opened and paid on 24/12: INV - TO_11000391, 50.00 cash, belongs to TO_11000060 (DB D56, D58). Dashboard of 24/12: sales 50.00, net 43.48, VAT 6.52, cash 550.00 to 600.00, Completed 1. No stock row (service). Failed on one part: nothing marks the Work Order as shifted, draft e-20261223-013.')
  'TC-CD-051' = @('Failed', 'Day 23/12 open, log out and log in on 24/12: the Dashboard opens with no message about the previous day. Story 431 items 1 to 3.2 ask for the check after login. The message comes only after Menu > Open Day, and from there the flow works (TC-CD-079, 081). Draft e-20261224-001.')
  'TC-CD-052' = @('Passed', '23/12 closed with Left in Drawer 50.00. Open Day of 24/12 shows 50.00 and 550.00 (50 + default 500). Dashboard: Opening Cash Balance 550.00. DB C5: OpenBalanceCashAmount 550.')
  'TC-CD-068' = @('Passed', 'Open Day confirmed with 550.00. DB C6: new row at 00:19:56 with IsClosed 0, user M98 and OpenBalanceCashAmount 550.')
  'TC-CD-074' = @('Passed', 'Lift in drawer 50.00 (read only: a typed key changes only the start balance) and Start Cash Balance 550.00. DB C5: CloseLeftCashAmount 50 on 23/12, OpenBalanceCashAmount 550 on 24/12.')
  'TC-CD-075' = @('Inconclusive', 'Needs Investigation, partly checked. The last closed day 22/12 had 0.00 left (DB C5) and the Open Day screen shows Lift 0.00 and Start 500.00, as expected. Not confirmed and not saved: a date can be opened only once and 24/12 was used for TC-CD-074.')
  'TC-CD-076' = @('Inconclusive', 'Needs Investigation. DisplayLiftCashBalance = No (DB C3 = 0): Lift in drawer is hidden and Start Cash Balance is still 550.00, so the 50.00 left is added without being shown. The rule is not decided, question e-20261222-080. Viewed only, the day was not opened with this setting. Setting restored.')
  'TC-CD-077' = @('Inconclusive', 'Needs Investigation, partly checked. DisplayStartBalanceValue = No (DB C3 = 0): Start Cash Balance is 0.00 and 250 can be typed, as expected. Not saved: a date can be opened only once and 24/12 was used for TC-CD-074. Setting restored.')
  'TC-CD-078' = @('Failed', 'Edit Start Balance = Deny for role Branch Manager (DB D42, type 3). User Role changes 500.00 to 5,001.00 with the keypad and nothing is refused. Open shift was not pressed, so a check at save time was not tested. Same as Bug 1408 (Closed). Draft e-20261224-002. Permission restored (DB D42).')
  'TC-CD-079' = @('Inconclusive', 'Needs Investigation. Works: the message comes on Open Day, Close Day opens the sign-in and the list, 23/12 is closed (IsClosed 1) and 24/12 is opened (DB C5). Differs: the text is ''Previous Day Not Closed, Are you sure to continue?'' and not ''do you want to close?'', and after Finish MAC1 returns to the Dashboard, so the user clicks Open Day again. Question e-20261224-004.')
  'TC-CD-080' = @('Inconclusive', 'Needs Investigation, partly checked. Continue without closing opens the start balance screen and asks no access card. Cancelled there, because a date can be opened only once and 24/12 was needed for TC-CD-074. Two open days together were not checked in this case. Question e-20261224-004.')
  'TC-CD-081' = @('Passed', 'MustCloseDayBeforeOpening = Yes (DB C3 = 1): ''Previous Day Not Closed. Close it before opening a new day.'' with only Close Day and Cancel. DB C5: no day for 24/12 was created. Setting back to No. Note: story 431 3.2.1.1 can also be read as allowing Continue with access card, question e-20261224-005.')
  'TC-CD-082' = @('Failed', 'Close Working Day = Deny for role Branch Manager (DB D42). Right: Close Day is refused with ''Sorry, you do not have permission to close the working day.'' Wrong: user Role gets the same message and buttons as an authorised user, never ''Contact your Administrator to close or continue'', and Continue without closing asks no access card. With MustCloseDayBeforeOpening = Yes there is no Continue at all. Draft e-20261224-003. Permission restored.')
  'TC-CD-084' = @('Inconclusive', 'Needs Investigation. Cancel on the start balance screen creates no working day (DB C5). Workorder: ''Operation not allowed. Please open the day before proceeding''. Close Day: ''No opened days''. Reports open. Not found: a record of the cancel (DB C6, D57), question e-20261224-006. The list of allowed screens is question e-20261222-081.')
  'TC-CD-085' = @('Failed', 'After Open Day of 24/12 the kept Work Orders belong to TO_11000060 with ShiftedFrom TO_11000059 (DB D56) and the Dashboard counts 8 Pending. Failed on one part: no shifted label in WO info or Vouchers List, draft e-20261223-013.')
}
$state = Get-Content "$PSScriptRoot\US-432_Test_Cases_DevOps_IDs.json" -Raw | ConvertFrom-Json
$ids = [ordered]@{}; foreach ($k in $results.Keys) { $v = $state.$k; if ($v.id) { $v = $v.id }; if (-not $v) { throw "no ID for $k" }; $ids[$k] = [int]$v }
function Files($cid) { @(Get-ChildItem $shots -File | Where-Object { $_.Name -match "^$cid`_(ui|db)_run2412a_" -and $_.Extension -eq '.png' } | Sort-Object Name) }
foreach ($k in $results.Keys) { "{0} {1} {2}: {3}" -f $k, $ids[$k], $results[$k][0], ((Files $k).Name -join ', ') }
if (-not $Apply) { return }

$points = (Invoke-RestMethod -UseDefaultCredentials -Uri "$base/_apis/test/plans/$plan/suites/$suite/points?api-version=5.0").value
$want = @($ids.Values | ForEach-Object { [string]$_ })
$pointIds = @($points | Where-Object { $want -contains [string]$_.testCase.id } | ForEach-Object { $_.id })
if ($pointIds.Count -ne $ids.Count) { throw "expected $($ids.Count) points, found $($pointIds.Count)" }

$runBody = @{ name = "US-432 Closing Day run 7 - build $build - $day"; plan = @{ id = "$plan" }; pointIds = $pointIds; automated = $false; buildNumber = $build; state = 'InProgress' } | ConvertTo-Json -Depth 4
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
