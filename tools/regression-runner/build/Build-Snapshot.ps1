# Refreshes the data the tool ships with (run from the QA repository, read only on DevOps):
#   app/data/cases.json      Smoke, Core and Full suites of Test Plan 2115 with steps
#   app/data/plan-info.json  test data, exclusions and last regression results, read from docs/regression
param([switch]$SkipDevOps)
$ErrorActionPreference = 'Stop'
$Tool = Split-Path $PSScriptRoot -Parent
$Repo = Split-Path (Split-Path $Tool -Parent) -Parent
$script:DataDir = Join-Path $Tool 'app\data'
$script:ConfigDir = Join-Path $Tool 'config'
. (Join-Path $Tool 'app\lib\Common.ps1')
. (Join-Path $Tool 'app\lib\DevOps.ps1')

if (-not $SkipDevOps) {
  $json = Get-RRCasesJson (Get-RRSettings)
  Write-RRText (Join-Path $script:DataDir 'cases.json') $json
  $c = $json | ConvertFrom-Json
  "cases.json: Smoke $($c.counts.Smoke), Core $($c.counts.Core), Full $($c.counts.Full)"
}

# ---------------------------------------------------------------- plan file
$planPath = Join-Path $Repo 'docs\regression\Regression_Plan.md'
$plan = [System.IO.File]::ReadAllLines($planPath, [System.Text.Encoding]::UTF8)

function Get-Section([string[]]$Lines, [string]$Heading) {
  $out = @(); $in = $false
  foreach ($l in $Lines) {
    if ($l -match '^## ') { if ($in) { break }; if ($l.StartsWith($Heading)) { $in = $true; continue } }
    if ($in) { $out += $l }
  }
  return $out
}
function Get-TableRows([string[]]$Lines) {
  $rows = @()
  foreach ($l in $Lines) {
    if ($l -notmatch '^\|') { continue }
    $cells = @($l.Trim().Trim('|').Split('|') | ForEach-Object { $_.Trim() })
    if ($cells[0] -match '^-+$' -or $cells[0] -eq 'No' -or $cells[0] -eq 'Run') { continue }
    $rows += ,$cells
  }
  return ,$rows
}
function Clear-Md([string]$s) { return (($s -replace '\[([^\]]+)\]\([^)]+\)', '$1') -replace '`', '' -replace '\*\*', '') }

$version = ''
foreach ($l in $plan) { if ($l -match '^\| Version \| (Draft \d+)') { $version = $Matches[1]; break } }

$testData = @()
foreach ($r in (Get-TableRows (Get-Section $plan '## 4.'))) {
  if ($r.Count -ge 3) { $testData += [ordered]@{ no = $r[0]; text = (Clear-Md $r[1]); where = (Clear-Md $r[2]) } }
}
$excluded = @()
foreach ($r in (Get-TableRows (Get-Section $plan '## 8.'))) {
  if ($r.Count -ge 4) { $excluded += [ordered]@{ no = $r[0]; area = (Clear-Md $r[1]); cases = (Clear-Md $r[2]); reason = (Clear-Md $r[3]) } }
}

# Last regression run: first row of section 9 and its results file.
$last = $null
$runRows = Get-TableRows (Get-Section $plan '## 9.')
if ($runRows.Count -gt 0) {
  $r = $runRows[-1]
  $last = [ordered]@{ run = $r[0]; date = $r[1]; build = $r[2]; portal = $r[3]; level = $r[4]; decision = (Clear-Md $r[9]) }
}
$lastResults = [ordered]@{}
if ($last) {
  $tsv = Join-Path $Repo "docs\regression\runs\Run$($last.run)_results.tsv"
  if (Test-Path $tsv) {
    foreach ($l in ([System.IO.File]::ReadAllLines($tsv, [System.Text.Encoding]::UTF8) | Select-Object -Skip 1)) {
      $c = $l.Split("`t")
      if ($c.Count -ge 4 -and $c[1] -match '^\d+$') { $lastResults[$c[1]] = [ordered]@{ outcome = $c[2]; comment = $c[3] } }
    }
  }
}

$info = [ordered]@{
  generatedAt  = (Get-Date).ToString('yyyy-MM-dd HH:mm')
  planVersion  = $version
  testData     = $testData
  excluded     = $excluded
  lastRun      = $last
  lastResults  = $lastResults
}
Write-RRText (Join-Path $script:DataDir 'plan-info.json') (ConvertTo-Json -InputObject $info -Depth 6)
"plan-info.json: plan $version, test data $($testData.Count), excluded $($excluded.Count), last run $($last.run) with $($lastResults.Count) results"
