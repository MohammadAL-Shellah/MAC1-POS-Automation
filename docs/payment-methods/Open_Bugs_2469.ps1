# Story 2469 (manual payment methods): opens the two bugs found on 2026-12-08 (build 1.2.577) under the story,
# assigned to the story developer, with annotated screenshots inline and the raw originals attached.
# Run without -Apply for a dry run (prints the fields). Requested by the user on 2026-12-08.
param([switch]$Apply)
$ErrorActionPreference = 'Stop'
$base = "https://devops2.minerets.com/DefaultCollection/Shop"
$root = Split-Path (Split-Path $PSScriptRoot)
$shots = Join-Path $root 'QA-Database-Reference\Screenshots\US-2469-Manual-Payment-Methods'
$ann = Join-Path $shots 'annotated'
$H = { param($s) [System.Net.WebUtility]::HtmlEncode([string]$s) }

function Upload($path, $name) {
  if (-not $Apply) { return 'about:blank' }
  (Invoke-RestMethod -UseDefaultCredentials -Method Post -Uri "$base/_apis/wit/attachments?fileName=$name&api-version=5.0" -ContentType 'application/octet-stream' -Body ([IO.File]::ReadAllBytes($path))).url }
function Img($file, $label) {
  $p = Join-Path $ann $file; $url = Upload $p $file
  "<li><b>$(& $H $label)</b><br><img src=`"$url`" alt=Image style=`"max-width:100%;`"><br><br></li>" }

$env = "<div><b>Environment:</b> MAC1 1.2.577 (build 917), Portal / API / DB 2026.12.08.3, QA - Company, branch Alshellah, terminal TO_11, 08/12/2026. Evidence and database checks: QA Task 2479.</div>"
$green = 'background-color:rgb(128, 255, 128);'
$bq = 'margin:0px 0px 0px 40px;border:none;'

$bugs = @(
  @{ Key = 'e-20261208-005'
     Title = 'MAC1 - Payment | Tabby, Tamara, Tasheel and stc Qitaf payment methods are displayed without icons'
     Severity = '3 - Medium'; IssueType = 'Cosmetic'; QABugType = 'Happy Scenario'; Screen = 'Payment'
     Repro = @"
<div><span style="$green"><b>Based on the user story:&nbsp;</b></span></div>
<blockquote style="$bq"><div>Add below payment method with their icons: [Manual / No integration]</div><div>Tabby, Tamara, MISPay, stc Qitaf, Al Rajhi Mokafaa, Tasheel</div></blockquote>
<div><br></div>
<div><b>Steps:</b></div>
<ol><li>MAC1 &gt; Workorder, select a vehicle (1111AAA), add a service (Car Wash).</li><li>Press Payment.</li><li>Look at the payment method cards (scroll the grid to see the third row).</li></ol>
<div><b>Actual result:</b> Tabby, Tamara, Tasheel and stc Qitaf show the name only, with no icon. MISPay and Al Rajhi Mokafaa show their icons.</div>
<div><b>Expected result:</b> Every new payment method shows its icon, as the story asks.</div>
<div><br></div>
$env
<div><br></div>
<ul>
__IMG1__
__IMG2__
</ul>
"@
     Images = @(@('L0_ui_1_payment_methods_icons_annotated.jpg', 'Payment screen: Tabby, Tamara, Tasheel and stc Qitaf without icon (red boxes)'),
                @('L0_ui_2_mokafaa_after_scroll_annotated.jpg', 'After scrolling: MISPay and Al Rajhi Mokafaa with icons'))
     Raw = @('L0_ui_1_payment_methods_icons.png', 'L0_ui_2_mokafaa_after_scroll.png') }
  @{ Key = 'e-20261208-006'
     Title = 'MAC1 - Payment - New Payment Methods | Holder Mobile Number accepts letters and a single digit'
     Severity = '3 - Medium'; IssueType = 'Incorrect Functionality'; QABugType = 'Other'; Screen = 'Payment'
     Repro = @"
<div><span style="$green"><b>Based on the user story:&nbsp;</b></span></div>
<blockquote style="$bq"><div>The user can enter below details per each payment method: ... Holder Mobile Number: Required (Tabby, Tamara, MISPay, stc Qitaf, Al Rajhi Mokafaa, Tasheel)</div></blockquote>
<div><br></div>
<div><b>Steps:</b></div>
<ol><li>MAC1 &gt; Workorder, select a vehicle (1111AAA), add a service (Car Wash), press Payment.</li><li>Choose Tamara.</li><li>Holder Name: "Tamara Holder", Holder Mobile Number: "abcd".</li><li>Press Confirm Payment.</li></ol>
<div><b>Actual result:</b> The payment is accepted with "abcd" as the mobile number (invoice INV - TO_11000198). The database saves it as is: SalInvoiceReceiptPayment.PaymentInfoJson = {"HolderName":"Tamara Holder","HolderMobileNumber":"abcd"}. A Tabby payment with mobile "5" was also accepted (INV - TO_11000196). The field only checks that it is not empty.</div>
<div><b>Expected result:</b> Holder Mobile Number accepts a valid mobile number only (digits, valid length) and shows a message otherwise. The exact format is to be confirmed by the business. The same field exists on all six new methods.</div>
<div><br></div>
$env
<div><br></div>
<ul>
__IMG1__
__IMG2__
__IMG3__
</ul>
"@
     Images = @(@('B_Tamara_ui_3_mobile_letters_entered_annotated.jpg', 'Tamara: Holder Mobile Number = "abcd"'),
                @('B_Tamara_ui_4_saved_with_letters_annotated.jpg', 'Payment accepted and saved with "abcd"'),
                @('B_Tamara_db_Q7_annotated.jpg', 'SSMS: HolderMobileNumber saved as "abcd" (query Q7, US-2469-Manual-Payment-Methods.sql)'))
     Raw = @('B_Tamara_ui_3_mobile_letters_entered.png', 'B_Tamara_ui_4_saved_with_letters.png', 'DB_Q7_json_fields_per_line.png') }
)

foreach ($bug in $bugs) {
  $html = $bug.Repro
  for ($i = 0; $i -lt $bug.Images.Count; $i++) { $html = $html.Replace("__IMG$($i + 1)__", (Img $bug.Images[$i][0] $bug.Images[$i][1])) }
  $ops = @(
    @{ op = 'add'; path = '/fields/System.Title'; value = $bug.Title }
    @{ op = 'add'; path = '/fields/System.AreaPath'; value = 'Shop\myShop' }
    @{ op = 'add'; path = '/fields/System.IterationPath'; value = 'Shop' }
    @{ op = 'add'; path = '/fields/System.AssignedTo'; value = 'MINERETS\h.tarakhan' }
    @{ op = 'add'; path = '/fields/Microsoft.VSTS.Common.Priority'; value = 2 }
    @{ op = 'add'; path = '/fields/Microsoft.VSTS.Common.Severity'; value = $bug.Severity }
    @{ op = 'add'; path = '/fields/Microsoft.VSTS.Build.FoundIn'; value = '1.2.577' }
    @{ op = 'add'; path = '/fields/Custom.ScreenName'; value = $bug.Screen }
    @{ op = 'add'; path = '/fields/Custom.IssueType'; value = $bug.IssueType }
    @{ op = 'add'; path = '/fields/Custom.QABugType'; value = $bug.QABugType }
    @{ op = 'add'; path = '/fields/Microsoft.VSTS.TCM.ReproSteps'; value = $html }
    @{ op = 'add'; path = '/relations/-'; value = @{ rel = 'System.LinkTypes.Hierarchy-Reverse'; url = "$base/_apis/wit/workItems/2469" } })
  foreach ($r in $bug.Raw) { $u = Upload (Join-Path $shots $r) "raw_$r"; $ops += @{ op = 'add'; path = '/relations/-'; value = @{ rel = 'AttachedFile'; url = $u; attributes = @{ comment = "Raw original screenshot (unedited), 2026-12-08, build 1.2.577" } } } }
  "{0}  |  {1}  |  {2}  |  {3}  |  images {4}, raw {5}" -f $bug.Key, $bug.Title, $bug.Severity, $bug.QABugType, $bug.Images.Count, $bug.Raw.Count
  if ($Apply) {
    $body = [Text.Encoding]::UTF8.GetBytes((ConvertTo-Json -Depth 6 $ops))
    $w = Invoke-RestMethod -UseDefaultCredentials -Method Post -Uri "$base/_apis/wit/workitems/`$Bug?api-version=5.0" -ContentType 'application/json-patch+json' -Body $body
    "CREATED bug $($w.id) for draft $($bug.Key)" }
}
