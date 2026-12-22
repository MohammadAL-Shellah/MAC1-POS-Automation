# Regression Run 90 (Smoke+Core+Full, build 1.2.606, Portal 2026.12.21.2, 2026-12-21): sets outcomes and comments on DevOps Test Run 90,
# adds a caption band to each screenshot (original kept), attaches them to the Test Results and, as fixed reference
# images, to Test Cases that have no attachment yet. Run without -Apply for a dry run.
param([switch]$Apply)
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing
$base = "https://devops2.minerets.com/DefaultCollection/Shop"; $runId = 90; $build = '1.2.606'
$root = Split-Path (Split-Path (Split-Path (Split-Path $MyInvocation.MyCommand.Path)))
$shots = Join-Path $root 'QA-Database-Reference\Screenshots\Regression-Run90-1.2.606'
$ann = Join-Path $shots 'annotated'; New-Item -ItemType Directory -Force $ann | Out-Null
$rows = Import-Csv (Join-Path $PSScriptRoot 'Run90_results.tsv') -Delimiter "`t"
$map = @{ 'Passed'='Passed'; 'Failed'='Failed'; 'Blocked'='Blocked'; 'Inconclusive'='Inconclusive'; 'Pending'='Inconclusive'; 'Not run'='NotExecuted' }

function Annotate($file, $case) {
  $out = Join-Path $ann ($file.BaseName + '_annotated.png'); if (Test-Path $out) { return Get-Item $out }
  $img = [System.Drawing.Image]::FromFile($file.FullName); $band = 64
  $bmp = New-Object System.Drawing.Bitmap($img.Width, ($img.Height + $band)); $g = [System.Drawing.Graphics]::FromImage($bmp)
  $g.Clear([System.Drawing.Color]::FromArgb(32, 41, 56)); $g.DrawImage($img, 0, $band, $img.Width, $img.Height)
  $f1 = New-Object System.Drawing.Font('Segoe UI', 13, [System.Drawing.FontStyle]::Bold); $f2 = New-Object System.Drawing.Font('Segoe UI', 10)
  $what = ($file.BaseName -replace "^$([regex]::Escape($case))_", '') -replace '_', ' '
  $g.DrawString("$case  |  $what", $f1, [System.Drawing.Brushes]::White, 10, 6)
  $g.DrawString("Regression Run 90  |  2026-12-21  |  MAC1 build $build, Portal 2026.12.21.2  |  QA - Company, branch Alshellah  |  original: $($file.Name)", $f2, [System.Drawing.Brushes]::Gainsboro, 10, 36)
  $bmp.Save($out); $g.Dispose(); $bmp.Dispose(); $img.Dispose(); Get-Item $out }

$files = @{}
foreach ($r in $rows) { $files[$r.Case] = @(Get-ChildItem $shots -File -Filter "$($r.Case)_*.png" | Sort-Object Name) }
foreach ($r in $rows) { "{0,-12} {1,-6} {2,-12} files={3}" -f $r.Case, $r.TCID, $r.Outcome, $files[$r.Case].Count }
if (-not $Apply) { return }

$res = (Invoke-RestMethod -UseDefaultCredentials -Uri "$base/_apis/test/runs/$runId/results?`$top=200&api-version=5.0").value
$byTc = @{}; foreach ($r in $rows) { $byTc[[string]$r.TCID] = $r }
$patch = @()
foreach ($x in $res) { $r = $byTc[[string]$x.testCase.id]; if (-not $r) { continue }
  $c = "Build $build, Portal 2026.12.21.2, QA - Company, 2026-12-21. " + $(if ($r.Outcome -eq 'Pending') { 'Paper check pending by the user. ' } else { '' }) + $r.Comment
  if ($c.Length -gt 1000) { $c = $c.Substring(0, 1000) }
  $patch += @{ id = $x.id; outcome = $map[$r.Outcome]; state = 'Completed'; comment = $c } }
Invoke-RestMethod -UseDefaultCredentials -Method Patch -Uri "$base/_apis/test/runs/$runId/results?api-version=5.0" -ContentType 'application/json' -Body ([Text.Encoding]::UTF8.GetBytes((ConvertTo-Json -Depth 4 @($patch)))) | Out-Null
"results updated: $($patch.Count)"

foreach ($x in $res) { $r = $byTc[[string]$x.testCase.id]; if (-not $r) { continue }
  $list = @($files[$r.Case] | ForEach-Object { Annotate $_ $r.Case }); if (-not $list.Count) { continue }
  foreach ($f in $list) {
    $body = @{ stream = [Convert]::ToBase64String([IO.File]::ReadAllBytes($f.FullName)); fileName = $f.Name; comment = "$($r.Case) evidence, Regression Run 90, build $build, 2026-12-21"; attachmentType = 'GeneralAttachment' } | ConvertTo-Json
    Invoke-RestMethod -UseDefaultCredentials -Method Post -Uri "$base/_apis/test/runs/$runId/results/$($x.id)/attachments?api-version=5.0-preview.1" -ContentType 'application/json' -Body $body | Out-Null }
  $wi = [string]$x.testCase.id
  $w = Invoke-RestMethod -UseDefaultCredentials -Uri "$base/_apis/wit/workitems/$wi`?`$expand=relations&api-version=5.0"
  $has = @($w.relations | Where-Object { $_.rel -eq 'AttachedFile' }).Count
  if ($has -eq 0 -and $r.Outcome -eq 'Passed') {
    $ops = @(); foreach ($f in $list) {
      $a = Invoke-RestMethod -UseDefaultCredentials -Method Post -Uri "$base/_apis/wit/attachments?fileName=$($f.Name)&api-version=5.0" -ContentType 'application/octet-stream' -Body ([IO.File]::ReadAllBytes($f.FullName))
      $ops += @{ op = 'add'; path = '/relations/-'; value = @{ rel = 'AttachedFile'; url = $a.url; attributes = @{ comment = "Reference image, first run with evidence: Regression Run 90, build $build, 2026-12-21" } } } }
    Invoke-RestMethod -UseDefaultCredentials -Method Patch -Uri "$base/_apis/wit/workitems/$wi`?api-version=5.0" -ContentType 'application/json-patch+json' -Body ([Text.Encoding]::UTF8.GetBytes((ConvertTo-Json -Depth 6 @($ops)))) | Out-Null }
  "{0} {1}: {2} files on result, test case had {3}" -f $r.Case, $wi, $list.Count, $has }
