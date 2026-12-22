# Bug drafts e-20261221-011 (full card number saved) and e-20261221-007 (sticker without service name and mileage).
# Uploads screenshots to the attachment store only (no work item) and writes Run91_bug_drafts_card_sticker.json.
# MAIN RULE: nothing here saves a Bug; the user reviews and presses Save.
$ErrorActionPreference = 'Stop'
$base = "https://devops2.minerets.com/DefaultCollection/Shop"
$root = Split-Path (Split-Path (Split-Path $PSScriptRoot))
$dir = Join-Path $root 'QA-Database-Reference\Screenshots\Regression-Run91-1.2.606\bug-drafts'
function Img($file, $label) {
  $url = (Invoke-RestMethod -UseDefaultCredentials -Method Post -Uri "$base/_apis/wit/attachments?fileName=$file&api-version=5.0" -ContentType 'application/octet-stream' -Body ([IO.File]::ReadAllBytes((Join-Path $dir $file)))).url
  "<li><b>$label</b><br><img src=`"$url`" alt=Image style=`"max-width:100%;`"><br><br></li>" }
$td = 'style="border:1px solid #999;padding:4px 8px;"'; $th = 'style="border:1px solid #999;padding:4px 8px;background:#eef2f6;"'
function Table($head, $rows) {
  "<table style=`"border-collapse:collapse;`"><tr>" + (($head | % { "<th $th>$_</th>" }) -join '') + "</tr>" +
  (($rows | % { "<tr>" + (($_ | % { "<td $td>$_</td>" }) -join '') + "</tr>" }) -join '') + "</table>" }

$card = @"
<div><b>Summary:</b> When a customer pays by Credit Card, MAC1 saves the full 16-digit card number in the database. Only the last 4 digits should be saved, as it was on build 1.2.584.</div><div><br></div>
<div><b>Steps:</b></div><ol><li>Open a Work Order with a total of 197.75 and press Payment.</li><li>Pay 100.00 by Cash.</li><li>Select Credit Card, Type Visa, Credit Number 4111111111111111 (test card), Transaction Number TX-RUN91-01, amount 97.75.</li><li>Press Confirm Payment. The invoice INV - TO_11000372 is created.</li><li>In the database, read CardNumber in SalInvoiceReceiptPayment.PaymentInfoJson for this invoice.</li></ol>
<div><br></div>
$(Table @('Build', 'Card number typed', 'CardNumber saved in the database', 'Result') @(
  @('1.2.606 (22/12/2026), INV - TO_11000372', '4111111111111111', '<b>4111111111111111</b>', 'Wrong: full number'),
  @('1.2.584 (10/12/2026), INV - TO_11000224', '4111222233334444', '**** **** **** 4444', 'Correct: last 4 digits only')))
<div><br></div><div><b>Actual result:</b> All 16 digits are saved as plain text.</div>
<div><b>Expected result:</b> Only the last 4 digits are saved: **** **** **** 1111.</div>
<div><br></div><div><b>Impact:</b> Anyone who can read the database can see customers' full card numbers.</div>
<div><b>Note:</b> The payment line on the screen was masked correctly (**** **** **** 1111) in the same test on 21/12/2026, build 1.2.606 (INV - TO_11000367). The problem is in the saved value.</div><div><br></div>
<div><b>Environment:</b> MAC1 1.2.606, QA - Company, branch Alshellah, terminal TO_11. Found in regression, test case TC-WO-043.</div><div><br></div>
<div><b>Screenshots:</b></div><ul>
$(Img 'BUG3_1_payment_card_number.png' '1. Payment screen: test card number entered')
$(Img 'BUG3_2_db_full_card_number.png' '2. Database on 1.2.606: the full card number is saved (wrong)')
$(Img 'BUG3_3_db_masked_on_1.2.584.png' '3. Database on 1.2.584: only the last 4 digits were saved (correct)')
</ul>
"@
$sticker = @"
<div><b>Summary:</b> The service reminder sticker (template "Work Order Sticker") is printed without the service name, and "Current mileage" has no value. Both values exist on the Work Order.</div><div><br></div>
<div><b>Steps:</b></div><ol><li>Open a Work Order for vehicle 5281DRB with mileage 120,000 (WO - TO_11000512).</li><li>Add the service QA_SST Oil Change Service.</li><li>Open the Work Order menu &gt; Other Actions &gt; Service Reminder Stickers.</li><li>Select the service and check the preview. The template is "Work Order Sticker".</li><li>Press Print 1 sticker and check the printed sticker.</li></ol>
<div><br></div>
$(Table @('Sticker field', 'Actual', 'Expected') @(
  @('Service name', '<b>Missing</b>', 'QA_SST Oil Change Service'),
  @('Current mileage', '<b>Label only, no value</b>', '120,000'),
  @('Next mileage', '125,000', '125,000 (correct)'),
  @('Next date', '21/06/2027', '21/06/2027 (correct)')))
<div><br></div><div><b>Expected result:</b> Each sticker shows Service Name, Current Mileage, Next Mileage and Next Date (Story 1624, section 9).</div>
<div><br></div><div><b>Impact:</b> The customer cannot see which service the reminder is for, or the mileage at which it was done.</div>
<div><b>Note:</b> On build 1.2.554 (02/12/2026) the other template, "Service Reminder Sticker", showed both values correctly (screenshot 3). In this test only "Work Order Sticker" was available. The cause is not confirmed: please check the fields of this template and why the other one is not offered.</div><div><br></div>
<div><b>Environment:</b> MAC1 1.2.606, QA - Company, branch Alshellah, 21/12/2026. Printed with Microsoft Print to PDF because the sticker printer was not connected; the preview shows the same problem. Found in regression, test case TC-SST-013.</div><div><br></div>
<div><b>Screenshots:</b></div><ul>
$(Img 'BUG4_1_sticker_screen_preview.png' '1. Sticker screen: the values are known, but the preview does not show them')
$(Img 'BUG4_2_printed_sticker.png' '2. Printed sticker: service name and current mileage are missing')
$(Img 'BUG4_3_correct_sticker_1.2.554.png' '3. Earlier build 1.2.554, template "Service Reminder Sticker": both values are shown (correct)')
</ul>
"@
function Draft($key, $title, $repro, $sev, $screen) { [ordered]@{ key = $key; fields = [ordered]@{ 'System.Title' = $title; 'Microsoft.VSTS.TCM.ReproSteps' = $repro
  'Microsoft.VSTS.Common.Severity' = $sev; 'Custom.IssueType' = 'Incorrect Functionality'; 'Custom.QABugType' = 'Happy Scenario'; 'Custom.ScreenName' = $screen; 'Microsoft.VSTS.Build.FoundIn' = '1.2.606' } } }
$list = @((Draft 'e-20261221-011' 'MAC1 - Payment - Credit Card | Full card number is saved in the database instead of the last 4 digits only' $card '2 - High' 'Payment'),
  (Draft 'e-20261221-007' 'MAC1 - Service Reminder Sticker | Sticker is printed without the service name and the current mileage value' $sticker '3 - Medium' 'Workorder / Service Reminder Stickers'))
ConvertTo-Json -InputObject $list -Depth 5 | Set-Content -Encoding utf8 (Join-Path $PSScriptRoot 'Run91_bug_drafts_card_sticker.json')
"drafts: $($list.Count); chars: $($card.Length), $($sticker.Length)"
