# Uploads the US-990 Manual Stock Adjustment test cases (US-990_Test_Cases.json, built from US-990_Manual_Stock_Adjustment_Test_Cases.md)
# to plan 1882 "MAC1 - POS", in a requirement suite of story 990 (the suite gives the Tested By link). Expected result goes on
# the last step only. Idempotent via US-990_Test_Cases_DevOps_IDs.json. Run without -Apply for a dry run.
# Approved by the user on 2026-12-22 ("اه ارفعهم على DevOps").
param([switch]$Apply)
$ErrorActionPreference = 'Stop'; $D = [string][char]0x2014
$base = "https://devops2.minerets.com/DefaultCollection/Shop"; $plan = 1882; $story = 990
$S = Split-Path $MyInvocation.MyCommand.Path
$cases = Get-Content "$S\US-990_Test_Cases.json" -Raw -Encoding UTF8 | ConvertFrom-Json
$stateFile = "$S\US-990_Test_Cases_DevOps_IDs.json"
$state = if (Test-Path $stateFile) { Get-Content $stateFile -Raw | ConvertFrom-Json } else { [pscustomobject]@{} }
function Save { $state | ConvertTo-Json -Depth 5 | Set-Content $stateFile -Encoding UTF8 }
function Has($k) { $state.PSObject.Properties.Name -contains $k }
function X($t) { [Security.SecurityElement]::Escape([string]$t) }
function Esc($t) { X ("<DIV><P>" + (X $t) + "</P></DIV>") }

function StepsXml($steps, $expected) {
  $all = @($steps) + @('Check the result on the screen, then run the DB check of this case from the story SQL file in SSMS.')
  $x = ''; $id = 1
  for ($i = 0; $i -lt $all.Count; $i++) {
    $id++; $last = ($i -eq $all.Count - 1)
    $type = if ($last) { 'ValidateStep' } else { 'ActionStep' }
    $exp = if ($last) { Esc $expected } else { '' }
    $x += "<step id=`"$id`" type=`"$type`"><parameterizedString isformatted=`"true`">$(Esc $all[$i])</parameterizedString><parameterizedString isformatted=`"true`">$exp</parameterizedString><description/></step>"
  }
  "<steps id=`"0`" last=`"$id`">$x</steps>"
}

function DescHtml($c) {
  $h = "<p><b>Story:</b> 990 myShop POS - Manual Stock Adjustment. <b>Group:</b> $(X $c.group). <b>Category:</b> $(X $c.cat).</p>"
  $h += "<p><b>DB check:</b> $(X $c.db). SQL file: QA-Database-Reference/Database-Queries/US-990-Manual-Stock-Adjustment.sql (run in SSMS).</p>"
  $h += "<p><b>Test data:</b> users m.alshellah and usernot; products P1 (stock above 20), P2 (stock 0), P3 (pack unit), P4 (batches); two stores of branch Alshellah. Settings 44, 45, 46, 52 changed only with approval and restored after the case.</p>"
  $h += "<p><b>Basis:</b> story text and database mapping of 2026-12-22 (queries A1 to A6); screen not yet matched to a MAC1 build.</p>"
  if ($c.bug) { $h += "<p><b>Retest of:</b> <a href=`"$base/_workitems/edit/$($c.bug)`">Bug $($c.bug)</a></p>" }
  if ($c.q.Count) { $h += "<p><b>Open question (QA dashboard):</b></p><ul>" + (($c.q | % { "<li>$(X $_)</li>" }) -join '') + "</ul>" }
  $h
}

"parsed: $($cases.Count) cases"
if (-not $Apply) { $c = $cases[0]; "$($c.id) $D $($c.title)"; (StepsXml $c.steps $c.exp).Length; return }

# requirement suite of story 990 under the plan root
$p = Invoke-RestMethod -UseDefaultCredentials -Uri "$base/_apis/test/plans/$plan`?api-version=5.0"
$existing = @((Invoke-RestMethod -UseDefaultCredentials -Uri "$base/_apis/test/plans/$plan/suites?api-version=5.0").value | ? { $_.requirementId -eq $story })
$suite = if ($existing.Count) { $existing[0].id } else {
  (Invoke-RestMethod -UseDefaultCredentials -Method Post -Uri "$base/_apis/test/plans/$plan/suites/$($p.rootSuite.id)?api-version=5.0" -ContentType 'application/json' -Body (ConvertTo-Json @{ suiteType = 'RequirementTestSuite'; requirementIds = @($story) })).value[0].id }
if (-not (Has 'suite')) { $state | Add-Member -NotePropertyName suite -NotePropertyValue $suite -Force; Save }
"suite $suite"

foreach ($c in $cases) {
  if (Has $c.id) { continue }
  $tags = @('Stock Adjustment', 'US-990'); if ($c.q.Count) { $tags += 'Needs Clarification' }; if ($c.bug) { $tags += 'Bug Retest' }
  $ops = @(
    @{ op = 'add'; path = '/fields/System.Title'; value = "$($c.id) $D $($c.title)" },
    @{ op = 'add'; path = '/fields/System.AreaPath'; value = 'Shop\myShop' },
    @{ op = 'add'; path = '/fields/System.IterationPath'; value = 'Shop' },
    @{ op = 'add'; path = '/fields/System.AssignedTo'; value = 'MINERETS\m.alshellah' },
    @{ op = 'add'; path = '/fields/Microsoft.VSTS.Common.Priority'; value = 2 },
    @{ op = 'add'; path = '/fields/System.Tags'; value = ($tags -join '; ') },
    @{ op = 'add'; path = '/fields/System.Description'; value = (DescHtml $c) },
    @{ op = 'add'; path = '/fields/Microsoft.VSTS.TCM.Steps'; value = (StepsXml $c.steps $c.exp) })
  $body = [Text.Encoding]::UTF8.GetBytes((ConvertTo-Json -Depth 6 $ops))
  $id = (Invoke-RestMethod -UseDefaultCredentials -Method Post -Uri "$base/_apis/wit/workitems/`$Test%20Case?api-version=5.0" -ContentType 'application/json-patch+json' -Body $body).id
  $state | Add-Member -NotePropertyName $c.id -NotePropertyValue $id -Force; Save
  "$($c.id) -> $id"
}

$have = @((Invoke-RestMethod -UseDefaultCredentials -Uri "$base/_apis/test/plans/$plan/suites/$suite/testcases?api-version=5.0").value.testCase.id)
$add = @($cases | % { $state.($_.id) } | ? { $have -notcontains [string]$_ })
for ($i = 0; $i -lt $add.Count; $i += 20) {
  $chunk = $add[$i..([Math]::Min($i + 19, $add.Count - 1))] -join ','
  Invoke-RestMethod -UseDefaultCredentials -Method Post -Uri "$base/_apis/test/plans/$plan/suites/$suite/testcases/$chunk`?api-version=5.0" -ContentType 'application/json' -Body '{}' | Out-Null
}
"suite $suite now has $((Invoke-RestMethod -UseDefaultCredentials -Uri "$base/_apis/test/plans/$plan/suites/$suite/testcases?api-version=5.0").count) cases"
