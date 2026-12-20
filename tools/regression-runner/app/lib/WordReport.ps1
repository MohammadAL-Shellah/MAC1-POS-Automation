# Report of a run. The same builder writes a PDF (default: HTML printed to PDF by Microsoft Edge, which every
# Windows 10 and 11 PC has; no Office needed) or a Word file (.docx, Office Open XML). Reads the run folder:
# run.json (cases and results), auto\status.json (the automatic run and its log), auto\context.json
# (documents the automatic run created) and the screenshots. Keep this file ASCII only.

Add-Type -AssemblyName System.IO.Compression, System.IO.Compression.FileSystem, System.Drawing

$script:WColors = @{ 'Passed on UI, DB Not Verified' = '0E7490'; Passed = '1A7F45'; Failed = 'C42B2B'; Blocked = 'B06F12'; 'Needs investigation' = '6A43C0'; 'Not run' = '667085'; '' = '98A2B3' }
$script:WFills = @{ 'Passed on UI, DB Not Verified' = 'E0F2F7'; Passed = 'E4F4EA'; Failed = 'FDEAEA'; Blocked = 'FCF1DC'; 'Needs investigation' = 'F0EAFC'; 'Not run' = 'EEF0F3'; '' = 'F6F7F9' }

$script:WFormat = 'docx'   # 'docx' or 'html' (for the PDF)
function WH([string]$s) { if ($null -eq $s) { return '' }; return [System.Net.WebUtility]::HtmlEncode([regex]::Replace($s, '[\x00-\x08\x0B\x0C\x0E-\x1F\uE000-\uF8FF\uFFFD]', '')) }

function WX([string]$s) {
  if ($null -eq $s) { return '' }
  # XML escape and drop characters XML 1.0 does not allow.
  $s = [regex]::Replace($s, '[\x00-\x08\x0B\x0C\x0E-\x1F\uE000-\uF8FF\uFFFD]', '')
  return [System.Security.SecurityElement]::Escape($s)
}

# A run of text: -Bold, -Color 'RRGGBB', -Size in half points. New lines become line breaks.
function WR([string]$Text, [switch]$Bold, [string]$Color, [int]$Size = 0, [switch]$Italic) {
  if ($script:WFormat -eq 'html') {
    $st = ''
    if ($Bold) { $st += 'font-weight:700;' }; if ($Italic) { $st += 'font-style:italic;' }
    if ($Color) { $st += "color:#$Color;" }; if ($Size) { $st += "font-size:$($Size / 2)pt;" }
    return "<span class=`"r`" style=`"$st`">" + ((([string]$Text) -split "`r?`n" | ForEach-Object { WH $_ }) -join '<br>') + '</span>'
  }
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
  if ($script:WFormat -eq 'html') {
    $body = ''
    foreach ($r in @($Runs)) { if ($null -eq $r) { continue }; if ($r -like '<span class="r"*' -or $r -like '<img *') { $body += $r } else { $body += (WR ([string]$r)) } }
    $tag = switch ($Style) { 'Heading1' { 'h1' } 'Heading2' { 'h2' } default { 'p' } }
    $st = ''
    if ($PageBreakBefore) { $st += 'break-before:page;' }; if ($Align) { $st += "text-align:$(if ($Align -eq 'both') { 'justify' } else { $Align });" }
    if ($After -ge 0) { $st += "margin-bottom:$([Math]::Round($After / 20, 1))pt;" }
    $cls = if ($Style -and $tag -eq 'p') { " class=`"$($Style.ToLower())`"" } else { '' }
    if (-not $body) { $body = '&nbsp;' }
    return "<$tag$cls style=`"$st`">$body</$tag>"
  }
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
  if ($script:WFormat -eq 'html') {
    $hc = {
      param($c, $isHead)
      $text = ''; $fill = ''; $color = ''; $bold = $false; $align = ''
      if ($c -is [hashtable]) { $text = [string]$c.text; $fill = [string]$c.fill; $color = [string]$c.color; $bold = [bool]$c.bold; $align = [string]$c.align } else { $text = [string]$c }
      $st = ''
      if ($fill) { $st += "background:#$fill;" }; if ($color) { $st += "color:#$color;" }; if ($bold) { $st += 'font-weight:700;' }
      if ($align) { $st += "text-align:$align;" }
      $t = if ($isHead) { 'th' } else { 'td' }
      return "<$t style=`"$st`">" + ((($text -split "`r?`n") | ForEach-Object { WH $_ }) -join '<br>') + "</$t>"
    }
    $x = "<table style=`"font-size:$($FontSize / 2)pt`"><colgroup>" + (($Widths | ForEach-Object { "<col style=`"width:$([Math]::Round(100 * $_ / $total, 2))%`">" }) -join '') + '</colgroup>'
    if (-not $NoHeader -and $Header) { $x += '<thead><tr>' + ((@($Header) | ForEach-Object { & $hc $_ $true }) -join '') + '</tr></thead>' }
    $rowList = @($Rows)
    if ($rowList.Count -gt 0 -and -not ($rowList[0] -is [array])) { $rowList = @(, $rowList) }
    $x += '<tbody>'
    foreach ($row in $rowList) { $cells = @($row); $x += '<tr>'; for ($i = 0; $i -lt $Widths.Count; $i++) { $x += & $hc $(if ($i -lt $cells.Count) { $cells[$i] } else { '' }) $false }; $x += '</tr>' }
    return $x + '</tbody></table>'
  }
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

# A coloured box with a bold title line and a short text (the verdict of the dashboard).
function WBanner([string]$Title, [string]$Text, [string]$Color, [string]$Fill) {
  if ($script:WFormat -eq 'html') { return "<div class=`"banner`" style=`"border-left:5pt solid #$Color;background:#$Fill`"><div class=`"bt`" style=`"color:#$Color`">$(WH $Title)</div><div class=`"bx`">$(WH $Text)</div></div>" }
  $cell = "<w:tc><w:tcPr><w:tcW w:w=`"9638`" w:type=`"dxa`"/><w:tcBorders><w:left w:val=`"single`" w:sz=`"36`" w:space=`"0`" w:color=`"$Color`"/></w:tcBorders><w:shd w:val=`"clear`" w:color=`"auto`" w:fill=`"$Fill`"/><w:tcMar><w:top w:w=`"120`" w:type=`"dxa`"/><w:left w:w=`"200`" w:type=`"dxa`"/><w:bottom w:w=`"120`" w:type=`"dxa`"/></w:tcMar></w:tcPr>" +
    "<w:p><w:pPr><w:spacing w:before=`"0`" w:after=`"40`"/></w:pPr>$(WR $Title -Bold -Color $Color -Size 30)</w:p><w:p><w:pPr><w:spacing w:before=`"0`" w:after=`"0`"/></w:pPr>$(WR $Text -Size 19 -Color '344054')</w:p></w:tc>"
  return "<w:tbl><w:tblPr><w:tblW w:w=`"9638`" w:type=`"dxa`"/><w:tblLayout w:type=`"fixed`"/><w:tblBorders><w:top w:val=`"nil`"/><w:left w:val=`"nil`"/><w:bottom w:val=`"nil`"/><w:right w:val=`"nil`"/><w:insideH w:val=`"nil`"/><w:insideV w:val=`"nil`"/></w:tblBorders></w:tblPr><w:tblGrid><w:gridCol w:w=`"9638`"/></w:tblGrid><w:tr>$cell</w:tr></w:tbl>" + (WP '' -After 120)
}
# A row of figure tiles: @(@{ n; l; color; fill }). The label may have a second line.
function WTiles($Tiles) {
  $t = @($Tiles); $gap = 120; $w = [int][Math]::Floor((9638 - $gap * ($t.Count - 1)) / $t.Count)
  if ($script:WFormat -eq 'html') {
    $x = '<table class="tiles"><tr>'
    foreach ($k in $t) {
      $parts = ([string]$k.l) -split "`n"; $sub = ''
      if ($parts.Count -gt 1) { $sub = '<div class="s">' + (WH $parts[1]) + '</div>' }
      $x += '<td style="background:#' + $k.fill + '"><div class="n" style="color:#' + $k.color + '">' + (WH ([string]$k.n)) + '</div><div class="l">' + (WH $parts[0]) + '</div>' + $sub + '</td>'
    }
    return $x + '</tr></table>'
  }
  $grid = ''; $cells = ''
  for ($i = 0; $i -lt $t.Count; $i++) {
    $k = $t[$i]; $parts = ([string]$k.l) -split "`n"
    if ($i) { $grid += "<w:gridCol w:w=`"$gap`"/>"; $cells += "<w:tc><w:tcPr><w:tcW w:w=`"$gap`" w:type=`"dxa`"/></w:tcPr><w:p/></w:tc>" }
    $grid += "<w:gridCol w:w=`"$w`"/>"
    $cells += "<w:tc><w:tcPr><w:tcW w:w=`"$w`" w:type=`"dxa`"/><w:shd w:val=`"clear`" w:color=`"auto`" w:fill=`"$($k.fill)`"/><w:tcMar><w:top w:w=`"140`" w:type=`"dxa`"/><w:bottom w:w=`"140`" w:type=`"dxa`"/></w:tcMar></w:tcPr>" +
      "<w:p><w:pPr><w:jc w:val=`"center`"/><w:spacing w:before=`"0`" w:after=`"0`"/></w:pPr>$(WR ([string]$k.n) -Bold -Color $k.color -Size 52)</w:p>" +
      "<w:p><w:pPr><w:jc w:val=`"center`"/><w:spacing w:before=`"0`" w:after=`"0`"/></w:pPr>$(WR $parts[0] -Bold -Color '344054' -Size 17)</w:p>" +
      $(if ($parts.Count -gt 1) { '<w:p><w:pPr><w:jc w:val="center"/><w:spacing w:before="0" w:after="0"/></w:pPr>' + (WR $parts[1] -Color '667085' -Size 14) + '</w:p>' } else { '' }) + '</w:tc>'
  }
  return "<w:tbl><w:tblPr><w:tblW w:w=`"9638`" w:type=`"dxa`"/><w:tblLayout w:type=`"fixed`"/><w:tblBorders><w:top w:val=`"nil`"/><w:left w:val=`"nil`"/><w:bottom w:val=`"nil`"/><w:right w:val=`"nil`"/><w:insideH w:val=`"nil`"/><w:insideV w:val=`"nil`"/></w:tblBorders><w:tblCellMar><w:left w:w=`"40`" w:type=`"dxa`"/><w:right w:w=`"40`" w:type=`"dxa`"/></w:tblCellMar></w:tblPr><w:tblGrid>$grid</w:tblGrid><w:tr>$cells</w:tr></w:tbl>" + (WP '' -After 160)
}
# A horizontal bar of coloured parts, one per result: @(@{ n; fill; label }). Width in twips.
function WBar($Segments, [int]$Width = 9638) {
  $s = @($Segments | Where-Object { $_.n -gt 0 }); if (-not $s.Count) { return '' }
  $tot = 0; foreach ($q in $s) { $tot += [int]$q.n }
  $min = 420; $ws = @($s | ForEach-Object { [Math]::Max($min, [int]($Width * $_.n / $tot)) }); $over = ($ws | Measure-Object -Sum).Sum - $Width
  if ($over -ne 0) { $big = [array]::IndexOf($ws, ($ws | Measure-Object -Maximum).Maximum); $ws[$big] -= $over }
  if ($script:WFormat -eq 'html') {
    $x = '<table class="bar"><tr>'
    for ($i = 0; $i -lt $s.Count; $i++) { $x += "<td style=`"width:$([Math]::Round(100 * $ws[$i] / $Width, 2))%;background:#$($s[$i].fill)`">$($s[$i].n)</td>" }
    return $x + '</tr></table>'
  }
  $grid = ''; $cells = ''
  for ($i = 0; $i -lt $s.Count; $i++) {
    $grid += "<w:gridCol w:w=`"$($ws[$i])`"/>"
    $cells += "<w:tc><w:tcPr><w:tcW w:w=`"$($ws[$i])`" w:type=`"dxa`"/><w:shd w:val=`"clear`" w:color=`"auto`" w:fill=`"$($s[$i].fill)`"/></w:tcPr><w:p><w:pPr><w:jc w:val=`"center`"/><w:spacing w:before=`"40`" w:after=`"40`"/></w:pPr>$(WR ([string]$s[$i].n) -Bold -Color 'FFFFFF' -Size 18)</w:p></w:tc>"
  }
  return "<w:tbl><w:tblPr><w:tblW w:w=`"$Width`" w:type=`"dxa`"/><w:tblLayout w:type=`"fixed`"/><w:tblBorders><w:top w:val=`"nil`"/><w:left w:val=`"nil`"/><w:bottom w:val=`"nil`"/><w:right w:val=`"nil`"/><w:insideH w:val=`"nil`"/><w:insideV w:val=`"single`" w:sz=`"12`" w:space=`"0`" w:color=`"FFFFFF`"/></w:tblBorders><w:tblCellMar><w:left w:w=`"0`" w:type=`"dxa`"/><w:right w:w=`"0`" w:type=`"dxa`"/></w:tblCellMar></w:tblPr><w:tblGrid>$grid</w:tblGrid><w:tr>$cells</w:tr></w:tbl>" + (WP '' -After 40)
}

# ---------------------------------------------------------------- the report
function New-RRWordReport([string]$RunDir, $Suggestion, [ValidateSet('pdf', 'docx')][string]$Format = 'docx') {
  $script:WFormat = if ($Format -eq 'pdf') { 'html' } else { 'docx' }
  try { return (New-RRReportBody $RunDir $Suggestion $Format) } finally { $script:WFormat = 'docx' }
}
function New-RRPdfReport([string]$RunDir, $Suggestion) { return (New-RRWordReport $RunDir $Suggestion 'pdf') }

# Microsoft Edge (Chromium), used without a window to print the HTML report to PDF.
function Find-RREdge {
  $c = @()
  try { $c += [string](Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\App Paths\msedge.exe' -ErrorAction Stop).'(default)' } catch { }
  $c += @((Join-Path ${env:ProgramFiles(x86)} 'Microsoft\Edge\Application\msedge.exe'), (Join-Path $env:ProgramFiles 'Microsoft\Edge\Application\msedge.exe'), (Join-Path $env:LOCALAPPDATA 'Microsoft\Edge\Application\msedge.exe'))
  foreach ($p in $c) { if ($p -and (Test-Path -LiteralPath $p)) { return $p } }
  return $null
}

function New-RRReportBody([string]$RunDir, $Suggestion, [string]$Format) {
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
  $names = @('Passed', 'Passed on UI, DB Not Verified', 'Failed', 'Blocked', 'Needs investigation', 'Not run')
  $mode = [string]$run.mode
  $modeText = switch ($mode) { 'A' { 'Mode A: Execute Full Regression (screen and database checks)' } 'B' { 'Mode B: Execute Without DB Checks (no database connection)' } default { 'Not recorded (run made before the execution modes)' } }
  # Database validation coverage of the automatic results (kept apart from the screen result).
  $cov = @{ cases = 0; ui = 0; dbChecks = 0; dbQueries = 0; nv = 0; nvCases = 0 }
  foreach ($c in $cases) { $r0 = $results[[string]$c.id]; if ($r0 -and $r0.auto -and $r0.auto.coverage) { $v = $r0.auto.coverage; $cov.cases++; $cov.ui += [int]$v.uiChecks; $cov.dbChecks += [int]$v.dbChecks; $cov.dbQueries += [int]$v.dbQueries; $n = @($v.notVerified).Count; $cov.nv += $n; if ($n) { $cov.nvCases++ } } }
  $count = { param($list, $o) @($list | Where-Object { (& $outcomeOf $_) -eq $o }).Count }

  $b = New-Object System.Text.StringBuilder
  $add = { param($x) [void]$b.Append($x) }

  $done = @($cases | Where-Object { & $outcomeOf $_ }).Count
  # ===== Simple report (2026-12-20): 1 dashboard, 2 what needs attention, 3 all cases, 4 case details,
  # then the technical appendix. Every figure is counted from the run files.
  $autoCodes = @(); if (Get-Command Get-RRAutoCases -ErrorAction SilentlyContinue) { try { $autoCodes = @(Get-RRAutoCases | ForEach-Object { [string]$_.code }) } catch { } }
  $isAuto = { param($c) $r = & $res $c; ($autoCodes -contains [string]$c.code) -or ($r -and $r.auto) }
  $label = @{ 'Passed' = 'Passed'; 'Passed on UI, DB Not Verified' = 'Passed (screen only)'; 'Failed' = 'Failed'; 'Blocked' = 'Blocked'; 'Needs investigation' = 'Needs a look'; 'Not run' = 'Not run'; '' = 'Not done yet' }
  $pill = { param($o) $o = [string]$o; @{ text = $label[$o]; fill = $script:WFills[$o]; color = $script:WColors[$o]; bold = $true; align = 'center' } }
  $short = { param($t, [int]$n = 160) $t = ([string]$t -replace '\s+', ' ').Trim(); if ($t.Length -gt $n) { $t.Substring(0, $n - 3).TrimEnd() + '...' } else { $t } }
  # The note of a result without the lines the tables already show.
  $clean = {
    param($t)
    $keep = @()
    foreach ($l in (([string]$t) -split "`r?`n")) {
      $l = $l.Trim()
      if (-not $l) { continue }
      if ($l -match '^Automatic run \d' -or $l -match '^\d+ DB check\(s\) were not made' -or $l -match '^Checked OK:' -or $l -match '^Mode B: every screen check passed' -or $l -match '^Mode B: every check of this case is a database check') { continue }
      $keep += $l
    }
    ($keep -join ' ') -replace 'invoice \.', 'invoice number not read (mode B)'
  }
  $why = { param($c) $r = & $res $c; $t = & $clean $r.comment; if (-not $t -and $r -and [string]$r.outcome -eq 'Not run' -and [string]$r.comment -match 'Mode B: every check of this case is a database check') { $t = 'Mode B: every check of this case is a database check; run it in mode A.' }; if (-not $t) { $t = [string]$r.comment }; & $short $t }
  $W = 9638
  $nOf = { param($o) & $count $cases $o }
  $nP = & $nOf 'Passed'; $nU = & $nOf 'Passed on UI, DB Not Verified'; $nF = & $nOf 'Failed'; $nB = & $nOf 'Blocked'; $nN = & $nOf 'Needs investigation'; $nR = & $nOf 'Not run'
  $nOpen = $cases.Count - $done
  $autoCases = @($cases | Where-Object { & $isAuto $_ }); $manCases = @($cases | Where-Object { -not (& $isAuto $_) })
  $autoDone = @($autoCases | Where-Object { & $outcomeOf $_ }).Count; $manDone = @($manCases | Where-Object { & $outcomeOf $_ }).Count

  # ---------- page 1: dashboard
  & $add (WP @((WR 'MAC1 Regression Report' -Bold -Size 44 -Color '172033')) -After 20)
  & $add (WP @((WR "Build $($run.build)   |   $levelName   |   $(if ($mode -eq 'B') { 'Mode B: screen checks only' } elseif ($mode -eq 'A') { 'Mode A: screen and database' } else { 'Mode not recorded' })   |   $(([string]$run.updatedAt) -replace ':\d\d$', '')   |   $($run.tester)" -Size 20 -Color '475467')) -After 160)
  $final = if ($run.decision -and $run.decision.final) { [string]$run.decision.final } else { '' }
  $sugText = if ($Suggestion -and $Suggestion.text) { [string]$Suggestion.text } else { '' }
  $verdict = if ($final) { $final } elseif ($sugText) { $sugText } else { 'No decision yet' }
  $vColor = if ($nF -or $verdict -match '(?i)no-go') { 'C42B2B' } elseif ($nN -or $nB -or $nOpen -or $verdict -match '(?i)condition|not complete|no decision') { 'B06F12' } else { '1A7F45' }
  $vFill = @{ 'C42B2B' = 'FDEAEA'; 'B06F12' = 'FDF6E8'; '1A7F45' = 'E4F4EA' }[$vColor]
  $vWhy = @()
  $vWhy += $(if ($nF) { "$nF case(s) failed." } else { 'No case failed.' })
  if ($nN -or $nB) { $vWhy += "$($nN + $nB) case(s) need a look." }
  $vWhy += "$autoDone of $($autoCases.Count) automatic case(s) done by the tool$(if ($nR) { " ($nR not run in this mode)" })."
  if ($manCases.Count) { $vWhy += "$manDone of $($manCases.Count) manual case(s) done." }
  if ($nOpen) { $vWhy += "$nOpen case(s) still have no result." }
  & $add (WBanner "$(if ($final) { 'Decision' } else { 'Suggested' }): $verdict" ($vWhy -join ' ') $vColor $vFill)
  & $add (WTiles @(
      @{ n = $cases.Count; l = 'Cases in the run'; color = '172033'; fill = 'F2F4F7' }
      @{ n = $nP + $nU; l = "Passed$(if ($nU) { "`n$nU on the screen only" })"; color = '1A7F45'; fill = 'E4F4EA' }
      @{ n = $nF; l = 'Failed'; color = $(if ($nF) { 'C42B2B' } else { '98A2B3' }); fill = $(if ($nF) { 'FDEAEA' } else { 'F6F7F9' }) }
      @{ n = $nN + $nB; l = 'Need a look'; color = $(if ($nN + $nB) { 'B06F12' } else { '98A2B3' }); fill = $(if ($nN + $nB) { 'FCF1DC' } else { 'F6F7F9' }) }
      @{ n = $nR + $nOpen; l = "Not done`n$nR not run, $nOpen open"; color = '475467'; fill = 'EEF0F3' }))
  & $add (WP @((WR 'Results of all cases' -Bold -Size 20)) -After 40 -KeepNext)
  $seg = @()
  foreach ($o in @('Passed', 'Passed on UI, DB Not Verified', 'Failed', 'Needs investigation', 'Blocked', 'Not run', '')) { $n = if ($o) { & $nOf $o } else { $nOpen }; if ($n) { $seg += @{ n = $n; fill = $(if ($o) { $script:WColors[$o] } else { 'D0D5DD' }); label = $label[$o] } } }
  & $add (WBar $seg $W)
  & $add (WP @(($seg | ForEach-Object { WR "$([char]0x25A0) $($_.label) $($_.n)    " -Color $(if ($_.fill -eq 'D0D5DD') { '98A2B3' } else { $_.fill }) -Size 16 })) -After 160)
  # automatic and manual
  & $add (WP @((WR 'Who did the cases' -Bold -Size 20)) -After 40 -KeepNext)
  $am = @(
    , @(@{ text = 'Automatic (the tool)'; bold = $true }, @{ text = [string]$autoCases.Count; align = 'center' }, @{ text = [string](@($autoCases | Where-Object { (& $outcomeOf $_) -like 'Passed*' }).Count); align = 'center'; color = '1A7F45'; bold = $true }, @{ text = [string](@($autoCases | Where-Object { (& $outcomeOf $_) -eq 'Failed' }).Count); align = 'center' }, @{ text = [string](@($autoCases | Where-Object { (& $outcomeOf $_) -in @('Needs investigation', 'Blocked') }).Count); align = 'center' }, @{ text = [string](@($autoCases | Where-Object { (& $outcomeOf $_) -eq 'Not run' }).Count); align = 'center' }, @{ text = [string](@($autoCases | Where-Object { -not (& $outcomeOf $_) }).Count); align = 'center' })
    , @(@{ text = 'Manual (the tester)'; bold = $true }, @{ text = [string]$manCases.Count; align = 'center' }, @{ text = [string](@($manCases | Where-Object { (& $outcomeOf $_) -like 'Passed*' }).Count); align = 'center'; color = '1A7F45'; bold = $true }, @{ text = [string](@($manCases | Where-Object { (& $outcomeOf $_) -eq 'Failed' }).Count); align = 'center' }, @{ text = [string](@($manCases | Where-Object { (& $outcomeOf $_) -in @('Needs investigation', 'Blocked') }).Count); align = 'center' }, @{ text = [string](@($manCases | Where-Object { (& $outcomeOf $_) -eq 'Not run' }).Count); align = 'center' }, @{ text = [string](@($manCases | Where-Object { -not (& $outcomeOf $_) }).Count); align = 'center' }))
  & $add (WTable @('', 'Cases', 'Passed', 'Failed', 'Need a look', 'Not run', 'Open') $am @(2638, 1000, 1200, 1200, 1300, 1150, 1150) -FontSize 17)
  # results by area
  & $add (WP @((WR 'Results by area' -Bold -Size 20)) -After 40 -KeepNext)
  $areas = @($cases | ForEach-Object { [string]$_.groupName } | Select-Object -Unique)
  $ar = foreach ($a in $areas) {
    $lc = @($cases | Where-Object { [string]$_.groupName -eq $a })
    $p = @($lc | Where-Object { (& $outcomeOf $_) -like 'Passed*' }).Count; $f = @($lc | Where-Object { (& $outcomeOf $_) -eq 'Failed' }).Count
    $k = @($lc | Where-Object { (& $outcomeOf $_) -in @('Needs investigation', 'Blocked') }).Count; $nd = $lc.Count - $p - $f - $k
    $st = if ($f) { @{ text = 'Has failures'; fill = 'FDEAEA'; color = 'C42B2B'; bold = $true; align = 'center' } } elseif ($k) { @{ text = 'Needs a look'; fill = 'FCF1DC'; color = 'B06F12'; bold = $true; align = 'center' } } elseif ($p -eq $lc.Count) { @{ text = 'All passed'; fill = 'E4F4EA'; color = '1A7F45'; bold = $true; align = 'center' } } elseif ($p) { @{ text = 'Partly done'; fill = 'E0F2F7'; color = '0E7490'; bold = $true; align = 'center' } } else { @{ text = 'Not done'; fill = 'EEF0F3'; color = '667085'; bold = $true; align = 'center' } }
    , @(@{ text = $(if ($a) { $a } else { 'Other' }); bold = $true }, @{ text = [string]$lc.Count; align = 'center' }, @{ text = [string]$p; align = 'center'; color = $(if ($p) { '1A7F45' }); bold = [bool]$p }, @{ text = [string]$f; align = 'center'; color = $(if ($f) { 'C42B2B' }); bold = [bool]$f }, @{ text = [string]$k; align = 'center' }, @{ text = [string]$nd; align = 'center' }, $st)
  }
  & $add (WTable @('Area', 'Cases', 'Passed', 'Failed', 'Need a look', 'Not done', 'Status') $ar @(3138, 900, 1000, 1000, 1200, 1100, 1300) -FontSize 16)
  & $add (WP "Passed (screen only): the screen checks passed and the database was not checked, because the run was in mode B. Not done: not run in this mode, or no result yet." 'Small')

  # ---------- page 2: what needs attention
  & $add (WP '1. What needs attention' 'Heading1' -KeepNext -PageBreakBefore)
  $failed = @($cases | Where-Object { (& $outcomeOf $_) -eq 'Failed' })
  $look = @($cases | Where-Object { (& $outcomeOf $_) -in @('Needs investigation', 'Blocked') })
  if (-not $failed.Count -and -not $look.Count) { & $add (WBanner 'Nothing failed' 'No case failed, and no result needs investigation.' '1A7F45' 'E4F4EA') }
  if ($failed.Count) {
    & $add (WP 'Failed' 'Heading2' -KeepNext)
    $fr = foreach ($c in $failed) {
      $r = & $res $c
      $bad = @($r.auto.checks | Where-Object { $_ -and -not $_.ok } | ForEach-Object { "$($_.what): expected $($_.expected), actual $($_.actual)" })
      , @(@{ text = "$($c.code)`n$($c.title)"; bold = $true }, $(if ($bad.Count) { $bad -join "`n" } else { & $why $c }), $(if ($r.bug -and $r.bug.title) { "$($r.bug.title)`n$($r.bug.severity)" } else { 'not written yet' }))
    }
    & $add (WTable @('Case', 'What differs', 'Bug draft') $fr @(2800, 4238, 2600) -FontSize 16)
    & $add (WP 'Bug drafts are not saved on Azure DevOps by the tool: QA reviews and saves the real bugs.' 'Small')
  }
  if ($look.Count) {
    & $add (WP 'Needs a look' 'Heading2' -KeepNext)
    $lr = foreach ($c in $look) { , @(@{ text = "$($c.code)`n$($c.title)"; bold = $true }, (& $pill (& $outcomeOf $c)), (& $why $c)) }
    & $add (WTable @('Case', 'Result', 'Why') $lr @(2800, 1500, 5338) -FontSize 16)
  }
  $todo = @($cases | Where-Object { -not (& $outcomeOf $_) })
  if ($todo.Count) {
    & $add (WP "Still to do ($($todo.Count))" 'Heading2' -KeepNext)
    $tr = foreach ($c in $todo) { $r = & $res $c; , @(@{ text = $c.code; bold = $true }, $c.title, $(if (& $isAuto $c) { if ($r -and ($r.comment -or @($r.evidence).Count)) { 'Automatic part done: finish by hand' } else { 'Automatic: not run yet' } } else { 'Manual' })) }
    & $add (WTable @('Case', 'Title', 'Who') $tr @(1700, 5338, 2600) -FontSize 16)
  }
  $nrc = @($cases | Where-Object { (& $outcomeOf $_) -eq 'Not run' })
  if ($nrc.Count) {
    & $add (WP "Not run in this run ($($nrc.Count))" 'Heading2' -KeepNext)
    $nr = foreach ($c in $nrc) { , @(@{ text = $c.code; bold = $true }, $c.title, (& $why $c)) }
    & $add (WTable @('Case', 'Title', 'Why') $nr @(1700, 3300, 4638) -FontSize 16)
  }
  if ($Suggestion -and @($Suggestion.reasons).Count) {
    & $add (WP 'Why this suggestion' 'Heading2' -KeepNext)
    foreach ($rs in @($Suggestion.reasons)) { if ($rs) { & $add (WP @("$([char]0x2022)  $rs") 'Bullet') } }
  }

  # ---------- page 3: all cases
  & $add (WP '2. All cases' 'Heading1' -KeepNext -PageBreakBefore)
  $all = foreach ($c in $cases) {
    $o = & $outcomeOf $c; $r = & $res $c
    $note = if ($o -like 'Passed*') { $k = @($r.auto.checks | Where-Object { $_ }); if ($k.Count) { "$(@($k | Where-Object { $_.ok }).Count) of $($k.Count) screen check(s) OK$(if ($o -ne 'Passed') { '; database not checked' })" } else { & $short (& $clean $r.comment) 90 } } elseif ($o) { & $short (& $why $c) 130 } elseif (& $isAuto $c) { 'automatic' } else { 'manual' }
    , @(@{ text = $c.code; bold = $true }, $c.title, (& $pill $o), $note)
  }
  & $add (WTable @('Case', 'Title', 'Result', 'Note') $all @(1500, 3600, 1600, 2938) -FontSize 15)

  # ---------- case details
  $withRes = @($cases | Where-Object { $r = & $res $_; $r -and ($r.outcome -or @($r.evidence).Count -or @($r.db).Count -or $r.comment) })
  if ($withRes.Count) { & $add (WP '3. Case details' 'Heading1' -KeepNext -PageBreakBefore) }
  foreach ($c in $withRes) {
    $r = & $res $c
    $o = [string]$r.outcome
    & $add (WP @((WR "$($c.code)  " -Bold -Color '2459C7'), (WR ([string]$c.title) -Bold)) 'Heading2' -KeepNext)
    & $add (WP @((WR " $($label[$o]) " -Bold -Color $script:WColors[$o]), (WR "   $($c.groupName)   |   DevOps $($c.id)$(if ($r.auto -and $r.auto.finishedAt) { '   |   ' + $r.auto.finishedAt })" -Color '667085' -Size 17)) -After 60 -KeepNext)
    $checks = @($r.auto.checks | Where-Object { $_ })
    if ($checks.Count) {
      $cr = foreach ($k in $checks) { , @([string]$k.what, @{ text = [string]$k.expected; align = 'right' }, @{ text = [string]$k.actual; align = 'right' }, @{ text = $(if ($k.ok) { 'OK' } else { 'Differs' }); bold = $true; color = $(if ($k.ok) { '1A7F45' } else { 'C42B2B' }); fill = $(if ($k.ok) { 'E4F4EA' } else { 'FDEAEA' }); align = 'center' }) }
      & $add (WTable @('Check', 'Expected', 'Actual', '') $cr @(4838, 1900, 1900, 1000) -FontSize 16)
    }
    $note = & $clean $r.comment
    if ($note) { & $add (WP $note 'Note') }
    $nv = @(); if ($r.auto -and $r.auto.coverage) { $nv = @($r.auto.coverage.notVerified) }
    if ($nv.Count -and $mode -eq 'B') { & $add (WP "Database not checked (mode B): $($nv -join ', ')." 'Small') }
    if ($o -eq 'Failed' -and $r.bug -and $r.bug.title) { & $add (WP @((WR 'Bug draft: ' -Bold -Color 'C42B2B'), "$($r.bug.title) ($($r.bug.severity))")) }
    foreach ($e in @($r.evidence)) {
      if (-not $e -or -not $e.file) { continue }
      $path = Join-Path $RunDir (([string]$e.file) -replace '/', '\')
      if (-not (Test-Path -LiteralPath $path)) { continue }
      $media.Add($path)
      $rid = "rIdImg$($media.Count)"
      $img = $null; $w = 1600; $hgt = 900
      try { $bytes = [IO.File]::ReadAllBytes($path); $ms = New-Object IO.MemoryStream (, $bytes); $img = [System.Drawing.Image]::FromStream($ms); $w = $img.Width; $hgt = $img.Height; $img.Dispose(); $ms.Dispose() } catch { }
      if ($script:WFormat -eq 'html') {
        $rel = (([string]$e.file) -replace '\\', '/')
        & $add (WP @("<img src=`"$(WH $rel)`" alt=`"`">") 'Figure')
        & $add (WP @((WR "$($e.caption)" -Size 16), (WR "   $([IO.Path]::GetFileName($path)), $($e.at)" -Size 15 -Color '98A2B3')) 'Caption')
        continue
      }
      $cxE = [int64]5900000; $cyE = [int64]($cxE * $hgt / [Math]::Max(1, $w))
      if ($cyE -gt 7600000) { $cyE = 7600000; $cxE = [int64]($cyE * $w / [Math]::Max(1, $hgt)) }
      $script:WDocPr++
      $drawing = "<w:r><w:drawing><wp:inline distT=`"0`" distB=`"0`" distL=`"0`" distR=`"0`"><wp:extent cx=`"$cxE`" cy=`"$cyE`"/><wp:docPr id=`"$($script:WDocPr)`" name=`"Picture $($script:WDocPr)`"/><a:graphic xmlns:a=`"http://schemas.openxmlformats.org/drawingml/2006/main`"><a:graphicData uri=`"http://schemas.openxmlformats.org/drawingml/2006/picture`"><pic:pic xmlns:pic=`"http://schemas.openxmlformats.org/drawingml/2006/picture`"><pic:nvPicPr><pic:cNvPr id=`"$($script:WDocPr)`" name=`"$(WX ([IO.Path]::GetFileName($path)))`"/><pic:cNvPicPr/></pic:nvPicPr><pic:blipFill><a:blip r:embed=`"$rid`"/><a:stretch><a:fillRect/></a:stretch></pic:blipFill><pic:spPr><a:xfrm><a:off x=`"0`" y=`"0`"/><a:ext cx=`"$cxE`" cy=`"$cyE`"/></a:xfrm><a:prstGeom prst=`"rect`"><a:avLst/></a:prstGeom></pic:spPr></pic:pic></a:graphicData></a:graphic></wp:inline></w:drawing></w:r>"
      & $add (WP @($drawing) -After 20 -KeepNext)
      & $add (WP @((WR "$($e.caption)" -Size 16), (WR "   $([IO.Path]::GetFileName($path)), $($e.at)" -Size 15 -Color '98A2B3')) 'Caption')
    }
    $dbs = @($r.db | Where-Object { $_ })
    if ($dbs.Count) {
      $dr = foreach ($d in $dbs) {
        $params = @(); if ($d.params) { foreach ($p in $d.params.PSObject.Properties) { if ($p.Value) { $params += "$($p.Name) $($p.Value)" } } }
        , @([string]$d.title, ($params -join ', '), ((@($d.queries) | ForEach-Object { "$($_.title): $($_.total)" }) -join "`n"))
      }
      & $add (WP @((WR 'Database checks (read only)' -Bold -Size 18)) -After 20 -KeepNext)
      & $add (WTable @('Check', 'Values', 'Rows per query') $dr @(3000, 2600, 4038) -FontSize 15)
    }
  }

  # ---------- appendix: technical details
  $script:WLetter = 0; $letter = { $script:WLetter++; "$([char](64 + $script:WLetter))." }
  & $add (WP 'Appendix: technical details' 'Heading1' -KeepNext -PageBreakBefore)
  & $add (WP 'For QA: how the run was made. The pages before are the result.' 'Small')
  & $add (WP "$(& $letter) Run information" 'Heading2' -KeepNext)
  $info = @(
    @('Execution mode', $modeText), @('Build', "$($run.build)$(if ($ctx -and $ctx.mac1Version -and $ctx.mac1Version -ne $run.build) { " (MAC1 About shows $($ctx.mac1Version))" })"), @('Level', "$levelName ($($cases.Count) cases)"),
    @('Environment', "$($run.environment), $($run.company), branch $($run.branch)"),
    @('Database', $(if ($mode -eq 'B') { 'Not used (mode B): no connection and no SQL query' } else { "$($run.database) on $($run.server)" })),
    @('Database coverage', "$($cov.cases) automatic case(s): $($cov.ui) screen checks, $($cov.dbChecks) database checks ($($cov.dbQueries) queries), $($cov.nv) database check(s) not made"),
    @('Portal version', $(if ($run.portal) { [string]$run.portal } else { 'not given' })), @('Tester', [string]$run.tester), @('Computer', "$($run.computer) ($($run.windowsUser))"),
    @('Run folder', [string]$run.id), @('Started / last change', "$($run.createdAt) / $($run.updatedAt)"), @('Report created', $now.ToString('yyyy-MM-dd HH:mm'))
  )
  if ($status) {
    $dur = ''; try { $span = ([datetime]$status.updatedAt) - ([datetime]$status.startedAt); $dur = '{0} min {1} s' -f [int][Math]::Floor($span.TotalMinutes), $span.Seconds } catch { }
    $how = switch ([string]$status.state) { 'done' { 'finished' } 'stopped' { 'stopped' } 'noapp' { 'not started: MAC1 not installed' } 'error' { 'ended by an error' } default { [string]$status.state } }
    $info += , @('Automatic run', "$($status.finished) of $($status.total) case(s), $how, $dur")
  }
  $q = $null; if (Get-Command New-RRQuality -ErrorAction SilentlyContinue) { try { $q = New-RRQuality $RunDir } catch { } }
  if ($q) { $info += , @('Recovery', [string]$q.recovery.text); $info += , @('Evidence', [string]$q.evidence.text) }
  if ($ctx -and $ctx.plate) { $info += , @('QA vehicle', "$($ctx.plate)$(if ($ctx.visPlate) { ', VIS ' + $ctx.visPlate })") }
  if ($ctx -and $ctx.syncResult) { $info += , @('Sync in MAC1', [string]$ctx.syncResult) }
  if ($run.notes) { $info += , @('Notes', [string]$run.notes) }
  & $add (WTable $null ($info | ForEach-Object { , @(@{ text = $_[0]; bold = $true; color = '475467'; fill = 'F7F8FA' }, $_[1]) }) @(2600, 7038) -NoHeader -FontSize 16)

  & $add (WP "$(& $letter) Documents the run created in QA" 'Heading2' -KeepNext)
  $docs = @()
  if ($ctx) {
    foreach ($w in @($ctx.myWos)) { if ($w) { $docs += , @('Work order', [string]$w, '') } }
    foreach ($i in @($ctx.invoices)) { if ($i) { $docs += , @('Invoice', $(if ($i.no) { [string]$i.no } else { 'number not read (mode B)' }), ('{0:N2} incl. VAT, Cash {1:N2}' -f [decimal]$i.total, [decimal]$i.cash)) } }
    foreach ($rt in @($ctx.returns)) { if ($rt) { $docs += , @('Return (credit note)', $(if ($rt.no) { [string]$rt.no } else { 'number not read (mode B)' }), ('{0:N2}, Cash refund {1:N2}' -f [decimal]$rt.total, [decimal]$rt.cash)) } }
  }
  if ($docs.Count) { & $add (WTable @('Document', 'Number', 'Amount') $docs @(2600, 3300, 3738) -FontSize 16) } else { & $add (WP 'None recorded.' 'Small') }

  if ($status) {
    $events = @()
    foreach ($line in @($status.log)) {
      $l = [string]$line
      if ($l -match '(?i)Paused|free again|WARNING|could not|Recovered|MAC1 was closed|started again|cannot|not found|not in the catalog|Stopped|Close message|Message without|hung|not responding') { $events += $l }
    }
    & $add (WP "$(& $letter) Events during the run" 'Heading2' -KeepNext)
    if ($events.Count) {
      $evRows = foreach ($e in ($events | Select-Object -First 40)) { $m = [regex]::Match($e, '^(\d\d:\d\d:\d\d)\s+(.*)$'); if ($m.Success) { , @($m.Groups[1].Value, $m.Groups[2].Value.Trim()) } else { , @('', $e) } }
      & $add (WTable @('Time', 'What happened') $evRows @(1100, 8538) -FontSize 15)
    } else { & $add (WP 'Nothing special: no pause, warning or recovery.' 'Small') }
  }

  $exFile = Join-Path $RunDir 'auto\explore.json'
  if (Test-Path -LiteralPath $exFile) {
    $ex = $null; try { $ex = (Read-RRText $exFile) | ConvertFrom-Json } catch { }
    if ($ex) {
      $sm = $ex.summary
      & $add (WP "$(& $letter) Safe exploration" 'Heading2' -KeepNext)
      & $add (WP "$($ex.startedAt) to $($ex.finishedAt): $($sm.executed) action(s) run, $($sm.skipped) skipped, $($sm.findings) finding(s), $($sm.newFindings) new.$(if ($sm.notCompared) { " $($sm.notCompared) check(s) could not be compared (a figure was not read; not findings)." })$(if ($ex.stoppedReason) { ' Stopped: ' + $ex.stoppedReason })")
      $fr = foreach ($f in @($ex.findings)) { if ($f) { , @(@{ text = [string]$f.class; bold = $true; color = $(if ($f.class -in @('Confirmed Defect', 'Potential Risk')) { 'C42B2B' } elseif ($f.class -eq 'Unexpected Behavior') { 'B06F12' } else { '6A43C0' }) }, [string]$f.screen, "$($f.detail)`nexpected $($f.expected); actual $($f.actual)", $(if ($f.known) { [string]$f.known } elseif ($f.earlier) { [string]$f.earlier } else { 'new' })) } }
      if ($fr) { & $add (WTable @('Class', 'Screen', 'Detail', 'Known or new') $fr @(1700, 1800, 4338, 1800) -FontSize 14) }
    }
  }

  if ($q) {
    if (@($q.recommendations).Count) {
      & $add (WP "$(& $letter) Recommendations" 'Heading2' -KeepNext)
      $rc = foreach ($x in @($q.recommendations)) { , @(@{ text = [string]$x.priority; align = 'center' }, $x.text, $x.from) }
      & $add (WTable @('Priority', 'Recommendation', 'Based on') $rc @(900, 4800, 3938) -FontSize 15)
    }
  }

  $figs = @($run.figures | Where-Object { $_ })
  if ($figs.Count) {
    & $add (WP "$(& $letter) Executive Summary figures" 'Heading2' -KeepNext)
    $fnames = @($flow.figures)
    $fr = foreach ($f in $figs) { $cells = @(@{ text = "$($f.label)`n$($f.at)"; bold = $true }); foreach ($n in $fnames) { $cells += @{ text = [string]$f.values.$n; align = 'right' } }; , $cells }
    $wEach = [int][Math]::Floor(7900 / [Math]::Max(1, $fnames.Count))
    & $add (WTable (@('Snapshot') + $fnames) $fr (@(1600) + @($fnames | ForEach-Object { $wEach })) -FontSize 14)
  }
  & $add (WP "$(& $letter) Preparation checklist" 'Heading2' -KeepNext)
  $prep = @(); $ticked = 0
  if ($run.prep) { foreach ($p in $flow.preparation) { $v = $run.prep.($p.key); if ($v -and $v.done) { $ticked++ }; $prep += , @($p.text, $(if ($v -and $v.done) { @{ text = 'Done'; color = '1A7F45'; bold = $true } } else { @{ text = 'Not ticked'; color = '98A2B3' } }), $(if ($v) { [string]$v.note } else { '' })) } }
  if ($ticked) { & $add (WTable @('Item', 'Status', 'Note') $prep @(5600, 1300, 2738) -FontSize 15) }
  else { & $add (WP 'The preparation checklist was not filled in on the Prepare tab of this run.' 'Small') }

  if ($status -and @($status.log).Count) {
    & $add (WP "$(& $letter) Automatic run log" 'Heading2' -KeepNext)
    foreach ($line in @($status.log)) { & $add (WP @((WR ([string]$line) -Size 14)) 'Log') }
  }

  # ----- package
  if ($script:WFormat -eq 'html') {
    $edge = Find-RREdge
    if (-not $edge) { throw 'Microsoft Edge was not found on this PC: it is needed to make the PDF report.' }
    $safeB = ([string]$run.build) -replace '[^A-Za-z0-9.]', ''
    $stem = "MAC1_Regression_Report_$($safeB)_$($run.level)_$(if ($run.mode) { 'Mode' + $run.mode + '_' })$($now.ToString('yyyyMMdd-HHmm'))"
    $css = 'body{font-family:"Segoe UI",Arial,sans-serif;font-size:9.5pt;color:#1B2230;margin:0}h1{font-size:16pt;color:#172033;border-bottom:1px solid #D0D5DD;padding-bottom:4pt;margin:20pt 0 8pt;break-after:avoid}' +
      'h2{font-size:12pt;margin:14pt 0 4pt;break-after:avoid}p{margin:0 0 5pt}p.small{font-size:8pt;color:#667085}p.note{border-left:3px solid #D0D5DD;background:#F7F8FA;padding:4pt 8pt;font-size:8.5pt;white-space:normal}' +
      'p.caption{font-size:8pt;margin-bottom:10pt}p.bullet{margin:0 0 2pt 14pt}p.log{font-family:Consolas,monospace;font-size:7.5pt;color:#344054;margin:0}p.figure{margin:0 0 2pt;break-inside:avoid}p.figure img{max-width:100%;max-height:200mm;border:1px solid #D3D7DD}' +
      'table{width:100%;border-collapse:collapse;table-layout:fixed;margin:2pt 0 8pt;border:1px solid #D0D5DD}th,td{border:1px solid #E4E7EC;padding:2.5pt 4.5pt;vertical-align:top;overflow-wrap:anywhere}th{background:#EEF2F8;color:#344054;text-align:left}thead{display:table-header-group}tr{break-inside:avoid}' +
      '.banner{padding:8pt 12pt;margin:0 0 12pt}.banner .bt{font-size:15pt;font-weight:700}.banner .bx{font-size:9.5pt;color:#344054;margin-top:3pt}table.tiles{border:0;border-collapse:separate;border-spacing:6pt 0;margin:0 -6pt 12pt;width:calc(100% + 12pt)}table.tiles td{border:0;text-align:center;padding:9pt 3pt}table.tiles .n{font-size:24pt;font-weight:700;line-height:1.1}table.tiles .l{font-size:8.5pt;font-weight:700;color:#344054}table.tiles .s{font-size:7.5pt;color:#667085}table.bar{border:0;margin:0 0 3pt}table.bar td{border:0;border-right:2px solid #fff;color:#fff;font-weight:700;font-size:8.5pt;text-align:center;padding:3pt 0}' +
      '@page{size:A4;margin:16mm 16mm 18mm 16mm;@bottom-center{content:"MAC1 Release Regression Report  |  Build ' + (WH ([string]$run.build)) + ', ' + (WH $levelName) + '  |  Page " counter(page) " of " counter(pages);font-family:"Segoe UI",Arial;font-size:8pt;color:#667085}}'
    $html = "<!DOCTYPE html><html lang=`"en`"><head><meta charset=`"utf-8`"><title>$(WH "MAC1 Release Regression Report, build $($run.build)")</title><style>$css</style></head><body>" + $b.ToString() + '</body></html>'
    $htmlFile = Join-Path $RunDir "$stem.print.html"
    Write-RRText $htmlFile $html
    $pdf = Join-Path $RunDir "$stem.pdf"
    if (Test-Path -LiteralPath $pdf) { Remove-Item -LiteralPath $pdf -Force }
    $profileDir = Join-Path ([IO.Path]::GetTempPath()) ('rr_edge_' + [guid]::NewGuid().ToString('N'))
    $uri = ([Uri]$htmlFile).AbsoluteUri
    $edgeArgs = @('--headless=new', '--disable-gpu', '--no-first-run', '--no-default-browser-check', '--allow-file-access-from-files', "--user-data-dir=`"$profileDir`"", '--no-pdf-header-footer', "--print-to-pdf=`"$pdf`"", "`"$uri`"")
    try {
      $p = Start-Process -FilePath $edge -ArgumentList $edgeArgs -WindowStyle Hidden -PassThru
      if (-not $p.WaitForExit(120000)) { try { $p.Kill() } catch { }; throw 'Microsoft Edge did not finish the PDF within 2 minutes.' }
      for ($i = 0; $i -lt 20 -and -not (Test-Path -LiteralPath $pdf); $i++) { Start-Sleep -Milliseconds 250 }
      if (-not (Test-Path -LiteralPath $pdf) -or (Get-Item -LiteralPath $pdf).Length -lt 1000) { throw 'Microsoft Edge did not write the PDF report.' }
    } finally {
      Remove-Item -LiteralPath $profileDir -Recurse -Force -ErrorAction SilentlyContinue
      Remove-Item -LiteralPath $htmlFile -Force -ErrorAction SilentlyContinue
    }
    return @{ file = "$stem.pdf"; images = $media.Count; cases = $cases.Count }
  }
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
