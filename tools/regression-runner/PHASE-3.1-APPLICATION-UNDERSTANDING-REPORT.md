# Phase 3.1: Application Understanding Engine, Report

| Item | Value |
|---|---|
| Date | 2026-12-19 |
| Status | Implemented. Verified on saved and live MAC1 screens (read only); waiting for review |
| Files | `app/auto/smart/Understand.ps1` (new), `app/data/screen-catalog.json` (new) |
| Combined report | `PHASE-3-COMBINED-IMPLEMENTATION-REPORT.md` |

## 1. What it does

`Get-RRAppState` turns one UI Automation read of MAC1 into a structured state. It only reads: it never clicks or types.

| No | Requirement | Implementation |
|---|---|---|
| 1 | Active MAC1 window and current screen | `window`: running, responding, foreground, minimised. `screen`: the id from `screen-catalog.json`, its confidence (High for a screen verified on 1.2.602, Medium for one that is not), the evidence that matched, and the overlay (the menu) |
| 2 | Visible elements | `elements`: buttons (name, group, forbidden flag), fields (name, value), dashboard tabs, filter chips with their counts, cards (for example "In Stock / 364 Items"), and the grid (the catalog columns found, and the rows with each cell in its column) |
| 3 | Messages and notifications | `dialogs` and `messages`: the Phase 2 structural detection and classes (success, info, error, validation, confirmation and others), with their buttons and groups |
| 4 | Application states | `state`: Idle, Loading (busy indicator), Blocked (a dialog in front), Unexpected (unknown screen), NotResponding, Closed |
| 5 | Expected against actual screen | `Compare-RRScreen`: the expected and actual screen, and the signature parts that are missing |
| 6 | Reuse of learned knowledge | The catalog is built from earlier work: UI dumps of 17 to 19/12, the live Inventory screen, the Sales screenshot of 25/11, test cases TC-POS-0xx, and code facts. Screens seen on this PC are saved in `%LOCALAPPDATA%\MAC1RegressionRunner\learned-screens.json` (fingerprint, labels, build). A screen the catalog does not know but whose fingerprint was learned is named Medium |
| 7 | Structured state for the other engines | The same state object goes to the decision engine (3.3) and the exploration engine (3.2); `ConvertTo-RRStateSummary` is used for the logs |

## 2. Screen catalog

| Screen | Signature | Verified on 1.2.602 |
|---|---|---|
| Dashboard.Overview | "Executive Summary" and the dashboard tabs | Yes (dumps of 18 and 19/12) |
| Dashboard.Inventory | "Stock Value", "Filters", "All (n)" and the tabs | Yes (live read of 19/12 19:40) |
| Dashboard.Sales | "Total Sales Amount" or "Invoices (n)" and the tabs | **No** (from the screenshot of 25/11 only) |
| Dashboard.WOinfo, Dashboard.Cash | Test case texts only | **No** |
| Menu, SignIn, CompanyChoice, WorkOrder, Payment, VehiclesList, About | From the code and the dumps | Yes |

## 3. Tests

| Test | Kind | Result |
|---|---|---|
| U31-01 to U31-03: live Inventory screen: screen, 5 chips, 4 cards, 7 columns, 5 rows, cells in their columns | Real screen (read live 19/12) | Passed |
| U31-04: 6 saved screens (Overview with menu, work order, payment, Server Error box, open work order box, Overview) | Real screens (saved dumps) | Passed 6 of 6 |
| U31-05: message read and classified (Server Error, High) | Real screen | Passed |
| U31-06: expected Sales, actual Inventory: mismatch with the reason | Real screen | Passed |
| U31-07: Payment button forbidden on the work order screen | Real screen | Passed |
| U31-08 to U31-10: loading state, unknown screen, a learned screen reused | Simulated | Passed |
| Live state at 20:5x on 19/12: Dashboard.Inventory (High), Idle, 5 chips, 5 rows, foreground unchanged (VS Code stayed in front), 1.4 s | **Live MAC1, read only** | Passed (`test-evidence/phase3/T-3.1_live_state.txt`) |

## 4. Limitations

1. The Sales, WO info and Cash tabs were never read through UI Automation on 1.2.602, so their signatures are not verified. A state on those screens has Medium confidence, and the decision engine reports its checks as Not Verified.
2. Busy indicators of MAC1 are not known. The names used ("ProgressBar", "Loading", "Please wait") are assumptions.
3. The grid reader works on the visible rows only. MAC1 lists show only the rows on screen.
4. A read takes about 0.7 to 1.4 s.
