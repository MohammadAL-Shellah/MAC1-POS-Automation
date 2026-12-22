# Regression Run 91 (build 1.2.606, 22/12/2026): the two report bug drafts the user asked to open as UNSAVED forms:
# e-20261221-012 Daily Sales Report and e-20261222-005 End of Day report. Uploads the annotated screenshots
# (bug-drafts folder) to the DevOps attachment store only (no work item), writes Run91_bug_drafts_reports.json.
# MAIN RULE (CLAUDE.md): nothing here saves a Bug; the user reviews each form and presses Save.
$ErrorActionPreference = 'Stop'
$base = "https://devops2.minerets.com/DefaultCollection/Shop"
$root = Split-Path (Split-Path (Split-Path $PSScriptRoot))
$dir = Join-Path $root 'QA-Database-Reference\Screenshots\Regression-Run91-1.2.606\bug-drafts'
function Img($file, $label) {
  $url = (Invoke-RestMethod -UseDefaultCredentials -Method Post -Uri "$base/_apis/wit/attachments?fileName=$file&api-version=5.0" -ContentType 'application/octet-stream' -Body ([IO.File]::ReadAllBytes((Join-Path $dir $file)))).url
  "<li><b>$label</b><br><img src=`"$url`" alt=Image style=`"max-width:100%;`"><br><br></li>" }
$td = 'style="border:1px solid #999;padding:4px 8px;"'
$th = 'style="border:1px solid #999;padding:4px 8px;background:#eef2f6;"'
function Table($head, $rows) {
  "<table style=`"border-collapse:collapse;`"><tr>" + (($head | % { "<th $th>$_</th>" }) -join '') + "</tr>" +
  (($rows | % { "<tr>" + (($_ | % { "<td $td>$_</td>" }) -join '') + "</tr>" }) -join '') + "</table>" }
$env = "<div><b>Environment:</b> MAC1 1.2.606 (build 946), Portal / API / DB 2026.12.21.2, QA - Company, branch Alshellah, terminal TO_11, 22/12/2026. Found in Regression Test Run 91.</div>"

$r1 = @"
<div><b>Summary:</b> The Daily Sales Report does not show how each invoice was paid, shows the cost of goods equal to the net sales, and its totals for Returns and Net Receipt are wrong. Sales, discount and VAT are correct.</div><div><br></div>
<div><b>Steps:</b></div><ol><li>MAC1 &gt; Reports &gt; Sales &gt; Daily Sales Report.</li><li>From Date 22/12/2026, To Date 22/12/2026, no other filter.</li><li>Press Generate Report.</li></ol>
<div><b>What the report shows and what it should show:</b></div>
$(Table @('Column', 'Report shows (Actual)', 'Should show (Expected)') @(
  @('Payment Method', 'Empty on every row', 'The method(s) used, e.g. Cash + Tabby'),
  @('Payment Amount', '0.00 on every row', 'The amount paid, e.g. 202.35'),
  @('COGS', 'Equal to Net Sales WO VAT on every row, also for services', 'Cost of the products sold only (services have no cost)'),
  @('Returns (totals)', '2 (the number of returns)', '90.00 (40.00 + 50.00)'),
  @('Net Receipt (totals)', '0.00', '1,950.09 (2,040.09 received - 90.00 refunded)')))
<div><br></div><div><b>Examples from the same day (database, query R61):</b></div>
$(Table @('Invoice', 'Report: Method / Amount / COGS', 'Database: Payment', 'Database: real COGS') @(
  @('INV - TO_11000369', 'empty / 0.00 / 621.74', 'Cash 799.99', '55.00'),
  @('INV - TO_11000370', 'empty / 0.00 / 175.96', 'Cash 52.35 + Tabby 150.00', '30.00'),
  @('INV - TO_11000372', 'empty / 0.00 / 185.00', 'Cash 100.00 + Credit Card 97.75', '55.00'),
  @('INV - TO_11000374', 'empty / 0.00 / 86.96', 'Tasheel 100.00', '0.00'),
  @('INV - TO_11000377', 'empty / 0.00 / 86.96', 'Tamara 100.00', '0.00')))
<div><br></div><div><b>Impact:</b> The report cannot be used to reconcile the day's payments by method or the cost and profit of the day.</div><div><br></div>
$env<div><br></div><div><b>Screenshots:</b></div><ul>
$(Img 'BUG1_1_daily_sales_report_22-12.png' '1. Daily Sales Report 22/12/2026: the four wrong areas in red')
$(Img 'BUG1_2_db_real_payments_cogs.png' '2. Database: the real payment methods, amounts and cost per document')
</ul>
"@

$r2 = @"
<div><b>Summary:</b> The End of Day report shows a cash difference that did not happen for a closed day, and shows working days that are still open as if they were closed.</div><div><br></div>
<div><b>Steps:</b></div><ol><li>Close the working day of 13/11/2026 (Close Day with the sign-in user): counted cash 406.50, deposit 406.50. The Z report confirms the close at 22/12/2026 1:26 AM.</li><li>MAC1 &gt; Reports &gt; Cash Management &gt; End of Day.</li><li>From Date 13/11/2026, To Date 22/12/2026, press Generate Report.</li><li>Look at page 1 (day 13/11) and at a day that is not closed, e.g. 22/11/2026.</li></ol>
<div><b>What the report shows and what it should show:</b></div>
$(Table @('Day / field', 'Report shows (Actual)', 'Should show (Expected)') @(
  @('13/11 Expected Cash', '521.50', '406.50 (the system cash stored when the day was closed)'),
  @('13/11 Actual Cash', '406.50', '406.50'),
  @('13/11 Difference', '-115.00', '0.00 (counted = expected)'),
  @('13/11 Open At', '07:58:01', '7:58 PM (19:58:01); the 12-hour time has no AM/PM'),
  @('22/11 (not closed) Status / Closed By / Closing At', 'Submitted / m.alshellah / 09:45:42 (same as Open At)', 'Shown as open (not closed): no closing user or time'),
  @('22/11 (not closed) Actual / Difference', '0.00 / -845.00', 'No counted cash and no shortage for a day that is not closed')))
<div><br></div><div><b>Database (SalWorkingDay, query R53):</b> day 13/11 CloseSystemCashAmount = 406.50 and CloseActualCashAmount = 406.50. Day 22/11 IsClosed = false, but CloseDate is filled with the opening time and CloseSystemUserID with the opening user.</div><div><br></div>
<div><b>Impact:</b> The cash closing report shows a shortage of 115.00 that did not happen, and open days look closed, so it cannot be used for cash control.</div><div><br></div>
$env<div><br></div><div><b>Screenshots:</b></div><ul>
$(Img 'BUG2_1_end_of_day_13-11_closed_day.png' '1. End of Day report, day 13/11: Expected 521.50 and Difference -115.00; Open At without AM/PM')
$(Img 'BUG2_2_z_report_13-11.png' '2. Z report of the close of 13/11: opened 7:58 PM, closed 22/12 1:26 AM')
$(Img 'BUG2_3_db_working_days.png' '3. Database: day 13/11 system cash 406.50 = counted 406.50; day 22/11 not closed')
$(Img 'BUG2_4_end_of_day_22-11_open_day.png' '4. End of Day report, day 22/11 (not closed) shown as closed')
</ul>
"@

$out = @(
  [ordered]@{ key = 'e-20261221-012'; fields = [ordered]@{ 'System.Title' = 'MAC1 - Reports - Daily Sales Report | Payment Method and Payment Amount are empty, COGS equals Net Sales, Returns and Net Receipt totals are wrong'
      'Microsoft.VSTS.TCM.ReproSteps' = $r1; 'Microsoft.VSTS.Common.Severity' = '2 - High'; 'Custom.IssueType' = 'Incorrect Functionality'; 'Custom.QABugType' = 'Happy Scenario'; 'Custom.ScreenName' = 'Reports > Sales > Daily Sales Report'; 'Microsoft.VSTS.Build.FoundIn' = '1.2.606' } }
  [ordered]@{ key = 'e-20261222-005'; fields = [ordered]@{ 'System.Title' = 'MAC1 - Reports - End of Day | Expected Cash and Difference are wrong for a closed day, and days that are not closed are shown as closed'
      'Microsoft.VSTS.TCM.ReproSteps' = $r2; 'Microsoft.VSTS.Common.Severity' = '2 - High'; 'Custom.IssueType' = 'Incorrect Functionality'; 'Custom.QABugType' = 'Happy Scenario'; 'Custom.ScreenName' = 'Reports > Cash Management > End of Day'; 'Microsoft.VSTS.Build.FoundIn' = '1.2.606' } }
)
$out | ConvertTo-Json -Depth 5 | Set-Content -Encoding utf8 (Join-Path $PSScriptRoot 'Run91_bug_drafts_reports.json')
foreach ($d in $out) { "{0}: {1} chars" -f $d.key, $d.fields.'Microsoft.VSTS.TCM.ReproSteps'.Length }
