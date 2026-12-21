# What MAC1 itself knows on this PC (asked by the user 2026-12-21): MAC1 keeps a local copy of its company
# data in %LOCALAPPDATA%\Minerets\MineretsMacOne\Data\<company>.db (SQLite). The runner reads it, read only,
# to fill the tester's settings by itself: branch name and ID, the stores and bays of the branch, the MAC1 user.
# This is MAC1's own file on this PC, opened read only; no connection to the QA database server is made.
# Passwords are never read (MAC1 keeps them encrypted in securestorage.dat, which is not opened).
# Keep this file ASCII only.

if (-not ('RRSqlite' -as [type])) {
  Add-Type -TypeDefinition @'
using System;
using System.Collections.Generic;
using System.Runtime.InteropServices;
public static class RRSqlite {
  [DllImport("winsqlite3.dll", CharSet = CharSet.Ansi)] static extern int sqlite3_open_v2(string file, out IntPtr db, int flags, IntPtr vfs);
  [DllImport("winsqlite3.dll")] static extern int sqlite3_close(IntPtr db);
  [DllImport("winsqlite3.dll", CharSet = CharSet.Unicode)] static extern int sqlite3_prepare16_v2(IntPtr db, string sql, int nBytes, out IntPtr stmt, IntPtr tail);
  [DllImport("winsqlite3.dll", CharSet = CharSet.Unicode)] static extern int sqlite3_bind_text16(IntPtr stmt, int i, string v, int n, IntPtr destructor);
  [DllImport("winsqlite3.dll")] static extern int sqlite3_step(IntPtr stmt);
  [DllImport("winsqlite3.dll")] static extern int sqlite3_column_count(IntPtr stmt);
  [DllImport("winsqlite3.dll")] static extern IntPtr sqlite3_column_text16(IntPtr stmt, int i);
  [DllImport("winsqlite3.dll")] static extern int sqlite3_finalize(IntPtr stmt);
  [DllImport("winsqlite3.dll")] static extern IntPtr sqlite3_errmsg16(IntPtr db);
  // Read only (SQLITE_OPEN_READONLY = 1, URI = 0x40 for immutable-free plain path).
  public static List<string[]> Query(string file, string sql, string[] args) {
    IntPtr db; var rows = new List<string[]>();
    if (sqlite3_open_v2(file, out db, 1, IntPtr.Zero) != 0) { string m = Marshal.PtrToStringUni(sqlite3_errmsg16(db)); sqlite3_close(db); throw new Exception("MAC1 local data could not be opened: " + m); }
    try {
      IntPtr st;
      if (sqlite3_prepare16_v2(db, sql, -1, out st, IntPtr.Zero) != 0) throw new Exception("MAC1 local data query failed: " + Marshal.PtrToStringUni(sqlite3_errmsg16(db)));
      try {
        if (args != null) for (int i = 0; i < args.Length; i++) sqlite3_bind_text16(st, i + 1, args[i], -1, new IntPtr(-1));
        int n = sqlite3_column_count(st);
        while (sqlite3_step(st) == 100) {
          var r = new string[n];
          for (int c = 0; c < n; c++) { IntPtr p = sqlite3_column_text16(st, c); r[c] = p == IntPtr.Zero ? null : Marshal.PtrToStringUni(p); }
          rows.Add(r);
        }
      } finally { sqlite3_finalize(st); }
    } finally { sqlite3_close(db); }
    return rows;
  }
}
'@
}

function Get-RRMac1DataDir { return (Join-Path $env:LOCALAPPDATA 'Minerets\MineretsMacOne\Data') }

# What MAC1's local data says for this PC. -BranchName: the branch MAC1 shows (header) or the saved one;
# -CompanyName: the company MAC1 shows; -CashierName: the user name the dashboard Cash Register shows.
# Returns @{ ok; message; company; branchName; branchId; stores = @(@{ id; name; isDefault }); bays; user; choices }.
function Get-RRMac1LocalInfo([string]$BranchName = '', [string]$CompanyName = '', [string]$CashierName = '') {
  $out = [ordered]@{ ok = $false; message = ''; file = ''; company = ''; branchName = ''; branchId = ''; stores = @(); bays = @(); user = ''; choices = @() }
  $dir = Get-RRMac1DataDir
  $dbs = @(Get-ChildItem -LiteralPath $dir -Filter '*.db' -ErrorAction SilentlyContinue | Where-Object { $_.BaseName -match '^[0-9a-fA-F-]{36}$' })
  if (-not $dbs.Count) { $out.message = "MAC1 has no local company data on this PC ($dir)."; return $out }
  # the company: the one MAC1 shows, else the most recently used file
  $pick = $null
  foreach ($f in ($dbs | Sort-Object LastWriteTime -Descending)) {
    $cn = ''; try { $rr = [RRSqlite]::Query($f.FullName, 'select CompanyName from GenCompany limit 1', $null); if ($rr.Count) { $cn = [string]$rr[0][0] } } catch { continue }
    if ($CompanyName) { if ($cn.Trim() -eq $CompanyName.Trim()) { $pick = @{ file = $f.FullName; name = $cn.Trim() }; break } }
    elseif (-not $pick) { $pick = @{ file = $f.FullName; name = $cn.Trim() } }
  }
  if (-not $pick) { $out.message = $(if ($CompanyName) { "MAC1 on this PC has no local data of the company '$CompanyName'." } else { 'The local company data of MAC1 could not be read.' }); return $out }
  $out.file = $pick.file; $out.company = $pick.name
  # the branch: the one asked for, else the only branch of this PC's terminals
  $bid = ''; $bname = ''
  if ($BranchName) {
    $r = [RRSqlite]::Query($pick.file, 'select ID, BranchName from GenBranch where trim(BranchName) = trim(?1) collate nocase', [string[]]@($BranchName))
    if ($r.Count) { $bid = [string]$r[0][0]; $bname = ([string]$r[0][1]).Trim() }
  }
  if (-not $bid -and -not $BranchName) {
    $r = [RRSqlite]::Query($pick.file, 'select distinct b.ID, b.BranchName from GenTerminal t join GenBranch b on b.ID = t.BranchID where t.TerminalName = ?1 collate nocase', [string[]]@($env:COMPUTERNAME))
    $out.choices = @(foreach ($x in $r) { ([string]$x[1]).Trim() })
    if ($r.Count -eq 1) { $bid = [string]$r[0][0]; $bname = ([string]$r[0][1]).Trim() }
  }
  if (-not $bid) {
    $out.message = $(if ($BranchName) { "MAC1 has no branch named '$BranchName' in its local data." } elseif ($out.choices.Count) { "This PC has terminals in $($out.choices.Count) branches ($($out.choices -join ', ')): open MAC1 on your branch, or enter the branch name." } else { 'No branch of this PC was found in the local data of MAC1.' })
    return $out
  }
  $out.branchId = $bid; $out.branchName = $bname
  $rs = [RRSqlite]::Query($pick.file, 'select s.ID, s.StoreName, sb.IsDefault from InvStoreBranch sb join InvStore s on s.ID = sb.StoreID where sb.BranchID = ?1 order by sb.IsDefault desc, s.StoreName', [string[]]@($bid))
  $out.stores = @(foreach ($x in $rs) { @{ id = [string]$x[0]; name = ([string]$x[1]).Trim(); isDefault = ($x[2] -eq '1') } })
  $rb = [RRSqlite]::Query($pick.file, 'select BayName from AutBay where BranchID = ?1 order by BayName', [string[]]@($bid))
  $out.bays = @(foreach ($x in $rb) { ([string]$x[0]).Trim() })
  if ($CashierName) {
    $u = [RRSqlite]::Query($pick.file, 'select UserName from SecSystemUser where trim(FullName) = trim(?1) collate nocase or trim(UserName) = trim(?1) collate nocase', [string[]]@($CashierName))
    if ($u.Count -eq 1) { $out.user = [string]$u[0][0] }
  }
  $out.ok = $true
  return $out
}

# The settings MAC1's data gives that differ from the saved ones. Returns @{ changes = ordered key -> value; notes }.
# Only settings that are empty, or that point to something MAC1 does not have for the branch, are changed.
function Get-RRSettingsFromMac1($Info, $Settings) {
  $ch = [ordered]@{}; $notes = @()
  if (-not $Info -or -not $Info.ok) { return @{ changes = $ch; notes = @($(if ($Info) { $Info.message })) } }
  if ([string]$Settings['branchLabel'] -ne $Info.branchName) { $ch['branchLabel'] = $Info.branchName }
  if (([string]$Settings['branchId']).Trim() -ne $Info.branchId) { $ch['branchId'] = $Info.branchId }
  $have = @(([string]$Settings['storeIds']) -split '[,;\s]+' | Where-Object { $_ })
  $ids = @($Info.stores | ForEach-Object { $_.id })
  if ($ids.Count -and (@($have | Where-Object { $ids -notcontains $_ }).Count -or -not $have.Count -or $ch.Contains('branchId'))) { $ch['storeIds'] = ($ids -join ', ') }
  elseif ($ids.Count -gt $have.Count) { $notes += "MAC1 links $($ids.Count) store(s) to the branch; the settings keep the $($have.Count) chosen." }
  $bay = ([string]$Settings['autoBay']).Trim()
  if ($Info.bays.Count -and $Info.bays -notcontains $bay) { $pref = @($Info.bays | Where-Object { $_ -match '^Bay\s*-\s*\d+$' })[0]; $ch['autoBay'] = $(if ($pref) { $pref } else { $Info.bays[0] }) }
  if ($Info.user -and ([string]$Settings['mac1User']).Trim() -ne $Info.user) { $ch['mac1User'] = $Info.user }
  if (-not ([string]$Settings['testerName']).Trim()) {
    $full = ''; try { Add-Type -AssemblyName System.DirectoryServices.AccountManagement; $full = [System.DirectoryServices.AccountManagement.UserPrincipal]::Current.DisplayName } catch { }
    if ($full) { $ch['testerName'] = $full }
  }
  return @{ changes = $ch; notes = $notes }
}

# In a run: uses what MAC1's data gives for this run (in memory) and logs it (Add-RRLog of the runner).
function Set-RRSettingsFromMac1($Info, [switch]$Quiet) {
  if (-not $Info.ok) { if (-not $Quiet) { Add-RRLog "Settings from MAC1: $($Info.message)" }; return }
  $fx = Get-RRSettingsFromMac1 $Info $script:Settings
  foreach ($n in @($fx.notes)) { if ($n -and -not $Quiet) { Add-RRLog "Settings from MAC1: $n" } }
  if ($fx.changes.Count) {
    # Used for this run only, never saved: the next run discovers them again (asked by the user 2026-12-21).
    foreach ($k in $fx.changes.Keys) { $script:Settings[$k] = $fx.changes[$k] }
    if ($fx.changes.Contains('branchId') -or $fx.changes.Contains('storeIds')) { $script:Settings['storeBranchId'] = $Info.branchId }
    Add-RRLog ("Found in MAC1 on this PC (used for this run, not saved): " + ((@($fx.changes.Keys | ForEach-Object { "$_ = $($fx.changes[$_])" })) -join '; ') + '.')
  } elseif (-not $Quiet) { Add-RRLog "Settings match MAC1 on this PC: branch $($Info.branchName) ($($Info.branchId)), $(@($Info.stores).Count) store(s), bays $($Info.bays -join ', ')." }
}

# The environment MAC1 on this PC points to (its preferences: MasterEnvironment, e.g. QA). '' when unknown.
function Get-RRMac1Environment {
  $f = Join-Path $env:LOCALAPPDATA 'Minerets\MineretsMacOne\Settings\preferences.dat'
  if (-not (Test-Path -LiteralPath $f)) { return '' }
  try { $t = [IO.File]::ReadAllText($f); $m = [regex]::Match($t, '"MasterEnvironment"\s*:\s*"([^"]*)"'); if ($m.Success) { return $m.Groups[1].Value } } catch { }
  return ''
}

# The test data of this run, chosen from MAC1's own data for the branch (asked by the user 2026-12-21): the
# team items are kept when this company sells them in the branch; otherwise a usable item is chosen. Nothing
# is saved. Returns @{ changes = ordered key -> value; notes }.
function Resolve-RRRunData($Info, $Settings) {
  $ch = [ordered]@{}; $notes = @(); $script:RRServiceStandIn = $false
  if (-not $Info -or -not $Info.ok) { return @{ changes = $ch; notes = @('the test data was not checked: ' + $(if ($Info) { $Info.message } else { 'no local data' })) } }
  $f = $Info.file; $bid = $Info.branchId
  $stores = @($Info.stores | ForEach-Object { $_.id })
  $inBranch = '(i.IsApplyToAllBranch = 1 or exists (select 1 from InvItemBranch ib where ib.ItemID = i.ID and ib.BranchID = ?2))'
  $ok = {
    param([string]$name, [int]$type)
    if (-not $name) { return $false }
    $r = [RRSqlite]::Query($f, "select count(*) from InvItem i where trim(i.ItemName) = trim(?1) collate nocase and i.DocumentStatusID = 2 and i.ItemTypeID = $type and $inBranch", [string[]]@($name, $bid))
    return ([int]$r[0][0] -gt 0)
  }
  # service
  $svc = [string]$Settings['autoService']
  if (-not (& $ok $svc 2)) {
    $r = [RRSqlite]::Query($f, "select i.ItemName from InvItem i where i.DocumentStatusID = 2 and i.ItemTypeID = 2 and $inBranch and i.ItemName not like '%Package%' order by (i.ItemName glob '*[^ -~]*'), i.ItemName limit 1", [string[]]@('', $bid))
    if ($r.Count) { $ch['autoService'] = ([string]$r[0][0]).Trim(); $notes += "service '$svc' is not sold in this branch: '$($ch['autoService'])' is used" }
    else { $script:RRServiceStandIn = $true; $notes += 'this company has no service item: a second product stands in for the service (the service cases then check a product line)' }
  }
  # product: sold in the branch and in stock in its stores
  $prd = [string]$Settings['autoProduct']
  $stock = { param([string]$name) if (-not $stores.Count) { return 0 }; $in = ($stores | ForEach-Object { "'" + ($_ -replace "'", '') + "'" }) -join ','; $r = [RRSqlite]::Query($f, "select coalesce(sum(t.BaseItemQuantity), 0) from InvStoreTransaction t join InvItem i on i.ID = t.ItemID where trim(i.ItemName) = trim(?1) collate nocase and t.StoreID in ($in)", [string[]]@($name)); return [double]$r[0][0] }
  if (-not (& $ok $prd 1) -or (& $stock $prd) -le 0) {
    $in = ($stores | ForEach-Object { "'" + ($_ -replace "'", '') + "'" }) -join ','
    $r = $null; if ($in) { $r = [RRSqlite]::Query($f, "select i.ItemName, sum(t.BaseItemQuantity) q from InvItem i join InvStoreTransaction t on t.ItemID = i.ID where i.DocumentStatusID = 2 and i.ItemTypeID = 1 and $inBranch and t.StoreID in ($in) group by i.ID having q > 0 order by (i.ItemName glob '*[^ -~]*'), q desc limit 2", [string[]]@('', $bid)) }
    if ($r -and $r.Count) { $ch['autoProduct'] = ([string]$r[0][0]).Trim(); $notes += "product '$prd' is not sold or not in stock in this branch: '$($ch['autoProduct'])' is used ($($r[0][1]) in stock)" } else { $notes += 'no product in stock was found for this branch' }
    if ($script:RRServiceStandIn -and $r -and $r.Count -gt 1) { $ch['autoService'] = ([string]$r[1][0]).Trim() }
  }
  if ($script:RRServiceStandIn -and -not $ch.Contains('autoService')) {
    $in = ($stores | ForEach-Object { "'" + ($_ -replace "'", '') + "'" }) -join ','
    $r2 = $null; if ($in) { $r2 = [RRSqlite]::Query($f, "select i.ItemName from InvItem i join InvStoreTransaction t on t.ItemID = i.ID where i.DocumentStatusID = 2 and i.ItemTypeID = 1 and $inBranch and t.StoreID in ($in) and trim(i.ItemName) <> trim(?1) group by i.ID having sum(t.BaseItemQuantity) > 0 order by (i.ItemName glob '*[^ -~]*'), sum(t.BaseItemQuantity) desc limit 1", [string[]]@($(if ($ch.Contains('autoProduct')) { $ch['autoProduct'] } else { $prd }), $bid)) }
    if ($r2 -and $r2.Count) { $ch['autoService'] = ([string]$r2[0][0]).Trim() }
  }
  if ($script:RRServiceStandIn -and $ch.Contains('autoService')) { $notes += "'$($ch['autoService'])' stands in for the service" }
  # return item (a service by default)
  $ret = [string]$Settings['autoReturnItem']
  if ($ret -and -not ((& $ok $ret 2) -or (& $ok $ret 1))) { $v = if ($ch.Contains('autoService')) { $ch['autoService'] } elseif (& $ok $svc 2) { $svc } elseif ($ch.Contains('autoProduct')) { $ch['autoProduct'] } else { $prd }; $ch['autoReturnItem'] = $v; $notes += "return item '$ret' is not sold in this branch: '$v' is used" }
  # bay
  if ($Info.bays.Count -and $Info.bays -notcontains ([string]$Settings['autoBay']).Trim()) { $pref = @($Info.bays | Where-Object { $_ -match '^Bay\s*-\s*\d+$' })[0]; $ch['autoBay'] = $(if ($pref) { $pref } else { $Info.bays[0] }) }
  # payment methods enabled for the branch (the payment cases of a method the branch lacks end Not run)
  $pm = [RRSqlite]::Query($f, 'select m.PaymentMethodName from GenBranchPaymentMethod bm join GenLkpPaymentMethod m on m.ID = bm.PaymentMethodID where bm.BranchID = ?1 order by m.PaymentMethodName', [string[]]@($bid))
  $ch['branchPaymentMethods'] = (@(foreach ($x in $pm) { ([string]$x[0]).Trim() }) -join ', ')
  return @{ changes = $ch; notes = $notes }
}

# In a run, on the dashboard: the company and branch MAC1 shows decide the run (read again a few times, the
# header is empty right after a screen change). The branch data and the test data are then taken for them.
# Returns @{ company; branch } or $null when the header could not be read.
function Set-RRRunContextFromHeader {
  $h = $null
  for ($i = 0; $i -lt 8; $i++) {
    try {
      if (-not (Test-RRDashboardShell)) { if ($i -in @(2, 5)) { try { Show-RRDashboard } catch { } }; Start-Sleep -Milliseconds 1500; continue }
      $x = Get-RRHeaderActual (Get-RRUi); if ($x.company -and $x.branch) { $h = $x; break }
    } catch { }
    Start-Sleep -Milliseconds 1500
  }
  if (-not $h) { Add-RRLog 'The MAC1 header (company and branch) could not be read on the dashboard: the settings are kept.'; return $null }
  $teamCo = [string]$script:Settings['companyLabel']; $setBr = [string]$script:Settings['branchLabel']
  if ($h.company -ne $teamCo -or $h.branch -ne $setBr) { Add-RRLog "MAC1 is on company '$($h.company)', branch '$($h.branch)': the run works there." }
  $team = [string]$script:Settings['teamCompanyLabel']; if (-not $team) { $team = $teamCo; $script:Settings['teamCompanyLabel'] = $teamCo }
  if ($h.company -ne $team -and $script:DbOk) { $script:DbOk = $false; $script:DbWhy = "the QA database of the settings belongs to '$team', and MAC1 is on '$($h.company)'"; Add-RRLog "DB checks are skipped in this run: $($script:DbWhy)." }
  $script:Settings['companyLabel'] = $h.company; $script:Settings['branchLabel'] = $h.branch
  if ($script:RunDoc) { try { $script:RunDoc.company = $h.company; $script:RunDoc.branch = $h.branch } catch { } }
  $li = Get-RRMac1LocalInfo -BranchName $h.branch -CompanyName $h.company
  Set-RRSettingsFromMac1 $li
  if ($li.ok) { $script:RRBranchBays = @($li.bays) }
  $rd = Resolve-RRRunData $li $script:Settings
  foreach ($k in $rd.changes.Keys) { $script:Settings[$k] = $rd.changes[$k] }
  foreach ($n in @($rd.notes)) { Add-RRLog "Test data: $n." }
  return $h
}
