# Read only SQL Server checks. Only the fixed queries of data/checks.json run; values go in as SQL parameters.

# Mode B (Execute Without DB Checks) sets this switch: every database connection of the tool is opened here,
# so in mode B none can be opened, even through a code path that forgets to check the mode.
$script:RRNoDb = $false
function New-RRConnection($Settings, [int]$Timeout = 20) {
  if ($script:RRNoDb) { throw 'RR-NODB: Mode B (Execute Without DB Checks): the Regression Runner makes no database connection in this run.' }
  $b = New-Object System.Data.SqlClient.SqlConnectionStringBuilder
  $b['Data Source'] = [string]$Settings['sqlServer']
  $b['Initial Catalog'] = [string]$Settings['sqlDatabase']
  $b['User ID'] = [string]$Settings['sqlUser']
  $b['Password'] = (Get-RRSqlPassword $Settings)
  $b['Application Name'] = 'MAC1 Regression Runner (read only)'
  $b['Connect Timeout'] = $Timeout
  $b['ApplicationIntent'] = 'ReadOnly'
  $b['Encrypt'] = $true
  $b['TrustServerCertificate'] = $true
  if (-not $b['Password']) {
    if ((Get-RRSecretState $Settings 'sqlPasswordEnc') -eq 'unreadable') { throw 'The saved SQL password cannot be read by this Windows user (it was saved by another user or on another PC). Open Settings and enter it again.' }
    throw 'No SQL password saved. Open Settings and enter the database password.'
  }
  $c = New-Object System.Data.SqlClient.SqlConnection $b.ConnectionString
  $c.Open()
  return $c
}

function Format-RRValue($v) {
  if ($null -eq $v -or $v -is [System.DBNull]) { return $null }
  if ($v -is [datetime]) { return $v.ToString('yyyy-MM-dd HH:mm:ss') }
  if ($v -is [decimal] -or $v -is [double] -or $v -is [single]) { return ([decimal]$v).ToString([Globalization.CultureInfo]::InvariantCulture) }
  if ($v -is [byte[]]) { return '0x' + (($v | Select-Object -First 16 | ForEach-Object { $_.ToString('X2') }) -join '') }
  if ($v -is [bool]) { if ($v) { return '1' } else { return '0' } }
  return [string]$v
}

function Add-RRParameters($Cmd, [hashtable]$Values) {
  foreach ($k in $Values.Keys) {
    $v = $Values[$k]
    if ($k -eq 'BranchID') {
      $p = $Cmd.Parameters.Add('@BranchID', [System.Data.SqlDbType]::UniqueIdentifier); $p.Value = [guid]$v
    } elseif ($v -is [datetime]) {
      $p = $Cmd.Parameters.Add("@$k", [System.Data.SqlDbType]::Date); $p.Value = $v
    } else {
      $p = $Cmd.Parameters.Add("@$k", [System.Data.SqlDbType]::NVarChar, 4000); $p.Value = [string]$v
    }
  }
}

function Invoke-RRSelect($Conn, [string]$Sql, [hashtable]$Values, [int]$MaxRows) {
  $cmd = $Conn.CreateCommand()
  $cmd.CommandText = $Sql
  $cmd.CommandTimeout = 90
  Add-RRParameters $cmd $Values
  $r = $cmd.ExecuteReader()
  try {
    $cols = @(); for ($i = 0; $i -lt $r.FieldCount; $i++) { $cols += $r.GetName($i) }
    $rows = New-Object System.Collections.ArrayList
    $total = 0
    while ($r.Read()) {
      $total++
      if ($total -le $MaxRows) {
        $row = New-Object object[] $r.FieldCount
        for ($i = 0; $i -lt $r.FieldCount; $i++) { $row[$i] = Format-RRValue $r.GetValue($i) }
        [void]$rows.Add($row)
      }
    }
    return @{ columns = $cols; rows = $rows; total = $total }
  } finally { $r.Close() }
}

function ConvertTo-RRCsv($Columns, $Rows) {
  $q = { param($s) if ($null -eq $s) { '' } else { '"' + ([string]$s).Replace('"', '""') + '"' } }
  $sb = New-Object System.Text.StringBuilder
  [void]$sb.AppendLine((($Columns | ForEach-Object { & $q $_ }) -join ','))
  foreach ($row in $Rows) { [void]$sb.AppendLine((($row | ForEach-Object { & $q $_ }) -join ',')) }
  return $sb.ToString()
}

function Get-RRDeclareText([hashtable]$Values) {
  $lines = @()
  foreach ($k in ($Values.Keys | Sort-Object)) {
    $v = $Values[$k]
    if ($k -eq 'BranchID') { $lines += "DECLARE @BranchID uniqueidentifier = '$v';" }
    elseif ($v -is [datetime]) { $lines += "DECLARE @$k date = '$($v.ToString('yyyy-MM-dd'))';" }
    else { $lines += "DECLARE @$k nvarchar(4000) = N'" + ([string]$v).Replace("'", "''") + "';" }
  }
  return ($lines -join "`r`n")
}

function ConvertTo-RRJsonTable($Columns, $Rows) {
  $c = ($Columns | ForEach-Object { ConvertTo-RRJsonString $_ }) -join ','
  $rs = foreach ($row in $Rows) { '[' + (($row | ForEach-Object { ConvertTo-RRJsonString $_ }) -join ',') + ']' }
  return '"columns":[' + $c + '],"rows":[' + ($rs -join ',') + ']'
}

# Runs one check of checks.json and saves the exact SQL and the CSV of every query in the run folder.
# Returns JSON text.
function Invoke-RRCheck($Settings, $Check, $ParamsIn, [string]$RunDir, [string]$CaseCode, $Meta) {
  $values = @{ BranchID = [string]$Settings['branchId']; StoreIDs = [string]$Settings['storeIds'] }
  foreach ($p in @($Check.params)) {
    $raw = ''
    if ($ParamsIn -and $ParamsIn.PSObject.Properties[$p.name]) { $raw = ([string]$ParamsIn.PSObject.Properties[$p.name].Value).Trim() }
    if ($p.required -and -not $raw) { throw "Enter: $($p.label)" }
    if ($raw.Length -gt 200) { throw "Value too long: $($p.label)" }
    if ($p.type -eq 'date') {
      $d = [datetime]::MinValue
      if (-not [datetime]::TryParseExact($raw, 'yyyy-MM-dd', [Globalization.CultureInfo]::InvariantCulture, 'None', [ref]$d)) { throw "Date must be yyyy-MM-dd: $($p.label)" }
      $values[$p.name] = $d
    } else { $values[$p.name] = $raw }
  }
  $stamp = (Get-Date).ToString('yyyyMMdd-HHmmss')
  $safeCase = if (Test-RRSafeName $CaseCode) { $CaseCode } else { 'GENERAL' }
  $baseName = "$($safeCase)_db_$($Check.id)_$stamp"
  $dbDir = Join-Path $RunDir 'db'
  if (-not (Test-Path $dbDir)) { New-Item -ItemType Directory -Force -Path $dbDir | Out-Null }

  $header = @(
    "-- Regression Runner DB check (read only)",
    "-- Case      : $CaseCode",
    "-- Check     : $($Check.id), $($Check.title)",
    "-- Purpose   : $($Check.purpose)",
    "-- Compare   : $($Check.compare)",
    "-- Database  : $($Settings['sqlDatabase']) on $($Settings['sqlServer']) ($($Settings['companyLabel']), branch $($Settings['branchLabel']))",
    "-- Run       : $($Meta.runId), build $($Meta.build), tester $($Meta.tester)",
    "-- Executed  : $((Get-Date).ToString('yyyy-MM-dd HH:mm:ss'))",
    "-- Status    : Executed by the Regression Runner; compare the result with the screen to mark it Verified",
    ""
  ) -join "`r`n"
  $sqlText = $header + "-- Select everything below and press F5 in SSMS (one batch, no GO, so the DECLARE values stay in scope).`r`n" + (Get-RRDeclareText $values) + "`r`n`r`n"

  $conn = New-RRConnection $Settings
  $parts = @()
  $sw = [Diagnostics.Stopwatch]::StartNew()
  try {
    $n = 0
    foreach ($q in @($Check.queries)) {
      $n++
      $sqlText += "-- Q$n $($q.title)`r`n$($q.sql)`r`n`r`n"
      $res = Invoke-RRSelect $conn $q.sql $values 500
      $csvName = "$baseName`_Q$n.csv"
      Write-RRText (Join-Path $dbDir $csvName) (ConvertTo-RRCsv $res.columns $res.rows) -Bom
      $parts += '{"title":' + (ConvertTo-RRJsonString $q.title) + ',"total":' + $res.total + ',"csv":' + (ConvertTo-RRJsonString "db/$csvName") + ',' + (ConvertTo-RRJsonTable $res.columns $res.rows) + '}'
    }
  } finally { $conn.Close() }
  $sqlName = "$baseName.sql"
  Write-RRText (Join-Path $dbDir $sqlName) $sqlText -Bom
  $shown = @{}
  foreach ($k in $values.Keys) { if ($values[$k] -is [datetime]) { $shown[$k] = $values[$k].ToString('yyyy-MM-dd') } elseif ($k -ne 'BranchID' -and $k -ne 'StoreIDs') { $shown[$k] = $values[$k] } }
  return '{"ok":true,"checkId":' + (ConvertTo-RRJsonString $Check.id) + ',"at":' + (ConvertTo-RRJsonString (Get-Date).ToString('yyyy-MM-dd HH:mm:ss')) +
         ',"ms":' + $sw.ElapsedMilliseconds + ',"sql":' + (ConvertTo-RRJsonString "db/$sqlName") + ',"params":' + (ConvertTo-RRJson $shown) +
         ',"queries":[' + ($parts -join ',') + ']}'
}

function Test-RRConnection($Settings, [int]$Timeout = 20) {
  $conn = New-RRConnection $Settings $Timeout
  try {
    $res = Invoke-RRSelect $conn "SELECT DB_NAME() AS DatabaseName, @@SERVERNAME AS ServerName, SYSDATETIME() AS ServerTime, SUSER_SNAME() AS LoginName;" @{} 1
    $row = $res.rows[0]
    return [ordered]@{ ok = $true; database = $row[0]; server = $row[1]; time = $row[2]; login = $row[3] }
  } finally { $conn.Close() }
}

# A short reason for a failed connection, for the page and the case comments.
function Get-RRDbErrorText([string]$Message) {
  $m = $Message -replace '^Exception calling "\w+" with "\d+" argument\(s\): ', '' -replace '^"|"$', ''
  if ($m -match 'network-related|server was not found|not accessible|timeout|timed out') { return 'the database server cannot be reached from this PC (network, VPN or firewall)' }
  if ($m -match 'Login failed') { return 'the SQL login or password is not accepted' }
  if ($m -match 'No SQL password') { return 'no database password is saved in Settings' }
  if ($m -match 'Cannot open database') { return 'the database name in Settings is not on that server' }
  $first = ($m -split '(?<=\.)\s')[0]
  if ($first.Length -gt 160) { $first = $first.Substring(0, 160) + '...' }
  return $first
}
# Fixed read-only probe: is this work order in the QA database? Used once per automatic run to see whether
# MAC1 data reaches the database (a branch working with a local database keeps it on the PC until Sync).
function Test-RRWoInDb($Settings, [string]$WoNo) {
  $c = New-RRConnection $Settings 10
  try {
    $r = Invoke-RRSelect $c 'SELECT COUNT(*) AS N FROM SalWorkOrder WHERE WorkOrderNumber = @WoNo' @{ WoNo = $WoNo } 1
    return ([int]@($r.rows)[0][0] -gt 0)
  } finally { $c.Close() }
}

# Fixed read-only lookup (General-Queries G-RR15): the branch of Settings and the stores linked to it in
# InvStoreBranch (FK_InvStoreBranch_GenBranch, FK_InvStoreBranch_InvStore). Used to check, in mode A, that
# the store IDs of the tester belong to the tester's branch.
function Get-RRBranchStores($Settings) {
  $c = New-RRConnection $Settings 10
  try {
    $sql = 'SELECT b.BranchName, s.ID AS StoreID, s.StoreName, sb.IsDefault FROM GenBranch b LEFT JOIN InvStoreBranch sb ON sb.BranchID = b.ID LEFT JOIN InvStore s ON s.ID = sb.StoreID WHERE b.ID = @BranchID ORDER BY s.StoreName'
    $r = Invoke-RRSelect $c $sql @{ BranchID = [string]$Settings['branchId'] } 200
    $rows = @($r.rows)
    $stores = @($rows | Where-Object { $_[1] } | ForEach-Object { [ordered]@{ id = ([string]$_[1]).ToLower(); name = [string]$_[2]; isDefault = ([string]$_[3] -eq '1') } })
    return [ordered]@{ found = [bool]$rows.Count; branchName = $(if ($rows.Count) { [string]$rows[0][0] } else { '' }); stores = $stores }
  } finally { $c.Close() }
}

# Mode A check of the tester's branch and stores against the database. Returns @{ errors; warnings; info }.
function Test-RRBranchStores($Settings) {
  $err = @(); $warn = @()
  $r = Get-RRBranchStores $Settings
  if (-not $r.found) { return @{ errors = @("Your Branch ID $($Settings['branchId']) is not a branch of the database $($Settings['sqlDatabase'])."); warnings = @(); info = $r } }
  if ($r.branchName -and $Settings['branchLabel'] -and $r.branchName.Trim() -ine ([string]$Settings['branchLabel']).Trim()) { $warn += "Your branch name '$($Settings['branchLabel'])' differs from the database name '$($r.branchName)' of that Branch ID." }
  $linked = @($r.stores | ForEach-Object { $_.id })
  $mine = @(([string]$Settings['storeIds']) -split '[,;\s]+' | Where-Object { $_ } | ForEach-Object { $_.ToLower() })
  foreach ($sid in $mine) { if ($linked -notcontains $sid) { $err += "Store $sid is not linked to your branch $($r.branchName) (InvStoreBranch)." } }
  $missing = @($r.stores | Where-Object { $mine -notcontains $_.id })
  if ($missing.Count) { $warn += "Stores linked to your branch but not in your settings: $((@($missing | ForEach-Object { $_.name })) -join ', ')." }
  return @{ errors = $err; warnings = $warn; info = $r }
}
