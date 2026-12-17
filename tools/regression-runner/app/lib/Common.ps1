# Common helpers: files, JSON text, settings (password kept with Windows DPAPI for the current user).

Add-Type -AssemblyName System.Web

$script:Utf8NoBom = New-Object System.Text.UTF8Encoding $false

function Read-RRText([string]$Path) {
  if (-not (Test-Path -LiteralPath $Path)) { return $null }
  return [System.IO.File]::ReadAllText($Path, [System.Text.Encoding]::UTF8)
}

function Write-RRText([string]$Path, [string]$Text, [switch]$Bom) {
  $dir = Split-Path -Parent $Path
  if ($dir -and -not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Force -Path $dir | Out-Null }
  $enc = if ($Bom) { New-Object System.Text.UTF8Encoding $true } else { $script:Utf8NoBom }
  [System.IO.File]::WriteAllText($Path, $Text, $enc)
}

function ConvertTo-RRJson($Object, [int]$Depth = 12) {
  return (ConvertTo-Json -InputObject $Object -Depth $Depth -Compress)
}

function ConvertTo-RRJsonString($Value) {
  if ($null -eq $Value) { return 'null' }
  return [System.Web.HttpUtility]::JavaScriptStringEncode([string]$Value, $true)
}

function Test-RRSafeName([string]$Name) {
  return ($Name -and $Name -match '^[A-Za-z0-9][A-Za-z0-9._-]{0,120}$' -and $Name -notmatch '\.\.')
}

# ---------------------------------------------------------------- settings

function Get-RRSettingsPath { return (Join-Path $script:ConfigDir 'settings.json') }

function Get-RRSettings {
  $defaults = Read-RRText (Join-Path $script:DataDir 'defaults.json') | ConvertFrom-Json
  $saved = Read-RRText (Get-RRSettingsPath)
  $s = [ordered]@{}
  foreach ($p in $defaults.PSObject.Properties) { $s[$p.Name] = $p.Value }
  if ($saved) {
    $obj = $saved | ConvertFrom-Json
    foreach ($p in $obj.PSObject.Properties) { $s[$p.Name] = $p.Value }
  }
  return $s
}

function Save-RRSettings($Incoming) {
  $current = Get-RRSettings
  $keys = @('testerName', 'devopsUrl', 'planId', 'suiteSmoke', 'suiteCore', 'suiteFull', 'sqlServer', 'sqlDatabase',
            'companyLabel', 'sqlUser', 'branchId', 'branchLabel', 'storeIds', 'mac1Process', 'environmentLabel',
            'mac1Exe', 'autoPlate', 'autoBay', 'autoService', 'autoProduct', 'autoReturnItem', 'autoOpeningCash', 'autoVisPlate', 'autoPricePlate', 'autoPriceItem', 'autoPlate2', 'mac1User')
  foreach ($k in $keys) {
    $p = $Incoming.PSObject.Properties[$k]
    if ($p) { $current[$k] = [string]$p.Value }
  }
  $pw = $Incoming.PSObject.Properties['sqlPassword']
  if ($pw -and [string]$pw.Value -ne '') {
    $sec = ConvertTo-SecureString ([string]$pw.Value) -AsPlainText -Force
    $current['sqlPasswordEnc'] = ConvertFrom-SecureString $sec
  }
  $mpw = $Incoming.PSObject.Properties['mac1Password']
  if ($mpw -and [string]$mpw.Value -ne '') {
    $current['mac1PasswordEnc'] = ConvertFrom-SecureString (ConvertTo-SecureString ([string]$mpw.Value) -AsPlainText -Force)
  }
  $clear = $Incoming.PSObject.Properties['clearPassword']
  if ($clear -and $clear.Value -eq $true) { $current['sqlPasswordEnc'] = '' }
  Write-RRText (Get-RRSettingsPath) (ConvertTo-Json -InputObject $current -Depth 4)
}

function Get-RRSqlPassword($Settings, [string]$Key = 'sqlPasswordEnc') {
  $enc = [string]$Settings[$Key]
  if (-not $enc) { return '' }
  try {
    $sec = ConvertTo-SecureString $enc
    $b = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($sec)
    try { return [Runtime.InteropServices.Marshal]::PtrToStringBSTR($b) } finally { [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($b) }
  } catch { return '' }
}

# Settings for the browser: never the password, only whether one is saved.
function Get-RRPublicSettings {
  $s = Get-RRSettings
  $pub = [ordered]@{}
  foreach ($k in $s.Keys) { if ($k -notin @('sqlPasswordEnc', 'mac1PasswordEnc')) { $pub[$k] = $s[$k] } }
  $pub['sqlPasswordSaved'] = [bool]([string]$s['sqlPasswordEnc'])
  $pub['mac1PasswordSaved'] = [bool]([string]$s['mac1PasswordEnc'])
  return $pub
}
