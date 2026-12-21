# MAC1 Release Regression Runner: local web server on http://localhost (this PC only).
# Started by Start-Regression.bat. Close this window to stop the tool.
param([int]$Port = 4190, [switch]$NoBrowser)
$ErrorActionPreference = 'Stop'
$script:AppVersion = '1.1.0'
$script:AppDir = $PSScriptRoot
$script:Root = Split-Path $script:AppDir -Parent
$script:WebDir = Join-Path $script:AppDir 'web'
$script:DataDir = Join-Path $script:AppDir 'data'
$script:RunsDir = Join-Path $script:Root 'runs'
$script:ConfigDir = Join-Path $script:Root 'config'
foreach ($d in @($script:RunsDir, $script:ConfigDir)) { if (-not (Test-Path $d)) { New-Item -ItemType Directory -Force -Path $d | Out-Null } }

. (Join-Path $script:AppDir 'lib\Common.ps1')
. (Join-Path $script:AppDir 'lib\DevOps.ps1')
. (Join-Path $script:AppDir 'lib\Db.ps1')
. (Join-Path $script:AppDir 'lib\Capture.ps1')
. (Join-Path $script:AppDir 'lib\WordReport.ps1')
. (Join-Path $script:AppDir 'lib\Mac1.ps1')
. (Join-Path $script:AppDir 'lib\Mac1Local.ps1')
. (Join-Path $script:AppDir 'auto\Cases.ps1')
# Phase 3.6: quality intelligence for the reports (reads files only; the knowledge view needs the catalog reader).
. (Join-Path $script:AppDir 'auto\smart\Understand.ps1')
. (Join-Path $script:AppDir 'auto\smart\Session.ps1')
. (Join-Path $script:AppDir 'auto\smart\Knowledge.ps1')
. (Join-Path $script:AppDir 'lib\Quality.ps1')

# The automatic cases (code, flow, partial) for the page; their steps run in auto\Run-Auto.ps1.
function Get-RRAutoList {
  $items = foreach ($d in (Get-RRAutoCases)) { '{"code":' + (ConvertTo-RRJsonString $d.code) + ',"flow":' + (ConvertTo-RRJsonString $d.flow) + ',"partial":' + $(if ($d.partial) { 'true' } else { 'false' }) + ',"verified":' + $(if ($d.verified -eq $false) { 'false' } else { 'true' }) + '}' }
  return '[' + ($items -join ',') + ']'
}

function Get-RRRegressionPlan {
  $s = Get-RRSettings
  $f = Find-RRMac1Exe ([string]$s['mac1Process']) ([string]$s['mac1Exe'])
  $build = ''; $envNow = ''
  $pf = Join-Path $env:LOCALAPPDATA 'Minerets\MineretsMacOne\Settings\preferences.dat'
  if (Test-Path -LiteralPath $pf) { try { $t = [IO.File]::ReadAllText($pf); $m = [regex]::Match($t, '"LastAppVersion"\s*:\s*"([^"]*)"'); if ($m.Success) { $build = $m.Groups[1].Value } } catch { } }
  $envNow = Get-RRMac1Environment
  # The company MAC1 works on: the local company data written last.
  $company = ''
  $dd = Get-RRMac1DataDir
  $last = @(Get-ChildItem -LiteralPath $dd -Filter '*.db*' -ErrorAction SilentlyContinue | Sort-Object LastWriteTime -Descending)[0]
  if ($last) { $db = Join-Path $dd (($last.Name -split '\.db')[0] + '.db'); try { $r = [RRSqlite]::Query($db, 'select CompanyName from GenCompany limit 1', $null); if ($r.Count) { $company = ([string]$r[0][0]).Trim() } } catch { } }
  # The header of MAC1, when it is open on its dashboard, is the surest sign of the company.
  $fromHeader = $false
  if ($f.running) { try { Connect-RRMac1 ([string]$s['mac1Process']) '' 5 '' | Out-Null; $ui0 = Get-RRUi; $tabs0 = @($ui0 | Where-Object { $_.Type -eq 'Text' -and $_.CY -lt 360 -and $_.Name -and $_.Name.Trim() -in @('Overview', 'Sales', 'WO info', 'Cash', 'Inventory') } | ForEach-Object { $_.Name.Trim() } | Select-Object -Unique); if ($tabs0.Count -ge 4) { $hh = Get-RRHeaderActual $ui0; if ($hh.company) { $company = $hh.company; $fromHeader = $true } } } catch { } }
  $tester = [string]$s['testerName']
  if (-not $tester) { try { Add-Type -AssemblyName System.DirectoryServices.AccountManagement; $tester = [System.DirectoryServices.AccountManagement.UserPrincipal]::Current.DisplayName } catch { } }
  if (-not $tester) { $tester = $env:USERNAME }
  $mode = 'B'; $why = ''
  $cfgA = Test-RRConfig $s 'A'
  if ($company -and [string]$s['companyLabel'] -and $company -ne ([string]$s['companyLabel']).Trim()) { $why = "MAC1 is on '$company'; the QA database of the settings belongs to '$($s['companyLabel'])'." }
  elseif (-not $cfgA.ok) { $why = 'Mode A settings are not complete: ' + (@($cfgA.errors) -join ' ') }
  else { try { $c = Test-RRConnection $s 8; $mode = 'A'; $why = "The QA database $($c.database) is reachable." } catch { $why = 'The QA database is not reachable: ' + (Get-RRDbErrorText $_.Exception.Message) } }
  return @{ ok = $true; mac1 = @{ found = [bool]$f.found; path = $f.path; running = [bool]$f.running }; build = $build; environment = $envNow; envWanted = [string]$s['environmentLabel']; company = $(if ($fromHeader) { $company } else { '' }); companyGuess = $company; tester = $tester; mode = $mode; modeWhy = $why; computer = $env:COMPUTERNAME }
}

# Start run regression: the plan, a new run of the level with every case, and the automatic run of every
# automatic case in it (MAC1 user from Settings; its saved password is used when MAC1 asks to sign in).
function Start-RRRegression([string]$Level = 'Full') {
  $plan = Get-RRRegressionPlan
  if (-not $plan.mac1.found) { throw 'MAC1 is not installed on this PC.' }
  if ($plan.environment -and $plan.envWanted -and $plan.environment -ne $plan.envWanted) { throw "MAC1 points to the $($plan.environment) environment, not $($plan.envWanted)." }
  $alive = @(Get-ChildItem -LiteralPath $script:RunsDir -Directory -ErrorAction SilentlyContinue | Where-Object { ((Get-RRAutoState $_.FullName) | ConvertFrom-Json).alive })
  if ($alive.Count) { throw "An automatic run is already working: $($alive[0].Name)." }
  $s = Get-RRSettings
  $cs = (Read-RRText (Join-Path $script:DataDir 'cases.json')) | ConvertFrom-Json
  $flow = (Read-RRText (Join-Path $script:DataDir 'flow.json')) | ConvertFrom-Json
  $levels = switch ($Level) { 'Smoke' { @('Smoke') } 'Core' { @('Smoke', 'Core') } default { @('Smoke', 'Core', 'Full') } }
  $groups = @($flow.groups)
  $match = { param($code, $pat) if ($pat -eq '*') { return $true }; if ($pat.EndsWith('*')) { return $code.StartsWith($pat.Substring(0, $pat.Length - 1)) }; return $code -eq $pat }
  $list = foreach ($c in @($cs.cases | Where-Object { $levels -contains $_.level })) {
    $g = @($groups | Where-Object { @($_.match) -contains $c.code })[0]
    if (-not $g) { $g = @($groups | Where-Object { $gg = $_; @($gg.match | Where-Object { $_ -like '*`**' -and (& $match $c.code $_) }).Count })[0] }
    if (-not $g) { $g = $groups[-1] }
    $o = [ordered]@{}; foreach ($pp in $c.PSObject.Properties) { $o[$pp.Name] = $pp.Value }
    $o['group'] = $g.key; $o['groupName'] = $g.name
    $o['_gi'] = [array]::IndexOf(@($groups | ForEach-Object { $_.key }), $g.key); $o['_li'] = [array]::IndexOf($levels, [string]$c.level)
    [pscustomobject]$o
  }
  $list = @($list | Sort-Object _li, _gi, @{ e = { [regex]::Replace([string]$_.code, '\d+', { param($m) $m.Value.PadLeft(6, '0') }) } } | Select-Object * -ExcludeProperty _gi, _li)
  $now = Get-Date; $build = ([string]$plan.build) -replace '[^A-Za-z0-9.]', ''; if (-not $build) { $build = 'unknown' }
  $id = '{0}_{1}_{2}_{3}' -f $now.ToString('yyyyMMdd-HHmm'), $build, $Level, $plan.mode
  $dir = Get-RRRunDir $id
  if (Test-Path -LiteralPath (Join-Path $dir 'run.json')) { throw "The run $id exists already: wait a minute and start again." }
  New-Item -ItemType Directory -Force -Path $dir | Out-Null
  $stamp = $now.ToString('yyyy-MM-dd HH:mm:ss')
  $run = [ordered]@{ schema = 1; id = $id; mode = $plan.mode; createdAt = $stamp; updatedAt = $stamp; tester = $plan.tester; build = [string]$plan.build; portal = ''; level = $Level; vehicles = ''
    notes = "Started with Start regression. Mode $($plan.mode): $($plan.modeWhy)"
    company = $(if ($plan.company) { $plan.company } else { [string]$s['companyLabel'] }); branch = [string]$s['branchLabel']; environment = $(if ($plan.environment) { $plan.environment } else { [string]$s['environmentLabel'] })
    database = $(if ($plan.mode -eq 'B') { '' } else { [string]$s['sqlDatabase'] }); server = $(if ($plan.mode -eq 'B') { '' } else { [string]$s['sqlServer'] })
    computer = $env:COMPUTERNAME; windowsUser = $env:USERNAME
    casesSource = [ordered]@{ generatedAt = $cs.generatedAt; source = $cs.source; planVersion = '' }
    cases = $list; results = [ordered]@{}; prep = [ordered]@{}; figures = @(); figureChecks = @(); lastParams = [ordered]@{}; decision = [ordered]@{ final = ''; reason = ''; by = '' } }
  Write-RRText (Join-Path $dir 'run.json') (ConvertTo-Json -InputObject $run -Depth 12)
  $sum = [ordered]@{ id = $id; createdAt = $stamp; updatedAt = $stamp; tester = $plan.tester; build = [string]$plan.build; portal = ''; level = $Level; total = $list.Count; done = 0; passed = 0; failed = 0; blocked = 0; smokeFailed = 0; decision = ''; company = $run.company; mode = $plan.mode; uiPassed = 0; branch = $run.branch; environment = $run.environment }
  Write-RRText (Join-Path $dir 'summary.json') (ConvertTo-Json -InputObject $sum -Depth 4)
  $inRun = @($list | ForEach-Object { [string]$_.code })
  $codes = @(Get-RRAutoCases | Where-Object { $inRun -contains [string]$_.code } | ForEach-Object { [string]$_.code })
  if (-not $codes.Count) { throw 'No automatic case in this level.' }
  $script = Join-Path $script:AppDir 'auto\Run-Auto.ps1'
  $argList = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', "`"$script`"", '-RunDir', "`"$dir`"", '-RunId', $id, '-Build', "`"$build`"", '-Tester', "`"$(([string]$plan.tester) -replace '[^\w .@-]', '')`"", '-Codes', ($codes -join ','), '-Mode', $plan.mode)
  $p = Start-Process -FilePath 'powershell.exe' -ArgumentList $argList -WindowStyle Minimized -PassThru
  $autoDir = Join-Path $dir 'auto'; New-Item -ItemType Directory -Force -Path $autoDir | Out-Null
  Write-RRText (Join-Path $autoDir 'status.json') (ConvertTo-RRJson ([ordered]@{ state = 'starting'; pid = $p.Id; startedAt = $stamp; updatedAt = $stamp; current = ''; currentTitle = ''; total = $codes.Count; finished = 0; codes = $codes; log = @(); message = 'Starting MAC1...' }) 4)
  return @{ ok = $true; id = $id; pid = $p.Id; codes = $codes; plan = $plan; cases = $list.Count }
}

# The execution mode stored in a run (A or B); '' for runs made before the modes existed.
function Get-RRRunMode([string]$Dir) {
  return (Get-RRModeOf (Read-RRText (Join-Path $Dir 'run.json')))
}
function Get-RRModeOf([string]$RunJson) {
  if (-not $RunJson) { return '' }
  try { $m = [string](($RunJson | ConvertFrom-Json).mode) } catch { return '' }
  if ($m -in @('A', 'B')) { return $m }
  return ''
}

function Get-RRAutoState([string]$Dir) {
  $statusText = Read-RRText (Join-Path $Dir 'auto\status.json')
  $results = Read-RRText (Join-Path $Dir 'auto\results.json')
  $alive = $false
  if ($statusText) {
    $st = $statusText | ConvertFrom-Json
    if ($st.state -in @('running', 'starting') -and $st.pid) {
      $p = Get-Process -Id ([int]$st.pid) -ErrorAction SilentlyContinue
      $alive = [bool]($p -and $p.ProcessName -like 'powershell*')
    }
  }
  # A run-only MAC1 login left by a runner that did not start or ended early is removed (it is encrypted, but
  # it must not stay in the run folder or go into the run zip).
  if (-not $alive) { $lf = Join-Path $Dir 'auto\login.json'; if (Test-Path -LiteralPath $lf) { Remove-Item -LiteralPath $lf -Force -ErrorAction SilentlyContinue } }
  if (-not $statusText) { $statusText = 'null' }
  if (-not $results) { $results = '{}' }
  return '{"ok":true,"alive":' + $(if ($alive) { 'true' } else { 'false' }) + ',"status":' + $statusText + ',"results":' + $results + '}'
}
$Host.UI.RawUI.WindowTitle = 'MAC1 Regression Runner (close this window to stop)'

# ---------------------------------------------------------------- listener
$listener = $null
for ($p = $Port; $p -lt $Port + 10; $p++) {
  $l = New-Object System.Net.HttpListener
  $l.Prefixes.Add("http://localhost:$p/")
  try { $l.Start(); $listener = $l; $Port = $p; break } catch { $l.Close() }
}
if (-not $listener) { Write-Host "No free port between $Port and $($Port + 9). Close other copies of the tool and try again." -ForegroundColor Red; Read-Host 'Press Enter to close'; exit 1 }

$script:Token = [guid]::NewGuid().ToString('N')
$script:Origin = "http://localhost:$Port"
$startUrl = "$($script:Origin)/?t=$($script:Token)"
$script:Stop = $false

$mime = @{ '.html' = 'text/html; charset=utf-8'; '.js' = 'application/javascript; charset=utf-8'; '.css' = 'text/css; charset=utf-8';
           '.png' = 'image/png'; '.jpg' = 'image/jpeg'; '.svg' = 'image/svg+xml'; '.json' = 'application/json; charset=utf-8';
           '.csv' = 'text/csv; charset=utf-8'; '.sql' = 'text/plain; charset=utf-8'; '.tsv' = 'text/plain; charset=utf-8'; '.txt' = 'text/plain; charset=utf-8'; '.ico' = 'image/x-icon';
           '.docx' = 'application/vnd.openxmlformats-officedocument.wordprocessingml.document'; '.pdf' = 'application/pdf' }

function Send-RRBytes($Ctx, [byte[]]$Bytes, [string]$Type, [int]$Status = 200) {
  $res = $Ctx.Response
  $res.StatusCode = $Status
  $res.ContentType = $Type
  $res.Headers['Cache-Control'] = 'no-store'
  $res.Headers['X-Content-Type-Options'] = 'nosniff'
  $res.Headers['X-Frame-Options'] = 'DENY'
  $res.ContentLength64 = $Bytes.Length
  $res.OutputStream.Write($Bytes, 0, $Bytes.Length)
  $res.OutputStream.Close()
}
function Send-RRText($Ctx, [string]$Text, [string]$Type = 'text/plain; charset=utf-8', [int]$Status = 200) { Send-RRBytes $Ctx ([System.Text.Encoding]::UTF8.GetBytes($Text)) $Type $Status }
function Send-RRJsonText($Ctx, [string]$Json, [int]$Status = 200) { Send-RRText $Ctx $Json 'application/json; charset=utf-8' $Status }
function Send-RRJson($Ctx, $Obj, [int]$Status = 200) { Send-RRJsonText $Ctx (ConvertTo-RRJson $Obj) $Status }
function Send-RRError($Ctx, [string]$Message, [int]$Status = 400) { Send-RRJsonText $Ctx ('{"ok":false,"error":' + (ConvertTo-RRJsonString $Message) + '}') $Status }

function Read-RRBody($Ctx, [int]$MaxBytes = 40MB) {
  if ($Ctx.Request.ContentLength64 -gt $MaxBytes) { throw 'The request is too large.' }
  $sr = New-Object System.IO.StreamReader($Ctx.Request.InputStream, [System.Text.Encoding]::UTF8)
  try { return $sr.ReadToEnd() } finally { $sr.Close() }
}

function Send-RRFile($Ctx, [string]$BaseDir, [string]$Relative) {
  $rel = [System.Uri]::UnescapeDataString($Relative).Replace('/', '\').TrimStart('\')
  if (-not $rel -or $rel -match '\.\.' -or $rel -match ':') { Send-RRText $Ctx 'Not found' 'text/plain' 404; return }
  $full = [System.IO.Path]::GetFullPath((Join-Path $BaseDir $rel))
  $baseFull = [System.IO.Path]::GetFullPath($BaseDir).TrimEnd('\') + '\'
  if (-not $full.StartsWith($baseFull, [StringComparison]::OrdinalIgnoreCase) -or -not (Test-Path -LiteralPath $full -PathType Leaf)) { Send-RRText $Ctx 'Not found' 'text/plain' 404; return }
  $ext = [System.IO.Path]::GetExtension($full).ToLowerInvariant()
  $type = $mime[$ext]
  if (-not $type) { Send-RRText $Ctx 'Not found' 'text/plain' 404; return }
  Send-RRBytes $Ctx ([System.IO.File]::ReadAllBytes($full)) $type
}

function Get-RRRunDir([string]$Id) {
  if (-not (Test-RRSafeName $Id)) { throw 'Invalid run id.' }
  return (Join-Path $script:RunsDir $Id)
}

function Get-RRRunList {
  $items = @()
  foreach ($d in (Get-ChildItem -LiteralPath $script:RunsDir -Directory -ErrorAction SilentlyContinue | Sort-Object Name -Descending)) {
    $s = Read-RRText (Join-Path $d.FullName 'summary.json')
    if ($s) { $items += $s.Trim() }
  }
  return '[' + ($items -join ',') + ']'
}

function Get-RRBootstrap {
  $cases = Read-RRText (Join-Path $script:DataDir 'cases.json'); if (-not $cases) { $cases = 'null' }
  $plan = Read-RRText (Join-Path $script:DataDir 'plan-info.json'); if (-not $plan) { $plan = 'null' }
  $flow = Read-RRText (Join-Path $script:DataDir 'flow.json'); if (-not $flow) { $flow = 'null' }
  $checks = Read-RRText (Join-Path $script:DataDir 'checks.json'); if (-not $checks) { $checks = 'null' }
  return '{"ok":true,"version":' + (ConvertTo-RRJsonString $script:AppVersion) +
         ',"computer":' + (ConvertTo-RRJsonString $env:COMPUTERNAME) +
         ',"windowsUser":' + (ConvertTo-RRJsonString $env:USERNAME) +
         ',"runsFolder":' + (ConvertTo-RRJsonString $script:RunsDir) +
         ',"settings":' + (ConvertTo-RRJson (Get-RRPublicSettings)) +
         ',"cases":' + $cases + ',"planInfo":' + $plan + ',"flow":' + $flow + ',"checks":' + $checks +
         ',"auto":' + (Get-RRAutoList) + ',"runs":' + (Get-RRRunList) + '}'
}

function Invoke-RRRoute($Ctx) {
  $req = $Ctx.Request
  $path = $req.Url.AbsolutePath
  $method = $req.HttpMethod

  # The browser gets a cookie from the start link; every other request needs it.
  if ($method -eq 'GET' -and $path -eq '/' -and $req.QueryString['t'] -eq $script:Token) {
    $Ctx.Response.Headers.Add('Set-Cookie', "rr=$($script:Token); Path=/; HttpOnly; SameSite=Strict")
    $Ctx.Response.Redirect('/')
    $Ctx.Response.Close()
    return
  }
  $cookie = $req.Cookies['rr']
  if (-not $cookie -or $cookie.Value -ne $script:Token) {
    Send-RRText $Ctx '<!DOCTYPE html><html><body style="font-family:Segoe UI;padding:40px"><h2>MAC1 Regression Runner</h2><p>Open the tool from the link shown in the black Regression Runner window, or close that window and start Start-Regression.bat again.</p></body></html>' 'text/html; charset=utf-8' 403
    return
  }
  if ($method -eq 'POST') {
    $origin = $req.Headers['Origin']
    if ($origin -and $origin -ne $script:Origin) { Send-RRError $Ctx 'Blocked: request from another site.' 403; return }
    if ($req.Headers['X-RR'] -ne '1') { Send-RRError $Ctx 'Blocked: missing header.' 403; return }
  }

  if ($method -eq 'GET') {
    if ($path -eq '/') { Send-RRFile $Ctx $script:WebDir 'index.html'; return }
    if ($path -eq '/api/bootstrap') { Send-RRJsonText $Ctx (Get-RRBootstrap); return }
    if ($path -eq '/api/runs') { Send-RRJsonText $Ctx (Get-RRRunList); return }
    if ($path -eq '/api/explore/result') {
      # Phase 3: the result of the safe exploration of a run (auto\explore.json).
      $t = Read-RRText (Join-Path (Get-RRRunDir $req.QueryString['id']) 'auto\explore.json')
      Send-RRJsonText $Ctx ('{"ok":true,"explore":' + $(if ($t) { $t } else { 'null' }) + '}'); return
    }
    if ($path -eq '/api/run/quality') {
      # Phase 3.6: the quality intelligence of a run (same object as the PDF report).
      $q = New-RRQuality (Get-RRRunDir $req.QueryString['id'])
      Send-RRJson $Ctx ([ordered]@{ ok = $true; quality = $q }); return
    }
    if ($path -eq '/api/auto/intel') {
      # Phase 2: the Execution Intelligence Log of a run (auto\intel.jsonl), one record per line.
      $f = Join-Path (Get-RRRunDir $req.QueryString['id']) 'auto\intel.jsonl'
      $lines = @(); if (Test-Path -LiteralPath $f) { $lines = @([System.IO.File]::ReadAllLines($f) | Where-Object { $_.Trim().StartsWith('{') }) }
      Send-RRJsonText $Ctx ('{"ok":true,"records":[' + ($lines -join ',') + ']}'); return
    }
    if ($path -eq '/api/auto/status') { Send-RRJsonText $Ctx (Get-RRAutoState (Get-RRRunDir $req.QueryString['id'])); return }
    if ($path -eq '/api/run') {
      $dir = Get-RRRunDir $req.QueryString['id']
      $t = Read-RRText (Join-Path $dir 'run.json')
      if (-not $t) { Send-RRError $Ctx 'Run not found.' 404 } else { Send-RRJsonText $Ctx $t }
      return
    }
    if ($path.StartsWith('/runs/')) {
      $rest = $path.Substring(6)
      $slash = $rest.IndexOf('/')
      if ($slash -lt 1) { Send-RRText $Ctx 'Not found' 'text/plain' 404; return }
      $dir = Get-RRRunDir ($rest.Substring(0, $slash))
      Send-RRFile $Ctx $dir ($rest.Substring($slash + 1)); return
    }
    Send-RRFile $Ctx $script:WebDir $path.TrimStart('/'); return
  }

  if ($method -ne 'POST') { Send-RRError $Ctx 'Method not allowed.' 405; return }
  $id = $req.QueryString['id']

  switch ($path) {
    '/api/run/save' {
      $dir = Get-RRRunDir $id
      $body = Read-RRBody $Ctx
      $sep = $body.IndexOf("`n")
      if ($sep -lt 0) { throw 'Bad save request.' }
      $summary = $body.Substring(0, $sep).Trim()
      $run = $body.Substring($sep + 1)
      if (-not $summary.StartsWith('{') -or -not $run.TrimStart().StartsWith('{')) { throw 'Bad save request.' }
      if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Force -Path $dir | Out-Null }
      $runFile = Join-Path $dir 'run.json'
      # The execution mode of a run is fixed once it is set: results of mode A and B are never mixed in one run.
      $oldMode = Get-RRRunMode $dir
      if ($oldMode -and (Get-RRModeOf $run) -ne $oldMode) { throw "The execution mode of this run is $oldMode and cannot change. Start a new run for the other mode." }
      Write-RRText "$runFile.tmp" $run
      Move-Item -LiteralPath "$runFile.tmp" -Destination $runFile -Force
      Write-RRText (Join-Path $dir 'summary.json') $summary
      Send-RRJson $Ctx @{ ok = $true; savedAt = (Get-Date).ToString('HH:mm:ss') }
    }
    '/api/run/report' {
      $dir = Get-RRRunDir $id
      $b = (Read-RRBody $Ctx) | ConvertFrom-Json
      Write-RRText (Join-Path $dir 'report.html') ([string]$b.html)
      Write-RRText (Join-Path $dir 'results.tsv') ([string]$b.tsv) -Bom
      Send-RRJson $Ctx @{ ok = $true; report = "/runs/$id/report.html"; folder = $dir }
    }
    '/api/run/pdf' {
      $dir = Get-RRRunDir $id
      if (-not (Test-Path (Join-Path $dir 'run.json'))) { throw 'Run not found.' }
      $b = (Read-RRBody $Ctx) | ConvertFrom-Json
      $w = New-RRPdfReport $dir $b.suggestion
      Send-RRJson $Ctx @{ ok = $true; file = $w.file; url = "/runs/$id/$($w.file)"; images = $w.images; cases = $w.cases }
    }
    '/api/run/word' {
      $dir = Get-RRRunDir $id
      if (-not (Test-Path (Join-Path $dir 'run.json'))) { throw 'Run not found.' }
      $b = (Read-RRBody $Ctx) | ConvertFrom-Json
      $w = New-RRWordReport $dir $b.suggestion
      Send-RRJson $Ctx @{ ok = $true; file = $w.file; url = "/runs/$id/$($w.file)"; images = $w.images; cases = $w.cases }
    }
    '/api/run/zip' {
      $dir = Get-RRRunDir $id
      $zip = Join-Path $script:RunsDir "$id.zip"
      if (Test-Path $zip) { Remove-Item -LiteralPath $zip -Force }
      $lf = Join-Path $dir 'auto\login.json'
      if ((Test-Path -LiteralPath $lf) -and -not ((Get-RRAutoState $dir) | ConvertFrom-Json).alive) { Remove-Item -LiteralPath $lf -Force -ErrorAction SilentlyContinue }
      if (Test-Path -LiteralPath $lf) { throw 'The automatic run is still working: zip the run folder when it has finished.' }
      Compress-Archive -Path (Join-Path $dir '*') -DestinationPath $zip -Force
      Start-Process explorer.exe "/select,`"$zip`""
      Send-RRJson $Ctx @{ ok = $true; zip = $zip }
    }
    '/api/open-folder' {
      $dir = if ($id) { Get-RRRunDir $id } else { $script:RunsDir }
      if (Test-Path $dir) { Start-Process explorer.exe "`"$dir`"" }
      Send-RRJson $Ctx @{ ok = $true }
    }
    '/api/evidence/capture' {
      $dir = Get-RRRunDir $id
      $b = (Read-RRBody $Ctx) | ConvertFrom-Json
      $s = Get-RRSettings
      $bmp = if ($b.mode -eq 'mac1') { Get-RRMac1Bitmap ([string]$s['mac1Process']) } else { Get-RRScreenBitmap ([int]$b.delay) }
      try { $r = Save-RREvidence $bmp $dir ([string]$b.caseCode) (Get-RRCaption $b $s) } finally { $bmp.Dispose() }
      $r.ok = $true; $r.at = (Get-Date).ToString('yyyy-MM-dd HH:mm:ss')
      Send-RRJson $Ctx $r
    }
    '/api/evidence/paste' {
      $dir = Get-RRRunDir $id
      $b = (Read-RRBody $Ctx) | ConvertFrom-Json
      $s = Get-RRSettings
      $bmp = ConvertFrom-RRDataUrl ([string]$b.dataUrl)
      try { $r = Save-RREvidence $bmp $dir ([string]$b.caseCode) (Get-RRCaption $b $s) } finally { $bmp.Dispose() }
      $r.ok = $true; $r.at = (Get-Date).ToString('yyyy-MM-dd HH:mm:ss')
      Send-RRJson $Ctx $r
    }
    '/api/evidence/annotate' {
      $dir = Get-RRRunDir $id
      $b = (Read-RRBody $Ctx) | ConvertFrom-Json
      $s = Get-RRSettings
      $file = [System.IO.Path]::GetFileName([string]$b.file); $raw = [System.IO.Path]::GetFileName([string]$b.raw)
      if (-not (Test-RRSafeName $file) -or -not (Test-RRSafeName $raw) -or $raw -notlike '*_raw.png') { throw 'Invalid screenshot name.' }
      $rawPath = Join-Path $dir "evidence\$raw"
      if (-not (Test-Path -LiteralPath $rawPath)) { throw 'The original screenshot was not found.' }
      $src = Read-RRBitmap $rawPath
      try {
        $marked = Add-RRHighlights $src @($b.rects)
        try {
          $captioned = Add-RRCaptionBand $marked (Get-RRCaption $b $s)
          try { $captioned.Save((Join-Path $dir "evidence\$file"), [System.Drawing.Imaging.ImageFormat]::Png) } finally { $captioned.Dispose() }
        } finally { $marked.Dispose() }
      } finally { $src.Dispose() }
      Send-RRJson $Ctx @{ ok = $true; at = (Get-Date).ToString('yyyy-MM-dd HH:mm:ss') }
    }
    '/api/evidence/remove' {
      $dir = Get-RRRunDir $id
      $b = (Read-RRBody $Ctx) | ConvertFrom-Json
      $removed = Join-Path $dir 'evidence\removed'
      if (-not (Test-Path $removed)) { New-Item -ItemType Directory -Force -Path $removed | Out-Null }
      foreach ($f in @($b.files)) {
        $name = [System.IO.Path]::GetFileName([string]$f)
        if (-not (Test-RRSafeName $name)) { continue }
        $src = Join-Path $dir "evidence\$name"
        if (Test-Path -LiteralPath $src) { Move-Item -LiteralPath $src -Destination (Join-Path $removed $name) -Force }
      }
      Send-RRJson $Ctx @{ ok = $true }
    }
    '/api/auto/start' {
      $dir = Get-RRRunDir $id
      if (-not (Test-Path (Join-Path $dir 'run.json'))) { throw 'Save the run first.' }
      $state = (Get-RRAutoState $dir) | ConvertFrom-Json
      if ($state.alive) { throw 'An automatic run is already working on this run.' }
      $b = (Read-RRBody $Ctx) | ConvertFrom-Json
      $mode = Get-RRRunMode $dir
      if (-not $mode) { throw 'Choose the execution mode of this run first (A: Execute Full Regression, B: Execute Without DB Checks).' }
      $known = @(Get-RRAutoCases | ForEach-Object { $_.code })
      $codes = @(@($b.codes) | ForEach-Object { [string]$_ } | Where-Object { $known -contains $_ })
      if (-not $codes.Count) { throw 'None of the chosen cases can run automatically.' }
      # The MAC1 user for the sign-in screen: saved in Settings (encrypted) when Remember is on, otherwise
      # kept for this run only in auto\login.json (password encrypted for this Windows user), which the
      # runner reads and deletes at its start.
      $settingsOut = $null
      $mUser = ([string]$b.mac1User).Trim()
      $mPass = [string]$b.mac1Password
      $autoDir0 = Join-Path $dir 'auto'
      if (-not (Test-Path $autoDir0)) { New-Item -ItemType Directory -Force -Path $autoDir0 | Out-Null }
      Remove-Item -LiteralPath (Join-Path $autoDir0 'login.json') -ErrorAction SilentlyContinue
      if ($mUser) {
        if ($b.remember -eq $true) {
          $inc = [ordered]@{ mac1User = $mUser }
          if ($mPass) { $inc['mac1Password'] = $mPass }
          Save-RRSettings ([pscustomobject]$inc)
          $settingsOut = Get-RRPublicSettings
        } elseif ($mPass) {
          $enc = ConvertFrom-SecureString (ConvertTo-SecureString $mPass -AsPlainText -Force)
          Write-RRText (Join-Path $autoDir0 'login.json') (ConvertTo-RRJson ([ordered]@{ user = $mUser; passwordEnc = $enc }))
        }
      }
      $mPass = $null; if ($b.PSObject.Properties['mac1Password']) { $b.mac1Password = $null }
      $cfg = Test-RRConfig (Get-RRSettings) $mode
      if (-not $cfg.ok) {
        Remove-Item -LiteralPath (Join-Path $autoDir0 'login.json') -ErrorAction SilentlyContinue
        throw ("The settings are not complete for mode $mode`: " + (@($cfg.errors) -join ' '))
      }
      $build = ([string]$b.build) -replace '[^A-Za-z0-9._ -]', ''
      $tester = ([string]$b.tester) -replace '[^\w .@-]', ''
      $script = Join-Path $script:AppDir 'auto\Run-Auto.ps1'
      $argList = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', "`"$script`"", '-RunDir', "`"$dir`"", '-RunId', $id, '-Build', "`"$build`"", '-Tester', "`"$tester`"", '-Codes', ($codes -join ','), '-Mode', $mode)
      $p = Start-Process -FilePath 'powershell.exe' -ArgumentList $argList -WindowStyle Minimized -PassThru
      # Written at once so the page sees the run as working while the runner process loads.
      $autoDir = Join-Path $dir 'auto'
      if (-not (Test-Path $autoDir)) { New-Item -ItemType Directory -Force -Path $autoDir | Out-Null }
      $first = [ordered]@{ state = 'starting'; pid = $p.Id; startedAt = (Get-Date).ToString('yyyy-MM-dd HH:mm:ss'); updatedAt = (Get-Date).ToString('yyyy-MM-dd HH:mm:ss')
        current = ''; currentTitle = ''; total = $codes.Count; finished = 0; codes = $codes; log = @(); message = 'Starting MAC1...' }
      Write-RRText (Join-Path $autoDir 'status.json') (ConvertTo-RRJson $first 4)
      Send-RRJson $Ctx @{ ok = $true; pid = $p.Id; codes = $codes; settings = $settingsOut }
    }
    '/api/auto/precheck' {
      # Before an automatic run: is MAC1 installed (and where), and is the QA database reachable?
      $s = Get-RRSettings
      $f = Find-RRMac1Exe ([string]$s['mac1Process']) ([string]$s['mac1Exe'])
      if ($f.found -and $f.path -and $f.path -ne [string]$s['mac1Exe']) { try { Save-RRSettings ([pscustomobject]@{ mac1Exe = $f.path }) } catch { } }
      # Mode B makes no database connection, also not for this check. Before a mode is chosen, the database is
      # tried only when this Windows user has a SQL login and a readable password.
      $mode = if ($id) { Get-RRRunMode (Get-RRRunDir $id) } else { '' }
      $db = @{ ok = $false; message = ''; skipped = $false }
      if ($mode -eq 'B') { $db = @{ ok = $false; skipped = $true; message = 'Mode B: the database is not used.' } }
      elseif (-not $mode -and (-not [string]$s['sqlUser'] -or (Get-RRSecretState $s 'sqlPasswordEnc') -ne 'saved')) { $db = @{ ok = $false; skipped = $true; message = 'No SQL login saved for your Windows user: only mode B (Execute Without DB Checks) can run.' } }
      else { try { $r = Test-RRConnection $s 8; $db = @{ ok = $true; database = $r.database; server = $r.server; message = ''; skipped = $false } } catch { $db.message = Get-RRDbErrorText $_.Exception.Message } }
      $cfg = [ordered]@{ A = (Test-RRConfig $s 'A'); B = (Test-RRConfig $s 'B') }
      $scr = Test-RRScreenSize
      $pc = @{ items = @(); warnings = 0 }; try { $pc = Test-RRPcReady $s } catch { }
      Send-RRJson $Ctx @{ ok = $true; pc = $pc; mac1 = @{ found = [bool]$f.found; path = $f.path; how = $f.how; running = [bool]$f.running; searched = @($f.searched) }; db = $db; mode = $mode; config = $cfg; screen = @{ ok = [bool]$scr.ok; tried = [bool]$scr.tried; text = $scr.text } }
    }    '/api/explore/start' {
      # Phase 3: safe exploration (catalog actions only, no database connection in any mode).
      $dir = Get-RRRunDir $id
      if (-not (Test-Path (Join-Path $dir 'run.json'))) { throw 'Save the run first.' }
      if (((Get-RRAutoState $dir) | ConvertFrom-Json).alive) { throw 'An automatic run or an exploration is already working on this run.' }
      $mode = Get-RRRunMode $dir
      if (-not $mode) { throw 'Choose the execution mode of this run first.' }
      $cfg = Test-RRConfig (Get-RRSettings) 'B'
      if (-not $cfg.ok) { throw ('The settings are not complete: ' + (@($cfg.errors) -join ' ')) }
      $b = (Read-RRBody $Ctx) | ConvertFrom-Json
      $build = ([string]$b.build) -replace '[^A-Za-z0-9._ -]', ''
      $max = 50; if ([string]$b.maxActions -match '^\d+$') { $max = [Math]::Min(80, [int]$b.maxActions) }
      $script = Join-Path $script:AppDir 'auto\Explore-Run.ps1'
      $argList = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', "`"$script`"", '-RunDir', "`"$dir`"", '-RunId', $id, '-Build', "`"$build`"", '-Mode', $mode, '-MaxActions', $max)
      if ($b.force -eq $true) { $argList += '-Force' }
      $p = Start-Process -FilePath 'powershell.exe' -ArgumentList $argList -WindowStyle Minimized -PassThru
      $autoDir = Join-Path $dir 'auto'; if (-not (Test-Path $autoDir)) { New-Item -ItemType Directory -Force -Path $autoDir | Out-Null }
      Write-RRText (Join-Path $autoDir 'status.json') (ConvertTo-RRJson ([ordered]@{ state = 'starting'; kind = 'explore'; pid = $p.Id; startedAt = (Get-Date).ToString('yyyy-MM-dd HH:mm:ss'); updatedAt = (Get-Date).ToString('yyyy-MM-dd HH:mm:ss'); current = ''; total = $max; finished = 0; codes = @(); log = @(); message = 'Starting the exploration...' }) 4)
      Send-RRJson $Ctx @{ ok = $true; pid = $p.Id }
    }
    '/api/auto/resume' {
      # Phase 2 step 2.3: the user corrected the company or branch in MAC1; the runner checks again.
      $dir = Get-RRRunDir $id
      Write-RRText (Join-Path $dir 'auto\resume.flag') ((Get-Date).ToString('yyyy-MM-dd HH:mm:ss'))
      Send-RRJson $Ctx @{ ok = $true }
    }
    '/api/auto/stop' {
      $dir = Get-RRRunDir $id
      Write-RRText (Join-Path $dir 'auto\stop.flag') ((Get-Date).ToString('yyyy-MM-dd HH:mm:ss'))
      Send-RRJson $Ctx @{ ok = $true }
    }
    '/api/db/test' {
      Send-RRJson $Ctx (Test-RRConnection (Get-RRSettings))
    }
    '/api/db/check' {
      $dir = Get-RRRunDir $id
      if ((Get-RRRunMode $dir) -eq 'B') { throw 'Mode B (Execute Without DB Checks): this run makes no database query.' }
      $b = (Read-RRBody $Ctx) | ConvertFrom-Json
      $all = (Read-RRText (Join-Path $script:DataDir 'checks.json')) | ConvertFrom-Json
      $check = @($all.checks | Where-Object { $_.id -eq [string]$b.checkId })[0]
      if (-not $check) { throw "Unknown check $($b.checkId)." }
      Send-RRJsonText $Ctx (Invoke-RRCheck (Get-RRSettings) $check $b.params $dir ([string]$b.caseCode) $b.meta)
    }
    '/api/regression/plan' {
      # Phase 4.3: what "start run regression" needs, found by the tool (read only).
      Send-RRJson $Ctx (Get-RRRegressionPlan)
    }
    '/api/regression/start' {
      # Phase 4.3: start run regression in one call: the run is made here (all automatic cases of the level)
      # and the automatic run starts; the page and Claude use the same call.
      $b = $null; try { $b = (Read-RRBody $Ctx) | ConvertFrom-Json } catch { }
      $lvl = if ($b -and [string]$b.level -in @('Smoke', 'Core', 'Full')) { [string]$b.level } else { 'Full' }
      Send-RRJson $Ctx (Start-RRRegression $lvl)
    }
    '/api/config/from-mac1' {
      # The tester's settings from MAC1's own data on this PC (read only; no database server is used).
      $s = Get-RRSettings
      $b = $null; try { $b = (Read-RRBody $Ctx) | ConvertFrom-Json } catch { }
      $bl = if ($b -and $b.branchLabel) { [string]$b.branchLabel } else { [string]$s['branchLabel'] }
      foreach ($k in @('branchLabel', 'branchId', 'storeIds', 'autoBay', 'mac1User', 'testerName')) { if ($b -and $b.PSObject.Properties[$k]) { $s[$k] = [string]$b.$k } }
      $li = Get-RRMac1LocalInfo -BranchName $bl -CompanyName ([string]$s['companyLabel']) -CashierName ([string]$s['mac1User'])
      $fx = Get-RRSettingsFromMac1 $li $s
      Send-RRJson $Ctx @{ ok = [bool]$li.ok; message = [string]$li.message; choices = @($li.choices); info = @{ company = $li.company; branchName = $li.branchName; branchId = $li.branchId; stores = @($li.stores); bays = @($li.bays); user = $li.user }; changes = $fx.changes; notes = @($fx.notes) }
    }
    '/api/config/branch-stores' {
      # Settings, My settings: the stores linked to my branch in the database (mode A users only).
      $s = Get-RRSettings
      if (-not [string]$s['branchId']) { throw 'Enter your Branch ID first (List branches shows them).' }
      Send-RRJson $Ctx (Test-RRBranchStores $s)
    }
    '/api/settings' {
      $b = (Read-RRBody $Ctx) | ConvertFrom-Json
      Save-RRSettings $b
      Send-RRJson $Ctx @{ ok = $true; settings = (Get-RRPublicSettings) }
    }
    '/api/cases/refresh' {
      $json = Get-RRCasesJson (Get-RRSettings)
      $target = Join-Path $script:DataDir 'cases.json'
      if (Test-Path $target) { Copy-Item -LiteralPath $target -Destination (Join-Path $script:DataDir 'cases.previous.json') -Force }
      Write-RRText $target $json
      Send-RRJsonText $Ctx ('{"ok":true,"cases":' + $json + '}')
    }
    '/api/quit' {
      Send-RRJson $Ctx @{ ok = $true }
      $script:Stop = $true
    }
    default { Send-RRError $Ctx 'Not found.' 404 }
  }
}

Write-Host ''
Write-Host '  MAC1 Release Regression Runner' -ForegroundColor Cyan
Write-Host "  Running on this PC only: $($script:Origin)"
Write-Host '  If the browser did not open, copy this link into Edge or Chrome:'
Write-Host "  $startUrl" -ForegroundColor Yellow
Write-Host '  Keep this window open while you work. Close it to stop the tool.'
Write-Host ''
if (-not $NoBrowser) { Start-Process $startUrl }

try {
  while (-not $script:Stop -and $listener.IsListening) {
    $task = $listener.GetContextAsync()
    while (-not $task.AsyncWaitHandle.WaitOne(300)) { if ($script:Stop) { break } }
    if ($script:Stop) { break }
    $ctx = $task.GetAwaiter().GetResult()
    try { Invoke-RRRoute $ctx }
    catch {
      $msg = $_.Exception.Message
      Write-Host ("  {0}  {1} {2}: {3}" -f (Get-Date).ToString('HH:mm:ss'), $ctx.Request.HttpMethod, $ctx.Request.Url.AbsolutePath, $msg) -ForegroundColor DarkYellow
      try { Send-RRError $ctx $msg 500 } catch { }
    }
  }
} finally {
  $listener.Stop(); $listener.Close()
  Write-Host '  Stopped.'
}
