# Uploads the US-2469 manual payment methods test cases (US-2469_Test_Cases.json) to plan 1882, suite 2482
# (requirement suite of story 2469). Expected result goes on the last step only. Idempotent via
# US-2469_Test_Cases_DevOps_IDs.json. Run without -Apply for a dry run. Upload only after the user's approval.
param([switch]$Apply)
$ErrorActionPreference = 'Stop'; $D = [string][char]0x2014
$coll = "https://devops2.minerets.com/DefaultCollection"; $base = "$coll/Shop"
$plan = 1882; $suite = 2482; $story = 2469
$S = Split-Path $MyInvocation.MyCommand.Path
$cases = Get-Content "$S\US-2469_Test_Cases.json" -Raw -Encoding UTF8 | ConvertFrom-Json
$stateFile = "$S\US-2469_Test_Cases_DevOps_IDs.json"
$state = if (Test-Path $stateFile) { Get-Content $stateFile -Raw | ConvertFrom-Json } else { [pscustomobject]@{} }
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

function DescHtml($c) {
  $h = "<p><b>Story:</b> 2469 myShop POS - Add a new payment method (Manual). <b>Group:</b> $(X $c.group). <b>Story section:</b> $(X $c.sec). <b>Category:</b> $(X $c.cat).</p>"
  if ($c.pre.Count) { $h += "<p><b>Preconditions:</b></p><ol>" + (($c.pre | % { "<li>$(X $_)</li>" }) -join '') + "</ol>" }
  $h += "<p><b>DB check:</b> $(X $c.db). SQL file: QA-Database-Reference/Database-Queries/US-2469-Manual-Payment-Methods.sql (run in SSMS).</p>"
  $h += "<p><b>Screen:</b> matched to MAC1 build 1.2.577 (917) on 2026-12-08 (quick check, QA Task 2479).</p>"
  if ($c.bug) { $h += "<p><b>Known bug:</b> <a href=`"$base/_workitems/edit/$($c.bug)`">Bug $($c.bug)</a></p>" }
  if ($c.q) { $h += "<p><b>Open question:</b> $(X $c.q) (QA dashboard)</p>" }
  $h
}

"parsed: $($cases.Count) cases, suite $suite"
if (-not $Apply) { $c = $cases[0]; "$($c.id) $D $($c.title)"; (StepsXml @($c.steps) $c.exp).Length; return }

foreach ($c in $cases) {
  if (Has $c.id) { continue }
  $tags = @('Payment Method', 'US-2469'); if ($c.q) { $tags += 'Needs Clarification' }
  $ops = @(
    @{ op = 'add'; path = '/fields/System.Title'; value = "$($c.id) $D $($c.title)" },
    @{ op = 'add'; path = '/fields/System.AreaPath'; value = 'Shop\myShop' },
    @{ op = 'add'; path = '/fields/System.IterationPath'; value = 'Shop' },
    @{ op = 'add'; path = '/fields/System.AssignedTo'; value = 'MINERETS\m.alshellah' },
    @{ op = 'add'; path = '/fields/Microsoft.VSTS.Common.Priority'; value = 2 },
    @{ op = 'add'; path = '/fields/System.Tags'; value = ($tags -join '; ') },
    @{ op = 'add'; path = '/fields/System.Description'; value = (DescHtml $c) },
    @{ op = 'add'; path = '/fields/Microsoft.VSTS.TCM.Steps'; value = (StepsXml @($c.steps) $c.exp) })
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
