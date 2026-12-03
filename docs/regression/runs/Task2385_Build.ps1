# Builds the QA Task 2385 description for Regression Run 84: summary, then one block per test case
# (link + title, level, status, steps and expected result, actual result, inline screenshots as figures).
param([switch]$Apply)
$ErrorActionPreference = 'Stop'
$base = "https://devops2.minerets.com/DefaultCollection/Shop"; $u = "$base/_workitems/edit"
$root = Split-Path (Split-Path (Split-Path (Split-Path $MyInvocation.MyCommand.Path)))
$ann = Join-Path $root 'QA-Database-Reference\Screenshots\Regression-Run84-1.2.554\annotated'
$rows = Import-Csv (Join-Path $PSScriptRoot 'Run84_results.tsv') -Delimiter "`t"
$H = { param($s) [System.Net.WebUtility]::HtmlEncode([string]$s) }

# level of each case from the suites
$lvl = @{}; foreach ($s in @(@('Smoke', 2181), @('Core', 2182), @('Full', 2183))) {
  (Invoke-RestMethod -UseDefaultCredentials -Uri "$base/_apis/test/plans/2115/suites/$($s[1])/points?api-version=5.0").value | % { $lvl[[string]$_.testCase.id] = $s[0] } }
# titles and steps
$wi = @{}; $ids = @($rows.TCID); for ($i = 0; $i -lt $ids.Count; $i += 100) {
  $chunk = ($ids[$i..([Math]::Min($i + 99, $ids.Count - 1))]) -join ','
  (Invoke-RestMethod -UseDefaultCredentials -Uri "$base/_apis/wit/workitems?ids=$chunk&fields=System.Title,Microsoft.VSTS.TCM.Steps&api-version=5.0").value | % { $wi[[string]$_.id] = $_.fields } }
function Steps($xml) {
  if (-not $xml) { return '' }
  $x = [xml]$xml; $out = '<ol style="margin:2px 0 2px 18px;padding:0;">'
  foreach ($st in $x.steps.step) { $ps = @($st.parameterizedString)
    $a = ($ps[0].'#text' -replace '<[^>]+>', ' ' -replace '&nbsp;', ' ' -replace '\s+', ' ').Trim(); $a = [System.Net.WebUtility]::HtmlDecode($a)
    $e = if ($ps.Count -gt 1) { ([System.Net.WebUtility]::HtmlDecode(($ps[1].'#text' -replace '<[^>]+>', ' ' -replace '&nbsp;', ' ' -replace '\s+', ' '))).Trim() } else { '' }
    $out += "<li>$(& $H $a)" + $(if ($e) { "<br><span style=`"color:#137333;`"><b>Expected:</b> $(& $H $e)</span>" } else { '' }) + "</li>" }
  $out + '</ol>' }

$st = @{ 'Passed' = @('#107c10', 'Pass'); 'Failed' = @('#c5221f', 'Fail'); 'Blocked' = @('#8764b8', 'Blocked'); 'Inconclusive' = @('#b06000', 'Needs Investigation'); 'Pending' = @('#1a56c4', 'Paper check pending'); 'Not run' = @('#5f6368', 'Not run') }
$badge = { param($o) "<span style=`"color:#fff;background:$($st[$o][0]);padding:2px 10px;font-weight:bold;border-radius:3px;`">$($st[$o][1])</span>" }
$td = 'style="padding:4px 8px;border:1px solid #ccc;vertical-align:top;"'; $tdh = 'style="padding:4px 8px;border:1px solid #ccc;vertical-align:top;background:#f1f3f4;font-weight:bold;width:150px;"'

$areas = [ordered]@{
  'Login, Business Day and Sync' = { $_.Case -like 'REG-APP*' }
  'Work Order, Payment, Invoice, Return and Stock' = { $_.Case -like 'TC-WO*' }
  'Portal and Portal-MAC1 Integration' = { $_.Case -like 'REG-PRT*' -or $_.Case -like 'REG-INT*' }
  'POS Dashboard' = { $_.Case -like 'TC-POS*' }
  'Service Reminder Sticker' = { $_.Case -like 'TC-SST*' }
  'Share Options and Printers' = { $_.Case -like 'TC-SOC*' }
  'Vehicle Advisory (VIS)' = { $_.Case -like 'TC-VIS*' } }

$fig = 0; $body = ''; $sec = 0
foreach ($area in $areas.Keys) { $sec++
  $list = @($rows | ? $areas[$area] | Sort-Object Case)
  $pass = @($list | ? Outcome -eq 'Passed').Count
  $body += "<div style=`"background:#1f3a5f;color:#fff;padding:6px 10px;margin:18px 0 8px 0;font-size:15px;`"><b>6.$sec $(& $H $area)</b> ($($list.Count) cases, $pass passed)</div>"
  foreach ($r in $list) { $f = $wi[[string]$r.TCID]; $title = $f.'System.Title'
    $imgs = @(Get-ChildItem $ann -File -Filter "$($r.Case)_*_annotated.png" -ErrorAction SilentlyContinue | Sort-Object Name)
    $figs = ''
    foreach ($img in $imgs) { $fig++
      $url = if ($Apply) { (Invoke-RestMethod -UseDefaultCredentials -Method Post -Uri "$base/_apis/wit/attachments?fileName=2385_R84_fig$('{0:d3}' -f $fig)_$($img.Name)&api-version=5.0" -ContentType 'application/octet-stream' -Body ([IO.File]::ReadAllBytes($img.FullName))).url } else { 'about:blank' }
      $cap = ($img.BaseName -replace "^$([regex]::Escape($r.Case))_", '' -replace '_annotated$', '' -replace '_', ' ')
      $figs += "<p style=`"margin:6px 0;`"><b>Figure ${fig}: $(& $H $r.Case) - $(& $H $cap)</b><br><img src=`"$url`" style=`"max-width:900px;width:100%;border:1px solid #ccc;`"></p>" }
    if (-not $imgs.Count) { $figs = '<p style="margin:6px 0;color:#5f6368;">No screenshot of its own: evidence is the database query or a screenshot of a related case named in the result.</p>' }
    $body += "<div style=`"border:1px solid #c7d2e0;border-left:6px solid $($st[$r.Outcome][0]);padding:8px 10px;margin:10px 0;background:#fbfcfe;`">"
    $body += "<div style=`"font-size:14px;margin-bottom:6px;`"><a href=`"$u/$($r.TCID)`"><b>$(& $H $title)</b></a> &nbsp; $(& $badge $r.Outcome)</div>"
    $body += "<table style=`"border-collapse:collapse;width:100%;`"><tr><td $tdh>Test Case</td><td $td><a href=`"$u/$($r.TCID)`">$($r.TCID)</a> &nbsp;|&nbsp; Level: <b>$($lvl[[string]$r.TCID])</b> &nbsp;|&nbsp; Build 1.2.554 &nbsp;|&nbsp; 02/12/2026</td></tr>"
    $body += "<tr><td $tdh>Steps and expected result</td><td $td>$(Steps $f.'Microsoft.VSTS.TCM.Steps')</td></tr>"
    $body += "<tr><td $tdh>Actual result</td><td $td>$(& $H $r.Comment)</td></tr>"
    $body += "<tr><td $tdh>Evidence</td><td $td>$($imgs.Count) screenshot(s) below; also on the Test Result in Run 84.</td></tr></table>$figs</div>" } }

$cnt = { param($o) @($rows | ? Outcome -eq $o).Count }
$head = @"
<div style="border:2px solid #0078d4;padding:10px;margin-bottom:14px;background:#f3f9fd;">
<h2 style="margin:0 0 6px 0;">QA Regression Summary: Release Regression Run 84 (MAC1 1.2.554)</h2>
<b>1. Execution info</b>
<table style="border-collapse:collapse;">
<tr><td $tdh>Build</td><td $td>MAC1 1.2.554 (System &amp; Devices &gt; About), Portal / API / DB 2026.12.2.7</td></tr>
<tr><td $tdh>Date</td><td $td>02/12/2026, 16:25 to 21:50</td></tr>
<tr><td $tdh>Tester</td><td $td>Mohammad Al Shellah</td></tr>
<tr><td $tdh>Test Run</td><td $td><a href="https://devops2.minerets.com/DefaultCollection/Shop/_TestManagement/Runs?_a=runCharts&amp;runId=84">Run 84</a>, Test Plan 2115 "Release Regression": Smoke 24 + Core 55 + Full 22 = 101 cases</td></tr>
<tr><td $tdh>Company and branch</td><td $td>QA - Company, branch Alshellah, terminal TO_11, business day TO_11000043</td></tr>
<tr><td $tdh>Data check</td><td $td>Every value cross-checked against the QA database (read only). Queries R3 to R18 in US-214-POS-Dashboard.sql (Section R), R19 to R20 in US-1718-Vehicle-Advisory-VIS.sql</td></tr>
</table>
<br><b>2. Results</b>
<table style="border-collapse:collapse;">
<tr>$(('Level','Cases','Pass','Fail','Blocked','Needs Investigation','Not run','Paper check pending' | % { "<td style=`"padding:4px 8px;border:1px solid #ccc;background:#1f3a5f;color:#fff;font-weight:bold;`">$_</td>" }) -join '')</tr>
<tr><td $td>Smoke</td><td $td>24</td><td $td>21</td><td $td>0</td><td $td>1</td><td $td>0</td><td $td>0</td><td $td>2</td></tr>
<tr><td $td>Core</td><td $td>55</td><td $td>42</td><td $td>3</td><td $td>7</td><td $td>2</td><td $td>0</td><td $td>1</td></tr>
<tr><td $td>Full</td><td $td>22</td><td $td>13</td><td $td>0</td><td $td>0</td><td $td>3</td><td $td>5</td><td $td>1</td></tr>
<tr style="background:#eef2f7;font-weight:bold;"><td $td>Total</td><td $td>101</td><td $td>$(& $cnt 'Passed')</td><td $td>$(& $cnt 'Failed')</td><td $td>$(& $cnt 'Blocked')</td><td $td>$(& $cnt 'Inconclusive')</td><td $td>$(& $cnt 'Not run')</td><td $td>$(& $cnt 'Pending')</td></tr>
</table>
<p><b>Status colours:</b> $(& $badge 'Passed') screen, expected result and database match &nbsp; $(& $badge 'Failed') confirmed difference &nbsp; $(& $badge 'Blocked') could not be completed &nbsp; $(& $badge 'Inconclusive') waiting for an answer &nbsp; $(& $badge 'Pending') printed paper to be checked &nbsp; $(& $badge 'Not run') not executed (reason given)</p>
<b>3. Failed cases</b>
<table style="border-collapse:collapse;">
<tr><td $td><a href="$u/1904">TC-POS-019</a>, <a href="$u/1968">TC-POS-063</a></td><td $td>Inventory shows Negative 0; the database has 25 negative item and store rows (rows of Branch - 2 are missing).</td></tr>
<tr><td $td><a href="$u/2012">TC-SST-034</a></td><td $td>Work Order without mileage: the sticker screen asks for the mileage but gives no place to enter it.</td></tr>
</table>
<br><b>4. New findings (bug drafts, not opened on DevOps yet)</b>
<table style="border-collapse:collapse;">
<tr><td $td>4.1</td><td $td>After payment, closing Share Options with X shows the paid Work Order as an open cart that accepts a second payment on screen (no second invoice saved).</td><td $td><b style="color:#c5221f;">High</b></td></tr>
<tr><td $td>4.2</td><td $td>Customer price list is lost after deleting another Work Order tab; new lines take the branch price.</td><td $td><b style="color:#c5221f;">High</b></td></tr>
<tr><td $td>4.3</td><td $td>Overview stayed on Loading after printing an invoice; the app had to be restarted (seen once).</td><td $td><b style="color:#c5221f;">High</b></td></tr>
<tr><td $td>4.4</td><td $td>Paying the shown total leaves 0.002 due; Confirm Payment must be pressed again (seen twice).</td><td $td><b style="color:#b06000;">Medium</b></td></tr>
<tr><td $td>4.5</td><td $td>Add a new vehicle: Create does nothing and shows no message when Engine is empty.</td><td $td><b style="color:#b06000;">Medium</b></td></tr>
<tr><td $td>4.6</td><td $td>Discount shown as 8.70 (net) and Sub-total 86.96; the cases expect 10.00 and 78.26 (business question).</td><td $td><b style="color:#1a56c4;">Question</b></td></tr>
</table>
<br><b>5. Open points</b>
<table style="border-collapse:collapse;">
<tr><td $td>5.1</td><td $td>Admin PIN needed for Close Day (day TO_11000043 still open, WO TO_11000273 pending): REG-APP-002, TC-WO-063, TC-POS-075.</td></tr>
<tr><td $td>5.2</td><td $td>Check the printed stickers on POS-80C and whether stickers print automatically after the invoice: TC-SST-013, 037, 038, 041.</td></tr>
<tr><td $td>5.3</td><td $td>A user with Work Order access but without the sticker permission is needed: TC-SST-051.</td></tr>
<tr><td $td>5.4</td><td $td>Inventory Value does not move by the item cost (open question e-20261130-055): TC-POS-029.</td></tr>
</table>
<br><b>Recommendation:</b> <span style="background:#fef3e0;color:#b06000;padding:2px 6px;font-weight:bold;">Go with conditions</span>. The daily flows work and match the database; decide on findings 4.1 to 4.3 before release.
<br><br><b>6. Test cases</b> (each case: link and title, status, steps with expected result, actual result and its screenshots)
</div>
"@
$html = $head + $body
"cases: $($rows.Count), figures: $fig, length: $($html.Length)"
if ($Apply) {
  $r = Invoke-RestMethod -UseDefaultCredentials -Method Patch -Uri "$base/_apis/wit/workitems/2385?api-version=5.0" -ContentType 'application/json-patch+json' -Body ([Text.Encoding]::UTF8.GetBytes((ConvertTo-Json -Depth 4 @(@{ op = 'replace'; path = '/fields/System.Description'; value = $html }))))
  "task 2385 rev $($r.rev)" }
