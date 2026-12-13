# Run 88 (2026-12-10): attaches to QA Task 2479 the annotated run 4 images of the cases whose Test Case already had
# reference images (008, 014, 021, 023: the rule keeps those unchanged), plus Q19 (stock chain) under TC-PM-035.
# Writes Task2479_run88_attachments.json for Task2479_Build_v4.py. Run without -Apply for a dry run.
param([switch]$Apply)
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing
$base = "https://devops2.minerets.com/DefaultCollection/Shop"; $task = 2479
$root = Split-Path (Split-Path $PSScriptRoot)
$raw = Join-Path $root 'QA-Database-Reference\Screenshots\US-2469-Manual-Payment-Methods\run4-2026-12-10'
$out = Join-Path $raw 'annotated'
# Q19 is not on any Test Result; its annotated image is made here with the same caption style
$q19 = Join-Path $out 'TC-PM-035_db_Q19.jpg'
if (-not (Test-Path $q19)) {
  $jpg = [System.Drawing.Imaging.ImageCodecInfo]::GetImageEncoders() | ? MimeType -eq 'image/jpeg'
  $ep = New-Object System.Drawing.Imaging.EncoderParameters(1); $ep.Param[0] = New-Object System.Drawing.Imaging.EncoderParameter([System.Drawing.Imaging.Encoder]::Quality, [long]85)
  $img = [System.Drawing.Image]::FromFile((Join-Path $raw 'R4_db_Q19.png')); $band = 64
  $bmp = New-Object System.Drawing.Bitmap($img.Width, ($img.Height + $band)); $g = [System.Drawing.Graphics]::FromImage($bmp)
  $g.Clear([System.Drawing.Color]::FromArgb(32, 41, 56)); $g.DrawImage($img, 0, $band, $img.Width, $img.Height)
  $pen = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(230, 30, 30), 4); $g.DrawRectangle($pen, 360, 632 + $band, 1048, 151); $pen.Dispose()
  $f1 = New-Object System.Drawing.Font('Segoe UI', 13, [System.Drawing.FontStyle]::Bold); $f2 = New-Object System.Drawing.Font('Segoe UI', 10)
  $g.DrawString("TC-PM-035 (Test Case 2527)  |  Passed  |  Q19 stock chain: WO 344 to 351 Car Wash (service), no Stock Out lines, no store transactions; 350, 351 New (Pending)", $f1, [System.Drawing.Brushes]::White, 10, 6)
  $g.DrawString("US-2469 run 4  |  2026-12-10  |  MAC1 1.2.586  |  SSMS, qadb.minerets.com,55009, MacOne_255b989c... (QA - Company), query from US-2469-Manual-Payment-Methods.sql  |  red box: value checked  |  original: R4_db_Q19.png", $f2, [System.Drawing.Brushes]::Gainsboro, 10, 40)
  $bmp.Save($q19, $jpg, $ep); $g.Dispose(); $bmp.Dispose(); $img.Dispose() }
$want = [ordered]@{
  'TC-PM-008' = @('TC-PM-008_ui_02_qitaf_fields.jpg', 'TC-PM-008_ui_00_about_1.2.586.jpg')
  'TC-PM-014' = @('TC-PM-014_ui_10_qitaf_filled.jpg', 'TC-PM-014_ui_11_qitaf_confirmed.jpg', 'TC-PM-014_db_Q16.jpg', 'TC-PM-014_db_Q17.jpg')
  'TC-PM-021' = @('TC-PM-021_db_Q17.jpg')
  'TC-PM-023' = @('TC-PM-023_ui_13_023_mispay_60_filled.jpg', 'TC-PM-023_ui_14_023_mispay_line_added.jpg', 'TC-PM-023_ui_15_023_mokafaa_selected.jpg', 'TC-PM-023_ui_16_023_paid_mispay_cash.jpg', 'TC-PM-023_db_Q16.jpg', 'TC-PM-023_db_Q18.jpg')
  'TC-PM-035' = @('TC-PM-035_db_Q19.jpg')
}
foreach ($k in $want.Keys) { foreach ($n in $want[$k]) { if (-not (Test-Path (Join-Path $out $n))) { throw "missing $n" } } }
"files ok: " + (($want.Values | % { $_ }) | Measure-Object).Count
if (-not $Apply) { return }
$w = Invoke-RestMethod -UseDefaultCredentials -Uri "$base/_apis/wit/workitems/$task`?`$expand=relations&api-version=5.0"
$have = @($w.relations | ? { $_.rel -eq 'AttachedFile' } | % { $_.attributes.name })
$ops = @(@{ op = 'test'; path = '/rev'; value = $w.rev }); $map = [ordered]@{}
foreach ($k in $want.Keys) { $map[$k] = @()
  foreach ($n in $want[$k]) {
    if ($have -contains $n) { throw "already attached: $n" }
    $a = Invoke-RestMethod -UseDefaultCredentials -Method Post -Uri "$base/_apis/wit/attachments?fileName=$n&api-version=5.0" -ContentType 'application/octet-stream' -Body ([IO.File]::ReadAllBytes((Join-Path $out $n)))
    $ops += @{ op = 'add'; path = '/relations/-'; value = @{ rel = 'AttachedFile'; url = $a.url; attributes = @{ comment = "$k evidence, Test Run 88 (run 4), build 1.2.586, 2026-12-10" } } }
    $map[$k] += @{ name = $n; url = $a.url } } }
$r = Invoke-RestMethod -UseDefaultCredentials -Method Patch -Uri "$base/_apis/wit/workitems/$task`?api-version=5.0" -ContentType 'application/json-patch+json' -Body ([Text.Encoding]::UTF8.GetBytes((ConvertTo-Json -Depth 6 @($ops))))
$map | ConvertTo-Json -Depth 4 | Out-File (Join-Path $PSScriptRoot 'Task2479_run88_attachments.json') -Encoding utf8
"task $task rev $($r.rev), attached " + ($ops.Count - 1)
