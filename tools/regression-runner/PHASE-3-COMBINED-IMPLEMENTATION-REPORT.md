# MAC1 Regression Runner: Phase 3 (3.1, 3.2, 3.3) Combined Implementation Report

| Item | Value |
|---|---|
| Date | 2026-12-19 |
| MAC1 | 1.2.602, QA environment, QA - Company, branch Alshellah |
| Status | **Implemented and tested.** Exploration not run on live MAC1 (Pending Verification). Waiting for review. Phase 3.4 not started, no ZIP built, nothing distributed |
| Detailed reports | `PHASE-3.1-APPLICATION-UNDERSTANDING-REPORT.md`, `PHASE-3.2-AUTONOMOUS-EXPLORATION-REPORT.md`, `PHASE-3.3-INTELLIGENT-QA-DECISION-REPORT.md` |

Test kinds: **Automated** (code checks), **Simulated** (stand-in MAC1 built from real screens, stand-in clicks), **Real screen** (saved or live MAC1 UI Automation reads, no click), **Live MAC1** (on the running app), **Pending Verification**.

---

## 1. Implemented capabilities

1. **Application Understanding (3.1):** a structured state of MAC1 from one screen read. It holds:
   - The window, and the screen from a catalog of 14 screens, with confidence and evidence.
   - The overlay, the dialogs and classified messages.
   - The state: Idle, Loading, Blocked, Unexpected, NotResponding or Closed.
   - Buttons with their group and forbidden flag, fields, tabs, filter counts and cards.
   - The grid, with columns and rows read into their columns.
   - The expected against the actual screen, and learned screens on this PC.
2. **Autonomous Exploration (3.2):** a safe exploration session. It covers the dashboard tabs, the Inventory filters and search (7 inputs, 4 of them beyond the test cases), the Sales periods and lists, and the menu.
   - Each action gets a decision, screenshots before and after, checks, findings and its way back.
   - Nothing is repeated on the same build.
   - It is bounded to 40 actions and 600 s.
   - It starts from the page.
3. **Intelligent QA Decisions (3.3):**
   - **Before an action:** continue, wait, recover, skip or stop.
   - **After an action:** 11 rules, each with its written source (TC-POS-043, 048, 049, 064, 065, 066, or a named consistency).
   - **Classes:** Confirmed Defect (requirement only, High, reproduced, verified screen), Unexpected Behavior, Not Verified, Potential Risk, Exploratory Observation.
   - **No duplicates:** known findings (POS-D01 and others) and earlier findings on this PC are not reported again.

## 2. Architecture and integration

```
Explore MAC1 (safe) on the page  -->  server /api/explore/start  -->  Explore-Run.ps1 (own process, no database)
   Session Manager (Phase 2): proves company and branch; a wrong branch pauses with Resume
   loop over catalog screens and their scenarios:
      Understand.ps1  Get-RRAppState  ............  state before
      Decide.ps1      Get-RRPreDecision ...........  continue | wait | recover | skip | stop
      Explore.ps1     the catalog action (click or type through the existing click, idle and focus guards)
      Understand.ps1  Get-RRAppState  ............  state after (and a second read when a check fails)
      Decide.ps1      Get-RRChecks, Get-RRFinding, Get-RRPostDecision
      Intel.ps1       record + screenshots (Execution Intelligence Log), explore.json
      Explore.ps1     the way back (filter All, search emptied, tab back)
   --> auto/explore.json, auto/intel.jsonl  -->  page Finish card, HTML report 8c, PDF report 4c
```

### 2.1 Integration with the existing tool

| Part | How it is reused |
|---|---|
| Phase 2 engines | Dialog detection, message rules, button groups, Session Manager, quiet screenshots, the Execution Intelligence Log |
| Phase 1 | Settings layers (the new memory files `learned-screens.json`, `explored.json` and `findings.json` live in the Machine layer) and the mode of the run |
| Runner protocol | The exploration writes the same `status.json` as the automatic runs. The page polls it, the server refuses a second start, and Stop works |
| Automatic cases | The test cases and their execution path are unchanged. The exploration is a separate, explicit action |

## 3. Files changed

| File | Change |
|---|---|
| `app/auto/smart/Understand.ps1` (new) | 3.1 engine |
| `app/auto/smart/Decide.ps1` (new) | 3.3 engine |
| `app/auto/smart/Explore.ps1` (new) | 3.2 engine |
| `app/auto/Explore-Run.ps1` (new) | Exploration runner (no database switch, session check, status) |
| `app/data/screen-catalog.json` (new) | Screens, signatures, sources, approved actions, inputs |
| `app/data/qa-rules.json` (new) | Rules with sources, known findings, forbidden names |
| `app/auto/smart/Intel.ps1` | Class of exploration records (the only records that can be Confirmed Defect) |
| `app/server.ps1` | `POST /api/explore/start`, `GET /api/explore/result` |
| `app/web/app.js` | Explore button and confirmation; Finish card; HTML report section 8c |
| `app/lib/WordReport.ps1` | PDF report section 4c |
| `README.md` | Safe exploration section; `auto/explore.json` |

Not changed: test case definitions (`cases.json`), automation flows (`Cases.ps1`, `Cases2.ps1`, `Mac1Flows.ps1`, `Mac1Flows2.ps1`), SQL queries (`checks.json`), database code (`Db.ps1`), Phase 1 and 2 safety guards, settings decisions. No new dependency: PowerShell 5.1, UI Automation, Windows OCR and Edge, all as before.

## 4. Automated and simulated test results

Evidence: `test-evidence/phase3/` (`FINAL_*.txt`, `T-3_*.json`, `T-3_*.png`, `T-3_pdf_with_exploration.pdf`, fixtures).

| Suite | Kind | Result |
|---|---|---|
| Phase 3 engine tests (U31, E32, D33, S33, X33 cross-tab) | Real screen, simulated and automated | **Passed 51 of 51** (`FINAL_P3.txt`) |
| Phase 3 page and reports (U3-01 to U3-10) | Browser (exploration not started) | **Passed 10 of 10** (`T-3_ui-tests.json`) |
| Live MAC1 understanding of the current screen | Live, read only | **Passed** (`T-3.1_live_state.txt`) |

During the work, failures were found and fixed:

| Failure | Cause | Fix |
|---|---|---|
| Inventory not recognised | An absent signature part (`anyId`) counted as missing (`@($null).Count = 1` on PowerShell 5) | Signature parts are checked only when present |
| Grid empty | `Measure-Object` cannot read ordered dictionaries | Objects used |
| Memory files not remembered (E32-06, D33-07) | A JSON array read as one item on PowerShell 5 | Reading fixed |
| Test-script errors | Case-insensitive variable names (`$T` and `$t`), and the automatic variable `$Input` | Test variables renamed, and the parameter renamed in the engine |

## 5. Existing regression test results (run after Phase 3)

| Suite | Result |
|---|---|
| Phase 2 step 2.1 | Passed 16 of 16 |
| Phase 2 step 2.2 | Passed 20 of 20 |
| Phase 2 steps 2.3 to 2.6 | Passed 38 of 38 (new T23-07b: the real 1.2.602 menu) |
| Phase 2 guards on the real functions | 9 of 9 installed, originals unchanged |
| Phase 2 quiet screenshot (live MAC1, read only) | Foreground unchanged (run before the cross-tab change; not rerun, it reads live MAC1) |
| Phase 2 page and reports | Passed 7 of 7 |
| Phase 1 configuration | Passed 36 of 36 |
| Phase 1 page (modes, settings, reports, old run) | Passed 18 of 18 |
| The automatic runner loads in mode A and mode B | Passed |

No regression found.

## 6. Evidence and screenshots

| File | What it shows |
|---|---|
| `fixtures/live_20261219_inventory_menu.json` and `.png` | Live MAC1 Inventory screen, read without focus |
| `T-3.1_live_state.txt` | Live state |
| `T-3_simulated_explore_consistent.json` | Simulated session with a consistent MAC1 |
| `T-3_simulated_explore_with_defects.json` | Simulated session with injected defects |
| `T-3_simulated_intel.jsonl` | Simulated records |
| `T-3_simulated_crosstab_lowstock.json` | Cross-tab tours with an injected Low stock difference (Confirmed Defect) |
| `T-3_simulated_crosstab_findings.json` | Cross-tab tours with Sales, WO, Cash and stability differences |
| `T-3_ui_finish_exploration.png` | Finish card |
| `T-3_pdf_with_exploration.pdf` | PDF with section 4c |

## 7. Features tested only through simulation

1. The exploration session as a whole: navigation, filters, search inputs, the way back, the limits, skipping on the same build.
2. Every rule check after a real click: filter rows, search match and no-match, filter sum, card against filter, Sales sums and columns.
3. Confirmed Defect, Unexpected Behavior and Not Verified on findings, and duplicate detection across runs.
4. All Sales behaviour. The Sales screen was built from the screenshot of 25/11.
5. The cross-tab tour of the five dashboard tabs and its checks (PHASE-3.2 report, section 6).

## 8. Features verified against real MAC1

1. **Screen recognition and element reading on real screens:** the Inventory screen read live on 19/12, with chips, cards, grid columns and rows, cells and the search field. Six screens saved on 17 to 19/12: Overview with the menu, work order, payment, Server Error, the open work order box, and Overview.
2. **Message reading and classification** on real dialogs (saved).
3. **Live, read-only state** of the current MAC1 screen without bringing MAC1 to the front.
4. **Cross-tab tour on live MAC1** (2026-12-19, user approved, tab clicks only): five tabs reached, 21 figures read, 11 checks passed. Two navigation problems found and fixed (PHASE-3.2 report, section 6). Evidence `test-evidence/phase3/live_tour/`.
4. **Not verified live:** any exploration click on MAC1, the rules after a real action, Sales on 1.2.602, and the exploration runner start on MAC1.

## 9. Known limitations

1. **Scope:** exploration covers the dashboard only (Overview, Inventory, Sales, the menu). WO info, Cash, the Filters panel, date pickers, export and Hide Data are not explored, because their behaviour or safety is not known. Work order and payment screens are never explored.
2. **Unverified screens:** the Sales, WO info and Cash screens are not verified on 1.2.602, so their checks are Not Verified until a live read confirms them.
3. **Confirmed Defect is narrow:** it comes only from the written rules. The INV-CHIP-ROWS rule can be Confirmed only for "In Stock", the one status label verified.
4. **Known findings:** their DevOps status was not re-checked.
5. **Busy indicators:** the names are assumptions.
6. **Search:** behaviour while typing, or with Enter, is not confirmed.
7. **No AI model:** the advisor hook stays empty, and safety decisions are rules only.
8. **Live start:** the exploration needs MAC1 open on the dashboard and a free PC. It brings MAC1 to the front to click, as the automatic cases do.

## 10. Remaining risks and recommended next steps

| No | Risk | Level | Next step |
|---|---|---|---|
| 10.1 | The exploration has never clicked real MAC1 | High until done | One live session on a free PC at 1920 x 1080, 100 percent: press Explore MAC1 (safe), then read the Finish card and the screenshots |
| 10.2 | The Sales screen signature on 1.2.602 is unknown | Medium | The first live session reads it: confirm or correct `screen-catalog.json`, then mark it verified |
| 10.3 | A rule misreads a real screen and reports a false Confirmed Defect | Medium | Every Confirmed Defect needs a second read and stays a draft; review the first live findings by hand |
| 10.4 | Search behaviour (live filter or Enter) | Low | Seen in the first live session |
| 10.5 | Phase 1 and 2 Pending Verification items (full runs A and B) | High for a team release | Still deferred by the user |

**Readiness:** ready for review. Not ready for team use until 10.1 and 10.2 are done on live MAC1. Phase 3.4 was not started.
