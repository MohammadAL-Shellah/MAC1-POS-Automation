# Reads the Release Regression suites and their test cases from Azure DevOps (read only, Windows account).

function ConvertFrom-RRHtml([string]$Html) {
  if (-not $Html) { return '' }
  $t = $Html -replace '(?i)<br\s*/?>', "`n"
  $t = $t -replace '(?i)</(p|div|li|tr|h[1-6]|table)>', "`n"
  $t = $t -replace '(?i)<li[^>]*>', '* '
  $t = $t -replace '(?i)</t[dh]>', ' | '
  $t = $t -replace '<[^>]+>', ''
  $t = [System.Net.WebUtility]::HtmlDecode($t)
  $t = $t -replace [char]0x00A0, ' '
  $lines = $t -split "`r?`n" | ForEach-Object { ($_ -replace '\s+', ' ').Trim().Trim('|').Trim() } | Where-Object { $_ -ne '' }
  return ($lines -join "`n")
}

function Invoke-RRDevOps([string]$Url) {
  return Invoke-RestMethod -UseDefaultCredentials -Uri $Url -TimeoutSec 60
}

function Get-RRWorkItems([string]$Base, [int[]]$Ids, [string]$Fields) {
  $all = @()
  for ($i = 0; $i -lt $Ids.Count; $i += 150) {
    $chunk = $Ids[$i..([Math]::Min($i + 149, $Ids.Count - 1))]
    $url = "$Base/_apis/wit/workitems?ids=" + ($chunk -join ',') + "&api-version=5.0"
    if ($Fields) { $url += "&fields=$Fields" }
    $all += (Invoke-RRDevOps $url).value
  }
  return $all
}

function Get-RRSharedSteps([string]$Base, [int]$Id, [hashtable]$Cache) {
  if ($Cache.ContainsKey($Id)) { return $Cache[$Id] }
  $Cache[$Id] = @{ title = "Shared steps $Id"; steps = @() }   # guards against a loop
  $wi = Invoke-RRDevOps "$Base/_apis/wit/workitems/$Id`?api-version=5.0"
  $list = New-Object System.Collections.ArrayList
  Add-RRStepsFromXml $wi.fields.'Microsoft.VSTS.TCM.Steps' $list $Base $Cache $null
  $entry = @{ title = [string]$wi.fields.'System.Title'; steps = $list.ToArray() }
  $Cache[$Id] = $entry
  return $entry
}

function Add-RRStepsFromXml([string]$Xml, $List, [string]$Base, [hashtable]$Cache, [string]$SharedTitle) {
  if (-not $Xml) { return }
  $doc = New-Object System.Xml.XmlDocument
  $doc.LoadXml($Xml)
  foreach ($n in $doc.DocumentElement.ChildNodes) { Add-RRStepNode $n $List $Base $Cache $SharedTitle }
}

function Add-RRStepNode($Node, $List, [string]$Base, [hashtable]$Cache, [string]$SharedTitle) {
  if ($Node.Name -eq 'step') {
    $ps = @($Node.SelectNodes('parameterizedString'))
    $action = if ($ps.Count -gt 0) { ConvertFrom-RRHtml $ps[0].InnerText } else { '' }
    $expected = if ($ps.Count -gt 1) { ConvertFrom-RRHtml $ps[1].InnerText } else { '' }
    [void]$List.Add([ordered]@{ action = $action; expected = $expected; shared = $SharedTitle })
  } elseif ($Node.Name -eq 'compref') {
    $ss = Get-RRSharedSteps $Base ([int]$Node.GetAttribute('ref')) $Cache
    foreach ($s in $ss.steps) { [void]$List.Add([ordered]@{ action = $s.action; expected = $s.expected; shared = $ss.title }) }
    foreach ($c in $Node.ChildNodes) { Add-RRStepNode $c $List $Base $Cache $SharedTitle }
  }
}

# Returns the JSON text of the cases file: every point of the Smoke, Core and Full suites with steps.
function Get-RRCasesJson($Settings) {
  $base = ([string]$Settings['devopsUrl']).TrimEnd('/')
  $plan = [string]$Settings['planId']
  $suites = [ordered]@{ Smoke = [string]$Settings['suiteSmoke']; Core = [string]$Settings['suiteCore']; Full = [string]$Settings['suiteFull'] }
  $points = @()
  foreach ($level in $suites.Keys) {
    $sid = $suites[$level]
    $p = (Invoke-RRDevOps "$base/_apis/test/plans/$plan/suites/$sid/points?api-version=5.0").value
    foreach ($x in $p) { $points += [pscustomobject]@{ level = $level; suiteId = [int]$sid; id = [int]$x.testCase.id } }
  }
  $ids = @($points | ForEach-Object { $_.id } | Select-Object -Unique)
  $items = @{}
  foreach ($wi in (Get-RRWorkItems $base $ids $null)) { $items[[int]$wi.id] = $wi }
  $cache = @{}
  $cases = New-Object System.Collections.ArrayList
  $seen = @{}
  foreach ($pt in $points) {
    if ($seen.ContainsKey($pt.id)) { continue }
    $seen[$pt.id] = $true
    $wi = $items[$pt.id]
    if (-not $wi) { continue }
    $f = $wi.fields
    $title = [string]$f.'System.Title'
    $code = ''
    $dash = [string][char]0x2014 + [char]0x2013
    if ($title -match ("^\s*((?:TC|REG)-[A-Z]+-\d+[A-Za-z]?)\s*[" + $dash + ":-]+\s*(.*)$")) { $code = $Matches[1]; $title = $Matches[2].Trim() }
    if (-not $code) { $code = "TC-$($pt.id)" }
    $steps = New-Object System.Collections.ArrayList
    Add-RRStepsFromXml ([string]$f.'Microsoft.VSTS.TCM.Steps') $steps $base $cache $null
    [void]$cases.Add([ordered]@{
      id          = $pt.id
      code        = $code
      title       = $title
      level       = $pt.level
      suiteId     = $pt.suiteId
      priority    = $f.'Microsoft.VSTS.Common.Priority'
      state       = [string]$f.'System.State'
      rev         = $wi.rev
      changed     = [string]$f.'System.ChangedDate'
      tags        = [string]$f.'System.Tags'
      description = (ConvertFrom-RRHtml ([string]$f.'System.Description'))
      steps       = $steps.ToArray()
    })
  }
  $out = [ordered]@{
    generatedAt = (Get-Date).ToString('yyyy-MM-dd HH:mm')
    source      = "Azure DevOps $base, Test Plan $plan"
    planId      = [int]$plan
    suites      = $suites
    counts      = [ordered]@{
      Smoke = @($cases | Where-Object { $_.level -eq 'Smoke' }).Count
      Core  = @($cases | Where-Object { $_.level -eq 'Core' }).Count
      Full  = @($cases | Where-Object { $_.level -eq 'Full' }).Count
    }
    cases       = $cases.ToArray()
  }
  return (ConvertTo-Json -InputObject $out -Depth 8)
}
