# Retest of Bug 3345 (TC-ITD-008, 2774) on 28/12/2026, build 1.2.618: one Test Run on plan 1882, suite 2766, with the screenshots.
# The reference image of the Test Case is replaced (EVIDENCE-STANDARDS: the case failed because of a bug and the retest passed). Bug 3345 is not touched. Without -Apply: dry run.
param([switch]$Apply)
$ErrorActionPreference='Stop'; [Net.ServicePointManager]::SecurityProtocol='Tls12'
$base='https://devops2.minerets.com/DefaultCollection/Shop'; $build='1.2.618'; $day='2026-12-28'; $case=2774
$dir="$PSScriptRoot\..\..\QA-Database-Reference\Screenshots\US-497-WO-Item-Details"
$files=@(Get-ChildItem $dir -Filter 'TC-ITD-008_*_run1228_*.png'|sort {$_.Name -replace '^.*run1228_',''})
$ref=@($files|?{$_.Name -match '_(05|07|09|11|12|13|17|24|31)_'})
$note="Build $build, Portal 2026.12.27.4, QA - Company, branch Alshellah, $day. Retest of Bug 3345: fixed. Item Details opens without the error message and shows the available quantity, also from the cart. Tire - Item (1 piece): Dashboard 0 and Out of Stock while WO - TO_11000569 is open, 1 and In Stock after it was cancelled, 0 after invoice INV - TO_11000398 of WO - TO_11000570 was completed. Sticker Item: Item Details 119, 118 with an open Work Order, 116 with quantity 2; main store on the Dashboard 42, 41 and 39. Database (B1, B2): movements minus pieces in open Work Orders gives the same numbers."
function J($o){,[Text.Encoding]::UTF8.GetBytes((ConvertTo-Json -Depth 6 -InputObject $o))}
function Call($m,$u,$b,$t='application/json'){ if($b){Invoke-RestMethod "$base/_apis/$u" -Method $m -UseDefaultCredentials -ContentType $t -Body $b -TimeoutSec 40}else{Invoke-RestMethod "$base/_apis/$u" -Method $m -UseDefaultCredentials -TimeoutSec 40} }
$pt=@((Call Get 'test/plans/1882/suites/2766/points?api-version=5.0').value|?{[string]$_.testCase.id -eq "$case"}|%{$_.id}); "points: $pt | files: $($files.Count) | reference: $($ref.Count)"
if($pt.Count -ne 1){throw 'one point expected'}; if(-not $Apply){return}
$run=Call Post 'test/runs?api-version=5.0' (J @{name="Bug 3345 retest - TC-ITD-008 - build $build - $day";plan=@{id='1882'};pointIds=$pt;automated=$false;buildNumber=$build;state='InProgress'}); "run $($run.id)"
$r=@((Call Get "test/runs/$($run.id)/results?api-version=5.0").value)[0]
Call Patch "test/runs/$($run.id)/results?api-version=5.0" (J @(@{id=$r.id;outcome='Passed';state='Completed';comment=$note}))|Out-Null
foreach($f in $files){ Call Post "test/runs/$($run.id)/results/$($r.id)/attachments?api-version=5.0-preview.1" (J @{stream=[Convert]::ToBase64String([IO.File]::ReadAllBytes($f.FullName));fileName=$f.Name;comment="Retest of Bug 3345, build $build, $day";attachmentType='GeneralAttachment'})|Out-Null }
Call Patch "test/runs/$($run.id)?api-version=5.0" (J @{state='Completed'})|Out-Null
$w=Call Get "wit/workitems/$case`?`$expand=relations&api-version=5.0"; $ops=@(@{op='test';path='/rev';value=$w.rev})
for($i=@($w.relations).Count-1;$i -ge 0;$i--){ if($w.relations[$i].rel -eq 'AttachedFile'){ "replaced: $($w.relations[$i].attributes.name) $($w.relations[$i].url)"; $ops+=@{op='remove';path="/relations/$i"} } }
foreach($f in $ref){ $a=Invoke-RestMethod "$base/_apis/wit/attachments?fileName=$($f.Name)&api-version=5.0" -Method Post -UseDefaultCredentials -InFile $f.FullName -ContentType 'application/octet-stream' -TimeoutSec 40; $ops+=@{op='add';path='/relations/-';value=@{rel='AttachedFile';url=$a.url;attributes=@{comment="Reference image, Bug 3345 fixed: run $($run.id), build $build, $day"}}} }
Call Patch "wit/workitems/$case`?api-version=5.0" (J $ops) 'application/json-patch+json'|Out-Null
$c=@((Call Get "test/runs/$($run.id)/results?api-version=5.0").value)[0]; "check: $($c.testCase.id) $($c.outcome), files on result $((Call Get "test/runs/$($run.id)/results/$($r.id)/attachments?api-version=5.0-preview.1").count), run $((Call Get "test/runs/$($run.id)?api-version=5.0").state)"
"check test case: "+((Call Get "wit/workitems/$case`?`$expand=relations&api-version=5.0").relations|?{$_.rel -eq 'AttachedFile'}|%{$_.attributes.name}|measure).Count+" images"
