# Phase 2, step 2.3: Session Manager.
# Proves the MAC1 session from what MAC1 shows (never from the window alone) and checks that the company and
# branch in the header are the ones of the run. On a mismatch the run PAUSES: the page shows the expected and
# the actual company and branch, the user corrects MAC1, presses Resume, and the session is checked again
# before the next step. The tool never switches company or branch by itself. Keep this file ASCII only.

$script:RRSession = @{ verifiedAt = $null; lastState = ''; checks = 0; pauses = 0 }

# The company and branch the run expects: from run.json, else from the settings.
function Get-RRExpectedContext {
  $co = ''; $br = ''
  if ($script:RunDoc) { $co = [string]$script:RunDoc.company; $br = [string]$script:RunDoc.branch }
  if (-not $co) { $co = [string]$script:Settings['companyLabel'] }
  if (-not $br) { $br = [string]$script:Settings['branchLabel'] }
  return @{ company = $co.Trim(); branch = $br.Trim() }
}

# The company and branch MAC1 shows in its dashboard header (the first two header texts after the avatar,
# seen on 1.2.602: 'QA - Company', 'Alshellah', then the time, the date and Hide Data).
# Only the header row is read: the texts on the row of 'Hide Data' (or of the time), wherever that row is.
# The row moves with the window placement (seen 2026-12-20 with MAC1 maximised on a second monitor: CY 98,
# then CY 33), so no fixed band is used when the anchor is found; there the tab icons and tab labels fell
# inside the old band CY 60-200 and, sorted by CX, came before the company. Icon glyphs and tab labels are
# never read. Without an anchor the old band is the fallback.
function Get-RRHeaderActual($Ui) {
  $top = @(@($Ui) | Where-Object { $_.Type -eq 'Text' -and $_.Name -and $_.CY -ge 0 -and $_.CY -le 300 -and $_.CX -ge 120 -and $_.CX -le 800 })
  $anchor = @($top | Where-Object { $_.Name.Trim() -match '^(Hide|Show) Data$' } | Sort-Object CY) | Select-Object -First 1
  if (-not $anchor) { $anchor = @($top | Where-Object { $_.Name.Trim() -match '^\d{1,2}:\d{2}\s*(AM|PM)?$' } | Sort-Object CY) | Select-Object -First 1 }
  if ($anchor) { $band = @($top | Where-Object { [Math]::Abs([double]$_.CY - [double]$anchor.CY) -le 12 }) }
  else { $band = @($top | Where-Object { $_.CY -ge 60 -and $_.CY -le 200 }) }
  $tabs = @('Overview', 'Sales', 'WO info', 'Cash', 'Inventory', 'Menu', 'Search', 'Quick Access')
  $hdr = @($band | Sort-Object CX)
  $names = @($hdr | ForEach-Object { $_.Name.Trim() } | Where-Object { $_ -and $_ -notmatch '[\uE000-\uF8FF]' -and $tabs -notcontains $_ -and $_ -notmatch '^\d{1,2}:\d{2}\s*(AM|PM)?$' -and $_ -notmatch '^(Mon|Tue|Wed|Thu|Fri|Sat|Sun),' -and $_ -notmatch '^(Hide|Show) Data$' })
  return @{ company = $(if ($names.Count -ge 1) { $names[0] } else { '' }); branch = $(if ($names.Count -ge 2) { $names[1] } else { '' }); texts = $names }
}

# One session check. -Full also proves the sign-in by opening the menu (its signed-in content) and closing it again.
# Returns @{ state; expected; actual; reason }. States: Authenticated, WrongContext, SignIn, CompanyChoice,
# NotOnDashboard, Mac1Closed, Unknown.
function Test-RRSession([switch]$Full) {
  $exp = Get-RRExpectedContext
  $proc = $script:RRMac.proc
  if ($proc) { try { $proc.Refresh() } catch { } }
  if (-not $proc -or $proc.HasExited) {
    # MAC1 was closed and opened again (by a person or by itself, seen 2026-12-20 while a run was paused): the
    # run links to the new MAC1 window and checks the session on it. It never starts MAC1 here.
    $np = Get-Process -Name ([string]$script:Settings['mac1Process']) -ErrorAction SilentlyContinue | Where-Object { $_.MainWindowHandle -ne [IntPtr]::Zero } | Select-Object -First 1
    if (-not $np) { return @{ state = 'Mac1Closed'; expected = $exp; actual = $null; reason = 'MAC1 is not running' } }
    $script:RRMac.proc = $np; $script:RRMac.pid = $np.Id; $script:RRMac.hwnd = $np.MainWindowHandle
    if (Get-Command Write-RRAutoLog -ErrorAction SilentlyContinue) { Write-RRAutoLog "MAC1 was opened again (process $($np.Id)): the run now uses that window." }
    try { Show-RRMac1 } catch { }
    if (Get-Command Wait-RRMac1Ready -ErrorAction SilentlyContinue) { try { [void](Wait-RRMac1Ready 90) } catch { if ($_.Exception.Message -like 'RR-*') { throw } } }
  }
  $ui = Get-RRUi
  # An open menu panel lies over the header (its title 'Menu' sits on the header row): close it first, as
  # the menu is left open after Sync (seen live 2026-12-20, 1.2.604), then read the screen again.
  if ((Get-Command Test-RRMenuOpen -ErrorAction SilentlyContinue) -and (Test-RRMenuOpen)) { Show-RRDashboard; $ui = Get-RRUi }
  $scr = Get-RRScreenName $ui
  if ($scr.screen -eq 'SignIn') { return @{ state = 'SignIn'; expected = $exp; actual = $null; reason = 'MAC1 shows the sign-in screen' } }
  if ($scr.screen -eq 'CompanyChoice') { return @{ state = 'CompanyChoice'; expected = $exp; actual = $null; reason = 'MAC1 shows the company cards' } }
  if ($scr.screen -ne 'Dashboard') { return @{ state = 'NotOnDashboard'; expected = $exp; actual = $null; reason = "MAC1 shows $($scr.screen); the header is read on the dashboard only" } }
  $act = Get-RRHeaderActual $ui
  if (-not $act.company -or -not $act.branch) { return @{ state = 'Unknown'; expected = $exp; actual = $act; reason = 'the header company or branch could not be read' } }
  $okCo = ($act.company -ieq $exp.company); $okBr = ($act.branch -ieq $exp.branch)
  if (-not ($okCo -and $okBr)) {
    $what = @(); if (-not $okCo) { $what += "company '$($act.company)' instead of '$($exp.company)'" }; if (-not $okBr) { $what += "branch '$($act.branch)' instead of '$($exp.branch)'" }
    return @{ state = 'WrongContext'; expected = $exp; actual = $act; reason = "MAC1 shows $($what -join ' and ')" }
  }
  if ($Full) {
    # The menu opens with its signed-in content. On 1.2.602 (read live 2026-12-19) it has no Log out entry:
    # it shows the close button, Quick Access and its entries (Open Day, Close Day, Workorder). Log out still
    # counts when a later build shows it.
    try {
      Open-RRMenu
      $mu = @(Get-RRUi)
      $lo = @($mu | Where-Object { $_.Type -eq 'Text' -and $_.Name -and $_.Name.Trim() -eq 'Log out' }).Count
      $qa = @($mu | Where-Object { $_.Type -eq 'Text' -and $_.Name -and $_.Name.Trim() -eq 'Quick Access' }).Count -and @($mu | Where-Object { $_.Id -eq 'MenuCloseButton' }).Count -and @($mu | Where-Object { $_.Id -eq 'MenuEntryTitle' }).Count -ge 2
      Show-RRDashboard
      if (-not $lo -and -not $qa) { return @{ state = 'Unknown'; expected = $exp; actual = $act; reason = 'the menu opened but shows neither its signed-in content (Quick Access) nor Log out' } }
    } catch {
      if ($_.Exception.Message -like 'RR-*') { throw }
      return @{ state = 'Unknown'; expected = $exp; actual = $act; reason = "the menu could not be checked: $($_.Exception.Message)" }
    }
  }
  return @{ state = 'Authenticated'; expected = $exp; actual = $act; reason = $(if ($Full) { 'header matches; the menu shows its signed-in content' } else { 'header matches' }) }
}

# Pauses the run until the user corrects MAC1 and presses Resume on the page, then checks again. Returns
# when the session is right; throws RR-STOP on Stop. The page reads $script:Status.paused.
function Wait-RRSessionFix($Check, [string]$When) {
  $script:RRSession.pauses++
  $resume = Join-Path $script:AutoDir 'resume.flag'
  Remove-Item -LiteralPath $resume -ErrorAction SilentlyContinue
  $shot = Save-RRIntelShot 'paused-wrong-context'
  $act = $Check.actual
  $script:Status.paused = [ordered]@{ since = (Get-Date).ToString('yyyy-MM-dd HH:mm:ss'); reason = $Check.reason; when = $When
    expectedCompany = $Check.expected.company; expectedBranch = $Check.expected.branch
    actualCompany = $(if ($act) { $act.company } else { '' }); actualBranch = $(if ($act) { $act.branch } else { '' })
    explain = 'The run is paused because MAC1 shows another company or branch than this run. Results on another branch would be wrong, and the tool never switches the branch itself. Switch MAC1 to the expected company and branch, then press Resume.' }
  Add-RRLog "PAUSED ($When): $($Check.reason). Expected company '$($Check.expected.company)', branch '$($Check.expected.branch)'. Switch MAC1 back, then press Resume on the page."
  Write-RRIntel 'session paused' $When ([ordered]@{ expected = $Check.expected; actual = $act }) $Check.reason 'pause the run until the user corrects MAC1 and presses Resume' 'none' 'paused' 'High' 'Wrong company or branch: no step may run on it.' -Evidence @($shot) | Out-Null
  Save-RRStatus
  while ($true) {
    if (Test-RRStopRequested) { $script:Status.paused = $null; throw 'RR-STOP: Stopped by the user while the run was paused for the wrong company or branch.' }
    if (Test-Path -LiteralPath $resume) {
      Remove-Item -LiteralPath $resume -ErrorAction SilentlyContinue
      $c2 = Test-RRSession
      if ($c2.state -eq 'Authenticated') {
        $script:Status.paused = $null
        $script:RRSession.verifiedAt = Get-Date
        Add-RRLog "Resumed: MAC1 shows company '$($c2.actual.company)', branch '$($c2.actual.branch)' again."
        Write-RRIntel 'session resumed' $When ([ordered]@{ actual = $c2.actual }) 'header matches the run again' 'resume' 'none' 'resumed' 'High' 'The user corrected MAC1; the session was checked before resuming.' -Shot -Key "resume|$(Get-Date)" | Out-Null
        Save-RRStatus
        return $c2
      }
      $script:Status.paused.reason = "Still not right after Resume: $($c2.reason)"
      $script:Status.paused.actualCompany = $(if ($c2.actual) { $c2.actual.company } else { '' }); $script:Status.paused.actualBranch = $(if ($c2.actual) { $c2.actual.branch } else { '' })
      Add-RRLog "Resume pressed, but $($c2.reason). Still paused."
      Save-RRStatus
    }
    Start-Sleep -Seconds 2
  }
}

# The check used by the runner: before the run (-Full), before each case, after each recovery (-Full).
# Sign-in and company cards are answered by the existing start-screen handling; a wrong company or branch
# pauses the run; a screen that is not the dashboard (a case continuing its flow) is recorded as not checked.
function Assert-RRSession([string]$When, [switch]$Full) {
  $script:RRSession.checks++
  for ($i = 0; $i -lt 3; $i++) {
    $c = Test-RRSession -Full:$Full
    $script:RRSession.lastState = $c.state
    switch ($c.state) {
      'Authenticated' {
        $script:RRSession.verifiedAt = Get-Date
        Write-RRIntel 'session check' $When ([ordered]@{ actual = $c.actual; full = [bool]$Full }) $c.reason 'continue' 'none' 'verified' 'High' "Company and branch match the run$(if ($Full) { '; signed in (menu content shown)' })." -Key "sess|$When|ok" | Out-Null
        return $c
      }
      'WrongContext' { return (Wait-RRSessionFix $c $When) }
      { $_ -in @('SignIn', 'CompanyChoice') } {
        Write-RRIntel 'session check' $When ([ordered]@{ state = $c.state }) $c.reason 'answer the start screen with the existing sign-in and company handling, then check again' 'existing handler' 'retry' 'High' 'The session is not on the dashboard yet.' -Shot -Key "sess|$When|$($c.state)" | Out-Null
        if (-not (Resolve-RRStartScreens)) { Start-Sleep -Seconds 2 }
        try { Show-RRDashboard } catch { if ($_.Exception.Message -like 'RR-*') { throw } }
      }
      'NotOnDashboard' {
        $age = if ($script:RRSession.verifiedAt) { [int]((Get-Date) - $script:RRSession.verifiedAt).TotalMinutes } else { -1 }
        Write-RRIntel 'session check' $When ([ordered]@{ state = $c.state }) $c.reason 'not checked now (the case continues its flow on this screen; the check follows on the next dashboard)' 'none' 'deferred' 'Medium' "Not Verified at this point. Last verified $(if ($age -ge 0) { "$age min ago" } else { 'never in this run' })." -Key "sess|$When|nd" | Out-Null
        return $c
      }
      'Mac1Closed' { return $c }
      default {
        Write-RRIntel 'session check' $When ([ordered]@{ state = $c.state; actual = $c.actual }) $c.reason 'read again' 'none' 'retry' 'Low' 'The session could not be proven.' -Shot -Key "sess|$When|unk" | Out-Null
        Start-Sleep -Seconds 2
      }
    }
  }
  return $c
}
