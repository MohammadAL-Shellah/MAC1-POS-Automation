# Builds the zip to hand over: dist\MAC1-Regression-Runner_<date>.zip
# Contains Start-Regression.bat, README.md and app\ only (no config, runs, passwords or build scripts).
# The Team settings (app\data\team.json) ship; User, secret and Machine settings never do.
param([switch]$SkipSnapshot)
$ErrorActionPreference = 'Stop'
$Tool = Split-Path $PSScriptRoot -Parent
if (-not $SkipSnapshot) { & (Join-Path $PSScriptRoot 'Build-Snapshot.ps1') }

$stamp = (Get-Date).ToString('yyyyMMdd')
$dist = Join-Path $Tool 'dist'
if (-not (Test-Path $dist)) { New-Item -ItemType Directory -Force -Path $dist | Out-Null }
$stageRoot = Join-Path ([System.IO.Path]::GetTempPath()) ("rr_pkg_" + [guid]::NewGuid().ToString('N'))
$stage = Join-Path $stageRoot 'MAC1-Regression-Runner'
New-Item -ItemType Directory -Force -Path $stage | Out-Null
try {
  Copy-Item -LiteralPath (Join-Path $Tool 'Start-Regression.bat') -Destination $stage
  Copy-Item -LiteralPath (Join-Path $Tool 'README.md') -Destination $stage
  Copy-Item -LiteralPath (Join-Path $Tool 'app') -Destination $stage -Recurse
  Get-ChildItem -LiteralPath (Join-Path $stage 'app\data') -Filter 'cases.previous.json' -ErrorAction SilentlyContinue | Remove-Item -Force
  $bad = Get-ChildItem -LiteralPath $stage -Recurse -File | Where-Object { $_.Name -match '^(settings\.json|\.env|user\.json|user\.secrets\.json|machine\.json|auto-wos\.json|login\.json|defaults\.json)$' -or $_.FullName -match '\\(runs|config)\\' }
  if ($bad) { throw "Unexpected files in the package: $($bad.FullName -join ', ')" }
  # No credential and no personal value in the shipped settings (team decision: SQL credentials never in the ZIP).
  $schema = (Get-Content -LiteralPath (Join-Path $stage 'app\data\config-schema.json') -Raw) | ConvertFrom-Json
  foreach ($pair in @(@('team.json', 'team'), @('app-config.json', 'app'))) {
    $obj = (Get-Content -LiteralPath (Join-Path $stage "app\data\$($pair[0])") -Raw) | ConvertFrom-Json
    foreach ($p in $obj.PSObject.Properties) {
      if ($p.Name -in @('note', 'schemaVersion')) { continue }
      $k = $schema.keys.PSObject.Properties[$p.Name]
      if (-not $k) { throw "$($pair[0]) has the key '$($p.Name)', which is not in config-schema.json." }
      if ($k.Value.layer -ne $pair[1]) { throw "$($pair[0]) has the key '$($p.Name)', which is a $($k.Value.layer) setting: it must not be shipped." }
    }
  }
  foreach ($f in (Get-ChildItem -LiteralPath $stage -Recurse -File -Include *.json)) {
    $t = Get-Content -LiteralPath $f.FullName -Raw
    if ($t -match '"(sqlPasswordEnc|mac1PasswordEnc)"\s*:\s*"[0-9a-fA-F]{16,}' -or $t -match '"(sqlUser|mac1User)"\s*:\s*"[^"]+"' -or $t -match '"(branchId|storeIds)"\s*:\s*"[0-9a-fA-F-]{8,}') { throw "$($f.FullName) holds a credential or a personal value: it must not be shipped." }
  }
  $zip = Join-Path $dist "MAC1-Regression-Runner_$stamp.zip"
  if (Test-Path $zip) { Remove-Item -LiteralPath $zip -Force }
  Compress-Archive -Path $stage -DestinationPath $zip
  $files = (Get-ChildItem -LiteralPath $stage -Recurse -File).Count
  "Package: $zip ($files files, $([Math]::Round((Get-Item $zip).Length / 1KB)) KB)"
} finally {
  Remove-Item -LiteralPath $stageRoot -Recurse -Force -ErrorAction SilentlyContinue
}
