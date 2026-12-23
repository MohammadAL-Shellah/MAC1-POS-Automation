# US-432 run 1 (2026-12-23, build 1.2.610): creates a manual Test Run on plan 1882 / suite 2398 for the executed cases,
# sets outcomes and comments, attaches the annotated screenshots to each Test Result and, as fixed reference images,
# to each Test Case work item that has no attachment yet. Run without -Apply for a dry run.
param([switch]$Apply)
$ErrorActionPreference = 'Stop'
$base = "https://devops2.minerets.com/DefaultCollection/Shop"
$plan = 1882; $suite = 2398; $build = '1.2.610'; $day = '2026-12-23'
$shots = "c:\Users\m.alshellah\MAC1-POS-Automation\QA-Database-Reference\Screenshots\US-432-Closing-Day"
$ids = [ordered]@{ 'TC-CD-001' = 2399; 'TC-CD-002' = 2400; 'TC-CD-003' = 2401 }

$results = [ordered]@{
  'TC-CD-001' = @('Passed', "User m98. Menu > Close Day opens the side panel 'Sign in to close the day' with the text, Username, Password, Cancel and Sign In; no permission message. DB D5 and D6: M98 holds CloseWorkingDay.")
  'TC-CD-002' = @('Inconclusive', "Needs Investigation. The denied user is blocked, but not in the way the story describes. Setup: role Branch Manager (user Role) temporarily set to Deny on Screen access and Close Working Day (DB D11, type 3), restored after the test. 1) Logged in as Role: Close Day is hidden from the menu and from the menu search, so no message appears. 2) Role entered in the Close Day sign-in panel: refused with 'Sorry, you do not have permission to close the working day.' and the list does not open. Story 1.1.2 expects the message 'Sorry, you have not a permission to open this screen.'. Waiting for the business answer.")
  'TC-CD-003' = @('Passed', "User m98 with user name and password, online. Close a Working Day opens on Opened Working Days with 28 days open. DB D3: 28 open days before and after, first days in the same order as the list. No day was selected or closed.")
}

function Files($cid) { @(Get-ChildItem $shots -File | Where-Object { $_.Name -match "^$cid`_(ui_run2312|db_D)" -and $_.Extension -eq '.png' } | Sort-Object Name) }
foreach ($k in $results.Keys) { "{0} {1} {2}: {3}" -f $k, $ids[$k], $results[$k][0], ((Files $k).Name -join ', ') }
if (-not $Apply) { return }

$points = (Invoke-RestMethod -UseDefaultCredentials -Uri "$base/_apis/test/plans/$plan/suites/$suite/points?api-version=5.0").value
$want = @($ids.Values | ForEach-Object { [string]$_ })
$pointIds = @($points | Where-Object { $want -contains [string]$_.testCase.id } | ForEach-Object { $_.id })
if ($pointIds.Count -ne $ids.Count) { throw "expected $($ids.Count) points, found $($pointIds.Count)" }

$runBody = @{ name = "US-432 Closing Day run 1 - build $build - $day"; plan = @{ id = "$plan" }; pointIds = $pointIds; automated = $false; buildNumber = $build; state = 'InProgress' } | ConvertTo-Json -Depth 4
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
