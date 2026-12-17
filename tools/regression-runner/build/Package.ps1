# Builds the zip to hand over: dist\MAC1-Regression-Runner_<date>.zip
# Contains Start-Regression.bat, README.md and app\ only (no config, runs, passwords or build scripts).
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
  $bad = Get-ChildItem -LiteralPath $stage -Recurse -File | Where-Object { $_.Name -match '^(settings\.json|\.env)$' -or $_.FullName -match '\\(runs|config)\\' }
  if ($bad) { throw "Unexpected files in the package: $($bad.FullName -join ', ')" }
  $zip = Join-Path $dist "MAC1-Regression-Runner_$stamp.zip"
  if (Test-Path $zip) { Remove-Item -LiteralPath $zip -Force }
  Compress-Archive -Path $stage -DestinationPath $zip
  $files = (Get-ChildItem -LiteralPath $stage -Recurse -File).Count
  "Package: $zip ($files files, $([Math]::Round((Get-Item $zip).Length / 1KB)) KB)"
} finally {
  Remove-Item -LiteralPath $stageRoot -Recurse -Force -ErrorAction SilentlyContinue
}
