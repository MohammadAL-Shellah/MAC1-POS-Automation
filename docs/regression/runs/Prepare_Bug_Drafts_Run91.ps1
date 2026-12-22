# Regression Run 91 (build 1.2.606, 22/12/2026): prepares the four new bug drafts e-20261222-004 to 007 as UNSAVED
# new-bug forms. It uploads the annotated screenshots to the DevOps attachment store (no work item is created), builds
# the repro steps and fields, and writes them to Run91_bug_drafts.json for Open_Bug_Drafts_Run91.mjs.
# MAIN RULE (CLAUDE.md): nothing here saves a Bug. The user reviews each form and presses Save.
$ErrorActionPreference = 'Stop'
$base = "https://devops2.minerets.com/DefaultCollection/Shop"
$root = Split-Path (Split-Path (Split-Path $PSScriptRoot))
$ann = Join-Path $root 'QA-Database-Reference\Screenshots\Regression-Run91-1.2.606\annotated'
$H = { param($s) [System.Net.WebUtility]::HtmlEncode([string]$s) }
function Img($file, $label) {
  $p = Join-Path $ann $file
  $url = (Invoke-RestMethod -UseDefaultCredentials -Method Post -Uri "$base/_apis/wit/attachments?fileName=$file&api-version=5.0" -ContentType 'application/octet-stream' -Body ([IO.File]::ReadAllBytes($p))).url
  "<li><b>$(& $H $label)</b><br><img src=`"$url`" alt=Image style=`"max-width:100%;`"><br><br></li>" }
$env = "<div><b>Environment:</b> MAC1 1.2.606 (build 946), Portal / API / DB 2026.12.21.2, QA - Company, branch Alshellah, terminal TO_11, 22/12/2026. Regression Test Run 91. Database checks: US-214-POS-Dashboard.sql section R.</div>"
function Body($case, $steps, $actual, $expected, $imgs) {
  "<div><b>Test case:</b> $(& $H $case)</div><div><br></div><div><b>Steps:</b></div><ol>" + (($steps | ForEach-Object { "<li>$(& $H $_)</li>" }) -join '') + "</ol>" +
  "<div><b>Actual result:</b> $(& $H $actual)</div><div><b>Expected result:</b> $(& $H $expected)</div><div><br></div>$env<div><br></div><ul>" +
  (($imgs | ForEach-Object { Img $_[0] $_[1] }) -join '') + "</ul>" }

$drafts = @(
  @{ Key = 'e-20261222-004'; Title = 'Portal - Bay | A new bay cannot be saved: "FK_AutBay_GenBranch must not be empty" and the form has no branch field'
     Severity = '2 - High'; IssueType = 'Incorrect Functionality'; QABugType = 'Happy Scenario'; Screen = 'Portal AutBay'
     Repro = Body 'TC-BAY-005, TC-BAY-007 (Test Plan 2115)' @('Portal > Automotive > Bay (AutBay) > New.', 'BayName "Bay - QA_R91_CAP1", Bay Type "Default", Maximum Vehicle Capacity 1 (also tried 0).', 'Press Submit.') `
       'A red message "FK_AutBay_GenBranch must not be empty" is shown and the bay is not saved (no row in AutBay, query R48). The form has only BayName, Bay Type, Document Status, Document Code and Maximum Vehicle Capacity, so the branch cannot be chosen. MAC1 has no Define Bay screen, so no new bay can be created at all.' `
       'The bay is saved for the current branch (or the branch can be chosen) and is offered on the MAC1 Add Bay step.' `
       @(@('TC-BAY-005_ui_1_bay_cap1_after_submit_annotated.png', 'Portal AutBay form after Submit: FK_AutBay_GenBranch must not be empty'), @('TC-BAY-005_db_R48_bays_today_annotated.png', 'SSMS R48: no bay saved on 22/12/2026')) }
  @{ Key = 'e-20261222-005'; Title = 'MAC1 - Reports - End of Day | Expected Cash and Difference differ from the closed day, and days not closed are shown as closed'
     Severity = '2 - High'; IssueType = 'Incorrect Functionality'; QABugType = 'Happy Scenario'; Screen = 'Reports > Cash Management > End of Day'
     Repro = Body 'TC-RPE-011 (Test Plan 2115)' @('Close working day 13/11/2026 with the sign-in user; Counted Payment cash 406.50, deposit 406.50 (Z report shows the close at 22/12/2026 1:26 AM).', 'MAC1 > Reports > Cash Management > End of Day.', 'From Date 13/11/2026, To Date 22/12/2026, Generate Report.') `
       'Day 13/11 shows Expected Cash 521.50, Actual Cash 406.50, Difference -115.00, while the day stores CloseSystemCashAmount = CloseActualCashAmount = 406.50 (SalWorkingDay, query R53). Days that are not closed (IsClosed = 0, e.g. 22/11/2026) are listed with Status Submitted, Closed By m.alshellah, Closing At equal to Open At, Actual 0.00 and Difference = minus Expected. Open At is shown in 12-hour form without AM/PM (opened 7:58 PM, shown 07:58:01).' `
       'Expected, Actual and Difference equal the values of the closed day (406.50, 406.50, 0.00); days that are not closed are not shown as closed; times show AM/PM or 24-hour form.' `
       @(@('TC-RPE-011_ui_3_from_13-11_closed_day_annotated.png', 'End of Day report, day 13/11: Expected 521.50, Difference -115.00'), @('TC-RPE-011_db_R53_working_days_annotated.png', 'SSMS R53: day 13/11 system cash 406.50 = counted 406.50; day 22/11 IsClosed false with CloseDate = OpenDate'), @('TC-CD-025_ui_6_z_report_annotated.png', 'Z report of the close: opened 7:58 PM, closed 1:26 AM'), @('TC-RPE-011_ui_2_default_range_annotated.png', 'Day 22/11 (not closed) listed as Submitted, Closed By m.alshellah, Actual 0.00')) }
  @{ Key = 'e-20261222-006'; Title = 'MAC1 - Items - Service Package | A Labor & Item (fixed) package is saved without any item'
     Severity = '3 - Medium'; IssueType = 'Incorrect Functionality'; QABugType = 'Other'; Screen = 'My items > New item > Service package'
     Repro = Body 'TC-IFSP-013 (Test Plan 2115)' @('MAC1 > My items > New item > Service package.', 'Name "QA Run91 Pkg LI", Group "Service Package Group - 01", Unit Each, Service pricing type "Labor & Item (fixed)", 15% Tax Procedure, Selling Price 150.00.', 'Add Related Services: Car Wash, and do not add any item.', 'Press Create.') `
       'Create is enabled and the package is created ("Item created", TO_11000022). The Item Details of the package then shows 149.99 next to the selling price 150.00.' `
       'A Labor & Item package is not created while a related service has no item; the price shows 150.00.' `
       @(@('TC-IFSP-013_ui_1_service_without_item_price150_annotated.png', 'Labor & Item package with Car Wash and no item: Create enabled'), @('TC-IFSP-013_ui_2_create_without_item_annotated.png', 'Item created: QA Run91 Pkg LI')) }
  @{ Key = 'e-20261222-007'; Title = 'MAC1 - Workorder | Service packages created in MAC1 are not offered in the Work Order catalog'
     Severity = '2 - High'; IssueType = 'Incorrect Functionality'; QABugType = 'Happy Scenario'; Screen = 'Workorder catalog'
     Repro = Body 'TC-IFSP-012, TC-IFSP-013, TC-IFSP-014 (Test Plan 2115)' @('MAC1 > My items > New item > Service package: create QA Run91 Pkg Labor (Labor Only, TO_11000020) and QA Run91 Pkg LI2 (Labor & Item, TO_11000023, Car Wash with two items, 200.00).', 'System & Devices > Sync.', 'Open a Work Order on 5281DRB; search "Pkg" and open the Service Package Group chip.') `
       'The packages made in MAC1 are not found by the search and the Service Package Group shows only Package 1 (SP - 00001, made in the Portal). The packages exist in InvItem with status 2 (query R56). The MAC1 service package form has no "Apply to all business categories" switch (the product and service forms have it), which may be the cause.' `
       'A service package created in MAC1 is offered in the Work Order catalog with its price and can be sold.' `
       @(@('TC-IFSP-013_ui_6_wo_package_group_after_sync_annotated.png', 'WO catalog, Service Package Group after Sync: only Package 1'), @('TC-IFSP-012_ui_5_package_not_in_catalog_annotated.png', 'WO catalog search: the MAC1 package is not found'), @('TC-IFSP-013_db_R56_packages_annotated.png', 'SSMS R56: the MAC1 packages exist with status 2')) }
)
$out = foreach ($d in $drafts) { [ordered]@{ key = $d.Key; fields = [ordered]@{ 'System.Title' = $d.Title; 'Microsoft.VSTS.TCM.ReproSteps' = $d.Repro; 'Microsoft.VSTS.Common.Severity' = $d.Severity; 'Custom.IssueType' = $d.IssueType; 'Custom.QABugType' = $d.QABugType; 'Custom.ScreenName' = $d.Screen } } }
$out | ConvertTo-Json -Depth 5 | Set-Content -Encoding utf8 (Join-Path $PSScriptRoot 'Run91_bug_drafts.json')
foreach ($d in $out) { "{0}: {1} ({2} chars of repro)" -f $d.key, $d.fields.'System.Title', $d.fields.'Microsoft.VSTS.TCM.ReproSteps'.Length }
