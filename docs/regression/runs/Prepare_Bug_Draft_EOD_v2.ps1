# Regression Run 91: second, clearer version of bug draft e-20261222-005 (End of Day report), asked by the user on 22/12/2026
# after the first version mixed the closed day and the open days. Uploads screenshots to the attachment store only (no work
# item) and writes Run91_bug_draft_eod_v2.json. MAIN RULE: nothing here saves a Bug; the user reviews and presses Save.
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

$r = @"
<div><b>Summary:</b> The End of Day report has two problems. (1) For a day that was closed correctly, it shows a cash shortage of 115.00 that did not happen: its Expected Cash is higher than the expected cash MAC1 itself calculated when the day was closed. (2) Working days that are still open are listed as if they were closed.</div>
<div>Note: the closing data in the database is correct (day 13/11 has IsClosed = 1, counted cash = system cash = 406.50). The problem is in the report.</div><div><br></div>
<div><b>Steps:</b></div><ol><li>Close the working day of 13/11/2026 (TO_11000024) with Close Day: opening cash 100.00; MAC1 shows the expected cash 406.50; count 406.50 and deposit 406.50. The Z report confirms the close (22/12/2026 1:26 AM).</li><li>MAC1 &gt; Reports &gt; Cash Management &gt; End of Day.</li><li>From Date 13/11/2026, To Date 22/12/2026, Generate Report.</li><li>Page 1 is day 13/11 (closed). Open also a page of a day that is still open, e.g. 22/11/2026 (TO_11000033).</li></ol>
<div><br></div><div><b>Problem 1: wrong Expected Cash and Difference for the closed day 13/11</b></div>
$(Table @('Figure', 'End of Day report (Actual)', 'Correct value (Expected)', 'Source of the correct value') @(
  @('Opening Balance', '100.00', '100.00', 'Close Day / SalWorkingDay'),
  @('Cash received', 'Cash In 515.00', '400.00', 'Cash payments of the 3 invoices of the day (Cash 400.00, Credit Card 442.50), query R62; no Cash In movement exists on that day (query R63)'),
  @('Cash refunded', 'Cash Out 93.50', '93.50', 'Z report: Total Returned 93.50'),
  @('Expected Cash', '521.50 (100.00 + 515.00 - 93.50)', '406.50 (100.00 + 400.00 - 93.50)', 'Expected cash shown by Close Day and saved as CloseSystemCashAmount = 406.50'),
  @('Actual Cash', '406.50', '406.50', 'Counted at Close Day, CloseActualCashAmount = 406.50'),
  @('Difference', '-115.00', '0.00', 'Counted = expected')))
<div>The 115.00 gap comes from Cash In (515.00 in the report against 400.00 cash really received).</div>
<div><br></div><div><b>Problem 2: days that are still open are shown as closed</b></div>
$(Table @('Day 22/11/2026 (TO_11000033), IsClosed = 0', 'End of Day report (Actual)', 'Expected') @(
  @('Status', 'Submitted', 'Open / not closed'),
  @('Closed By', 'm.alshellah', 'Empty (nobody closed it)'),
  @('Closing At', '09:45:42 (same as Open At)', 'Empty'),
  @('Actual Cash / Difference', '0.00 / -845.00', 'No counted cash and no shortage for a day that is not closed')))
<div>In the database these open days have CloseDate filled with the opening time and CloseSystemUserID with the opening user, while IsClosed = 0; the report seems to use these fields without checking IsClosed.</div>
<div><br></div><div><b>Problem 3 (minor):</b> Open At is shown in 12-hour form without AM/PM: day 13/11 opened at 7:58 PM (19:58:01) and the report shows 07:58:01.</div>
<div><br></div><div><b>Impact:</b> The cash closing report shows a cash shortage that did not happen and makes open days look closed with large shortages, so it cannot be used for cash control.</div><div><br></div>
<div><b>Environment:</b> MAC1 1.2.606 (build 946), Portal / API / DB 2026.12.21.2, QA - Company, branch Alshellah, terminal TO_11, 22/12/2026. Found in Regression Test Run 91 (TC-RPE-011).</div><div><br></div>
<div><b>Screenshots:</b></div><ul>
$(Img 'BUG2_1_end_of_day_13-11_closed_day.png' '1. End of Day report, day 13/11 (closed): Expected 521.50, Actual 406.50, Difference -115.00; Open At without AM/PM')
$(Img 'BUG2_2_z_report_13-11.png' '2. Z report of the close of 13/11: opened 7:58 PM, closed 22/12 1:26 AM')
$(Img 'BUG2_5_db_day_13-11_cash.png' '3. Database: cash received on day 13/11 is 400.00 (Credit Card 442.50 is not cash)')
$(Img 'BUG2_6_db_no_cash_in.png' '4. Database: no Cash In movement on day 13/11 that could explain 515.00')
$(Img 'BUG2_3_db_working_days.png' '5. Database: day 13/11 system cash 406.50 = counted 406.50 (closed correctly); day 22/11 IsClosed = 0 with CloseDate = OpenDate')
$(Img 'BUG2_4_end_of_day_22-11_open_day.png' '6. End of Day report, day 22/11 (still open) shown as closed with Difference -845.00')
</ul>
"@
@([ordered]@{ key = 'e-20261222-005'; fields = [ordered]@{ 'System.Title' = 'MAC1 - Reports - End of Day | Expected Cash is wrong for a closed day (shortage -115.00 that did not happen) and open days are shown as closed'
   'Microsoft.VSTS.TCM.ReproSteps' = $r; 'Microsoft.VSTS.Common.Severity' = '2 - High'; 'Custom.IssueType' = 'Incorrect Functionality'; 'Custom.QABugType' = 'Happy Scenario'; 'Custom.ScreenName' = 'Reports > Cash Management > End of Day'; 'Microsoft.VSTS.Build.FoundIn' = '1.2.606' } }) |
  ConvertTo-Json -Depth 5 | Set-Content -Encoding utf8 (Join-Path $PSScriptRoot 'Run91_bug_draft_eod_v2.json')
"repro chars: $($r.Length)"
