# US-2469 run 4 (2026-12-10, MAC1 1.2.586, Portal 2026.12.10.6): cases not run after the Credit Card change. Test Run on plan 1882 / suite 2482.
# Outcomes and comments from Run3_results.json. Each raw screenshot gets a caption band (case, outcome, what it shows, date,
# build, environment) and a red box around the checked value; the screenshot itself is untouched and the raw file is kept.
# Attached to its Test Result and, as fixed reference images, to Test Cases without attachments. TC-PM-020 (Bug 2484 fixed,
# retest passed) gets its reference images replaced. Run without -Apply for a dry run.
param([switch]$Apply, [switch]$Images)
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing
$base = "https://devops2.minerets.com/DefaultCollection/Shop"
$plan = 1882; $suite = 2482; $build = '1.2.586'; $day = '2026-12-10'
$root = Split-Path (Split-Path $PSScriptRoot)
$raw = Join-Path $root 'QA-Database-Reference\Screenshots\US-2469-Manual-Payment-Methods\run4-2026-12-10'
$out = Join-Path $raw 'annotated'; New-Item -ItemType Directory -Force $out | Out-Null
$ids = Get-Content (Join-Path $PSScriptRoot 'US-2469_Test_Cases_DevOps_IDs.json') -Raw -Encoding UTF8 | ConvertFrom-Json
$res = Get-Content (Join-Path $PSScriptRoot 'Run4_results.json') -Raw -Encoding UTF8 | ConvertFrom-Json
$map = @{ 'Passed' = 'Passed'; 'Failed' = 'Failed'; 'Not run' = 'NotExecuted' }
$jpg = [System.Drawing.Imaging.ImageCodecInfo]::GetImageEncoders() | ? MimeType -eq 'image/jpeg'
$ep = New-Object System.Drawing.Imaging.EncoderParameters(1); $ep.Param[0] = New-Object System.Drawing.Imaging.EncoderParameter([System.Drawing.Imaging.Encoder]::Quality, [long]85)
# what each image shows and the box (x1,y1,x2,y2 on the raw screenshot) around the checked value
$info = @{
  'R4_ui_00_about_1.2.586'               = @('About: application version 1.2.586 (build 926), Portal / API / DB 2026.12.10.6', $null)
  'R4_ui_01_exec_summary_before'         = @('Executive Summary BEFORE run 4: Daily Sales 4,369.99, Net 3,839.14, Output VAT 530.85', @(1342, 490, 1898, 820))
  'R4_ui_29_exec_summary_after'          = @('Executive Summary AFTER 6 invoices: Daily Sales 4,969.99 (+600.00), Net 4,360.90 (+521.76), Output VAT 609.09 (+78.24)', @(1342, 490, 1898, 820))
  'R4_ui_02_qitaf_fields'                = @('stc Qitaf fields: Holder Name, Holder Mobile Number *, Qitaf Member Number, Transaction Reference No., Approval Code, Cashier Notes; no Redeemed Points', @(594, 380, 1910, 610))
  'R4_ui_03_cc_no_type_filled'           = @('Credit Card: both numbers filled, Type left empty', @(594, 380, 1900, 510))
  'R4_ui_04_cc_no_type_message'          = @('Confirm Payment without a Type: Card type is required', @(740, 452, 1180, 612))
  'R4_ui_06_cc_numbers_required'         = @('Type Visa, numbers empty: Credit number is required, Transaction number is required', @(594, 380, 1240, 540))
  'R4_ui_07_tamara_mobile_abcd_typed'    = @('Tamara, Holder Mobile Number abcd: letters not taken, Invalid phone number format', @(1262, 385, 1910, 470))
  'R4_ui_08_tamara_mobile_abcd_confirm'  = @('Confirm Payment: Holder mobile number is required, no payment line', @(1262, 385, 1910, 470))
  'R4_ui_09_tamara_mobile_5_confirm'     = @('Holder Mobile Number 5: Invalid phone number format, no payment line', @(1262, 385, 1910, 470))
  'R4_ui_10_qitaf_filled'                = @('stc Qitaf filled: holder, mobile +962 771367208, QM5281014, TR-R4-014, AP-R4-014, notes; amount 100', @(594, 385, 1910, 600))
  'R4_ui_11_qitaf_confirmed'             = @('After Confirm Payment: Total Paid 100.00, Remaining 0.00, one line 100.00, invoice saved (Share Options)', @(380, 360, 572, 515))
  'R4_ui_13_023_mispay_60_filled'        = @('MISPay with holder and mobile, amount changed to 60.00', @(600, 890, 1368, 948))
  'R4_ui_14_023_mispay_line_added'       = @('MISPay line 60.00 added, Total Paid 60.00, Remaining 40.00', @(8, 395, 572, 520))
  'R4_ui_15_023_mokafaa_selected'        = @('Second digital method Al Rajhi Mokafaa: Only one payment method besides Cash and Credit Card is allowed per invoice', @(740, 440, 1180, 625))
  'R4_ui_16_023_paid_mispay_cash'        = @('Remaining 40.00 paid with Cash: Total Paid 100.00, Remaining 0.00, invoice saved', @(380, 360, 572, 560))
  'R4_ui_17_037_mokafaa_60_filled'       = @('Al Rajhi Mokafaa with mobile, amount changed to 60.00', @(600, 890, 1368, 948))
  'R4_ui_18_037_mokafaa_again_selected'  = @('Mokafaa line 60.00, Remaining 40.00; Al Rajhi Mokafaa selected again, no message', @(8, 395, 572, 520))
  'R4_ui_19_037_mokafaa_again_confirm'   = @('After Confirm Payment: one line 100.00 (40.00 merged into the Mokafaa line), Remaining 0.00', @(380, 360, 572, 515))
  'R4_ui_20_sync_completed'              = @('MAC1 System and Devices > Sync after the new type was submitted: Sync Completed', @(740, 430, 1180, 635))
  'R4_ui_21_036_type_list_with_new'      = @('Type list after sync: Visa, MasterCard, Mada, QA_CARD_20261210', @(2, 88, 428, 320))
  'R4_ui_22_036_new_type_filled'         = @('Credit Card with Type QA_CARD_20261210, card 4000111122223636, TRX-R4-036', @(594, 380, 1900, 510))
  'R4_ui_25_036_type_list_after_cancel'  = @('Type list after the type was cancelled and synced: Visa, MasterCard, Mada only', @(2, 88, 428, 270))
  'R4_ui_26_035_mastercard_filled'       = @('Credit Card, Type MasterCard, card 5105105105105100, TRX-R4-035-MC', @(594, 380, 1900, 510))
  'R4_ui_27_035_mada_filled'             = @('Credit Card, Type Mada, card 4847351234569090, TRX-R4-035-MADA', @(594, 380, 1900, 510))
  'R4_ui_28_035_mada_line'               = @('Payment line: Credit Card - Mada, **** **** **** 9090, Txn TRX-R4-035-MADA, 100.00', @(8, 475, 572, 520))
  'R4_portal_02_new_type_filled'         = @('Portal Finance > Credit Card Type, New: name QA_CARD_20261210', @(446, 206, 1568, 236))
  'R4_portal_03_new_type_submitted'      = @('Portal: QA_CARD_20261210 after Submit, Document Status Submitted', @(446, 290, 1568, 320))
  'R4_portal_04_new_type_cancelled'      = @('Portal: QA_CARD_20261210 after Cancel, Document Status Cancelled', @(446, 290, 1568, 320))
  'R4_portal_05_list_after'              = @('Portal Credit Card Type List: Visa, MasterCard, Mada Submitted; Test and QA_CARD_20261210 Cancelled', @(287, 141, 1564, 300))
  'R4_db_Q12'                            = @('Q12: FinCreditCardType, QA_CARD_20261210 Cancelled at 17:28:29', @(360, 632, 1012, 730))
  'R4_db_Q14'                            = @('Q14: Credit Card lines per type, QA_CARD_20261210 keeps its 1 line', @(360, 632, 932, 730))
  'R4_db_Q16'                            = @('Q16: run 4 invoices INV - TO_11000230 to 235, Paid = Total, method and card type per line', @(360, 632, 1745, 765))
  'R4_db_Q17'                            = @('Q17: saved fields per payment line of run 4', @(360, 632, 1100, 977))
  'R4_db_Q18'                            = @('Q18: run 4 invoices (rows 11 to 16): DigitalMethods 0 or 1, MaxLinesOfOneMethod 1', @(360, 818, 1200, 925))
}

function CaseImage($case, $wid, $outcome, $key) {
  $src = Join-Path $raw "$key.png"
  $kind = if ($key -match '_db_') { 'db' } elseif ($key -match '_portal_') { 'portal' } else { 'ui' }
  $rest = $key -replace '^R4_(ui|db|portal)_', ''
  $name = "${case}_${kind}_$rest.jpg"; $dst = Join-Path $out $name
  $what = $info[$key][0]; $box = $info[$key][1]
  $img = [System.Drawing.Image]::FromFile($src); $band = 64
  $bmp = New-Object System.Drawing.Bitmap($img.Width, ($img.Height + $band)); $g = [System.Drawing.Graphics]::FromImage($bmp)
  $g.Clear([System.Drawing.Color]::FromArgb(32, 41, 56)); $g.DrawImage($img, 0, $band, $img.Width, $img.Height)
  if ($box) { $pen = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(230, 30, 30), 4); $g.DrawRectangle($pen, $box[0], $box[1] + $band, $box[2] - $box[0], $box[3] - $box[1]); $pen.Dispose() }
  $f1 = New-Object System.Drawing.Font('Segoe UI', 13, [System.Drawing.FontStyle]::Bold); $f2 = New-Object System.Drawing.Font('Segoe UI', 10)
  $env2 = switch ($kind) { 'db' { 'SSMS, qadb.minerets.com,55009, MacOne_255b989c... (QA - Company), query from US-2469-Manual-Payment-Methods.sql' } 'portal' { 'myShop Portal QA 2026.12.10.6, company QA - Company' } default { 'MAC1 POS, QA - Company, branch Alshellah, terminal TO_11, vehicle 5281DRB' } }
  $g.DrawString("$case (Test Case $wid)  |  $outcome  |  $what", $f1, [System.Drawing.Brushes]::White, 10, 6)
  $g.DrawString("US-2469 run 4  |  $day  |  MAC1 $build  |  $env2  |  red box: value checked  |  original: $key.png", $f2, [System.Drawing.Brushes]::Gainsboro, 10, 40)
  $bmp.Save($dst, $jpg, $ep); $g.Dispose(); $bmp.Dispose(); $img.Dispose(); Get-Item $dst }

$plan_ = foreach ($p in $res.PSObject.Properties) { [pscustomobject]@{ Case = $p.Name; Wid = [string]$ids.($p.Name); Outcome = $p.Value.outcome; Note = $p.Value.note; Keys = @($p.Value.files) } }
foreach ($x in $plan_) { foreach ($k in $x.Keys) { if (-not $info.ContainsKey($k)) { throw "no caption for $k" }; if (-not (Test-Path (Join-Path $raw "$k.png"))) { throw "missing $k.png" } } }
foreach ($x in $plan_) { "{0} {1} {2,-8} files={3}" -f $x.Case, $x.Wid, $x.Outcome, $x.Keys.Count }
if ($Images) { foreach ($x in $plan_) { foreach ($k in $x.Keys) { CaseImage $x.Case $x.Wid $x.Outcome $k | % Name } }; return }
if (-not $Apply) { $x = $plan_[0]; CaseImage $x.Case $x.Wid $x.Outcome $x.Keys[1] | % FullName; return }

$points = (Invoke-RestMethod -UseDefaultCredentials -Uri "$base/_apis/test/plans/$plan/suites/$suite/points?api-version=5.0").value
$want = @($plan_ | % { $_.Wid })
$pointIds = @($points | ? { $want -contains [string]$_.testCase.id } | % { $_.id })
$runBody = @{ name = "US-2469 Payment methods run 4 - build $build - $day"; plan = @{ id = "$plan" }; pointIds = $pointIds; automated = $false; buildNumber = $build; state = 'InProgress'
  comment = "MAC1 $build (build 926), Portal / API / DB 2026.12.10.6, QA - Company, branch Alshellah, terminal TO_11, vehicle 5281DRB. Cases left after the Credit Card change: validations, card types, Portal types, Bug 2484 retest. See QA Task 2479." } | ConvertTo-Json -Depth 4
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
    $body = @{ stream = [Convert]::ToBase64String([IO.File]::ReadAllBytes($f.FullName)); fileName = $f.Name; comment = "$($x.Case) evidence, run 4, build $build, $day"; attachmentType = 'GeneralAttachment' } | ConvertTo-Json
    Invoke-RestMethod -UseDefaultCredentials -Method Post -Uri "$base/_apis/test/runs/$($run.id)/results/$($r.id)/attachments?api-version=5.0-preview.1" -ContentType 'application/json' -Body $body | Out-Null }
  $has = 'skipped'
  if ($x.Outcome -eq 'Passed' -and $files.Count) {
    $w = Invoke-RestMethod -UseDefaultCredentials -Uri "$base/_apis/wit/workitems/$($x.Wid)?`$expand=relations&api-version=5.0"
    $att = @($w.relations | ? { $_.rel -eq 'AttachedFile' }); $has = $att.Count
    $replace = ($x.Case -eq 'TC-PM-020')
    if ($has -eq 0 -or $replace) { $ops = @(@{ op = 'test'; path = '/rev'; value = $w.rev })
      if ($replace) { $idx = @(); for ($i = 0; $i -lt $w.relations.Count; $i++) { if ($w.relations[$i].rel -eq 'AttachedFile') { $idx += $i } }
        foreach ($i in ($idx | Sort-Object -Descending)) { $ops += @{ op = 'remove'; path = "/relations/$i" } } }
      $cm = if ($replace) { "Reference image replaced after the retest of Bug 2484 (fixed): run $($run.id), build $build, $day, passed" } else { "Reference image, first run with evidence: run $($run.id), build $build, $day" }
      foreach ($f in $files) { $a = Invoke-RestMethod -UseDefaultCredentials -Method Post -Uri "$base/_apis/wit/attachments?fileName=$($f.Name)&api-version=5.0" -ContentType 'application/octet-stream' -Body ([IO.File]::ReadAllBytes($f.FullName))
        $ops += @{ op = 'add'; path = '/relations/-'; value = @{ rel = 'AttachedFile'; url = $a.url; attributes = @{ comment = $cm } } } }
      Invoke-RestMethod -UseDefaultCredentials -Method Patch -Uri "$base/_apis/wit/workitems/$($x.Wid)?api-version=5.0" -ContentType 'application/json-patch+json' -Body ([Text.Encoding]::UTF8.GetBytes((ConvertTo-Json -Depth 6 @($ops)))) | Out-Null } }
  "{0} {1} {2}: {3} files on result, test case attachments before: {4}" -f $x.Case, $x.Wid, $x.Outcome, $files.Count, $has }
Invoke-RestMethod -UseDefaultCredentials -Method Patch -Uri "$base/_apis/test/runs/$($run.id)?api-version=5.0" -ContentType 'application/json' -Body (@{ state = 'Completed' } | ConvertTo-Json) | Out-Null
"run $($run.id) completed"
