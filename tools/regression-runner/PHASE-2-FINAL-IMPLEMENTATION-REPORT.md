# MAC1 Regression Runner: Phase 2 Final Implementation Report

| Item | Value |
|---|---|
| Phase | 2, Smart Execution and Recovery |
| Date | 2026-12-19 |
| Design | `PHASE-2-SMART-EXECUTION-DESIGN.md` (approved 2026-12-19 with the decisions of its section 12) |
| MAC1 build seen | 1.2.602, QA environment, QA - Company, branch Alshellah |
| Status | **Implemented, with Pending Verification items on live MAC1.** Waiting for review. Phase 3 not started. No team ZIP built after Phase 1 (the existing ZIPs are unchanged) |

Test kinds used in this report:
- **Automated:** the code is checked directly (parse, code search, configuration, wrappers on the real functions).
- **Simulated:** real MAC1 screens saved as UI dumps, with stand-in functions for clicks and business helpers. Nothing touches MAC1.
- **Live MAC1:** done on the running MAC1. Read only, except where stated.
- **Pending Verification:** not tested yet, with the reason.

---

## 1. Executive summary

1. **All steps are implemented.** Every step of the approved design after step 2.2 is implemented: 2.3 Session Manager, 2.4 Wait and Verify, 2.5 Business Action Guard, 2.6 Recovery Engine and 2.7 Reporting. Steps 2.1 and 2.2 were done and approved earlier.
2. **Rules decide, no AI model.** The deterministic rules engine is the only decision authority. A pluggable advisor hook (`Register-RRAdvisor`) is ready for a future AI model. No model is registered, and its output can only be recorded as advisory.
3. **Test cases and flows are untouched.** No test case definition, automation flow, SQL query or business rule changed. `Cases.ps1`, `Cases2.ps1`, `Mac1Flows.ps1`, `cases.json` and `checks.json` are unchanged since 2026-12-18. The business helpers are protected by wrappers with the same names and parameters, and the original functions are kept unchanged.
4. **All automated and simulated tests pass:**

   | Suite | Result |
   |---|---|
   | Step 2.1 | 16 of 16 |
   | Step 2.2 | 20 of 20 |
   | Steps 2.3 to 2.6 | 37 of 37 |
   | Guards on the real functions | 9 of 9 |
   | Phase 1 configuration | 36 of 36 |
   | Phase 1 page regression | 18 of 18 |
   | Phase 2 page and report | 7 of 7 |
   | Quiet screenshot on live MAC1 | 4 of 4 |

   During the work, four first-run failures were found and fixed. One was a real finding: the Discounts panel is 13 px wider than its title. Three were test-script errors. Section 5.3 lists them.
5. **Not yet tested on live MAC1.** Most new behaviour has not been exercised inside a live MAC1 run: the pause on a real branch switch, the business guards on real payments, and the second chance on real dialogs. The full mode A and mode B runs stay deferred, as you decided. Section 9 lists these items.
6. **Readiness.** Phase 2 is ready for review. It is **not** ready for release to the team until the Pending Verification items of section 9.1 pass on MAC1.

---

## 2. Phase 2 steps and their status

| Step | Name | Status | Verified by |
|---|---|---|---|
| 2.0 | Close Phase 1 verification (full runs A and B) | **Pending Verification** (deferred by the user, does not block) | |
| 2.1 | Situation analyser and Execution Intelligence Log | Done (approved) | Simulated 16/16; live read only |
| 2.2 | Message-specific dialog actions, panel bounds, screenshot without focus | Done (approved) | Simulated 20/20; live screenshot 4/4; live Sync Completed closed by the handler |
| 2.3 | Session Manager (verify before the run, before each case, after recovery; pause on a wrong company or branch) | Done | Simulated 12 tests; page test of the pause panel and Resume |
| 2.4 | Wait and Verify (busy detection, one analysed second chance) | Done | Simulated 7 tests |
| 2.5 | Business Action Guard (no repeat, probe, data risk, chain block, end-of-run skip) | Done | Simulated 14 tests; 9 guards on the real functions |
| 2.6 | Recovery Engine (budget 3 min, restart and data-risk stop rules, revalidation after recovery) | Done | Simulated 2 tests and the runner rules; runner load in A and B |
| 2.7 | Reporting (case view, Finish tab, HTML report, PDF report; classes) | Done | Page test 7/7; PDF checked visually |

---

## 3. Implementation details

### 3.1 Step 2.3: Session Manager (`app/auto/smart/Session.ps1`)

1. **States:**

   | State | Proof |
   |---|---|
   | `Authenticated` | The dashboard header shows the run's company and branch. With `-Full`, the menu also shows Log out |
   | `WrongContext` | The dashboard header shows another company or branch |
   | `SignIn` | The sign-in screen is shown |
   | `CompanyChoice` | The company cards are shown |
   | `NotOnDashboard` | A case is continuing its flow on another screen |
   | `Mac1Closed` | MAC1 is not running |
   | `Unknown` | None of the above could be proven |

   A session is never assumed from the window alone.
2. **Where the check runs:**

   | When | Check |
   |---|---|
   | Before the run | Full |
   | Before each case | Header only |
   | After each recovery | Full |

   Sign-in and the company cards are answered by the existing start-screen handling. The expected company and branch come from `run.json` (the run's labels), or from the settings when the run has none.
3. **Wrong company or branch:**
   1. The run pauses. `status.json` gets `paused`, with the expected and the actual company and branch, the reason and an explanation.
   2. The page shows them, with Resume and Stop.
   3. Resume writes `resume.flag`. The runner checks the session again, and resumes only when the header matches. Otherwise it stays paused with the new actual values.
   4. Stop ends the run.

   The tool never switches the branch or the company.
4. **Header unreadable:** an `Unknown` state on the dashboard also pauses the run, so no case runs on an unverified branch.
5. **A case continuing its flow:** a case that continues its flow on the work order screen is not checked at that point. Moving away would break the flow. It is recorded as **Not Verified**, with the age of the last verification, and checked again at the next dashboard.

### 3.2 Step 2.4: Wait and Verify (`Recovery.ps1`, hook in `Wait-RRUi`)

1. **When it applies:** only when a non-optional wait did not find its element. It then gets one analysed second chance:

   | What is in front | Action |
   |---|---|
   | A dialog | Closed by the message rules, or by the safe generic handler. Business buttons are never pressed |
   | A busy screen | Waited for, at most 90 s |
   | Another window | MAC1 is brought back |

   After that, the same wait runs once more. Optional waits get no second chance, so a message that the flow wants to read is never touched.
2. **Effect on the result:** when the dialog closed this way is not of class success or info, the case is marked **Unexpected Behavior**. It cannot end Passed: Complete-RRCase lowers it to Needs investigation, with the message in the reason.
3. **Limit:** at most 6 second chances per case.
4. **Mouse clicks:** the UI Automation Invoke pattern is not used. According to the memory note of 12/11, MAUI buttons ignore it, so clicks stay real mouse clicks.

### 3.3 Step 2.5: Business Action Guard (`Recovery.ps1`)

1. **What is wrapped:** nine helpers, with the same name and the same parameters. The originals are kept, unchanged, in `$script:RROrig`.

   | Helper | What it does |
   |---|---|
   | `Confirm-RRPayment` | Payment |
   | `Confirm-RRPartPayment` | Part payment |
   | `Invoke-RRFullReturn` | Return |
   | `Invoke-RRVoidWo` | Void |
   | `Open-RRDay` | Open Day |
   | `Invoke-RRMac1Sync` | Sync |
   | `Clear-RRCart` | Clear the cart |
   | `Remove-RRCartLine` | Remove a cart line |
   | `Complete-RRAutoRun` | End-of-run payment or void |

   The callers were analysed before the change: 12 call sites for payment, 6 for part payment, 2 for return, 2 for void, 3 for Open Day, 1 for Sync, 3 for clear cart, 1 for remove line, and 1 for the end of the run. The callers are unchanged.
2. **Each action:**
   1. Before: a screenshot and a record.
   2. The original runs **once**. The guard never repeats it.
   3. After: a screenshot and a record.
3. **When the original gives no clear result,** the guard looks on the screen whether the action happened:

   | Outcome | When | What the tool does |
   |---|---|---|
   | Done | A late Share Options, "The invoice was saved", a new payment line, a late Return Completed, or the dashboard after a void | Takes the result. A late payment or Return Completed now counts as success, with the RTN number, where before the step failed |
   | Not done | The same payment screen with the same Remaining | Keeps the failure. Not a data risk |
   | Unknown | None of the above | Records a **data risk** (Potential Risk) |

   A data risk has four effects:
   - The case ends Needs investigation with "Data risk: ...". It cannot end Passed or Failed.
   - The rest of the same flow is Blocked, with the reason.
   - The end-of-run payment or void of that work order is skipped.
   - Two data risks stop the run.
4. **Open Day failure:** the error is kept, and the dashboard day state is recorded. The day is never opened twice.
5. **Sync:** never repeated. A missing result is recorded as Not Verified.
6. **Probes on the screen only:** the probes look at the MAC1 screen in both modes, with no new database query. Mode A database behaviour is unchanged, and mode B stays at zero SQL.

### 3.4 Step 2.6: Recovery Engine (`Run-Auto.ps1`, `Recovery.ps1`)

1. **Recovery budget:** the recovery after a case that did not pass has 3 minutes. `Assert-RRNotStopped`, which every wait calls, throws `RR-BUDGET` when the budget is used. The recovery is then given up and counted in the existing "3 cases in a row" stop rule.
2. **After a recovery:** the session is proven again with the full check. A wrong company or branch pauses the run.
3. **Stop rules:**

   | Rule | Source |
   |---|---|
   | MAC1 closed 3 times in a run | New |
   | 2 data risks | New |
   | 3 unrecoverable cases in a row | Existing |
4. **Limits:** the limits are settings of the Application layer (`app-config.json`), not values in the code.

   | Setting | Value |
   |---|---|
   | `busyCapSec` | 90 |
   | `recoveryBudgetSec` | 180 |
   | `dataRiskStop` | 2 |
   | `mac1RestartPerRun` | 3 |
   | `secondChancePerCase` | 6 |
   | `retryRead` | 3 |
   | `retryNavigation` | 3 |
   | `retryTyping` | 1 |

   The navigation limit was applied to `Open-RRMenu`: 4 attempts became 3. Typing retries stay as before, all of them tied to a value check that proves the input was not applied: `Set-RRFields` retypes once, and `Set-RRItemSearch` checks the field value each time.

### 3.5 Step 2.7: Reporting

1. **Records:** every record carries a class, given by the rules:

   | Class | Examples |
   |---|---|
   | Verified | Session checks that passed, verified message rules, probes that proved the result |
   | Exploratory Observation | Handled messages, benign second chances (busy, focus) |
   | Unexpected Behavior | Elements not found, stopped cases, non-benign dialogs, a recovery budget overrun |
   | Potential Risk | Data risks, pauses, blocked cases, end-of-run skips |
   | Not Verified | Deferred session checks, rules not applied |

   The tool never produces **Confirmed Defect**, because that needs a known requirement and a human decision.
2. **Page:**

   | Where | What |
   |---|---|
   | Each case | An "Execution intelligence" section with its records |
   | Finish tab | The counts per class, and the risks, unexpected and not verified records |
   | Automatic run panel | The pause, with Resume |
3. **Reports and server:**

   | Place | What was added |
   |---|---|
   | HTML report | Section 8b |
   | PDF report | Section 4b |
   | Server | `GET /api/auto/intel` and `POST /api/auto/resume` |

---

## 4. Files changed in Phase 2

| File | Step | Change |
|---|---|---|
| `app/auto/smart/Intel.ps1` (new) | 2.1, 2.2, 2.7 | Analyser, dialog structure, classes, panel bounds, quiet screenshots, the log, record classes |
| `app/auto/smart/Dialogs.ps1` (new) | 2.2 | Message rules engine |
| `app/auto/smart/Session.ps1` (new) | 2.3 | Session Manager and pause |
| `app/auto/smart/Recovery.ps1` (new) | 2.4 to 2.6 | Second chance, guards, data risk, budget, limits |
| `app/data/dialog-rules.json` (new) | 2.1, 2.2 | Classes, panels, button groups, busy names, message rules |
| `app/data/app-config.json`, `app/data/config-schema.json` | 2.6 | The limits (Application layer) |
| `app/auto/Run-Auto.ps1` | all | Loads the engines; guards; session checks; chain block; outcome rules; recovery budget; stop rules; log summary |
| `app/auto/Mac1Screens.ps1` | 2.1, 2.2, 2.6 | `Close-RRMessage` (rules first, business-button policy, no X on the open work order box), `Clear-RROverlays` record, `Invoke-RRMac1Sync` record, `Open-RRMenu` 3 attempts |
| `app/lib/Mac1.ps1` | 2.1, 2.2, 2.4, 2.6 | `Wait-RRUi` second chance and record, `Assert-RRNotStopped` budget, `Get-RRMac1ImageQuiet` |
| `app/server.ps1` | 2.3, 2.7 | `/api/auto/intel`, `/api/auto/resume` |
| `app/web/app.js` | 2.3, 2.7 | Pause panel and Resume; intelligence on cases, Finish and HTML report |
| `app/lib/WordReport.ps1` | 2.7 | Section 4b of the PDF report |
| `README.md` | all | What the tool does by itself; new problems; the intel files |

Not changed: `app/auto/Cases.ps1`, `app/auto/Cases2.ps1`, `app/auto/Mac1Flows.ps1`, `app/data/cases.json`, `app/data/checks.json`, `app/data/flow.json`, `app/lib/Db.ps1` in Phase 2 (its mode B switch is from Phase 1), the SQL settings and the team ZIP. `app/auto/Mac1Flows2.ps1` holds only the Phase 1 path change of the work order list.

---

## 5. Test coverage and actual results

### 5.1 Results

Evidence is in `test-evidence/phase2/`. The final run of every suite is in the `FINAL_*.txt` files.

| Suite | Kind | Result | File |
|---|---|---|---|
| Step 2.1 analyser (10 real screens, 2 synthetic, classes, groups, time, no click) | Simulated and automated | Passed 16 of 16 | `FINAL_F-2.1.txt` |
| Step 2.2 rules, policy, panel bounds | Simulated | Passed 20 of 20 | `FINAL_F-2.2.txt` |
| Step 2.2 screenshot without focus | **Live MAC1** (read only) | Passed 4 of 4: VS Code stayed in front, the MAC1 window did not move, the picture is 1920 x 1020 in 167 ms, no handle gives no picture | `FINAL_F-2.2-focus.txt` |
| Steps 2.3 to 2.6 | Simulated and automated | Passed 37 of 37 | `FINAL_F-2.3-2.6.txt` |
| Guards on the real helper functions | Automated | 9 of 9 installed; originals unchanged; `Invoke-RRFullReturn` keeps `InvoiceNo`, `Reason`, `ListMethods` | `FINAL_F-guards-real.txt` |
| Phase 1 configuration regression | Automated | Passed 36 of 36 | `FINAL_F-phase1-config.txt` |
| Phase 1 page regression (modes, settings, reports, an old run) | Automated (browser) | Passed 18 of 18 | `p1ui/T-ui-tests_2026-12-19.json` |
| Phase 2 page and reports (pause panel, Resume, case section, Finish card, HTML 8b, PDF 4b) | Simulated (status and records prepared; browser real) | Passed 7 of 7 | `T-2.7_ui-tests.json`, `T-2.7_ui_*.png`, `T-2.7_pdf_with_intel.pdf` |
| The runner loads with all engines, mode A and mode B | Automated | Passed (stops at "None of the chosen cases", as expected) | |
| Test case definitions and flows unchanged | Automated (git) | Passed (no diff since 2026-12-18) | |

### 5.2 Main simulated scenarios covered

1. **Session:**
   - The right session, another branch, another company.
   - The sign-in screen, a case on the work order screen, an unreadable header.
   - The full check with and without Log out.
   - A pause with a Resume while MAC1 still shows the wrong branch, then a Resume after the fix.
   - Stop while paused.
   - No click in the Session Manager.
2. **Wait:**
   - A benign dialog in front, an error dialog in front (the case is lowered to Needs investigation), a busy screen.
   - An element really missing, which fails as before.
   - An optional wait, which is untouched.
   - The second-chance limit.
3. **Guards:**
   - Payment: late success, not done, unknown (with the data risk and the case outcome), and an immediate answer with no extra wait.
   - Before and after evidence.
   - Part payment unknown.
   - Return: the parameters pass through, and a late Return Completed is taken with its RTN.
   - Void unknown.
   - Open Day error kept.
   - End-of-run skip.
   - The chain block and the stop rule.
4. **Budget:** an overrun gives `RR-BUDGET`, and there is no budget check outside a recovery.
5. **Classes:** the record classes, no Confirmed Defect, and no database call in the engine files.

### 5.3 Failures during the work

All were fixed and retested.

| Test | First result | Cause | Fix |
|---|---|---|---|
| P22-02 (step 2.2) | Failed: Apply not in the Discounts panel | Real finding: the Apply box ends 13 px right of the panel title | Panel bounds = title + 24 px |
| T24-05 | Failed | The test expected the counter key to be absent; the tool sets it to 0 | Test assertion corrected (0 second chances used) |
| U27-04 | Failed | The test searched "Confirmed Defect:" in the whole card, which also matched the explanation text | Test now checks the class chips |
| Several first runs | Script errors | PowerShell variable names are case-insensitive (`$S` and `$s`, `$results` and `$script:Results`) | Test variables renamed |
| Record class of a busy wait | Unexpected Behavior | Wrong rule: waiting for loading is not unexpected | Fixed to Exploratory Observation |

---

## 6. Safety verification

| No | Rule | How it is enforced | Evidence |
|---|---|---|---|
| 6.1 | No financial, destructive or irreversible action unless the current step asks for it | The engines press only safe buttons and the exact buttons of the four message rules. The business-button group is refused by the generic handler. The guards never call a helper a second time | T22-04 to T22-12; T25-01 to T25-10 (`calls 1` each) |
| 6.2 | No global whitelist of Continue, Yes, Confirm, Save, Delete, Pay, Cancel | Continue only in rule `open-wo-info` (exact text). Cancel is neutral, pressed only as before by the safe generic handler and by the print rule | S22-01, T22-04 to T22-06 |
| 6.3 | No repeat of a transaction with an unclear outcome | Probe first; unknown becomes a data risk; the flow is blocked; the end-of-run payment or void is skipped | T25-03, T25-07, T25-09, T25-11, T25-12 |
| 6.4 | No invented results or rules; no Confirmed Defect | The rules come from verified screens (sources in `dialog-rules.json`); the one rule from older knowledge is marked unverified. The class function never returns Confirmed Defect | T27-01 |
| 6.5 | Evidence before and after important actions | Business actions and message rules have both screenshots | T22-02, T25-06 |
| 6.6 | Unsafe or uncertain means pause or isolate, with the reason | Pause on a wrong or unreadable context; data risk isolates the case | T23-09, T23-06, T25-04 |
| 6.7 | Never switch branch or company | No click in `Session.ps1`; the pause waits for the user | T23-11, T23-12 |
| 6.8 | Recovery never makes a case Passed | Complete-RRCase lowers Passed to Needs investigation on Unexpected Behavior and data risks | T24-03, T25-04 |
| 6.9 | An AI model never decides | No model; the advisor output is recorded as `advisory` only | Code (`Write-RRIntel`) |

---

## 7. Mode A and mode B verification

| No | Check | Result | Kind |
|---|---|---|---|
| 7.1 | The Phase 2 engine files make no database call | Passed (code search for every SQL entry point) | Automated |
| 7.2 | Mode B switch still refuses every database entry point (Phase 1 T-08a) | Passed (in the 36 of 36) | Automated |
| 7.3 | Mode A database behaviour unchanged: no new query, the probes use the screen | Passed (code review; `checks.json` and `Db.ps1` unchanged in Phase 2) | Automated |
| 7.4 | The runner loads in mode A and in mode B with all engines | Passed | Automated |
| 7.5 | "Passed on UI, DB Not Verified" still produced and reported apart | Passed (Phase 1 page regression 18 of 18; Phase 2 never turns any outcome into it) | Automated |
| 7.6 | Mode B zero SQL inside a real run with the Phase 2 engines | **Pending Verification** (the Phase 1 port watch of 19/12 showed 0 connections, but before Phase 2) | |
| 7.7 | Sync in mode B through the MAC1 menu with the result read by the rules | **Pending Verification** in a run; the handler recognised and closed "Sync Completed" live on 19/12 18:33 | Live (partial) |

---

## 8. Live MAC1 verification against simulated verification

| No | Behaviour | Live MAC1 | Simulated |
|---|---|---|---|
| 8.1 | Situation analysis of the real screen, header company and branch | Passed (read only, 19/12 18:32) | Passed |
| 8.2 | Screenshot without focus | Passed (read only, twice) | |
| 8.3 | "Sync Completed" closed by the handler | Passed (one Ok click on a message left by my own test run) | Passed |
| 8.4 | Message rules inside a run (open work order Continue, Server Error X) | Pending Verification | Passed |
| 8.5 | Pause on a real branch switch and Resume | Pending Verification | Passed |
| 8.6 | Second chance on a real dialog during a case | Pending Verification | Passed |
| 8.7 | Guards on real payments, returns, voids (late result, unknown result) | Pending Verification | Passed |
| 8.8 | Recovery budget and stop rules in a real run | Pending Verification | Passed |
| 8.9 | Intelligence records produced by a real run, in the PDF | Pending Verification | Passed (records from the simulated tests, real PDF build) |

These items were not run live for three reasons:
- You decided not to make the full runs now.
- The PC was in use; VS Code was in front.
- The screen was at 125 percent over Remote Desktop, which is out of this release.

Several items, such as a real branch switch or a payment with no answer, also cannot be caused safely on purpose without creating or changing QA documents.

---

## 9. Pending Verification items

### 9.1 Needed before a team release

| No | Item | How to verify |
|---|---|---|
| 9.1.1 | Phase 1 full run mode A and full run mode B (step 2.0) | Free PC at 1920 x 1080, 100 percent |
| 9.1.2 | Mode B zero SQL with the Phase 2 engines in a run | Port watch during the mode B full run (same method as Phase 1) |
| 9.1.3 | Message rules and the second chance inside a run | The same full runs; read the Execution intelligence section |
| 9.1.4 | Session pause on a real branch switch | Start a short run, switch the MAC1 branch, press Resume after switching back |
| 9.1.5 | Guards and the end-of-run rule on real business actions | The full runs show the before and after records; an uncertain result cannot be caused on purpose safely |
| 9.1.6 | Sync result read by the rules in a run (Phase 1 19.4.6) | The mode B full run on the local database branch |

### 9.2 Can stay pending

| No | Item | Reason |
|---|---|---|
| 9.2.1 | Screenshot of a minimised MAC1 returns nothing | Your MAC1 window was not minimised on purpose; the code path is `IsIconic` |
| 9.2.2 | MAC1 busy indicators | No MAC1 loading indicator is known yet; the names in `dialog-rules.json` (`ProgressBar`, "Loading", "Please wait") are assumptions until seen |
| 9.2.3 | The print question rule | Not seen on 1.2.602 |
| 9.2.4 | Session expiry messages | No real text known; the class pattern is an assumption; expiry through the sign-in screen is handled |

---

## 10. Known limitations

1. **Session check during a flow:** a case that continues its flow on another screen gets its session check at the next dashboard, and is recorded as Not Verified until then.
2. **Probes on the screen only:** they cannot prove every outcome. In particular, the Sales tab reader is Phase 3. So more results can be "unknown", which is the safe side.
3. **Recovery budget:** the budget is checked at every wait and stop check, so a single long sleep inside a helper can run a few seconds over before it is caught.
4. **`Confirm-RRDialog` defaults:** its default button list (Yes, Confirm, Ok, Delete, Continue) was **not** changed. That was design 8.2.5. One flow, `Remove-RRCartLine`, relies on the default, and the delete-line dialog was not seen on MAC1. All three callers are explicit flow steps that ask for the confirmation, which the safety rule allows. It is recorded as an open item, not done.
5. **Time cost:** every `Close-RRMessage` adds about 0.2 s. A light session check before each case adds about 0.7 s. A full check, at the start and after each recovery, opens and closes the menu: a few seconds.
6. **Dialog detection:** it relies on MAC1 drawing popups last in the UI Automation list. This was verified on 1.2.602 screens only.
7. **Panel bounds:** they are verified for Discounts only.
8. **125 percent:** sizes other than 1920 x 1080 at 100 percent are out of this release. The dashboard tab issue at 125 percent from Phase 1 remains.
9. **Advisor hook:** `Register-RRAdvisor` exists, but no AI component is implemented.

---

## 11. Remaining risks

| No | Risk | Level | Control |
|---|---|---|---|
| 11.1 | New behaviour not exercised in a live run (section 9.1) | High until 9.1 passes | Full runs before any team release |
| 11.2 | A late success, which now turns a failed payment or return into success, misreads an unrelated screen | Medium | It needs the exact Share Options, "The invoice was saved" or Return Completed texts; it is recorded with screenshots |
| 11.3 | The second chance closes a message a flow expected to read | Low | Only non-optional waits that already failed get it; non-benign messages mark the case |
| 11.4 | More Needs investigation results (data risks, Unexpected Behavior) | Medium, intended | Every one has its reason and record |
| 11.5 | Pause leaves MAC1 waiting a long time | Low | Stop ends it; the panel explains it |

---

## 12. Final readiness assessment

| Item | Assessment |
|---|---|
| Approved Phase 2 requirements implemented | Yes, all steps 2.1 to 2.7. One design item is not done: 8.2.5, `Confirm-RRDialog` defaults (section 10.4) |
| Components work together | Yes in the simulated integration (session, rules, second chance, guards, outcome rules, records, reports) and in the runner load. Not yet proven in a live run |
| Safety rules consistently enforced | Yes in all automated and simulated tests (section 6) |
| Mode B zero SQL | Yes by code and by the switch; not yet re-measured in a live run with Phase 2 |
| Existing test cases and flows unchanged | Yes (git) |
| Regressions found | None in the automated and simulated suites |
| **Ready for review** | **Yes** |
| **Ready for team release** | **No**, until section 9.1 passes on MAC1 |

Phase 3 has not started. No team ZIP was built after Phase 1.
