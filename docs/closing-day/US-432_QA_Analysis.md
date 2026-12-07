# US-432 myShop POS Closing Day: QA Analysis

Story 432, state Resolved, Area Shop\myShop. Started 2026-12-07. Queries: QA-Database-Reference/Database-Queries/US-432-Closing-Day.sql (A1 to A10, Executed 2026-12-07).

## 1. Scope

| # | Section | In scope | Source |
|---|---|---|---|
| 1 | Permission and login (user and password, badge, offline PIN) | Yes | Description 1, 2; PIN in .env (user 2026-12-07) |
| 2 | Open days list, oldest first, closed one by one | Yes | Description 3, 4 |
| 3 | Holding Vouchers: Void, Complete, Keep (single and multiple) | Yes, invoices and WOs only | Development: Return and Transfer Vouchers not implemented |
| 4 | Counted Payment and cash calculator | Yes | Description 2 |
| 5 | Payment Details, Variance colours, Default value | Yes | Description 3 |
| 6 | Cash Deposit, Left in Drawer | Yes | Description 4 |
| 7 | Z-Report, note, print, block after closing, force closing of the previous day | Yes | Description 5 |
| 8 | Open and close the day several times | Yes | User 2026-12-07 (Alshellah branch: AllowOpenCloseWorkingDay = 1 Yes, A10) |
| 9 | Drawer opening reasons | Yes | Description 7 |
| 10 | Staff reminder | Yes | Description 9 |

## 2. Screen to database mapping (FKs from metadata, A3)

| Screen or action | Tables and columns | Link |
|---|---|---|
| Login, permission | SecLkpSystemPermission: CloseWorkingDay (8), EditNetAmountValue (10), OpenCashDrawer (13) | Role permissions |
| Open days list | SalWorkingDay (WorkingDayNumber, WorkingDayDate, BranchID, IsClosed, OpenSystemUserID) | FK_SalWorkingDay_GenBranch, FK_SalWorkingDay_SecSystemUser_OpenSystemUserID |
| Holding Vouchers | SalInvoice, SalWorkOrder, SalReturn by WorkingDayID | FK_SalInvoice_SalWorkingDay, FK_SalWorkOrder_SalWorkingDay, FK_SalReturn_SalWorkingDay |
| Keep | SalInvoice and SalWorkOrder: IsShiftedEOD, ShiftedFromWorkingDayID | FK_SalInvoice_SalWorkingDay_ShiftedFromWorkingDayID, FK_SalWorkOrder_SalWorkingDay_ShiftedFromWorkingDayID |
| Counted Payment (calculator) | SalWorkingDayCashCounted (CurrencyDenominationID, DenominationCount, DenominationAmount) | FKs to SalWorkingDay, GenLkpCurrency, GenLkpCurrencyDenomination |
| Payment Details, Cash Deposit, Z-Report | SalWorkingDay: CloseActualCashAmount, CloseSystemCashAmount, CloseDepositCashAmount, CloseLeftCashAmount, WorkingDayNote, CloseDate, CloseSystemUserID | FK_SalWorkingDay_SecSystemUser_CloseSystemUserID (column meaning Assumed, KB 5) |
| Open drawer reason | SalCashDrawerLog, SalCashDrawerLogReason, SalLkpCashDrawerReason (8 reasons) | FK_SalCashDrawerLog_SalWorkingDay, FK_SalCashDrawerLogReason_* |
| Bank deposit (later) | SalBankDeposit, SalBankDepositWorkingDay | FK_SalBankDepositWorkingDay_SalWorkingDay |
| Settings | GenLkpSetting (default), GenSettingValueCompany, GenSettingValueBranch, GenSettingValueTerminal, GenSettingValueUser | SettingID |

Indirect effects: Keep moves documents to the next day, so the POS Dashboard (US-214) totals and Expected Cash Balance for both days change; closing a day changes the Expected Cash Balance (KB 5 item 16, unclosed days); Left in Drawer feeds the next day opening balance (OpenBalanceCashAmount); Void and Complete change document status and possibly stock (stock chain and Executive Summary check needed).

## 3. Settings found (A4, A10)

| Setting | Default | Branch Alshellah | In story |
|---|---|---|---|
| AllowKeepPendingVouchersInEOD | 0 No (Yes, Yes with AC) | default | Yes |
| AllowOpenCloseWorkingDay | 2 No (1 Yes, 3 Yes with AC) | 1 Yes | Yes (no "before end of working time" option) |
| HideNetCash | 0 | 0 | Yes |
| EODStaffReminder, EODReminderTime (30), EODReminderByDay (Daily) | 0 | default | Yes |
| EODClosingType (Normal, Blind, SemiBlind) | Normal | default | Not in story |
| AllowNormalClosingIfDiscrepancy, AllowEODDiscrepancy (Per Day, Per Shift), EODDiscrepancyAmount | 0, 1, 0 | default | Not in story |
| AutoCloseDay, MustCloseDayBeforeOpening | 0 | default | Not in story (Development names AutoCloseDay) |
| WorkingDayMode Daily, StartTime 00:00, EndTime 23:59 | | default | Used by reminder |
| AllowUseLeftCashBalance, AllowVoidHoldingVoucher, ViewCloseDayScreen, ClosingReminderTime(ByDay) | | | In story, NOT found in the database |

## 4. Test data (A9)

Branch Alshellah has 24 open days (TO_11000017 of 2026-11-02 to TO_11000046 of 2026-12-07) with invoices and WOs. Two open days share one number (TO_11000030). No currency denominations are linked to the company (A8), so the cash calculator may show nothing.

## 5. Regression impact

| Area | Why | Regression scenario |
|---|---|---|
| POS Dashboard (US-214) | Reads SalWorkingDay, opening cash, Expected Cash from unclosed days | Dashboard values before and after closing and after Keep |
| Work Order and Invoice | New columns IsShiftedEOD, ShiftedFromWorkingDayID; transactions blocked after closing | Create WO and invoice on a new day after closing; kept WO completes on the next day |
| Open day (Register) | Left in Drawer becomes the next opening balance; force closing of the previous day | Open next day and check opening balance |
| Share Options (US-1041) | Z-Report printing uses share options | Print and share the Z-Report |
| Bank Deposit | SalBankDepositWorkingDay uses the closed day | Deposit linked to the closed day |
| Stock and Executive Summary | Void or Complete of pending documents | Stock chain and Executive Summary checks after Void and Complete |

Excluded: Return Voucher and Transfer Voucher in Holding Vouchers (not implemented, Development field).
