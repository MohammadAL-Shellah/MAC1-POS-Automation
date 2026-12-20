# MAC1 Regression Runner: Phase 2 Smart Execution and Recovery, Design

| Item | Value |
|---|---|
| Status | **Approved 2026-12-19 with the decisions of section 12.** Implemented step by step; each step waits for approval. Done: steps 2.1 to 2.7 (section 13). Final report: `PHASE-2-FINAL-IMPLEMENTATION-REPORT.md`. Live MAC1 items are Pending Verification. Step 2.0 is Pending Verification and does not block Phase 2 |
| Date | 2026-12-19 |
| Base | Phase 1 as built on 2026-12-19 (`TEAM-READINESS-CONFIG-AUDIT.md`, section 19). Phase 1 is **not fully verified** on MAC1 (section 10) |
| Method | Reading of the current code (`app/lib/Mac1.ps1`, `app/auto/*.ps1`, `app/server.ps1`) and of the runs of 2026-12-17 to 2026-12-19. No file of the tool was changed |
| Evidence level | Verified (seen in the code or a real run), Assumed, Unknown |

---

## 1. Summary

1. The tool already has many recovery pieces, but they are spread over the helpers and are driven by word lists. A message whose text holds none of the words is invisible to the tool. This happened on 2026-12-19: "Sync Completed" was not seen, stayed open, and blocked three cases.
2. Phase 2 adds five small engines around the existing flows, without rewriting them:
   1. **Session Manager:** proves the session before the run, before each case and after every recovery.
   2. **Dialog Engine:** finds dialogs by their shape, not only by their words, then classifies them and applies a written policy.
   3. **Wait and Verify:** waits for loading to finish, and gives a failed find one analysed second chance.
   4. **Recovery Engine:** follows a decision table with fixed retry limits and an "already done?" probe before any business retry.
   5. **Execution Intelligence Log:** one structured record per event, shown in the report.
3. "AI analysis" in this design is a **deterministic rule engine with a confidence level**. It is not a language model. The reason is in section 5.1: offline, repeatable, testable, and no screen data leaves the PC. A language model can be added later only as an optional adviser that never decides, with its own approval.
4. The hard rule of the design: a business action (payment, invoice save, return, void, Open Day, Close Day, Sync) is never retried blindly. When its result is uncertain, the engine first looks whether it already happened. If it cannot prove that it did not happen, it stops that flow, and does not risk a duplicate.
5. Some integration points change shared helpers that the flows call. They are listed apart in section 8.2, because they need the separate approval that the standing rules ask for.

---

## 2. Current architecture (inspected)

### 2.1 How the tool drives MAC1

| No | Item | Fact | Status |
|---|---|---|---|
| 2.1.1 | MAC1 technology | Native .NET MAUI and WinUI 3 desktop app (process `Minerets.Shop.MacOne`). No browser, no DOM | Verified |
| 2.1.2 | Playwright | **Not used to drive MAC1** and not shipped in the ZIP. Playwright is used only by the maintainer's own test scripts, to test the tool's web page (`p1_ui_test.js`, `p1_start.js` in the scratchpad) | Verified |
| 2.1.3 | UI reading | Windows UI Automation: `Get-RRUi` (`lib/Mac1.ps1` line 361) lists every element with its name, type, Automation Id, value and box, mapped to the reference layout of 1920 x 1032 | Verified |
| 2.1.4 | Acting | `Invoke-RRClickAt` and `Invoke-RRClick` (mouse at the element centre), `Send-RRText` and `Send-RRKeys` (SendKeys; Ctrl combinations through `keybd_event`), `Invoke-RRWheel`, `Clear-RREdit` | Verified |
| 2.1.5 | Fallback reading | Windows OCR (`Read-RROcr`, en-US) for texts that UI Automation does not expose (floating labels, amounts) | Verified |
| 2.1.6 | Waiting | `Wait-RRUi` and `Wait-RRUiGone`: poll every 500 ms up to a timeout, then throw "Not found on the MAC1 screen" | Verified |
| 2.1.7 | Runner | `auto/Run-Auto.ps1`: one PowerShell process per automatic run. It runs the cases in plan order, writes `status.json`, `results.json`, `context.json` and `run.log`, and stops on `stop.flag` | Verified |
| 2.1.8 | Call volume | 93 clicks and 35 waits in the flow and case files: a central hook reaches all of them without editing each one | Verified |

### 2.2 Existing capabilities against the Phase 2 requirements

| No | Requirement | What exists | Gap | Status |
|---|---|---|---|---|
| 2.2.1 | Detect MAC1 running | `Find-RRMac1Exe`, `Connect-RRMac1` (start or attach), `Resolve-RRScreen` restarts MAC1 when it closed | None for detection | Exists |
| 2.2.2 | Detect authenticated session | Only by seeing the sign-in screen (`Resolve-RRStartScreens`) | No positive proof. A window, or even the dashboard, is taken as a valid session | Partial |
| 2.2.3 | Reuse the session, log in only when needed | `Invoke-RRMac1Login` runs only when the sign-in screen shows; at most 2 tries (`RRLoginTried`); the environment is checked first (`Set-RRLoginEnv`) | Fine as it is; needs the proof from 2.2.2 | Exists |
| 2.2.4 | Expired or invalid session | Only when MAC1 returns to the sign-in screen | No reading of "session expired" or unauthorised messages; no check after recovery | Partial |
| 2.2.5 | Verify company and branch | Company card click by name; the header is checked only inside case TC-PM-011 | Not checked before the run, between cases or after recovery | Missing |
| 2.2.6 | Detect dialogs | `Close-RRMessage` looks for a text in the centre band that matches `RRMessagePattern` (about 30 words) or `RRDayPattern` | A message without a listed word is not seen ("Sync Completed", 2026-12-19). No structural detection | Partial |
| 2.2.7 | Classify messages | Two classes only: "day must be opened" and "Continue box"; everything else is "a message" | No success, info, warning, validation, error, confirmation or session classes | Missing |
| 2.2.8 | Dismiss only safe messages | `RRSafeButtons` (Ok, Close, Cancel, No, Later, Not now, Skip, Dismiss, Back), else the unnamed X | `Confirm-RRDialog` accepts `Delete`, `Confirm` and `Yes` by default. It is called only by flows on purpose, but nothing guards it | Partial |
| 2.2.9 | Record unexpected messages | The text goes to the log and `RRLastMessage` into the case notes | No screenshot of the message, no time-stamped record, no class | Partial |
| 2.2.10 | Use semantics before coordinates | Elements are found by name, type, Automation Id and region; clicks go to the element centre | Coordinates are the only way to act (UI Automation patterns such as Invoke are not used) | Mostly exists |
| 2.2.11 | Loading states | Fixed sleeps and polling | No detection of busy indicators; a slow screen ends in "Not found" | Missing |
| 2.2.12 | Verify state transitions | Some helpers check their result: cart quantity rose (`Add-RRItem`), the field value after typing (`Set-RRFields`), the dialog closed (`Clear-RRCart`) | Not general | Partial |
| 2.2.13 | Analyse a failure and recover | After a case that did not pass: `Resolve-RRScreen` (MAC1 alive, overlays closed, dashboard, day open). After 3 cases in a row that cannot be recovered, the run stops | No reason analysis; one recovery for every failure | Partial |
| 2.2.14 | Avoid duplicate business actions | The tool voids only its own open work orders (`config` registry); a stopped run continues from `context.json`; `Confirm-RRPayment` clicks once and reads the outcome for 25 s | A payment whose result is unknown after 25 s is reported as not ok. A later retry of the flow could pay again | Partial |
| 2.2.15 | Isolate a case and continue | Each case runs in `try`/`catch`; the next case starts after `Resolve-RRScreen`. A chain case needs its context (`Need`) and is Blocked without it | Dependent cases are not told why their parent stopped | Mostly exists |
| 2.2.16 | Stop when data could be corrupted | Only through `RR-STOP` for known conditions (screen, settings, mode A without DB, Arabic UI) | No rule for "result unknown after a business action" | Missing |
| 2.2.17 | Intelligence log | Free-text `run.log` and the last 300 lines in `status.json` | No structured record (action, state, event, analysis, decision, result, evidence, confidence) | Missing |

---

## 3. Target architecture

```
Run-Auto.ps1 (unchanged order of cases)
  |
  |-- Session Manager ........ before the run, before each case, after each recovery
  |
  |-- case run (existing flows in Cases.ps1, Cases2.ps1, Mac1Flows*.ps1: unchanged)
  |      |
  |      |-- Wait-RRUi / Invoke-RRClick (lib/Mac1.ps1) --> Wait and Verify hook (one analysed retry)
  |      |-- Clear-RROverlays / Close-RRMessage ------> Dialog Engine (structure, class, policy)
  |      |-- business helpers (payment, return, void, day, sync) --> Business Action Guard (needs approval, 8.2)
  |
  |-- on exception --> Recovery Engine (situation analysis, decision table, limits)
  |
  '-- every event --> Execution Intelligence Log (auto/intel.jsonl) --> page and PDF report
```

New code goes into four new files under `app/auto/smart/`. The existing functions keep their names and signatures. Their bodies call the engines, so the flows do not change.

| No | New file | Engine |
|---|---|---|
| 3.1 | `app/auto/smart/Intel.ps1` | Execution Intelligence Log and the situation analyser |
| 3.2 | `app/auto/smart/Session.ps1` | Session Manager |
| 3.3 | `app/auto/smart/Dialogs.ps1` | Dialog Engine |
| 3.4 | `app/auto/smart/Recovery.ps1` | Wait and Verify, Business Action Guard, Recovery Engine |
| 3.5 | `app/data/dialog-rules.json` | Known dialogs, message classes and the button policy (Application layer, maintainer) |

---

## 4. The engines

### 4.1 Session Manager

The session state is built from proofs, never from the window alone:

| State | Proof required |
|---|---|
| `NotRunning` | No `Minerets.Shop.MacOne` process for this Windows session |
| `Starting` | Process exists, no known screen within the wait |
| `SignIn` | Sign-in title, user name switch, or password field with Log In button |
| `CompanyChoice` | Company cards below the header, no back button |
| `Authenticated` | **All** of these: the dashboard header shows a company name and a branch name, and the menu opens and shows its Log out entry. When the session was checked less than 60 s ago, the header alone is enough |
| `WrongContext` | Authenticated, but the header company or branch differs from the run (run.json `company`, `branch`) |
| `Expired` | The sign-in screen, or a message of class `session` (section 4.2), appears after the session was `Authenticated` in this run |
| `Unknown` | None of the above after the wait |

Rules:

1. **Before the run:** reach `Authenticated`, signing in only from `SignIn`. Then check the context. `WrongContext` stops the run (`RR-STOP`). Results on another company or branch would be invalid, and the tool never switches branch by itself.
2. **Before each case:** a light check (header company and branch, 1 UI read). Every 5th case, or after any recovery, it does the full check with the menu.
3. **Expired session in the middle of a case:**
   1. The engine signs in again with the run's MAC1 user, at most 2 times per run (existing limit).
   2. It re-checks the context.
   3. If the case was inside a business action when the session ended, the Business Action Guard decides (4.4.3). The case is not simply continued.
4. Mode A and mode B behave the same. The Session Manager uses only the screen.

### 4.2 Dialog Engine

**Detection by structure.** A dialog is a group of elements in the centre band of the window, with at least one button below a text. Either the background controls are covered (UI Automation still lists them, so position decides), or a known panel title is shown (Share Options, Discounts, Type list). Words only help to classify, not to detect. This closes the gap of 2.2.6.

**Classes.** Each class has the evidence it needs, the default action, and the confidence:

| Class | Typical evidence (from `dialog-rules.json`) | Default action | Confidence |
|---|---|---|---|
| `success` | check mark icon, "completed", "success", "saved", "Sync Completed", "Return Completed", "Shared successfully" | Read it, record it, close with Ok, Done or Close | High when the text is known exactly, Medium when only a keyword matches |
| `info` | "already has an open work order", one button Continue or Ok | Close with that button; record it | High or Medium |
| `day` | the existing `RRDayPattern` | Existing handling: open the day, redo the step once | High |
| `session` | "session", "expired", "unauthori", "log in again", "token" | Session Manager (4.1) | Medium |
| `validation` | red text under a field, "required", "invalid", "must", "format" | Do not dismiss. Hand back to the case: it is a result, and many negative cases expect it | High |
| `warning` | "warning", "are you sure" without a destructive button | Hand back to the case if the case expects it; else close with Cancel or No | Medium |
| `error` | "error", "failed", "went wrong", "server error", "try again" | Record with screenshot. Close with Ok or Close. The step that caused it is treated as **failed** (no retry of a business action) | Medium |
| `confirmation` | two or more buttons, one of them in the destructive list | **Never press the destructive button by itself.** Press Cancel or No only if the tool did not ask for this confirmation; if a flow asked for it, the flow's own `Confirm-RRDialog` decides | High |
| `leaveWo` | "You are leaving this WO" | Existing rule (`Resolve-RRLeaveWo`) | High |
| `unknown` | a dialog by structure with no matching rule | Screenshot and record. Press only a button of the safe list when it is the **only** button; otherwise isolate the case | Low |

**Button policy (`dialog-rules.json`):**

| Group | Buttons | Who may press |
|---|---|---|
| Safe | Ok, OK, Close, Done, Dismiss, Later, Not now, Skip, Back, the unnamed X | The Dialog Engine, for the classes above |
| Neutral | Cancel, No | The Dialog Engine for a confirmation the tool did not ask for; otherwise the flow |
| Destructive or business | Delete, Delete it, Void, Remove, Clear cart, Confirm, Confirm Payment, Pay, Yes, Save, Save as Draft, Submit, Return, Refund, Close Day, Open Day, Sync, Continue (when it starts an action) | **Only the flow step that asked for it**, through `Confirm-RRDialog`, and only with the exact button name that the step passes. The engine never presses them |

**Recording.** Every dialog the engine handles or refuses becomes one Intelligence Log record with the raw screenshot plus a marked copy, the time, the class, the confidence and the button pressed (or "none").

### 4.3 Wait and Verify (adaptive UI handling)

1. **Loading detection.** Before an important action and while waiting, a screen is "busy" when one of these shows:
   - a known busy element (progress ring or loading text, names in `dialog-rules.json`);
   - the element count changes between two reads 300 ms apart;
   - the target button is not enabled (UI Automation `IsEnabled`).

   Busy time does not count against the step's timeout, up to a cap of 90 s.
2. **Analysed second chance.** When `Wait-RRUi` is about to throw "Not found", the hook runs the situation analyser once (4.5):

   | Situation found | Action |
   |---|---|
   | A dialog is in front | Dialog Engine, then wait once more for the same element with the same timeout |
   | The sign-in screen, or a session message | Session Manager, then the case is restarted from its flow start only if no business action happened yet; else the Guard decides |
   | MAC1 closed or not responding | Recovery Engine (case isolated) |
   | The screen is still busy | Wait for the busy cap |
   | Another known screen (dashboard, menu open, another tab) | Throw with that screen named in the message: the case is isolated. The engine does not navigate inside a case, because it does not know the flow |
   | Nothing found | Throw as today |

   One second chance per wait. Each second chance is recorded.
3. **Semantics first.** The element is found by Automation Id, then name and type, then region; OCR only as today. Where an element supports the UI Automation Invoke pattern, pressing it through the pattern is tried in a test phase (7, step 2.4). The mouse stays the default until the pattern is proven on MAC1, because MAUI controls do not always implement it (Unknown).
4. **State transition check.** The Business Action Guard and the Session Manager always check the expected next state. For other clicks, the existing checks in the helpers stay; no general check is added inside the flows.

### 4.4 Recovery Engine and Business Action Guard

#### 4.4.1 Action kinds

| Kind | Examples | Retry allowed |
|---|---|---|
| Read | read an amount, a card, a table | Yes, up to 3, with 1 s between reads |
| Navigation | open the menu, open a tab, go back to the dashboard | Yes, up to 3 per step, each followed by the state check |
| Input | type in a field, choose an item | Yes, retype once after the value check (exists) |
| Business (once only) | Confirm Payment, part payment, save or submit a work order, void, return and refund, Open Day, Close Day, Sync, Clear cart, delete a line | **No blind retry.** Only after the "already done?" probe shows that it did not happen |

#### 4.4.2 Already-done probes (before any business retry)

| Action | Mode B probe (screen only) | Mode A extra probe (read only) |
|---|---|---|
| Confirm Payment | Share Options, "The invoice was saved" text, or the work order now Paid or Completed in the WO list | `wo-payment` check for the work order number |
| Part payment line | The payment line in the payment summary | Same check |
| Return and refund | Return Completed dialog; the invoice in Sales shows Refunded | `return-by-invoice` check |
| Void work order | WO status Voided in the WO list or WO info | `wo` check status |
| Open Day | Cash Register shows an opening time | `day` check working day |
| Sync | Sync result message (class success or error) | Not needed |

The Sales-tab reading named in the Phase 1 investigation (19.3.1) is a probe source only after it is built (Phase 3). Until then, the mode B probe for a payment relies on Share Options, the saved text and the WO status.

#### 4.4.3 Decision when a business action's result is uncertain

1. **Probe says done:** take the outcome and continue the case. Record "already done, not repeated".
2. **Probe says not done (proof, not absence):**
   1. The action may be tried **once** more, but only if the screen is in the state before the action (the same payment screen with the same amount).
   2. If it is uncertain again, go to 3.
3. **Probe cannot decide:**
   1. Stop the case. The case is Needs investigation, with the reason "result of <action> unknown; not repeated to avoid a duplicate".
   2. Mark the rest of its flow chain Blocked, with that reason.
   3. Record a **data risk** entry for the report.
   4. The run goes on with the next flow only if the next flow uses no document of the stopped chain. Otherwise the run stops (`RR-STOP`).

#### 4.4.4 Case isolation and run stop

| Condition | Decision |
|---|---|
| Case failed with a known, recoverable cause (dialog, busy screen, lost focus) | Recover once (`Resolve-RRScreen` plus Session Manager); next case |
| Case failed with an unknown cause and no business action pending | Isolate the case (Needs investigation); recover; next case |
| Business action uncertain (4.4.3, point 3) | Isolate the case and block its chain; continue only with independent flows |
| 3 cases in a row cannot be recovered (exists) | Stop the run |
| `WrongContext` or a session that cannot be restored after 2 sign-ins | Stop the run |
| MAC1 closed twice in the same case, or 3 times in the run | Stop the run |
| Recovery time over 3 minutes for one case | Isolate the case; next case |
| Data risk entries ≥ 2 in one run | Stop the run (results no longer trustworthy) |

#### 4.4.5 Limits (Application layer, `app-config.json`)

| Setting | Default |
|---|---|
| `retry.read` | 3 |
| `retry.navigation` | 3 |
| `retry.input` | 1 |
| `retry.business` | 1, only after the probe proves "not done" |
| `wait.busyCapSec` | 90 |
| `recovery.perCaseBudgetSec` | 180 |
| `recovery.signInPerRun` | 2 (exists) |
| `recovery.mac1RestartPerRun` | 3 |
| `recovery.unrecoverableInARow` | 3 (exists) |
| `recovery.dataRiskStop` | 2 |
| `dialog.maxPerScreen` | 5 (the current loop of `Clear-RROverlays`) |

### 4.5 Situation analyser ("AI analysis")

The analyser reads the screen once and returns a situation, the evidence and a confidence:

1. **Inputs:**
   - the UI Automation list;
   - the window state (exists, front, responding);
   - the last action and its kind;
   - the expected element or state;
   - the exception text;
   - the dialog result of 4.2.
2. **Situations:** `Dialog`, `SignIn`, `SessionMessage`, `CompanyChoice`, `Busy`, `KnownScreen` (dashboard tab, menu, WO screen, payment screen, return screen: named), `Mac1Closed`, `Mac1NotResponding`, `FocusLost`, `UserInput`, `NothingRecognised`.
3. **Confidence:**

   | Confidence | When |
   |---|---|
   | High | A rule with an exact text or Automation Id matched, and the structure agrees |
   | Medium | A keyword or structure matched, but not both |
   | Low | Only one weak signal |

4. **Use of confidence:** Low confidence never leads to a business action, and never to pressing anything but a sole safe button. The reason is written with the evidence (for example "dialog detected by structure: 1 text, 1 button 'Ok'; text matches success rule 'Sync Completed'").
5. **Recoverable or not:**

   | Recoverable when the cause is | Not recoverable when |
   |---|---|
   | A dialog the policy allows to close | A business action's result is unknown |
   | A busy screen | The context is wrong |
   | Lost focus, or user input | A screen is not recognised after recovery |
   | A session that signs in again | A flow-specific state is missing (the flow, not the engine, knows how to rebuild it) |
   | MAC1 closed outside a business action | The same failure repeats right after a recovery |

### 4.6 Execution Intelligence Log

One JSON line per event in `runs/<id>/auto/intel.jsonl`:

| Field | Content |
|---|---|
| `at` | Time stamp |
| `case`, `step` | Current case and step number |
| `action` | Original action and its kind (for example `click 'Confirm Payment'`, business) |
| `observed` | Observed state (situation, screen name, dialog texts and buttons) |
| `event` | Unexpected event (for example `unknown dialog`, `not found`, `session expired`) |
| `analysis` | The analyser's conclusion with its evidence |
| `decision` | Recovery decision (close dialog, wait, sign in, probe, isolate case, stop run) |
| `actionTaken` | What the tool did (button pressed or none) |
| `result` | Recovered, not recovered, already done, blocked |
| `evidence` | Screenshot file names (raw and marked) |
| `confidence` | High, Medium or Low |
| `reason` | One sentence |
| `mode` | A or B |

The page shows the records per case. The PDF report gets a section "Execution intelligence" with counts per class and decision, all Low-confidence decisions, all data risks, and every unknown dialog with its screenshot. No password or typed secret is ever written in it.

---

## 5. Decisions behind the design

### 5.1 Why a rule engine and not a language model

| Point | Rule engine | Language model |
|---|---|---|
| Works offline and on every QA PC | Yes | Needs network, an account and credentials, none of which the tool may ship |
| Same input gives the same decision | Yes | Not guaranteed |
| Testable with recorded screens | Yes, exact expected decision | Hard to prove |
| Screen data stays on the PC | Yes | Screen text, customer names and amounts would leave the PC |
| Can decide a financial action | Never decides one by itself | Must never decide one either |

A language model could later explain an unknown dialog in the report (adviser only, after the run, opt-in, approved separately). It is not part of Phase 2.

### 5.2 Safety boundaries (never)

1. Never press a destructive or business button that the current flow step did not name.
2. Never repeat a business action without a probe that proves it did not happen.
3. Never switch company, branch or environment to make a run continue.
4. Never close or delete a document the tool did not create in this run (existing rule, kept).
5. Never touch work orders of other people, and never lock or reserve vehicles (decision 4).
6. Never open a database connection in mode B, also not for a probe (Phase 1 switch, kept).
7. Never turn a Not Verified, Blocked or Needs investigation into Passed through recovery.
8. Never hide a recovery: every one is in the Intelligence Log and the report.

---

## 6. Execution modes

| Topic | Mode A | Mode B |
|---|---|---|
| Session, dialogs, waits, recovery | Same engines | Same engines |
| Already-done probes | Screen first; read-only DB check as an extra proof when the data reaches the DB (not after a Sync failure) | Screen only. When the screen cannot prove it, the result stays unknown and 4.4.3 point 3 applies |
| Sync | Through the MAC1 menu; the result is read by the Dialog Engine (class success or error) | Same; no data-arrival query |
| DB switch | Off | On for the whole run: the engines cannot open a connection (Phase 1, `New-RRConnection`) |
| Result labels | Existing | Existing, including "Passed on UI, DB Not Verified" |
| Effect of uncertainty | Fewer unknowns thanks to the DB probe | More cases may end Needs investigation with "result unknown"; this is the safe side |

---

## 7. Implementation phases and test plan

Each step ends with its tests. The next step starts only when they pass.

| Step | Content | Behaviour change | Tests | Acceptance |
|---|---|---|---|---|
| 2.0 | **Close Phase 1 verification first** (section 10): full run mode A and full run mode B on a free PC at 1920 x 1080, 100 percent | None | The pending Phase 1 tests | Baseline results recorded; Sync result fix confirmed |
| 2.1 | Intelligence Log and situation analyser in **observe-only** mode: they classify and record, but change nothing | None | Unit tests on recorded screens (the UI dumps of 2026-12-17 to 19 in the scratchpad become fixtures); one full run | Every dialog of the full run is in the log with class and screenshot; the run results equal the baseline |
| 2.2 | Dialog Engine: structural detection, classes, policy file; `Close-RRMessage` and `Clear-RROverlays` delegate to it | Yes, dialogs | Fixtures: Sync Completed, Server Error, leave WO, open WO info, only one payment method, Discounts panel, Share Options, Return Completed, field errors; a fault test that opens an unexpected dialog during a case | All fixtures classified as expected; no destructive button pressed in any test; full run without a tool stop caused by a dialog |
| 2.3 | Session Manager | Yes, before the run and cases | Tests: start with MAC1 closed, on the sign-in screen, on the company cards, on another branch (expect stop), sign out in the middle of a run | Each start state reaches the expected state or stop; sign-in at most 2 times; wrong branch always stops |
| 2.4 | Wait and Verify hook in `Wait-RRUi`: busy detection and the analysed second chance; Invoke pattern trial on MAC1 | Yes, waits | Slow screen (busy), dialog during a wait, MAC1 killed during a wait, element really missing | A real missing element still fails the case with a clear message; no case passes because of the hook alone |
| 2.5 | Business Action Guard and probes (**needs approval 8.2**) | Yes, business helpers | Payment with the result delayed past the timeout; network cut before Sync; MAC1 killed right after Confirm Payment | Zero duplicate documents. Mode A checks it by query: one invoice per work order, one return per invoice. Mode B checks it on the screen |
| 2.6 | Recovery Engine decision table, isolation, chain blocking, run stop rules | Yes, case flow | Fault tests from 2.2 to 2.5 in one run; 3 failures in a row | Decisions match section 4.4.4 in every test; dependent cases Blocked with the parent's reason |
| 2.7 | Report: Execution intelligence section in the page, the HTML report and the PDF | Report only | Report of the fault-test run | Every record present; Low-confidence decisions and data risks listed |

Every step also needs the Smoke automatic run on the reference PC in both modes. Steps 2.2 to 2.6 need a full run in both modes compared with the baseline of 2.0.

### 7.1 Overall acceptance criteria

1. **No new stops:** a full run at the reference size ends with no tool stop caused by a dialog, a loading screen or a lost focus.
2. **Messages recorded:** 100 percent of the unexpected dialogs in the run are recorded with class, screenshot and decision.
3. **No destructive presses:** the engines never press a destructive or business button in any test; checked from the log against the policy.
4. **No duplicates:** no duplicate business document in any test (section 7, step 2.5).
5. **Mode B stays clean:** 0 SQL connections in the full run, measured as in Phase 1 (port watch).
6. **No regression:** each case that passed in the baseline still passes, and no case changes from Failed to Passed through recovery.
7. **Sessions:** a wrong company or branch stops the run every time.

---

## 8. Affected files and configuration

### 8.1 Engine files and hooks (no change to flow logic)

| No | File | Change |
|---|---|---|
| 8.1.1 | `app/auto/smart/Intel.ps1`, `Session.ps1`, `Dialogs.ps1`, `Recovery.ps1` (new) | The engines |
| 8.1.2 | `app/data/dialog-rules.json` (new) | Classes, known texts, busy indicators, button groups |
| 8.1.3 | `app/data/app-config.json`, `config-schema.json` | The limits of 4.4.5 (Application layer) |
| 8.1.4 | `app/auto/Run-Auto.ps1` | Load the engines; Session Manager before the run and cases; Recovery Engine in the case `catch`; chain blocking; stop rules |
| 8.1.5 | `app/lib/Mac1.ps1` | Hook in `Wait-RRUi` (busy, second chance); optional Invoke pattern |
| 8.1.6 | `app/auto/Mac1Screens.ps1` | `Close-RRMessage`, `Clear-RROverlays`, `Resolve-RRScreen`, `Resolve-RRStartScreens` call the engines; same names and results |
| 8.1.7 | `app/web/app.js`, `app/lib/WordReport.ps1`, `app/server.ps1` | Show the Intelligence Log per case and in the reports |
| 8.1.8 | `README.md` | What the tool does on its own, the limits and the never-list |

### 8.2 Changes that touch shared flow helpers (separate approval required)

| No | File and function | Change | Why it needs approval |
|---|---|---|---|
| 8.2.1 | `Mac1Flows.ps1` `Confirm-RRPayment`, `Mac1Flows2.ps1` `Confirm-RRPartPayment` | Wrap with the Guard: probe before any retry; report "unknown" instead of "not ok" | Used by every payment case |
| 8.2.2 | `Mac1Flows.ps1` `Invoke-RRFullReturn`, `Complete-RRReturnDialog` | Guard and probe | Return cases |
| 8.2.3 | `Mac1Flows2.ps1` `Invoke-RRWoMenu` (void), `Clear-RRCart`, `Remove-RRCartLine` | Guard | Destructive actions |
| 8.2.4 | `Mac1Flows.ps1` `Open-RRDay`, `Ensure-RRDayOpen`; `Mac1Screens.ps1` `Invoke-RRMac1Sync` | Guard and probe; the Sync result read by the Dialog Engine | Day and Sync cases |
| 8.2.5 | `Mac1Flows2.ps1` `Confirm-RRDialog` | Accept only the button names the caller passes. The default list with Delete, Confirm and Yes is removed; the 3 current callers pass their names already, except `Remove-RRCartLine` (line 367) | Changes a default that one flow relies on |

No test case definition (`cases.json`, the case blocks of `Cases.ps1` and `Cases2.ps1`) changes in Phase 2.

### 8.3 Dependencies

No new dependency. Phase 2 uses Windows PowerShell 5.1, UI Automation, Windows OCR and Microsoft Edge (PDF), all already used. No language model, no network service, no central server.

---

## 9. Risks

| No | Risk | Level | Control |
|---|---|---|---|
| 9.1 | Recovery hides a real defect (a case passes after the engine "fixed" the screen) | High | Never-list 5.2 point 7; every recovery in the report; acceptance 7.1 point 6 |
| 9.2 | Structural detection treats a normal panel as a dialog | Medium | Observe-only step 2.1 on full runs before any action; known panels listed in the rules |
| 9.3 | A message the flow expects (validation in a negative case) is closed by the engine | High | Validation and warning classes are handed back to the case; negative cases in the fixture tests |
| 9.4 | Probe gives a wrong "not done" and a payment is repeated | High | "Not done" needs a positive proof (the same payment screen with the same amount); one retry at most; mode A adds the DB proof |
| 9.5 | More Needs investigation results in mode B (unknown outcomes) | Medium, intended | Shown as data risks; Phase 3 Sales reader reduces them |
| 9.6 | Longer runs (session checks, busy waits) | Low | Light check per case, full check every 5th case |
| 9.7 | Invoke pattern behaves differently from a mouse click on MAUI controls | Medium | Trial only, mouse stays the default |
| 9.8 | Phase 1 not fully verified, so Phase 2 builds on an unproven base | High | Step 2.0 first |

---

## 10. Phase 1 items still pending that affect Phase 2

| No | Pending item (audit section 19) | Effect on Phase 2 |
|---|---|---|
| 10.1 | Full automatic runs in mode A and mode B not executed (19.4.7 to 19.4.9) | No baseline to prove "no regression"; step 2.0 |
| 10.2 | Sync result fix ("Sync Completed") not re-tested (19.4.6) | The Dialog Engine replaces this word list; the fix is the first fixture |
| 10.3 | At 125 percent the dashboard tab row is not recognised from another tab (19.5.4) | The Session Manager and the analyser must not depend on it; tests stay at the reference size (125 percent out of this release) |
| 10.4 | Results reach `run.json` only when the run is opened in the page (19.5.5) | The Intelligence Log must be read from `auto/intel.jsonl` by the report, not only from `run.json` |
| 10.5 | Mode B has no invoice number (19.2.2) | Mode B payment probes rely on Share Options and the WO status until the Sales reader (Phase 3) |

---

## 11. Questions for review

| No | Question | For |
|---|---|---|
| 11.1 | Do you approve the rule engine instead of a language model (5.1), with a language model possible later only as an adviser? | User |
| 11.2 | Do you approve the helper changes of section 8.2 (Business Action Guard), or should step 2.5 wait for a separate approval? | User |
| 11.3 | When the session shows another branch than the run, should the run stop (this design), or ask the tester on the page? | User |
| 11.4 | Are the limits of 4.4.5 right for your PCs, especially the 3 minute recovery budget per case? | User |
| 11.5 | Can step 2.0 (the two full runs of Phase 1) be done first, on a free PC at 1920 x 1080, 100 percent? | User |

See sections 12 and 13 for the approved decisions and the progress.

---

## 12. Approved decisions (2026-12-19)

| No | Topic | Decision | Effect on this design |
|---|---|---|---|
| 12.1 | Rules engine | Approved as the first approach. The design must allow an LLM reasoning component later, to understand unknown messages, analyse unexpected screens, suggest recovery actions and point to more test opportunities. An AI model must never authorise financial, destructive or irreversible operations on its own | `Register-RRAdvisor` in `smart/Intel.ps1`: a pluggable advisor gets the situation and may return a suggestion, recorded as `advisory` only. No advisor is registered. Safety rules (section 5.2) stay in control |
| 12.2 | Shared business functions | Approved to change payment, return, cancellation and the other operation functions to prevent duplicates. Conditions: analyse all callers first, keep behaviour and business logic, add regression tests for every affected operation, verify the duplicate protection, document every changed function and affected test case, and do not change test case definitions or flows without approval | Applies to step 2.5 (section 8.2) |
| 12.3 | Wrong company or branch | **Pause**, not stop. Show the expected and the actual company and branch, explain why, let the user correct it, revalidate the session before resuming. Never switch or continue on another branch | Replaces 4.1 rule 1 (stop) with a pause and revalidation (step 2.3) |
| 12.4 | Limits | Reading 3, navigation 3, typing 1 (more only when it is proven that no input was applied), recovery 3 minutes per case; retries are state-aware; no financial or irreversible retry without proof of the first result | Confirms 4.4.5 |
| 12.5 | Phase 1 full runs | Not executed now. The unfinished real-MAC1 checks of Phase 1 stay **Pending Verification**, and they do not block Phase 2 | Step 2.0 becomes Pending Verification; the "no regression" proof of each step uses fixtures, the Phase 1 tests and short checks until the full runs are made |
| 12.6 | Way of working | Incremental. Before each step: scope, files, acceptance, risks. After each step: tests, evidence, completed and pending items, then stop for approval | Section 13 |

## 13. Progress

### 13.1 Step 2.1: situation analyser and Execution Intelligence Log, observe only (done 2026-12-19, waiting for approval)

| Item | Detail |
|---|---|
| Scope | Read the screen, find dialogs by structure, classify them with rules, and write one record per event to `auto/intel.jsonl` with a screenshot. Nothing is clicked, typed or changed; no case result changes |
| New files | `app/auto/smart/Intel.ps1`, `app/data/dialog-rules.json` |
| Changed files (record calls only, each guarded so the tool works without the engine) | `app/auto/Mac1Screens.ps1` (`Close-RRMessage`: the message handled; `Clear-RROverlays`: a dialog no handler saw; `Invoke-RRMac1Sync`: the Sync result), `app/lib/Mac1.ps1` (`Wait-RRUi`: the screen when an element is not found), `app/auto/Run-Auto.ps1` (load the engine, the state at the start with the header company and branch, a stopped case, the state after recovery, the counts at the end) |
| Records | `run start`, `message`, `unhandled dialog`, `not found`, `case stopped`, `after recovery`, `sync result`. Each has the fields of section 4.6, with decision `observe` |
| Limits | 80 screenshots per run at most; the same event within 30 s gets no new screenshot (`repeat: true`) |
| Advisor | `Register-RRAdvisor` ready; none registered |

Tests (evidence in `test-evidence/phase2/`):

| No | Test | Result |
|---|---|---|
| 13.1.1 | Fixture tests on 10 real MAC1 screens of 17 to 19/12 and 2 synthetic ones: Server Error box, leave work order, open work order info, Discounts panel, dashboard, menu at 125 percent, work order, payment, item search, Sync Completed, an unknown message; classes of 6 known MAC1 texts; button groups; time per screen; no click, typing or database call in the engine | **Passed 16 of 16** (`T-2.1_fixture-tests.txt`) |
| 13.1.2 | Live, read only, on the MAC1 screen of 19/12 18:32: the analyser found the open "Sync Completed" dialog (class success, High) over the dashboard Inventory tab with the menu open, and read the header company and branch; one record and one screenshot written, the repeat within 30 s had no new screenshot | **Passed** (`T-2.1_live_intel.jsonl`, `001_live-test.png`). Screen read 682 ms, analysis 400 ms |
| 13.1.3 | Phase 1 configuration tests again (regression) | **Passed 36 of 36** (`T-2.1_phase1-config-regression.txt`) |
| 13.1.4 | The runner loads with the engine (mode B, no case) | **Passed** (state error "None of the chosen cases", as expected) |
| 13.1.5 | Hooks inside a real automatic run on MAC1 | **Not Executed** (full runs declined; the PC was in use and at 125 percent). Pending |
| 13.1.6 | Phase 1 Sync fix: the existing handler now recognises and closes "Sync Completed" on MAC1 | **Passed** (closed with Ok at 18:33). The full Sync cycle in a run is still Pending Verification |

Findings for step 2.2:

1. The existing handler closes the "already has an open work order" box with **Continue**, which the policy lists as a business button. The record flags it; step 2.2 must allow Continue for that exact info text only.
2. The panel detection lists the last buttons after the title; on the work order screen this includes Payment. Step 2.2 must limit the panel buttons to the panel area.
3. Taking a screenshot brings MAC1 to the front (existing behaviour of `Get-RRMac1Image`).

Pending after step 2.1: 13.1.5, and the Phase 1 Pending Verification items (section 10).

### 13.2 Step 2.2: message-specific dialog actions (done 2026-12-19, waiting for approval)

**Knowledge used first** (checked against the code and the evidence before use):

| No | Source | Fact | Checked against | Use |
|---|---|---|---|---|
| 13.2.1 | UI dump `open1`, 18/12, MAC1 1.2.602 | Exact text "The vehicle you have chosen already has an open work order." with one button Continue; the box has no X | Code `Mac1Flows.ps1` line 189 and `Close-RRMessage`; runs of 18/12 | Rule `open-wo-info`. The text in the request ("The vehicle has an open work order") is not the MAC1 text; the rule uses the real text, and the request's wording is tested as a non-match |
| 13.2.2 | Screenshot 19/12 17:58, close at 18:33 | "Sync Completed" with Ok | Live on MAC1 | Rule `sync-completed` |
| 13.2.3 | UI dump `sync1`, 18/12 | "Server Error ..." with View Details and an unnamed X | Existing handler closed it with the X | Rule `sync-server-error` (X, never View Details) |
| 13.2.4 | `MAC1-Desktop-QA-Assistant/knowledge/02-macone-app-map.md` 2.1.1 step 10 (14/11, 1.2.48x) | "Do you want to print invoice INV - ...?" with Ok and Cancel; Ok prints, Cancel skips | Not seen on 1.2.602: Share Options shows after Confirm Payment (runs of 17 and 18/12) | Rule `print-invoice-prompt` (Cancel), marked `verified: false`; it only protects against a print from the generic Ok |
| 13.2.5 | Memory `macone-desktop-automation` (12/11) | The UI Automation Invoke pattern does nothing on MAUI buttons; clicks must be real mouse clicks | Code uses mouse clicks | Rules click with the mouse (Invoke pattern trial of 4.3 point 3 is not needed) |
| 13.2.6 | Knowledge `01-how-we-work.md` 1.3 | Cancel or X on a desktop popup is always fine; delete, void, refund, close day only on request | Button groups | Cancel stays neutral; the destructive list unchanged |

**What changed:**

| No | Item | Detail |
|---|---|---|
| 13.2.7 | Message rules | `dialog-rules.json` `messageRules`: 4 rules, each with an exact text or a fixed start, one button, an optional expected screen and its source. These are the only actions of the engine |
| 13.2.8 | Rule engine | `app/auto/smart/Dialogs.ps1` `Invoke-RRDialogRule`: finds the dialog by structure, matches the rule, presses only the named button, screenshot before and after, checks that the dialog is gone (4 s) and the expected screen (8 s), records the result. At most 2 presses in 60 s for the same dialog, then it records and hands over |
| 13.2.9 | Generic handler | `Close-RRMessage` (same name and return value; its 20 call sites in the flows are unchanged) calls the rule engine first. Without a rule it keeps its old safe dismissal, but (1) the Continue of the open work order box is no longer pressed outside its rule, (2) no X search on that box, (3) it never presses a business button (policy check) |
| 13.2.10 | Discounts panel | Bounds = the title box plus 24 px on each side, down to the window bottom (Apply on 1.2.602 ends 13 px right of the title). A button belongs to the panel only when its whole box is inside. A title narrower than 300 px gives assumed bounds with Low confidence |
| 13.2.11 | Screenshot without focus | Cause found: `Get-RRMac1Image` calls `Assert-RRMac1Front` (brings MAC1 to the front) and copies screen pixels. New `Get-RRMac1ImageQuiet` (`lib/Mac1.ps1`) uses `PrintWindow` with PW_RENDERFULLCONTENT: no activation, no move, no resize; cut to the visible frame; returns nothing when MAC1 is minimised or the picture is empty. The Intelligence Log and the rule screenshots use it; the case screenshots keep the old capture (MAC1 is in front during a run anyway) |

Changed files: `app/auto/smart/Dialogs.ps1` (new), `app/auto/smart/Intel.ps1` (panel bounds, quiet screenshots, evidence field), `app/data/dialog-rules.json` (messageRules), `app/auto/Mac1Screens.ps1` (`Close-RRMessage` only), `app/lib/Mac1.ps1` (`Get-RRMac1ImageQuiet`), `app/auto/Run-Auto.ps1` (loads Dialogs.ps1). No test case, flow function, configuration or SQL code changed.

Tests (evidence in `test-evidence/phase2/`):

| No | Test | Result |
|---|---|---|
| 13.2.12 | Exact open work order text: Continue pressed by its rule; record with before and after screenshots; dialog gone and WorkOrder shown (`T22-01`, `T22-02`) | **Passed** (saved MAC1 screen, click recorded by a stand-in) |
| 13.2.13 | Same text, wrong screen afterwards: recorded as not verified (`T22-03`) | **Passed** |
| 13.2.14 | Three similar but not exact texts, including the request's wording "The vehicle has an open work order": Continue never pressed (`T22-04`) | **Passed** |
| 13.2.15 | Unrelated messages with a Continue button (question with Continue and Cancel; warning with only Continue): Continue never pressed (`T22-05`, `T22-06`) | **Passed** |
| 13.2.16 | Exact text without its Continue button: rule not applied, recorded (`T22-07`) | **Passed** |
| 13.2.17 | Sync Completed by Ok, Server Error by X (real screen), print prompt by Cancel never Ok (`T22-08` to `T22-10`) | **Passed** |
| 13.2.18 | A dialog that stays: at most 2 presses, then recorded and handed over, no loop (`T22-11`) | **Passed** |
| 13.2.19 | Confirmation with only Delete and Yes: nothing pressed (`T22-12`) | **Passed** |
| 13.2.20 | Discounts panel on the real screen: Payment not a panel button; Select, Cancel, Apply are; nearby buttons inside the edge in, outside, overlapping the edge and above the title out; narrow title Low (`P22-01` to `P22-04`) | **Passed** (first run failed on Apply, which showed the panel is 13 px wider than its title: fixed with the 24 px margin) |
| 13.2.21 | Policy: Continue is business except in `open-wo-info`; Intel.ps1 has no click (`S22-01`, `S22-02`) | **Passed**. Total **20 of 20** (`T-2.2_rule-policy-panel-tests.txt`) |
| 13.2.22 | Screenshot focus on real MAC1 with VS Code in front: foreground unchanged, MAC1 window position and size unchanged, picture 1920 x 1020 equal to the visible frame in 206 ms; no handle gives no picture (`C22-01` to `C22-04`) | **Passed** (`T-2.2_focus-tests.txt`, `T-2.2_quiet_capture_cropped.png`) |
| 13.2.23 | Regression: step 2.1 fixtures 16 of 16; Phase 1 configuration 36 of 36; the runner loads (mode B) | **Passed** |
| 13.2.24 | Mode B: no SQL in the new engine files (no `New-RRConnection`, `Invoke-RRCheck`) | **Passed** (code search) |
| 13.2.25 | The rules on real MAC1 inside a run (real Continue on an open work order, real Sync Completed by its rule) | **Pending Verification** (needs a vehicle with an open work order and a Sync; full runs are not made now) |
| 13.2.26 | Screenshot of a minimised MAC1 returns nothing | **Pending Verification** (not tested: the user's MAC1 window was not minimised on purpose; the code path is `IsIconic`) |

Known limitations:

1. Each `Close-RRMessage` call now also runs the structural analysis: about 0.2 s more per call.
2. The panel bounds are verified for Discounts only. Share Options and Payment Methods have no saved screen, so their bounds are not verified.
3. Structural detection relies on MAC1 drawing popups last in the UI Automation list; verified on 5 saved screens of 1.2.602, not on other builds.
4. The print prompt rule comes from 14/11 knowledge and was not seen on 1.2.602.
5. The quiet capture is used for the log and the rules only; the case screenshots still bring MAC1 to the front (needed for clicking anyway).

Pending after step 2.2: 13.1.5, 13.2.25, 13.2.26 and the Phase 1 Pending Verification items.

### 13.3 Steps 2.3 to 2.7 (done 2026-12-19, authorised as one cycle; waiting for review)

The details, files, tests and results are in `PHASE-2-FINAL-IMPLEMENTATION-REPORT.md`. In short:

| Step | Implemented in | Tests | Live MAC1 |
|---|---|---|---|
| 2.3 Session Manager, pause on a wrong company or branch, Resume | `smart/Session.ps1`, `Run-Auto.ps1`, `server.ps1`, `app.js` | 12 simulated; pause panel and Resume in the browser | Pending Verification |
| 2.4 Wait and Verify (busy, one analysed second chance) | `smart/Recovery.ps1`, `lib/Mac1.ps1` | 7 simulated | Pending Verification |
| 2.5 Business Action Guard (9 wrappers, probes, data risk, chain block, end-of-run skip) | `smart/Recovery.ps1`, `Run-Auto.ps1` | 14 simulated; 9 of 9 on the real functions | Pending Verification |
| 2.6 Recovery Engine (budget 3 min, stop rules, revalidation) | `smart/Recovery.ps1`, `Run-Auto.ps1`, `lib/Mac1.ps1`, `app-config.json` | 2 simulated; runner load A and B | Pending Verification |
| 2.7 Reporting (classes, case view, Finish, HTML 8b, PDF 4b) | `smart/Intel.ps1`, `app.js`, `WordReport.ps1`, `server.ps1` | 7 browser tests; PDF checked | Pending Verification (records of a real run) |

Design changes made while implementing:

1. The mode A database probe of 4.4.2 was **not** added. The user's rule "do not change SQL queries or database behavior" wins, so probes use the screen in both modes.
2. The Invoke pattern trial of 4.3 point 3 is not needed. MAUI buttons ignore it (memory note of 12/11), so the mouse stays.
3. The `Confirm-RRDialog` defaults (8.2.5) were not changed. `Remove-RRCartLine` relies on them, and its dialog was not seen on MAC1; this is an open item.
4. The wrong-branch reaction is a pause, as in 12.3.
5. Record classes were added: Verified, Exploratory Observation, Unexpected Behavior, Potential Risk, Not Verified. The tool never produces Confirmed Defect.
