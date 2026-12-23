# US-432 run 5 (2026-12-23, build 1.2.610): creates a manual Test Run on plan 1882 / suite 2398 for the executed cases,
# sets outcomes and comments, attaches the annotated screenshots to each Test Result and, as fixed reference images,
# to each Test Case work item that has no attachment yet. Run without -Apply for a dry run.
param([switch]$Apply)
$ErrorActionPreference = 'Stop'
$base = "https://devops2.minerets.com/DefaultCollection/Shop"
$plan = 1882; $suite = 2398; $build = '1.2.610'; $day = '2026-12-23'
$shots = "c:\Users\m.alshellah\MAC1-POS-Automation\QA-Database-Reference\Screenshots\US-432-Closing-Day"
$ids = [ordered]@{
  'TC-CD-106' = 3304
  'TC-CD-107' = 3305
  'TC-CD-108' = 3306
  'TC-CD-109' = 3307
  'TC-CD-110' = 3308
  'TC-CD-111' = 3309
  'TC-CD-113' = 3311
  'TC-CD-114' = 3312
  'TC-CD-115' = 3313
  'TC-CD-116' = 3314
  'TC-CD-117' = 3315
  'TC-CD-118' = 3316
}

$results = [ordered]@{
  'TC-CD-106' = @('Passed', 'Reopen of 23/12: no start balance screen, the Dashboard keeps the opening 10:10 AM and 500.00, Expected Cash 100.00 = Left in Drawer. DB D35: one new log row with user and time, the day keeps opening 500.')
  'TC-CD-107' = @('Passed', '23/12 was closed 6 times and reopened 6 times. DB D35: one working day TO_11000059; one log row per open, close and reopen, in order, each with user and time.')
  'TC-CD-108' = @('Passed', 'Z-Report of close 6: sold 1,530.00, returned 50.00, cash system 1,930.00 and counted 1,927.00, Hala 50.00, deposit 1,907.00. DB D35: deposits 1580 + 305 + 10 + 0 + 12 + 0 = 1907. DB D36: one closing row per method.')
  'TC-CD-109' = @('Passed', 'First close: counted 1,680.00 = system, 100.00 left in the drawer. After the reopen and 260.00 cash sales, Expected Cash and the system amount of the second close are both 360.00 = 100.00 + 260.00. The opening saved on the second close row is 500 (question e-20261223-017).')
  'TC-CD-110' = @('Inconclusive', 'Needs Investigation. Close with 5.00 over and 60.00 left; after a refund of 50.00 the drawer has 10.00 but the system amount is 5.00, Over 5.00 is shown again. With an empty drawer Expected Cash is -5.00. The saved day totals stay right (DB D35). The story has no rule for this: business rule needed, draft e-20261223-018.')
  'TC-CD-111' = @('Inconclusive', 'Needs Investigation. Close with 3.00 short and 20.00 left; after the reopen, with no movement, Expected Cash is 23.00 and counting the real 20.00 shows Short 3.00 again (DB D35). The story has no rule for this: business rule needed, draft e-20261223-018.')
  'TC-CD-113' = @('Passed', 'One Hala sale of 50.00 in close 5, no new one in close 6. The Z-Report of close 6 and DB D36 have Hala 50.00 once. Counted Payment shows the 50.00 again in close 6 while Cash shows only the new session (question e-20261223-019).')
  'TC-CD-114' = @('Passed', 'WO - TO_11000549 was kept in the first close. After the reopen it opens by its plate with its item, was paid 210.00 cash, and INV - TO_11000382 belongs to TO_11000059 (DB D34, D37). The amount is in the system cash of the second close.')
  'TC-CD-115' = @('Passed', 'RTN - TO_11000041, 40.00 cash, is saved on the reopened day TO_11000059 (DB D38) and Expected Cash goes from 23.00 to -17.00. No warning that the refund is more than the drawer cash (question e-20261223-020).')
  'TC-CD-116' = @('Passed', 'System cash -5.00 was copied to Counted. Close Day is refused with ''Cash to deposit cannot be negative.'' DB D35: no close with a negative counted amount; the day was closed later with 0.')
  'TC-CD-117' = @('Passed', 'All days closed: Close Day shows ''No opened days'', no sign-in and no list. DB D35: no new row.')
  'TC-CD-118' = @('Inconclusive', 'Needs Investigation. The last open day was closed with 100.00 left in the drawer; after a refresh the Dashboard still shows Expected Cash 1,680.00, and 100.00 only after the reopen. DB D35: deposit 1580, left 100. Rule needed, question e-20261223-016.')
}

function Files($cid) { @(Get-ChildItem $shots -File | Where-Object { $_.Name -match "^$cid`_(ui|db)_run2312d_" -and $_.Extension -eq '.png' } | Sort-Object Name) }
foreach ($k in $results.Keys) { "{0} {1} {2}: {3}" -f $k, $ids[$k], $results[$k][0], ((Files $k).Name -join ', ') }
if (-not $Apply) { return }

$points = (Invoke-RestMethod -UseDefaultCredentials -Uri "$base/_apis/test/plans/$plan/suites/$suite/points?api-version=5.0").value
$want = @($ids.Values | ForEach-Object { [string]$_ })
$pointIds = @($points | Where-Object { $want -contains [string]$_.testCase.id } | ForEach-Object { $_.id })
if ($pointIds.Count -ne $ids.Count) { throw "expected $($ids.Count) points, found $($pointIds.Count)" }

$runBody = @{ name = "US-432 Closing Day run 5 - build $build - $day"; plan = @{ id = "$plan" }; pointIds = $pointIds; automated = $false; buildNumber = $build; state = 'InProgress' } | ConvertTo-Json -Depth 4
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
