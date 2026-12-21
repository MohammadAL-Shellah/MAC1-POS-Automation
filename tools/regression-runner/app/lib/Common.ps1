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
# The settings come from five layers. Each key belongs to one layer only (app\data\config-schema.json):
#   app      app\data\app-config.json                          shipped, maintainer
#   team     app\data\team.json                                shipped, QA lead, the same for every tester
#   user     %APPDATA%\MAC1RegressionRunner\user.json          this Windows user only
#   secret   %APPDATA%\MAC1RegressionRunner\user.secrets.json  this Windows user only, DPAPI encrypted
#   machine  %LOCALAPPDATA%\MAC1RegressionRunner\machine.json  this PC (and Windows user)
# The run (run.json) adds the execution mode and the labels of the run. Get-RRSettings returns one ordered
# dictionary with every key, so the callers read the settings as before.
# RR_USER_DIR and RR_MACHINE_DIR override the two folders (tests only).

$script:RRConfigNotes = @()

function Get-RRUserDir {
  if ($env:RR_USER_DIR) { return $env:RR_USER_DIR }
  return (Join-Path ([Environment]::GetFolderPath('ApplicationData')) 'MAC1RegressionRunner')
}
function Get-RRMachineDir {
  if ($env:RR_MACHINE_DIR) { return $env:RR_MACHINE_DIR }
  return (Join-Path ([Environment]::GetFolderPath('LocalApplicationData')) 'MAC1RegressionRunner')
}
function Get-RRMachineFile([string]$Name) { return (Join-Path (Get-RRMachineDir) $Name) }
function Get-RRLayerFile([string]$Layer) {
  switch ($Layer) {
    'app' { return (Join-Path $script:DataDir 'app-config.json') }
    'team' { return (Join-Path $script:DataDir 'team.json') }
    'user' { return (Join-Path (Get-RRUserDir) 'user.json') }
    'secret' { return (Join-Path (Get-RRUserDir) 'user.secrets.json') }
    'machine' { return (Join-Path (Get-RRMachineDir) 'machine.json') }
  }
  throw "Unknown settings layer $Layer."
}
# The settings file of version 1.1 and earlier, next to the tool: read once, never changed.
function Get-RRSettingsPath { return (Join-Path $script:ConfigDir 'settings.json') }

function Get-RRSchema {
  if (-not $script:RRSchema) { $script:RRSchema = (Read-RRText (Join-Path $script:DataDir 'config-schema.json')) | ConvertFrom-Json }
  return $script:RRSchema
}
function Get-RRKeyLayer([string]$Key) {
  $k = (Get-RRSchema).keys.PSObject.Properties[$Key]
  if ($k) { return [string]$k.Value.layer }
  return ''
}
function Get-RRLayerKeys([string]$Layer) {
  return @((Get-RRSchema).keys.PSObject.Properties | Where-Object { $_.Value.layer -eq $Layer } | ForEach-Object { $_.Name })
}

# Reads one layer file: only the keys of that layer; keys of another layer are reported and ignored.
function Read-RRLayer([string]$Layer) {
  $out = [ordered]@{}
  $f = Get-RRLayerFile $Layer
  $txt = Read-RRText $f
  if (-not $txt) { return $out }
  try { $obj = $txt | ConvertFrom-Json } catch { $script:RRConfigNotes += "The settings file $f cannot be read ($($_.Exception.Message)). Its values are not used."; return $out }
  foreach ($p in $obj.PSObject.Properties) {
    if ($p.Name -in @('note', 'schemaVersion', 'importedFrom', 'importedAt', 'importNote')) { continue }
    $owner = Get-RRKeyLayer $p.Name
    if (-not $owner) { continue }
    if ($owner -ne $Layer) { $script:RRConfigNotes += "'$($p.Name)' in $f is ignored: it is a $owner setting, not a $Layer setting."; continue }
    $out[$p.Name] = [string]$p.Value
  }
  return $out
}

function Write-RRLayer([string]$Layer, $Values, [hashtable]$Extra) {
  $f = Get-RRLayerFile $Layer
  $o = [ordered]@{ schemaVersion = 1 }
  $old = Read-RRText $f
  if ($old) { try { $oo = $old | ConvertFrom-Json; foreach ($m in @('importedFrom', 'importedAt', 'importNote')) { if ($oo.PSObject.Properties[$m]) { $o[$m] = $oo.$m } } } catch { } }
  if ($Extra) { foreach ($k in $Extra.Keys) { $o[$k] = $Extra[$k] } }
  foreach ($k in (Get-RRLayerKeys $Layer)) { if ($Values.Contains($k)) { $o[$k] = [string]$Values[$k] } }
  Write-RRText "$f.tmp" (ConvertTo-Json -InputObject $o -Depth 4)
  Move-Item -LiteralPath "$f.tmp" -Destination $f -Force
}

# Can this Windows user decrypt the DPAPI value? It proves that the same user saved it.
function Test-RRDpapi([string]$Enc) {
  if (-not $Enc) { return $null }
  try { $null = ConvertTo-SecureString $Enc -ErrorAction Stop; return $true } catch { return $false }
}

# One time, when this Windows user has no user.json yet: the settings of version 1.1 (config\settings.json)
# are copied to the new files, but only when they belong to this Windows user (a saved password decrypts,
# or the file is owned by this user). The old file is never changed. Team values that differ from team.json
# are not applied and are listed.
function Import-RRLegacySettings {
  $legacy = Get-RRSettingsPath
  if ((Test-Path -LiteralPath (Get-RRLayerFile 'user')) -or -not (Test-Path -LiteralPath $legacy)) { return }
  $dir = Get-RRUserDir
  if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Force -Path $dir | Out-Null }
  $old = $null
  try { $old = (Read-RRText $legacy) | ConvertFrom-Json } catch { }
  $mine = $false; $why = ''
  if ($old) {
    $d1 = Test-RRDpapi ([string]$old.sqlPasswordEnc); $d2 = Test-RRDpapi ([string]$old.mac1PasswordEnc)
    if ($d1 -eq $true -or $d2 -eq $true) { $mine = $true; $why = 'a saved password decrypts for this Windows user' }
    elseif ($d1 -eq $false -or $d2 -eq $false) { $why = 'its saved passwords were encrypted by another Windows user' }
    else {
      $owner = ''; try { $owner = (Get-Acl -LiteralPath $legacy).Owner } catch { }
      $me = [Security.Principal.WindowsIdentity]::GetCurrent().Name
      if ($owner -and $owner -ieq $me) { $mine = $true; $why = 'the file belongs to this Windows user' } else { $why = "the file belongs to $owner, not to $me" }
    }
  } else { $why = 'the file cannot be read' }
  $stamp = (Get-Date).ToString('yyyy-MM-dd HH:mm:ss')
  if (-not $mine) {
    Write-RRLayer 'user' ([ordered]@{}) @{ importedFrom = $legacy; importedAt = $stamp; importNote = "Not imported: $why. Enter your own settings." }
    return
  }
  $vals = @{ user = [ordered]@{}; secret = [ordered]@{}; machine = [ordered]@{} }
  $team = Read-RRLayer 'team'
  $skipped = @()
  foreach ($p in $old.PSObject.Properties) {
    $layer = Get-RRKeyLayer $p.Name
    if ($layer -in @('user', 'secret', 'machine')) { $vals[$layer][$p.Name] = [string]$p.Value }
    elseif ($layer -eq 'team' -and [string]$p.Value -and ([string]$p.Value) -ne [string]$team[$p.Name]) { $skipped += "$($p.Name) '$($p.Value)' (team value '$($team[$p.Name])')" }
  }
  if ($vals.user['storeIds'] -and $vals.user['branchId'] -and -not $vals.user['storeBranchId']) { $vals.user['storeBranchId'] = $vals.user['branchId'] }
  $note = "Imported from version 1.1 settings ($why)."
  if ($skipped.Count) { $note += ' Not applied, because they are team settings now: ' + ($skipped -join '; ') + '.' }
  $mdir = Get-RRMachineDir
  if (-not (Test-Path $mdir)) { New-Item -ItemType Directory -Force -Path $mdir | Out-Null }
  Write-RRLayer 'secret' $vals.secret
  Write-RRLayer 'machine' $vals.machine
  # The work orders this copy of the tool made on this PC (it voids only its own).
  $oldWos = Join-Path $script:ConfigDir 'auto-wos.json'
  $newWos = Get-RRMachineFile 'auto-wos.json'
  if ((Test-Path -LiteralPath $oldWos) -and -not (Test-Path -LiteralPath $newWos)) { Copy-Item -LiteralPath $oldWos -Destination $newWos }
  Write-RRLayer 'user' $vals.user @{ importedFrom = $legacy; importedAt = $stamp; importNote = $note }
}

function Get-RRSettings {
  $script:RRConfigNotes = @()
  try { Import-RRLegacySettings } catch { $script:RRConfigNotes += "The settings of an earlier version could not be imported: $($_.Exception.Message)" }
  $s = [ordered]@{}
  foreach ($p in (Get-RRSchema).keys.PSObject.Properties) { $s[$p.Name] = [string]$p.Value.default }
  foreach ($layer in @('app', 'team', 'machine', 'user', 'secret')) {
    $v = Read-RRLayer $layer
    foreach ($k in $v.Keys) { $s[$k] = $v[$k] }
  }
  $script:RRImportNote = ''
  $u = Read-RRText (Get-RRLayerFile 'user')
  if ($u) { try { $uo = $u | ConvertFrom-Json; if ($uo.importNote) { $script:RRImportNote = "$([string]$uo.importedAt): $([string]$uo.importNote)" } } catch { } }
  return $s
}

# Saves what the tester changed. Only User, secret and Machine keys are saved; Team and App keys come from
# the shipped files and are never written from the page.
function Save-RRSettings($Incoming) {
  $current = Get-RRSettings
  $vals = @{ user = (Read-RRLayer 'user'); secret = (Read-RRLayer 'secret'); machine = (Read-RRLayer 'machine') }
  $ignored = @()
  foreach ($p in $Incoming.PSObject.Properties) {
    $layer = Get-RRKeyLayer $p.Name
    if ($layer -in @('user', 'machine') -and $p.Name -ne 'storeBranchId') { $vals[$layer][$p.Name] = ([string]$p.Value).Trim() }
    elseif ($layer -in @('team', 'app') -and ([string]$p.Value) -ne [string]$current[$p.Name]) { $ignored += $p.Name }
  }
  # The stores belong to the branch they were chosen with.
  if ($Incoming.PSObject.Properties['storeIds']) { $vals.user['storeBranchId'] = [string]$vals.user['branchId'] }
  $pw = $Incoming.PSObject.Properties['sqlPassword']
  if ($pw -and [string]$pw.Value -ne '') { $vals.secret['sqlPasswordEnc'] = ConvertFrom-SecureString (ConvertTo-SecureString ([string]$pw.Value) -AsPlainText -Force) }
  $mpw = $Incoming.PSObject.Properties['mac1Password']
  if ($mpw -and [string]$mpw.Value -ne '') { $vals.secret['mac1PasswordEnc'] = ConvertFrom-SecureString (ConvertTo-SecureString ([string]$mpw.Value) -AsPlainText -Force) }
  $clear = $Incoming.PSObject.Properties['clearPassword']
  if ($clear -and $clear.Value -eq $true) { $vals.secret['sqlPasswordEnc'] = '' }
  $clearM = $Incoming.PSObject.Properties['clearMac1Password']
  if ($clearM -and $clearM.Value -eq $true) { $vals.secret['mac1PasswordEnc'] = '' }
  foreach ($d in @((Get-RRUserDir), (Get-RRMachineDir))) { if (-not (Test-Path $d)) { New-Item -ItemType Directory -Force -Path $d | Out-Null } }
  Write-RRLayer 'user' $vals.user
  Write-RRLayer 'secret' $vals.secret
  Write-RRLayer 'machine' $vals.machine
  if ($ignored.Count) { $script:RRConfigNotes += "Not saved (team or application settings, set in app\data): $($ignored -join ', ')." }
}

# 'saved', 'none' or 'unreadable' (saved by another Windows user or on another PC).
function Get-RRSecretState($Settings, [string]$Key) {
  $enc = [string]$Settings[$Key]
  if (-not $enc) { return 'none' }
  if (Test-RRDpapi $enc) { return 'saved' }
  return 'unreadable'
}

function Get-RRSqlPassword($Settings, [string]$Key = 'sqlPasswordEnc') {
  $enc = [string]$Settings[$Key]
  if (-not $enc) { return '' }
  try {
    $sec = ConvertTo-SecureString $enc -ErrorAction Stop
    $b = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($sec)
    try { return [Runtime.InteropServices.Marshal]::PtrToStringBSTR($b) } finally { [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($b) }
  } catch { return '' }
}

# Checks the settings needed by an execution mode before a run. Returns @{ ok; errors; warnings }.
# Mode A needs the database settings; mode B needs none of them.
function Test-RRConfig($Settings, [string]$Mode, [switch]$Strict) {
  $err = @(); $warn = @()
  # What the runner finds in MAC1 by itself at the start of every run (branch, Branch ID, stores, bay) never
  # stops a run (2026-12-21: the tool must work for anyone it is given to); only -Strict reports them as errors.
  $soft = { param($t) if ($Strict) { $script:RRCfgErr += $t } else { $script:RRCfgWarn += "$t (the run takes it from MAC1)" } }
  $script:RRCfgErr = @(); $script:RRCfgWarn = @()
  $guid = '^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$'
  foreach ($n in @($script:RRConfigNotes)) { if ($n -and $warn -notcontains $n) { $warn += $n } }
  foreach ($k in @('companyLabel', 'environmentLabel', 'mac1Process', 'autoPlate', 'autoService', 'autoProduct', 'autoReturnItem', 'autoOpeningCash')) {
    if (-not [string]$Settings[$k]) { $err += "Team setting '$k' is empty in app\data\team.json." }
  }
  if ([string]$Settings['autoOpeningCash'] -and ([string]$Settings['autoOpeningCash']) -notmatch '^\d+(\.\d+)?$') { $err += "Team setting 'autoOpeningCash' must be a number (it is '$($Settings['autoOpeningCash'])')." }
  if (-not [string]$Settings['branchLabel']) { & $soft 'Your branch name is empty' }
  $bid = ([string]$Settings['branchId']).Trim()
  if ($bid -and $bid -notmatch $guid) { & $soft "Your Branch ID '$bid' is not a GUID" }
  $stores = @(([string]$Settings['storeIds']) -split '[,;\s]+' | Where-Object { $_ })
  foreach ($sid in $stores) { if ($sid -notmatch $guid) { & $soft "Store ID '$sid' is not a GUID" } }
  $sb = ([string]$Settings['storeBranchId']).Trim()
  if ($stores.Count -and $sb -and $bid -and $sb -ne $bid) { & $soft 'Your store IDs were chosen for another branch' }
  if ($Mode -eq 'A') {
    foreach ($k in @('sqlServer', 'sqlDatabase')) { if (-not [string]$Settings[$k]) { $err += "Mode A: team setting '$k' is empty." } }
    if (-not [string]$Settings['sqlUser']) { $err += 'Mode A: your SQL login is empty (Settings, My settings).' }
    switch (Get-RRSecretState $Settings 'sqlPasswordEnc') {
      'none' { $err += 'Mode A: no SQL password is saved for your Windows user (Settings, My settings).' }
      'unreadable' { $err += 'Mode A: the saved SQL password cannot be read by this Windows user (it was saved by another user or on another PC). Enter it again in Settings.' }
    }
    if (-not $bid) { & $soft 'Mode A: your Branch ID is empty' }
    if (-not $stores.Count) { & $soft 'Mode A: your store IDs are empty' }
  } elseif ($Mode -ne 'B') { $err += "Unknown execution mode '$Mode'." }
  if ((Get-RRSecretState $Settings 'mac1PasswordEnc') -eq 'unreadable') { $warn += 'The saved MAC1 password cannot be read by this Windows user; enter it again when the run asks.' }
  $err += $script:RRCfgErr; $warn += $script:RRCfgWarn
  return @{ ok = (-not $err.Count); errors = $err; warnings = $warn }
}

# Settings for the browser: never a password, only its state; plus the layer of each key.
function Get-RRPublicSettings {
  $s = Get-RRSettings
  $pub = [ordered]@{}
  foreach ($k in $s.Keys) { if ($k -notin @('sqlPasswordEnc', 'mac1PasswordEnc')) { $pub[$k] = $s[$k] } }
  $sq = Get-RRSecretState $s 'sqlPasswordEnc'; $mq = Get-RRSecretState $s 'mac1PasswordEnc'
  $pub['sqlPasswordSaved'] = ($sq -eq 'saved'); $pub['sqlPasswordState'] = $sq
  $pub['mac1PasswordSaved'] = ($mq -eq 'saved'); $pub['mac1PasswordState'] = $mq
  $layers = [ordered]@{}
  foreach ($p in (Get-RRSchema).keys.PSObject.Properties) { $layers[$p.Name] = [string]$p.Value.layer }
  $pub['_layers'] = $layers
  $pub['_notes'] = @($script:RRConfigNotes | Select-Object -Unique)
  $pub['_importNote'] = [string]$script:RRImportNote
  $pub['_userDir'] = Get-RRUserDir
  $pub['_machineDir'] = Get-RRMachineDir
  $pub['_check'] = [ordered]@{ A = (Test-RRConfig $s 'A'); B = (Test-RRConfig $s 'B') }
  return $pub
}
