# Uploads the US-1586 About Screen test cases (US-1586_Test_Cases.json) to plan 1882:
# static folder "About" under MAC1 - POS, with the requirement suite for story 1586 inside it.
# Expected result goes on the last step only. Idempotent via US-1586_Test_Cases_DevOps_IDs.json.
# Run without -Apply for a dry run.
param([switch]$Apply)
$ErrorActionPreference = 'Stop'; $D = [string][char]0x2014
$coll = "https://devops2.minerets.com/DefaultCollection"; $base = "$coll/Shop"
$plan = 1882; $story = 1586; $folderName = 'About'
$S = Split-Path $MyInvocation.MyCommand.Path
$cases = Get-Content "$S\US-1586_Test_Cases.json" -Raw -Encoding UTF8 | ConvertFrom-Json
$stateFile = "$S\US-1586_Test_Cases_DevOps_IDs.json"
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
  $h = "<p><b>Story:</b> 1586 myShop POS - About Screen. <b>Group:</b> $(X $c.group). <b>Story section:</b> $(X $c.sec). <b>Category:</b> $(X $c.cat).</p>"
  if ($c.pre.Count) { $h += "<p><b>Preconditions:</b></p><ol>" + (($c.pre | % { "<li>$(X $_)</li>" }) -join '') + "</ol>" }
  $h += "<p><b>Source:</b> written from the story text on 2026-12-19 (story already Closed, verified on POS 1.2.566). Menu path from Bug 2389. Not yet run against the screen.</p>"
  $h
}

function Post($uri, $obj) { Invoke-RestMethod -UseDefaultCredentials -Method Post -Uri $uri -ContentType 'application/json' -Body (ConvertTo-Json -Depth 5 $obj) }

"parsed: $($cases.Count) cases"
if (-not $Apply) { $cases | % { "$($_.id) $D $($_.title) ($($_.steps.Count) steps)" }; return }

$p = Invoke-RestMethod -UseDefaultCredentials -Uri "$base/_apis/test/plans/$plan`?api-version=5.0"
$all = @((Invoke-RestMethod -UseDefaultCredentials -Uri "$base/_apis/test/plans/$plan/suites?api-version=5.0").value)

# 1. Static folder "About" under the root suite (create once)
if (-not (Has 'folder')) {
  $f = @($all | ? { $_.suiteType -eq 'StaticTestSuite' -and $_.name -eq $folderName -and $_.parent.id -eq $p.rootSuite.id })
  $fid = if ($f.Count) { $f[0].id } else { @((Post "$base/_apis/test/plans/$plan/suites/$($p.rootSuite.id)?api-version=5.0" @{ suiteType = 'StaticTestSuite'; name = $folderName }).value)[0].id }
  $state | Add-Member -NotePropertyName 'folder' -NotePropertyValue $fid -Force; Save
}
"folder $($state.folder)"

# 2. Requirement suite for story 1586 inside the folder (create once)
if (-not (Has 'suite')) {
  $e = @($all | ? { $_.requirementId -eq $story })
  $sid = if ($e.Count) { $e[0].id } else { @((Post "$base/_apis/test/plans/$plan/suites/$($state.folder)?api-version=5.0" @{ suiteType = 'RequirementTestSuite'; requirementIds = @($story) }).value)[0].id }
  $state | Add-Member -NotePropertyName 'suite' -NotePropertyValue $sid -Force; Save
}
$suite = $state.suite; "suite $suite"

# 3. Test cases
foreach ($c in $cases) {
  if (Has $c.id) { continue }
  $ops = @(
    @{ op = 'add'; path = '/fields/System.Title'; value = "$($c.id) $D $($c.title)" },
    @{ op = 'add'; path = '/fields/System.AreaPath'; value = 'Shop\myShop' },
    @{ op = 'add'; path = '/fields/System.IterationPath'; value = 'Shop' },
    @{ op = 'add'; path = '/fields/System.AssignedTo'; value = 'MINERETS\m.alshellah' },
    @{ op = 'add'; path = '/fields/Microsoft.VSTS.Common.Priority'; value = 2 },
    @{ op = 'add'; path = '/fields/System.Tags'; value = 'About; US-1586' },
    @{ op = 'add'; path = '/fields/System.Description'; value = (DescHtml $c) },
    @{ op = 'add'; path = '/fields/Microsoft.VSTS.TCM.Steps'; value = (StepsXml @($c.steps) $c.exp) })
  $body = [Text.Encoding]::UTF8.GetBytes((ConvertTo-Json -Depth 6 $ops))
  $id = (Invoke-RestMethod -UseDefaultCredentials -Method Post -Uri "$base/_apis/wit/workitems/`$Test%20Case?api-version=5.0" -ContentType 'application/json-patch+json' -Body $body).id
  $state | Add-Member -NotePropertyName $c.id -NotePropertyValue $id -Force; Save
  "$($c.id) -> $id"
}

# 4. Add the cases to the requirement suite (this also links them to the story as Tested By)
$have = @((Invoke-RestMethod -UseDefaultCredentials -Uri "$base/_apis/test/plans/$plan/suites/$suite/testcases?api-version=5.0").value.testCase.id)
$add = @($cases | % { $state.($_.id) } | ? { $have -notcontains [string]$_ })
if ($add.Count) {
  Invoke-RestMethod -UseDefaultCredentials -Method Post -Uri "$base/_apis/test/plans/$plan/suites/$suite/testcases/$($add -join ',')?api-version=5.0" -ContentType 'application/json' -Body '{}' | Out-Null
}
"suite $suite now has $((Invoke-RestMethod -UseDefaultCredentials -Uri "$base/_apis/test/plans/$plan/suites/$suite/testcases?api-version=5.0").count) cases"
