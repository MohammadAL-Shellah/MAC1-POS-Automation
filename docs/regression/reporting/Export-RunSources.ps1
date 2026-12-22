# Read-only export of the Azure DevOps sources of one regression run for the reporting system.
# Writes docs/regression/reporting/runs/<RunId>/devops.json: run metadata, every test result (case, outcome, comment,
# completed date, attachment count) and the planned scope (points of the plan's suites). Nothing is changed on DevOps.
param([Parameter(Mandatory)][int]$RunId, [int]$PlanId = 2115, [int[]]$Suites = @(2181, 2182, 2183))
$ErrorActionPreference = 'Stop'
$base = 'https://devops2.minerets.com/DefaultCollection/Shop'
$out = Join-Path $PSScriptRoot "runs\$RunId"; New-Item -ItemType Directory -Force $out | Out-Null
$run = Invoke-RestMethod -UseDefaultCredentials "$base/_apis/test/runs/$RunId`?includeDetails=true&api-version=5.0"
$results = @((Invoke-RestMethod -UseDefaultCredentials "$base/_apis/test/runs/$RunId/results?`$top=1000&api-version=5.0").value)
$res = foreach ($r in $results) {
  $att = @((Invoke-RestMethod -UseDefaultCredentials "$base/_apis/test/runs/$RunId/results/$($r.id)/attachments?api-version=5.0-preview.1").value)
  [ordered]@{ resultId = $r.id; testCaseId = [int]$r.testCase.id; testCaseTitle = $r.testCase.name; outcome = $r.outcome; state = $r.state
              comment = $r.comment; completedDate = $r.completedDate; attachments = $att.Count; priority = $r.priority }
}
$scope = foreach ($s in $Suites) {
  $suite = Invoke-RestMethod -UseDefaultCredentials "$base/_apis/test/plans/$PlanId/suites/$s`?api-version=5.0"
  foreach ($p in @((Invoke-RestMethod -UseDefaultCredentials "$base/_apis/test/plans/$PlanId/suites/$s/points?api-version=5.0").value)) {
    [ordered]@{ suiteId = $s; suite = $suite.name; testCaseId = [int]$p.testCase.id; pointId = $p.id } }
}
$ids = @($scope | ForEach-Object { $_.testCaseId } | Sort-Object -Unique)
$cases = @()
for ($i = 0; $i -lt $ids.Count; $i += 150) {
  $chunk = ($ids[$i..([Math]::Min($i + 149, $ids.Count - 1))]) -join ','
  $wi = (Invoke-RestMethod -UseDefaultCredentials "$base/_apis/wit/workitems?ids=$chunk&fields=System.Title,Microsoft.VSTS.Common.Priority,Microsoft.VSTS.TCM.Steps&api-version=5.0").value
  foreach ($w in $wi) {
    $steps = [string]$w.fields.'Microsoft.VSTS.TCM.Steps'; $exp = ''; $acts = @()
    if ($steps) {
      try {
        $x = [xml]$steps
        foreach ($st in $x.steps.step) { $p = @($st.parameterizedString); $a = [System.Net.WebUtility]::HtmlDecode([string]$p[0].'#text') -replace '<[^>]+>', ''; $acts += $a.Trim()
          if ($p.Count -gt 1) { $ev = [System.Net.WebUtility]::HtmlDecode([string]$p[1].'#text') -replace '<[^>]+>', ''; if ($ev.Trim()) { $exp = $ev.Trim() } } }
      } catch { $exp = '' }
    }
    $cases += [ordered]@{ testCaseId = [int]$w.id; title = $w.fields.'System.Title'; priority = $w.fields.'Microsoft.VSTS.Common.Priority'; steps = $acts; expected = $exp }
  }
}
$doc = [ordered]@{ exportedAt = (Get-Date).ToString('yyyy-MM-ddTHH:mm:ss'); source = "$base Test Run $RunId, Plan $PlanId"
  run = [ordered]@{ id = $run.id; name = $run.name; state = $run.state; startedDate = $run.startedDate; completedDate = $run.completedDate; buildNumber = $run.build.name; planId = $run.plan.id; comment = $run.comment; totalTests = $run.totalTests }
  results = @($res); plannedScope = @($scope); testCases = @($cases) }
$doc | ConvertTo-Json -Depth 6 | Set-Content -Encoding utf8 (Join-Path $out 'devops.json')
"results: $(@($res).Count), planned points: $(@($scope).Count) -> $out\devops.json"
