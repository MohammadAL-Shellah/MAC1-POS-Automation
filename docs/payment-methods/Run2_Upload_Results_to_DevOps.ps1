# US-2469 run 2 (2026-12-08 16:15 to 17:35, MAC1 1.2.577 build 917): Test Run on plan 1882 / suite 2482 for the 14 cases
# not run in run 85. Outcomes and comments from Run2_results.json; each raw screenshot gets a caption band (case, outcome,
# what it shows, date, build, environment; screenshot untouched) and is attached to its Test Result and, as fixed reference
# images, to Passed or Failed Test Case work items that have no attachment yet. Run without -Apply for a dry run.
param([switch]$Apply)
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing
$base = "https://devops2.minerets.com/DefaultCollection/Shop"
$plan = 1882; $suite = 2482; $build = '1.2.577'; $day = '2026-12-08'
$root = Split-Path (Split-Path $PSScriptRoot)
$raw = Join-Path $root 'QA-Database-Reference\Screenshots\US-2469-Manual-Payment-Methods\run2'
$out = Join-Path $raw 'annotated'; New-Item -ItemType Directory -Force $out | Out-Null
$ids = Get-Content (Join-Path $PSScriptRoot 'US-2469_Test_Cases_DevOps_IDs.json') -Raw -Encoding UTF8 | ConvertFrom-Json
$res = Get-Content (Join-Path $PSScriptRoot 'Run2_results.json') -Raw -Encoding UTF8 | ConvertFrom-Json
$map = @{ 'Passed' = 'Passed'; 'Failed' = 'Failed'; 'Not run' = 'NotExecuted' }
$jpg = [System.Drawing.Imaging.ImageCodecInfo]::GetImageEncoders() | ? MimeType -eq 'image/jpeg'
$ep = New-Object System.Drawing.Imaging.EncoderParameters(1); $ep.Param[0] = New-Object System.Drawing.Imaging.EncoderParameter([System.Drawing.Imaging.Encoder]::Quality, [long]85)

function CaseImage($case, $wid, $outcome, $key) {
  $src = Join-Path $raw "$key.png"
  $kind = if ($key -match '^DB_') { 'db' } else { 'ui' }
  $rest = ($key -replace '^TC-PM-\d{3}(-\w+)?_(ui_)?', '' -replace '^DB_', '')
  $name = "${case}_${kind}_$rest.jpg"; $dst = Join-Path $out $name
  $img = [System.Drawing.Image]::FromFile($src); $band = 64
  $bmp = New-Object System.Drawing.Bitmap($img.Width, ($img.Height + $band)); $g = [System.Drawing.Graphics]::FromImage($bmp)
  $g.Clear([System.Drawing.Color]::FromArgb(32, 41, 56)); $g.DrawImage($img, 0, $band, $img.Width, $img.Height)
  $f1 = New-Object System.Drawing.Font('Segoe UI', 13, [System.Drawing.FontStyle]::Bold); $f2 = New-Object System.Drawing.Font('Segoe UI', 10)
  $env2 = if ($kind -eq 'db') { 'SSMS, qadb.minerets.com,55009, MacOne_255b989c... (QA - Company), query from US-2469-Manual-Payment-Methods.sql' } else { 'MAC1 POS, QA - Company, branch Alshellah, terminal TO_11, vehicle 1111AAA' }
  $g.DrawString("$case (Test Case $wid)  |  $outcome  |  $($rest -replace '_', ' ')", $f1, [System.Drawing.Brushes]::White, 10, 6)
  $g.DrawString("US-2469 run 2  |  $day  |  MAC1 $build  |  $env2  |  original: $key.png", $f2, [System.Drawing.Brushes]::Gainsboro, 10, 40)
  $bmp.Save($dst, $jpg, $ep); $g.Dispose(); $bmp.Dispose(); $img.Dispose(); Get-Item $dst }

$plan_ = foreach ($p in $res.PSObject.Properties) { [pscustomobject]@{ Case = $p.Name; Wid = [string]$ids.($p.Name); Outcome = $p.Value.outcome; Note = $p.Value.note; Keys = @($p.Value.files) } }
foreach ($x in $plan_) { "{0} {1} {2,-8} files={3}" -f $x.Case, $x.Wid, $x.Outcome, $x.Keys.Count }
if (-not $Apply) { return }

$points = (Invoke-RestMethod -UseDefaultCredentials -Uri "$base/_apis/test/plans/$plan/suites/$suite/points?api-version=5.0").value
$want = @($plan_ | % { $_.Wid })
$pointIds = @($points | ? { $want -contains [string]$_.testCase.id } | % { $_.id })
$runBody = @{ name = "US-2469 Payment methods run 2 - build $build - $day"; plan = @{ id = "$plan" }; pointIds = $pointIds; automated = $false; buildNumber = $build; state = 'InProgress'
  comment = "MAC1 $build (917), Portal / API / DB 2026.12.08.3, QA - Company, branch Alshellah, terminal TO_11. The 14 cases not run in run 85; the offline case is left for the tester. See QA Task 2479." } | ConvertTo-Json -Depth 4
$run = Invoke-RestMethod -UseDefaultCredentials -Method Post -Uri "$base/_apis/test/runs?api-version=5.0" -ContentType 'application/json' -Body ([Text.Encoding]::UTF8.GetBytes($runBody))
"run $($run.id), points $($pointIds.Count)"
$results = (Invoke-RestMethod -UseDefaultCredentials -Uri "$base/_apis/test/runs/$($run.id)/results?`$top=200&api-version=5.0").value
$byWid = @{}; foreach ($x in $plan_) { $byWid[$x.Wid] = $x }
$patch = @(); foreach ($r in $results) { $x = $byWid[[string]$r.testCase.id]
  $c = "Build $build, QA - Company, $day. " + $(if ($x.Outcome -eq 'Not run') { 'Not run: ' } else { '' }) + $x.Note
  if ($c.Length -gt 1000) { $c = $c.Substring(0, 1000) }
  $patch += @{ id = $r.id; outcome = $map[$x.Outcome]; state = 'Completed'; comment = $c } }
Invoke-RestMethod -UseDefaultCredentials -Method Patch -Uri "$base/_apis/test/runs/$($run.id)/results?api-version=5.0" -ContentType 'application/json' -Body ([Text.Encoding]::UTF8.GetBytes((ConvertTo-Json -Depth 4 @($patch)))) | Out-Null
foreach ($r in $results) { $x = $byWid[[string]$r.testCase.id]
  $files = @($x.Keys | % { CaseImage $x.Case $x.Wid $x.Outcome $_ })
  foreach ($f in $files) {
    $body = @{ stream = [Convert]::ToBase64String([IO.File]::ReadAllBytes($f.FullName)); fileName = $f.Name; comment = "$($x.Case) evidence, run 2, build $build, $day"; attachmentType = 'GeneralAttachment' } | ConvertTo-Json
    Invoke-RestMethod -UseDefaultCredentials -Method Post -Uri "$base/_apis/test/runs/$($run.id)/results/$($r.id)/attachments?api-version=5.0-preview.1" -ContentType 'application/json' -Body $body | Out-Null }
  $has = 'skipped'
  if ($x.Outcome -ne 'Not run' -and $files.Count) {
    $w = Invoke-RestMethod -UseDefaultCredentials -Uri "$base/_apis/wit/workitems/$($x.Wid)?`$expand=relations&api-version=5.0"
    $has = @($w.relations | ? { $_.rel -eq 'AttachedFile' }).Count
    if ($has -eq 0) { $ops = @()
      foreach ($f in $files) { $a = Invoke-RestMethod -UseDefaultCredentials -Method Post -Uri "$base/_apis/wit/attachments?fileName=$($f.Name)&api-version=5.0" -ContentType 'application/octet-stream' -Body ([IO.File]::ReadAllBytes($f.FullName))
        $ops += @{ op = 'add'; path = '/relations/-'; value = @{ rel = 'AttachedFile'; url = $a.url; attributes = @{ comment = "Reference image, first run with evidence: run $($run.id), build $build, $day" } } } }
      Invoke-RestMethod -UseDefaultCredentials -Method Patch -Uri "$base/_apis/wit/workitems/$($x.Wid)?api-version=5.0" -ContentType 'application/json-patch+json' -Body ([Text.Encoding]::UTF8.GetBytes((ConvertTo-Json -Depth 6 @($ops)))) | Out-Null } }
  "{0} {1} {2}: {3} files on result, test case attachments before: {4}" -f $x.Case, $x.Wid, $x.Outcome, $files.Count, $has }
Invoke-RestMethod -UseDefaultCredentials -Method Patch -Uri "$base/_apis/test/runs/$($run.id)?api-version=5.0" -ContentType 'application/json' -Body (@{ state = 'Completed' } | ConvertTo-Json) | Out-Null
"run $($run.id) completed"
