# US-2469 run 3 (2026-12-10, MAC1 1.2.584, Portal 2026.12.10.1): Credit Card scope change. Test Run on plan 1882 / suite 2482.
# Outcomes and comments from Run3_results.json. Each raw screenshot gets a caption band (case, outcome, what it shows, date,
# build, environment) and a red box around the checked value; the screenshot itself is untouched and the raw file is kept.
# Attached to its Test Result and, as fixed reference images, to Test Cases without attachments. TC-PM-002 (Bug 2483 fixed,
# retest passed) gets its reference images replaced. Run without -Apply for a dry run.
param([switch]$Apply)
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing
$base = "https://devops2.minerets.com/DefaultCollection/Shop"
$plan = 1882; $suite = 2482; $build = '1.2.584'; $day = '2026-12-10'
$root = Split-Path (Split-Path $PSScriptRoot)
$raw = Join-Path $root 'QA-Database-Reference\Screenshots\US-2469-Manual-Payment-Methods\run3-credit-card-2026-12-10'
$out = Join-Path $raw 'annotated'; New-Item -ItemType Directory -Force $out | Out-Null
$ids = Get-Content (Join-Path $PSScriptRoot 'US-2469_Test_Cases_DevOps_IDs.json') -Raw -Encoding UTF8 | ConvertFrom-Json
$res = Get-Content (Join-Path $PSScriptRoot 'Run3_results.json') -Raw -Encoding UTF8 | ConvertFrom-Json
$map = @{ 'Passed' = 'Passed'; 'Failed' = 'Failed'; 'Not run' = 'NotExecuted' }
$jpg = [System.Drawing.Imaging.ImageCodecInfo]::GetImageEncoders() | ? MimeType -eq 'image/jpeg'
$ep = New-Object System.Drawing.Imaging.EncoderParameters(1); $ep.Param[0] = New-Object System.Drawing.Imaging.EncoderParameter([System.Drawing.Imaging.Encoder]::Quality, [long]85)
# what each image shows and the box (x1,y1,x2,y2 on the raw screenshot) around the checked value
$info = @{
  'CC_ui_00_about_1.2.584'                    = @('About: application version 1.2.584, Portal / API / DB 2026.12.10.1', $null)
  'CC_ui_02_payment_methods_9'                = @('Payment: nine cards with icons, no Mada, Visa or Master card', @(600, 138, 1896, 342))
  'CC_ui_03_credit_card_form'                 = @('Credit Card form: Credit Number *, Type *, Transaction Number *', @(594, 372, 1900, 492))
  'CC_ui_04_type_list_from_portal'            = @('Type list: Visa, MasterCard, Mada (Submitted on the Portal), Test not offered', @(2, 88, 428, 250))
  'CC_ui_05_required_messages'                = @('Empty numbers: Credit number is required, Transaction number is required', @(594, 380, 1236, 530))
  'CC_ui_06_filled_visa'                      = @('Credit Card filled: number 4111222233334444, Type Visa, Transaction TRX-CC-1001, amount 100', @(594, 364, 1900, 496))
  'CC_ui_07_paid_share_options'               = @('After Confirm Payment: Total Paid 100.00, Remaining 0.00, invoice saved (Share Options)', @(380, 368, 572, 512))
  'CC_ui_01_exec_summary_before'              = @('Executive Summary and Value per payment method BEFORE the payment (Credit Card 340.00)', @(1342, 470, 1898, 800))
  'CC_ui_08_exec_summary_after'               = @('Executive Summary AFTER: Daily Sales +100.00, Net +86.96, Output VAT +13.04; Credit Card 440.00', @(1342, 470, 1898, 800))
  'CC_ui_09_cash_tab_credit_card_row'         = @('Cash tab: Credit Card is one row (440.00), Expected Cash unchanged 16,997.64', @(28, 932, 1890, 972))
  'CC_ui_10_sales_list_old_invoices_credit_card' = @('Sales list: invoices of 02 and 03/12 (old Mada, Visa, Master) now show Credit Card', @(1176, 420, 1336, 1022))
  'CC_portal_01_credit_card_type_list'        = @('Portal Finance > Credit Card Type (Credit Card Type List): Visa, MasterCard, Mada Submitted, Test Cancelled', @(287, 141, 1564, 258))
  'CC_portal_02_type_visa_submitted'          = @('Portal Credit Card Type Visa: name, Document Type, Document Status Submitted', $null)
  'CC_portal_03_type_test_cancelled'          = @('Portal Credit Card Type Test: Document Status Cancelled', $null)
  'CC_db_Q11'                                 = @('Q11: GenLkpPaymentMethod 1 Cash, 2 Credit Card, 3 Mokafaa, 4 Tasheel, 5 Hala, 6 to 9', @(360, 632, 788, 790))
  'CC_db_Q12'                                 = @('Q12: FinCreditCardType with Document Status', @(360, 632, 1012, 702))
  'CC_db_Q13'                                 = @('Q13: INV - TO_11000224, method 2, 100, Visa, CardNumber masked, TRX-CC-1001', @(360, 632, 1910, 650))
  'CC_db_Q14'                                 = @('Q14: Credit Card lines per card type (migration)', @(360, 632, 932, 702))
  'CC_db_Q15'                                 = @('Q15: Mokafaa ID 3 and Tasheel ID 4 lines of 08/12, JSON unchanged', @(360, 632, 1142, 702))
}

function CaseImage($case, $wid, $outcome, $key) {
  $src = Join-Path $raw "$key.png"
  $kind = if ($key -match '_db_') { 'db' } elseif ($key -match '_portal_') { 'portal' } else { 'ui' }
  $rest = $key -replace '^CC_(ui|db|portal)_', ''
  $name = "${case}_${kind}_$rest.jpg"; $dst = Join-Path $out $name
  $what = $info[$key][0]; $box = $info[$key][1]
  $img = [System.Drawing.Image]::FromFile($src); $band = 64
  $bmp = New-Object System.Drawing.Bitmap($img.Width, ($img.Height + $band)); $g = [System.Drawing.Graphics]::FromImage($bmp)
  $g.Clear([System.Drawing.Color]::FromArgb(32, 41, 56)); $g.DrawImage($img, 0, $band, $img.Width, $img.Height)
  if ($box) { $pen = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(230, 30, 30), 4); $g.DrawRectangle($pen, $box[0], $box[1] + $band, $box[2] - $box[0], $box[3] - $box[1]); $pen.Dispose() }
  $f1 = New-Object System.Drawing.Font('Segoe UI', 13, [System.Drawing.FontStyle]::Bold); $f2 = New-Object System.Drawing.Font('Segoe UI', 10)
  $env2 = switch ($kind) { 'db' { 'SSMS, qadb.minerets.com,55009, MacOne_255b989c... (QA - Company), query from US-2469-Manual-Payment-Methods.sql' } 'portal' { 'myShop Portal QA 2026.12.10.1, company QA - Company' } default { 'MAC1 POS, QA - Company, branch Alshellah, terminal TO_11, vehicle 1111AAA' } }
  $g.DrawString("$case (Test Case $wid)  |  $outcome  |  $what", $f1, [System.Drawing.Brushes]::White, 10, 6)
  $g.DrawString("US-2469 run 3 (Credit Card change)  |  $day  |  MAC1 $build  |  $env2  |  red box: value checked  |  original: $key.png", $f2, [System.Drawing.Brushes]::Gainsboro, 10, 40)
  $bmp.Save($dst, $jpg, $ep); $g.Dispose(); $bmp.Dispose(); $img.Dispose(); Get-Item $dst }

$plan_ = foreach ($p in $res.PSObject.Properties) { [pscustomobject]@{ Case = $p.Name; Wid = [string]$ids.($p.Name); Outcome = $p.Value.outcome; Note = $p.Value.note; Keys = @($p.Value.files) } }
foreach ($x in $plan_) { foreach ($k in $x.Keys) { if (-not $info.ContainsKey($k)) { throw "no caption for $k" }; if (-not (Test-Path (Join-Path $raw "$k.png"))) { throw "missing $k.png" } } }
foreach ($x in $plan_) { "{0} {1} {2,-8} files={3}" -f $x.Case, $x.Wid, $x.Outcome, $x.Keys.Count }
if (-not $Apply) { $x = $plan_[0]; CaseImage $x.Case $x.Wid $x.Outcome $x.Keys[1] | % FullName; return }

$points = (Invoke-RestMethod -UseDefaultCredentials -Uri "$base/_apis/test/plans/$plan/suites/$suite/points?api-version=5.0").value
$want = @($plan_ | % { $_.Wid })
$pointIds = @($points | ? { $want -contains [string]$_.testCase.id } | % { $_.id })
$runBody = @{ name = "US-2469 Payment methods run 3 - Credit Card change - build $build - $day"; plan = @{ id = "$plan" }; pointIds = $pointIds; automated = $false; buildNumber = $build; state = 'InProgress'
  comment = "MAC1 $build, Portal / API / DB 2026.12.10.1, QA - Company, branch Alshellah, terminal TO_11. Scope change of story 2469 rev 14 and 15 (Credit Card with card types from the Portal). See QA Task 2479." } | ConvertTo-Json -Depth 4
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
    $body = @{ stream = [Convert]::ToBase64String([IO.File]::ReadAllBytes($f.FullName)); fileName = $f.Name; comment = "$($x.Case) evidence, run 3, build $build, $day"; attachmentType = 'GeneralAttachment' } | ConvertTo-Json
    Invoke-RestMethod -UseDefaultCredentials -Method Post -Uri "$base/_apis/test/runs/$($run.id)/results/$($r.id)/attachments?api-version=5.0-preview.1" -ContentType 'application/json' -Body $body | Out-Null }
  $has = 'skipped'
  if ($x.Outcome -eq 'Passed' -and $files.Count) {
    $w = Invoke-RestMethod -UseDefaultCredentials -Uri "$base/_apis/wit/workitems/$($x.Wid)?`$expand=relations&api-version=5.0"
    $att = @($w.relations | ? { $_.rel -eq 'AttachedFile' }); $has = $att.Count
    $replace = ($x.Case -eq 'TC-PM-002')
    if ($has -eq 0 -or $replace) { $ops = @(@{ op = 'test'; path = '/rev'; value = $w.rev })
      if ($replace) { $idx = @(); for ($i = 0; $i -lt $w.relations.Count; $i++) { if ($w.relations[$i].rel -eq 'AttachedFile') { $idx += $i } }
        foreach ($i in ($idx | Sort-Object -Descending)) { $ops += @{ op = 'remove'; path = "/relations/$i" } } }
      $cm = if ($replace) { "Reference image replaced after the retest of Bug 2483 (fixed): run $($run.id), build $build, $day, passed" } else { "Reference image, first run with evidence: run $($run.id), build $build, $day" }
      foreach ($f in $files) { $a = Invoke-RestMethod -UseDefaultCredentials -Method Post -Uri "$base/_apis/wit/attachments?fileName=$($f.Name)&api-version=5.0" -ContentType 'application/octet-stream' -Body ([IO.File]::ReadAllBytes($f.FullName))
        $ops += @{ op = 'add'; path = '/relations/-'; value = @{ rel = 'AttachedFile'; url = $a.url; attributes = @{ comment = $cm } } } }
      Invoke-RestMethod -UseDefaultCredentials -Method Patch -Uri "$base/_apis/wit/workitems/$($x.Wid)?api-version=5.0" -ContentType 'application/json-patch+json' -Body ([Text.Encoding]::UTF8.GetBytes((ConvertTo-Json -Depth 6 @($ops)))) | Out-Null } }
  "{0} {1} {2}: {3} files on result, test case attachments before: {4}" -f $x.Case, $x.Wid, $x.Outcome, $files.Count, $has }
Invoke-RestMethod -UseDefaultCredentials -Method Patch -Uri "$base/_apis/test/runs/$($run.id)?api-version=5.0" -ContentType 'application/json' -Body (@{ state = 'Completed' } | ConvertTo-Json) | Out-Null
"run $($run.id) completed"
