# US-432 myShop POS Closing Day: Test Cases

| Item | Value |
|---|---|
| Target | MAC One desktop, QA - Company, branch Alshellah |
| Azure DevOps | Plan 1882, requirement suite 2398, 105 cases (2399 to 2464 and 3144 to 3182), all in state Design. Test Run 92 (2026-12-23, build 1.2.610): TC-CD-001 and 003 Passed, 002 Needs Investigation; 102 not executed yet |
| Screens | Labels checked on build 1.2.610 (950), 2026-12-22. Expected result only on the last step |
| SQL file | [US-432-Closing-Day.sql](../../QA-Database-Reference/Database-Queries/US-432-Closing-Day.sql), run in SSMS |
| Story review | [US-432_Story_Review_2026-12-22.md](US-432_Story_Review_2026-12-22.md) |
| Open questions | Q nn = dashboard question e-20261207-0nn; other questions carry the full entry number |
| Every transaction case | UI and DB evidence, stock chain check and Executive Summary check |

## Screens on build 1.2.610 (2026-12-22)

| # | Screen | Observed |
|---|---|---|
| 1 | Sign in to close the day | Side panel with Username, Password, Cancel, Sign In; no offline text while online |
| 2 | Opened Working Days | Badge with the number of open days, Search by opened by, Filters (date range), columns Date, Opened By, Holding Vouchers, Completed; only the oldest day can be opened |
| 3 | 1 Holding Vouchers | Columns Transaction, Customer · plate, Items, Value, Date; Back, Next. Seen only with no pending voucher |
| 4 | 2 Counted Payment | System amount with copy icon, Counted, Variance (red, green, Match), keypad, Denominations, Open Cash Drawer; methods without vouchers folded; no No. of Vouchers column |
| 5 | 3 Cash Deposit | Total Counted Cash, Left in Drawer, Cash to Deposit; the last button is Close Day (Lock Day on 1.2.566) |
| 6 | Seen on 2026-12-23 | Void, Complete and Keep buttons, Lock panel ('Lock <day>?' with its own Close Day button, not in the story), Summary Z-Report, reopen message. Open Day form: still to be seen on a new day |

## Case list

| ID | DevOps | Title | Story section | Category | Open question |
|---|---|---|---|---|---|
| **A. Access and login** | | | | | |
| TC-CD-001 | 2399 | Open Close Day with the Close Working Day permission | 1, 1.1.1 | Positive | Q 010 |
| TC-CD-002 | 2400 | Block a user without the permission | 1.1.2 | Negative / Permission | Q 010 |
| TC-CD-003 | 2401 | Sign in to Close Day with the MAC1 user name and password | 2, 2.1 | Positive |  |
| TC-CD-004 | 2402 | Reject empty sign-in fields and Cancel (wrong password with usernot only) | 2 | Negative / Cancel |  |
| TC-CD-005 | 2403 | Offline mode asks for the credentials and accepts the valid ones | 2.2 | Alternative / Failure |  |
| TC-CD-006 | 2404 | Offline mode rejects empty or wrong credentials | 2.2 | Negative |  |
| TC-CD-007 | 2405 | Admin user is not asked for an extra PIN (bugs 1452, 1733) | 1.1.1 | Regression retest |  |
| **B. Open days list** | | | | | |
| TC-CD-008 | 2406 | List all open days of the branch, oldest first | 3, 3.1, 4.1 | Positive |  |
| TC-CD-009 | 2407 | Days of other branches are not listed (bug 1314) | 3 | Negative / Data |  |
| TC-CD-010 | 2408 | Days must be closed in order | 4 | Negative / State |  |
| TC-CD-011 | 2409 | Back from a selected day keeps the list and stays in Close Day (bugs 1192, 1198) | 4 | Regression retest |  |
| TC-CD-105 | 3182 | Search and filter the open days | 3 (new design, Task 3048) | Positive / Negative |  |
| **C. Holding Vouchers** | | | | | |
| TC-CD-012 | 2410 | Pending vouchers show all details | 1.1, 1.2 | Positive / Data |  |
| TC-CD-013 | 2411 | Day without pending vouchers | 1.6 | Alternative |  |
| TC-CD-014 | 2412 | Void a single voucher, answer Yes | 1.3.2, 1.5.1 | Positive | Q 010 |
| TC-CD-015 | 2413 | Void cancelled with No | 1.5.1 | Negative / Cancel |  |
| TC-CD-016 | 2414 | Void several and all vouchers | 1.3.3 | Positive | Q 010 |
| TC-CD-017 | 2415 | Void blocked for a user without void rights | 1.4.2 | Negative / Permission | Q 010 |
| TC-CD-018 | 2416 | Complete a single voucher, answer Yes | 1.3.4, 1.5.2 | Positive / Integration |  |
| TC-CD-019 | 2417 | Complete several vouchers (bug 1283) | 1.3.4 | Regression retest |  |
| TC-CD-020 | 2418 | Keep hidden when the setting is No | 1.3.5, 1.4.1 | Negative / Setting |  |
| TC-CD-021 | 2419 | Keep a single voucher to the next day | 1.3.5, 1.3.7.1, 1.5.3 | Positive / Integration |  |
| TC-CD-022 | 2420 | Keep several vouchers | 1.3.6 | Positive |  |
| TC-CD-023 | 2421 | Keep with access code | 1.4.1 | Alternative / Negative |  |
| TC-CD-024 | 2422 | Kept WO is seen and completed on the next day | 1.3.7.2 | Integration |  |
| **D. Counted Payment** | | | | | |
| TC-CD-025 | 2423 | All payment types in system order | 2, 2.1 | Positive |  |
| TC-CD-026 | 2424 | Count cash with the calculator | 2.2.1-2.2.3 | Positive | Q 015 |
| TC-CD-027 | 2425 | Enter the total directly | 2.2.4 | Alternative |  |
| TC-CD-028 | 2426 | Invalid counted values | 2.2 | Negative / Boundary | Q 016 |
| TC-CD-029 | 2427 | Counted on a method with zero calculated (bug 1194) | 2.2 | Regression retest |  |
| TC-CD-030 | 2428 | HideNetCash = No shows System amount and Variance | 2.3 | Setting |  |
| TC-CD-031 | 2429 | HideNetCash = Yes hides System amount and Variance | 2.4 | Setting |  |
| **E. Counted Payment: System amount and Variance (story Payment Details)** | | | | | |
| TC-CD-032 | 2430 | Net Cash, Counted and voucher count per payment type | 3.1-3.3, 3.5 | Positive / Data |  |
| TC-CD-033 | 2431 | Deficit shown in red | 3.4, 3.4.2 | Positive / UI | Q 006 |
| TC-CD-034 | 2432 | Cash-over shown in green | 3.4.3 | Positive / UI | Q 006 |
| TC-CD-035 | 2433 | No variance shows Match | 3.4.4 | Boundary |  |
| TC-CD-036 | 2434 | Copy icon copies System amount into Counted (story Default value) | 3.6 | Positive / Permission |  |
| TC-CD-037 | 2435 | Counted locked without Edit Net Amount Value | 3.3.1 | Negative / Permission |  |
| **F. Cash Deposit** | | | | | |
| TC-CD-038 | 2436 | Total Cash and default deposit | 4.1-4.3 | Positive |  |
| TC-CD-039 | 2437 | Leave cash in the drawer | 4.2.2, 4.3 | Positive | Q 011 |
| TC-CD-040 | 2438 | Clear Left in Drawer recalculates the deposit (bugs 1774, 1775) | 4.3 | Regression retest |  |
| TC-CD-041 | 2439 | Left in Drawer greater than Total, negative, or equal to Total | 4.2, 4.3 | Negative / Boundary | Q 007 |
| TC-CD-042 | 2440 | Confirm without a Left value | 4.2.3 | Alternative |  |
| **G. Closing Report and close** | | | | | |
| TC-CD-043 | 2441 | Z-Report shows all fields | 5.1 | Positive / Data |  |
| TC-CD-044 | 2442 | Variance hidden when the system value is hidden | 5.1.15 | Setting |  |
| TC-CD-045 | 2443 | Add a note and confirm the close | 5.2, 5.3, 5.6 | Positive / Data |  |
| TC-CD-046 | 2444 | Print the Z-Report after confirming (bug 1311) | 5.3.1 | Integration |  |
| TC-CD-047 | 2445 | Expected Cash Balance before closing includes all open days | 5.4, 4.2.2 | Integration / Data | Q 020 |
| TC-CD-048 | 2446 | Closing the oldest day updates Expected Cash Balance | 5.4, 4.2.2, 4.3 | Integration | Q 020 |
| TC-CD-049 | 2447 | Close several old days in order and follow Expected Cash Balance | 4, 5.4 | Integration / State | Q 020 |
| TC-CD-050 | 2448 | No transaction on a closed day | 5.4, 5.4.1 | Negative / State | Q 008 |
| TC-CD-051 | 2449 | Next day login when the previous day is not closed (see 431 cases TC-CD-079 to 082) | 5.5 | State | Q 012 |
| TC-CD-052 | 2450 | Next opening balance equals Left in Drawer plus the default start balance | 4.2.2 | Integration |  |
| TC-CD-053 | 2451 | Leave midway: the day stays open | State / Cancel | Data integrity |  |
| TC-CD-054 | 2452 | Connection lost while confirming | Failure | Failure / Recovery |  |
| TC-CD-055 | 2453 | Close a day with zero values | Special case | Boundary | Q 007 |
| **H. Reopen and close again** | | | | | |
| TC-CD-056 | 2454 | Reopen a closed day when allowed | 6.1.4, 6.3 | Positive |  |
| TC-CD-057 | 2455 | Reopen cancelled with No | 6.1.4 | Negative / Cancel |  |
| TC-CD-058 | 2456 | Reopen blocked when the setting is No | 6.1.1 | Negative / Setting |  |
| TC-CD-059 | 2457 | Reopen with access code | 6.1.2 | Alternative |  |
| TC-CD-060 | 2458 | Close the reopened day again | 6, 6.2 | State / Integration |  |
| **I. Opening the drawer** | | | | | |
| TC-CD-061 | 2459 | Drawer reason is required, none preselected (bug 1313) | 7.1 | Positive / Negative |  |
| TC-CD-062 | 2460 | Each drawer reason with a note is logged | 7.1.1-7.1.5 | Positive / Data |  |
| TC-CD-063 | 2461 | Drawer blocked without Open Cash Drawer permission | 7 | Negative / Permission |  |
| **J. Reminder** | | | | | |
| TC-CD-064 | 2462 | Reminder popup and Close day button | 9.1.1, 9.2 | Positive | Q 012 |
| TC-CD-065 | 2463 | Reminder OK closes the popup | 9.2.2.2 | Alternative |  |
| TC-CD-066 | 2464 | No reminder when the setting is No | 9.1.2 | Negative / Setting |  |
| **K. Story changes since 2026-12-07 (log, actions, decimals, payment methods)** | | | | | |
| TC-CD-067 | 3144 | Close Day writes a close row in SalWorkingDayLog | Add log for all actions (rev 121), AC rev 127 | Positive / Data |  |
| TC-CD-068 | 3145 | Open Day writes an open row in SalWorkingDayLog | Add log for all actions, 431 Special History | Positive / Data |  |
| TC-CD-069 | 3146 | Reopen and close again leave a full log trail | 6.2, 6.3, Add log for all actions | State / Data | e-20261222-077 |
| TC-CD-070 | 3147 | Every Holding Voucher action is applied only after Close Day | 1.3, 1.5, bug 2473 | State / Data |  |
| TC-CD-071 | 3148 | Back after choosing an action warns and applies nothing | bug 2473 | Negative / Cancel |  |
| TC-CD-072 | 3149 | Counted and Variance show two decimals | 2.2, bug 2471, draft e-20261207-021 | Boundary / UI |  |
| TC-CD-073 | 3150 | Counted Payment after the Credit Card change (10/12) | 2.1, payment methods 2469 | Integration | e-20261210-003 (PM-9) |
| **L. Integration with Open Day (story 431)** | | | | | |
| TC-CD-074 | 3151 | Left in Drawer becomes Lift in drawer and the start balance of the next Open Day | 432 4.2.2; 431 4.2.1, 4.2.2, 4.3.1 | Integration |  |
| TC-CD-075 | 3152 | Left in Drawer 0: the next start balance is the default only | 431 4.2.1.1 | Boundary |  |
| TC-CD-076 | 3153 | DisplayLiftCashBalance = No hides Lift in drawer | 431 4.2.1 | Setting | e-20261222-080 |
| TC-CD-077 | 3154 | DisplayStartBalanceValue = No: start balance 0 and entered by the user | 431 4.2.2, 4.2.1.2 | Setting / Alternative |  |
| TC-CD-078 | 3155 | Start balance edit needs EditStartBalance (bug 1408) | 431 4.3.2, Permission EditStartBalance | Negative / Permission |  |
| TC-CD-079 | 3156 | Previous day not closed, user with Close Working Day: Close Day from Open Day | 431 3.2.3, 3.2.3.2 | Integration / Positive |  |
| TC-CD-080 | 3157 | Previous day not closed: continue without closing | 431 3.2.3.1, 3.2.1.2 | Alternative / State |  |
| TC-CD-081 | 3158 | MustCloseDayBeforeOpening = Yes forces closing first | 431 3.2.1.1; 432 5.5 | Setting / Negative |  |
| TC-CD-082 | 3159 | Previous day not closed, user without Close Working Day | 431 3.2.2, 3.2.2.1, 3.2.2.2 | Negative / Permission |  |
| TC-CD-083 | 3160 | Closing an old day while today is open does not change today's start balance | 431 rev 85 removed 4.3.3.2.1 | Integration / State | e-20261222-079 |
| TC-CD-084 | 3161 | Cancel the start balance screen: non-till mode | 431 4.4, 4.4.1, 4.4.2, 4.4.3 | Alternative / Negative | e-20261222-081 |
| TC-CD-085 | 3162 | Kept vouchers appear on the day opened next | 432 1.3.7.1, 1.3.7.2; 431 4 | Integration |  |
| TC-CD-086 | 3163 | Close today, reopen it, and Open Day is not asked again | 432 6.1.4; 431 1, 2 | State |  |
| **M. Effect of Close Day on other screens** | | | | | |
| TC-CD-087 | 3164 | No open day: Workorder is blocked | 432 5.4, 5.4.1; 431 comment | Negative / Integration | e-20261207-008, e-20261222-083 |
| TC-CD-088 | 3165 | No open day: payment of an existing WO and new invoice are blocked | 432 5.4 | Negative / Integration | e-20261207-008, e-20261222-083 |
| TC-CD-089 | 3166 | Return Invoice of an invoice from a closed day | 432 5.4; Return Invoice | Integration | e-20261222-083 |
| TC-CD-090 | 3167 | No open day: non-cash operations (purchase, stock adjustment, opening balance, cash deposit) | 432 5.4 | Negative / Integration | e-20261222-083 |
| TC-CD-091 | 3168 | Cash Deposit of a closed day | 432 4.3; Cash & Stock > Cash Deposit | Integration |  |
| TC-CD-092 | 3169 | Vouchers List after Void, Complete and Keep | 432 1.3, 1.3.7.1 | Integration |  |
| TC-CD-093 | 3170 | POS Dashboard after Close Day | 432 5.4; US-214 | Integration | e-20261222-001 |
| TC-CD-094 | 3171 | Stock after Void and Complete in Holding Vouchers | 432 1.1 (pending transactions that affect stock) | Integration / Data |  |
| TC-CD-095 | 3172 | Vehicle history after Complete and Void | 432 1.3.2, 1.3.4; Customers & Vehicles | Integration |  |
| TC-CD-096 | 3173 | End of Day report shows the Close Day values | US-1065 TC-RPT-001/002; draft e-20261222-005 | Integration |  |
| TC-CD-097 | 3174 | Daily Sales report after Complete and Keep | US-1065 TC-RPT-003/004 | Integration |  |
| TC-CD-098 | 3175 | Closed day reaches the Portal after Sync | 432 5.6; Sync | Integration |  |
| TC-CD-099 | 3176 | Close Day offline, then Sync | 432 2.2; Sync | Failure / Recovery |  |
| TC-CD-100 | 3177 | Log Out or Exit Company in the middle of Close Day | Data integrity | Failure / Cancel |  |
| TC-CD-101 | 3178 | Reminder appears on another screen and opens Close Day | 432 9.1.1, 9.2.2.1 | Integration |  |
| TC-CD-102 | 3179 | Role changes from Administration > Permissions reach Close Day | Permissions 8, 10, 13 (C4) | Integration / Permission |  |
| TC-CD-103 | 3180 | Close Day settings changed in the Portal reach MAC1 after Sync | 432 1.4, 10; settings C3 | Integration / Setting |  |
| TC-CD-104 | 3181 | Another user or terminal of the branch during Close Day | 432 3, 5.4 | Integration / State | e-20261222-082 |
| **Repeated close and reopen, story change of 2026-12-23** | | | | | |
| TC-CD-106 | 3304 | Reopen does not ask for the opening values again | 6.1.4 (rev 128) | Positive |  |
| TC-CD-107 | 3305 | Close and reopen the same day several times: one working day, one log row per action | 6.2; AC log | Positive / Repeated |  |
| TC-CD-108 | 3306 | Day totals stay right after several closes | 5; 6.1 | Data integrity |  |
| TC-CD-109 | 3307 | Second close after an exact count starts from Left in Drawer | 3; 6 | Positive / Calculation | e-20261223-007, 017 |
| TC-CD-110 | 3308 | Reopen after a close with cash over | 3; 6 | Negative / Calculation | e-20261223-018 |
| TC-CD-111 | 3309 | Reopen after a close with cash short | 3; 6 | Negative / Calculation | e-20261223-018 |
| TC-CD-112 | 3310 | Reopen and close again without any movement, after an exact count | 6 | Boundary |  |
| TC-CD-113 | 3311 | Payment method other than cash is counted once over two closes | 2; 6 | Data integrity | e-20261223-019 |
| TC-CD-114 | 3312 | Kept Work Order can be used after the reopen and is in the next close | 6; Holding 1.3 | Integration |  |
| TC-CD-115 | 3313 | Cash refund on a reopened day | 6; Return Invoice | Integration | e-20261223-020 |
| TC-CD-116 | 3314 | A negative counted amount cannot close the day | 4 | Negative / Validation |  |
| TC-CD-117 | 3315 | Close Day when no day is open | 3 | Negative |  |
| TC-CD-118 | 3316 | Expected Cash Balance after the last open day is closed | 5; Dashboard | Integration | e-20261223-016 |
| TC-CD-119 | 3317 | Reopen and second close by another user | 6.2 | Alternative / Permission |  |
| TC-CD-120 | 3318 | HideNumpadfromClosingDay = No (default) | 10.1.5 (rev 129) | Setting / Positive |  |
| TC-CD-121 | 3319 | HideNumpadfromClosingDay = Yes | 10.1.5 (rev 129) | Setting / Alternative |  |
| TC-CD-122 | 3320 | Reopen a closed day that is not today | 6.1 | State | e-20261223-021 |
| TC-CD-123 | not uploaded | Reopen is refused after the working day end time | 6.1.3 | Setting / Boundary | |
| TC-CD-124 | 3357 | New sale with an already counted payment method after the reopen | 2; 6 | Calculation / Data integrity | Answered: e-20261227-011 |

## Coverage matrix

| Story section | Cases | Status |
|---|---|---|
| 1 Permission | 001, 002 | Covered (permission name: Q 010) |
| 2 Login (PIN only, Q 017 answered), offline PIN | 003 to 007 | Covered; user name, password and badge Not Applicable (PIN is the only login) |
| 3, 4 Open days list and order | 008 to 011 | Covered |
| Holding 1.1, 1.2 Pending list and details | 012, 013 | Covered (invoices and WOs only) |
| Holding 1.3 to 1.5 Void, Complete, Keep, messages, settings | 014 to 024 | Covered |
| Counted Payment 2 | 025 to 031 | Covered; 028 depends on Q 016 |
| Payment Details 3 (inside Counted Payment) | 032 to 037 | Covered |
| Cash Deposit 4 | 038 to 042 | Covered; 041 depends on Q 007 |
| Closing Report 5 | 043 to 055 | Covered; 047 to 049 Expected Cash Balance across open days (user 2026-12-07) |
| 6 Reopen | 056 to 060 | Covered; "Allowed before the end of working time" Not Tested (option not in DB, Q 013) |
| 7 Drawer reasons | 061 to 063 | Covered |
| 9 Reminder | 064 to 066 | Covered; by-day reminder Not Tested until Q 012 |
| 10 Settings EODClosingType, Discrepancy, AutoCloseDay, MustCloseDayBeforeOpening | none | Not Tested: not in the story, waiting for Q 012 |
| Return Voucher, Transfer Voucher | none | Not Applicable: not implemented (Development field) |

## Coverage after the review

| Area | Cases | Status |
|---|---|---|
| 432 log for all actions (rev 121) | 067 to 069 | Covered |
| 432 AC tables (rev 127) | 067, 068 (SalWorkingDayLog) | SalWorkingDayPaymentCounted Not Tested: table missing (e-20261222-076) |
| Bugs 2471, 2473, 2474 | 072, 070, 071, 014, 018, 021 | Covered |
| Payment methods change (10/12) | 025, 073 | Covered, waits for PM-9 |
| 431 Lift in drawer and start balance | 052, 074 to 078 | Covered |
| 431 previous day not closed | 051, 079 to 082 | Covered |
| 431 non-till mode | 084 | Covered, screens wait for e-20261222-081 |
| Effect on other screens | 087 to 104 | Covered; 090 and 104 wait for e-20261222-083 and 082 |
| Phase II (US 2316) | none | Not Tested: moved to Phase II |

## Coverage after the change of 2026-12-23 (revisions 128 and 129)

| Area | Cases | Status |
|---|---|---|
| 6.1.4 Reopen without entering the opening values again | 106 | Covered |
| 6.2 Log over several closes and reopens | 107, 119, 069 | Covered; 119 needs a second user |
| Calculation over several closes | 108 to 113 | Covered; 110 and 111 wait for the rule (e-20261223-018) |
| Kept Work Order, refund, negative count on a reopened day | 114 to 116 | Covered |
| No open day | 117, 118, 050, 087 to 090 | Covered |
| 10.1.5 HideNumpadfromClosingDay | 120, 121 | Not Tested: no such setting in the QA database on 1.2.610 (D39) |
| Reopen a day that is not today | 122 | Not Tested: waits for e-20261223-021 |

## Cases

### A. Access and login

#### TC-CD-001 (2399): Open Close Day with the Close Working Day permission

Section 1, 1.1.1. Category Positive. DB check: No DB impact. Depends on Q 010.

Preconditions: QA user role has Close Working Day (permission 8).

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon, then Close Day under Quick Access. | The side panel 'Sign in to close the day' opens with 'Closing the day needs a user with close-day permission. Sign in with that user to continue.', Username, Password, Cancel and Sign In; no permission message appears. |

#### TC-CD-002 (2400): Block a user without the permission

Section 1.1.2. Category Negative / Permission. DB check: No DB impact. Depends on Q 010.

Preconditions: A second user whose role does not have Close Working Day.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. Log in with the second user. |  |
| 2 | Open the Menu and click Close Day. | The message 'Sorry, you have not a permission to open this screen.' appears and the screen does not open. |

#### TC-CD-003 (2401): Sign in to Close Day with the MAC1 user name and password

Section 2, 2.1. Category Positive. DB check: No DB impact.

Preconditions: QA user from .env (QA_USERNAME, QA_PASSWORD). MAC1 online.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon, then Close Day under Quick Access. |  |
| 3 | On 'Sign in to close the day' enter the QA Username and Password and click Sign In. | Close a Working Day opens on Opened Working Days with the list of open days. |

#### TC-CD-004 (2402): Reject empty sign-in fields and Cancel (wrong password with usernot only)

Section 2. Category Negative / Cancel. DB check: No DB impact.

Preconditions: User usernot for the wrong password (three failures lock m98 in MAC1 and the Portal). Run this case last.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon, then Close Day. |  |
| 3 | Click Sign In with both fields empty. |  |
| 4 | Enter usernot with a wrong password and click Sign In. |  |
| 5 | Click Cancel. | Empty fields and the wrong password are refused with a message and the list does not open; Cancel closes the dialog and returns to the previous screen. |

#### TC-CD-005 (2403): Offline mode asks for the credentials and accepts the valid ones

Section 2.2. Category Alternative / Failure. DB check: No DB impact until sync.

Preconditions: QA user from .env. Network cable or Wi-Fi off.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Disconnect the network. |  |
| 3 | Click the Menu icon, then Close Day. |  |
| 4 | Enter Username and Password on the side panel and click Sign In. | The offline text of story 2.2 is shown only while offline (while online on 1.2.610 the panel has no offline text) and the valid credentials open Opened Working Days. |

#### TC-CD-006 (2404): Offline mode rejects empty or wrong credentials

Section 2.2. Category Negative. DB check: No DB impact.

Preconditions: Network off. usernot for the wrong password; run last.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Disconnect the network. |  |
| 3 | Open Close Day. |  |
| 4 | Confirm empty fields, then usernot with a wrong password. | Both are refused and the list does not open. |

#### TC-CD-007 (2405): Admin user is not asked for an extra PIN (bugs 1452, 1733)

Section 1.1.1. Category Regression retest. DB check: No DB impact.

Preconditions: Admin user that has the permission.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. Log in as admin. |  |
| 2 | Open Close Day and log in. | After the normal sign-in no second PIN or access code is asked; the list of open days opens. |

### B. Open days list

#### TC-CD-008 (2406): List all open days of the branch, oldest first

Section 3, 3.1, 4.1. Category Positive. DB check: SalWorkingDay (query A9).

Preconditions: Branch Alshellah has open days (A9).

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon (top left), then Close Day under Quick Access; on the side panel 'Sign in to close the day' enter Username and Password (.env) and click Sign In. |  |
| 3 | Compare the list with query A9 for branch Alshellah. | Opened Working Days lists all open days of the branch, oldest first, with Date, Opened By, Holding Vouchers and Completed (counts as in query A9); the oldest day has the tag Close Day, the others a lock icon, and the badge shows the number of open days. The story asks for No. of transactions (4.1); on 1.2.610 it is split into Holding Vouchers and Completed. |

#### TC-CD-009 (2407): Days of other branches are not listed (bug 1314)

Section 3. Category Negative / Data. DB check: SalWorkingDay.BranchID.

Preconditions: Other branches have open days (A9).

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon (top left), then Close Day under Quick Access; on the side panel 'Sign in to close the day' enter Username and Password (.env) and click Sign In. |  |
| 3 | Look for day numbers of other branches (for example TO_12..., TO_5...). | Only days of branch Alshellah appear. |

#### TC-CD-010 (2408): Days must be closed in order

Section 4. Category Negative / State. DB check: SalWorkingDay.IsClosed.

Preconditions: At least two open days.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon (top left), then Close Day under Quick Access; on the side panel 'Sign in to close the day' enter Username and Password (.env) and click Sign In. |  |
| 3 | Click the lock icon of a newer day while an older day is still open. | The message 'Please close the working day of <oldest date> first.' appears and the newer day does not open (seen on 1.2.610 for 2026/11/16). |

#### TC-CD-011 (2409): Back from a selected day keeps the list and stays in Close Day (bugs 1192, 1198)

Section 4. Category Regression retest. DB check: No DB impact.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon (top left), then Close Day under Quick Access; on the side panel 'Sign in to close the day' enter Username and Password (.env) and click Sign In. |  |
| 3 | On Opened Working Days click the oldest day (tag Close Day, arrow on the right). |  |
| 4 | On Holding Vouchers click Back. |  |
| 5 | Go in again, reach Cash Deposit and click the back arrow (top left). | Back returns to Opened Working Days with the full list; the back arrow leaves Close Day without the company screen and the day stays open (bugs 1192, 1198). |

#### TC-CD-105 (3182): Search and filter the open days

Section 3 (new design, Task 3048). Category Positive / Negative. DB check: SalWorkingDay (A9).

Preconditions: Branch Alshellah has open days opened by m.alshellah and by Role User (2026-11-17).

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon (top left), then Close Day under Quick Access; on the side panel 'Sign in to close the day' enter Username and Password (.env) and click Sign In. |  |
| 3 | Type Role User in 'Search by opened by', then clear it. |  |
| 4 | Open Filters, set From 2026-12-01 and To 2026-12-22 and click Apply. |  |
| 5 | Open Filters and click Reset. | The search shows only the days opened by that user; the filter shows only days in the range, still oldest first; Reset shows all days again. The days badge and the rule to close the oldest day first do not change. |

### C. Holding Vouchers

#### TC-CD-012 (2410): Pending vouchers show all details

Section 1.1, 1.2. Category Positive / Data. DB check: SalInvoice, SalWorkOrder by WorkingDayID.

Preconditions: Oldest day has pending invoices and WOs with plate and contract.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon (top left), then Close Day under Quick Access; on the side panel 'Sign in to close the day' enter Username and Password (.env) and click Sign In. |  |
| 3 | On Opened Working Days click the oldest day (tag Close Day, arrow on the right). |  |
| 4 | On step 1 Holding Vouchers compare each row with SalInvoice and SalWorkOrder of that day. | Each pending invoice and WO shows the details of story 1.2 in the columns Transaction (number, type, by user), Customer · plate, Items, Value (not zero) and Date; Contract Number is shown when the document has one. Values match the database (bugs 1223, 1224, 1284). A detail that is not on the screen is a finding. |

#### TC-CD-013 (2411): Day without pending vouchers

Section 1.6. Category Alternative. DB check: No DB impact.

Preconditions: An open day with no pending documents.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon (top left), then Close Day under Quick Access; on the side panel 'Sign in to close the day' enter Username and Password (.env) and click Sign In. |  |
| 3 | Select that day. | Holding Vouchers shows 'There is no pending voucher' with Back and Next. |

#### TC-CD-014 (2412): Void a single voucher, answer Yes

Section 1.3.2, 1.5.1. Category Positive. DB check: Document status, stock (stock chain), Executive Summary. Depends on Q 010.

Preconditions: A pending WO on the day. Executive Summary values noted.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon (top left), then Close Day under Quick Access; on the side panel 'Sign in to close the day' enter Username and Password (.env) and click Sign In. |  |
| 3 | On Opened Working Days click the oldest day (tag Close Day, arrow on the right). |  |
| 4 | Select one pending WO and click Void. |  |
| 5 | Answer Yes. |  |
| 6 | Run the document status query, stock chain check and Executive Summary check. | 'Are you sure you want to delete the selected vouchers?' appears; after Yes the WO leaves the list and its status changes in the database. |

#### TC-CD-015 (2413): Void cancelled with No

Section 1.5.1. Category Negative / Cancel. DB check: No change.

Preconditions: A pending voucher.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon (top left), then Close Day under Quick Access; on the side panel 'Sign in to close the day' enter Username and Password (.env) and click Sign In. |  |
| 3 | On Opened Working Days click the oldest day (tag Close Day, arrow on the right). |  |
| 4 | Select a voucher, click Void, answer No. | The voucher stays in the list and nothing changes in the database. |

#### TC-CD-016 (2414): Void several and all vouchers

Section 1.3.3. Category Positive. DB check: Document status of each. Depends on Q 010.

Preconditions: Three or more pending vouchers.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon (top left), then Close Day under Quick Access; on the side panel 'Sign in to close the day' enter Username and Password (.env) and click Sign In. |  |
| 3 | On Opened Working Days click the oldest day (tag Close Day, arrow on the right). |  |
| 4 | Select two vouchers and Void, answer Yes. |  |
| 5 | Select all remaining and Void, answer Yes. | The selected vouchers, then all, leave the list and are voided in the database. |

#### TC-CD-017 (2415): Void blocked for a user without void rights

Section 1.4.2. Category Negative / Permission. DB check: No change. Depends on Q 010.

Preconditions: User without the void right (how it is set is Q 010).

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon (top left), then Close Day under Quick Access; on the side panel 'Sign in to close the day' enter Username and Password (.env) and click Sign In. Use that user. |  |
| 3 | On Opened Working Days click the oldest day (tag Close Day, arrow on the right). |  |
| 4 | Try to void a voucher. | Void is not available or is refused. |

#### TC-CD-018 (2416): Complete a single voucher, answer Yes

Section 1.3.4, 1.5.2. Category Positive / Integration. DB check: Document status, invoice, stock, Executive Summary.

Preconditions: A pending WO on the day.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon (top left), then Close Day under Quick Access; on the side panel 'Sign in to close the day' enter Username and Password (.env) and click Sign In. |  |
| 3 | On Opened Working Days click the oldest day (tag Close Day, arrow on the right). |  |
| 4 | Select one pending WO and click Complete. |  |
| 5 | Answer Yes. |  |
| 6 | Run status, stock chain and Executive Summary checks. | 'Are you sure you want to close the selected vouchers pending in the selected working day?' appears; after Yes the WO is completed on the selected day. |

#### TC-CD-019 (2417): Complete several vouchers (bug 1283)

Section 1.3.4. Category Regression retest. DB check: Document status.

Preconditions: Two pending vouchers.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon (top left), then Close Day under Quick Access; on the side panel 'Sign in to close the day' enter Username and Password (.env) and click Sign In. |  |
| 3 | On Opened Working Days click the oldest day (tag Close Day, arrow on the right). |  |
| 4 | Select two vouchers. | Complete button is shown for the multiple selection and completes both after Yes. |

#### TC-CD-020 (2418): Keep hidden when the setting is No

Section 1.3.5, 1.4.1. Category Negative / Setting. DB check: GenSettingValueBranch (A10).

Preconditions: AllowKeepPendingVouchersInEOD = No.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon (top left), then Close Day under Quick Access; on the side panel 'Sign in to close the day' enter Username and Password (.env) and click Sign In. |  |
| 3 | On Opened Working Days click the oldest day (tag Close Day, arrow on the right). | Keep buttons are not shown. |

#### TC-CD-021 (2419): Keep a single voucher to the next day

Section 1.3.5, 1.3.7.1, 1.5.3. Category Positive / Integration. DB check: SalWorkOrder IsShiftedEOD, ShiftedFromWorkingDayID, WorkingDayID.

Preconditions: AllowKeepPendingVouchersInEOD = Yes in the Portal. A pending WO.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon (top left), then Close Day under Quick Access; on the side panel 'Sign in to close the day' enter Username and Password (.env) and click Sign In. |  |
| 3 | On Opened Working Days click the oldest day (tag Close Day, arrow on the right). |  |
| 4 | Select one WO and click Keep, answer Yes. |  |
| 5 | Query the WO. | 'Are you sure you want to keep the selected vouchers pending and move to the next working day?' appears; after Yes the WO moves to the next working day; IsShiftedEOD = 1 and ShiftedFromWorkingDayID = the working day on which the Work Order was opened (bug 1232). The move happens only after Close Day is confirmed, not when Keep is chosen (bug 2473); SalWorkingDayLog has the close row. |

#### TC-CD-022 (2420): Keep several vouchers

Section 1.3.6. Category Positive. DB check: Same columns per document.

Preconditions: Setting Yes. Pending WO and invoice.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon (top left), then Close Day under Quick Access; on the side panel 'Sign in to close the day' enter Username and Password (.env) and click Sign In. |  |
| 3 | On Opened Working Days click the oldest day (tag Close Day, arrow on the right). |  |
| 4 | Select a WO and an invoice, click Keep, answer Yes. | After Close Day is confirmed both move to the next working day; IsShiftedEOD = 1 and ShiftedFromWorkingDayID = the working day on which the Work Order was opened on both documents (SalWorkOrder and SalInvoice). |

#### TC-CD-023 (2421): Keep with access code

Section 1.4.1. Category Alternative / Negative. DB check: Same columns.

Preconditions: Setting = Yes with AC.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon (top left), then Close Day under Quick Access; on the side panel 'Sign in to close the day' enter Username and Password (.env) and click Sign In. |  |
| 3 | On Opened Working Days click the oldest day (tag Close Day, arrow on the right). |  |
| 4 | Click Keep, enter a wrong code. |  |
| 5 | Enter the valid code. | Keep asks for an access code; the wrong code is refused, the valid code keeps the voucher. |

#### TC-CD-024 (2422): Kept WO is seen and completed on the next day

Section 1.3.7.2. Category Integration. DB check: SalWorkOrder, SalInvoice WorkingDayID, POS Dashboard.

Preconditions: A WO kept from a closed day.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. Open the next working day. |  |
| 2 | Open Work Orders. |  |
| 3 | Complete the kept WO and pay. | The invoice belongs to the new day and the POS Dashboard counts it on that day; in SalInvoice the invoice has IsShiftedEOD = 1 and ShiftedFromWorkingDayID = the working day on which the Work Order was opened (bug 3324). |

### D. Counted Payment

#### TC-CD-025 (2423): All payment types in system order

Section 2, 2.1. Category Positive. DB check: GenLkpPaymentMethod.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon (top left), then Close Day under Quick Access; on the side panel 'Sign in to close the day' enter Username and Password (.env) and click Sign In. |  |
| 3 | On Opened Working Days click the oldest day (tag Close Day, arrow on the right). |  |
| 4 | Click Next to step 2 Counted Payment. | Counted Payment lists the methods with vouchers in the system order with System amount, Counted and Variance; the other methods are under 'Show N methods with no vouchers' (Credit Card, Al Rajhi Mokafaa, Tasheel, Tabby, Tamara, MISPay, STC Pay on 1.2.610). Credit Card is one line (PM-9). The No. of Vouchers per method (story 3.5) is not on this screen. |

#### TC-CD-026 (2424): Count cash with the calculator

Section 2.2.1-2.2.3. Category Positive. DB check: SalWorkingDayCashCounted. Depends on Q 015.

Preconditions: Denominations set up for the company (Q 015).

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon (top left), then Close Day under Quick Access; on the side panel 'Sign in to close the day' enter Username and Password (.env) and click Sign In. |  |
| 3 | On Opened Working Days click the oldest day (tag Close Day, arrow on the right). |  |
| 4 | Click Next to Counted Payment, click the Cash row and then Denominations on the keypad. |  |
| 5 | On Cash denominations set Qty with - and + for 500, 200 and 10 and check Total counted. |  |
| 6 | Click Confirm. | Each Subtotal and Total counted are calculated (500 to 0.01, none duplicated, bug 1193); after Confirm the total goes to Counted of Cash (910.00 = 500 + 2 x 200 + 10 shows Match on 1.2.610). |

#### TC-CD-027 (2425): Enter the total directly

Section 2.2.4. Category Alternative. DB check: SalWorkingDay.CloseActualCashAmount.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon (top left), then Close Day under Quick Access; on the side panel 'Sign in to close the day' enter Username and Password (.env) and click Sign In. |  |
| 3 | On Opened Working Days click the oldest day (tag Close Day, arrow on the right). |  |
| 4 | On Counted Payment click the Cash row and type the total in Counted or with the Enter Cash keypad. | The total is accepted without denominations and Variance is calculated. |

#### TC-CD-028 (2426): Invalid counted values

Section 2.2. Category Negative / Boundary. DB check: No DB impact. Depends on Q 016.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon (top left), then Close Day under Quick Access; on the side panel 'Sign in to close the day' enter Username and Password (.env) and click Sign In. |  |
| 3 | On Opened Working Days click the oldest day (tag Close Day, arrow on the right). |  |
| 4 | On Counted Payment try a negative value, letters, more than two decimals and a very large value (for example 920900) in Counted. | Expected limits are not in the story (question e-20261207-016). On 1.2.610 a very large value is accepted and shown as cash over; record what happens for each value. |

#### TC-CD-029 (2427): Counted on a method with zero calculated (bug 1194)

Section 2.2. Category Regression retest. DB check: No DB impact.

Preconditions: A payment method with no transactions on the day.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon (top left), then Close Day under Quick Access; on the side panel 'Sign in to close the day' enter Username and Password (.env) and click Sign In. |  |
| 3 | On Opened Working Days click the oldest day (tag Close Day, arrow on the right). |  |
| 4 | On Counted Payment open 'Show N methods with no vouchers'. |  |
| 5 | Type a counted value on a method with System amount 0.00. | Behaviour matches the fix of bug 1194. |

#### TC-CD-030 (2428): HideNetCash = No shows System amount and Variance

Section 2.3. Category Setting. DB check: GenSettingValueBranch.

Preconditions: HideNetCash = No (Alshellah, A10).

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon (top left), then Close Day under Quick Access; on the side panel 'Sign in to close the day' enter Username and Password (.env) and click Sign In. |  |
| 3 | On Opened Working Days click the oldest day (tag Close Day, arrow on the right). |  |
| 4 | Fill Counted Payment and click Next. | Counted Payment shows System amount, the copy icon and Variance (story Payment Details is part of this step on 1.2.610). |

#### TC-CD-031 (2429): HideNetCash = Yes hides System amount and Variance

Section 2.4. Category Setting. DB check: GenSettingValueBranch.

Preconditions: HideNetCash = Yes in the Portal.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon (top left), then Close Day under Quick Access; on the side panel 'Sign in to close the day' enter Username and Password (.env) and click Sign In. |  |
| 3 | On Opened Working Days click the oldest day (tag Close Day, arrow on the right). |  |
| 4 | Fill Counted Payment and click Next. | System amount, the copy icon and Variance are hidden; Next goes to Cash Deposit; the Z-Report hides the variance (story 5.1.15). |

### E. Counted Payment: System amount and Variance (story Payment Details)

#### TC-CD-032 (2430): Net Cash, Counted and voucher count per payment type

Section 3.1-3.3, 3.5. Category Positive / Data. DB check: SalInvoiceReceiptPayment by day.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon (top left), then Close Day under Quick Access; on the side panel 'Sign in to close the day' enter Username and Password (.env) and click Sign In. |  |
| 3 | On Opened Working Days click the oldest day (tag Close Day, arrow on the right). |  |
| 4 | On Counted Payment compare with queries B2 and B4. | System amount per method equals the day's payments; System amount of Cash includes the opening balance (2026-11-16: 910.00 = 100 + 810); Counted of electronic methods is prefilled with the system amount. |

#### TC-CD-033 (2431): Deficit shown in red

Section 3.4, 3.4.2. Category Positive / UI. DB check: No DB impact. Depends on Q 006.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon (top left), then Close Day under Quick Access; on the side panel 'Sign in to close the day' enter Username and Password (.env) and click Sign In. |  |
| 3 | On Opened Working Days click the oldest day (tag Close Day, arrow on the right). |  |
| 4 | On Counted Payment type less cash than System amount (910.00: type 900). | Variance shows -10.00 in red and the footer shows 'cash short 10.00' (Counted minus System amount; the story writes Net minus Counted, question e-20261207-006). |

#### TC-CD-034 (2432): Cash-over shown in green

Section 3.4.3. Category Positive / UI. DB check: No DB impact. Depends on Q 006.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon (top left), then Close Day under Quick Access; on the side panel 'Sign in to close the day' enter Username and Password (.env) and click Sign In. |  |
| 3 | On Opened Working Days click the oldest day (tag Close Day, arrow on the right). |  |
| 4 | On Counted Payment type more cash than System amount. | Variance shows the difference with + in green and the footer shows 'cash over <amount>'. |

#### TC-CD-035 (2433): No variance shows Match

Section 3.4.4. Category Boundary. DB check: No DB impact.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon (top left), then Close Day under Quick Access; on the side panel 'Sign in to close the day' enter Username and Password (.env) and click Sign In. |  |
| 3 | On Opened Working Days click the oldest day (tag Close Day, arrow on the right). |  |
| 4 | On Counted Payment make Counted equal to System amount. | Variance shows Match and the footer has no warning (story 3.4.4 says black text; on 1.2.610 it is a green Match label, question to confirm the design). |

#### TC-CD-036 (2434): Copy icon copies System amount into Counted (story Default value)

Section 3.6. Category Positive / Permission. DB check: No DB impact.

Preconditions: User with Edit Net Amount Value.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon (top left), then Close Day under Quick Access; on the side panel 'Sign in to close the day' enter Username and Password (.env) and click Sign In. |  |
| 3 | On Opened Working Days click the oldest day (tag Close Day, arrow on the right). |  |
| 4 | On Counted Payment click the copy icon next to System amount of Cash. | Counted takes the system amount and Variance shows Match. |

#### TC-CD-037 (2435): Counted locked without Edit Net Amount Value

Section 3.3.1. Category Negative / Permission. DB check: No DB impact.

Preconditions: User without Edit Net Amount Value.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon (top left), then Close Day under Quick Access; on the side panel 'Sign in to close the day' enter Username and Password (.env) and click Sign In. |  |
| 3 | On Opened Working Days click the oldest day (tag Close Day, arrow on the right). |  |
| 4 | On Counted Payment try to type in Counted and to use the copy icon. | Counted cannot be edited and the copy icon is not available (story 3.3.1, 3.6). |

### F. Cash Deposit

#### TC-CD-038 (2436): Total Cash and default deposit

Section 4.1-4.3. Category Positive. DB check: SalWorkingDay deposit and left columns.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon (top left), then Close Day under Quick Access; on the side panel 'Sign in to close the day' enter Username and Password (.env) and click Sign In. |  |
| 3 | On Opened Working Days click the oldest day (tag Close Day, arrow on the right). |  |
| 4 | Copy the cash amount, click Next to Cash Deposit. | Cash Deposit shows the day and user, Total Counted Cash, Left in Drawer 0 and Cash to Deposit = Total Counted Cash. |

#### TC-CD-039 (2437): Leave cash in the drawer

Section 4.2.2, 4.3. Category Positive. DB check: CloseLeftCashAmount, CloseDepositCashAmount. Depends on Q 011.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon (top left), then Close Day under Quick Access; on the side panel 'Sign in to close the day' enter Username and Password (.env) and click Sign In. |  |
| 3 | On Opened Working Days click the oldest day (tag Close Day, arrow on the right). |  |
| 4 | On Cash Deposit type 50 in Left in Drawer (keypad Enter Left in Drawer). | Cash to Deposit becomes Total Counted Cash minus 50 (910.00 gives 860.00) and Left in Drawer says 'Becomes the opening balance of the next day' (replaces the story message 4.2.2 on 1.2.610). |

#### TC-CD-040 (2438): Clear Left in Drawer recalculates the deposit (bugs 1774, 1775)

Section 4.3. Category Regression retest. DB check: CloseDepositCashAmount.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon (top left), then Close Day under Quick Access; on the side panel 'Sign in to close the day' enter Username and Password (.env) and click Sign In. |  |
| 3 | On Opened Working Days click the oldest day (tag Close Day, arrow on the right). |  |
| 4 | Type 50 in Left in Drawer, then clear it with the keypad, then click Close Day. | Cash to Deposit returns to Total Counted Cash and the saved deposit is the new value. |

#### TC-CD-041 (2439): Left in Drawer greater than Total, negative, or equal to Total

Section 4.2, 4.3. Category Negative / Boundary. DB check: No DB impact. Depends on Q 007.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon (top left), then Close Day under Quick Access; on the side panel 'Sign in to close the day' enter Username and Password (.env) and click Sign In. |  |
| 3 | On Opened Working Days click the oldest day (tag Close Day, arrow on the right). |  |
| 4 | On Cash Deposit type a Left in Drawer greater than Total Counted Cash (910.00: type 2000). |  |
| 5 | Then type a value equal to the total. |  |
| 6 | Click Close Day only if the button is available. | Left in Drawer above the total is refused (story 4.3: Cash to Deposit always > 0). Seen on 1.2.610: Cash to Deposit turns red and negative, and Close Day is refused with 'Cash to deposit cannot be negative.' The value equal to the total depends on question e-20261207-007. |

#### TC-CD-042 (2440): Confirm without a Left value

Section 4.2.3. Category Alternative. DB check: CloseLeftCashAmount = 0.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon (top left), then Close Day under Quick Access; on the side panel 'Sign in to close the day' enter Username and Password (.env) and click Sign In. |  |
| 3 | On Opened Working Days click the oldest day (tag Close Day, arrow on the right). |  |
| 4 | On Cash Deposit leave Left in Drawer 0 and click Close Day. | Close Day is accepted and Summary Z-Report opens. |

### G. Closing Report and close

#### TC-CD-043 (2441): Z-Report shows all fields

Section 5.1. Category Positive / Data. DB check: SalWorkingDay, SalInvoice, SalReturn, payments.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon (top left), then Close Day under Quick Access; on the side panel 'Sign in to close the day' enter Username and Password (.env) and click Sign In. |  |
| 3 | On Opened Working Days click the oldest day (tag Close Day, arrow on the right). |  |
| 4 | Click Close Day and compare step 4 Summary Z-Report with the database. | Opening and closing date/time and user, number of transactions, sold, returned, net sales, returned to company qty, starting cash, collected per method, left in drawer, cash to deposit, variance, first and last invoice all show and match (bug 1315). |

#### TC-CD-044 (2442): Variance hidden when the system value is hidden

Section 5.1.15. Category Setting. DB check: No DB impact.

Preconditions: HideNetCash = Yes.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon (top left), then Close Day under Quick Access; on the side panel 'Sign in to close the day' enter Username and Password (.env) and click Sign In. |  |
| 3 | On Opened Working Days click the oldest day (tag Close Day, arrow on the right). |  |
| 4 | Click Close Day. | With HideNetCash = Yes the Summary Z-Report shows no system value and no variance. |

#### TC-CD-045 (2443): Add a note and confirm the close

Section 5.2, 5.3, 5.6. Category Positive / Data. DB check: SalWorkingDay IsClosed, close columns, WorkingDayNote, SalWorkingDayCashCounted.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon (top left), then Close Day under Quick Access; on the side panel 'Sign in to close the day' enter Username and Password (.env) and click Sign In. |  |
| 3 | On Opened Working Days click the oldest day (tag Close Day, arrow on the right). |  |
| 4 | Finish Counted Payment and Cash Deposit and click Close Day. |  |
| 5 | On Summary Z-Report type a note and confirm. |  |
| 6 | Run queries C5 and C6. | The day is closed: IsClosed = 1, close user, date, amounts and note saved and equal to the screens. |

#### TC-CD-046 (2444): Print the Z-Report after confirming (bug 1311)

Section 5.3.1. Category Integration. DB check: No DB impact.

Preconditions: Share options with printing (US-1041).

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon (top left), then Close Day under Quick Access; on the side panel 'Sign in to close the day' enter Username and Password (.env) and click Sign In. |  |
| 3 | On Opened Working Days click the oldest day (tag Close Day, arrow on the right). |  |
| 4 | Confirm the close. | The print message appears per share options and the report prints. |

#### TC-CD-047 (2445): Expected Cash Balance before closing includes all open days

Section 5.4, 4.2.2. Category Integration / Data. DB check: SalWorkingDay, receipts, returns, deposits (query B5). Depends on Q 020.

Preconditions: Branch Alshellah has open days from 2026-11-02 (B5).

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | On POS Dashboard, Overview, note Expected Cash Balance on the Cash Register card (screenshot). |  |
| 3 | Run query B5 and compare. | Expected Cash Balance equals the cash of all days not closed (opening, cash received, cash refunded, deposits), as B5 adds them up. On 2026-12-07 09:25 the card shows 18,625.05 and B5 gives 16,171.16 (gap under Q 020). |

#### TC-CD-048 (2446): Closing the oldest day updates Expected Cash Balance

Section 5.4, 4.2.2, 4.3. Category Integration. DB check: SalWorkingDay close columns, POS Dashboard. Depends on Q 020.

Preconditions: Expected Cash Balance noted (previous case).

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon (top left), then Close Day under Quick Access; on the side panel 'Sign in to close the day' enter Username and Password (.env) and click Sign In. |  |
| 3 | On Opened Working Days click the oldest day (tag Close Day, arrow on the right). |  |
| 4 | Count the cash on Counted Payment, type a Left in Drawer value, click Close Day and finish the Z-Report. |  |
| 5 | Open POS Dashboard and note Expected Cash Balance (screenshot). |  |
| 6 | Run queries B5 and B1 for the closed day. | The closed day leaves the Close Day list; Expected Cash Balance no longer counts the closed day's cash except Left in Drawer, so it drops by that day's Cash to Deposit; the Dashboard matches B5. |

#### TC-CD-049 (2447): Close several old days in order and follow Expected Cash Balance

Section 4, 5.4. Category Integration / State. DB check: SalWorkingDay, POS Dashboard. Depends on Q 020.

Preconditions: At least three old open days.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Close the next two oldest days one by one, noting Expected Cash Balance on the Dashboard after each (screenshots). |  |
| 3 | Run query B5 after each close. | After each close Expected Cash Balance drops by the closed day's Cash to Deposit and the remaining open days still add up to the Dashboard value. |

#### TC-CD-050 (2448): No transaction on a closed day

Section 5.4, 5.4.1. Category Negative / State. DB check: SalInvoice, SalWorkOrder WorkingDayID. Depends on Q 008.

Preconditions: Today's day closed.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Try to create a WO and an invoice. | Needs Clarification (Q 008) on whether it is blocked or moved to the next day; nothing is saved on the closed day. |

#### TC-CD-051 (2449): Next day login when the previous day is not closed (see 431 cases TC-CD-079 to 082)

Section 5.5. Category State. DB check: SalWorkingDay. Depends on Q 012.

Preconditions: Previous day still open.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. next day, log in. | The Open Day flow of story 431 runs: with MustCloseDayBeforeOpening = Yes the user must close it; with No the user can close or continue (TC-CD-079 to 082 hold the detail). |

#### TC-CD-052 (2450): Next opening balance equals Left in Drawer plus the default start balance

Section 4.2.2. Category Integration. DB check: SalWorkingDay.OpenBalanceCashAmount.

Preconditions: Day closed with Left in Drawer 50.

| # | Action | Expected result |
|---|---|---|
| 1 | Open the next working day. | Story 431 4.2: Lift in drawer shows the Left in Drawer of the last closed day and Start Cash Balance = Left in Drawer + DefaultStartCashBalanceAmount (Alshellah: 500), saved in SalWorkingDay.OpenBalanceCashAmount (detail in TC-CD-074). |

#### TC-CD-053 (2451): Leave midway: the day stays open

Section State / Cancel. Category Data integrity. DB check: SalWorkingDay unchanged.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon (top left), then Close Day under Quick Access; on the side panel 'Sign in to close the day' enter Username and Password (.env) and click Sign In. |  |
| 3 | On Opened Working Days click the oldest day (tag Close Day, arrow on the right). |  |
| 4 | Go to Cash Deposit and click the back arrow (top left) without Close Day. |  |
| 5 | Run queries C5 and C6. | MAC1 returns to the Dashboard; the day stays IsClosed = 0 and no log row, counted row or drawer row is added. |

#### TC-CD-054 (2452): Connection lost while confirming

Section Failure. Category Failure / Recovery. DB check: SalWorkingDay, sync.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon (top left), then Close Day under Quick Access; on the side panel 'Sign in to close the day' enter Username and Password (.env) and click Sign In. |  |
| 3 | On Opened Working Days click the oldest day (tag Close Day, arrow on the right). |  |
| 4 | Disconnect the network just before Confirm, confirm, reconnect. | No partial close: the day is either fully closed after sync or still open, with no duplicate rows. |

#### TC-CD-055 (2453): Close a day with zero values

Section Special case. Category Boundary. DB check: SalWorkingDay amounts 0. Depends on Q 007.

Preconditions: An open day with no transactions and no cash.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon (top left), then Close Day under Quick Access; on the side panel 'Sign in to close the day' enter Username and Password (.env) and click Sign In. |  |
| 3 | Select the empty day and finish all tabs with 0. | The day closes with zero values. |

### H. Reopen and close again

#### TC-CD-056 (2454): Reopen a closed day when allowed

Section 6.1.4, 6.3. Category Positive. DB check: SalWorkingDay, SalCashDrawerLogReason 7.

Preconditions: AllowOpenCloseWorkingDay = Yes (Alshellah).

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Reopen today's closed day, answer Yes. |  |
| 3 | Query the days and the log. | 'The working day was closed, are you sure you want to reopen it?' appears; after Yes the day is open, the previous close is flagged canceled/removed, and the log has the operation. |

#### TC-CD-057 (2455): Reopen cancelled with No

Section 6.1.4. Category Negative / Cancel. DB check: No change.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Reopen, answer No. | The day stays closed. |

#### TC-CD-058 (2456): Reopen blocked when the setting is No

Section 6.1.1. Category Negative / Setting. DB check: No change.

Preconditions: Setting = No.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Try to reopen. | Reopening is prevented. |

#### TC-CD-059 (2457): Reopen with access code

Section 6.1.2. Category Alternative. DB check: SalWorkingDay.

Preconditions: Setting = Yes with AC.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Reopen, wrong code, then valid code. | Wrong code refused; valid code reopens. |

#### TC-CD-060 (2458): Close the reopened day again

Section 6, 6.2. Category State / Integration. DB check: SalWorkingDay, log.

Preconditions: A reopened day with one new invoice.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Close the day again through all tabs. | The new close includes the new invoice; both closes are in the log with user and date/time. |

### I. Opening the drawer

#### TC-CD-061 (2459): Drawer reason is required, none preselected (bug 1313)

Section 7.1. Category Positive / Negative. DB check: SalLkpCashDrawerReason.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon (top left), then Close Day under Quick Access; on the side panel 'Sign in to close the day' enter Username and Password (.env) and click Sign In. |  |
| 3 | On Opened Working Days click the oldest day (tag Close Day, arrow on the right). |  |
| 4 | On Counted Payment click Open Cash Drawer. |  |
| 5 | Click Open drawer without choosing a reason. | The Open Cash Drawer panel shows five reasons (Count Payment In Cash Box, Add Cash To Cash Box, Remove Cash From Cash Box, Take Money To Deposit, Left Cash In Drawer), none selected (bug 1313), Note (optional), Cancel and Open drawer; without a reason the drawer does not open. On 1.2.610 the message 'Please select a reason.' appears. |

#### TC-CD-062 (2460): Each drawer reason with a note is logged

Section 7.1.1-7.1.5. Category Positive / Data. DB check: SalCashDrawerLog, SalCashDrawerLogReason.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon (top left), then Close Day under Quick Access; on the side panel 'Sign in to close the day' enter Username and Password (.env) and click Sign In. |  |
| 3 | On Opened Working Days click the oldest day (tag Close Day, arrow on the right). |  |
| 4 | On Counted Payment click Open Cash Drawer, choose a reason, type a note and click Open drawer. Repeat for each reason. |  |
| 5 | Run the drawer log query. | Five log rows with the right reason, user, note and working day. |

#### TC-CD-063 (2461): Drawer blocked without Open Cash Drawer permission

Section 7. Category Negative / Permission. DB check: No log row.

Preconditions: User without Open Cash Drawer (13).

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon (top left), then Close Day under Quick Access; on the side panel 'Sign in to close the day' enter Username and Password (.env) and click Sign In. |  |
| 3 | On Opened Working Days click the oldest day (tag Close Day, arrow on the right). |  |
| 4 | On Counted Payment click Open Cash Drawer (choose a reason if the panel opens). | The drawer does not open and no log row is written. |

### J. Reminder

#### TC-CD-064 (2462): Reminder popup and Close day button

Section 9.1.1, 9.2. Category Positive. DB check: No DB impact. Depends on Q 012.

Preconditions: EODStaffReminder = Yes, EODReminderTime = 30, Working Day End Time set 35 minutes ahead.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Wait until 30 minutes before the end time. |  |
| 3 | Click Close day. | 'Closing day reminder: It's time to perform end-of-day procedures. Please complete all transactions.' appears with Close day and OK; Close day opens Close Day. |

#### TC-CD-065 (2463): Reminder OK closes the popup

Section 9.2.2.2. Category Alternative. DB check: No DB impact.

Preconditions: Same as above.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | When the reminder appears click OK. | The popup closes and nothing else happens. |

#### TC-CD-066 (2464): No reminder when the setting is No

Section 9.1.2. Category Negative / Setting. DB check: No DB impact.

Preconditions: EODStaffReminder = No.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Wait past the reminder time. | No reminder appears. |

### K. Story changes since 2026-12-07 (log, actions, decimals, payment methods)

#### TC-CD-067 (3144): Close Day writes a close row in SalWorkingDayLog

Section Add log for all actions (rev 121), AC rev 127. Category Positive / Data. DB check: SalWorkingDayLog, SalWorkingDay (queries C5, C6).

Preconditions: An open day with sales. Note the last SalWorkingDayLog row of the branch (C6).

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon (top left), then Close Day under Quick Access; on the side panel 'Sign in to close the day' enter Username and Password (.env) and click Sign In. |  |
| 3 | On Opened Working Days click the oldest day (tag Close Day, arrow on the right). |  |
| 4 | Finish Counted Payment and Cash Deposit, click Close Day and confirm the Summary Z-Report. |  |
| 5 | Run queries C5 and C6. | A new SalWorkingDayLog row exists for the day with IsClosed = 1, the user, the time and the same close amounts as SalWorkingDay and the Z-Report. |

#### TC-CD-068 (3145): Open Day writes an open row in SalWorkingDayLog

Section Add log for all actions, 431 Special History. Category Positive / Data. DB check: SalWorkingDayLog (C6).

Preconditions: No open day for today (all closed).

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon, then Open Day under Quick Access. |  |
| 3 | Confirm the start balance. |  |
| 4 | Run query C6. | A new SalWorkingDayLog row with IsClosed = 0, the user, the time and OpenBalanceCashAmount equal to the confirmed start balance. |

#### TC-CD-069 (3146): Reopen and close again leave a full log trail

Section 6.2, 6.3, Add log for all actions. Category State / Data. DB check: SalWorkingDayLog, SalWorkingDay. Depends on e-20261222-077.

Preconditions: AllowOpenCloseWorkingDay = Yes (Alshellah). A day closed today.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Reopen today's closed day and answer Yes. |  |
| 3 | Run queries C5 and C6. |  |
| 4 | Close the day again and run C5 and C6. | The log has the close, the reopen and the second close in order; after the reopen the day is IsClosed = 0 and the earlier close is marked canceled/removed (6.3). How the flag is stored is a question: reopened days on 1.2.606 keep the old close amounts. |

#### TC-CD-070 (3147): Every Holding Voucher action is applied only after Close Day

Section 1.3, 1.5, bug 2473. Category State / Data. DB check: SalWorkOrder status, IsShiftedEOD, WorkingDayID.

Preconditions: Three pending WOs on the oldest day. AllowKeepPendingVouchersInEOD = Yes.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon (top left), then Close Day under Quick Access; on the side panel 'Sign in to close the day' enter Username and Password (.env) and click Sign In. |  |
| 3 | On Opened Working Days click the oldest day (tag Close Day, arrow on the right). |  |
| 4 | Choose Void for WO 1, Complete for WO 2 and Keep for WO 3 and answer Yes to each message. |  |
| 5 | Before Close Day run the WO status query. |  |
| 6 | Finish Counted Payment and Cash Deposit, click Close Day and confirm the Summary Z-Report. |  |
| 7 | Run the WO status query again. | Before Close Day the three WOs are unchanged in the database; after Close Day WO 1 is voided, WO 2 completed and WO 3 moved to the next day with IsShiftedEOD = 1. |

#### TC-CD-071 (3148): Back after choosing an action warns and applies nothing

Section bug 2473. Category Negative / Cancel. DB check: SalWorkOrder unchanged.

Preconditions: A pending WO on the oldest day.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon (top left), then Close Day under Quick Access; on the side panel 'Sign in to close the day' enter Username and Password (.env) and click Sign In. |  |
| 3 | On Opened Working Days click the oldest day (tag Close Day, arrow on the right). |  |
| 4 | Choose Keep (or Void) for the WO and answer Yes. |  |
| 5 | Click Back without Close Day. |  |
| 6 | Run the WO status query. | A warning says an action was selected for a pending transaction; after leaving, the WO keeps its status, day and IsShiftedEOD. |

#### TC-CD-072 (3149): Counted and Variance show two decimals

Section 2.2, bug 2471, draft e-20261207-021. Category Boundary / UI. DB check: SalInvoiceReceiptPayment (B2).

Preconditions: A day with a card payment of 4,931.22 (TO_11000017) or any amount with two decimals.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon (top left), then Close Day under Quick Access; on the side panel 'Sign in to close the day' enter Username and Password (.env) and click Sign In. |  |
| 3 | On Opened Working Days click the oldest day (tag Close Day, arrow on the right). |  |
| 4 | Click Next to Counted Payment and read Counted and Variance of each method. |  |
| 5 | Run query B2. | Every Counted and Variance shows two decimals (4,931.22, not 4931.2199999999979) and equals the database amount. |

#### TC-CD-073 (3150): Counted Payment after the Credit Card change (10/12)

Section 2.1, payment methods 2469. Category Integration. DB check: SalInvoiceReceiptPayment, GenLkpPaymentMethod, card types. Depends on e-20261210-003 (PM-9).

Preconditions: A day with Cash, Credit Card (two card types) and Tabby payments.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon (top left), then Close Day under Quick Access; on the side panel 'Sign in to close the day' enter Username and Password (.env) and click Sign In. |  |
| 3 | On Opened Working Days click the oldest day (tag Close Day, arrow on the right). |  |
| 4 | Click Next to Counted Payment. |  |
| 5 | Run the payments per method query for the day. | Every payment method used appears in the system order with System amount equal to the database; Credit Card is shown once or per card type as answered in PM-9. |

### L. Integration with Open Day (story 431)

#### TC-CD-074 (3151): Left in Drawer becomes Lift in drawer and the start balance of the next Open Day

Section 432 4.2.2; 431 4.2.1, 4.2.2, 4.3.1. Category Integration. DB check: SalWorkingDay CloseLeftCashAmount, OpenBalanceCashAmount; settings C3.

Preconditions: DisplayLiftCashBalance = Yes, DisplayStartBalanceValue = Yes, DefaultStartCashBalanceAmount = 500 (Alshellah, C3). Only one day open.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon (top left), then Close Day under Quick Access; on the side panel 'Sign in to close the day' enter Username and Password (.env) and click Sign In. |  |
| 3 | On Opened Working Days click the oldest day (tag Close Day, arrow on the right). |  |
| 4 | Close the day with Left in Drawer 50 (Close Day and Z-Report). |  |
| 5 | Click the Menu icon, then Open Day under Quick Access. |  |
| 6 | Read Lift in drawer and Start Cash Balance, confirm. |  |
| 7 | Run query C5. | Open Day shows Lift in drawer 50.00 (read only) and Start Cash Balance 550.00 (50 + 500); SalWorkingDay of the closed day has CloseLeftCashAmount 50 and the new day OpenBalanceCashAmount 550. |

#### TC-CD-075 (3152): Left in Drawer 0: the next start balance is the default only

Section 431 4.2.1.1. Category Boundary. DB check: SalWorkingDay (C5).

Preconditions: Same settings. Only one day open.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon (top left), then Close Day under Quick Access; on the side panel 'Sign in to close the day' enter Username and Password (.env) and click Sign In. |  |
| 3 | On Opened Working Days click the oldest day (tag Close Day, arrow on the right). |  |
| 4 | Close the day with Left in Drawer empty. |  |
| 5 | Click the Menu icon, then Open Day under Quick Access. |  |
| 6 | Read the values and confirm. |  |
| 7 | Run query C5. | Lift in drawer 0.00 and Start Cash Balance 500.00; OpenBalanceCashAmount 500. |

#### TC-CD-076 (3153): DisplayLiftCashBalance = No hides Lift in drawer

Section 431 4.2.1. Category Setting. DB check: GenSettingValueBranch. Depends on e-20261222-080.

Preconditions: DisplayLiftCashBalance = No in the Portal, Sync. Last closed day has Left in Drawer 50.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon, then Open Day under Quick Access. |  |
| 3 | Read the Open Day screen and confirm. |  |
| 4 | Run query C5. | Lift in drawer is not shown; Start Cash Balance and OpenBalanceCashAmount follow the answer to the question (Left added or not). |

#### TC-CD-077 (3154): DisplayStartBalanceValue = No: start balance 0 and entered by the user

Section 431 4.2.2, 4.2.1.2. Category Setting / Alternative. DB check: SalWorkingDay.OpenBalanceCashAmount.

Preconditions: DisplayStartBalanceValue = No in the Portal, Sync. User with EditStartBalance.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon, then Open Day under Quick Access. |  |
| 3 | Read Start Cash Balance. |  |
| 4 | Type 250 and confirm. |  |
| 5 | Run query C5. | Start Cash Balance shows 0 by default; after typing 250 the day opens with OpenBalanceCashAmount 250. |

#### TC-CD-078 (3155): Start balance edit needs EditStartBalance (bug 1408)

Section 431 4.3.2, Permission EditStartBalance. Category Negative / Permission. DB check: SecLkpSystemPermission 7 (C4).

Preconditions: A user whose role does not have Edit Start Balance.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. Sign in with that user. |  |
| 2 | Click the Menu icon, then Open Day under Quick Access. |  |
| 3 | Try to change Start Cash Balance. | The start balance cannot be changed; the user can only confirm the shown value. |

#### TC-CD-079 (3156): Previous day not closed, user with Close Working Day: Close Day from Open Day

Section 431 3.2.3, 3.2.3.2. Category Integration / Positive. DB check: SalWorkingDay.

Preconditions: MustCloseDayBeforeOpening = No. Yesterday still open. Sign in after WorkingDayStartTime of a new day.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Sign in to MAC1 on the new day. |  |
| 3 | On 'Previous Day Not Closed, do you want to close?' click Close Day. |  |
| 4 | Sign in on the login popup. |  |
| 5 | Close the previous day (Close Day and Z-Report). |  |
| 6 | Continue to Open Day and confirm the start balance. | The message appears; Close Day opens on the open days list; after Close Day the flow continues to Open Day and today opens; the previous day is IsClosed = 1. |

#### TC-CD-080 (3157): Previous day not closed: continue without closing

Section 431 3.2.3.1, 3.2.1.2. Category Alternative / State. DB check: SalWorkingDay, POS Dashboard.

Preconditions: Same as above.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Sign in on the new day. |  |
| 3 | Click Continue without closing (enter the access code if asked). |  |
| 4 | Open Day and confirm. |  |
| 5 | Open Close Day and the POS Dashboard. | Today opens; the previous day stays open and is still listed first in Close Day; Expected Cash Balance counts both days. |

#### TC-CD-081 (3158): MustCloseDayBeforeOpening = Yes forces closing first

Section 431 3.2.1.1; 432 5.5. Category Setting / Negative. DB check: SalWorkingDay.

Preconditions: MustCloseDayBeforeOpening = Yes in the Portal, Sync. Yesterday still open.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Sign in on the new day. |  |
| 3 | Try to continue without closing. | The user cannot open today until the previous day is closed; only Close Day (or Cancel) is offered. |

#### TC-CD-082 (3159): Previous day not closed, user without Close Working Day

Section 431 3.2.2, 3.2.2.1, 3.2.2.2. Category Negative / Permission. DB check: SalWorkingDay.

Preconditions: A cashier role without Close Working Day. Yesterday open. MustCloseDayBeforeOpening = No.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. Sign in with the cashier on the new day. |  |
| 2 | Read the message. |  |
| 3 | Click Cancel, then sign in again and click Continue with the access code. | 'Previous Day Not Closed. Contact your Administrator to close or continue.' appears; Cancel closes the popup; Continue with the access code opens today; Close Day is not reachable for this user. |

#### TC-CD-083 (3160): Closing an old day while today is open does not change today's start balance

Section 431 rev 85 removed 4.3.3.2.1. Category Integration / State. DB check: SalWorkingDay OpenBalanceCashAmount of today. Depends on e-20261222-079.

Preconditions: Today open with start balance 500. An older day still open.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon (top left), then Close Day under Quick Access; on the side panel 'Sign in to close the day' enter Username and Password (.env) and click Sign In. |  |
| 3 | On Opened Working Days click the oldest day (tag Close Day, arrow on the right). |  |
| 4 | Close the old day with Left in Drawer 30. |  |
| 5 | Run query C5 and open the POS Dashboard. | Today's OpenBalanceCashAmount stays 500 (the removed rule no longer applies); the 30 is used by the next Open Day. Confirm with the question. |

#### TC-CD-084 (3161): Cancel the start balance screen: non-till mode

Section 431 4.4, 4.4.1, 4.4.2, 4.4.3. Category Alternative / Negative. DB check: SalWorkingDay (no new day), user log. Depends on e-20261222-081.

Preconditions: No open day for today.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon, then Open Day under Quick Access. |  |
| 3 | Click Cancel on the start balance screen. |  |
| 4 | Try Workorder, Close Day and Reports. |  |
| 5 | Run query C5. | No working day is created; sales operations are refused; the screens allowed in non-till mode open as answered in the question; the cancellation is recorded. The start balance screen could not be opened on 2026-12-22 because the day was already open ('Day already opened'). |

#### TC-CD-085 (3162): Kept vouchers appear on the day opened next

Section 432 1.3.7.1, 1.3.7.2; 431 4. Category Integration. DB check: SalWorkOrder IsShiftedEOD, ShiftedFromWorkingDayID, WorkingDayID.

Preconditions: A WO kept from a closed day (TC-CD-021). No open day for today.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon, then Open Day under Quick Access. |  |
| 3 | Confirm the start balance. |  |
| 4 | Open Workorder and the POS Dashboard WO info. |  |
| 5 | Run the WO query. | After Open Day the kept WO belongs to the new day (WorkingDayID) and counts as pending on the Dashboard; IsShiftedEOD stays 1 and ShiftedFromWorkingDayID = the working day on which the Work Order was opened (bug 3324). |

#### TC-CD-086 (3163): Close today, reopen it, and Open Day is not asked again

Section 432 6.1.4; 431 1, 2. Category State. DB check: SalWorkingDay, SalWorkingDayLog.

Preconditions: AllowOpenCloseWorkingDay = Yes. Today open.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon (top left), then Close Day under Quick Access; on the side panel 'Sign in to close the day' enter Username and Password (.env) and click Sign In. |  |
| 3 | Close today. |  |
| 4 | Reopen today and answer Yes. |  |
| 5 | Create a WO and pay it. |  |
| 6 | Run queries C5 and C6. | After the reopen no new Open Day is required; the new invoice belongs to the reopened day; no second working day is created for the same date. |

### M. Effect of Close Day on other screens

#### TC-CD-087 (3164): No open day: Workorder is blocked

Section 432 5.4, 5.4.1; 431 comment. Category Negative / Integration. DB check: SalWorkOrder (no new row). Depends on e-20261207-008, e-20261222-083.

Preconditions: All working days of the branch closed, today not opened.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Open Workorder, choose 5281DRB and try to start a WO. |  |
| 3 | Run the WO count query for today. | The WO is refused with 'Operation not allowed: please open the day before proceeding' (431 comment) and no SalWorkOrder row is created. |

#### TC-CD-088 (3165): No open day: payment of an existing WO and new invoice are blocked

Section 432 5.4. Category Negative / Integration. DB check: SalInvoice, SalInvoiceReceipt (no new rows). Depends on e-20261207-008, e-20261222-083.

Preconditions: A pending WO kept to the next day; today not opened.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Open the kept WO and try to pay it. |  |
| 3 | Run the invoice count query. | Payment is refused with the same message; no invoice or receipt is created. |

#### TC-CD-089 (3166): Return Invoice of an invoice from a closed day

Section 432 5.4; Return Invoice. Category Integration. DB check: SalReturn WorkingDayID, SalReturnReceiptPayment. Depends on e-20261222-083.

Preconditions: An invoice paid in cash on a day that is now closed. Today open.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Open Return Invoice and return one item of that invoice in cash. |  |
| 3 | Run the return query and open the POS Dashboard. |  |
| 4 | Close all days and try the same return again. | With today open the return is saved on today's working day and the refund lowers today's Expected Cash; the closed day's figures do not change; with no open day the return is refused. |

#### TC-CD-090 (3167): No open day: non-cash operations (purchase, stock adjustment, opening balance, cash deposit)

Section 432 5.4. Category Negative / Integration. DB check: ProInvoice, InvStockAdjustment, InvOpeningBalance, SalBankDeposit. Depends on e-20261222-083.

Preconditions: All days closed, today not opened.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Try Purchase Invoice, Return Purchase Invoice, Stock Adjustment, Opening Balance and Cash Deposit one by one. |  |
| 3 | Run the count query of each table for today. | Each screen behaves as answered in the question (blocked with the message, or allowed because it is not a sales transaction); nothing is saved on a closed day. |

#### TC-CD-091 (3168): Cash Deposit of a closed day

Section 432 4.3; Cash & Stock > Cash Deposit. Category Integration. DB check: SalBankDeposit, SalBankDepositWorkingDay (FK to SalWorkingDay).

Preconditions: A day closed with a Cash to Deposit amount (run of 2026-12-23: 18/11 with 260.00).

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Open Cash & Stock > Cash Deposit and deposit the Cash to Deposit of the closed day. |  |
| 3 | Run the deposit query and open the POS Dashboard. | The deposit links to the closed day in SalBankDepositWorkingDay with that amount; the deposit is not more than the day's Cash to Deposit; Expected Cash Balance does not count the closed day again. |

#### TC-CD-092 (3169): Vouchers List after Void, Complete and Keep

Section 432 1.3, 1.3.7.1. Category Integration. DB check: SalWorkOrder, SalInvoice status.

Preconditions: Three WOs handled in TC-CD-070 (void, complete, keep).

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Open Operations > Vouchers List and find the three documents. | The voided WO shows Voided, the completed one Completed with its invoice, the kept one Pending on the new day; in SalWorkOrder the kept one has IsShiftedEOD = 1 and ShiftedFromWorkingDayID = the working day on which the Work Order was opened (bug 3324). |

#### TC-CD-093 (3170): POS Dashboard after Close Day

Section 432 5.4; US-214. Category Integration. DB check: SalWorkingDay, SalInvoice, SalWorkOrder. Depends on e-20261222-001.

Preconditions: Dashboard values noted before closing (screenshot).

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon (top left), then Close Day under Quick Access; on the side panel 'Sign in to close the day' enter Username and Password (.env) and click Sign In. |  |
| 3 | On Opened Working Days click the oldest day (tag Close Day, arrow on the right). |  |
| 4 | Finish Counted Payment and Cash Deposit, click Close Day and confirm the Summary Z-Report. |  |
| 5 | Open POS Dashboard Overview, WO info and Cash tabs (screenshots). |  |
| 6 | Run queries B6 and C5. | Cash Register card and Expected Cash Balance no longer count the closed day; Daily Sales and Executive Summary of today do not change; WO info pending count drops by the voided and completed WOs. |

#### TC-CD-094 (3171): Stock after Void and Complete in Holding Vouchers

Section 432 1.1 (pending transactions that affect stock). Category Integration / Data. DB check: InvStoreTransaction, InvStockOut, POS Dashboard Inventory.

Preconditions: Two pending WOs with parts: one to void, one to complete. Quantities noted (stock chain, Inventory tab).

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon (top left), then Close Day under Quick Access; on the side panel 'Sign in to close the day' enter Username and Password (.env) and click Sign In. |  |
| 3 | On Opened Working Days click the oldest day (tag Close Day, arrow on the right). |  |
| 4 | Void the first WO, Complete the second, Close Day. |  |
| 5 | Run the stock chain queries and open the Inventory tab and Executive Summary. | The completed WO moves stock out once (InvStoreTransaction rows, CURRENT Qty down); the voided WO moves no stock; Executive Summary changes by the completed WO only. |

#### TC-CD-095 (3172): Vehicle history after Complete and Void

Section 432 1.3.2, 1.3.4; Customers & Vehicles. Category Integration. DB check: SalWorkOrder, AutVehicle.

Preconditions: Completed and voided WOs of 5281DRB from TC-CD-070.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Open Customers & Vehicles, vehicle 5281DRB, history. | The completed WO is in the visit history with its total; the voided WO is not shown as a visit. |

#### TC-CD-096 (3173): End of Day report shows the Close Day values

Section US-1065 TC-RPT-001/002; draft e-20261222-005. Category Integration. DB check: SalWorkingDay close amounts.

Preconditions: A day closed with known counted, deposit and Left in Drawer values.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Open Reports > Cash Management > End of Day for that date. |  |
| 3 | Run query C5 for the day. | The report row shows the same open and close time, counted, system cash, deposit, Left in Drawer and variance as Close Day and SalWorkingDay; open days are not listed as closed. |

#### TC-CD-097 (3174): Daily Sales report after Complete and Keep

Section US-1065 TC-RPT-003/004. Category Integration. DB check: SalInvoice InvoiceDate, WorkingDayID.

Preconditions: A WO completed in Holding Vouchers and a kept WO paid on the next day.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Run Reports > Daily Sales for both dates. | The completed WO's invoice is on the closed day; the kept WO's invoice is on the day it was paid; amounts match the database. |

#### TC-CD-098 (3175): Closed day reaches the Portal after Sync

Section 432 5.6; Sync. Category Integration. DB check: SalWorkingDay (server).

Preconditions: A day closed on MAC1.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Run System & Devices > Sync. |  |
| 3 | In the Portal open the working days list of branch Alshellah (or the server database). | The day is closed with the same close date, user and amounts on the server. |

#### TC-CD-099 (3176): Close Day offline, then Sync

Section 432 2.2; Sync. Category Failure / Recovery. DB check: SalWorkingDay (local and server).

Preconditions: Network off.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon (top left), then Close Day under Quick Access; on the side panel 'Sign in to close the day' enter Username and Password (.env) and click Sign In. |  |
| 3 | On Opened Working Days click the oldest day (tag Close Day, arrow on the right). |  |
| 4 | Finish Counted Payment and Cash Deposit, click Close Day and confirm the Summary Z-Report. |  |
| 5 | Reconnect and run Sync. |  |
| 6 | Check the server database. | The day closes offline; after Sync the server has the same close, once, with no duplicate log rows. |

#### TC-CD-100 (3177): Log Out or Exit Company in the middle of Close Day

Section Data integrity. Category Failure / Cancel. DB check: SalWorkingDay, SalWorkingDayLog unchanged.

Preconditions: An open day with a pending WO.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon (top left), then Close Day under Quick Access; on the side panel 'Sign in to close the day' enter Username and Password (.env) and click Sign In. |  |
| 3 | On Opened Working Days click the oldest day (tag Close Day, arrow on the right). |  |
| 4 | Choose Keep for the WO, go to Cash Deposit. |  |
| 5 | Use System & Devices > Log Out (or Exit Company), sign in again. |  |
| 6 | Run queries C5 and C6 and the WO query. | Nothing is saved: the day is open, the WO is unchanged, no log row was added. |

#### TC-CD-101 (3178): Reminder appears on another screen and opens Close Day

Section 432 9.1.1, 9.2.2.1. Category Integration. DB check: No DB impact.

Preconditions: EODStaffReminder = Yes, EODReminderTime = 5 (Alshellah, C3), WorkingDayEndTime set 7 minutes ahead.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Open Workorder and wait until 5 minutes before the end time. |  |
| 3 | Click Close day on the reminder. | The reminder shows over the Workorder screen with its text, Close day and OK; Close day opens the Close Day sign-in. |

#### TC-CD-102 (3179): Role changes from Administration > Permissions reach Close Day

Section Permissions 8, 10, 13 (C4). Category Integration / Permission. DB check: SecRole permissions.

Preconditions: A test role with Close Working Day, Edit Net Amount Value and Open Cash Drawer.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | In Administration > Permissions remove Open Cash Drawer and Edit Net Amount Value from the role, Sync. |  |
| 3 | Open Close Day with a user of that role. |  |
| 4 | Remove Close Working Day, Sync, and open Close Day again. | After the first change Open Cash Drawer and editing Counted are not available; after the second the user cannot open Close Day. |

#### TC-CD-103 (3180): Close Day settings changed in the Portal reach MAC1 after Sync

Section 432 1.4, 10; settings C3. Category Integration / Setting. DB check: GenSettingValueBranch.

Preconditions: Note the current values (C3).

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | In the Portal change AllowKeepPendingVouchersInEOD to No and HideNetCash to Yes for Alshellah. |  |
| 3 | Run Sync on MAC1, open Close Day on a day with a pending WO. |  |
| 4 | Restore the values and Sync. | Without Sync MAC1 keeps the old behaviour; after Sync Keep is hidden and System amount/Variance are hidden; after restoring they come back. |

#### TC-CD-104 (3181): Another user or terminal of the branch during Close Day

Section 432 3, 5.4. Category Integration / State. DB check: SalWorkingDay, SalWorkOrder. Depends on e-20261222-082.

Preconditions: A second MAC1 user (or terminal) of branch Alshellah.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | User A opens Close Day on today; user B creates a WO at the same time. |  |
| 3 | User A clicks Close Day. |  |
| 4 | User B tries to save or pay the WO. | The WO of user B is either listed in Holding Vouchers before Close Day or refused after it with the no-open-day message; no document is saved on the closed day. |

#### TC-CD-106: Reopen does not ask for the opening values again

Section 6.1.4 (rev 128). Category Positive. DB check: SalWorkingDay, SalWorkingDayLog (D35).

Preconditions: AllowOpenCloseWorkingDay = Yes (Alshellah). Today's day closed, with an amount in Left in Drawer.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon (top left), then Open Day under Quick Access, and click Ok on the reopen message. |  |
| 3 | Read the Cash Register card on the Dashboard. |  |
| 4 | Run D35. | The day opens at once, no start balance screen appears. Opening Cash Balance and Opening Date and Time stay those of the first opening. The log has one new row for the reopen with user and time. |

#### TC-CD-107: Close and reopen the same day several times: one working day, one log row per action

Section 6.2; AC log. Category Positive / Repeated. DB check: SalWorkingDay, SalWorkingDayLog (D35).

Preconditions: AllowOpenCloseWorkingDay = Yes (Alshellah). Today open.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon, then Close Day; sign in with Username and Password (.env), open the day, and go through Holding Vouchers, Counted Payment and Cash Deposit to Close Day on the Lock panel. |  |
| 3 | Click the Menu icon (top left), then Open Day under Quick Access, and click Ok on the reopen message. |  |
| 4 | Repeat the close and the reopen at least five times. |  |
| 5 | Run D35. | There is one working day for the date. The log has one row per open, close and reopen, in the right order, each with user and date-time; no row is missing, repeated or changed. |

#### TC-CD-108: Day totals stay right after several closes

Section 5; 6.1. Category Data integrity. DB check: SalWorkingDay, SalWorkingDayLog (D35), SalWorkingDayPaymentCounted (D36), payments (D37).

Preconditions: AllowOpenCloseWorkingDay = Yes (Alshellah). A day closed at least twice, with sales between the closes.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon, then Close Day; sign in with Username and Password (.env), open the day, and go through Holding Vouchers, Counted Payment and Cash Deposit to Close Day on the Lock panel. |  |
| 3 | Compare the Z-Report with D37: opening + cash receipts - cash refunds. |  |
| 4 | Run D35 and D36. | The Z-Report and the saved day show the money of the whole day once: sold, returned, cash, other methods, and the deposit = the sum of the deposits of every close. There is one counted row per payment method. |

#### TC-CD-109: Second close after an exact count starts from Left in Drawer

Section 3; 6. Category Positive / Calculation. DB check: SalWorkingDay, SalWorkingDayLog (D35). Depends on e-20261223-007, 017.

Preconditions: AllowOpenCloseWorkingDay = Yes (Alshellah). Day closed with counted = system and an amount in Left in Drawer.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon (top left), then Open Day under Quick Access, and click Ok on the reopen message. |  |
| 3 | Make one cash sale. |  |
| 4 | Open Close Day and go to Counted Payment. | System amount of Cash = Left in Drawer of the close before + the cash sale. Expected Cash Balance on the Dashboard shows the same amount. |

#### TC-CD-110: Reopen after a close with cash over

Section 3; 6. Category Negative / Calculation. DB check: SalWorkingDay, SalWorkingDayLog (D35). Depends on e-20261223-018.

Preconditions: AllowOpenCloseWorkingDay = Yes (Alshellah). Day closed with counted more than system (over), and an amount in Left in Drawer.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon (top left), then Open Day under Quick Access, and click Ok on the reopen message. |  |
| 3 | Read Expected Cash Balance on the Dashboard. |  |
| 4 | Open Close Day and go to Counted Payment, count the cash that is really in the drawer. |  |
| 5 | Close the day and run D35. | The expected cash equals the cash left in the drawer at the close before. Counting that cash gives Match; the over amount of the earlier close is not shown a second time, and an empty drawer is never negative. Rule to be confirmed by the business. |

#### TC-CD-111: Reopen after a close with cash short

Section 3; 6. Category Negative / Calculation. DB check: SalWorkingDay, SalWorkingDayLog (D35). Depends on e-20261223-018.

Preconditions: AllowOpenCloseWorkingDay = Yes (Alshellah). Day closed with counted less than system (short), and an amount in Left in Drawer.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon (top left), then Open Day under Quick Access, and click Ok on the reopen message. |  |
| 3 | Read Expected Cash Balance on the Dashboard. |  |
| 4 | Open Close Day and go to Counted Payment, count the cash that is really in the drawer. |  |
| 5 | Close the day and run D35. | The expected cash equals the cash left in the drawer at the close before. Counting that cash gives Match; the short amount of the earlier close is not shown a second time. Rule to be confirmed by the business. |

#### TC-CD-112: Reopen and close again without any movement, after an exact count

Section 6. Category Boundary. DB check: SalWorkingDay, SalWorkingDayLog (D35), SalWorkingDayPaymentCounted (D36).

Preconditions: AllowOpenCloseWorkingDay = Yes (Alshellah). Day closed with counted = system and Left in Drawer 0.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon (top left), then Open Day under Quick Access, and click Ok on the reopen message. |  |
| 3 | Click the Menu icon, then Close Day; sign in with Username and Password (.env), open the day, and go through Holding Vouchers, Counted Payment and Cash Deposit to Close Day on the Lock panel. |  |
| 4 | Run D35 and D36. | System amount of Cash is 0.00, the day closes with 0.00, and the saved totals of the day do not change. |

#### TC-CD-113: Payment method other than cash is counted once over two closes

Section 2; 6. Category Data integrity. DB check: SalWorkingDay, SalWorkingDayLog (D35), SalWorkingDayPaymentCounted (D36). Business answer 27/12/2026: e-20261223-019.

Preconditions: AllowOpenCloseWorkingDay = Yes (Alshellah). Today open.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Make one Hala sale and close the day. |  |
| 3 | Click the Menu icon (top left), then Open Day under Quick Access, and click Ok on the reopen message. |  |
| 4 | Without a new Hala sale, open Close Day again, check Counted Payment, then close the day. |  |
| 5 | Run D36. | Hala is not shown again on Counted Payment in the second close, because it has no new sales after the reopen. The Z-Report and D36 show the Hala amount once after both closes. |

#### TC-CD-114: Kept Work Order can be used after the reopen and is in the next close

Section 6; Holding 1.3. Category Integration. DB check: SalWorkOrder (D34), payments (D37).

Preconditions: AllowOpenCloseWorkingDay = Yes (Alshellah). A pending Work Order kept (Keep for next day) in the first close of today.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon (top left), then Open Day under Quick Access, and click Ok on the reopen message. |  |
| 3 | Open Workorder, search the plate, continue and pay the Work Order in cash. |  |
| 4 | Close the day again. |  |
| 5 | Run D34 and D37. | The kept Work Order opens with its items, its invoice belongs to the reopened day, and the payment is in the next close. |

#### TC-CD-115: Cash refund on a reopened day

Section 6; Return Invoice. Category Integration. DB check: SalReturn WorkingDayID (D38). Depends on e-20261223-020.

Preconditions: AllowOpenCloseWorkingDay = Yes (Alshellah). A reopened day with a cash invoice of today, 50.00 or less (cash refund limit).

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Open Return Invoice, Full Return of the invoice, method Cash, and confirm. |  |
| 3 | Read Expected Cash Balance. |  |
| 4 | Run D38. | The return is saved on the reopened working day and Expected Cash Balance goes down by the refund. If a refund above the cash in the drawer must be refused is a question. |

#### TC-CD-116: A negative counted amount cannot close the day

Section 4. Category Negative / Validation. DB check: SalWorkingDay, SalWorkingDayLog (D35).

Preconditions: An open day whose system cash is negative.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Open Close Day and go to Counted Payment. |  |
| 3 | Click the copy icon of Cash, then Next, then Close Day. |  |
| 4 | Run D35. | The day is not closed ('Cash to deposit cannot be negative.') and no log row is saved. |

#### TC-CD-117: Close Day when no day is open

Section 3. Category Negative. DB check: SalWorkingDay, SalWorkingDayLog (D35).

Preconditions: All working days of the branch closed.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon, then Close Day. |  |
| 3 | Run D35. | 'No opened days' appears, no sign-in and no list are shown, and nothing is saved. |

#### TC-CD-118: Expected Cash Balance after the last open day is closed

Section 5; Dashboard. Category Integration. DB check: SalWorkingDay, SalWorkingDayLog (D35). Depends on e-20261223-016.

Preconditions: Only today open, with cash; the day is then closed with an amount in Left in Drawer.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Close the day. |  |
| 3 | Refresh the Dashboard and read Expected Cash Balance. | The balance matches the cash that stays in the drawer. Rule to be confirmed by the business. |

#### TC-CD-119: Reopen and second close by another user

Section 6.2. Category Alternative / Permission. DB check: SalWorkingDay, SalWorkingDayLog (D35).

Preconditions: AllowOpenCloseWorkingDay = Yes (Alshellah). Today closed by m98; a second user who may close the day.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Sign in as the second user, reopen the day and close it again. |  |
| 3 | Run D35. | The log shows the second user on the reopen and on the second close, and m98 on the first rows; Closed By on the Z-Report is the second user. |

#### TC-CD-120: HideNumpadfromClosingDay = No (default)

Section 10.1.5 (rev 129). Category Setting / Positive. DB check: GenSettingValueBranch (C3).

Preconditions: Setting not changed for Alshellah.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Open Close Day, go to Counted Payment and then to Cash Deposit. | The numpad is shown on both tabs. |

#### TC-CD-121: HideNumpadfromClosingDay = Yes

Section 10.1.5 (rev 129). Category Setting / Alternative. DB check: GenSettingValueBranch (C3).

Preconditions: Note the current value (C3).

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | In the Portal set HideNumpadfromClosingDay to Yes for Alshellah and refresh MAC1. |  |
| 3 | Open Close Day, go to Counted Payment and to Cash Deposit and type the amounts. |  |
| 4 | Set the value back. | The numpad is hidden in Close Day; amounts can still be typed with the keyboard and the day can be closed. After setting it back the numpad is shown again. |

#### TC-CD-122: Reopen a closed day that is not today

Section 6.1. Category State. DB check: SalWorkingDay, SalWorkingDayLog (D35). Depends on e-20261223-021.

Preconditions: AllowOpenCloseWorkingDay = Yes (Alshellah). Yesterday closed, today open or closed.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Look for a way to reopen the closed day of yesterday (Open Day, Close Day list). | Behaves as answered in the question: only today can be reopened, or the earlier day is reopened with the message of 6.1.4 and a log row. |

#### TC-CD-124: New sale with an already counted payment method after the reopen

Section 2; 6. Category Calculation / Data integrity. DB check: SalWorkingDayLog (D35), SalWorkingDayPaymentCounted (D36), with the date of the test day. Business answer 28/12/2026: e-20261227-011. Related Bug 3347.

Preconditions: AllowOpenCloseWorkingDay = Yes (Alshellah). Today open, with no Tasheel sale yet.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Make a sale of 1,180.00 paid with Tasheel. |  |
| 3 | Open Close Day, count Tasheel 1,180.00 on Counted Payment and close the day. |  |
| 4 | Run D36 and note the ID and the amounts of the Tasheel row. |  |
| 5 | Click the Menu icon (top left), then Open Day under Quick Access, and click Ok on the reopen message. |  |
| 6 | Make a new sale of 200.00 paid with Tasheel. |  |
| 7 | Open Close Day again, go to Counted Payment and read the Tasheel system amount. |  |
| 8 | Count Tasheel 200.00 and close the day. |  |
| 9 | Run D35 and D36. | In the second close, Counted Payment shows Tasheel 200.00 (only the new sale), and 200.00 counted is a Match. After the second close, D36 has one Tasheel row for the day with the same ID, updated to SystemAmount 1,380.00 and ActualAmount 1,380.00 (1,180.00 + 200.00). |
