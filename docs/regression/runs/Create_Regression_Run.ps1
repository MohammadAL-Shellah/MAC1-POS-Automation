# Creates a manual Test Run on Release Regression plan 2115 with all points of the chosen levels.
# Run without -Apply for a dry run (lists point counts per suite).
param([string]$Build = '1.2.554', [string]$Portal = '', [string[]]$Levels = @('Smoke','Core','Full'), [switch]$Apply)
$ErrorActionPreference = 'Stop'
$base = "https://devops2.minerets.com/DefaultCollection/Shop"
$plan = 2115
$suites = [ordered]@{ Smoke = 2181; Core = 2182; Full = 2183 }
$all = @()
foreach ($l in $Levels) {
  $p = (Invoke-RestMethod -UseDefaultCredentials -Uri "$base/_apis/test/plans/$plan/suites/$($suites[$l])/points?api-version=5.0").value
  "{0} ({1}): {2} points" -f $l, $suites[$l], $p.Count
  $all += $p
}
"total points: $($all.Count)"
if (-not $Apply) { return }
$date = (Get-Date).ToString('yyyy-MM-dd')
$name = "Release Regression $($Levels -join '+') - build $Build - Portal $Portal - $date"
$body = @{ name = $name; plan = @{ id = "$plan" }; pointIds = @($all | ForEach-Object { $_.id }); automated = $false; buildNumber = $Build; state = 'InProgress' } | ConvertTo-Json -Depth 4
$run = Invoke-RestMethod -UseDefaultCredentials -Method Post -Uri "$base/_apis/test/runs?api-version=5.0" -ContentType 'application/json' -Body ([Text.Encoding]::UTF8.GetBytes($body))
"run $($run.id): $name"
