# MAC1 Release Regression Runner

A small tool that runs the Release Regression of the MAC1 app and writes the report. Cases marked A run by themselves: the tool drives MAC1, compares the screen with the expected result and with the QA database, and takes the screenshots. The other cases are guided: you follow the steps and set the result. The tool runs on your PC only, reads the test cases of Azure DevOps Test Plan 2115 and checks the QA database read only. It never writes to Azure DevOps and never opens bugs.

## 1. What you need

| No | Item | Note |
|---|---|---|
| 1.1 | Windows 10 or 11 with Edge or Chrome | Nothing to install. The tool uses PowerShell, which is part of Windows |
| 1.2 | MAC1 installed and signed in to the QA company | The same company as in the Portal |
| 1.3 | The SQL password of the read only login | Ask QA. Needed only for the database checks |
| 1.4 | Network access to the QA database and to Azure DevOps | Optional. Without it you can still run the cases and write the report |

## 2. Start the tool

1. Unzip the folder to a place on your PC, for example `Documents\MAC1-Regression-Runner`. Do not run it from inside the zip.
2. Double click `Start-Regression.bat`. If Windows asks whether to run the file, choose Run.
3. A black window opens and the tool opens in your browser. Keep the black window open while you work. Close it to stop the tool.
4. If the browser did not open, copy the link shown in the black window into the browser.

## 3. First time only: Settings

1. Click Settings at the top right.
2. Enter your name and the SQL password, then click Test connection. The password is saved encrypted for your Windows user on this PC only.
3. Check the branch. The database checks use the branch of your MAC1 terminal. Use List branches and List stores to find the IDs if your branch is not Alshellah.
4. Click Save.

## 4. Run the regression

| No | Tab | What to do |
|---|---|---|
| 4.1 | Home | Enter the MAC1 build (System & Devices > About), the Portal version and the level, then Start run |
| 4.2 | 1. Prepare | Tick the preparation items. Read the known issues: a failure listed there is not a new finding |
| 4.3 | 2. Execute | Press Run automatic cases (top left) and let the tool work. Then work through the other cases from top to bottom, in business flow order: Smoke first, then Core, then Full |
| 4.4 | 3. Dashboard figures | Copy the eight Executive Summary values before the first transaction, and after each transaction you check. The change is calculated |
| 4.5 | 4. Finish and report | Choose the final decision, then Download Word report (or HTML report) and Zip the run folder |

When the automatic run finishes, or you stop it, a window asks: Download Word report or Not now. The Word report (`.docx`, opens in Word, no Word needed to create it) holds the build and environment, the suggested decision, the results per level, what the automatic run did (how it ended, times, documents it created in QA, events), the failed cases with bug drafts, the cases that did not pass, all cases, and per case its checks, notes, screenshots and database checks. A copy stays in the run folder.

### Automatic cases (marked A and A?)

60 cases run by themselves: 14 Smoke, 39 Core and 7 Full. Cases marked A were tried on MAC1. Cases marked A? follow their DevOps steps but were not tried on MAC1 yet: when one of them finds a difference it reports Needs investigation (never Failed), with a screenshot of the screen, so check that case by hand.

1. Before you start: MAC1 is open and signed in to the QA company, the database password is saved in Settings, and the vehicles in Settings (5281DRB, the VIS vehicle 1111BBB and 4114BDR) have no open work order. The tool reads the MAC1 version from About and opens the business day itself if it is not open.
2. Press Run automatic cases, or Run automatically on one case. A case that needs earlier cases of its flow runs them first.
   - The tool asks for the MAC1 user name and password first. It signs in with them whenever MAC1 shows the sign-in screen during the run: it first checks the environment shown next to the version (for example 'V (1.2.602) core (1.2.602) QA') and, when it is not the Environment of Settings, taps the version 5 times until it is; then it presses Login with username/Email, fills the user name and password and presses Log In. If the right environment cannot be set, it stops before signing in. Remember on this PC saves them encrypted for your Windows user; without it the password is used for this run only and then removed. The password is never written in the run, the log or the report.
   - The tool first looks for MAC1 on this PC, wherever it was installed (open app, Start menu or desktop shortcut, installed programs, usual folders), saves its place and opens it. If MAC1 is not found, a message says that MAC1 is not installed on this PC and nothing runs.
   - The tool handles what MAC1 shows on its way: a closed business day is opened with the start cash of Settings (also when MAC1 says 'open the day' in the middle of a case, then the step is done again), messages are closed with a safe button (Ok, Close, Cancel, never Delete or Confirm) and written in the case comment, Share and other panels are closed, the company card is opened, and MAC1 is started again if it closes. After a case that did not pass, MAC1 is put back on the dashboard before the next case. It reads the MAC1 version from About and warns when it differs from the build you typed. Screen: the automatic cases were tried on MAC1 on a Full HD screen (1920 x 1080) at display scale 100 percent. Other screens down to 1280 x 700 (after the scale: a laptop at 125 percent gives 1536 x 816) also run: the tool maps the work order screen by its edges (cart at the right, keypad and Payment at the bottom) and the other screens in proportion. These sizes were not tried on MAC1 yet, so the Ready to run card shows them in yellow; check the screenshots of the results. A smaller screen stops the run with a clear message, also when the screen changes during the run (for example a Remote Desktop window).
   - When a QA vehicle has an open work order it did not make, or is not found, the tool leaves it as it is and uses the second QA vehicle of Settings. Work orders the tool made are remembered (config\auto-wos.json): one left open by a stopped run is voided and the vehicle is used again. An occupied or missing bay is replaced by the first available bay, a missing return item by the cheapest available item. The sign-in screen is answered with the MAC1 user saved in Settings.
   - It stops with a clear message only when it cannot go on by itself: MAC1 not installed, the sign-in screen with no MAC1 user saved, MAC1 shown in Arabic (switch it to English), or a PC in use for 30 minutes.
   - If the QA database cannot be reached from this PC, the run still goes on: the cases check the screen only, the DB checks are skipped (each case says so), and the cases that need the database are marked Not run.
   - MAC1 data must reach the QA database. At the start the tool looks in the MAC1 menu: when the branch works with a local database (Sync under System & Devices), it presses Sync. If Sync fails, or the first new work order of the run is not in the QA database within 30 seconds, the DB checks of the rest of the run are skipped with that reason, instead of failing against a database that misses the data. A case whose DB checks were skipped is Needs investigation, not Passed: a Pass needs the database too.
   - Leaving a work order asks whether to save it. A work order an earlier automatic run left is deleted (Delete it); the work order of this run and any other work order are kept (Save as Draft).
3. Better not to use the PC while the tool works. If the mouse or keyboard is used, the tool pauses and goes on by itself once the PC has been left alone for 20 seconds; a window that comes up by itself (for example a Teams message) is pushed back. Stop on the panel ends the run after the current step.
4. Each automatic case gets its result, its steps marked OK or Fail, a comment with every value checked, screenshots with a red box around the checked value, and the database results. A failed case also gets a bug draft.
5. The tool creates real documents in the QA environment: work orders, invoices (Cash, Credit Card and the new payment methods), one voided work order and returns of 25.00 items, on the QA vehicles of Settings. A work order left open by a stopped case is paid in Cash at the end of the run. MAC1 reports each invoice as shared by email when Share Options is closed. Use QA only, never production.
6. If the run stopped in the middle, press Run automatically on the case where it stopped: it continues from the saved context (the work order and invoice of the run).
7. REG-APP-002 is partly automatic: the tool opens the day (or finds it open) and checks it; check the Opening Balance Summary by hand and set the result.

### Guided cases

For every guided case on the Execute tab:

1. Follow the steps in MAC1. You can mark each step OK or Fail.
2. Choose the result: Passed, Failed, Blocked, Needs investigation or Not run. Write the actual result: values seen and document numbers (WO, invoice, return). A reason is required for every result except Passed.
3. Add evidence:
   1. Capture MAC1 window: the tool brings MAC1 to the front and takes the picture.
   2. Capture screen in 3 seconds: switch to any window (Portal, printed preview) within 3 seconds.
   3. Or take a screenshot with Win+Shift+S and press Ctrl+V on the case.
   4. Highlight: draw a box around the value being checked.
   Each picture gets a caption band with the case, build, date and tester. The original picture is kept next to it.
4. For figures and documents, run the suggested database check: enter the WO, invoice or return number and click Run check. Compare the result with the screen.
5. A failed case gets a bug draft (title and severity). It stays in the report; QA opens the real bug.

Your work is saved after every change. You can close the browser and continue later from Home, Runs on this PC.

## 5. Rules of the run

1. Smoke first. One failed Smoke case rejects the build: stop and report.
2. Run Core only when Smoke has passed. Continue on a Core failure and report it.
3. Use one customer and vehicle (5281DRB or 5282GZT) through the flows, so the dashboard figures at the end check your own transactions.
4. A Pass needs evidence: a screenshot, and a database check for figures.
5. On a failure, repeat once and confirm the build before you record it.

## 6. Results

Every run has its own folder in `runs`:

| File | Content |
|---|---|
| `MAC1_Regression_Report_<build>_<level>_<time>.docx` | The Word report (see 4.5) |
| `report.html` | The HTML report: decision, results per level and flow, failed cases, bug drafts, figures, all cases, evidence |
| `results.tsv` | One line per case (case, DevOps ID, outcome, comment), for QA to load into Azure DevOps if wanted |
| `evidence` | Screenshots: `TC-xxx_ui_n.png` with the caption band and highlights, `TC-xxx_ui_n_raw.png` the original |
| `db` | Each database check: the exact SQL that ran (`.sql`, can be opened and run in SSMS) and the full result (`.csv`) |
| `run.json` | The saved state of the run |
| `auto\run.log` | The whole log of the automatic run, every step (the page shows the last 300 lines) |

To send the run to QA: Finish and report, Zip the run folder. The zip is created next to the folder and shown in Explorer.

## 7. Update the test cases

The tool ships with a copy of the cases. Before a release, click Update cases from DevOps on Home. It needs access to Azure DevOps with your Windows account. If it fails, the saved copy is kept. Runs already started keep their own copy of the cases.

## 8. Problems

| Problem | What to do |
|---|---|
| The black window closes at once | Open the tool folder, type `powershell` in the Explorer address bar and press Enter, then run `powershell -ExecutionPolicy Bypass -File app\server.ps1` to see the message. If PowerShell scripts are blocked on your PC, ask IT |
| The page says to open the link from the window | Use the link shown in the black window, or start the tool again |
| Capture MAC1 says MAC1 is not running | Open MAC1 and sign in, or use Capture screen |
| Capture MAC1 says MAC1 could not be brought to the front | Click on MAC1 once, come back to the browser and try again |
| Database check fails | Settings, Test connection. Check the password, the database of the right company and the network. Automatic cases still run without it, with screen checks only |
| MAC1 is not installed on this PC | Install MAC1, or enter its program file (Minerets.Shop.MacOne.exe) in Settings |
| The run stopped: MAC1 shows the sign-in screen | Save the MAC1 user and password in Settings (or sign in by hand), run again |
| The run stopped: MAC1 is shown in Arabic | Switch MAC1 to English in App Setting, run again |
| Update cases from DevOps fails | No access to DevOps from this PC or account. The saved copy of the cases is still used |
| The automatic run paused | The mouse or keyboard was used: leave the PC alone for 20 seconds and it goes on by itself |
| An automatic case is Blocked: the vehicle already has an open work order | Finish or void that work order in MAC1, or set another QA vehicle in Settings |
| An automatic case says Needs investigation | The tool could not finish the steps (a screen it did not expect). Read the comment and the last screenshot, then run the case by hand |
