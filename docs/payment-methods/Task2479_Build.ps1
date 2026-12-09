# Story 2469 (manual payment methods), QA Task 2479: adds a caption band and highlight boxes to each screenshot
# (raw originals kept), reads the real DB results (queries Q1, Q3, Q4 of US-2469-Manual-Payment-Methods.sql),
# builds the Task description line by line with the screenshots under each line, and with -Apply uploads the images
# and replaces the description. Original description backup: Task2479_description_backup_2026-12-08.html
param([Parameter(Mandatory = $true)][string]$Build, [switch]$Apply)
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing
$base = "https://devops2.minerets.com/DefaultCollection/Shop"; $u = "$base/_workitems/edit"
$root = Split-Path (Split-Path $PSScriptRoot)
$shots = Join-Path $root 'QA-Database-Reference\Screenshots\US-2469-Manual-Payment-Methods'
$ann = Join-Path $shots 'annotated'; New-Item -ItemType Directory -Force $ann | Out-Null
$H = { param($s) [System.Net.WebUtility]::HtmlEncode([string]$s) }
$env0 = "Build $Build  |  2026-12-08  |  QA - Company, branch Alshellah, terminal TO_11  |  vehicle 1111AAA"

# ---------- 1. annotate ----------
# name -> caption, boxes (x,y,w,h in screenshot pixels)
$figs = [ordered]@{
  'BUILD_ui_about_1.2.577'                 = @('System & Devices > About: application version 1.2.577 (build 917), Portal / API / DB 2026.12.08.3; app running since 14:16', @(@(968,160,620,40), @(33,343,1600,30)))
  'L0_ui_1_payment_methods_icons'         = @('Payment screen: the new methods. Check the icon on each card: Tabby, Tamara, Tasheel and stc Qitaf show no icon', @(@(605,245,250,95), @(1123,245,250,95), @(1383,245,250,95), @(1642,245,250,95)))
  'L0_ui_2_mokafaa_after_scroll'           = @('After scrolling the methods grid: Al Rajhi Mokafaa (icon shown) is on a third row; MISPay has its icon', @(@(605,253,250,95), @(864,149,250,95)))
  'A_Tabby_ui_1_fields'                    = @('Tabby selected: 7 fields, Holder Name * and Holder Mobile Number * marked required', @(,@(604,376,1286,226)))
  'A_Tabby_ui_2_holder_name_required'      = @('Confirm Payment with empty fields: message "Holder name is required", nothing saved', @(,@(740,452,440,160)))
  'A_Tabby_ui_3_all_fields_filled'         = @('All 7 Tabby fields filled, amount 500.00 (WO-TO_11000307)', @(@(604,376,1286,226), @(600,892,768,55)))
  'A_Tabby_ui_4_payment_line_added'        = @('After Confirm: payment line "Tabby, Tabby Holder, 0501234567, 500.00"; invoice INV - TO_11000197', @(,@(8,478,560,45)))
  'B_Tamara_ui_1_fields'                   = @('Tamara selected: 7 fields incl. Tamara Order No.; Name and Mobile required', @(,@(604,376,1286,226)))
  'B_Tamara_ui_2_mobile_required'          = @('Name only, mobile empty: message "Holder mobile number is required"', @(@(740,452,440,160), @(1255,376,635,45)))
  'B_Tamara_ui_3_mobile_letters_entered'   = @('Holder Mobile Number = "abcd" (letters) before Confirm', @(,@(1255,376,635,45)))
  'B_Tamara_ui_4_saved_with_letters'       = @('FINDING: "abcd" accepted as mobile; payment saved (INV - TO_11000198)', @(,@(8,478,560,45)))
  'C_MISPay_ui_1_fields'                   = @('MISPay selected: 6 fields (no email), Name and Mobile required', @(,@(604,376,1286,166)))
  'C_MISPay_ui_2_split_60_filled'          = @('Split payment: MISPay 60.00 of 100.00, all fields filled; Remaining 40.00', @(@(604,376,1286,166), @(600,892,768,55), @(8,395,560,70)))
  'D_Qitaf_ui_1_fields'                    = @('stc Qitaf selected: 7 fields incl. Redeemed Points; only Mobile required', @(,@(604,376,1286,226)))
  'D_Qitaf_ui_2_points_letters_entered'    = @('Redeemed Points = "abc" (letters), amount 70.00 of 100.00', @(@(1255,496,635,45), @(600,892,768,55)))
  'D_Qitaf_ui_3_points_whole_number_message' = @('Confirm: message "Redeemed points must be a whole number", nothing saved', @(,@(740,440,440,185)))
  'D_Qitaf_ui_4_cash_30_after_qitaf_70'    = @('Points corrected to 7000 and saved: stc Qitaf 70.00 line; Cash 30.00 pays the remaining', @(@(8,478,560,45), @(8,425,560,40), @(600,892,768,55)))
  'E_Mokafaa_ui_1_fields_after_mispay_60'  = @('Al Rajhi Mokafaa selected after MISPay 60: 6 fields, only Mobile required; amount defaults to remaining 40.00', @(@(604,376,1286,166), @(8,478,560,45)))
  'E_Mokafaa_ui_2_mobile_only_no_name'     = @('Holder Name left empty (optional), Mobile, Member Number and Notes filled', @(@(604,376,635,45), @(1255,376,635,45)))
  'E_Mokafaa_ui_3_split_saved'             = @('Saved: lines 60.00 (MISPay) + 40.00 (Mokafaa), Remaining 0 (INV - TO_11000199)', @(,@(380,485,190,80)))
  'F_Tasheel_ui_1_fields'                  = @('Tasheel selected: 6 fields incl. National ID / Iqama and Contract Number; Name and Mobile required', @(,@(604,376,1286,166)))
  'F_Tasheel_ui_2_arabic_name_filled'      = @('Holder Name typed in Arabic, all fields filled, 100.00 (INV - TO_11000201)', @(@(604,376,635,45), @(604,376,1286,166)))
  'G_CashTab_ui_1_totals'                  = @('POS Dashboard, Cash tab (Daily): Net Electronic Payments Received 1,870.00', @(,@(1276,663,600,105)))
  'G_CashTab_ui_2_payment_methods_table'   = @('Cash tab, Payment Methods: each new method listed with its received amount (matches DB query Q4)', @(@(40,757,1840,258), @(1276,310,600,105)))
  # SSMS screenshots (third element = raw file); boxes mark the rows of the line being checked
  'L0_db_Q1'        = @('SSMS Q1: GenLkpPaymentMethod, the 6 new methods have IDs 6 to 11 (added 2026-12-08 13:34)', @(,@(362,706,425,106)), 'DB_Q1_payment_methods_lookup')
  'L0_db_Q6'        = @('SSMS Q6: details are stored as JSON in SalInvoiceReceiptPayment.PaymentInfoJson (Cash line {}); full values in Q7', @(,@(733,602,304,140)), 'DB_Q6_payment_info_json')
  'A_Tabby_db_Q5'   = @('SSMS Q5: INV - TO_11000197 Total 500 = Paid 500, Remaining 0, receipt 500 = sum of lines, method ID 6 Tabby 500', @(,@(362,618,1056,18)), 'DB_Q5_invoice_receipt_payment_chain')
  'A_Tabby_db_Q7'   = @('SSMS Q7: Tabby line saved all 7 fields with the values typed on the screen', @(,@(362,370,698,123)), 'DB_Q7_json_fields_per_line')
  'B_Tamara_db_Q5'  = @('SSMS Q5: INV - TO_11000198 Total 100 = Paid 100, Remaining 0, method ID 7 Tamara 100', @(,@(362,636,1056,18)), 'DB_Q5_invoice_receipt_payment_chain')
  'B_Tamara_db_Q7'  = @('SSMS Q7: Tamara line saved only Name and Mobile; HolderMobileNumber = "abcd" (finding 3.2)', @(,@(362,493,698,35)), 'DB_Q7_json_fields_per_line')
  'C_MISPay_db_Q5'  = @('SSMS Q5: INV - TO_11000199 split, MISPay (ID 8) 60 + Al Rajhi Mokafaa (ID 10) 40 = receipt 100, Remaining 0', @(,@(362,653,1056,35)), 'DB_Q5_invoice_receipt_payment_chain')
  'C_MISPay_db_Q7'  = @('SSMS Q7: MISPay line saved all 6 fields', @(,@(362,528,698,106)), 'DB_Q7_json_fields_per_line')
  'D_Qitaf_db_Q5'   = @('SSMS Q5: INV - TO_11000200 split, Cash (ID 1) 30 + stc Qitaf (ID 9) 70 = receipt 100, Remaining 0', @(,@(362,688,1056,35)), 'DB_Q5_invoice_receipt_payment_chain')
  'D_Qitaf_db_Q7'   = @('SSMS Q7: stc Qitaf line saved all 7 fields, RedeemedPoints 7000; Cash line has no fields', @(,@(362,687,698,123)), 'DB_Q7_json_fields_per_line')
  'E_Mokafaa_db_Q5' = @('SSMS Q5: INV - TO_11000199, Al Rajhi Mokafaa (ID 10) 40 after MISPay 60', @(,@(362,671,1056,18)), 'DB_Q5_invoice_receipt_payment_chain')
  'E_Mokafaa_db_Q7' = @('SSMS Q7: Mokafaa line saved Mobile, Member Number and Notes; no HolderName (left empty)', @(,@(362,634,698,53)), 'DB_Q7_json_fields_per_line')
  'F_Tasheel_db_Q5' = @('SSMS Q5: INV - TO_11000201 Total 100 = Paid 100, Remaining 0, method ID 11 Tasheel 100', @(,@(362,723,1056,18)), 'DB_Q5_invoice_receipt_payment_chain')
  'F_Tasheel_db_Q7' = @('SSMS Q7: Tasheel line saved all 6 fields; HolderName shown in Arabic', @(,@(362,810,698,106)), 'DB_Q7_json_fields_per_line')
  'G_CashTab_db_Q4' = @('SSMS Q4: received per method on 2026-12-08, branch Alshellah; same amounts as the Cash tab', @(,@(362,405,323,106)), 'DB_Q4_received_per_method')
}
$dbEnv = "SSMS  |  2026-12-08 15:14-15:16  |  qadb.minerets.com,55009, MacOne_255b989cce714d828b70d1f9e4367412 (QA - Company), login care_qa  |  US-2469-Manual-Payment-Methods.sql"
$jpgCodec = [System.Drawing.Imaging.ImageCodecInfo]::GetImageEncoders() | ? MimeType -eq 'image/jpeg'
$ep = New-Object System.Drawing.Imaging.EncoderParameters(1); $ep.Param[0] = New-Object System.Drawing.Imaging.EncoderParameter([System.Drawing.Imaging.Encoder]::Quality, [long]85)
function Annotate($name, $caption, $boxes, $raw) {
  if (-not $raw) { $raw = $name }
  $src = Join-Path $shots "$raw.png"; $out = Join-Path $ann "${name}_annotated.jpg"
  $img = [System.Drawing.Image]::FromFile($src); $band = 70
  $bmp = New-Object System.Drawing.Bitmap($img.Width, ($img.Height + $band)); $g = [System.Drawing.Graphics]::FromImage($bmp)
  $g.SmoothingMode = 'AntiAlias'; $g.Clear([System.Drawing.Color]::FromArgb(32, 41, 56)); $g.DrawImage($img, 0, $band, $img.Width, $img.Height)
  $f1 = New-Object System.Drawing.Font('Segoe UI', 14, [System.Drawing.FontStyle]::Bold); $f2 = New-Object System.Drawing.Font('Segoe UI', 10)
  $case = ($name -split '_(ui|db)_')[0]; $envLine = if ($name -match '_db_') { $dbEnv } else { $env0 }
  $g.DrawString("US-2469 $case  |  $caption", $f1, [System.Drawing.Brushes]::White, 10, 6)
  $g.DrawString("$envLine  |  original: $raw.png", $f2, [System.Drawing.Brushes]::Gainsboro, 10, 42)
  $pen = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(230, 20, 20), 4)
  foreach ($b in $boxes) { $g.DrawRectangle($pen, [int]$b[0] - 3, [int]$b[1] + $band - 3, [int]$b[2] + 6, [int]$b[3] + 6) }
  $bmp.Save($out, $jpgCodec, $ep); $pen.Dispose(); $g.Dispose(); $bmp.Dispose(); $img.Dispose(); Get-Item $out }
$annFiles = @{}; foreach ($k in $figs.Keys) { $annFiles[$k] = Annotate $k $figs[$k][0] $figs[$k][1] $(if ($figs[$k].Count -gt 2) { $figs[$k][2] } else { $null }) }
"annotated: $($annFiles.Count)"

# ---------- 2. real DB results ----------
$envFile = Get-Content (Join-Path $root '.env')
function EnvVal($k) { $l = $envFile | ? { $_ -match "^\s*$k\s*=" } | Select-Object -First 1; ($l -replace "^\s*$k\s*=", '').Trim() }
$cs = "Server=$(EnvVal 'QA_DB_SERVER');Database=$(EnvVal 'QA_DB_NAME');User Id=$(EnvVal 'QA_DB_USER');Password=$(EnvVal 'QA_DB_PASSWORD');TrustServerCertificate=True"
$sqlText = Get-Content (Join-Path $root 'QA-Database-Reference\Database-Queries\US-2469-Manual-Payment-Methods.sql') -Raw
function QueryText($q) { $m = [regex]::Match($sqlText, "(?s)-- $q\r?\n.*?\r?\n(SELECT.*?);\r?\nGO"); $m.Groups[1].Value }
function RunQ($q) { $cn = New-Object System.Data.SqlClient.SqlConnection $cs; $cn.Open()
  $cmd = $cn.CreateCommand(); $cmd.CommandText = (QueryText $q); $da = New-Object System.Data.SqlClient.SqlDataAdapter $cmd
  $t = New-Object System.Data.DataTable; [void]$da.Fill($t); $cn.Close(); , $t }
$q1 = RunQ 'Q1'; $q3 = RunQ 'Q3'; $q4 = RunQ 'Q4'
"Q1 rows $($q1.Rows.Count), Q3 rows $($q3.Rows.Count), Q4 rows $($q4.Rows.Count)"

$td = 'style="padding:3px 7px;border:1px solid #ccc;vertical-align:top;"'
$th = 'style="padding:3px 7px;border:1px solid #ccc;background:#1f3a5f;color:#fff;font-weight:bold;"'
$tdh = 'style="padding:3px 7px;border:1px solid #ccc;vertical-align:top;background:#f1f3f4;font-weight:bold;width:170px;"'
function Num($v) { if ($v -is [decimal]) { '{0:N2}' -f $v } else { [string]$v } }
function Json($s) { if (-not $s -or $s -eq '{}') { return '<i>{} (no details)</i>' }
  $o = $s | ConvertFrom-Json; ($o.PSObject.Properties | % { "<b>$(& $H $_.Name)</b>: $(& $H $_.Value)" }) -join '<br>' }
function DbTable($t, $cols, $filter) {
  $rows = @($t.Rows | ? $filter)
  $o = "<table style=`"border-collapse:collapse;font-size:12px;`"><tr>$(($cols | % { "<td $th>$_</td>" }) -join '')</tr>"
  foreach ($r in $rows) { $o += '<tr>' + (($cols | % { $v = $r[$_]; $c = if ($_ -eq 'PaymentInfoJson') { Json $v } else { & $H (Num $v) }; "<td $td>$c</td>" }) -join '') + '</tr>' }
  $o + '</table>' }
$q3cols = 'InvoiceNumber','TotalAmount','PaidAmount','RemainingAmount','InvoiceReceiptNumber','InvoiceReceiptTotalAmount','SumOfPaymentLines','PaymentMethodName','PaymentMethodID','PaymentAmount','PaymentInfoJson'
function DbBlock($q, $title, $tableHtml) {
  "<p style=`"margin:8px 0 2px 0;`"><b>Database check ($q, $(& $H $title))</b>: query $q in QA-Database-Reference/Database-Queries/US-2469-Manual-Payment-Methods.sql, text copy of the same rows, read only from the QA database (QA - Company) on 2026-12-08.</p>$tableHtml" }

# ---------- 3. upload and figures ----------
$figNo = 0
# reuse the images already on the Task (same annotated files) instead of uploading them again
$cache = @{}
if ($Apply) { $cur = (Invoke-RestMethod -UseDefaultCredentials "$base/_apis/wit/workitems/2479?api-version=5.0").fields.'System.Description'
  foreach ($m in [regex]::Matches([string]$cur, 'src="([^"]+fileName=2479_fig\d+_(.+?)_annotated\.jpg)"')) { $cache[$m.Groups[2].Value] = $m.Groups[1].Value } }
"cached images: $($cache.Count)"
function Fig($name) { $script:figNo++
  $f = $annFiles[$name]
  $url = if ($cache.ContainsKey($name)) { $cache[$name] } elseif ($Apply) { (Invoke-RestMethod -UseDefaultCredentials -Method Post -Uri "$base/_apis/wit/attachments?fileName=2479_fig$('{0:d2}' -f $script:figNo)_$($f.Name)&api-version=5.0" -ContentType 'application/octet-stream' -Body ([IO.File]::ReadAllBytes($f.FullName))).url } else { 'about:blank' }
  "<p style=`"margin:6px 0 12px 0;`"><b>Figure ${script:figNo}: $(& $H $figs[$name][0])</b><br><img src=`"$url`" style=`"max-width:900px;width:100%;border:1px solid #ccc;`"></p>" }

$st = @{ 'Pass' = '#107c10'; 'Fail' = '#c5221f'; 'Finding' = '#c5221f'; 'Not tested' = '#5f6368'; 'Note' = '#1a56c4'; 'Partial' = '#b06000'; 'Passed' = '#107c10'; 'Failed' = '#c5221f'; 'Not run' = '#5f6368' }

# ---------- test cases (plan 1882, suite 2482) and their result from the 08/12/2026 check ----------
$tcCases = @{}; (Get-Content (Join-Path $PSScriptRoot 'US-2469_Test_Cases.json') -Raw -Encoding UTF8 | ConvertFrom-Json) | % { $tcCases[$_.id] = $_ }
$tcIds = Get-Content (Join-Path $PSScriptRoot 'US-2469_Test_Cases_DevOps_IDs.json') -Raw -Encoding UTF8 | ConvertFrom-Json
$tcRes = [ordered]@{}; $rj = Get-Content (Join-Path $PSScriptRoot 'Latest_results.json') -Raw -Encoding UTF8 | ConvertFrom-Json
foreach ($pr in $rj.PSObject.Properties) { $tcRes[$pr.Name] = @($pr.Value.outcome, $pr.Value.note) }
$tcShown = @{}
function TcTable($ids) {
  $o = "<p style=`"margin:4px 0 2px 0;`"><b>Test cases</b> (plan 1882, suite 2482):</p><table style=`"border-collapse:collapse;width:100%;`"><tr><td $th>Test case</td><td $th>Title</td><td $th>Result</td><td $th>Note (08/12/2026, build $Build)</td></tr>"
  foreach ($k in $ids) { $wid = $tcIds.$k; $r = $tcRes[$k]
    $note = if ($tcShown[$k]) { 'Details above.' } else { & $H $r[1] }; $tcShown[$k] = $true
    $o += "<tr><td $td><a href=`"$u/$wid`">$k ($wid)</a></td><td $td>$(& $H $tcCases[$k].title)</td><td $td>$(Badge $r[0])</td><td $td>$note</td></tr>" }
  $o + '</table>' }
function Badge($s) { "<span style=`"color:#fff;background:$($st[$s]);padding:1px 8px;font-weight:bold;border-radius:3px;`">$s</span>" }
function Sec($t) { "<div style=`"background:#1f3a5f;color:#fff;padding:6px 10px;margin:20px 0 8px 0;font-size:15px;`"><b>$t</b></div>" }
# field table: rows of (field, requirement, what was done, JSON key, result)
function FieldTable($rows) {
  $o = "<table style=`"border-collapse:collapse;width:100%;`"><tr><td $th>Field</td><td $th>Requirement (story)</td><td $th>What was tested</td><td $th>Saved in PaymentInfoJson as</td><td $th>Result</td></tr>"
  foreach ($r in $rows) { $o += "<tr><td $td>$(& $H $r[0])</td><td $td>$(& $H $r[1])</td><td $td>$(& $H $r[2])</td><td $td>$(& $H $r[3])</td><td $td>$(Badge $r[4])</td></tr>" }
  $o + '</table>' }

# ---------- 4. body ----------
$b = ''
$b += Sec '0. Build used'
$b += "<p>MAC1 $Build (build 917, release date 08 Dec 2026), Portal / API / Database 2026.12.08.3, terminal TO_11. The app was started at 14:16 and not restarted during the check (14:27 to 14:52).</p>"
$b += Fig 'BUILD_ui_about_1.2.577'
# L0
$b += Sec '1. Add the payment methods with their icons [Manual / No integration]'
$b += TcTable @('TC-PM-001','TC-PM-002','TC-PM-003','TC-PM-004')
$b += "<table style=`"border-collapse:collapse;`"><tr><td $th>Method (story)</td><td $th>Card on Payment screen</td><td $th>Icon</td><td $th>Lookup (GenLkpPaymentMethod)</td><td $th>Result</td></tr>"
foreach ($r in @(@('Tabby','Yes','No icon','ID 6 Tabby','Finding'), @('Tamara','Yes','No icon','ID 7 Tamara','Finding'), @('MISPay','Yes','Yes','ID 8 MISPay','Pass'),
                 @('stc Qitaf','Yes','No icon','ID 9 Qitaf / stc Qitaf','Finding'), @('Al Rajhi Mokafaa','Yes, third row, needs scrolling','Yes','ID 10 Mokafaa / Al Rajhi Mokafaa','Pass'), @('Tasheel','Yes','No icon','ID 11 Tasheel','Finding'))) {
  $b += "<tr><td $td>$($r[0])</td><td $td>$($r[1])</td><td $td>$($r[2])</td><td $td>$($r[3])</td><td $td>$(Badge $r[4])</td></tr>" }
$b += '</table>'
$b += "<p>Manual methods: no integration call is made; the cashier types the details and the payment is saved like any other payment line.</p>"
$b += Fig 'L0_ui_1_payment_methods_icons'; $b += Fig 'L0_ui_2_mokafaa_after_scroll'
$b += "<p style=`"margin:10px 0 2px 0;`"><b>Database screenshots (SSMS)</b>: queries run from US-2469-Manual-Payment-Methods.sql in SSMS; the red box marks the rows of this line.</p>"; $b += Fig 'L0_db_Q1'; $b += Fig 'L0_db_Q6'
$b += DbBlock 'Q1' 'payment method lookup' (DbTable $q1 @('ID','PaymentMethodCode','PaymentMethodName','ModifiedOn') { $true })

# A Tabby
$b += Sec 'A. Tabby (Buy Now, Pay Later): WO-TO_11000307, INV - TO_11000197, 500.00 in full'
$b += TcTable @('TC-PM-005','TC-PM-011','TC-PM-018')
$b += FieldTable @(
  @('Holder Name','Required','Left empty: "Holder name is required", not saved. Then "Tabby Holder"','HolderName','Pass'),
  @('Holder Mobile Number','Required','"0501234567" (required check shown on Tamara, same form)','HolderMobileNumber','Pass'),
  @('Holder Email','Optional','"tabby@test.com"','HolderEmail','Pass'),
  @('Tabby Payment No.','Optional','"TB-1001"','TabbyPaymentNo','Pass'),
  @('Reference No','Optional','"REF-1001"','ReferenceNo','Pass'),
  @('Approval Code','If provided','"AP-1001"','ApprovalCode','Pass'),
  @('Cashier Notes','Optional','"QA 2469 Tabby full"','CashierNotes','Pass'))
$b += Fig 'A_Tabby_ui_1_fields'; $b += Fig 'A_Tabby_ui_2_holder_name_required'; $b += Fig 'A_Tabby_ui_3_all_fields_filled'; $b += Fig 'A_Tabby_ui_4_payment_line_added'
$b += "<p style=`"margin:10px 0 2px 0;`"><b>Database screenshots (SSMS)</b>: queries run from US-2469-Manual-Payment-Methods.sql in SSMS; the red box marks the rows of this line.</p>"; $b += Fig 'A_Tabby_db_Q5'; $b += Fig 'A_Tabby_db_Q7'
$b += DbBlock 'Q3' 'INV - TO_11000197' (DbTable $q3 $q3cols { $_.InvoiceNumber -eq 'INV - TO_11000197' })

# B Tamara
$b += Sec 'B. Tamara (Buy Now, Pay Later): WO-TO_11000308, INV - TO_11000198, 100.00 in full, required fields only'
$b += TcTable @('TC-PM-006','TC-PM-012','TC-PM-017','TC-PM-019','TC-PM-020')
$b += FieldTable @(
  @('Holder Name','Required','"Tamara Holder"','HolderName','Pass'),
  @('Holder Mobile Number','Required','Left empty: "Holder mobile number is required", not saved. Then "abcd" (letters): accepted and saved','HolderMobileNumber','Finding'),
  @('Holder Email','Optional','Left empty: accepted, key not saved','(not saved when empty)','Pass'),
  @('Tamara Order No.','Optional','Left empty: accepted','(not saved when empty)','Pass'),
  @('Reference No.','Optional','Left empty: accepted','(not saved when empty)','Pass'),
  @('Approval Code','If provided','Left empty: accepted','(not saved when empty)','Pass'),
  @('Cashier Notes','Optional','Left empty: accepted','(not saved when empty)','Pass'),
  @('Retrieve transaction details by Tamara order ID','Story note','Manual method, no integration on the screen','-','Not tested'))
$b += Fig 'B_Tamara_ui_1_fields'; $b += Fig 'B_Tamara_ui_2_mobile_required'; $b += Fig 'B_Tamara_ui_3_mobile_letters_entered'; $b += Fig 'B_Tamara_ui_4_saved_with_letters'
$b += "<p style=`"margin:10px 0 2px 0;`"><b>Database screenshots (SSMS)</b>: queries run from US-2469-Manual-Payment-Methods.sql in SSMS; the red box marks the rows of this line.</p>"; $b += Fig 'B_Tamara_db_Q5'; $b += Fig 'B_Tamara_db_Q7'
$b += DbBlock 'Q3' 'INV - TO_11000198' (DbTable $q3 $q3cols { $_.InvoiceNumber -eq 'INV - TO_11000198' })

# C MISPay
$b += Sec 'C. MISPay (Installment Payment): WO-TO_11000309, INV - TO_11000199, split: MISPay 60.00 + Al Rajhi Mokafaa 40.00'
$b += TcTable @('TC-PM-007','TC-PM-013','TC-PM-023')
$b += FieldTable @(
  @('Holder Name','Required','"MISPay Holder" (marked *)','HolderName','Pass'),
  @('Holder Mobile Number','Required','"0509876543" (marked *)','HolderMobileNumber','Pass'),
  @('MISPay Transaction No.','Optional','"MIS-2001"','MISPayTransactionNo','Pass'),
  @('Approval Code','If provided','"AP-2001"','ApprovalCode','Pass'),
  @('Reference No.','Optional','"REF-2001"','ReferenceNo','Pass'),
  @('Cashier Notes','Optional','"QA 2469 MISPay split 60"','CashierNotes','Pass'),
  @('Partial amount','Split payment','Amount changed from 100.00 to 60.00; Remaining 40.00','PaymentAmount 60.00','Pass'))
$b += Fig 'C_MISPay_ui_1_fields'; $b += Fig 'C_MISPay_ui_2_split_60_filled'
$b += "<p style=`"margin:10px 0 2px 0;`"><b>Database screenshots (SSMS)</b>: queries run from US-2469-Manual-Payment-Methods.sql in SSMS; the red box marks the rows of this line.</p>"; $b += Fig 'C_MISPay_db_Q5'; $b += Fig 'C_MISPay_db_Q7'
$b += "<p>Text copy of the database rows for this invoice: section E (same invoice).</p>"

# D Qitaf
$b += Sec 'D. stc Qitaf (Loyalty Points Redemption): WO-TO_11000310, INV - TO_11000200, split: stc Qitaf 70.00 + Cash 30.00'
$b += TcTable @('TC-PM-008','TC-PM-014','TC-PM-021','TC-PM-024')
$b += FieldTable @(
  @('Holder Mobile Number','Required','"0561234000" (marked *)','HolderMobileNumber','Pass'),
  @('Qitaf Member Number','Optional','"QT-4001"','QitafMemberNumber','Pass'),
  @('Holder Name','Optional','"Qitaf Holder" (no *)','HolderName','Pass'),
  @('Transaction Reference No.','Optional','"TRX-4001"','TransactionReferenceNo','Pass'),
  @('Approval Code','If provided','"AP-4001"','ApprovalCode','Pass'),
  @('Redeemed Points','Optional','"abc": "Redeemed points must be a whole number", not saved. Then "7000": saved','RedeemedPoints (saved as text "7000")','Pass'),
  @('Cashier Notes','Optional','"QA 2469 Qitaf 70 Cash 30"','CashierNotes','Pass'),
  @('Mix with Cash','Split payment','Cash 30.00 pays the remaining; Cash line saves {}','PaymentMethodID 1','Pass'))
$b += Fig 'D_Qitaf_ui_1_fields'; $b += Fig 'D_Qitaf_ui_2_points_letters_entered'; $b += Fig 'D_Qitaf_ui_3_points_whole_number_message'; $b += Fig 'D_Qitaf_ui_4_cash_30_after_qitaf_70'
$b += "<p style=`"margin:10px 0 2px 0;`"><b>Database screenshots (SSMS)</b>: queries run from US-2469-Manual-Payment-Methods.sql in SSMS; the red box marks the rows of this line.</p>"; $b += Fig 'D_Qitaf_db_Q5'; $b += Fig 'D_Qitaf_db_Q7'
$b += DbBlock 'Q3' 'INV - TO_11000200' (DbTable $q3 $q3cols { $_.InvoiceNumber -eq 'INV - TO_11000200' })

# E Mokafaa
$b += Sec 'E. Al Rajhi Mokafaa (Bank Loyalty Points Redemption): INV - TO_11000199, 40.00 after MISPay 60.00'
$b += TcTable @('TC-PM-009','TC-PM-015','TC-PM-017','TC-PM-023','TC-PM-003')
$b += FieldTable @(
  @('Holder Name','Optional','Left empty (no *): accepted','(not saved when empty)','Pass'),
  @('Holder Mobile Number','Required','"0551112233" (marked *)','HolderMobileNumber','Pass'),
  @('Mokafaa Member Number','Optional','"MOK-3001"','MokafaaMemberNumber','Pass'),
  @('Transaction Reference No.','Optional','Left empty: accepted','(not saved when empty)','Pass'),
  @('Approval Code','If provide','Left empty: accepted','(not saved when empty)','Pass'),
  @('Cashier Notes','Optional','"QA 2469 Mokafaa split 40 no name"','CashierNotes','Pass'))
$b += Fig 'E_Mokafaa_ui_1_fields_after_mispay_60'; $b += Fig 'E_Mokafaa_ui_2_mobile_only_no_name'; $b += Fig 'E_Mokafaa_ui_3_split_saved'
$b += "<p style=`"margin:10px 0 2px 0;`"><b>Database screenshots (SSMS)</b>: queries run from US-2469-Manual-Payment-Methods.sql in SSMS; the red box marks the rows of this line.</p>"; $b += Fig 'E_Mokafaa_db_Q5'; $b += Fig 'E_Mokafaa_db_Q7'
$b += DbBlock 'Q3' 'INV - TO_11000199, MISPay + Mokafaa' (DbTable $q3 $q3cols { $_.InvoiceNumber -eq 'INV - TO_11000199' })

# F Tasheel
$b += Sec 'F. Tasheel (Consumer Financing / Installments): WO-TO_11000311, INV - TO_11000201, 100.00 in full'
$b += TcTable @('TC-PM-010','TC-PM-016','TC-PM-022')
$b += FieldTable @(
  @('Holder Name','Required','Typed in Arabic (marked *)','HolderName (stored as \u escapes, valid JSON, reads back in Arabic)','Pass'),
  @('Holder Mobile Number','Required','"0577777777" (marked *)','HolderMobileNumber','Pass'),
  @('National ID / Iqama','Optional','"1098765432"','NationalIdIqama','Pass'),
  @('Contract Number','Optional','"CT-5001"','ContractNumber','Pass'),
  @('Approval Code','If provided','"AP-5001"','ApprovalCode','Pass'),
  @('Cashier Notes','Optional','"QA 2469 Tasheel full Arabic name"','CashierNotes','Pass'))
$b += Fig 'F_Tasheel_ui_1_fields'; $b += Fig 'F_Tasheel_ui_2_arabic_name_filled'
$b += "<p>No screenshot after Confirm for this invoice; it shows in the Cash tab (section G) and in the database below.</p>"
$b += "<p style=`"margin:10px 0 2px 0;`"><b>Database screenshots (SSMS)</b>: queries run from US-2469-Manual-Payment-Methods.sql in SSMS; the red box marks the rows of this line.</p>"; $b += Fig 'F_Tasheel_db_Q5'; $b += Fig 'F_Tasheel_db_Q7'
$b += DbBlock 'Q3' 'INV - TO_11000201' (DbTable $q3 $q3cols { $_.InvoiceNumber -eq 'INV - TO_11000201' })

# G Cash tab
$b += Sec 'G. Integration (POS Dashboard Cash tab, cash balance, Executive Summary, return, offline) and payment line removal'
$b += TcTable @('TC-PM-026','TC-PM-027','TC-PM-028','TC-PM-029','TC-PM-030','TC-PM-025')
$b += "<p>$(Badge 'Pass') Each new method has its own row with Received, Refunds and Net. Net Electronic Payments Received 1,870.00 = Mada 500 + Tabby 1,000 + Tamara 100 + MISPay 60 + stc Qitaf 70 + Al Rajhi Mokafaa 40 + Tasheel 100. Tabby 1,000 includes 500.00 of INV - TO_11000196 paid earlier by the tester. Mada shows 500.00 on screen and 499.997 in the database (display rounding, payment not from this test).</p>"
$b += Fig 'G_CashTab_ui_1_totals'; $b += Fig 'G_CashTab_ui_2_payment_methods_table'
$b += "<p style=`"margin:10px 0 2px 0;`"><b>Database screenshots (SSMS)</b>: queries run from US-2469-Manual-Payment-Methods.sql in SSMS; the red box marks the rows of this line.</p>"; $b += Fig 'G_CashTab_db_Q4'
$b += DbBlock 'Q4' 'received per method, 2026-12-08, branch Alshellah' (DbTable $q4 @('PaymentMethodName','Received','PaymentLines') { $true })

# ---------- 5. summary box ----------
$head = @"
<div style="border:2px solid #0078d4;padding:10px;margin-bottom:14px;background:#f3f9fd;">
<h2 style="margin:0 0 6px 0;">QA Summary: Story 2469, myShop POS - Add a new payment method (Manual)</h2>
<b>1. Execution info</b>
<table style="border-collapse:collapse;">
<tr><td $tdh>Story</td><td $td><a href="$u/2469">2469</a> (state Resolved)</td></tr>
<tr><td $tdh>Build</td><td $td>MAC1 $Build (build 917, System &amp; Devices &gt; About), Portal / API / DB 2026.12.08.3</td></tr>
<tr><td $tdh>Date</td><td $td>08/12/2026, 14:27 to 14:52</td></tr>
<tr><td $tdh>Tester</td><td $td>Mohammad Al Shellah</td></tr>
<tr><td $tdh>Environment</td><td $td>QA - Company, branch Alshellah, terminal TO_11; customer Mohammad Alshellah; vehicle 1111AAA (BMW M5), Bay QA_INT; service Car Wash 100.00</td></tr>
<tr><td $tdh>Test cases</td><td $td>Plan 1882 "MAC1 - POS", suite 2482: 30 cases TC-PM-001 to TC-PM-030 (work items 2485 to 2514)</td></tr>
<tr><td $tdh>Test Runs</td><td $td><a href="https://devops2.minerets.com/DefaultCollection/Shop/_TestManagement/Runs?_a=runCharts&amp;runId=85">Run 85</a>: the check of 08/12/2026 (14:27 to 14:52) mapped to the test cases (14 Passed, 2 Failed, 14 Not run).<br><a href="https://devops2.minerets.com/DefaultCollection/Shop/_TestManagement/Runs?_a=runCharts&amp;runId=86">Run 86</a>: the 14 cases not run, executed 08/12/2026 16:15 to 17:35 (13 Passed, 1 Not run). UI and SSMS screenshots on each result.</td></tr>
<tr><td $tdh>Type of check</td><td $td>Quick check first (5 invoices), test cases written afterwards. A case is Passed or Failed only when it was done as written; cases done only in part are Not run, with what was covered in the note.</td></tr>
<tr><td $tdh>Database</td><td $td>SalInvoice, SalInvoiceReceiptInvoice, SalInvoiceReceipt, SalInvoiceReceiptPayment (PaymentMethodID, PaymentAmount, PaymentInfoJson), GenLkpPaymentMethod. Queries Q1 to Q7 in US-2469-Manual-Payment-Methods.sql, executed in SSMS (screenshots under each line) and as text tables</td></tr>
</table>
<br><b>2. Results (latest of Run 85 and Run 86, 30 cases)</b>
<table style="border-collapse:collapse;">
<tr><td $th>Group</td><td $th>Cases</td><td $th>Passed</td><td $th>Failed</td><td $th>Not run</td></tr>
$(foreach ($grp in @(@('A. Payment methods list', 1, 4), @('B. Fields per method', 5, 10), @('C. Pay with each method', 11, 17), @('D. Validation', 18, 22), @('E. Split and remove', 23, 25), @('F. Integration', 26, 30))) {
  $ks = @($grp[1]..$grp[2] | % { 'TC-PM-{0:d3}' -f $_ }); $cnt = { param($o) @($ks | ? { $tcRes[$_][0] -eq $o }).Count }
  "<tr><td $td>$($grp[0])</td><td $td>$($ks.Count)</td><td $td>$(& $cnt 'Passed')</td><td $td>$(& $cnt 'Failed')</td><td $td>$(& $cnt 'Not run')</td></tr>" })
<tr style="background:#eef2f7;font-weight:bold;"><td $td>Total</td><td $td>30</td><td $td>$(@($tcRes.Keys | ? { $tcRes[$_][0] -eq 'Passed' }).Count)</td><td $td>$(@($tcRes.Keys | ? { $tcRes[$_][0] -eq 'Failed' }).Count)</td><td $td>$(@($tcRes.Keys | ? { $tcRes[$_][0] -eq 'Not run' }).Count)</td></tr>
</table>
<p>Invoices: run 85 INV - TO_11000197 to 201; run 86 INV - TO_11000202 to 211 and return RTN - TO_11000028 (queries Q8 to Q10).</p>
<br><b>3. Findings (bugs opened on DevOps 08/12/2026, assigned to Haitham Tarakhan)</b>
<table style="border-collapse:collapse;">
<tr><td $th>Bug</td><td $th>Finding</td><td $th>Severity</td></tr>
<tr><td $td>3.1 <a href="$u/2483">Bug 2483</a> (TC-PM-002 Failed)</td><td $td>Tabby, Tamara, Tasheel and stc Qitaf show no icon on the Payment screen; the story asks for the methods "with their icons" (MISPay and Al Rajhi Mokafaa have icons).</td><td $td><b style="color:#b06000;">Medium</b></td></tr>
<tr><td $td>3.2 <a href="$u/2484">Bug 2484</a> (TC-PM-020 Failed)</td><td $td>Holder Mobile Number has no format check: "abcd" (INV - TO_11000198) and "5" (INV - TO_11000196) were accepted and saved.</td><td $td><b style="color:#b06000;">Medium</b></td></tr>
</table>
<br><b>4. Notes and questions</b>
<table style="border-collapse:collapse;">
<tr><td $td>4.1</td><td $td>Al Rajhi Mokafaa is on a third row of the methods grid and is visible only after scrolling. Is that acceptable?</td></tr>
<tr><td $td>4.2</td><td $td>PaymentInfoJson keeps only the fields that were filled; empty optional fields are not saved. Redeemed Points is saved as text ("7000"), not as a number. Cash lines save {}.</td></tr>
<tr><td $td>4.3</td><td $td>Earlier payment (13:50, not part of this check): Mada line of 499.997 with PaymentInfoJson {"CardType":"Tabby"}. To be explained.</td></tr>
<tr><td $td>4.5</td><td $td>Holder Email is validated ("Please enter a valid email address."), while Holder Mobile Number is not (Bug 2484). Answers part of question PM-2.</td></tr>
<tr><td $td>4.6</td><td $td>Outside this story (bug drafts on the QA dashboard, not on DevOps): closing Share Options after a payment with X or the back arrow shows "Shared successfully via email" (invoices of WO-TO_11000313 to 322 were e-mailed to the test customer); and the dashboard stayed on Loading after that panel twice, MAC1 had to be restarted.</td></tr>
<tr><td $td>4.4</td><td $td>Business questions open on the QA dashboard: PM-1 mobile format, PM-2 email format, PM-3 Redeemed Points 0 / negative / maximum, PM-4 maximum field length, PM-5 amount above the remaining, PM-6 method details on the printed invoice, PM-7 Close Day and Portal reports.</td></tr>
</table>
<br><b>5. Not run yet</b>
<table style="border-collapse:collapse;">
<tr><td $th>Test case</td><td $th>What is missing</td></tr>
$(foreach ($k in @($tcRes.Keys | ? { $tcRes[$_][0] -eq 'Not run' })) { "<tr><td $td><a href=`"$u/$($tcIds.$k)`">$k</a></td><td $td>$(& $H $tcRes[$k][1])</td></tr>" })
</table>
<br><b>Recommendation:</b> <span style="background:#fef3e0;color:#b06000;padding:2px 6px;font-weight:bold;">Failed (2 bugs open)</span>. 27 of 30 cases passed: all six methods save their details correctly, validations work, split payments, removal, Cash tab, Executive Summary and the Cash-only refund behave as expected. Not ready to close until Bugs 2483 (icons) and 2484 (mobile format) are fixed and retested; TC-PM-030 (offline) is left for the tester.
<br><br><b>6. Details per story line</b> (each line: its test cases with the Run 85 result, what was tested per field, screenshots, database rows)
</div>
"@
$html = $head + $b
"figures: $figNo, length: $($html.Length)"
$html | Out-File -Encoding utf8 (Join-Path $PSScriptRoot 'Task2479_description_preview.html')
if ($Apply) {
  $r = Invoke-RestMethod -UseDefaultCredentials -Method Patch -Uri "$base/_apis/wit/workitems/2479?api-version=5.0" -ContentType 'application/json-patch+json' -Body ([Text.Encoding]::UTF8.GetBytes((ConvertTo-Json -Depth 4 @(@{ op = 'replace'; path = '/fields/System.Description'; value = $html }))))
  "task 2479 rev $($r.rev)" }
