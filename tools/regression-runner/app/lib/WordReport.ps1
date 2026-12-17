# Word report (.docx) of a run, written as Office Open XML with no Word installed. Reads the run folder:
# run.json (cases and results), auto\status.json (the automatic run and its log), auto\context.json
# (documents the automatic run created) and the screenshots. Keep this file ASCII only.

Add-Type -AssemblyName System.IO.Compression, System.IO.Compression.FileSystem, System.Drawing

$script:WColors = @{ Passed = '1A7F45'; Failed = 'C42B2B'; Blocked = 'B06F12'; 'Needs investigation' = '6A43C0'; 'Not run' = '667085'; '' = '98A2B3' }
$script:WFills = @{ Passed = 'E4F4EA'; Failed = 'FDEAEA'; Blocked = 'FCF1DC'; 'Needs investigation' = 'F0EAFC'; 'Not run' = 'EEF0F3'; '' = 'F6F7F9' }

function WX([string]$s) {
  if ($null -eq $s) { return '' }
  # XML escape and drop characters XML 1.0 does not allow.
  $s = [regex]::Replace($s, '[\x00-\x08\x0B\x0C\x0E-\x1F]', '')
  return [System.Security.SecurityElement]::Escape($s)
}

# A run of text: -Bold, -Color 'RRGGBB', -Size in half points. New lines become line breaks.
function WR([string]$Text, [switch]$Bold, [string]$Color, [int]$Size = 0, [switch]$Italic) {
  $pr = ''
  if ($Bold) { $pr += '<w:b/>' }
  if ($Italic) { $pr += '<w:i/>' }
  if ($Color) { $pr += "<w:color w:val=`"$Color`"/>" }
  if ($Size) { $pr += "<w:sz w:val=`"$Size`"/><w:szCs w:val=`"$Size`"/>" }
  $parts = ([string]$Text) -split "`r?`n"
  $out = ''
  for ($i = 0; $i -lt $parts.Count; $i++) {
    if ($i -gt 0) { $out += '<w:br/>' }
    $out += '<w:t xml:space="preserve">' + (WX $parts[$i]) + '</w:t>'
  }
  return "<w:r>$(if ($pr) { "<w:rPr>$pr</w:rPr>" })$out</w:r>"
}

# A paragraph from runs (strings are plain runs). -Style is a style id of styles.xml.
function WP($Runs, [string]$Style = '', [string]$Align = '', [switch]$KeepNext, [int]$After = -1, [switch]$PageBreakBefore) {
  $pr = ''
  if ($Style) { $pr += "<w:pStyle w:val=`"$Style`"/>" }
  if ($KeepNext) { $pr += '<w:keepNext/>' }
  if ($PageBreakBefore) { $pr += '<w:pageBreakBefore/>' }
  if ($After -ge 0) { $pr += "<w:spacing w:after=`"$After`"/>" }
  if ($Align) { $pr += "<w:jc w:val=`"$Align`"/>" }
  $body = ''
  foreach ($r in @($Runs)) { if ($null -eq $r) { continue }; if ($r -like '<w:r>*' -or $r -like '<w:r *') { $body += $r } else { $body += (WR ([string]$r)) } }
  return "<w:p>$(if ($pr) { "<w:pPr>$pr</w:pPr>" })$body</w:p>"
}

# A table. Cells are strings or hashtables @{ text; fill; color; bold; align }. Widths in twips.
function WTable($Header, $Rows, [int[]]$Widths, [switch]$NoHeader, [int]$FontSize = 17) {
  $total = ($Widths | Measure-Object -Sum).Sum
  $grid = ($Widths | ForEach-Object { "<w:gridCol w:w=`"$_`"/>" }) -join ''
  $x = "<w:tbl><w:tblPr><w:tblStyle w:val=`"RRTable`"/><w:tblW w:w=`"$total`" w:type=`"dxa`"/><w:tblLayout w:type=`"fixed`"/><w:tblCellMar><w:top w:w=`"50`" w:type=`"dxa`"/><w:left w:w=`"90`" w:type=`"dxa`"/><w:bottom w:w=`"50`" w:type=`"dxa`"/><w:right w:w=`"90`" w:type=`"dxa`"/></w:tblCellMar></w:tblPr><w:tblGrid>$grid</w:tblGrid>"
  $cell = {
    param($c, $w, $isHead)
    $text = ''; $fill = ''; $color = ''; $bold = $false; $align = ''
    if ($c -is [hashtable]) { $text = [string]$c.text; $fill = [string]$c.fill; $color = [string]$c.color; $bold = [bool]$c.bold; $align = [string]$c.align } else { $text = [string]$c }
    if ($isHead) { $fill = 'EEF2F8'; $bold = $true; $color = '344054' }
    $shd = ''; if ($fill) { $shd = '<w:shd w:val="clear" w:color="auto" w:fill="' + $fill + '"/>' }
    $jc = ''; if ($align) { $jc = '<w:jc w:val="' + $align + '"/>' }
    $tcPr = '<w:tcW w:w="' + $w + '" w:type="dxa"/>' + $shd
    $pPr = '<w:pPr><w:spacing w:before="0" w:after="0"/>' + $jc + '</w:pPr>'
    $run = WR $text -Bold:$bold -Color $color -Size $FontSize
    return "<w:tc><w:tcPr>$tcPr</w:tcPr><w:p>$pPr$run</w:p></w:tc>"
  }
  if (-not $NoHeader -and $Header) {
    $x += '<w:tr><w:trPr><w:tblHeader/><w:cantSplit/></w:trPr>'
    for ($i = 0; $i -lt $Header.Count; $i++) { $x += & $cell $Header[$i] $Widths[$i] $true }
    $x += '</w:tr>'
  }
  # One row given alone arrives as its cells: wrap it back into a list of rows.
  $rowList = @($Rows)
  if ($rowList.Count -gt 0 -and -not ($rowList[0] -is [array])) { $rowList = @(, $rowList) }
  foreach ($row in $rowList) {
    $x += '<w:tr><w:trPr><w:cantSplit/></w:trPr>'
    $cells = @($row)
    for ($i = 0; $i -lt $Widths.Count; $i++) { $x += & $cell $(if ($i -lt $cells.Count) { $cells[$i] } else { '' }) $Widths[$i] $false }
    $x += '</w:tr>'
  }
  return $x + '</w:tbl>' + (WP '' -After 60)
}

function WResultCell([string]$Outcome) {
  $o = if ($Outcome) { $Outcome } else { '' }
  return @{ text = $(if ($o) { $o } else { 'No result' }); fill = $script:WFills[$o]; color = $script:WColors[$o]; bold = $true }
}

# ---------------------------------------------------------------- the report
function New-RRWordReport([string]$RunDir, $Suggestion) {
  $run = (Read-RRText (Join-Path $RunDir 'run.json')) | ConvertFrom-Json
  if (-not $run) { throw 'The run was not found.' }
  $status = $null; $ctx = $null
  $st = Read-RRText (Join-Path $RunDir 'auto\status.json'); if ($st) { $status = $st | ConvertFrom-Json }
  $cx = Read-RRText (Join-Path $RunDir 'auto\context.json'); if ($cx) { $ctx = $cx | ConvertFrom-Json }
  $flow = (Read-RRText (Join-Path $script:DataDir 'flow.json')) | ConvertFrom-Json
  $levelName = (@($flow.levels | Where-Object { $_.key -eq $run.level })[0]).name
  if (-not $levelName) { $levelName = $run.level }
  $now = Get-Date
  $media = New-Object System.Collections.Generic.List[object]
  $script:WDocPr = 0

  $results = @{}
  if ($run.results) { foreach ($p in $run.results.PSObject.Properties) { $results[[string]$p.Name] = $p.Value } }
  $res = { param($c) $r = $results[[string]$c.id]; if ($r) { return $r } ; return $null }
  $outcomeOf = { param($c) $r = & $res $c; if ($r -and $r.outcome) { return [string]$r.outcome }; return '' }
  $cases = @($run.cases)
  $names = @('Passed', 'Failed', 'Blocked', 'Needs investigation', 'Not run')
  $count = { param($list, $o) @($list | Where-Object { (& $outcomeOf $_) -eq $o }).Count }

  $b = New-Object System.Text.StringBuilder
  $add = { param($x) [void]$b.Append($x) }

  # ----- 1. cover
  & $add (WP @((WR 'MAC1 Release Regression Report' -Bold -Size 48 -Color '172033')) -After 60)
  & $add (WP @((WR "Build $($run.build)   |   $levelName   |   $($run.environment) environment" -Size 26 -Color '2459C7' -Bold)) -After 240)
  $info = @(
    @('Build', [string]$run.build), @('Level', "$levelName ($($cases.Count) cases)"), @('Environment', "$($run.environment), $($run.company), branch $($run.branch)"),
    @('Database', "$($run.database) on $($run.server)"), @('Portal version', $(if ($run.portal) { [string]$run.portal } else { 'not given' })),
    @('Tester', [string]$run.tester), @('Started', [string]$run.createdAt), @('Last change', [string]$run.updatedAt),
    @('Computer', "$($run.computer) ($($run.windowsUser))"), @('Run folder', [string]$run.id), @('Report created', $now.ToString('yyyy-MM-dd HH:mm'))
  )
  if ($ctx -and $ctx.mac1Version) { $info += ,@('MAC1 About', "Application version $($ctx.mac1Version)$(if ($ctx.mac1Version -ne $run.build) { ' (differs from the build of the run)' })") }
  if ($run.notes) { $info += ,@('Notes', [string]$run.notes) }
  & $add (WTable $null ($info | ForEach-Object { ,@(@{ text = $_[0]; bold = $true; color = '475467'; fill = 'F7F8FA' }, $_[1]) }) @(2600, 6900) -NoHeader -FontSize 19)

  # ----- 2. summary and decision
  $done = @($cases | Where-Object { & $outcomeOf $_ }).Count
  & $add (WP '1. Summary' 'Heading1' -KeepNext)
  $sugText = if ($Suggestion -and $Suggestion.text) { [string]$Suggestion.text } else { '' }
  $final = if ($run.decision -and $run.decision.final) { [string]$run.decision.final } else { '' }
  $decColor = if ("$final $sugText" -match '(?i)no-go') { 'C42B2B' } elseif ("$final $sugText" -match '(?i)condition|not complete') { 'B06F12' } else { '1A7F45' }
  & $add (WP @((WR 'Decision: ' -Bold), (WR $(if ($final) { $final } else { 'not chosen yet' }) -Bold -Color $decColor -Size 24)) -After 40)
  if ($run.decision -and $run.decision.reason) { & $add (WP @((WR 'Reason: ' -Bold), [string]$run.decision.reason)) }
  if ($run.decision -and $run.decision.by) { & $add (WP @((WR 'Decided by: ' -Bold), [string]$run.decision.by)) }
  if ($sugText) {
    & $add (WP @((WR 'Suggested by the plan rules: ' -Bold), (WR $sugText -Bold -Color $decColor)) -After 20)
    foreach ($rs in @($Suggestion.reasons)) { if ($rs) { & $add (WP @("$([char]0x2022)  $rs") 'Bullet') } }
  }
  $kpi = @(, @(@{ text = 'Cases'; bold = $true }, @{ text = [string]$cases.Count; bold = $true; align = 'center' }))
  $head = @('Result') + @('Cases')
  $rowsK = @()
  foreach ($o in $names) { $rowsK += , @((WResultCell $o), @{ text = [string](& $count $cases $o); align = 'center'; bold = $true }) }
  $rowsK += , @((WResultCell ''), @{ text = [string]($cases.Count - $done); align = 'center'; bold = $true })
  $rowsK += , @(@{ text = 'Total'; bold = $true }, @{ text = [string]$cases.Count; align = 'center'; bold = $true })
  & $add (WP 'Results' 'Heading2' -KeepNext)
  & $add (WTable $head $rowsK @(4200, 1600))
  $levels = @($cases | ForEach-Object { $_.level } | Select-Object -Unique)
  $lvlRows = foreach ($l in $levels) {
    $lc = @($cases | Where-Object { $_.level -eq $l })
    $cells = @(@{ text = $l; bold = $true }, @{ text = [string]$lc.Count; align = 'center' })
    foreach ($o in $names) { $n = & $count $lc $o; $cells += @{ text = [string]$n; align = 'center'; color = $(if ($n) { $script:WColors[$o] }); bold = [bool]$n } }
    $cells += @{ text = [string](@($lc | Where-Object { -not (& $outcomeOf $_) }).Count); align = 'center' }
    , $cells
  }
  & $add (WP 'Results per level' 'Heading2' -KeepNext)
  & $add (WTable @('Level', 'Cases', 'Passed', 'Failed', 'Blocked', 'Needs inv.', 'Not run', 'No result') $lvlRows @(1500, 1000, 1000, 1000, 1000, 1250, 1000, 1150))

  # ----- 3. the automatic run
  & $add (WP '2. What happened in the automatic run' 'Heading1' -KeepNext)
  if (-not $status) { & $add (WP 'No automatic run was made in this run folder. The cases were done by hand.') }
  else {
    $start = $null; $end = $null
    try { $start = [datetime]$status.startedAt; $end = [datetime]$status.updatedAt } catch { }
    $dur = if ($start -and $end) { $span = $end - $start; '{0} min {1} s' -f [int][Math]::Floor($span.TotalMinutes), $span.Seconds } else { '' }
    $how = switch ([string]$status.state) { 'done' { 'Finished' } 'stopped' { 'Stopped' } 'noapp' { 'Not started: MAC1 not installed' } 'error' { 'Ended by an error' } default { [string]$status.state } }
    $autoRows = @(
      , @('How it ended', @{ text = "$how$(if ($status.message) { ': ' + $status.message })"; bold = $true; color = $(if ($status.state -eq 'done') { '1A7F45' } else { 'B06F12' }) })
      , @('Started', [string]$status.startedAt)
      , @('Last activity', [string]$status.updatedAt)
      , @('Duration', $dur)
      , @('Cases in the automatic run', "$($status.finished) finished of $($status.total): $((@($status.codes)) -join ', ')")
      , @('QA database', $(if ($status.PSObject.Properties['dbOk'] -and $status.dbOk -eq $false) { 'Not reachable: screen checks only' } else { 'Reachable: screen and database checks' }))
    )
    if ($ctx -and $ctx.plate) { $autoRows += , @('QA vehicle used', [string]$ctx.plate) }
    if ($ctx -and $ctx.dayNote) { $autoRows += , @('Business day', [string]$ctx.dayNote) }
    & $add (WTable $null ($autoRows | ForEach-Object { , @(@{ text = $_[0]; bold = $true; color = '475467'; fill = 'F7F8FA' }, $_[1]) }) @(2600, 6900) -NoHeader -FontSize 18)

    # documents the run made in QA
    $docs = @()
    if ($ctx) {
      foreach ($w in @($ctx.myWos)) { if ($w) { $docs += , @('Work order', [string]$w, '') } }
      foreach ($i in @($ctx.invoices)) { if ($i -and $i.no) { $docs += , @('Invoice', [string]$i.no, ('{0:N2} incl. VAT, Cash {1:N2}' -f [decimal]$i.total, [decimal]$i.cash)) } }
      foreach ($r in @($ctx.returns)) { if ($r -and $r.no) { $docs += , @('Return (credit note)', [string]$r.no, ('{0:N2}, Cash refund {1:N2}' -f [decimal]$r.total, [decimal]$r.cash)) } }
    }
    & $add (WP 'Documents the automatic run created in QA' 'Heading2' -KeepNext)
    if ($docs.Count) { & $add (WTable @('Document', 'Number', 'Amount') $docs @(2600, 3300, 3600)) } else { & $add (WP 'None recorded.' 'Small') }

    # notable events from the log
    $events = @()
    foreach ($line in @($status.log)) {
      $l = [string]$line
      if ($l -match '(?i)Paused|free again|Sign|environment|Open the business day|not open|opening it|Close message|Message without|WARNING|could not|Recovered|Screen made ready|MAC1 was closed|started again|Vehicle .* (cannot|has the open)|Bay .* not found|not in the catalog|Stopped|MAC1 found|QA database|About:|window .* pixels|Not run|Blocked|Needs investigation') { $events += $l }
    }
    & $add (WP 'Events during the run' 'Heading2' -KeepNext)
    if ($events.Count) {
      $evRows = foreach ($e in ($events | Select-Object -First 80)) { $m = [regex]::Match($e, '^(\d\d:\d\d:\d\d)\s+(.*)$'); if ($m.Success) { , @($m.Groups[1].Value, $m.Groups[2].Value.Trim()) } else { , @('', $e) } }
      & $add (WTable @('Time', 'What happened') $evRows @(1100, 8400) -FontSize 16)
    } else { & $add (WP 'Nothing special: no pause, message or recovery was needed.' 'Small') }
  }

  # ----- 4. failed, then blocked / needs investigation / not run
  & $add (WP '3. Failed cases and bug drafts' 'Heading1' -KeepNext)
  $failed = @($cases | Where-Object { (& $outcomeOf $_) -eq 'Failed' })
  if ($failed.Count) {
    $fr = foreach ($c in $failed) {
      $r = & $res $c
      $bad = @($r.auto.checks | Where-Object { $_ -and -not $_.ok } | ForEach-Object { "$($_.what): expected $($_.expected), actual $($_.actual)" })
      , @(@{ text = "$($c.code)`n$($c.title)"; bold = $true }, $c.level, $(if ($bad.Count) { $bad -join "`n" } else { [string]$r.comment }), "$($r.bug.title)`n$($r.bug.severity)")
    }
    & $add (WTable @('Case', 'Level', 'What differs', 'Bug draft (title, severity)') $fr @(2300, 900, 3700, 2600) -FontSize 16)
    & $add (WP 'Bug drafts are not opened on Azure DevOps by the tool; QA writes and opens the real bugs.' 'Small')
  } else { & $add (WP 'No case failed.' -After 120) }

  & $add (WP '4. Cases that did not pass' 'Heading1' -KeepNext)
  $other = @($cases | Where-Object { (& $outcomeOf $_) -in @('Blocked', 'Needs investigation', 'Not run') })
  if ($other.Count) {
    $or = foreach ($c in $other) { $r = & $res $c; , @(@{ text = "$($c.code)`n$($c.title)"; bold = $true }, (WResultCell $r.outcome), ([string]$r.comment).Trim()) }
    & $add (WTable @('Case', 'Result', 'Reason') $or @(2600, 1700, 5200) -FontSize 16)
  } else { & $add (WP 'None.' -After 120) }
  $open = @($cases | Where-Object { -not (& $outcomeOf $_) })
  if ($open.Count) {
    & $add (WP "Cases with no result yet ($($open.Count))" 'Heading2' -KeepNext)
    $nr = foreach ($c in $open) { , @($c.code, $c.title, $c.level, [string]$c.groupName) }
    & $add (WTable @('Case', 'Title', 'Level', 'Flow') $nr @(1600, 4700, 900, 2300) -FontSize 16)
  }

  # ----- 5. all cases
  & $add (WP '5. All cases' 'Heading1' -KeepNext -PageBreakBefore)
  $all = foreach ($c in $cases) {
    $r = & $res $c
    $ev = if ($r) { "$(@($r.evidence).Count) / $(@($r.db).Count)" } else { '0 / 0' }
    , @(@{ text = $c.code; bold = $true }, $c.title, $c.level, (WResultCell $(if ($r) { $r.outcome })), @{ text = $ev; align = 'center' })
  }
  & $add (WTable @('Case', 'Title', 'Level', 'Result', 'Shots / DB') $all @(1600, 4500, 900, 1500, 1000) -FontSize 16)

  # ----- 6. details per case
  & $add (WP '6. Details per case' 'Heading1' -KeepNext -PageBreakBefore)
  $withRes = @($cases | Where-Object { $r = & $res $_; $r -and ($r.outcome -or @($r.evidence).Count -or @($r.db).Count -or $r.comment) })
  if (-not $withRes.Count) { & $add (WP 'No case has a result or evidence yet.') }
  foreach ($c in $withRes) {
    $r = & $res $c
    $o = [string]$r.outcome
    & $add (WP @((WR "$($c.code)  " -Bold -Color '2459C7'), (WR ([string]$c.title) -Bold)) 'Heading2' -KeepNext)
    & $add (WP @((WR $(if ($o) { $o } else { 'No result' }) -Bold -Color $script:WColors[$o]), (WR "   $($c.level), $($c.groupName), DevOps $($c.id)$(if ($r.auto -and $r.auto.finishedAt) { ', automatic run ' + $r.auto.finishedAt })" -Color '667085' -Size 18)) -After 60 -KeepNext)
    $checks = @($r.auto.checks | Where-Object { $_ })
    if ($checks.Count) {
      $cr = foreach ($k in $checks) { , @([string]$k.what, @{ text = [string]$k.expected; align = 'right' }, @{ text = [string]$k.actual; align = 'right' }, @{ text = $(if ($k.ok) { 'OK' } else { 'Mismatch' }); bold = $true; color = $(if ($k.ok) { '1A7F45' } else { 'C42B2B' }); fill = $(if ($k.ok) { 'E4F4EA' } else { 'FDEAEA' }); align = 'center' }) }
      & $add (WTable @('Check', 'Expected', 'Actual', '') $cr @(4900, 1800, 1800, 1000) -FontSize 16)
    }
    if ($r.comment) { & $add (WP @((WR 'Actual result and notes' -Bold -Size 18)) -After 20 -KeepNext); & $add (WP ([string]$r.comment) 'Note') }
    if ($o -eq 'Failed' -and $r.bug -and $r.bug.title) { & $add (WP @((WR 'Bug draft: ' -Bold -Color 'C42B2B'), "$($r.bug.title) ($($r.bug.severity))")) }
    $stepsMarked = @()
    if ($r.steps) { foreach ($p in $r.steps.PSObject.Properties) { if ($p.Value) { $stepsMarked += "step $([int]$p.Name + 1) $(if ($p.Value -eq 'pass') { 'OK' } else { 'Fail' })" } } }
    if ($stepsMarked.Count) { & $add (WP @((WR 'Steps: ' -Bold -Size 18), (WR ($stepsMarked -join ', ') -Size 18))) }
    foreach ($e in @($r.evidence)) {
      if (-not $e -or -not $e.file) { continue }
      $path = Join-Path $RunDir (([string]$e.file) -replace '/', '\')
      if (-not (Test-Path -LiteralPath $path)) { continue }
      $media.Add($path)
      $rid = "rIdImg$($media.Count)"
      $img = $null; $w = 1600; $hgt = 900
      try { $bytes = [IO.File]::ReadAllBytes($path); $ms = New-Object IO.MemoryStream (, $bytes); $img = [System.Drawing.Image]::FromStream($ms); $w = $img.Width; $hgt = $img.Height; $img.Dispose(); $ms.Dispose() } catch { }
      $cxE = [int64]5900000; $cyE = [int64]($cxE * $hgt / [Math]::Max(1, $w))
      if ($cyE -gt 7600000) { $cyE = 7600000; $cxE = [int64]($cyE * $w / [Math]::Max(1, $hgt)) }
      $script:WDocPr++
      $drawing = "<w:r><w:drawing><wp:inline distT=`"0`" distB=`"0`" distL=`"0`" distR=`"0`"><wp:extent cx=`"$cxE`" cy=`"$cyE`"/><wp:docPr id=`"$($script:WDocPr)`" name=`"Picture $($script:WDocPr)`"/><a:graphic xmlns:a=`"http://schemas.openxmlformats.org/drawingml/2006/main`"><a:graphicData uri=`"http://schemas.openxmlformats.org/drawingml/2006/picture`"><pic:pic xmlns:pic=`"http://schemas.openxmlformats.org/drawingml/2006/picture`"><pic:nvPicPr><pic:cNvPr id=`"$($script:WDocPr)`" name=`"$(WX ([IO.Path]::GetFileName($path)))`"/><pic:cNvPicPr/></pic:nvPicPr><pic:blipFill><a:blip r:embed=`"$rid`"/><a:stretch><a:fillRect/></a:stretch></pic:blipFill><pic:spPr><a:xfrm><a:off x=`"0`" y=`"0`"/><a:ext cx=`"$cxE`" cy=`"$cyE`"/></a:xfrm><a:prstGeom prst=`"rect`"><a:avLst/></a:prstGeom></pic:spPr></pic:pic></a:graphicData></a:graphic></wp:inline></w:drawing></w:r>"
      & $add (WP @($drawing) -After 20 -KeepNext)
      & $add (WP @((WR "$([IO.Path]::GetFileName($path))" -Bold -Size 16), (WR "   $($e.caption)   $($e.at)" -Size 16 -Color '667085')) 'Caption')
    }
    $dbs = @($r.db | Where-Object { $_ })
    if ($dbs.Count) {
      $dr = foreach ($d in $dbs) {
        $params = @(); if ($d.params) { foreach ($p in $d.params.PSObject.Properties) { if ($p.Value) { $params += "$($p.Name) $($p.Value)" } } }
        , @([string]$d.title, ($params -join ', '), ((@($d.queries) | ForEach-Object { "$($_.title): $($_.total)" }) -join "`n"), ([string]$d.sql -replace '^db/', ''))
      }
      & $add (WP @((WR 'Database checks (read only)' -Bold -Size 18)) -After 20 -KeepNext)
      & $add (WTable @('Check', 'Values', 'Rows per query', 'Exact SQL in the db folder') $dr @(2300, 1700, 3000, 2500) -FontSize 15)
    }
  }

  # ----- 7. figures, preparation, log
  $figs = @($run.figures | Where-Object { $_ })
  if ($figs.Count) {
    & $add (WP '7. Executive Summary figures' 'Heading1' -KeepNext -PageBreakBefore)
    $fnames = @($flow.figures)
    $fr = foreach ($f in $figs) { $cells = @(@{ text = "$($f.label)`n$($f.at)"; bold = $true }); foreach ($n in $fnames) { $cells += @{ text = [string]$f.values.$n; align = 'right' } }; , $cells }
    $wEach = [int][Math]::Floor(7900 / [Math]::Max(1, $fnames.Count))
    & $add (WTable (@('Snapshot') + $fnames) $fr (@(1600) + @($fnames | ForEach-Object { $wEach })) -FontSize 14)
  }
  $prep = @(); if ($run.prep) { foreach ($p in $flow.preparation) { $v = $run.prep.($p.key); $prep += , @($p.text, $(if ($v -and $v.done) { @{ text = 'Done'; color = '1A7F45'; bold = $true } } else { @{ text = 'Not ticked'; color = '98A2B3' } }), $(if ($v) { [string]$v.note } else { '' })) } }
  if ($prep.Count) {
    & $add (WP '8. Preparation before the run' 'Heading1' -KeepNext)
    & $add (WTable @('Item', 'Status', 'Note') $prep @(5600, 1300, 2600) -FontSize 16)
  }
  if ($status -and @($status.log).Count) {
    & $add (WP 'Appendix: automatic run log' 'Heading1' -KeepNext -PageBreakBefore)
    foreach ($line in @($status.log)) { & $add (WP @((WR ([string]$line) -Size 15)) 'Log') }
  }

  # ----- package
  $footer = '<w:ftr xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main"><w:p><w:pPr><w:pStyle w:val="Footer"/><w:jc w:val="center"/></w:pPr>' +
    (WR "MAC1 Release Regression Report   |   Build $($run.build), $levelName   |   Page " -Size 16 -Color '667085') +
    '<w:r><w:rPr><w:color w:val="667085"/><w:sz w:val="16"/></w:rPr><w:fldChar w:fldCharType="begin"/></w:r><w:r><w:rPr><w:color w:val="667085"/><w:sz w:val="16"/></w:rPr><w:instrText xml:space="preserve"> PAGE </w:instrText></w:r><w:r><w:rPr><w:color w:val="667085"/><w:sz w:val="16"/></w:rPr><w:fldChar w:fldCharType="separate"/></w:r><w:r><w:rPr><w:color w:val="667085"/><w:sz w:val="16"/></w:rPr><w:t>1</w:t></w:r><w:r><w:rPr><w:color w:val="667085"/><w:sz w:val="16"/></w:rPr><w:fldChar w:fldCharType="end"/></w:r></w:p></w:ftr>'
  $sect = '<w:sectPr><w:footerReference w:type="default" r:id="rIdFooter"/><w:pgSz w:w="11906" w:h="16838"/><w:pgMar w:top="1134" w:right="1134" w:bottom="1134" w:left="1134" w:header="567" w:footer="567" w:gutter="0"/></w:sectPr>'
  $doc = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?><w:document xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships" xmlns:wp="http://schemas.openxmlformats.org/drawingml/2006/wordprocessingDrawing"><w:body>' + $b.ToString() + $sect + '</w:body></w:document>'
  $rels = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?><Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships"><Relationship Id="rIdStyles" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles" Target="styles.xml"/><Relationship Id="rIdFooter" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/footer" Target="footer1.xml"/>'
  for ($i = 1; $i -le $media.Count; $i++) { $rels += "<Relationship Id=`"rIdImg$i`" Type=`"http://schemas.openxmlformats.org/officeDocument/2006/relationships/image`" Target=`"media/image$i.png`"/>" }
  $rels += '</Relationships>'
  $font = 'Segoe UI'
  $styles = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?><w:styles xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main">' +
    "<w:docDefaults><w:rPrDefault><w:rPr><w:rFonts w:ascii=`"$font`" w:hAnsi=`"$font`" w:cs=`"$font`" w:eastAsia=`"$font`"/><w:sz w:val=`"19`"/><w:szCs w:val=`"19`"/><w:color w:val=`"1B2230`"/><w:lang w:val=`"en-GB`"/></w:rPr></w:rPrDefault><w:pPrDefault><w:pPr><w:spacing w:after=`"100`" w:line=`"264`" w:lineRule=`"auto`"/></w:pPr></w:pPrDefault></w:docDefaults>" +
    '<w:style w:type="paragraph" w:default="1" w:styleId="Normal"><w:name w:val="Normal"/></w:style>' +
    '<w:style w:type="paragraph" w:styleId="Heading1"><w:name w:val="heading 1"/><w:basedOn w:val="Normal"/><w:next w:val="Normal"/><w:pPr><w:keepNext/><w:pBdr><w:bottom w:val="single" w:sz="6" w:space="4" w:color="D0D5DD"/></w:pBdr><w:spacing w:before="420" w:after="160"/><w:outlineLvl w:val="0"/></w:pPr><w:rPr><w:b/><w:color w:val="172033"/><w:sz w:val="32"/></w:rPr></w:style>' +
    '<w:style w:type="paragraph" w:styleId="Heading2"><w:name w:val="heading 2"/><w:basedOn w:val="Normal"/><w:next w:val="Normal"/><w:pPr><w:keepNext/><w:spacing w:before="300" w:after="80"/><w:outlineLvl w:val="1"/></w:pPr><w:rPr><w:b/><w:color w:val="1B2230"/><w:sz w:val="24"/></w:rPr></w:style>' +
    '<w:style w:type="paragraph" w:styleId="Small"><w:name w:val="Small"/><w:basedOn w:val="Normal"/><w:rPr><w:color w:val="667085"/><w:sz w:val="16"/></w:rPr></w:style>' +
    '<w:style w:type="paragraph" w:styleId="Note"><w:name w:val="Note"/><w:basedOn w:val="Normal"/><w:pPr><w:pBdr><w:left w:val="single" w:sz="12" w:space="8" w:color="D0D5DD"/></w:pBdr><w:shd w:val="clear" w:color="auto" w:fill="F7F8FA"/><w:ind w:left="160"/><w:spacing w:after="120"/></w:pPr><w:rPr><w:sz w:val="17"/></w:rPr></w:style>' +
    '<w:style w:type="paragraph" w:styleId="Caption"><w:name w:val="caption"/><w:basedOn w:val="Normal"/><w:pPr><w:spacing w:after="200"/></w:pPr><w:rPr><w:sz w:val="16"/></w:rPr></w:style>' +
    '<w:style w:type="paragraph" w:styleId="Bullet"><w:name w:val="Bullet"/><w:basedOn w:val="Normal"/><w:pPr><w:ind w:left="360" w:hanging="200"/><w:spacing w:after="40"/></w:pPr></w:style>' +
    '<w:style w:type="paragraph" w:styleId="Log"><w:name w:val="Log"/><w:basedOn w:val="Normal"/><w:pPr><w:spacing w:after="0" w:line="220" w:lineRule="auto"/></w:pPr><w:rPr><w:rFonts w:ascii="Consolas" w:hAnsi="Consolas" w:cs="Consolas"/><w:color w:val="344054"/></w:rPr></w:style>' +
    '<w:style w:type="paragraph" w:styleId="Footer"><w:name w:val="footer"/><w:basedOn w:val="Normal"/></w:style>' +
    '<w:style w:type="table" w:styleId="RRTable"><w:name w:val="RR Table"/><w:tblPr><w:tblBorders><w:top w:val="single" w:sz="4" w:space="0" w:color="D0D5DD"/><w:left w:val="single" w:sz="4" w:space="0" w:color="D0D5DD"/><w:bottom w:val="single" w:sz="4" w:space="0" w:color="D0D5DD"/><w:right w:val="single" w:sz="4" w:space="0" w:color="D0D5DD"/><w:insideH w:val="single" w:sz="4" w:space="0" w:color="E4E7EC"/><w:insideV w:val="single" w:sz="4" w:space="0" w:color="E4E7EC"/></w:tblBorders></w:tblPr></w:style>' +
    '</w:styles>'
  $types = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?><Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types"><Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/><Default Extension="xml" ContentType="application/xml"/><Default Extension="png" ContentType="image/png"/><Override PartName="/word/document.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.document.main+xml"/><Override PartName="/word/styles.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.styles+xml"/><Override PartName="/word/footer1.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.footer+xml"/><Override PartName="/docProps/core.xml" ContentType="application/vnd.openxmlformats-package.core-properties+xml"/><Override PartName="/docProps/app.xml" ContentType="application/vnd.openxmlformats-officedocument.extended-properties+xml"/></Types>'
  $pkgRels = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?><Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships"><Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="word/document.xml"/><Relationship Id="rId2" Type="http://schemas.openxmlformats.org/package/2006/relationships/metadata/core-properties" Target="docProps/core.xml"/><Relationship Id="rId3" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/extended-properties" Target="docProps/app.xml"/></Relationships>'
  $iso = $now.ToUniversalTime().ToString('yyyy-MM-ddTHH:mm:ssZ')
  $core = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?><cp:coreProperties xmlns:cp="http://schemas.openxmlformats.org/package/2006/metadata/core-properties" xmlns:dc="http://purl.org/dc/elements/1.1/" xmlns:dcterms="http://purl.org/dc/terms/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance">' +
    "<dc:title>$(WX "MAC1 Release Regression Report, build $($run.build)")</dc:title><dc:creator>$(WX ([string]$run.tester))</dc:creator><dcterms:created xsi:type=`"dcterms:W3CDTF`">$iso</dcterms:created><dcterms:modified xsi:type=`"dcterms:W3CDTF`">$iso</dcterms:modified></cp:coreProperties>"
  $app = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?><Properties xmlns="http://schemas.openxmlformats.org/officeDocument/2006/extended-properties"><Application>MAC1 Regression Runner</Application></Properties>'

  $safeBuild = ([string]$run.build) -replace '[^A-Za-z0-9.]', ''
  $name = "MAC1_Regression_Report_$($safeBuild)_$($run.level)_$($now.ToString('yyyyMMdd-HHmm')).docx"
  $out = Join-Path $RunDir $name
  if (Test-Path -LiteralPath $out) { Remove-Item -LiteralPath $out -Force }
  $fs = [IO.File]::Open($out, [IO.FileMode]::CreateNew)
  try {
    $zip = New-Object IO.Compression.ZipArchive($fs, [IO.Compression.ZipArchiveMode]::Create)
    try {
      $put = { param($entry, [string]$text) $e = $zip.CreateEntry($entry, [IO.Compression.CompressionLevel]::Optimal); $s = $e.Open(); try { $bytes = (New-Object Text.UTF8Encoding $false).GetBytes($text); $s.Write($bytes, 0, $bytes.Length) } finally { $s.Dispose() } }
      & $put '[Content_Types].xml' $types
      & $put '_rels/.rels' $pkgRels
      & $put 'docProps/core.xml' $core
      & $put 'docProps/app.xml' $app
      & $put 'word/document.xml' $doc
      & $put 'word/styles.xml' $styles
      & $put 'word/footer1.xml' ('<?xml version="1.0" encoding="UTF-8" standalone="yes"?>' + $footer)
      & $put 'word/_rels/document.xml.rels' $rels
      for ($i = 0; $i -lt $media.Count; $i++) {
        $e = $zip.CreateEntry("word/media/image$($i + 1).png", [IO.Compression.CompressionLevel]::NoCompression)
        $s = $e.Open(); try { $bytes = [IO.File]::ReadAllBytes($media[$i]); $s.Write($bytes, 0, $bytes.Length) } finally { $s.Dispose() }
      }
    } finally { $zip.Dispose() }
  } finally { $fs.Dispose() }
  return @{ file = $name; images = $media.Count; cases = $cases.Count }
}
