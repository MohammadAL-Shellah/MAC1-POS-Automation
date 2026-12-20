# Phase 3.2: Autonomous Exploration Engine, Report

| Item | Value |
|---|---|
| Date | 2026-12-19 |
| Status | Implemented and tested on a **simulated** MAC1. **Not run on live MAC1** (Pending Verification); waiting for review |
| Files | `app/auto/smart/Explore.ps1` (new), `app/auto/Explore-Run.ps1` (new), `app/data/screen-catalog.json` (actions), `app/server.ps1` (`/api/explore/start`, `/api/explore/result`), `app/web/app.js` (button and results) |

## 1. What it does

| No | Requirement | Implementation |
|---|---|---|
| 1 | Discover functionality from the current screen | Understanding (3.1) names the screen; the catalog gives its approved actions |
| 2 | Available actions and navigation paths | Overview → Inventory and Sales through the tabs; Inventory: 5 filters and the search field; Sales: 4 periods and 3 lists; the menu |
| 3 | Scenarios beyond the test cases | Search with special characters, 256 characters, Arabic text, and spaces around the item number. They are marked "beyond the cases"; the others name their cases (TC-POS-037, 038, 048, 064, 066) |
| 4 | Fields, filters, lists, navigation | All filters of Inventory and Sales, the search field, the tabs |
| 5 | Edge cases and validation gaps | The inputs of item 3; a value that does not exist |
| 6 | Unexpected behaviour | Each action is followed by the checks and findings of the decision engine (3.3) |
| 7 | Record every action with evidence | `auto/explore.json` (each scenario: decision, reason, checks, findings, before and after screenshots, way back, time) and the Execution Intelligence Log |
| 8 | No needless repetition | Scenarios explored on this build on this PC are skipped (`explored.json`, Machine layer); `-Force` repeats them |
| 9 | Boundaries; stop when unsafe or unclear | Only catalog actions of kind navigation, filter, input or read. Business and forbidden controls are refused. At most 40 actions in 600 s. The session stops on a stop decision or after 3 actions in a row that cannot run; it stays on the screens of the catalog |

**Inputs are never invented as data.** The item number and the word come from the first row on the screen. A scenario whose value is not on the screen is skipped with that reason.

## 2. How it runs

1. **Start:** the page offers "Explore MAC1 (safe)" on the automatic panel. It asks first and explains the limits.
2. **Runner:** `Explore-Run.ps1` starts in its own process and sets the no-database switch, in mode A as well.
3. **MAC1:** it needs MAC1 to be open already, and does not start it.
4. **Session:** it proves the session with the Phase 2 Session Manager. A wrong branch pauses it, with Resume.
5. **Steps:** it uses the existing click and idle guards: it pauses when the PC is used, and Stop ends it.
6. **End:** it goes back to the dashboard.

## 3. Tests

| Test | Kind | Result |
|---|---|---|
| E32-01: session over three screens, 19 actions | Simulated MAC1 (real Inventory screen, synthetic Overview and Sales) | Passed |
| E32-02, E32-03: inputs from the screen or the catalog, 4 scenarios beyond the cases | Simulated | Passed |
| E32-04: only catalog targets clicked (37 clicks, all tabs, filters and the search field) | Simulated | Passed |
| E32-05: screenshots before and after and a way back for every action | Simulated | Passed |
| E32-06: the same build again: all 19 skipped as already explored | Simulated | Passed (after a fix, see 4) |
| E32-07: action limit stops the session | Simulated | Passed |
| U3-01, U3-02: the button exists; it asks first; Cancel starts nothing | Browser | Passed |
| U3-06, U3-07: start refused without a mode; result route | Browser | Passed |
| A session on live MAC1 | Live | **Pending Verification** (it clicks MAC1; the PC was in use) |

## 4. Fixed during the work

The memory files of the PC (explored and findings) were read as one nested item on Windows PowerShell 5, so nothing was remembered. E32-06 and D33-07 found it. The reading was fixed in the engines.

## 6. Cross-tab tour (added 2026-12-19, at the user's request)

The dashboard tabs are linked: a sale, a work order or a stock move shows on several tabs at once. The session now starts and ends with a tour of all five tabs.

| No | Item | Implementation |
|---|---|---|
| 1 | Tabs | Overview, Sales, WO info, Cash, Inventory: one click on each tab (global catalog actions `tab-*`), each with the pre-decision check |
| 2 | Figures read | 21 figures defined in `qa-rules.json` (`crossTab.figures`), all read on live MAC1 1.2.602 on 2026-12-19 |
| 3 | Rules | X-INV-COUNTS (TC-POS-072), X-INV-VALUE (TC-POS-029, 062), X-DAILY-SALES (TC-POS-077), X-REGISTER (TC-POS-061), X-WO-TOTAL (heuristic), X-STABLE (observation) |
| 4 | Decision | The first tour only stores its checks. The last tour decides: a difference seen in both tours is reproduced. Confirmed Defect needs a requirement rule and two verified tabs. A figure that cannot be read is Not Verified, never compared |
| 5 | Evidence | A screenshot of each tab per tour, the figures, and an intel record per tab; tour tables on the Finish card, HTML 8c and PDF 4c |
| 6 | Safety | Tab clicks only. No database connection. The figures are read, never typed or changed |

Tests (simulated MAC1, Overview, WO info, Cash and Sales screens built from the catalog labels):

| Test | Result |
|---|---|
| X33-01, X33-02: five tabs reached, figures read on every tab | Passed |
| X33-03: consistent tabs give no cross-tab finding (32 checks) | Passed |
| X33-04: Overview "4 Low stock" against Inventory Low Stock 3 in both tours: Confirmed Defect (TC-POS-072) | Passed |
| X33-05: Sales total differs, Sales tab not verified: Not Verified | Passed |
| X33-06: WO total differs (heuristic): Unexpected Behavior | Passed |
| X33-07: Cash figure not readable: Not Verified, not compared | Passed |
| X33-08: a figure changes between the tours: Exploratory Observation | Passed |
| X33-09, X33-10: WO info and Cash marked not verified; clicks only on the five tabs | Passed |
| U3-09, U3-10: tour tables on the Finish card and in HTML 8c | Passed |
| A tour on live MAC1 1.2.602 (2026-12-19, user approved, tab clicks only) | **Passed**: five tabs reached, 21 figures read, 11 cross-tab checks passed (`test-evidence/phase3/live_tour/FINAL_live_tour.txt`) |

Live tour result (2026-12-19, QA - Company, Alshellah, build 1.2.602, Mode B, no database connection):

| Check | Overview | Other tab | Result |
|---|---|---|---|
| X-INV-COUNTS: items, Low, Out, Negative | 402, 2, 35, 1 | Inventory 402, 2, 35, 1 | Passed |
| X-INV-VALUE | 693,694.37 | Inventory Stock Value 693,694.37 | Passed |
| X-DAILY-SALES (incl. and excl. VAT) | 0.00, 0.00 | Sales 0.00, 0.00; Overview KPI 0.00 | Passed (no sale that day, weak check) |
| X-REGISTER: Opening and Expected Cash | 0.00, 15,472.50 | Cash 0.00, 15,472.50 | Passed |
| X-WO-TOTAL | 0 | WO info Total WOs 0 | Passed (no WO that day, weak check) |

Found and fixed during the live tour (both never seen before on real MAC1):

| No | Problem | Cause | Fix |
|---|---|---|---|
| 1 | The tool did not see the dashboard and pressed Esc | `Test-RRDashboardShell` (Mac1Screens.ps1) looked for the tabs above y 240; on 1.2.602 maximised they sit at y 248 | Limit 360, the same as Understand.ps1 and the catalog |
| 2 | The full session check failed: "no Log out entry" | Phase 2 assumed a Log out entry in the menu; the real menu of 1.2.602 has none (read live: Quick Access with Open Day, Close Day, Workorder, then Operations to System & Devices) | The signed-in proof is the menu content: close button, Quick Access and its entries; Log out still counts. New test T23-07b from the real menu |

Catalog and rules updated from the live screens: WO info and Cash signatures verified (the Cash signature now also matches "Current Cash Register" and "Total Net Payment Received", the real labels); the five Sales, WO info and Cash figures verified. Sales stays **not verified** as a screen: no grid rows were seen (no invoice that day); its grid header was read live and shows every column except ZATCA Rejection Reason (known finding POS-D01).

## 5. Limitations

1. The Sales actions were tested on a synthetic screen only. The Sales signature is not verified on 1.2.602.
2. The Inventory "Filters" panel, the date pickers, Hide Data and export are **not** explored. The WO info and Cash tabs are visited by the cross-tab tour (section 6) and their figures are read, but nothing inside them is clicked. They are not in the catalog, because their behaviour or safety is not known (POS-D08 date picker; export opens a share window).
3. It is not known yet whether the search on MAC1 filters while typing, or needs Enter. The engine types and reads after 1.5 s.
4. It works on the dashboard screens only. Work order and payment screens are never explored: they lead to business actions.
