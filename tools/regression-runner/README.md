# MAC1 Release Regression Runner

A small tool that runs the Release Regression of the MAC1 app and writes the report. Cases marked A run by themselves: the tool drives MAC1, compares the screen with the expected result and, in mode A, with the QA database, and takes the screenshots. The other cases are guided: you follow the steps and set the result. The tool runs on your PC only and reads the test cases of Azure DevOps Test Plan 2115. It checks the QA database read only, and only in mode A. It never writes to Azure DevOps and never opens bugs.

## 1. What you need

| No | Item | Note |
|---|---|---|
| 1.1 | Windows 10 or 11 with Microsoft Edge | Nothing to install. The tool uses PowerShell, which is part of Windows. Edge also makes the PDF report |
| 1.2 | MAC1 installed and signed in to the QA company, in English | The same company as in the Portal |
| 1.3 | Your own QA branch in MAC1 | Each QA engineer works on their own branch. Two testers must not use the same branch during a run, because the business day and the cash register belong to the branch |
| 1.4 | A screen of 1920 x 1080 at display scale 100 percent | Other sizes run with a warning and are not supported in this release |
| 1.5 | Only for mode A: the read only SQL login and its password, and network access to the QA database | Ask QA. Without them, use mode B |
| 1.6 | Optional: access to Azure DevOps with your Windows account | Only to update the test cases |

## 2. Start the tool

1. Unzip the folder to a place on your PC, for example `Documents\MAC1-Regression-Runner`. Do not run it from inside the zip, and do not put it in a shared network folder.
2. Double click `Start-Regression.bat`. If Windows asks whether to run the file, choose Run.
3. A black window opens and the tool opens in your browser. Keep the black window open while you work. Close it to stop the tool.
4. If the browser did not open, copy the link shown in the black window into the browser.

## 3. Settings

The settings come in four parts. Settings, at the top right, shows each part.

| No | Part | Who sets it | Where it is kept |
|---|---|---|---|
| 3.1 | My settings: your name, your branch name, your Branch ID and store IDs, bay, MAC1 user and password, SQL login and password | You | `%APPDATA%\MAC1RegressionRunner\user.json`, and the passwords encrypted in `user.secrets.json`, for your Windows user only. Another Windows user on the same PC does not see or use them |
| 3.2 | This PC: the MAC1 program file, the list of work orders the tool made | The tool, by itself | `%LOCALAPPDATA%\MAC1RegressionRunner` |
| 3.3 | Team settings: Azure DevOps plan and suites, environment, company, QA database name, QA vehicles, items, discount, start cash | The QA lead, in `app\data\team.json`, then a new zip | Shipped with the tool, read only on the page. The vehicles are shared by everyone |
| 3.4 | Application: the MAC1 process name | The tool maintainer, in `app\data\app-config.json` | Shipped with the tool |

First time:

1. Click Settings.
2. In My settings, enter your name and your branch name exactly as MAC1 shows it in its header.
3. For mode A only:
   1. Enter the SQL login and password, then click Test connection.
   2. Click List branches, copy the ID of your branch into Branch ID, then click Stores of my branch and Use these stores.
4. Click Save. The page shows for each mode whether the settings are complete.

The passwords are encrypted with Windows for your user on this PC. They are never shown, written in a run, a log or a report, and never put in the zip. A password saved by another Windows user or on another PC cannot be read: Settings says so, and you enter it again. Remove the saved password removes it.

Upgrade from version 1.1: at the first start, the settings of the old `config\settings.json` are copied to your own settings, but only if they were saved by your Windows user. The old file is not changed. Settings of another Windows user are never used.

## 4. Execution modes

You choose the mode when you start a run. Nothing is chosen for you, and the mode of a run cannot change later.

| No | Mode | What it does | Needs |
|---|---|---|---|
| 4.1 | Mode A: Execute Full Regression | All cases through MAC1, with the screen checks and the database checks. The run does not start when the QA database cannot be reached. It also checks that your store IDs belong to your branch | Your SQL login and password, network access to the QA database |
| 4.2 | Mode B: Execute Without DB Checks | All cases through MAC1 with screen checks only. The tool makes no database connection and runs no SQL query. A database validation is reported as Not Verified. No case is skipped because it had database checks | Nothing more than MAC1 |

Results in mode B:

1. A case whose screen checks all passed, with database validations Not Verified, gets **Passed on UI, DB Not Verified**. It is counted apart from Passed in every summary and report, and the QA lead decides in the release decision whether it is enough.
2. A case whose checks are all database checks gets Needs investigation, with the list of the Not Verified validations.
3. Every report shows the mode on its first page. In mode B a banner says that no database check was made, and the section Database validation coverage lists every Not Verified validation per case.

In both modes, when the branch works with a local database (Sync under System & Devices in the MAC1 menu), the tool presses Sync in MAC1 at the start and reads the result on the screen.

## 5. Run the regression

| No | Tab | What to do |
|---|---|---|
| 5.1 | Home | Enter the MAC1 build (System & Devices > About), the level and the execution mode, then Start run |
| 5.2 | 1. Prepare | Tick the preparation items. Read the known issues: a failure listed there is not a new finding |
| 5.3 | 2. Execute | Press Run automatic cases (top left) and let the tool work. Then work through the other cases from top to bottom, in business flow order: Smoke first, then Core, then Full |
| 5.4 | 3. Dashboard figures | Copy the eight Executive Summary values before the first transaction, and after each transaction you check. The change is calculated |
| 5.5 | 4. Finish and report | Choose the final decision, then Download PDF report (or HTML report) and Zip the run folder |

When the automatic run finishes, or you stop it, a window asks: Download PDF report or Not now. The PDF report holds the execution mode, the build and environment, the tester, the dates, the suggested decision, the results per level, the database validation coverage, what the automatic run did (how it ended, times, documents it created in QA, events, Sync), the failed cases with bug drafts, the cases that did not fully pass, all cases, and per case its checks, notes, screenshots and database checks. Microsoft Edge makes it in the background; Word is not needed. A copy stays in the run folder.

### Automatic cases (marked A and A?)

60 cases run by themselves: 14 Smoke, 39 Core and 7 Full. Cases marked A were tried on MAC1. Cases marked A? follow their DevOps steps but were not tried on MAC1 yet: when one of them finds a difference it reports Needs investigation (never Failed), with a screenshot of the screen, so check that case by hand.

1. Before you start: MAC1 is open and signed in to the QA company, on your branch. The tool reads the MAC1 version from About and opens the business day itself if it is not open.
2. Press Run automatic cases, or Run automatically on one case. A case that needs earlier cases of its flow runs them first.
   - The tool first checks the settings of the mode. When something is missing it lists it and does not start.
   - It asks for the MAC1 user name and password. It signs in with them whenever MAC1 shows the sign-in screen during the run: it first checks the environment shown next to the version (for example 'V (1.2.602) core (1.2.602) QA') and, when it is not the environment of the team settings, taps the version 5 times until it is; then it presses Login with username/Email, fills the user name and password and presses Log In. If the right environment cannot be set, it stops before signing in. Remember on this PC saves them encrypted for your Windows user; without it the password is used for this run only and then removed.
   - The tool looks for MAC1 on this PC, wherever it was installed, saves its place and opens it. If MAC1 is not found, a message says so and nothing runs.
   - The tool handles what MAC1 shows on its way: a closed business day is opened with the start cash of the team settings, messages are closed with a safe button (Ok, Close, Cancel, never Delete or Confirm) and written in the case comment, Share and other panels are closed, the company card is opened, and MAC1 is started again if it closes. After a case that did not pass, MAC1 is put back on the dashboard before the next case.
   - When a QA vehicle has an open work order the tool did not make, or is not found, the tool leaves it as it is and uses the second QA vehicle. The vehicles are shared, so a vehicle can be busy with another tester's work order: then the case is Blocked with the reason. Work orders this tool made on this PC are remembered: one left open by a stopped run is voided and the vehicle is used again. Work orders of other people are never touched. An occupied or missing bay is replaced by the first available bay, a missing return item by the cheapest available item.
   - It stops with a clear message only when it cannot go on by itself: settings missing for the mode, MAC1 not installed, mode A without the QA database, the sign-in screen with no MAC1 user, MAC1 shown in Arabic (switch it to English), or a PC in use for 30 minutes.
   - In mode A, MAC1 data must reach the QA database: if Sync fails, or the first new work order of the run is not in the QA database within 30 seconds, the DB checks of the rest of the run are skipped with that reason. A case whose DB checks were skipped is Needs investigation, not Passed.
   - Leaving a work order asks whether to save it. A work order an earlier automatic run left is deleted (Delete it); the work order of this run and any other work order are kept (Save as Draft).
   - Session: before the run, before each case and after every recovery, the tool reads the company and branch in the MAC1 header. When they differ from the run, the run **pauses**: the panel shows the expected and the actual company and branch and why it paused. Switch MAC1 back yourself, then press Resume: the tool checks again and goes on only when they match. It never switches the branch itself. A case that continues its flow on the work order screen is checked at the next dashboard (recorded as Not Verified until then).
   - Messages: four MAC1 messages have their own rule with one exact text and one button (the open work order box: Continue; Sync Completed: Ok; Server Error: the X; the print question: Cancel). Any other message is closed only with a safe button (Ok, Close, Cancel and the like). Buttons that change data (Delete, Confirm, Yes, Continue, Save, Pay and the like) are never pressed outside a rule or the case step that asks for them.
   - Waiting: when an expected element does not show, the tool looks once at the screen: a message in front is closed by the rules above, a loading screen is waited for (at most 90 seconds), and the wait runs once more. A message other than a success or information message closed this way means the case cannot end Passed.
   - Payments, returns, voids, Open Day and Sync are never repeated by the tool. When MAC1 gives no clear result, the tool looks on the screen whether it happened. If it cannot tell, the case ends Needs investigation with a data risk, the rest of that flow is Blocked, the work order is not paid or voided again at the end, and two data risks stop the run.
   - A recovery after a failed case has at most 3 minutes. Every analysis, decision and recovery is recorded with its confidence and a screenshot in `auto\intel.jsonl` (the screenshots in `auto\intel` are taken without bringing MAC1 to the front).
3. Better not to use the PC while the tool works. If the mouse or keyboard is used, the tool pauses and goes on by itself once the PC has been left alone for 20 seconds. Stop on the panel ends the run after the current step.
4. Each automatic case gets its result, its steps marked OK or Fail, a comment with every value checked, screenshots with a red box around the checked value, the database results (mode A) and its database validation coverage. A failed case also gets a bug draft.
5. The tool creates real documents in the QA environment: work orders, invoices (Cash, Credit Card and the new payment methods), one voided work order and returns of 25.00 items, on the QA vehicles. A work order left open by a stopped case is paid in Cash at the end of the run. Use QA only, never production.
6. If the run stopped in the middle, press Run automatically on the case where it stopped: it continues from the saved context (the work order and invoice of the run).
7. REG-APP-002 is partly automatic: the tool opens the day (or finds it open) and checks it; check the Opening Balance Summary by hand and set the result.

### Safe exploration (Explore MAC1)

Explore MAC1 (safe), on the automatic panel, lets the tool look around MAC1 by itself and report what it finds:

1. **What it touches:** it reads the screen, then uses only the actions listed in `app\data\screen-catalog.json`: the dashboard tabs, the Inventory filters, the Inventory search field (with the item number and a word read from the screen, a value that does not exist, special characters, 256 characters, Arabic text and spaces), the Sales period and list tabs, and the menu.
2. **Never touched:** it never pays, invoices, returns, refunds, voids, opens or closes the day, syncs, saves, clears, prints, shares, exports or deletes. A button of that kind is refused even if it were listed. It makes no database connection, in mode A or B.
3. **Each action:** it has a decision before (continue, wait, recover, skip or stop), a screenshot before and after, the checks of `app\data\qa-rules.json` (each rule shows its source, for example TC-POS-066), and the way back (filter All, search emptied).
4. **Findings:**
   - **Confirmed Defect:** a written requirement is clearly broken, seen twice, on a screen known for this build. It stays a bug draft.
   - **Unexpected Behavior:** a consistency the tool noticed without a written rule, or a requirement break it is not fully sure of.
   - **Potential Risk**, **Exploratory Observation**, **Not Verified** (for example a screen not known on this build).

   Known findings, such as POS-D01, and findings seen before on this PC are shown, but not reported again.
5. **All dashboard tabs together:** the five tabs (Overview, Sales, WO info, Cash, Inventory) feed each other. At the start and at the end the tool clicks each tab once, reads its figures (for example Low stock on Overview and the Low Stock card on Inventory) and compares them (rules X-INV-COUNTS, X-INV-VALUE, X-DAILY-SALES, X-REGISTER, X-WO-TOTAL in `qa-rules.json`). A difference seen in both tours on two verified tabs, against a written case, is a Confirmed Defect. When a tab is not verified on this build (on 1.2.602: Sales, because its list rows were not seen yet) the result is Not Verified. A figure that changes between the first and the last tour, while the tool did nothing, is an Exploratory Observation (someone else may have sold something).
6. **Limits:** at most 50 actions in 10 minutes. It stops when the next step is unsafe or unclear. Scenarios already explored on this build on this PC are skipped.
7. **When something goes wrong (smart recovery):** the tool reads the screen, names the cause and tries one safe way back. It closes a message only by its exact rule (or Ok on a success message), waits for loading, brings MAC1 to the front, or goes back through the dashboard tabs. Then it checks the screen and the company and branch in the header. It never answers an unknown message, never signs in and never leaves a work order or payment screen. If the way back is not safe, that screen is skipped, and the session stops unless MAC1 is proven safe on the dashboard. Every attempt is recorded with screenshots.
8. **What it learns (knowledge):** at the end of each session the tool saves what it saw in `knowledge.json` on this PC: screens, tab paths, scenarios, findings and observations, each with its source and a level (Verified on real MAC1, Verified in a simulation, Inferred from a requirement, Historical to revalidate, Unknown). It notes a finding seen in another run (duplicate), a finding not seen again, and a catalog screen that no longer matches. It never turns an observation into a rule, and it stores no typed value, figure or password. The decisions do not use it: the screen and the written rules always win.
9. **Before you start:** MAC1 must be open on the dashboard of your branch, and the PC must be free. The results show on the Finish tab, and in the HTML and PDF reports (sections Safe exploration and Quality intelligence).

### Guided cases

For every guided case on the Execute tab:

1. Follow the steps in MAC1. You can mark each step OK or Fail.
2. Choose the result: Passed, Passed on UI, DB Not Verified (mode B), Failed, Blocked, Needs investigation or Not run. Write the actual result: values seen and document numbers (WO, invoice, return). A reason is required for every result except Passed.
3. Add evidence:
   1. Capture MAC1 window: the tool brings MAC1 to the front and takes the picture.
   2. Capture screen in 3 seconds: switch to any window (Portal, printed preview) within 3 seconds.
   3. Or take a screenshot with Win+Shift+S and press Ctrl+V on the case.
   4. Highlight: draw a box around the value being checked.
   Each picture gets a caption band with the case, build, date and tester. The original picture is kept next to it.
4. Mode A: for figures and documents, run the suggested database check: enter the WO, invoice or return number and click Run check. Compare the result with the screen. Mode B runs no database check.
5. A failed case gets a bug draft (title and severity). It stays in the report; QA opens the real bug.

Your work is saved after every change. You can close the browser and continue later from Home, Runs on this PC.

## 6. Rules of the run

1. Smoke first. One failed Smoke case rejects the build: stop and report.
2. Run Core only when Smoke has passed. Continue on a Core failure and report it.
3. Use one customer and vehicle through the flows, so the dashboard figures at the end check your own transactions.
4. Use your own branch, and do not share it with another tester during a run.
5. A Pass needs evidence: a screenshot, and in mode A a database check for figures.
6. On a failure, repeat once and confirm the build before you record it.

## 7. Results

Every run has its own folder in `runs`:

| File | Content |
|---|---|
| `MAC1_Regression_Report_<build>_<level>_Mode<A or B>_<time>.pdf` | The PDF report (see 5.5) |
| `report.html` | The HTML report: execution mode, decision, results per level and flow, failed cases, bug drafts, figures, database validation coverage, all cases, evidence |
| `results.tsv` | One line per case (case, DevOps ID, outcome, comment), for QA to load into Azure DevOps if wanted. Passed on UI, DB Not Verified is exported as Inconclusive with the label at the start of the comment |
| `evidence` | Screenshots: `TC-xxx_ui_n.png` with the caption band and highlights, `TC-xxx_ui_n_raw.png` the original |
| `db` | Mode A: each database check, the exact SQL that ran (`.sql`, can be opened and run in SSMS) and the full result (`.csv`) |
| `run.json` | The saved state of the run, with its execution mode |
| `auto\run.log` | The whole log of the automatic run, every step (the page shows the last 300 lines) |
| `auto\explore.json` | The safe exploration: scenarios, decisions, checks, findings, tours, recoveries, isolated screens and the knowledge summary |
| Quality intelligence (Finish tab, HTML 8d, PDF 4d) | Test case results and exploration findings apart with their basis (real MAC1 or simulation), coverage as "n of m catalog scenarios", recovery "n of m recovered", missing evidence, decision log, knowledge, health and recommendations. Built from the run files; the same figures in HTML and PDF |
| `%LOCALAPPDATA%\MAC1RegressionRunner\knowledge.json` | What the explorations on this PC learned (see Safe exploration item 8) |
| `auto\intel.jsonl`, `auto\intel` | The Execution intelligence log: each event with the screen seen, the analysis, the decision, the action, the result, the confidence, the class (Verified, Exploratory Observation, Unexpected Behavior, Potential Risk, Not Verified) and its screenshots. It is shown on each case, on the Finish tab, and in the HTML and PDF reports. Only the safe exploration can record a Confirmed Defect, and only for a written requirement; it stays a bug draft |

To send the run to QA: Finish and report, Zip the run folder. The zip is created next to the folder and shown in Explorer.

## 8. Update the test cases

The tool ships with a copy of the cases. Before a release, click Update cases from DevOps on Home. It needs access to Azure DevOps with your Windows account. If it fails, the saved copy is kept. Runs already started keep their own copy of the cases.

## 9. For the QA lead: a new zip

1. Change the team settings in `app\data\team.json` (never put a branch, a store, a login or a password there).
2. Run `build\Package.ps1`. It builds `dist\MAC1-Regression-Runner_<date>.zip` with `Start-Regression.bat`, this README and `app`. It stops when the shipped files hold a login, a password, a branch or store ID, or any personal settings file.

## 10. Problems

| Problem | What to do |
|---|---|
| The black window closes at once | Open the tool folder, type `powershell` in the Explorer address bar and press Enter, then run `powershell -ExecutionPolicy Bypass -File app\server.ps1` to see the message. If PowerShell scripts are blocked on your PC, ask IT |
| The page says to open the link from the window | Use the link shown in the black window, or start the tool again |
| Start run says settings are missing | Open Settings: the list shows what each mode still needs |
| Mode A does not start: the database cannot be reached | Settings, Test connection. Check the password, the network and VPN. Or start a new run in mode B |
| Settings says the password was saved by another Windows user | Enter the password again: it is saved for your Windows user |
| A store is not linked to your branch | Settings, Stores of my branch, Use these stores, Save |
| Capture MAC1 says MAC1 is not running | Open MAC1 and sign in, or use Capture screen |
| Capture MAC1 says MAC1 could not be brought to the front | Click on MAC1 once, come back to the browser and try again |
| MAC1 is not installed on this PC | Install MAC1, or enter its program file (Minerets.Shop.MacOne.exe) in Settings |
| The run stopped: MAC1 shows the sign-in screen | Enter the MAC1 user and password when the run starts, run again |
| The run stopped: MAC1 is shown in Arabic | Switch MAC1 to English in App Setting, run again |
| The PDF report fails | Microsoft Edge must be installed. The HTML report and the run folder are still there |
| Update cases from DevOps fails | No access to DevOps from this PC or account. The saved copy of the cases is still used |
| The automatic run paused | The mouse or keyboard was used: leave the PC alone for 20 seconds and it goes on by itself |
| The automatic run paused: wrong company or branch | MAC1 shows another company or branch than the run. Switch MAC1 back, then press Resume. Stop ends the run |
| A case says Data risk | The tool could not tell whether a payment, return or void happened. Check that work order or invoice in MAC1 before running the flow again |
| An automatic case is Blocked: the vehicle already has an open work order | The vehicle is busy with another work order. Wait until it is closed, then run the case again |
| An automatic case says Needs investigation | The tool could not finish the steps (a screen it did not expect). Read the comment and the last screenshot, then run the case by hand |
