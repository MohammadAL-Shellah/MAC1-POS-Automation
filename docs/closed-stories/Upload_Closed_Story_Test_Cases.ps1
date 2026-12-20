# Uploads test cases for closed POS stories that had none, to plan 1882 "MAC1 - POS".
# One file per story: US-<id>.json = { story, name, folder, tag, note, cases:[{id,t,sec,cat,pre,steps,exp}] }.
# Layout as the user's plan: static folder named after the screen under MAC1 - POS, requirement suite of the story inside it.
# An existing requirement suite of the story is reused (e.g. 450 in folder "add customer").
# Expected result goes on the last step only. Idempotent via US-<id>_DevOps_IDs.json.
# Usage: .\Upload_Closed_Story_Test_Cases.ps1 [-Story 137] [-Apply]   (no -Apply = dry run)
param([int[]]$Story, [switch]$Apply)
$ErrorActionPreference = 'Stop'; $D = [string][char]0x2014
$base = "https://devops2.minerets.com/DefaultCollection/Shop"; $plan = 1882
$S = Split-Path $MyInvocation.MyCommand.Path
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
function Post($uri, $obj) { Invoke-RestMethod -UseDefaultCredentials -Method Post -Uri $uri -ContentType 'application/json' -Body ([Text.Encoding]::UTF8.GetBytes((ConvertTo-Json -Depth 5 $obj))) }

$files = Get-ChildItem $S -Filter 'US-*.json' | ? { $_.Name -notlike '*_DevOps_IDs.json' } | Sort-Object { [int]($_.BaseName -replace '\D','') }
if ($Story) { $files = $files | ? { $Story -contains [int]($_.BaseName -replace '\D','') } }
$p = Invoke-RestMethod -UseDefaultCredentials -Uri "$base/_apis/test/plans/$plan`?api-version=5.0"; $root = $p.rootSuite.id

foreach ($file in $files) {
  $j = Get-Content $file.FullName -Raw -Encoding UTF8 | ConvertFrom-Json
  $stateFile = Join-Path $S "US-$($j.story)_DevOps_IDs.json"
  $state = if (Test-Path $stateFile) { Get-Content $stateFile -Raw | ConvertFrom-Json } else { [pscustomobject]@{} }
  $save = { $state | ConvertTo-Json -Depth 5 | Set-Content $stateFile -Encoding UTF8 }
  $has = { param($k) $state.PSObject.Properties.Name -contains $k }
  "== US-$($j.story) $($j.name): $($j.cases.Count) cases, folder '$($j.folder)'"
  if (-not $Apply) { $j.cases | % { "   $($_.id) $D $($_.t) ($(@($_.steps).Count) steps)" }; continue }

  $all = @((Invoke-RestMethod -UseDefaultCredentials -Uri "$base/_apis/test/plans/$plan/suites?api-version=5.0").value)
  if (-not (& $has 'suite')) {
    $e = @($all | ? { $_.requirementId -eq $j.story })
    if ($e.Count) { $sid = $e[0].id }
    else {
      $f = @($all | ? { $_.suiteType -eq 'StaticTestSuite' -and $_.name -eq $j.folder -and $_.parent.id -eq $root })
      $fid = if ($f.Count) { $f[0].id } else { @((Post "$base/_apis/test/plans/$plan/suites/$root`?api-version=5.0" @{ suiteType = 'StaticTestSuite'; name = $j.folder }).value)[0].id }
      $state | Add-Member -NotePropertyName 'folder' -NotePropertyValue $fid -Force
      $sid = @((Post "$base/_apis/test/plans/$plan/suites/$fid`?api-version=5.0" @{ suiteType = 'RequirementTestSuite'; requirementIds = @($j.story) }).value)[0].id
    }
    $state | Add-Member -NotePropertyName 'suite' -NotePropertyValue $sid -Force; & $save
  }
  $suite = $state.suite; "   suite $suite"

  foreach ($c in $j.cases) {
    if (& $has $c.id) { continue }
    $h = "<p><b>Story:</b> $($j.story) $(X $j.name). <b>Story section:</b> $(X $c.sec). <b>Category:</b> $(X $c.cat).</p>"
    if (@($c.pre).Count) { $h += "<p><b>Preconditions:</b></p><ol>" + ((@($c.pre) | % { "<li>$(X $_)</li>" }) -join '') + "</ol>" }
    $h += "<p><b>Source:</b> written from the story text and its closed bugs on 2026-12-19, after the story was Closed. Not yet run against the screen.</p>"
    if ($j.note) { $h += "<p><b>Out of scope for this story:</b> $(X $j.note)</p>" }
    $ops = @(
      @{ op = 'add'; path = '/fields/System.Title'; value = "$($c.id) $D $($c.t)" },
      @{ op = 'add'; path = '/fields/System.AreaPath'; value = 'Shop\myShop' },
      @{ op = 'add'; path = '/fields/System.IterationPath'; value = 'Shop' },
      @{ op = 'add'; path = '/fields/System.AssignedTo'; value = 'MINERETS\m.alshellah' },
      @{ op = 'add'; path = '/fields/Microsoft.VSTS.Common.Priority'; value = 2 },
      @{ op = 'add'; path = '/fields/System.Tags'; value = "$($j.tag); US-$($j.story)" },
      @{ op = 'add'; path = '/fields/System.Description'; value = $h },
      @{ op = 'add'; path = '/fields/Microsoft.VSTS.TCM.Steps'; value = (StepsXml @($c.steps) $c.exp) })
    $body = [Text.Encoding]::UTF8.GetBytes((ConvertTo-Json -Depth 6 $ops))
    $id = (Invoke-RestMethod -UseDefaultCredentials -Method Post -Uri "$base/_apis/wit/workitems/`$Test%20Case?api-version=5.0" -ContentType 'application/json-patch+json' -Body $body).id
    $state | Add-Member -NotePropertyName $c.id -NotePropertyValue $id -Force; & $save
  }
  $have = @((Invoke-RestMethod -UseDefaultCredentials -Uri "$base/_apis/test/plans/$plan/suites/$suite/testcases?api-version=5.0").value.testCase.id)
  $add = @($j.cases | % { $state.($_.id) } | ? { $have -notcontains [string]$_ })
  for ($i = 0; $i -lt $add.Count; $i += 20) {
    $chunk = $add[$i..([Math]::Min($i + 19, $add.Count - 1))] -join ','
    Invoke-RestMethod -UseDefaultCredentials -Method Post -Uri "$base/_apis/test/plans/$plan/suites/$suite/testcases/$chunk`?api-version=5.0" -ContentType 'application/json' -Body '{}' | Out-Null
  }
  $ids = @($j.cases | % { $state.($_.id) })
  "   created $($ids[0])..$($ids[-1]); suite now $((Invoke-RestMethod -UseDefaultCredentials -Uri "$base/_apis/test/plans/$plan/suites/$suite/testcases?api-version=5.0").count) cases"
}
