# US-432 run 6 (2026-12-23, build 1.2.610): settings, access card, permissions, reminder, Portal, reports and blocked cases.
# Creates a manual Test Run on plan 1882 / suite 2398, sets outcomes and comments, attaches the annotated screenshots to each
# Test Result and to each Test Case work item that has no attachment yet. Run without -Apply for a dry run.
param([switch]$Apply)
$ErrorActionPreference = 'Stop'
$base = "https://devops2.minerets.com/DefaultCollection/Shop"
$plan = 1882; $suite = 2398; $build = '1.2.610'; $day = '2026-12-23'
$shots = "c:\Users\m.alshellah\MAC1-POS-Automation\QA-Database-Reference\Screenshots\US-432-Closing-Day"

$results = [ordered]@{
  'TC-CD-004' = @('Passed', 'Empty fields: ''Username is required'' and ''Password is required''. User usernot with a wrong password: ''Invalid username or password'', the list does not open. Cancel closes the panel and returns to the Dashboard.')
  'TC-CD-005' = @('Blocked', 'Not executed: the test PC uses a network cable that can only be cut by hand. Needs someone at the PC to disconnect it.')
  'TC-CD-006' = @('Blocked', 'Not executed: the test PC uses a network cable that can only be cut by hand. Needs someone at the PC to disconnect it.')
  'TC-CD-007' = @('Passed', 'QA user signs in on the Close Day panel and Opened Working Days opens with 23/12.')
  'TC-CD-017' = @('Passed', 'Delete / Void set to Deny for role Branch Manager. Void is shown, after Yes MAC1 says ''You do not have permission to perform this action'' and the voucher keeps no action. DB D42: permission Void of page 2 has type 3. Permission restored after the test.')
  'TC-CD-020' = @('Passed', 'Allow Keep Pending Vouchers = No (DB C3 = 0): Keep is missing from the action bar and from the voucher menu, only Complete and Void are there. Setting restored.')
  'TC-CD-023' = @('Passed', 'Keep = Yes with AC: after the question MAC1 asks for the access card code. Empty, 3-digit and wrong codes: ''Invalid PIN code''. A valid user code marks the voucher Kept. Setting restored.')
  'TC-CD-031' = @('Passed', 'Hide Net Cash = Yes: System amount, copy icon and Variance are hidden and Next opens Cash Deposit. Observation, question e-20261223-043: the electronic methods are still prefilled with the system amount and a toast says the counted cash is lower than calculated.')
  'TC-CD-037' = @('Passed', 'Edit Net Amount set to Deny: Counted is filled with the system amount and cannot be changed by typing, keypad or denominations. DB D42: type 3. After the restore the field can be edited.')
  'TC-CD-044' = @('Passed', 'Hide Net Cash = Yes: the lock panel has no variance, the Z-Report shows *** for System and has no Over / Short or Cash Variance. DB D48: the close is saved with system 50, counted 45, deposit 45.')
  'TC-CD-046' = @('Failed', 'The print message appears and the report prints, but the printed values are wrong. Screen: cash 2,090.00, variance 0.00. Printed: Cash In 7,000.00, Expected Cash 7,410.00, Difference -5,320.00. DB D50: the extra 5,320.00 is INV - TO_11000380 of working day 21/12 paid on 23/12. Same report and same kind of error as Bug 3086 (Resolved). Draft e-20261223-046.')
  'TC-CD-054' = @('Blocked', 'Not executed: the test PC uses a network cable that can only be cut by hand. Needs someone at the PC to disconnect it.')
  'TC-CD-055' = @('Passed', 'Working day 01/12 has no invoice and no return (DB D54) and was closed: all sales 0.00, cash = opening balance 100.00. A close with 0.00 cash (reopened 23/12, 16:35:10) is also accepted and saved as 0 / 0 / 0 (DB D35). A new day with a zero opening balance was not available.')
  'TC-CD-058' = @('Passed', 'Allow Open & Close Working Day = Not Allowed: ''The working day has already been closed today. Re-opening the day is not allowed.'' DB D48: no row for the refused try. Setting restored.')
  'TC-CD-059' = @('Passed', 'Allowed By Access Card: the reopen question, then the code. A wrong code is refused, a valid user code reopens the day at 17:19:53 (DB D48). Setting restored.')
  'TC-CD-063' = @('Failed', 'Open Cash Drawer set to Deny on every page that has it (DB D42, D45), but the user still opens the drawer from Counted Payment and the log rows are written (DB D41, 16:46 and 17:00). Draft e-20261223-041. Permission restored.')
  'TC-CD-064' = @('Passed', 'Reminder 30 minutes, End Time 17:57 (DB C3): the reminder came at 17:27 and its Close Day button opens the sign-in of Close Day.')
  'TC-CD-065' = @('Passed', 'Ok closes the reminder and the user stays on the same screen.')
  'TC-CD-066' = @('Passed', 'Reminder Off, End Time 17:27, 5 minutes (DB C3): no reminder at 17:23. Settings restored.')
  'TC-CD-073' = @('Passed', 'INV - TO_11000386 of 149.99 paid with cash 50.00, Mada 40.00, Visa 40.00 and Tabby 19.99. Counted Payment has one Credit Card line of 80.00 and Tabby 19.99. DB D37 has the same split.')
  'TC-CD-090' = @('Inconclusive', 'Needs Investigation. All days closed: Workorder is blocked (TC-CD-087), but Purchase Invoice, Opening Balance, Stock Adjustment and New Cash Deposit open normally. Nothing was saved. The story does not say which operations must be blocked, question e-20261222-083.')
  'TC-CD-093' = @('Inconclusive', 'Needs Investigation. The close did not change sales, invoices, Work Orders or the Executive Summary. Expected Cash Balance went from 33.00 to 1,940.00 after the close. Rule needed, question e-20261223-016.')
  'TC-CD-095' = @('Passed', 'Vehicle History of 1111BBB: WO - TO_11000559, completed at Close Day, is listed with 50.00. WO - TO_11000560, voided at Close Day, is not. DB D51: Submitted with INV - TO_11000389, and Cancelled without an invoice.')
  'TC-CD-097' = @('Inconclusive', 'Needs Investigation. INV - TO_11000380 was completed while closing 21/12 and belongs to that working day (DB D30), but the Daily Sales Report shows it on 23/12. Rule needed, question e-20261223-045. Payment Method is empty and Paid Amount is 0.00 in the report (draft e-20261221-012).')
  'TC-CD-098' = @('Passed', 'Working day 22/12 in the Portal: closed, close user M98, close date 23/12, system and counted 1,902.34, left 0, deposit 1,902.34. The same as the MAC1 Z-Report.')
  'TC-CD-099' = @('Blocked', 'Not executed: the test PC uses a network cable that can only be cut by hand. Needs someone at the PC to disconnect it.')
  'TC-CD-100' = @('Passed', 'Left the close at Cash Deposit: MAC1 asks before the chosen voucher actions are discarded. After signing in again the day is open and the two Work Orders are pending. DB D35, D40: no close row, the Work Orders are not shifted.')
  'TC-CD-101' = @('Passed', 'The reminder came over the Workorder screen at 17:25:02 (End Time 17:30, 5 minutes) and again at 17:29:03 for 17:34. Close Day opens the sign-in over the Workorder.')
  'TC-CD-102' = @('Failed', 'Works: Close Working Day, Void and Edit Net Amount follow the permission at once and come back after the restore. Fails: Open Cash Drawer = Deny does not stop the user (DB D41). Same defect as TC-CD-063, draft e-20261223-041.')
  'TC-CD-103' = @('Passed', 'Portal change of Keep = No and Hide Net Cash = Yes for Alshellah: MAC1 keeps the old behaviour until Sync, then Keep, System amount and Variance are hidden. Values set back and Sync done (DB C3).')
  'TC-CD-104' = @('Blocked', 'Not executed: needs a second POS terminal of the branch working at the same time. Only one is available.')
  'TC-CD-112' = @('Passed', '23/12 reopened and closed again with no new document: no pending voucher, cash 0.00, the close is accepted. The day keeps 1,940.00 and the rows per method are not doubled (DB D35, D36).')
  'TC-CD-119' = @('Passed', 'User Role reopened and closed the day that m98 opened. Z-Report: Opened By m.alshellah, Closed By Role User. DB D35: the rows of 16:36:05 and 16:36:46 have user Role.')
  'TC-CD-120' = @('Passed', 'The numpad is shown on Counted Payment and on Cash Deposit. The setting itself does not exist on 1.2.610 (question e-20261207-002).')
  'TC-CD-121' = @('Blocked', 'Not executed: the setting HideNumpadfromClosingDay does not exist in the Portal, in Operational Setting or in the database on 1.2.610 (question e-20261207-002).')
  'TC-CD-122' = @('Inconclusive', 'Needs Investigation. Open Day offers only the working day of today, there is no way on MAC1 to reopen an earlier closed day. The story does not say if it must be possible, question e-20261223-021.')
}
$state = Get-Content "$PSScriptRoot\US-432_Test_Cases_DevOps_IDs.json" -Raw | ConvertFrom-Json
$ids = [ordered]@{}; foreach ($k in $results.Keys) { $v = $state.$k; if ($v.id) { $v = $v.id }; if (-not $v) { throw "no ID for $k" }; $ids[$k] = [int]$v }
function Files($cid) { @(Get-ChildItem $shots -File | Where-Object { $_.Name -match "^$cid`_(ui|db)_run2312e_" -and $_.Extension -eq '.png' } | Sort-Object Name) }
foreach ($k in $results.Keys) { "{0} {1} {2}: {3}" -f $k, $ids[$k], $results[$k][0], ((Files $k).Name -join ', ') }
if (-not $Apply) { return }

$points = (Invoke-RestMethod -UseDefaultCredentials -Uri "$base/_apis/test/plans/$plan/suites/$suite/points?api-version=5.0").value
$want = @($ids.Values | ForEach-Object { [string]$_ })
$pointIds = @($points | Where-Object { $want -contains [string]$_.testCase.id } | ForEach-Object { $_.id })
if ($pointIds.Count -ne $ids.Count) { throw "expected $($ids.Count) points, found $($pointIds.Count)" }

$runBody = @{ name = "US-432 Closing Day run 6 - build $build - $day"; plan = @{ id = "$plan" }; pointIds = $pointIds; automated = $false; buildNumber = $build; state = 'InProgress' } | ConvertTo-Json -Depth 4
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
