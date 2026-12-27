# Uploads the pictures of draft e-20261227-005 to the DevOps attachment store and writes their links. Creates no work item. A picture already in picture_urls.json is not uploaded again.
$ErrorActionPreference='Stop'; [Net.ServicePointManager]::SecurityProtocol='Tls12'
$base='https://devops2.minerets.com/DefaultCollection/Shop'; $out="$PSScriptRoot\picture_urls.json"
$dir=(Resolve-Path "$PSScriptRoot\..\..\..\QA-Database-Reference\Screenshots\US-497-WO-Item-Details").Path
$m=[ordered]@{}; if(Test-Path $out){ (Get-Content $out -Raw|ConvertFrom-Json).PSObject.Properties|%{$m[$_.Name]=$_.Value} }
foreach($p in (Get-Content "$PSScriptRoot\US-497_bug_draft_form.json" -Raw -Encoding UTF8|ConvertFrom-Json).pics){ if($m.Contains($p.file)){continue}
  $r=Invoke-RestMethod "$base/_apis/wit/attachments?fileName=$([uri]::EscapeDataString($p.file))&api-version=5.0" -Method Post -InFile "$dir\$($p.file)" -ContentType 'application/octet-stream' -UseDefaultCredentials -TimeoutSec 30
  $m[$p.file]=($r.url -split '\?')[0]; $m|ConvertTo-Json|Set-Content $out -Encoding UTF8 }
"$($m.Count) links"
