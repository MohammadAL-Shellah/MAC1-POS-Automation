# 2026-12-10, approved by the user: Credit Card scope change of story 2469 (rev 14 and 15).
# 1. Edit 16 existing test cases (10 that named Mada, Visa or Master, 6 TC-PM cases whose scope changed).
# 2. Upload TC-PM-031 to 038 to plan 1882 suite 2482.
# 3. Add TC-PM-002 (2486) and TC-PM-020 (2504) to the Core regression suite 2182.
# Backup of the previous fields: DevOps_TestCases_backup_before_2026-12-10.json. Run without -Apply for a dry run.
param([switch]$Apply)
$ErrorActionPreference = 'Stop'; $D = [string][char]0x2014
$coll = "https://devops2.minerets.com/DefaultCollection"; $base = "$coll/Shop"
$S = Split-Path $MyInvocation.MyCommand.Path
$cases = Get-Content "$S\US-2469_Test_Cases.json" -Raw -Encoding UTF8 | ConvertFrom-Json
$stateFile = "$S\US-2469_Test_Cases_DevOps_IDs.json"
$state = Get-Content $stateFile -Raw | ConvertFrom-Json
function Save { $state | ConvertTo-Json -Depth 5 | Set-Content $stateFile -Encoding UTF8 }
function Has($k) { $state.PSObject.Properties.Name -contains $k }
function X($t) { [Security.SecurityElement]::Escape([string]$t) }
function Esc($t) { X ("<DIV><P>" + (X $t) + "</P></DIV>") }
function StepsXml($steps, $expected) {
  $x = ''; $id = 1
  for ($i = 0; $i -lt $steps.Count; $i++) {
    $id++; $last = ($i -eq $steps.Count - 1)
    $type = if ($last) { 'ValidateStep' } else { 'ActionStep' }
    $exp = if ($last) { Esc $expected } else { '' }
    $x += "<step id=`"$id`" type=`"$type`"><parameterizedString isformatted=`"true`">$(Esc $steps[$i])</parameterizedString><parameterizedString isformatted=`"true`">$exp</parameterizedString><description/></step>"
  }
  "<steps id=`"0`" last=`"$id`">$x</steps>"
}
function DescHtml($c, $screen) {
  $h = "<p><b>Story:</b> 2469 myShop POS - Add a new payment method (Manual). <b>Group:</b> $(X $c.group). <b>Story section:</b> $(X $c.sec). <b>Category:</b> $(X $c.cat).</p>"
  if ($c.pre.Count) { $h += "<p><b>Preconditions:</b></p><ol>" + (($c.pre | % { "<li>$(X $_)</li>" }) -join '') + "</ol>" }
  $h += "<p><b>DB check:</b> $(X $c.db). SQL file: QA-Database-Reference/Database-Queries/US-2469-Manual-Payment-Methods.sql (run in SSMS).</p>"
  $h += "<p><b>Screen:</b> $screen</p>"
  if ($c.bug) { $h += "<p><b>Known bug:</b> <a href=`"$base/_workitems/edit/$($c.bug)`">Bug $($c.bug)</a></p>" }
  if ($c.q) { $h += "<p><b>Open question:</b> $(X $c.q) (QA dashboard)</p>" }
  $h
}
$NOTE = '<p><b>Updated 2026-12-10:</b> Mada, Visa and MasterCard are card types of one Credit Card method (story 2469 rev 14; types from the Portal form Credit Card Type List; checked on MAC1 1.2.584).</p>'
$backup = (Get-Content "$S\DevOps_TestCases_backup_before_2026-12-10.json" -Raw -Encoding UTF8 | ConvertFrom-Json).value
function Cur($id) { $backup | ? { $_.id -eq $id } }
function Rep([string]$s, [string]$a, [string]$b, $id) {
  $n = ([regex]::Matches($s, [regex]::Escape($a))).Count
  if ($n -ne 1) { throw "$id : '$a' found $n times" }
  $s.Replace($a, $b)
}
function Patch($id, $rev, $fields) {
  $ops = @(@{ op = 'test'; path = '/rev'; value = $rev })
  foreach ($k in $fields.Keys) { $ops += @{ op = 'replace'; path = "/fields/$k"; value = $fields[$k] } }
  $body = [Text.Encoding]::UTF8.GetBytes((ConvertTo-Json -Depth 6 $ops))
  if ($Apply) { $r = Invoke-RestMethod -UseDefaultCredentials -Method Patch -Uri "$base/_apis/wit/workitems/$($id)?api-version=5.0" -ContentType 'application/json-patch+json' -Body $body; "$id updated to rev $($r.rev)" } else { "$id dry run: $($fields.Keys -join ', ')" }
}

# ---- 1a. Eight cases outside story 2469: exact text replacements
$edits = [ordered]@{
  '1908' = @{ steps = @(@('Visa and Mada sales and electronic refunds do not change', 'Credit Card sales (any card type: Visa, Mada, MasterCard) and electronic refunds do not change'));
            desc = @(@('Visa sales = 200 JOD, Mada sales = 150 JOD, and a Mada refund = 30 JOD', 'Credit Card sales of type Visa = 200 JOD and of type Mada = 150 JOD, and a Credit Card refund = 30 JOD')) }
  '1949' = @{ steps = @(@('(Cash + Mada)', '(Cash + Credit Card)')); desc = @(@('split-paid by Cash + Mada', 'split-paid by Cash + Credit Card')) }
  '2226' = @{ title = "TC-WO-041 $D Pay with Credit Card, type Mada"; steps = @(@('Payment, Mada Pay', 'Payment, Credit Card, Type Mada, fill Credit Number and Transaction Number'), @('Mada +100.00', 'Credit Card +100.00')) }
  '2227' = @{ title = "TC-WO-042 $D Pay with Credit Card, type MasterCard"; steps = @(@('Payment, Master', 'Payment, Credit Card, Type MasterCard, fill Credit Number and Transaction Number'), @('Master +25.00', 'Credit Card +25.00')) }
  '2228' = @{ title = "TC-WO-043 $D Pay one invoice with Cash and Credit Card"; steps = @(@('Mada Pay, 60, Confirm Payment', 'Credit Card, Type Mada, Credit Number and Transaction Number, 60, Confirm Payment'), @('Cash + Mada', 'Cash + Credit Card'), @('Mada +60', 'Credit Card +60')) }
  '2232' = @{ steps = @(@('Choose Mada Pay', 'Choose Credit Card')) }
  '2233' = @{ steps = @(@('Mada Pay', 'Credit Card, Type Mada'), @('Values saved on the receipt and shown', 'Values saved on the receipt (PaymentInfoJson: CreditCardTypeID, CardNumber masked to the last 4 digits, TransactionNo) and shown')) }
  '2423' = @{ steps = @(@('(Cash, Mada Pay, Visa, Mastercard, Hala on 1.2.566)', '(on 1.2.566: Cash, Mada Pay, Visa, Mastercard, Hala; since 2026-12-10 the lookup is Cash, Credit Card, Al Rajhi Mokafaa, Tasheel, Hala, Tabby, Tamara, MISPay, stc Qitaf; whether Close Day lists Credit Card once or per card type is open, question PM-9)')) }
}
foreach ($id in $edits.Keys) {
  $c = Cur ([int]$id); $e = $edits[[string]$id]; $f = @{}; if (-not $e.steps) { throw "no edits for $id" }
  $st = [string]$c.fields.'Microsoft.VSTS.TCM.Steps'
  $sp = $e.steps; if ($sp[0] -is [string]) { $sp = ,$sp }
  foreach ($p in $sp) { $st = Rep $st $p[0] $p[1] $id }
  if ($st -eq [string]$c.fields.'Microsoft.VSTS.TCM.Steps') { throw "$id steps unchanged" }
  $f['Microsoft.VSTS.TCM.Steps'] = $st
  if ($e.title) { $f['System.Title'] = $e.title }
  $desc = [string]$c.fields.'System.Description'
  if ($e.desc) { $dp = $e.desc; if ($dp[0] -is [string]) { $dp = ,$dp }; foreach ($p in $dp) { $desc = Rep $desc $p[0] $p[1] $id } }
  $f['System.Description'] = $desc + $NOTE
  Patch ([int]$id) $c.fields.'System.Rev' $f
}

# ---- 1b. Eight TC-PM cases rebuilt from US-2469_Test_Cases.json
$SCREEN_OLD = 'matched to MAC1 build 1.2.577 (917) on 2026-12-08 (quick check, QA Task 2479); updated 2026-12-10 for the scope change of story rev 14 and 15 (Credit Card with card types, Redeemed Points removed, no second digital method), checked on MAC1 1.2.584.'
foreach ($tc in 'TC-PM-001', 'TC-PM-004', 'TC-PM-008', 'TC-PM-014', 'TC-PM-015', 'TC-PM-016', 'TC-PM-021', 'TC-PM-023') {
  $c = $cases | ? { $_.id -eq $tc }; $id = [int]$state.$tc; $cur = Cur $id
  $f = @{ 'System.Title' = "$($c.id) $D $($c.title)"; 'Microsoft.VSTS.TCM.Steps' = (StepsXml @($c.steps) $c.exp); 'System.Description' = (DescHtml $c $SCREEN_OLD) }
  Patch $id $cur.fields.'System.Rev' $f
}

# ---- 2. New cases TC-PM-031 to 038
$SCREEN_NEW = 'written 2026-12-10 against MAC1 1.2.584 and Portal 2026.12.10.1 (scope change of story rev 14 and 15).'
foreach ($c in $cases | ? { [int]($_.id -replace 'TC-PM-', '') -ge 31 }) {
  if (Has $c.id) { "$($c.id) exists: $($state.($c.id))"; continue }
  $tags = @('Payment Method', 'US-2469', 'Credit Card'); if ($c.q) { $tags += 'Needs Clarification' }
  $ops = @(
    @{ op = 'add'; path = '/fields/System.Title'; value = "$($c.id) $D $($c.title)" },
    @{ op = 'add'; path = '/fields/System.AreaPath'; value = 'Shop\myShop' },
    @{ op = 'add'; path = '/fields/System.IterationPath'; value = 'Shop' },
    @{ op = 'add'; path = '/fields/System.AssignedTo'; value = 'MINERETS\m.alshellah' },
    @{ op = 'add'; path = '/fields/Microsoft.VSTS.Common.Priority'; value = 2 },
    @{ op = 'add'; path = '/fields/System.Tags'; value = ($tags -join '; ') },
    @{ op = 'add'; path = '/fields/System.Description'; value = (DescHtml $c $SCREEN_NEW) },
    @{ op = 'add'; path = '/fields/Microsoft.VSTS.TCM.Steps'; value = (StepsXml @($c.steps) $c.exp) })
  if (-not $Apply) { "$($c.id) dry run: $($c.title)"; continue }
  $body = [Text.Encoding]::UTF8.GetBytes((ConvertTo-Json -Depth 6 $ops))
  $id = (Invoke-RestMethod -UseDefaultCredentials -Method Post -Uri "$base/_apis/wit/workitems/`$Test%20Case?api-version=5.0" -ContentType 'application/json-patch+json' -Body $body).id
  $state | Add-Member -NotePropertyName $c.id -NotePropertyValue $id -Force; Save
  "$($c.id) -> $id"
}
if (-not $Apply) { return }
$have = @((Invoke-RestMethod -UseDefaultCredentials -Uri "$base/_apis/test/plans/1882/suites/2482/testcases?api-version=5.0").value.testCase.id)
$add = @($cases | % { $state.($_.id) } | ? { $_ -and $have -notcontains [string]$_ })
if ($add.Count) { Invoke-RestMethod -UseDefaultCredentials -Method Post -Uri "$base/_apis/test/plans/1882/suites/2482/testcases/$($add -join ',')?api-version=5.0" -ContentType 'application/json' -Body '{}' | Out-Null }
"suite 2482 now has $((Invoke-RestMethod -UseDefaultCredentials -Uri "$base/_apis/test/plans/1882/suites/2482/testcases?api-version=5.0").count) cases"

# ---- 3. Core regression suite 2182 (plan 2115): TC-PM-002 and TC-PM-020
$core = @((Invoke-RestMethod -UseDefaultCredentials -Uri "$base/_apis/test/plans/2115/suites/2182/testcases?api-version=5.0").value.testCase.id)
$addc = @(2486, 2504 | ? { $core -notcontains [string]$_ })
if ($addc.Count) { Invoke-RestMethod -UseDefaultCredentials -Method Post -Uri "$base/_apis/test/plans/2115/suites/2182/testcases/$($addc -join ',')?api-version=5.0" -ContentType 'application/json' -Body '{}' | Out-Null }
"suite 2182 now has $((Invoke-RestMethod -UseDefaultCredentials -Uri "$base/_apis/test/plans/2115/suites/2182/testcases?api-version=5.0").count) cases"
