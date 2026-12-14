# US-2469, 2026-12-14: replace the reference images of TC-PM-008, 014, 021 and 023 (their text changed with the scope change of
# 09/12, story rev 14 and 15) by the annotated images of their passing run in Test Run 88 (build 1.2.586, 10/12/2026).
# Approved by the user on 2026-12-14 (an exception to the "first images stay" rule). The old attachment list is saved to
# RefImages_backup_before_2026-12-14.json; each work item is patched with a rev test. Run without -Apply for a dry run.
param([switch]$Apply)
$ErrorActionPreference = 'Stop'
$base = "https://devops2.minerets.com/DefaultCollection/Shop"
$root = Split-Path (Split-Path $PSScriptRoot)
$dir = Join-Path $root 'QA-Database-Reference\Screenshots\US-2469-Manual-Payment-Methods\run4-2026-12-10\annotated'
$want = [ordered]@{
  'TC-PM-008' = @(2492, @('TC-PM-008_ui_02_qitaf_fields.jpg', 'TC-PM-008_ui_00_about_1.2.586.jpg'))
  'TC-PM-014' = @(2498, @('TC-PM-014_ui_10_qitaf_filled.jpg', 'TC-PM-014_ui_11_qitaf_confirmed.jpg', 'TC-PM-014_db_Q16.jpg', 'TC-PM-014_db_Q17.jpg'))
  'TC-PM-021' = @(2505, @('TC-PM-021_ui_02_qitaf_fields.jpg', 'TC-PM-021_db_Q17.jpg'))
  'TC-PM-023' = @(2507, @('TC-PM-023_ui_13_023_mispay_60_filled.jpg', 'TC-PM-023_ui_14_023_mispay_line_added.jpg', 'TC-PM-023_ui_15_023_mokafaa_selected.jpg', 'TC-PM-023_ui_16_023_paid_mispay_cash.jpg', 'TC-PM-023_db_Q16.jpg', 'TC-PM-023_db_Q18.jpg'))
}
$cm = "Reference image replaced after the scope change of 09/12/2026 (story 2469 rev 14 and 15): Test Run 88, build 1.2.586, 2026-12-10, passed. Replaced on 2026-12-14 with the user's approval"
$backup = [ordered]@{}
foreach ($k in $want.Keys) {
  $wid = $want[$k][0]; $files = $want[$k][1]
  foreach ($n in $files) { if (-not (Test-Path (Join-Path $dir $n))) { throw "missing $n" } }
  $w = Invoke-RestMethod -UseDefaultCredentials -Uri "$base/_apis/wit/workitems/$wid`?`$expand=relations&api-version=5.0"
  $idx = @(); $old = @()
  for ($i = 0; $i -lt $w.relations.Count; $i++) { if ($w.relations[$i].rel -eq 'AttachedFile') { $idx += $i; $old += [ordered]@{ name = $w.relations[$i].attributes.name; url = $w.relations[$i].url; comment = $w.relations[$i].attributes.comment } } }
  $backup[$k] = [ordered]@{ id = $wid; rev = $w.rev; attachments = $old }
  "{0} {1} rev {2}: remove {3} ({4}), add {5}" -f $k, $wid, $w.rev, $old.Count, (($old | % { $_.name }) -join ', '), $files.Count
  if (-not $Apply) { continue }
  $backup | ConvertTo-Json -Depth 5 | Out-File (Join-Path $PSScriptRoot 'RefImages_backup_before_2026-12-14.json') -Encoding utf8
  $ops =@(@{ op = 'test'; path = '/rev'; value = $w.rev })
  foreach ($i in ($idx | Sort-Object -Descending)) { $ops += @{ op = 'remove'; path = "/relations/$i" } }
  foreach ($n in $files) {
    $a = Invoke-RestMethod -UseDefaultCredentials -Method Post -Uri "$base/_apis/wit/attachments?fileName=$n&api-version=5.0" -ContentType 'application/octet-stream' -Body ([IO.File]::ReadAllBytes((Join-Path $dir $n)))
    $ops += @{ op = 'add'; path = '/relations/-'; value = @{ rel = 'AttachedFile'; url = $a.url; attributes = @{ comment = $cm } } } }
  $r = Invoke-RestMethod -UseDefaultCredentials -Method Patch -Uri "$base/_apis/wit/workitems/$wid`?api-version=5.0" -ContentType 'application/json-patch+json' -Body ([Text.Encoding]::UTF8.GetBytes((ConvertTo-Json -Depth 6 @($ops))))
  "  -> rev $($r.rev), attachments now " + (@($r.relations | ? { $_.rel -eq 'AttachedFile' }).Count)
}
