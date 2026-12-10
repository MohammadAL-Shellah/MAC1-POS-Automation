# US-432 myShop POS Closing Day: Test Cases

| Item | Value |
|---|---|
| Target | MAC One desktop, QA - Company, branch Alshellah |
| Status | Approved and uploaded 2026-12-07: plan 1882, requirement suite 2398 (story 432), IDs 2399 (TC-CD-001) to 2464 (TC-CD-066), map in US-432_Test_Cases_DevOps_IDs.json. 17 annotated POS and SSMS screenshots attached to TC-CD-005, 008, 013, 025, 026, 032, 038, 047, 053, 061 |
| Steps | Matched to the real screen on build 1.2.566 (906), 2026-12-07. Expected result only on the last step |
| SQL file | [US-432-Closing-Day.sql](../../QA-Database-Reference/Database-Queries/US-432-Closing-Day.sql) |
| Every transaction case | UI and DB evidence, stock chain check and Executive Summary check |

## Case list

| ID | Title | Story section | Category | Open question |
|---|---|---|---|---|
| **A. Access and login** | | | | |
| TC-CD-001 | Open Close Day with the Close Working Day permission | 1, 1.1.1 | Positive | Q 010 |
| TC-CD-002 | Block a user without the permission | 1.1.2 | Negative / Permission | Q 010 |
| TC-CD-003 | Log in with the valid PIN | 2, 2.1 | Positive |  |
| TC-CD-004 | Reject a wrong or empty PIN, and Cancel | 2 | Negative / Cancel |  |
| TC-CD-005 | Offline mode asks for the PIN and accepts the valid PIN | 2.2 | Alternative / Failure |  |
| TC-CD-006 | Offline mode rejects a wrong or empty PIN | 2.2 | Negative |  |
| TC-CD-007 | Admin user is not asked for a PIN (bugs 1452, 1733) | 1.1.1 | Regression retest |  |
| **B. Open days list** | | | | |
| TC-CD-008 | List all open days of the branch, oldest first | 3, 3.1, 4.1 | Positive |  |
| TC-CD-009 | Days of other branches are not listed (bug 1314) | 3 | Negative / Data |  |
| TC-CD-010 | Days must be closed in order | 4 | Negative / State |  |
| TC-CD-011 | Back from a selected day keeps the list and stays in Close Day (bugs 1192, 1198) | 4 | Regression retest |  |
| **C. Holding Vouchers** | | | | |
| TC-CD-012 | Pending vouchers show all details | 1.1, 1.2 | Positive / Data |  |
| TC-CD-013 | Day without pending vouchers | 1.6 | Alternative |  |
| TC-CD-014 | Void a single voucher, answer Yes | 1.3.2, 1.5.1 | Positive | Q 010 |
| TC-CD-015 | Void cancelled with No | 1.5.1 | Negative / Cancel |  |
| TC-CD-016 | Void several and all vouchers | 1.3.3 | Positive | Q 010 |
| TC-CD-017 | Void blocked for a user without void rights | 1.4.2 | Negative / Permission | Q 010 |
| TC-CD-018 | Complete a single voucher, answer Yes | 1.3.4, 1.5.2 | Positive / Integration |  |
| TC-CD-019 | Complete several vouchers (bug 1283) | 1.3.4 | Regression retest |  |
| TC-CD-020 | Keep hidden when the setting is No | 1.3.5, 1.4.1 | Negative / Setting |  |
| TC-CD-021 | Keep a single voucher to the next day | 1.3.5, 1.3.7.1, 1.5.3 | Positive / Integration |  |
| TC-CD-022 | Keep several vouchers | 1.3.6 | Positive |  |
| TC-CD-023 | Keep with access code | 1.4.1 | Alternative / Negative |  |
| TC-CD-024 | Kept WO is seen and completed on the next day | 1.3.7.2 | Integration |  |
| **D. Counted Payment** | | | | |
| TC-CD-025 | All payment types in system order | 2, 2.1 | Positive |  |
| TC-CD-026 | Count cash with the calculator | 2.2.1-2.2.3 | Positive | Q 015 |
| TC-CD-027 | Enter the total directly | 2.2.4 | Alternative |  |
| TC-CD-028 | Invalid counted values | 2.2 | Negative / Boundary | Q 016 |
| TC-CD-029 | Counted value on a method with zero calculated (bug 1194) | 2.2 | Regression retest |  |
| TC-CD-030 | HideNetCash = No goes to Payment Details | 2.3 | Setting |  |
| TC-CD-031 | HideNetCash = Yes skips Payment Details | 2.4 | Setting |  |
| **E. Counted Payment: Calculated and Variance (story Payment Details)** | | | | |
| TC-CD-032 | Net Cash, Counted and voucher count per payment type | 3.1-3.3, 3.5 | Positive / Data |  |
| TC-CD-033 | Deficit shown in red | 3.4, 3.4.2 | Positive / UI | Q 006 |
| TC-CD-034 | Cash-over shown in green | 3.4.3 | Positive / UI | Q 006 |
| TC-CD-035 | No variance shown in black | 3.4.4 | Boundary |  |
| TC-CD-036 | Default value copies Net Cash into Counted | 3.6 | Positive / Permission |  |
| TC-CD-037 | Counted locked without Edit Net Amount Value | 3.3.1 | Negative / Permission |  |
| **F. Cash Deposit** | | | | |
| TC-CD-038 | Total Cash and default deposit | 4.1-4.3 | Positive |  |
| TC-CD-039 | Leave cash in the drawer | 4.2.2, 4.3 | Positive | Q 011 |
| TC-CD-040 | Clear Left in Drawer recalculates the deposit (bugs 1774, 1775) | 4.3 | Regression retest |  |
| TC-CD-041 | Left in Drawer greater than Total, negative, or equal to Total | 4.2, 4.3 | Negative / Boundary | Q 007 |
| TC-CD-042 | Confirm without a Left value | 4.2.3 | Alternative |  |
| **G. Closing Report and close** | | | | |
| TC-CD-043 | Z-Report shows all fields | 5.1 | Positive / Data |  |
| TC-CD-044 | Variance hidden when the system value is hidden | 5.1.15 | Setting |  |
| TC-CD-045 | Add a note and confirm the close | 5.2, 5.3, 5.6 | Positive / Data |  |
| TC-CD-046 | Print the Z-Report after confirming (bug 1311) | 5.3.1 | Integration |  |
| TC-CD-047 | Expected Cash Balance before closing includes all open days | 5.4, 4.2.2 | Integration / Data | Q 020 |
| TC-CD-048 | Closing the oldest day updates Expected Cash Balance | 5.4, 4.2.2, 4.3 | Integration | Q 020 |
| TC-CD-049 | Close several old days in order and follow Expected Cash Balance | 4, 5.4 | Integration / State | Q 020 |
| TC-CD-050 | No transaction on a closed day | 5.4, 5.4.1 | Negative / State | Q 008 |
| TC-CD-051 | Next day forces closing the previous day | 5.5 | State | Q 012 |
| TC-CD-052 | Next opening balance equals Left in Drawer | 4.2.2 | Integration |  |
| TC-CD-053 | Leave midway: the day stays open | State / Cancel | Data integrity |  |
| TC-CD-054 | Connection lost while confirming | Failure | Failure / Recovery |  |
| TC-CD-055 | Close a day with zero values | Special case | Boundary | Q 007 |
| **H. Reopen and close again** | | | | |
| TC-CD-056 | Reopen a closed day when allowed | 6.1.4, 6.3 | Positive |  |
| TC-CD-057 | Reopen cancelled with No | 6.1.4 | Negative / Cancel |  |
| TC-CD-058 | Reopen blocked when the setting is No | 6.1.1 | Negative / Setting |  |
| TC-CD-059 | Reopen with access code | 6.1.2 | Alternative |  |
| TC-CD-060 | Close the reopened day again | 6, 6.2 | State / Integration |  |
| **I. Opening the drawer** | | | | |
| TC-CD-061 | Drawer reason is required, none preselected (bug 1313) | 7.1 | Positive / Negative |  |
| TC-CD-062 | Each drawer reason with a note is logged | 7.1.1-7.1.5 | Positive / Data |  |
| TC-CD-063 | Drawer blocked without Open Cash Drawer permission | 7 | Negative / Permission |  |
| **J. Reminder** | | | | |
| TC-CD-064 | Reminder popup and Close day button | 9.1.1, 9.2 | Positive | Q 012 |
| TC-CD-065 | Reminder OK closes the popup | 9.2.2.2 | Alternative |  |
| TC-CD-066 | No reminder when the setting is No | 9.1.2 | Negative / Setting |  |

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

## Screen observed on build 1.2.566 (906), 2026-12-07

| # | Element | Observed | Screenshot (raw) |
|---|---|---|---|
| 1 | Entry | Menu, Quick Access, Close Day | |
| 2 | Login | PIN is the only login (Q 017). Only "Enter Pin Code" dialog with "You're in offline mode. Please enter your valid PIN code." (shown while online), Cancel and Close Day. No user name, password or badge | TC-CD-005_ui_pin_dialog_raw.png |
| 3 | Days list | Title "Close a Working Day"; columns Date, Supervisor/cashier, Pending, Completed; oldest first; 2026-11-19 listed twice; 2026-11-17 by Role User | TC-CD-008_ui_open_days_list_raw.png |
| 4 | Steps | 1 Holding Vouchers, 2 Counted Payment, 3 Cash Deposit, 4 Summary Z-Report (no separate Payment Details step) | |
| 5 | Holding Vouchers | Select-all checkbox; Transaction Number, Type, Value, No. of items, Customer, Plate Number, Contract Number, By User, Transaction Date/Time; "There is no pending voucher"; Back, Next | TC-CD-013_ui_no_pending_voucher_raw.png |
| 6 | Counted Payment | Payment Type, No. of Vouchers, Calculated, Counted value, Variance, pencil (calculator); electronic counted prefilled; Mada Pay counted shows 4931.2199999999979; Cash Variance -628.00 red; Open Cash Drawer, Back, Next | TC-CD-025_ui_counted_payment_raw.png |
| 7 | Calculator | Total Value; Denomination, Qty, Subtotal; 500 to 5 (more below); Back, Confirm | TC-CD-026_ui_cash_calculator_raw.png |
| 8 | Drawer | Select Drawer Reason: 5 reasons, none selected, Reason Note, Cancel, Open Cash Drawer (disabled) | TC-CD-061_ui_drawer_reason_raw.png |
| 9 | Cash Deposit | Cash Deposit Details, date, Total Counted Cash, Left in Drawer, info note always shown, Cash to Deposit field, footer, Back, Lock Day | TC-CD-038_ui_cash_deposit_raw.png |
| 10 | Not seen yet | Summary Z-Report (after Lock Day), Void, Complete, Keep buttons (no pending vouchers), Default value | |

Screenshots in QA-Database-Reference/Screenshots/US-432-Closing-Day/raw/. Leaving the screen before Lock Day left the day open (query B1).

## Cases

### A. Access and login

#### TC-CD-001: Open Close Day with the Close Working Day permission

Section 1, 1.1.1. Category Positive. DB check: No DB impact. Depends on Q 010.

Preconditions: QA user role has Close Working Day (permission 8).

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon, then Close Day under Quick Access. | The Enter Pin Code dialog opens with Cancel and Close Day buttons; no permission message appears. |

#### TC-CD-002: Block a user without the permission

Section 1.1.2. Category Negative / Permission. DB check: No DB impact. Depends on Q 010.

Preconditions: A second user whose role does not have Close Working Day.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. Log in with the second user. |  |
| 2 | Open the Menu and click Close Day. | The message 'Sorry, you have not a permission to open this screen.' appears and the screen does not open. |

#### TC-CD-003: Log in with the valid PIN

Section 2, 2.1. Category Positive. DB check: No DB impact.

Preconditions: PIN from .env. MAC1 online.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon, then Close Day under Quick Access. |  |
| 3 | Type the valid PIN and click Close Day. | Close a Working Day opens with the list of open days. |

#### TC-CD-004: Reject a wrong or empty PIN, and Cancel

Section 2. Category Negative / Cancel. DB check: No DB impact.

Preconditions: MAC1 online.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon, then Close Day. |  |
| 3 | Click Close Day with the PIN empty. |  |
| 4 | Type a wrong PIN and click Close Day. |  |
| 5 | Click Cancel. | Empty and wrong PIN are refused with a message and the list does not open; Cancel closes the dialog and returns to the previous screen. |

#### TC-CD-005: Offline mode asks for the PIN and accepts the valid PIN

Section 2.2. Category Alternative / Failure. DB check: No DB impact until sync.

Preconditions: PIN from .env. Network cable or Wi-Fi off.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Disconnect the network. |  |
| 3 | Click the Menu icon, then Close Day. |  |
| 4 | Type the valid PIN and click Close Day. | Enter Pin Code shows 'You're in offline mode. Please enter your valid PIN code.'; the valid PIN opens Close a Working Day. (Build 1.2.566 shows this text also while online, Q 018.) |

#### TC-CD-006: Offline mode rejects a wrong or empty PIN

Section 2.2. Category Negative. DB check: No DB impact.

Preconditions: Network off.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Disconnect the network. |  |
| 3 | Open Close Day. |  |
| 4 | Confirm an empty PIN, then a wrong PIN. | Both are rejected and the list does not open. |

#### TC-CD-007: Admin user is not asked for a PIN (bugs 1452, 1733)

Section 1.1.1. Category Regression retest. DB check: No DB impact.

Preconditions: Admin user that has the permission.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. Log in as admin. |  |
| 2 | Open Close Day and log in. | No PIN request appears; the list of open days opens. |

### B. Open days list

#### TC-CD-008: List all open days of the branch, oldest first

Section 3, 3.1, 4.1. Category Positive. DB check: SalWorkingDay (query A9).

Preconditions: Branch Alshellah has open days (A9).

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon (top left), then Close Day under Quick Access; on Enter Pin Code type the PIN (.env) and click Close Day. |  |
| 3 | Compare the list with query A9 for branch Alshellah. | All open days of the branch show, oldest to newest, with columns Date, Supervisor/cashier, Pending and Completed, matching A9 (agreed design, Q 019 answered). |

#### TC-CD-009: Days of other branches are not listed (bug 1314)

Section 3. Category Negative / Data. DB check: SalWorkingDay.BranchID.

Preconditions: Other branches have open days (A9).

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon (top left), then Close Day under Quick Access; on Enter Pin Code type the PIN (.env) and click Close Day. |  |
| 3 | Look for day numbers of other branches (for example TO_12..., TO_5...). | Only days of branch Alshellah appear. |

#### TC-CD-010: Days must be closed in order

Section 4. Category Negative / State. DB check: SalWorkingDay.IsClosed.

Preconditions: At least two open days.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon (top left), then Close Day under Quick Access; on Enter Pin Code type the PIN (.env) and click Close Day. |  |
| 3 | Click a newer day while an older day is still open. | The newer day cannot be closed before the older one, as the story requires (same order, one by one). |

#### TC-CD-011: Back from a selected day keeps the list and stays in Close Day (bugs 1192, 1198)

Section 4. Category Regression retest. DB check: No DB impact.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon (top left), then Close Day under Quick Access; on Enter Pin Code type the PIN (.env) and click Close Day. |  |
| 3 | On Close a Working Day click the oldest day in the list (arrow on the right). |  |
| 4 | Click Back. |  |
| 5 | Click Back again on the list. | The list shows its days again (not empty); Back from the list does not open the company screen. |

### C. Holding Vouchers

#### TC-CD-012: Pending vouchers show all details

Section 1.1, 1.2. Category Positive / Data. DB check: SalInvoice, SalWorkOrder by WorkingDayID.

Preconditions: Oldest day has pending invoices and WOs with plate and contract.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon (top left), then Close Day under Quick Access; on Enter Pin Code type the PIN (.env) and click Close Day. |  |
| 3 | On Close a Working Day click the oldest day in the list (arrow on the right). |  |
| 4 | On step 1 Holding Vouchers compare each row with SalInvoice and SalWorkOrder of that day. | Each pending invoice and WO shows Transaction Number, Transaction Type, Transaction Value (not zero), No. of items, Customer, Plate Number, Contract Number, By User and Transaction Date/Time, all matching the database (bugs 1223, 1224, 1284). |

#### TC-CD-013: Day without pending vouchers

Section 1.6. Category Alternative. DB check: No DB impact.

Preconditions: An open day with no pending documents.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon (top left), then Close Day under Quick Access; on Enter Pin Code type the PIN (.env) and click Close Day. |  |
| 3 | Select that day. | Holding Vouchers shows 'There is no pending voucher' with Back and Next buttons. |

#### TC-CD-014: Void a single voucher, answer Yes

Section 1.3.2, 1.5.1. Category Positive. DB check: Document status, stock (stock chain), Executive Summary. Depends on Q 010.

Preconditions: A pending WO on the day. Executive Summary values noted.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon (top left), then Close Day under Quick Access; on Enter Pin Code type the PIN (.env) and click Close Day. |  |
| 3 | On Close a Working Day click the oldest day in the list (arrow on the right). |  |
| 4 | Select one pending WO and click Void. |  |
| 5 | Answer Yes. |  |
| 6 | Run the document status query, stock chain check and Executive Summary check. | 'Are you sure you want to delete the selected vouchers?' appears; after Yes the WO leaves the list and its status changes in the database. |

#### TC-CD-015: Void cancelled with No

Section 1.5.1. Category Negative / Cancel. DB check: No change.

Preconditions: A pending voucher.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon (top left), then Close Day under Quick Access; on Enter Pin Code type the PIN (.env) and click Close Day. |  |
| 3 | On Close a Working Day click the oldest day in the list (arrow on the right). |  |
| 4 | Select a voucher, click Void, answer No. | The voucher stays in the list and nothing changes in the database. |

#### TC-CD-016: Void several and all vouchers

Section 1.3.3. Category Positive. DB check: Document status of each. Depends on Q 010.

Preconditions: Three or more pending vouchers.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon (top left), then Close Day under Quick Access; on Enter Pin Code type the PIN (.env) and click Close Day. |  |
| 3 | On Close a Working Day click the oldest day in the list (arrow on the right). |  |
| 4 | Select two vouchers and Void, answer Yes. |  |
| 5 | Select all remaining and Void, answer Yes. | The selected vouchers, then all, leave the list and are voided in the database. |

#### TC-CD-017: Void blocked for a user without void rights

Section 1.4.2. Category Negative / Permission. DB check: No change. Depends on Q 010.

Preconditions: User without the void right (how it is set is Q 010).

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon (top left), then Close Day under Quick Access; on Enter Pin Code type the PIN (.env) and click Close Day. Use that user. |  |
| 3 | On Close a Working Day click the oldest day in the list (arrow on the right). |  |
| 4 | Try to void a voucher. | Void is not available or is refused. |

#### TC-CD-018: Complete a single voucher, answer Yes

Section 1.3.4, 1.5.2. Category Positive / Integration. DB check: Document status, invoice, stock, Executive Summary.

Preconditions: A pending WO on the day.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon (top left), then Close Day under Quick Access; on Enter Pin Code type the PIN (.env) and click Close Day. |  |
| 3 | On Close a Working Day click the oldest day in the list (arrow on the right). |  |
| 4 | Select one pending WO and click Complete. |  |
| 5 | Answer Yes. |  |
| 6 | Run status, stock chain and Executive Summary checks. | 'Are you sure you want to close the selected vouchers pending in the selected working day?' appears; after Yes the WO is completed on the selected day. |

#### TC-CD-019: Complete several vouchers (bug 1283)

Section 1.3.4. Category Regression retest. DB check: Document status.

Preconditions: Two pending vouchers.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon (top left), then Close Day under Quick Access; on Enter Pin Code type the PIN (.env) and click Close Day. |  |
| 3 | On Close a Working Day click the oldest day in the list (arrow on the right). |  |
| 4 | Select two vouchers. | Complete button is shown for the multiple selection and completes both after Yes. |

#### TC-CD-020: Keep hidden when the setting is No

Section 1.3.5, 1.4.1. Category Negative / Setting. DB check: GenSettingValueBranch (A10).

Preconditions: AllowKeepPendingVouchersInEOD = No.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon (top left), then Close Day under Quick Access; on Enter Pin Code type the PIN (.env) and click Close Day. |  |
| 3 | On Close a Working Day click the oldest day in the list (arrow on the right). | Keep buttons are not shown. |

#### TC-CD-021: Keep a single voucher to the next day

Section 1.3.5, 1.3.7.1, 1.5.3. Category Positive / Integration. DB check: SalWorkOrder IsShiftedEOD, ShiftedFromWorkingDayID, WorkingDayID.

Preconditions: AllowKeepPendingVouchersInEOD = Yes in the Portal. A pending WO.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon (top left), then Close Day under Quick Access; on Enter Pin Code type the PIN (.env) and click Close Day. |  |
| 3 | On Close a Working Day click the oldest day in the list (arrow on the right). |  |
| 4 | Select one WO and click Keep, answer Yes. |  |
| 5 | Query the WO. | 'Are you sure you want to keep the selected vouchers pending and move to the next working day?' appears; after Yes the WO moves to the next working day with a label; IsShiftedEOD = 1 and ShiftedFromWorkingDayID = closed day (bug 1232). |

#### TC-CD-022: Keep several vouchers

Section 1.3.6. Category Positive. DB check: Same columns per document.

Preconditions: Setting Yes. Pending WO and invoice.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon (top left), then Close Day under Quick Access; on Enter Pin Code type the PIN (.env) and click Close Day. |  |
| 3 | On Close a Working Day click the oldest day in the list (arrow on the right). |  |
| 4 | Select a WO and an invoice, click Keep, answer Yes. | Both move to the next working day with the label. |

#### TC-CD-023: Keep with access code

Section 1.4.1. Category Alternative / Negative. DB check: Same columns.

Preconditions: Setting = Yes with AC.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon (top left), then Close Day under Quick Access; on Enter Pin Code type the PIN (.env) and click Close Day. |  |
| 3 | On Close a Working Day click the oldest day in the list (arrow on the right). |  |
| 4 | Click Keep, enter a wrong code. |  |
| 5 | Enter the valid code. | Keep asks for an access code; the wrong code is refused, the valid code keeps the voucher. |

#### TC-CD-024: Kept WO is seen and completed on the next day

Section 1.3.7.2. Category Integration. DB check: SalWorkOrder, SalInvoice WorkingDayID, POS Dashboard.

Preconditions: A WO kept from a closed day.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. Open the next working day. |  |
| 2 | Open Work Orders. |  |
| 3 | Complete the kept WO and pay. | The next user sees the WO marked as shifted; its invoice belongs to the new day and the POS Dashboard counts it on that day. |

### D. Counted Payment

#### TC-CD-025: All payment types in system order

Section 2, 2.1. Category Positive. DB check: GenLkpPaymentMethod.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon (top left), then Close Day under Quick Access; on Enter Pin Code type the PIN (.env) and click Close Day. |  |
| 3 | On Close a Working Day click the oldest day in the list (arrow on the right). |  |
| 4 | Click Next to step 2 Counted Payment. | All payment types appear in the system sequence (on 1.2.566: Cash, Mada Pay, Visa, Mastercard, Hala; since 2026-12-10 the lookup is Cash, Credit Card, Al Rajhi Mokafaa, Tasheel, Hala, Tabby, Tamara, MISPay, stc Qitaf; whether Close Day lists Credit Card once or per card type is open, question PM-9) with No. of Vouchers, Calculated, Counted value and Variance. |

#### TC-CD-026: Count cash with the calculator

Section 2.2.1-2.2.3. Category Positive. DB check: SalWorkingDayCashCounted. Depends on Q 015.

Preconditions: Denominations set up for the company (Q 015).

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon (top left), then Close Day under Quick Access; on Enter Pin Code type the PIN (.env) and click Close Day. |  |
| 3 | On Close a Working Day click the oldest day in the list (arrow on the right). |  |
| 4 | On Counted Payment click the pencil on the Cash row; in the calculator type Qty for 500, 100 and 5, click Confirm. | Each Subtotal and the Total Value are calculated and Total Value goes to Counted value of Cash; no denomination is duplicated (bug 1193); rows saved after closing. |

#### TC-CD-027: Enter the total directly

Section 2.2.4. Category Alternative. DB check: SalWorkingDay.CloseActualCashAmount.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon (top left), then Close Day under Quick Access; on Enter Pin Code type the PIN (.env) and click Close Day. |  |
| 3 | On Close a Working Day click the oldest day in the list (arrow on the right). |  |
| 4 | On Counted Payment type the cash total in Counted value of the Cash row. | The total is accepted without denominations. |

#### TC-CD-028: Invalid counted values

Section 2.2. Category Negative / Boundary. DB check: No DB impact. Depends on Q 016.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon (top left), then Close Day under Quick Access; on Enter Pin Code type the PIN (.env) and click Close Day. |  |
| 3 | On Close a Working Day click the oldest day in the list (arrow on the right). |  |
| 4 | Try negative, letters, more than 3 decimals and a very large value. | Needs Clarification: validation rules are not in the story (Q 016). |

#### TC-CD-029: Counted value on a method with zero calculated (bug 1194)

Section 2.2. Category Regression retest. DB check: No DB impact.

Preconditions: A payment method with no transactions on the day.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon (top left), then Close Day under Quick Access; on Enter Pin Code type the PIN (.env) and click Close Day. |  |
| 3 | On Close a Working Day click the oldest day in the list (arrow on the right). |  |
| 4 | Enter a counted value on that method. | Behaviour matches the fix of bug 1194. |

#### TC-CD-030: HideNetCash = No goes to Payment Details

Section 2.3. Category Setting. DB check: GenSettingValueBranch.

Preconditions: HideNetCash = No (Alshellah, A10).

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon (top left), then Close Day under Quick Access; on Enter Pin Code type the PIN (.env) and click Close Day. |  |
| 3 | On Close a Working Day click the oldest day in the list (arrow on the right). |  |
| 4 | Fill Counted Payment and click Next. | Counted Payment shows the Calculated and Variance columns (Payment Details is part of Counted Payment on 1.2.566). |

#### TC-CD-031: HideNetCash = Yes skips Payment Details

Section 2.4. Category Setting. DB check: GenSettingValueBranch.

Preconditions: HideNetCash = Yes in the Portal.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon (top left), then Close Day under Quick Access; on Enter Pin Code type the PIN (.env) and click Close Day. |  |
| 3 | On Close a Working Day click the oldest day in the list (arrow on the right). |  |
| 4 | Fill Counted Payment and click Next. | Calculated and Variance are hidden; Next goes to Cash Deposit. |

### E. Counted Payment: Calculated and Variance (story Payment Details)

#### TC-CD-032: Net Cash, Counted and voucher count per payment type

Section 3.1-3.3, 3.5. Category Positive / Data. DB check: SalInvoiceReceiptPayment by day.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon (top left), then Close Day under Quick Access; on Enter Pin Code type the PIN (.env) and click Close Day. |  |
| 3 | On Close a Working Day click the oldest day in the list (arrow on the right). |  |
| 4 | On Counted Payment compare with queries B2 and B4. | No. of Vouchers and Calculated per type match the day's payments; Calculated Cash includes the opening balance (628.00 = 100 + 528 on TO_11000017, Q 020); electronic Counted values are prefilled with Calculated. |

#### TC-CD-033: Deficit shown in red

Section 3.4, 3.4.2. Category Positive / UI. DB check: No DB impact. Depends on Q 006.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon (top left), then Close Day under Quick Access; on Enter Pin Code type the PIN (.env) and click Close Day. |  |
| 3 | On Close a Working Day click the oldest day in the list (arrow on the right). |  |
| 4 | Count less cash than Net Cash. | Variance is negative (Counted - Calculated on 1.2.566, story says Net - Counted, Q 006) and shown in red. |

#### TC-CD-034: Cash-over shown in green

Section 3.4.3. Category Positive / UI. DB check: No DB impact. Depends on Q 006.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon (top left), then Close Day under Quick Access; on Enter Pin Code type the PIN (.env) and click Close Day. |  |
| 3 | On Close a Working Day click the oldest day in the list (arrow on the right). |  |
| 4 | Count more cash than Net Cash. | Variance shown in green. |

#### TC-CD-035: No variance shown in black

Section 3.4.4. Category Boundary. DB check: No DB impact.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon (top left), then Close Day under Quick Access; on Enter Pin Code type the PIN (.env) and click Close Day. |  |
| 3 | On Close a Working Day click the oldest day in the list (arrow on the right). |  |
| 4 | Count exactly Net Cash. | Variance 0 shown in black. |

#### TC-CD-036: Default value copies Net Cash into Counted

Section 3.6. Category Positive / Permission. DB check: No DB impact.

Preconditions: User with Edit Net Amount Value.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon (top left), then Close Day under Quick Access; on Enter Pin Code type the PIN (.env) and click Close Day. |  |
| 3 | On Close a Working Day click the oldest day in the list (arrow on the right). |  |
| 4 | Look for the Default value option on Counted Payment. | Counted is filled with Net Cash for each type. |

#### TC-CD-037: Counted locked without Edit Net Amount Value

Section 3.3.1. Category Negative / Permission. DB check: No DB impact.

Preconditions: User without Edit Net Amount Value.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon (top left), then Close Day under Quick Access; on Enter Pin Code type the PIN (.env) and click Close Day. |  |
| 3 | On Close a Working Day click the oldest day in the list (arrow on the right). |  |
| 4 | Try to edit Counted and use Default value. | Counted cannot be edited and Default value is not available. |

### F. Cash Deposit

#### TC-CD-038: Total Cash and default deposit

Section 4.1-4.3. Category Positive. DB check: SalWorkingDay deposit and left columns.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon (top left), then Close Day under Quick Access; on Enter Pin Code type the PIN (.env) and click Close Day. |  |
| 3 | On Close a Working Day click the oldest day in the list (arrow on the right). |  |
| 4 | Click Next to step 3 Cash Deposit. | Cash Deposit Details shows the day date, Total Counted Cash = counted cash, Left in Drawer empty, Cash to Deposit = Total, and the footer 'Cash to Deposit: x'. |

#### TC-CD-039: Leave cash in the drawer

Section 4.2.2, 4.3. Category Positive. DB check: CloseLeftCashAmount, CloseDepositCashAmount. Depends on Q 011.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon (top left), then Close Day under Quick Access; on Enter Pin Code type the PIN (.env) and click Close Day. |  |
| 3 | On Close a Working Day click the oldest day in the list (arrow on the right). |  |
| 4 | Type 50 in Left in Drawer. | The note 'The left amount will be added to the balance amount for the next working day.' is shown; Cash to Deposit = Total - 50. |

#### TC-CD-040: Clear Left in Drawer recalculates the deposit (bugs 1774, 1775)

Section 4.3. Category Regression retest. DB check: CloseDepositCashAmount.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon (top left), then Close Day under Quick Access; on Enter Pin Code type the PIN (.env) and click Close Day. |  |
| 3 | On Close a Working Day click the oldest day in the list (arrow on the right). |  |
| 4 | Enter Left 50, then clear it, then continue. | Cash to Deposit returns to Total Cash and the saved value is the new one. |

#### TC-CD-041: Left in Drawer greater than Total, negative, or equal to Total

Section 4.2, 4.3. Category Negative / Boundary. DB check: No DB impact. Depends on Q 007.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon (top left), then Close Day under Quick Access; on Enter Pin Code type the PIN (.env) and click Close Day. |  |
| 3 | On Close a Working Day click the oldest day in the list (arrow on the right). |  |
| 4 | Enter Left above Total, a negative value, then equal to Total. | Needs Clarification (Q 007): story says deposit always > 0. |

#### TC-CD-042: Confirm without a Left value

Section 4.2.3. Category Alternative. DB check: CloseLeftCashAmount = 0.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon (top left), then Close Day under Quick Access; on Enter Pin Code type the PIN (.env) and click Close Day. |  |
| 3 | On Close a Working Day click the oldest day in the list (arrow on the right). |  |
| 4 | Leave Left in Drawer empty and click Lock Day. | Lock Day is accepted and step 4 Summary Z-Report opens. |

### G. Closing Report and close

#### TC-CD-043: Z-Report shows all fields

Section 5.1. Category Positive / Data. DB check: SalWorkingDay, SalInvoice, SalReturn, payments.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon (top left), then Close Day under Quick Access; on Enter Pin Code type the PIN (.env) and click Close Day. |  |
| 3 | On Close a Working Day click the oldest day in the list (arrow on the right). |  |
| 4 | Click Lock Day and compare step 4 Summary Z-Report with the database. | Opening and closing date/time and user, number of transactions, sold, returned, net sales, returned to company qty, starting cash, collected per method, left in drawer, cash to deposit, variance, first and last invoice all show and match (bug 1315). |

#### TC-CD-044: Variance hidden when the system value is hidden

Section 5.1.15. Category Setting. DB check: No DB impact.

Preconditions: HideNetCash = Yes.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon (top left), then Close Day under Quick Access; on Enter Pin Code type the PIN (.env) and click Close Day. |  |
| 3 | On Close a Working Day click the oldest day in the list (arrow on the right). |  |
| 4 | Click Lock Day. | On Summary Z-Report the system value and Variance are not shown. |

#### TC-CD-045: Add a note and confirm the close

Section 5.2, 5.3, 5.6. Category Positive / Data. DB check: SalWorkingDay IsClosed, close columns, WorkingDayNote, SalWorkingDayCashCounted.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon (top left), then Close Day under Quick Access; on Enter Pin Code type the PIN (.env) and click Close Day. |  |
| 3 | On Close a Working Day click the oldest day in the list (arrow on the right). |  |
| 4 | Click Lock Day, type a note on Summary Z-Report and confirm. |  |
| 5 | Query the day. | The day is closed: IsClosed = 1, close user, date, amounts and note saved and equal to the screens. |

#### TC-CD-046: Print the Z-Report after confirming (bug 1311)

Section 5.3.1. Category Integration. DB check: No DB impact.

Preconditions: Share options with printing (US-1041).

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon (top left), then Close Day under Quick Access; on Enter Pin Code type the PIN (.env) and click Close Day. |  |
| 3 | On Close a Working Day click the oldest day in the list (arrow on the right). |  |
| 4 | Confirm the close. | The print message appears per share options and the report prints. |

#### TC-CD-047: Expected Cash Balance before closing includes all open days

Section 5.4, 4.2.2. Category Integration / Data. DB check: SalWorkingDay, receipts, returns, deposits (query B5). Depends on Q 020.

Preconditions: Branch Alshellah has open days from 2026-11-02 (B5).

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | On POS Dashboard, Overview, note Expected Cash Balance on the Cash Register card (screenshot). |  |
| 3 | Run query B5 and compare. | Expected Cash Balance equals the cash of all days not closed (opening, cash received, cash refunded, deposits), as B5 adds them up. On 2026-12-07 09:25 the card shows 18,625.05 and B5 gives 16,171.16 (gap under Q 020). |

#### TC-CD-048: Closing the oldest day updates Expected Cash Balance

Section 5.4, 4.2.2, 4.3. Category Integration. DB check: SalWorkingDay close columns, POS Dashboard. Depends on Q 020.

Preconditions: Expected Cash Balance noted (previous case).

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon (top left), then Close Day under Quick Access; on Enter Pin Code type the PIN (.env) and click Close Day. |  |
| 3 | On Close a Working Day click the oldest day in the list (arrow on the right). |  |
| 4 | Count the cash on Counted Payment, type a Left in Drawer value, click Lock Day and finish the Z-Report. |  |
| 5 | Open POS Dashboard and note Expected Cash Balance (screenshot). |  |
| 6 | Run queries B5 and B1 for the closed day. | The closed day leaves the Close Day list; Expected Cash Balance no longer counts the closed day's cash except Left in Drawer, so it drops by that day's Cash to Deposit; the Dashboard matches B5. |

#### TC-CD-049: Close several old days in order and follow Expected Cash Balance

Section 4, 5.4. Category Integration / State. DB check: SalWorkingDay, POS Dashboard. Depends on Q 020.

Preconditions: At least three old open days.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Close the next two oldest days one by one, noting Expected Cash Balance on the Dashboard after each (screenshots). |  |
| 3 | Run query B5 after each close. | After each close Expected Cash Balance drops by the closed day's Cash to Deposit and the remaining open days still add up to the Dashboard value. |

#### TC-CD-050: No transaction on a closed day

Section 5.4, 5.4.1. Category Negative / State. DB check: SalInvoice, SalWorkOrder WorkingDayID. Depends on Q 008.

Preconditions: Today's day closed.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Try to create a WO and an invoice. | Needs Clarification (Q 008) on whether it is blocked or moved to the next day; nothing is saved on the closed day. |

#### TC-CD-051: Next day forces closing the previous day

Section 5.5. Category State. DB check: SalWorkingDay. Depends on Q 012.

Preconditions: Previous day still open.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. next day, log in. | The system forces the user to close the previous day. |

#### TC-CD-052: Next opening balance equals Left in Drawer

Section 4.2.2. Category Integration. DB check: SalWorkingDay.OpenBalanceCashAmount.

Preconditions: Day closed with Left in Drawer 50.

| # | Action | Expected result |
|---|---|---|
| 1 | Open the next working day. | Opening balance includes the 50 left in the drawer. |

#### TC-CD-053: Leave midway: the day stays open

Section State / Cancel. Category Data integrity. DB check: SalWorkingDay unchanged.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon (top left), then Close Day under Quick Access; on Enter Pin Code type the PIN (.env) and click Close Day. |  |
| 3 | On Close a Working Day click the oldest day in the list (arrow on the right). |  |
| 4 | Go to Cash Deposit, then click the back arrow (top left) without Lock Day. |  |
| 5 | Run query B1. | IsClosed = 0 and no counted rows are saved. |

#### TC-CD-054: Connection lost while confirming

Section Failure. Category Failure / Recovery. DB check: SalWorkingDay, sync.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon (top left), then Close Day under Quick Access; on Enter Pin Code type the PIN (.env) and click Close Day. |  |
| 3 | On Close a Working Day click the oldest day in the list (arrow on the right). |  |
| 4 | Disconnect the network just before Confirm, confirm, reconnect. | No partial close: the day is either fully closed after sync or still open, with no duplicate rows. |

#### TC-CD-055: Close a day with zero values

Section Special case. Category Boundary. DB check: SalWorkingDay amounts 0. Depends on Q 007.

Preconditions: An open day with no transactions and no cash.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon (top left), then Close Day under Quick Access; on Enter Pin Code type the PIN (.env) and click Close Day. |  |
| 3 | Select the empty day and finish all tabs with 0. | The day closes with zero values. |

### H. Reopen and close again

#### TC-CD-056: Reopen a closed day when allowed

Section 6.1.4, 6.3. Category Positive. DB check: SalWorkingDay, SalCashDrawerLogReason 7.

Preconditions: AllowOpenCloseWorkingDay = Yes (Alshellah).

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Reopen today's closed day, answer Yes. |  |
| 3 | Query the days and the log. | 'The working day was closed, are you sure you want to reopen it?' appears; after Yes the day is open, the previous close is flagged canceled/removed, and the log has the operation. |

#### TC-CD-057: Reopen cancelled with No

Section 6.1.4. Category Negative / Cancel. DB check: No change.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Reopen, answer No. | The day stays closed. |

#### TC-CD-058: Reopen blocked when the setting is No

Section 6.1.1. Category Negative / Setting. DB check: No change.

Preconditions: Setting = No.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Try to reopen. | Reopening is prevented. |

#### TC-CD-059: Reopen with access code

Section 6.1.2. Category Alternative. DB check: SalWorkingDay.

Preconditions: Setting = Yes with AC.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Reopen, wrong code, then valid code. | Wrong code refused; valid code reopens. |

#### TC-CD-060: Close the reopened day again

Section 6, 6.2. Category State / Integration. DB check: SalWorkingDay, log.

Preconditions: A reopened day with one new invoice.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Close the day again through all tabs. | The new close includes the new invoice; both closes are in the log with user and date/time. |

### I. Opening the drawer

#### TC-CD-061: Drawer reason is required, none preselected (bug 1313)

Section 7.1. Category Positive / Negative. DB check: SalLkpCashDrawerReason.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon (top left), then Close Day under Quick Access; on Enter Pin Code type the PIN (.env) and click Close Day. |  |
| 3 | On Close a Working Day click the oldest day in the list (arrow on the right). |  |
| 4 | On Counted Payment click Open Cash Drawer. | Select Drawer Reason shows five reasons (Count Payment In Cash Box, Add Cash To Cash Box, Remove Cash From Cash Box, Take Money To Deposit, Left Cash In Drawer), none selected, an optional Reason Note, and Open Cash Drawer disabled until a reason is chosen. |

#### TC-CD-062: Each drawer reason with a note is logged

Section 7.1.1-7.1.5. Category Positive / Data. DB check: SalCashDrawerLog, SalCashDrawerLogReason.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon (top left), then Close Day under Quick Access; on Enter Pin Code type the PIN (.env) and click Close Day. |  |
| 3 | On Close a Working Day click the oldest day in the list (arrow on the right). |  |
| 4 | Click Open Cash Drawer five times, choose one reason each, type a note and click Open Cash Drawer. |  |
| 5 | Query the log. | Five log rows with the right reason, user, note and working day. |

#### TC-CD-063: Drawer blocked without Open Cash Drawer permission

Section 7. Category Negative / Permission. DB check: No log row.

Preconditions: User without Open Cash Drawer (13).

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Click the Menu icon (top left), then Close Day under Quick Access; on Enter Pin Code type the PIN (.env) and click Close Day. |  |
| 3 | On Close a Working Day click the oldest day in the list (arrow on the right). |  |
| 4 | Click Open Cash Drawer. | The drawer does not open and no log row is written. |

### J. Reminder

#### TC-CD-064: Reminder popup and Close day button

Section 9.1.1, 9.2. Category Positive. DB check: No DB impact. Depends on Q 012.

Preconditions: EODStaffReminder = Yes, EODReminderTime = 30, Working Day End Time set 35 minutes ahead.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Wait until 30 minutes before the end time. |  |
| 3 | Click Close day. | 'Closing day reminder: It's time to perform end-of-day procedures. Please complete all transactions.' appears with Close day and OK; Close day opens Close Day. |

#### TC-CD-065: Reminder OK closes the popup

Section 9.2.2.2. Category Alternative. DB check: No DB impact.

Preconditions: Same as above.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | When the reminder appears click OK. | The popup closes and nothing else happens. |

#### TC-CD-066: No reminder when the setting is No

Section 9.1.2. Category Negative / Setting. DB check: No DB impact.

Preconditions: EODStaffReminder = No.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, confirm company QA - Company and branch Alshellah on the header. |  |
| 2 | Wait past the reminder time. | No reminder appears. |
