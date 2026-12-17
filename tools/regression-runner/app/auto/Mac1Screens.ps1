# MAC1 screens: the steps the automatic cases use (menu, dashboard, work order, payment, return).
# Every step finds its button or field by the text MAC1 shows (UI Automation), not by fixed screen
# positions, so it works on another screen size. Keep this file ASCII only.

$script:Drawer = @(0, 40, 380, 1040)      # the side menu, left edge of the window

function Test-RRDashboard { return [bool](Find-RRUi -Name 'Executive Summary') -and [bool](Find-RRUi -Name 'Overview') }

function Test-RRMenuOpen { return [bool](Find-RRUi -Name 'Quick Access') }

# Side panels (Share Options, the Share result) and message boxes cover the screen while UI Automation
# still lists the elements behind them. Close them before clicking anything behind.
function Clear-RROverlays {
  for ($i = 0; $i -lt 5; $i++) {
    $ui = Get-RRUi
    $done = @(Select-RRUi $ui -Name 'Done' -Type Button)[0]
    if ($done -and @(Select-RRUi $ui -Match '^Shared successfully|^Share$').Count) { Write-RRAutoLog 'Close the Share result'; Invoke-RRClickAt $done.CX $done.CY 1200; continue }
    if ($done -and @(Select-RRUi $ui -Name 'Return Completed').Count) { Write-RRAutoLog 'Close Return Completed'; Invoke-RRClickAt $done.CX $done.CY 1500; continue }
    if (@(Select-RRUi $ui -Name 'Share Options').Count) { Close-RRShareOptions; continue }
    if (Close-RRMessage) { continue }
    return
  }
}

function Open-RRMenu {
  for ($i = 0; $i -lt 4; $i++) {
    if (Test-RRMenuOpen) { return }
    Clear-RROverlays
    $icon = Find-RRUi -Type Image -Region @(0, 60, 90, 140)
    if (-not $icon) { $icon = Find-RRUi -Type Button -Region @(0, 40, 90, 140) }
    if (-not $icon) { throw 'The MAC1 menu icon was not found. Go to the dashboard and try again.' }
    Write-RRAutoLog 'Open the menu'
    Invoke-RRClickAt $icon.CX $icon.CY 1200
    if (Wait-RRUi -Name 'Quick Access' -TimeoutSec 4 -Optional) { return }
  }
  throw 'The MAC1 menu did not open.'
}

# Opens a menu entry, for example Open-RRMenuItem 'Operations' 'Return Invoice'.
function Open-RRMenuItem([string]$Section, [string]$Item) {
  Open-RRMenu
  $top = Find-RRUi -Name $Section -Region $script:Drawer
  for ($i = 0; $i -lt 3 -and (-not $top -or $top.CY -gt 990); $i++) {
    # A section low in the menu can be cut by the window edge: scroll the menu down first.
    Invoke-RRWheel 190 700 -480
    $top = Find-RRUi -Name $Section -Region $script:Drawer
  }
  if (-not $top) { throw "Menu section '$Section' was not found." }
  $hit = Find-RRMenuEntry $top $Item
  if (-not $hit) {
    Invoke-RRClick -Name $Section -Region $script:Drawer -WaitMs 1000 | Out-Null
    $top = Wait-RRUi -Name $Section -Region $script:Drawer
    $hit = Find-RRMenuEntry $top $Item
    if (-not $hit) { throw "Menu entry '$Section > $Item' was not found." }
  }
  Write-RRAutoLog "Menu: $Section > $Item"
  Invoke-RRClickAt $hit.CX $hit.CY 1500
}

# An entry of an open section: below the section header and above the next header. Headers have the
# same width as the section header text; entries are wider (their icon sits further left).
function Find-RRMenuEntry($Top, [string]$Item) {
  $ui = Get-RRUi
  $below = @(Select-RRUi $ui -Type Text -Region @(0, ($Top.CY + 15), 380, 1040))
  $nextHeader = @($below | Where-Object { [Math]::Abs($_.W - $Top.W) -le 3 -and $_.Name } | Sort-Object CY)[0]
  $limit = if ($nextHeader) { $nextHeader.CY } else { 1040 }
  return @($below | Where-Object { $_.Name.Trim() -ieq $Item -and $_.CY -lt $limit -and $_.W -gt $Top.W + 5 } | Sort-Object CY)[0]
}

function Get-RRBackButton { return (Find-RRUi -Type Button -Region @(0, 40, 110, 140)) }

# Goes back to the POS dashboard: closes popups and presses Back until the dashboard shows.
function Show-RRDashboard {
  for ($i = 0; $i -lt 8; $i++) {
    Clear-RROverlays
    if (Test-RRMenuOpen) {
      $menuClose = Find-RRUi -Type Button -Region @(300, 60, 380, 140)
      if ($menuClose) { Invoke-RRClickAt $menuClose.CX $menuClose.CY 900; continue }
    }
    if (Test-RRDashboard) {
      # Figures hidden with Hide Data cannot be read: show them.
      $show = Find-RRUi -Name 'Show Data' -Type Text -Region @(380, 60, 900, 140)
      if ($show) { Write-RRAutoLog 'Show Data'; Invoke-RRClickAt $show.CX $show.CY 1200 }
      return
    }
    if (Resolve-RRStartScreens) { continue }
    $back = Get-RRBackButton
    if ($back) { Write-RRAutoLog 'Back'; Invoke-RRClickAt $back.CX $back.CY 2000; continue }
    if ($i -ge 3) { Write-RRAutoLog 'Press Esc'; Send-RRKeys '{ESC}'; Start-Sleep -Seconds 1; continue }
    Start-Sleep -Seconds 2
  }
  if (-not (Test-RRDashboard)) { throw 'The MAC1 dashboard could not be reached (Back, Esc and closing the messages did not help).' }
}

# Closes a MAC1 message box (icon, text and an X button above it). Returns its text, or $null.
function Close-RRMessage {
  $ui = Get-RRUi
  $msg = @($ui | Where-Object { $_.Type -eq 'Text' -and $_.Name -and $_.CX -gt 420 -and $_.CX -lt 1500 -and $_.CY -gt 220 -and $_.CY -lt 840 -and $_.H -ge 20 -and
      ($_.Name -match $script:RRMessagePattern -or $_.Name -match $script:RRDayPattern) })[0]
  if (-not $msg) { return $null }
  if ($msg.Name -match $script:RRDayPattern) { $script:RRDayNeeded = $true }
  $script:RRLastMessage = $msg.Name
  # The X above the text, or a safe button below it. Buttons that change data are never pressed here.
  $x = @(Select-RRUi $ui -Type Button -Region @($msg.CX, ($msg.CY - 170), ($msg.CX + 340), ($msg.CY - 10)) | Where-Object { -not $_.Name })[0]
  if (-not $x) {
    $x = @($ui | Where-Object { $_.Type -eq 'Button' -and $_.Name -and $_.Name.Trim() -match $script:RRSafeButtons -and [Math]::Abs($_.CX - $msg.CX) -le 420 -and $_.CY -gt $msg.CY -and $_.CY -lt $msg.CY + 260 } | Sort-Object CY)[0]
  }
  if ($x) { Write-RRAutoLog "Close message: $($msg.Name)"; Invoke-RRClickAt $x.CX $x.CY 900 }
  else { Write-RRAutoLog "Message without a close button: $($msg.Name)" }
  return $msg.Name
}

# Closes Share Options with its back arrow. On 1.2.602 closing it (X or back arrow) made MAC1 report the
# document as shared via email.
# When MAC1 still reports "Shared successfully", the result panel is closed with Done and the fact is
# kept in $script:RRShared for the case notes.
$script:RRShared = @()
function Close-RRShareOptions {
  $t = Wait-RRUi -Name 'Share Options' -TimeoutSec 2 -Optional
  if (-not $t) { return }
  $back = Find-RRUi -Type Button -Region @(0, ($t.CY - 25), ($t.X - 2), ($t.CY + 25))
  $x = Find-RRUi -Type Button -Region @(($t.X + $t.W - 80), ($t.CY - 25), ($t.X + $t.W + 80), ($t.CY + 25))
  $btn = if ($back) { $back } else { $x }
  if (-not $btn) { throw 'The close button of Share Options was not found.' }
  Write-RRAutoLog $(if ($back) { 'Close Share Options (back arrow)' } else { 'Close Share Options (X)' })
  Invoke-RRClickAt $btn.CX $btn.CY 1200
  $shared = Wait-RRUi -Name 'Shared successfully' -TimeoutSec 12 -Optional
  if ($shared) {
    $how = @(Get-RRUi | Where-Object { $_.Type -eq 'Text' -and $_.Name -match 'shared via' })[0]
    $script:RRShared += "Closing Share Options without choosing an option showed 'Shared successfully' ($(if ($how) { $how.Name } else { 'no detail' }))."
    Write-RRAutoLog 'MAC1 showed Shared successfully after Share Options was closed.'
    $done = Find-RRUi -Name 'Done' -Type Button
    if ($done) { Invoke-RRClickAt $done.CX $done.CY 1200 }
  }
}
# Reads an amount shown as separate texts (currency sign, whole part, ".00") on the row of a label.
# -Right limits to texts right of the label start; returns [decimal] or $null.
function Read-RRAmount([string]$Label, $Region, [int]$Index = 0, [int]$Reach = 60) {
  $ui = Get-RRUi
  $labels = @(Select-RRUi $ui -Name $Label -Type Text -Region $Region)
  if ($labels.Count -le $Index) { return $null }
  $l = $labels[$Index]
  $parts = @($ui | Where-Object { $_.Type -eq 'Text' -and [Math]::Abs($_.CY - $l.CY) -le 9 -and $_.X -gt $l.X -and $_.X -le ($l.X + $l.W + $Reach) -and
      $_.Name -match '^[\d,]+$|^\.\d+$|^-$' } | Sort-Object X)
  if (-not $parts.Count) { return $null }
  $txt = (($parts | ForEach-Object { $_.Name }) -join '') -replace ',', ''
  $d = 0
  if ([decimal]::TryParse($txt, [System.Globalization.NumberStyles]::Number, [System.Globalization.CultureInfo]::InvariantCulture, [ref]$d)) { return $d }
  return $null
}

# Reads the dashboard Executive Summary and Cash Register figures (Overview tab).
function Read-RRDashboardFigures {
  $names = @('Inventory Value', 'Daily Sales (Incl. VAT)', 'Daily Net Sales (Excl. VAT)', 'Gross Profit (Excl. VAT)', 'Output VAT', 'Input VAT', 'Net VAT Payable',
             'Opening Cash Balance', 'Expected Cash Balance')
  $ui = Get-RRUi
  $fig = [ordered]@{}
  foreach ($n in $names) {
    $l = @($ui | Where-Object { $_.Type -eq 'Text' -and $_.Name.Trim() -ieq $n })[0]
    if (-not $l) { $fig[$n] = $null; continue }
    $parts = @($ui | Where-Object { $_.Type -eq 'Text' -and [Math]::Abs($_.CY - $l.CY) -le 9 -and $_.CX -gt $l.CX -and $_.Name -match '^[\d,]+$|^\.\d+$' } | Sort-Object X)
    $txt = (($parts | ForEach-Object { $_.Name }) -join '') -replace ',', ''
    $d = 0
    $fig[$n] = if ([decimal]::TryParse($txt, [System.Globalization.NumberStyles]::Number, [System.Globalization.CultureInfo]::InvariantCulture, [ref]$d)) { $d } else { $null }
  }
  $gm = @($ui | Where-Object { $_.Type -eq 'Text' -and $_.Name -match '^-?[\d.]+%$' -and $_.CX -gt 1500 })[0]
  $fig['Gross Margin'] = if ($gm) { $gm.Name } else { $null }
  return $fig
}

# Words of the messages MAC1 shows, the day-not-open texts, and the buttons that only close a message.
$script:RRMessagePattern = '(not allowed|Please|sure|error|failed|success|saved|cannot|can not|must|required|invalid|unable|not available|unavailable|denied|permission|exceed|already|warning|no internet|connection|try again|went wrong|want to|print|update|new version|environment)'
$script:RRDayPattern = '(open the day|open a day|open day first|day is not open|day not open|day is closed|not opened|no (open|active) (working |business )?day|working day is not|business day is not|shift is not open|open (a|the) shift)'
$script:RRSafeButtons = '^(Ok|OK|Close|Cancel|No|Later|Not now|Skip|Dismiss|Back)$'
$script:RRDayNeeded = $false
$script:RRLastMessage = $null
$script:RRLoginTried = 0

# Screens before the dashboard: the company cards (the card of the company in Settings is clicked) and
# the sign-in screen (the run stops: the tool does not know the password).
function Resolve-RRStartScreens {
  $ui = Get-RRUi
  if (Test-RRDashboard) { return $false }
  # The sign-in screen: its title or its username switch, or a password field together with a Log In button.
  $title = @($ui | Where-Object { $_.Name -match '(?i)^\s*Login to MAC ?One|^\s*Login with username' }).Count
  $pwd = @($ui | Where-Object { $_.Type -eq 'Edit' -and $_.Name -match '(?i)password' }).Count
  $btn = @($ui | Where-Object { $_.Type -eq 'Button' -and $_.Name -match '(?i)^\s*(log ?in|sign ?in)\b' }).Count
  if ($title -or ($pwd -and $btn)) { Invoke-RRMac1Login; return $true }
  # The cases read the English screen texts: a MAC1 shown in Arabic cannot be driven.
  $arabic = @($ui | Where-Object { $_.Type -eq 'Text' -and $_.Name -match '[\u0600-\u06FF]{3,}' -and $_.Name -notmatch '[A-Za-z]' })
  if ($arabic.Count -ge 8 -and -not (Get-RRBackButton)) { throw 'RR-STOP: MAC1 is shown in Arabic. Switch MAC1 to English (Menu > System & Devices > App Setting), then run the automatic cases again.' }
  $company = [string]$script:Settings['companyLabel']
  if ($company) {
    $card = @(Select-RRUi $ui -Name $company -Type Text | Sort-Object CY)[0]
    if ($card -and -not (Get-RRBackButton) -and -not (Find-RRUi -Name 'Quick Access')) {
      Write-RRAutoLog "Company cards: open $company"
      Invoke-RRClickAt $card.CX $card.CY 5000
      return $true
    }
  }
  return $false
}

# Puts MAC1 in a clean state after a case that did not finish: MAC1 running, no message or panel open,
# the dashboard shown, the business day open. Returns what it did, for the log.
function Resolve-RRScreen {
  $did = @()
  if (-not $script:RRMac.proc -or $script:RRMac.proc.HasExited -or (& { $script:RRMac.proc.Refresh(); $script:RRMac.proc.HasExited })) {
    $did += 'MAC1 was closed: started it again'
    $f = Find-RRMac1Exe ([string]$script:Settings['mac1Process']) ([string]$script:Settings['mac1Exe'])
    Connect-RRMac1 ([string]$script:Settings['mac1Process']) $f.path 180 ([string]$f.aumid) | Out-Null
    Show-RRMac1
    $did += "MAC1 ready: $(Wait-RRMac1Ready 90)"
  }
  Show-RRMac1
  Show-RRDashboard
  if ($script:RRLastMessage) { $did += "message closed: $($script:RRLastMessage)" }
  $d = Ensure-RRDayOpen
  if ($d.opened) { $did += 'business day opened' }
  return ($did -join '; ')
}

# After MAC1 was started: waits until it shows the dashboard, the company cards or the sign-in screen.
function Wait-RRMac1Ready([int]$TimeoutSec = 90) {
  $deadline = (Get-Date).AddSeconds($TimeoutSec)
  while ((Get-Date) -lt $deadline) {
    Assert-RRNotStopped
    $ui = Get-RRUi
    if (@(Select-RRUi $ui -Name 'Executive Summary').Count) { return 'dashboard' }
    if (@($ui | Where-Object { ($_.Type -eq 'Edit' -and $_.Name -match '(?i)password|user ?name') -or $_.Name -match '(?i)^Login to MAC ?One|^\s*Login with username' }).Count) { return 'sign-in' }
    $company = [string]$script:Settings['companyLabel']
    if ($company -and @(Select-RRUi $ui -Name $company -Type Text).Count -and -not (Get-RRBackButton)) { return 'company cards' }
    if (Close-RRMessage) { continue }
    Start-Sleep -Seconds 2
  }
  return 'not ready'
}

# ---------------------------------------------------------------- sign-in screen
# The environment MAC1 shows next to its version on the sign-in screen, for example
# 'V (1.2.602) core (1.2.602) QA'. Returns @{ env; version; el } (env $null when not shown).
function Get-RRLoginEnv {
  $ui = Get-RRUi
  $v = @($ui | Where-Object { $_.Type -eq 'Text' -and $_.Name -match '(?i)^\s*V\s*\(\s*\d+\.\d+' })[0]
  if (-not $v) { return @{ env = $null; version = $null; el = $null } }
  $env = $null
  $m = [regex]::Match($v.Name, '(?i)core\s*\([^)]*\)\s*([A-Za-z][\w\-]*)\s*$')
  if (-not $m.Success) { $m = [regex]::Match($v.Name, '\)\s*([A-Za-z][\w\-]*)\s*$') }
  if ($m.Success) { $env = $m.Groups[1].Value }
  if (-not $env) {
    # The environment can be its own text right of the version.
    $e = @($ui | Where-Object { $_.Type -eq 'Text' -and [Math]::Abs($_.CY - $v.CY) -le 10 -and $_.X -gt $v.X -and $_.Name -match '^[A-Za-z][\w\-]{0,15}$' -and $_.Name -notmatch '(?i)help' } | Sort-Object X)[0]
    if ($e) { $env = $e.Name.Trim() }
  }
  $ver = [regex]::Match($v.Name, '\((\d+(\.\d+)+)\)').Groups[1].Value
  return @{ env = $env; version = $ver; el = $v }
}

# Puts the sign-in screen on the environment of Settings: five taps on the version change the environment;
# repeated until the expected one shows (or a list of environments opens and the expected one is picked).
function Set-RRLoginEnv([string]$Want) {
  if (-not $Want) { return }
  for ($round = 0; $round -lt 8; $round++) {
    $cur = Get-RRLoginEnv
    if (-not $cur.el) { Write-RRAutoLog 'The version and environment are not shown on the sign-in screen.'; return }
    if ($cur.env -and $cur.env -ieq $Want) { Write-RRAutoLog "Sign-in screen environment: $($cur.env) (MAC1 $($cur.version))."; return }
    $pick = @(Get-RRUi | Where-Object { $_.Name -and $_.Name.Trim() -ieq $Want -and $_.Type -in @('Text', 'Button', 'ListItem', 'RadioButton') -and [Math]::Abs($_.CY - $cur.el.CY) -gt 20 })[0]
    if ($pick) { Write-RRAutoLog "Environment list: choose $Want"; Invoke-RRClickAt $pick.CX $pick.CY 2000; Close-RRMessage | Out-Null; continue }
    Write-RRAutoLog "Sign-in screen shows environment '$($cur.env)', Settings say '$Want': tapping the version 5 times."
    for ($k = 0; $k -lt 5; $k++) { Invoke-RRClickAt $cur.el.CX $cur.el.CY 150 }
    Start-Sleep -Seconds 2
    Close-RRMessage | Out-Null
  }
  $last = Get-RRLoginEnv
  throw "RR-STOP: MAC1 could not be set to the $Want environment on the sign-in screen (it shows '$($last.env)'). Choose $Want by hand (tap the version 5 times), sign in, then run again."
}

# Signs in on the MAC1 sign-in screen with the MAC1 user of Settings (or of this run): checks the
# environment first, switches to 'Login with username/Email', fills user name and password, presses Log In.
function Invoke-RRMac1Login {
  $user = [string]$script:Settings['mac1User']
  $pass = Get-RRSqlPassword $script:Settings 'mac1PasswordEnc'
  Set-RRLoginEnv ([string]$script:Settings['environmentLabel'])
  if (-not $user -or -not $pass) { throw 'RR-STOP: MAC1 shows the sign-in screen and no MAC1 user was given. Start the automatic run again and enter the MAC1 user name and password.' }
  if ($script:RRLoginTried -ge 2) { throw 'RR-STOP: MAC1 still shows the sign-in screen after signing in twice. Check the MAC1 user name and password, then run again.' }
  $script:RRLoginTried++
  $ui = Get-RRUi
  $switch = @($ui | Where-Object { $_.Name -match '(?i)^\s*Login with username' })[0]
  if ($switch) { Write-RRAutoLog 'Click Login with username/Email'; Invoke-RRClickAt $switch.CX $switch.CY 1500; $ui = Get-RRUi }
  $edits = @($ui | Where-Object { $_.Type -eq 'Edit' } | Sort-Object CY)
  $pf = @($edits | Where-Object { $_.Name -match '(?i)password' })[0]
  $uf = @($edits | Where-Object { $_.Name -match '(?i)user|e-?mail|login' -and $_.Name -notmatch '(?i)password' })[0]
  if (-not $pf -and $edits.Count -ge 2) { $pf = $edits[-1] }
  if (-not $uf) { $uf = @($edits | Where-Object { -not $pf -or $_.CY -lt $pf.CY } | Sort-Object CY | Select-Object -Last 1)[0] }
  if (-not $uf -or -not $pf -or $uf.CY -eq $pf.CY) { throw 'The user name and password fields were not found on the sign-in screen (after Login with username/Email).' }
  Write-RRAutoLog "Sign in as $user"
  Invoke-RRClickAt $uf.CX $uf.CY 400; Send-RRKeys '^a'; Send-RRKeys '{BACKSPACE}'; Send-RRText $user
  Invoke-RRClickAt $pf.CX $pf.CY 400; Send-RRKeys '^a'; Send-RRKeys '{BACKSPACE}'; Send-RRText $pass
  $pass = $null
  $btn = @(Get-RRUi | Where-Object { $_.Type -eq 'Button' -and $_.Name -match '(?i)^\s*(log ?in|sign ?in)\b' -and $_.Name -notmatch '(?i)with' })[0]
  if ($btn) { Invoke-RRClickAt $btn.CX $btn.CY 1500 } else { Send-RRKeys '{ENTER}' }
  $deadline = (Get-Date).AddSeconds(40)
  while ((Get-Date) -lt $deadline) {
    Start-Sleep -Seconds 2
    $m = Close-RRMessage
    if ($m) { throw "RR-STOP: MAC1 did not accept the sign-in: $m" }
    if (-not @(Get-RRUi | Where-Object { $_.Name -match '(?i)^Login to MAC ?One' }).Count) { Write-RRAutoLog 'Signed in.'; return }
  }
  throw 'MAC1 still shows the sign-in screen 40 seconds after Log In.'
}