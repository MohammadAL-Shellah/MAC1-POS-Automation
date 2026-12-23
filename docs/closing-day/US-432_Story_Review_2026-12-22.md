# US-432 Closing Day and US-431 Opening Day: Story Review 2026-12-22

Review of the changes made to both stories since the test cases were uploaded on 2026-12-07, how the two stories depend on each other, and what Close Day changes on the other MAC1 screens. Database facts come from queries C1 to C6 of `QA-Database-Reference/Database-Queries/US-432-Closing-Day.sql`, run in SSMS on 2026-12-22 (ReadUser, QA - Company).

## 1. Changes in US-432 since 2026-12-07

| # | Revision | Change | Effect on testing |
|---|---|---|---|
| 1 | 121 (2026-12-17, Banan) | Description: "Add log for all actions in closing screen" | New cases TC-CD-067 to 069. SalWorkingDayLog exists and is written since 2026-12-17 (C6) |
| 2 | 127 (2026-12-22, Haitham) | Acceptance Criteria: related tables SalWorkingDay, SalCashDrawerLogReason, SalWorkingDayLog, SalWorkingDayPaymentCounted, SalCashDrawerLog | SalWorkingDayPaymentCounted does not exist in the QA database (C1): question e-20261222-076 |
| 3 | 108 to 126 | State moves (Resolved, Active, Resolved), delivery dates, Task 3048 "New Screen Design" (no text) | Re-check the screen labels on the next build before execution |
| 4 | Bugs 2471 to 2474 (2026-12-13) | Two decimals on Counted (2471 Closed), Keep setting with AC (2472 Resolved), Keep applied before Lock Day (2473 Resolved), action messages (2474 Closed) | New cases TC-CD-070 to 072; TC-CD-021 now checks that Keep is applied only after Lock Day |
| 5 | Sign-in | Since 2026-12-22 the Admin PIN is replaced by the MAC1 user name and password (story section 2) | TC-CD-003 to 007 rewritten; every case now signs in with the MAC1 user |
| 6 | US 2316 Phase II | WorkingDayMode Opened, cash transfer before EOD, EODClosingType variance check and discrepancy amount moved to Phase II | Question e-20261207-004 answered; these stay Not Tested in 432 |
| 7 | 128 (2026-12-23, Banan) | 6.1.4 Allow reopen: "open the day without entering the opening values again" | New cases TC-CD-106 to 119 and 122. Works on 1.2.610 |
| 8 | 129 (2026-12-23, Banan) | New 10.1.5 HideNumpadfromClosingDay (Yes/No (default)) | New cases TC-CD-120 and 121. The setting is not in the QA database on 1.2.610 (D39) |

## 2. Changes in US-431 Opening Day (revisions 85 to 95, 2026-12-15 and 16)

| # | Section | Now | Before |
|---|---|---|---|
| 1 | 1 | New working day decided by WorkingDayStartTime at branch, then company, then setting level | Without the level order |
| 2 | 4.2.1 | Lift in drawer = Left in Drawer of the last closed day, read only, shown by DisplayLiftCashBalance | "Drawer from last shift", always shown |
| 3 | 4.2.2 | Start Cash Balance by DisplayStartBalanceValue: Yes = Lift in drawer + DefaultStartCashBalanceAmount; No = 0 and the user types it | Several formulas by previous day state |
| 4 | 4.3.2 | The user can edit the start balance (permission EditStartBalance) | Edit only within an allowed range, calculator |
| 5 | Removed 4.3.3.2.1 | Closing a previous day while today is open no longer updates today's start balance | It did, with a message |
| 6 | Settings | DisplayLiftCashBalance (default No) replaces AllowUseLiftCashBalance | |
| 7 | History | Special history for all actions (user, time, terminal) | "log not supported yet" |

QA database values for Alshellah (C3): DefaultStartCashBalanceAmount 500, DisplayLiftCashBalance 1, DisplayStartBalanceValue 1, MustCloseDayBeforeOpening 0 (default), WorkingDayStartTime 00:00, EndTime 23:59. TillMode is not in the database (question e-20261222-082). Permission EditStartBalance is ID 7 (C4).

## 3. How the two stories connect

| # | Close Day (432) | Open Day (431) | Shared data | Cases |
|---|---|---|---|---|
| 1 | Cash Deposit: Left in Drawer | Lift in drawer and Start Cash Balance | SalWorkingDay.CloseLeftCashAmount of the last closed day, then OpenBalanceCashAmount of the new day | TC-CD-052, 074 to 077 |
| 2 | 5.5 force closing the previous day | 3.2 previous day not closed, MustCloseDayBeforeOpening, permission Close Working Day | SalWorkingDay.IsClosed | TC-CD-051, 079 to 082 |
| 3 | 1.3.7 Keep | The next day shows the kept vouchers | SalWorkOrder and SalInvoice IsShiftedEOD, ShiftedFromWorkingDayID, WorkingDayID | TC-CD-021, 024, 085 |
| 4 | 6 Reopen | Open Day not asked again for a reopened day | SalWorkingDay, SalWorkingDayLog | TC-CD-056 to 060, 069, 086 |
| 5 | Log for all actions | Special History | SalWorkingDayLog (one row per open and per close) | TC-CD-067 to 069 |
| 6 | Closing an old day while today is open | Rule removed in 431 | Today's OpenBalanceCashAmount | TC-CD-083 |
| 7 | 5.4 no transaction on a closed day | Cancel start balance: non-till mode | No open day | TC-CD-084, 087 to 090 |

Partially Verified from data (C5, C6), not yet from a screen: day 2026-12-06 closed with Left in Drawer 10.00 and the next day opened on 2026-12-08 with 110.00 (10 + default 100 at that time); since 2026-12-17 the openings are 500.00 (default 500). The 13/11 close at 22/12 01:26 and the 22/12 open at 01:28 are both in SalWorkingDayLog.

## 4. Effect of Close Day on the other screens

| # | Screen (menu) | What Close Day changes | Cases |
|---|---|---|---|
| 1 | POS Dashboard (Overview, WO info, Cash, Inventory, Executive Summary) | Expected Cash Balance and the Cash Register card drop the closed day; pending WO count after Void and Complete; stock and summary after Complete | TC-CD-047 to 049, 093, 094 |
| 2 | Workorder | No new WO and no payment without an open day; kept WOs show on the next day | TC-CD-024, 085, 087, 088 |
| 3 | Return Invoice | A return of a closed day's invoice goes to today; refused with no open day | TC-CD-089 |
| 4 | Purchase Invoice, Return Purchase Invoice, Stock Adjustment, Opening Balance | Behaviour with no open day is not written in the story | TC-CD-090 (question e-20261222-083) |
| 5 | Cash Deposit | The deposit links to the closed day (SalBankDepositWorkingDay) | TC-CD-091 |
| 6 | Vouchers List | Status after Void, Complete and Keep | TC-CD-092 |
| 7 | Customers & Vehicles | Visit history after Complete and Void | TC-CD-095 |
| 8 | Reports: End of Day, Daily Sales | Close values per day; invoice dates of completed and kept vouchers | TC-CD-096, 097 (draft e-20261222-005 already open on End of Day) |
| 9 | Sync and the Portal | The closed day reaches the server once, also after an offline close | TC-CD-098, 099 |
| 10 | Log Out, Exit Company | Leaving in the middle saves nothing | TC-CD-053, 100 |
| 11 | Any screen | The EOD reminder shows over it and opens Close Day | TC-CD-101 |
| 12 | Administration > Permissions | Close Working Day, Edit Net Amount Value, Open Cash Drawer reach Close Day after Sync | TC-CD-102 |
| 13 | Portal settings | AllowKeepPendingVouchersInEOD, HideNetCash reach MAC1 after Sync | TC-CD-103 |
| 14 | Second user or terminal | Documents saved while the day is being closed | TC-CD-104 |
| 15 | Open Day | Sections 2 and 3 above | TC-CD-074 to 086 |
| 16 | Share Options, printers | Z-Report print | TC-CD-046 (existing) |

## 5. Data findings in the QA database (2026-12-22)

| # | Finding | Classification | Query |
|---|---|---|---|
| 1 | SalWorkingDayLog has 13 columns (WorkingDayID, IsClosed, CreatedDate, SystemUserID, open and close amounts), FKs to SalWorkingDay and SecSystemUser | Verified (metadata) | C1, C2 |
| 2 | SalWorkingDayPaymentCounted, named in the AC, does not exist | Verified (metadata) | C1 |
| 3 | Open days that keep close amounts (TO_11000051 2,115.28, TO_11000050 820.00, TO_11000052 700.00, TO_11000046 1,299.99) | Partially Verified; probably reopened days, question e-20261222-077 | C5 |
| 4 | No closed day has rows in SalWorkingDayCashCounted | Partially Verified; question e-20261222-078 | C5 |
| 5 | Start balance = Left in Drawer of the last closed day + DefaultStartCashBalanceAmount | Partially Verified (2 days of data, no screen yet) | C5, C6 |

## 6. Test case changes (uploaded to Azure DevOps 2026-12-22)

| Kind | Cases |
|---|---|
| Updated | 53 of the 66 earlier cases: sign-in with user name and password, and the labels of build 1.2.610 |
| New | TC-CD-067 to 105 (39 cases, DevOps 3144 to 3182): story changes 067 to 073, Open Day integration 074 to 086, other screens 087 to 104, search and filter 105 |
| Not duplicated | The 19 Open Day cases 2967 to 2986 cover 431 on its own; the new cases cover the link with Close Day |
| Still Not Tested | Phase II items (US 2316); Return and Transfer Vouchers (not implemented); "Allowed before the end of working time" (option not in the database) |

## 7. Differences between the story and build 1.2.610

| # | Story | Screen | Entry |
|---|---|---|---|
| 1 | 4.3 Cash to Deposit always > 0 | Left in Drawer 2000 of 910.00 gives -1,090.00 and Close Day stays enabled (button not clicked) | Bug draft e-20261222-084 |
| 2 | 3.5 number of vouchers per method, 3.4.4 black when equal, 4.2.2 message | No voucher count, green Match, new hint text | Question e-20261222-085 |
