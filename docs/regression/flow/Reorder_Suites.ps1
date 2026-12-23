# Orders the cases inside suites 2181, 2182, 2183 as in Regression_Flow.tsv. Never moves a case to another suite. Dry run without -Apply.
param([switch]$Apply)
$ErrorActionPreference = 'Stop'
$b = "https://devops2.minerets.com/DefaultCollection/Shop"
$rows = Import-Csv "$PSScriptRoot\Regression_Flow.tsv" -Delimiter "`t" -Encoding UTF8
$suites = [ordered]@{ Smoke = 2181; Core = 2182; Full = 2183 }
function Read-Suite($s) { @((Invoke-RestMethod -UseDefaultCredentials "$b/_apis/testplan/suiteentry/${s}?api-version=5.0-preview.1").value | ForEach-Object { $_ } | Sort-Object sequenceNumber | ForEach-Object { [int]$_.id }) }
$plan = @{}
foreach ($l in $suites.Keys) {
  $want = @($rows | Where-Object Level -eq $l | ForEach-Object { [int]$_.TCID }); $have = Read-Suite $suites[$l]
  if (Compare-Object $want $have) { throw "$l : the cases on DevOps differ from the flow file" }
  $plan[$l] = $want
}
foreach ($l in $suites.Keys) {
  $s = $suites[$l]; $i = 0
  $body = @($plan[$l] | ForEach-Object { @{ id = $_; sequenceNumber = $i; suiteEntryType = 'testCase' }; $i++ })
  if ($Apply) { [void](Invoke-RestMethod -UseDefaultCredentials -Method Patch "$b/_apis/testplan/suiteentry/${s}?api-version=5.0-preview.1" -ContentType 'application/json' -Body (ConvertTo-Json $body -Depth 3)) }
  $now = Read-Suite $s
  "$l $s : $($now.Count) cases, order matches the flow: $(($now -join ',') -eq ($plan[$l] -join ','))"
}
