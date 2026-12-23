# Edits TC-SST-038, TC-SST-039 and TC-SOC-039: preconditions, notes and the title of 039 only (approved by the user 23/12/2026).
param([switch]$Apply)
$ErrorActionPreference = 'Stop'
$b = "https://devops2.minerets.com/DefaultCollection/Shop"
$path = 'Administration &gt; Share Option Configurations'
$jobs = @(
 @{ id=2016; rep=@(
   @('(the vehicle must have no open WO; do not press Skip). </li>', "(the vehicle must have no open WO; do not press Skip). </li><li>Auto print is on for Service Reminder Stickers, Hard Copy, in $path. </li>"),
   @('<b>Note:</b> Story 1624 was edited on 16/11/2026: &quot;Auto Print Service Sticker&quot; is struck out. No prompt', '<b>Note:</b> The item field &quot;Auto Print Service Sticker&quot; is struck out in Story 1624; automatic printing is controlled by the Auto print flag in Share Options (updated 23/12/2026). No prompt')) },
 @{ id=2017; title=("TC-SST-039 " + [char]0x2014 + " Do not print stickers automatically when Auto print is off in Share Options"); rep=@(
   @('is configured with 10,000 KM and Auto Print = No. </li>', "is configured with 10,000 KM. </li><li>Auto print is off for Service Reminder Stickers, Hard Copy, in $path. </li>"),
   @('<b>Note:</b> Story 1624 was edited on 16/11/2026: &quot;Auto Print Service Sticker&quot; is struck out. This case depends on Auto Print = No and is closed.', '<b>Note:</b> The item field &quot;Auto Print Service Sticker&quot; is struck out in Story 1624; automatic printing is controlled by the Auto print flag in Share Options (updated 23/12/2026).')) },
 @{ id=2074; rep=@(
   @('1 Document Assignment (Is Auto flag removed)', '1 Document Assignment (Is Auto flag)'),
   @('Sales Invoice has Hard Copy with a printer. </li>', "Sales Invoice has Hard Copy with a printer. </li><li>Auto print is off for Sales Invoice, Hard Copy, in $path (updated 23/12/2026). </li>")) })
foreach ($j in $jobs) {
  $w = Invoke-RestMethod -UseDefaultCredentials "$b/_apis/wit/workitems/$($j.id)?api-version=5.0"
  $d = $w.fields.'System.Description'
  foreach ($p in $j.rep) { if (-not $d.Contains($p[0])) { throw "$($j.id): text not found: $($p[0])" }; $d = $d.Replace($p[0], $p[1]) }
  $ops = @(@{op='test';path='/rev';value=$w.rev}, @{op='add';path='/fields/System.Description';value=$d})
  if ($j.title) { $ops += @{op='add';path='/fields/System.Title';value=$j.title} }
  if (-not $Apply) { "$($j.id) ready"; continue }
  $steps = $w.fields.'Microsoft.VSTS.TCM.Steps'
  $n = Invoke-RestMethod -UseDefaultCredentials -Method Patch "$b/_apis/wit/workitems/$($j.id)?api-version=5.0" -ContentType 'application/json-patch+json' -Body ([Text.Encoding]::UTF8.GetBytes(($ops | ConvertTo-Json -Depth 5)))
  "$($n.id) rev $($w.rev) -> $($n.rev), steps unchanged: $($n.fields.'Microsoft.VSTS.TCM.Steps' -ceq $steps) | $($n.fields.'System.Title')"
}
