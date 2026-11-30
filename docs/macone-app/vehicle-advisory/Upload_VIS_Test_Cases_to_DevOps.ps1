# Uploads the US-1718 VIS test cases (VIS_Test_Cases.json) to plan 1882, requirement suite 2321.
# Expected result goes on the last step only. Idempotent via VIS_Test_Cases_DevOps_IDs.json.
# Run without -Apply for a dry run. -Update rewrites title, steps, description and tags of cases already created.
param([switch]$Apply, [switch]$Update)
$ErrorActionPreference = 'Stop'; $D = [string][char]0x2014
$base = "https://devops2.minerets.com/DefaultCollection/Shop"
$plan = 1882; $suite = 2321
$S = Split-Path $MyInvocation.MyCommand.Path
$cases = Get-Content "$S\VIS_Test_Cases.json" -Raw -Encoding UTF8 | ConvertFrom-Json
$stateFile = "$S\VIS_Test_Cases_DevOps_IDs.json"
$state = if (Test-Path $stateFile) { Get-Content $stateFile -Raw | ConvertFrom-Json } else { [pscustomobject]@{} }
function Save { $state | ConvertTo-Json -Depth 5 | Set-Content $stateFile -Encoding UTF8 }
function Has($k) { $state.PSObject.Properties.Name -contains $k }
function ConvertTo-XmlText($t) { [Security.SecurityElement]::Escape($t) }
function Esc($t) { ConvertTo-XmlText ("<DIV><P>" + (ConvertTo-XmlText $t) + "</P></DIV>") }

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
  $h = "<p><b>Story:</b> 1718 Vehicle Advisory (VIS) in Work Order. <b>Group:</b> $(ConvertTo-XmlText $c.group). <b>Story section:</b> $(ConvertTo-XmlText $c.sec). <b>Category:</b> $(ConvertTo-XmlText $c.cat).</p>"
  $h += "<p><b>Preconditions:</b></p><ol>" + (($c.pre | % { "<li>$(ConvertTo-XmlText $_)</li>" }) -join '') + "</ol>"
  $h += "<p><b>DB check:</b> $(ConvertTo-XmlText $c.db). SQL file: QA-Database-Reference/Database-Queries/US-1718-Vehicle-Advisory-VIS.sql</p>"
  $h += "<p><b>Screenshots to capture during execution (annotated, English caption):</b></p><ul>" + (($c.ev | % { "<li>$(ConvertTo-XmlText $_[0]): $(ConvertTo-XmlText $_[1])</li>" }) -join '') + "</ul>"
  if ($c.note) { $h += "<p><b>Note:</b> $(ConvertTo-XmlText $c.note)</p>" }
  $h
}

function NewWI($fields) {
  $ops = @(); foreach ($k in $fields.Keys) { $ops += @{ op = 'add'; path = "/fields/$k"; value = $fields[$k] } }
  $body = [Text.Encoding]::UTF8.GetBytes((ConvertTo-Json -Depth 5 $ops))
  (Invoke-RestMethod -UseDefaultCredentials -Method Post -Uri "$base/_apis/wit/workitems/`$Test%20Case?api-version=5.0" -ContentType 'application/json-patch+json' -Body $body).id
}

"parsed: $($cases.Count) cases"
if (-not $Apply) { $c = $cases[0]; "$($c.id) $D $($c.title)"; StepsXml @($c.steps) $c.exp; return }

if ($Update) {
  foreach ($c in $cases) {
    if (-not (Has $c.id)) { continue }
    $tags = @('VIS', 'US-1718'); if ($c.note) { $tags += 'Needs Clarification' }
    $ops = @(
      @{ op = 'add'; path = '/fields/System.Title'; value = "$($c.id) $D $($c.title)" },
      @{ op = 'add'; path = '/fields/System.Tags'; value = ($tags -join '; ') },
      @{ op = 'add'; path = '/fields/System.Description'; value = (DescHtml $c) },
      @{ op = 'add'; path = '/fields/Microsoft.VSTS.TCM.Steps'; value = (StepsXml @($c.steps) $c.exp) })
    $body = [Text.Encoding]::UTF8.GetBytes((ConvertTo-Json -Depth 5 $ops))
    $r = Invoke-RestMethod -UseDefaultCredentials -Method Patch -Uri "$base/_apis/wit/workitems/$($state.($c.id))?api-version=5.0" -ContentType 'application/json-patch+json' -Body $body
    "$($c.id) $($r.id) rev $($r.rev)"
  }
  return
}
foreach ($c in $cases) {
  if (Has $c.id) { continue }
  $tags = @('VIS', 'US-1718'); if ($c.note) { $tags += 'Needs Clarification' }
  $f = [ordered]@{
    'System.Title' = "$($c.id) $D $($c.title)"
    'System.AreaPath' = 'Shop\myShop'; 'System.IterationPath' = 'Shop'; 'System.AssignedTo' = 'MINERETS\m.alshellah'
    'Microsoft.VSTS.Common.Priority' = 2
    'System.Tags' = ($tags -join '; ')
    'System.Description' = (DescHtml $c)
    'Microsoft.VSTS.TCM.Steps' = (StepsXml @($c.steps) $c.exp)
  }
  $id = NewWI $f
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
