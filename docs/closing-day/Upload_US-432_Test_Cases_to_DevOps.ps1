# Uploads the US-432 Closing Day test cases (US-432_Test_Cases.json) to plan 1882, in a requirement suite for story 432.
# Expected result goes on the last step only. Idempotent via US-432_Test_Cases_DevOps_IDs.json.
# Attaches the annotated POS and SSMS screenshots (QA-Database-Reference/Screenshots/US-432-Closing-Day/TC-CD-xxx_*.png)
# to their test case, once (skipped when the case already has that file attached).
# Run without -Apply for a dry run.
# -Update <ids>: rewrites title, steps, description and tags of those existing cases (for example after a story review).
# -NoScreenshots: skips part 4. Use it since the runs attach the reference images (cases with attachments must not get more).
param([switch]$Apply, [string[]]$Update, [switch]$NoScreenshots)
$ErrorActionPreference = 'Stop'; $D = [string][char]0x2014
$coll = "https://devops2.minerets.com/DefaultCollection"; $base = "$coll/Shop"
$plan = 1882; $story = 432
$S = Split-Path $MyInvocation.MyCommand.Path
$root = Resolve-Path "$S\..\.."
$shots = "$root\QA-Database-Reference\Screenshots\US-432-Closing-Day"
$cases = Get-Content "$S\US-432_Test_Cases.json" -Raw -Encoding UTF8 | ConvertFrom-Json
$stateFile = "$S\US-432_Test_Cases_DevOps_IDs.json"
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
  $h = "<p><b>Story:</b> 432 myShop POS - Closing Day. <b>Group:</b> $(X $c.group). <b>Story section:</b> $(X $c.sec). <b>Category:</b> $(X $c.cat).</p>"
  if ($c.pre.Count) { $h += "<p><b>Preconditions:</b></p><ol>" + (($c.pre | % { "<li>$(X $_)</li>" }) -join '') + "</ol>" }
  $h += "<p><b>DB check:</b> $(X $c.db). SQL file: QA-Database-Reference/Database-Queries/US-432-Closing-Day.sql (run in SSMS).</p>"
  if ([int]$c.id.Substring(6) -ge 106) { $h += "<p><b>Screen:</b> labels checked on MAC1 build 1.2.610 (950) on 2026-12-23. Evidence per execution: annotated POS and SSMS screenshots.</p>" }
  else { $h += "<p><b>Screen:</b> labels checked on MAC1 build 1.2.610 (950) on 2026-12-22 (sign-in, open days list, Counted Payment, Cash Deposit). Not seen yet: Void, Complete and Keep buttons, Summary Z-Report, Open Day form. Evidence per execution: annotated POS and SSMS screenshots.</p>" }
  if ($c.q -match 'e-\d{8}-\d{3}') { $h += "<p><b>Open question:</b> QA dashboard entry $(X $c.q)</p>" }
  elseif ($c.q) { $h += "<p><b>Open question:</b> $(X $c.q) (QA dashboard entry e-20261207-0$($c.q -replace '\D',''))</p>" }
  $h
}

function Patch($id, $ops) {
  $body = [Text.Encoding]::UTF8.GetBytes((ConvertTo-Json -Depth 6 @($ops)))
  Invoke-RestMethod -UseDefaultCredentials -Method Patch -Uri "$base/_apis/wit/workitems/$id`?api-version=5.0" -ContentType 'application/json-patch+json' -Body $body
}

"parsed: $($cases.Count) cases"
$files = @(Get-ChildItem $shots -Filter 'TC-CD-*.png')
"screenshots: $($files.Count)"
$newCases = @($cases | ? { -not (Has $_.id) }); "new cases to create: $($newCases.Count)"
if ($Update) { "cases to update: $(@($Update).Count)" }
if (-not $Apply) { $newCases | % { "  + $($_.id) $D $($_.title)" }; @($Update) | ? { $_ } | % { "  ~ $_ -> $($state.$_)" }; return }

if ($Update) {
  foreach ($c in @($cases | ? { $Update -contains $_.id })) {
    $tags = @('Closing Day', 'US-432'); if ($c.q) { $tags += 'Needs Clarification' }
    $r = Patch $state.($c.id) @(
      @{ op = 'add'; path = '/fields/System.Title'; value = "$($c.id) $D $($c.title)" },
      @{ op = 'add'; path = '/fields/System.Tags'; value = ($tags -join '; ') },
      @{ op = 'add'; path = '/fields/System.Description'; value = (DescHtml $c) },
      @{ op = 'add'; path = '/fields/Microsoft.VSTS.TCM.Steps'; value = (StepsXml @($c.steps) $c.exp) })
    "updated $($c.id) $($r.id) rev $($r.rev)"
  }
}

# 1. Requirement suite for story 432 in plan 1882 (create once)
if (-not (Has 'suite')) {
  $p = Invoke-RestMethod -UseDefaultCredentials -Uri "$base/_apis/test/plans/$plan`?api-version=5.0"
  $existing = @((Invoke-RestMethod -UseDefaultCredentials -Uri "$base/_apis/test/plans/$plan/suites?api-version=5.0").value | ? { $_.requirementId -eq $story })
  if ($existing.Count) { $suiteId = $existing[0].id }
  else {
    $r = Invoke-RestMethod -UseDefaultCredentials -Method Post -Uri "$base/_apis/test/plans/$plan/suites/$($p.rootSuite.id)?api-version=5.0" -ContentType 'application/json' -Body (ConvertTo-Json @{ suiteType = 'RequirementTestSuite'; requirementIds = @($story) })
    $suiteId = @($r.value)[0].id
  }
  $state | Add-Member -NotePropertyName 'suite' -NotePropertyValue $suiteId -Force; Save
}
$suite = $state.suite; "suite $suite"

# 2. Test cases
foreach ($c in $cases) {
  if (Has $c.id) { continue }
  $tags = @('Closing Day', 'US-432'); if ($c.q) { $tags += 'Needs Clarification' }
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

# 3. Add the cases to the suite
$have = @((Invoke-RestMethod -UseDefaultCredentials -Uri "$base/_apis/test/plans/$plan/suites/$suite/testcases?api-version=5.0").value.testCase.id)
$add = @($cases | % { $state.($_.id) } | ? { $have -notcontains [string]$_ })
for ($i = 0; $i -lt $add.Count; $i += 20) {
  $chunk = $add[$i..([Math]::Min($i + 19, $add.Count - 1))] -join ','
  Invoke-RestMethod -UseDefaultCredentials -Method Post -Uri "$base/_apis/test/plans/$plan/suites/$suite/testcases/$chunk`?api-version=5.0" -ContentType 'application/json' -Body '{}' | Out-Null
}
"suite $suite now has $((Invoke-RestMethod -UseDefaultCredentials -Uri "$base/_apis/test/plans/$plan/suites/$suite/testcases?api-version=5.0").count) cases"

if ($NoScreenshots) { return }
# 4. Screenshots on the test cases (annotated POS and SSMS images; raw originals stay local)
foreach ($f in $files) {
  $tc = $f.Name.Substring(0, 9)
  if (-not (Has $tc)) { "no case for $($f.Name)"; continue }
  $wid = $state.$tc
  $wi = Invoke-RestMethod -UseDefaultCredentials -Uri "$base/_apis/wit/workitems/$wid`?`$expand=relations&api-version=5.0"
  if (@($wi.relations | ? { $_.rel -eq 'AttachedFile' -and $_.attributes.name -eq $f.Name }).Count) { "$tc already has $($f.Name)"; continue }
  $up = Invoke-RestMethod -UseDefaultCredentials -Method Post -Uri "$base/_apis/wit/attachments?fileName=$([uri]::EscapeDataString($f.Name))&api-version=5.0" -ContentType 'application/octet-stream' -InFile $f.FullName
  $kind = if ($f.Name -like '*_db_*') { 'SSMS result' } else { 'POS screen' }
  Patch $wid @(@{ op = 'add'; path = '/relations/-'; value = @{ rel = 'AttachedFile'; url = $up.url; attributes = @{ comment = "$kind, walkthrough before execution, 2026-12-22, MAC1 1.2.610 (950), QA - Company, branch Alshellah" } } }) | Out-Null
  "$tc ($wid) + $($f.Name)"
}
