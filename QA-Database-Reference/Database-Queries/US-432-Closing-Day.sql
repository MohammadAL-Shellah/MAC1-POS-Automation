-- =====================================================================
-- Story US-432  myShop POS - Closing Day (MacOne app)
-- Environment: QA/Test database on qadb.minerets.com,55009 (ReadUser), read only (SELECT queries only)
-- Pick the company database in SSMS before running (no database prefix in queries).
-- Note 2026-12-10: Mada, Visa and Master are now card types of one Credit Card method (ID 2); results written before
--   that date name the old methods. See US-2469 Q11 to Q15.
-- Scope notes: Development field: SalWorkingDay, SalCashDrawerLog (new), SalWorkOrder/SalInvoice IsShiftedEOD +
--   ShiftedFromWorkingDayID, EOD settings in GenLkpSetting/GenLkpSettingOption, permissions in SecLkpSystemPermission.
--   Return Voucher and Transfer Voucher not implemented. Section 6 (reopen) in scope (user, 2026-12-07).
-- Format: every query has Test case, Purpose, Expected and Status (README.md, "Query block format").
-- Status: Written = in the file, Executed = run in SSMS, Verified = result matched the screen.
-- Created 2026-12-07. Build: read from System & Devices > About before execution.
-- =====================================================================

-- =====================================================================
-- Section A: Schema discovery (screen-to-database mapping)   |   2026-12-07
-- =====================================================================

-- A1
-- Test case: Preparation (mapping)
-- Purpose  : Columns of the working day, cash drawer log and closing related tables.
-- Expected : SalWorkingDay, SalCashDrawerLog and any other table holding EOD, closing, counted or deposit data.
-- Status   : Executed 2026-12-07 (sqlcmd, ReadUser, QA-Company DB)
SELECT c.TABLE_NAME, c.COLUMN_NAME, c.DATA_TYPE, c.IS_NULLABLE
FROM INFORMATION_SCHEMA.COLUMNS c
WHERE c.TABLE_NAME LIKE '%WorkingDay%'
   OR c.TABLE_NAME LIKE '%CashDrawer%'
   OR c.TABLE_NAME LIKE '%EOD%'
   OR c.TABLE_NAME LIKE '%Closing%'
   OR c.TABLE_NAME LIKE '%Denomination%'
   OR c.TABLE_NAME LIKE '%BankDeposit%'
ORDER BY c.TABLE_NAME, c.ORDINAL_POSITION;
GO

-- A2
-- Test case: Preparation (mapping)
-- Purpose  : Columns added for Keep (carry to next day) on documents.
-- Expected : IsShiftedEOD and ShiftedFromWorkingDayID on SalInvoice and SalWorkOrder (Development field).
-- Status   : Executed 2026-12-07 (sqlcmd, ReadUser, QA-Company DB)
SELECT c.TABLE_NAME, c.COLUMN_NAME, c.DATA_TYPE, c.IS_NULLABLE
FROM INFORMATION_SCHEMA.COLUMNS c
WHERE c.COLUMN_NAME LIKE '%Shifted%'
   OR c.COLUMN_NAME LIKE '%WorkingDay%'
ORDER BY c.TABLE_NAME, c.COLUMN_NAME;
GO

-- A3
-- Test case: Preparation (mapping)
-- Purpose  : Foreign keys around the working day and cash drawer log, from metadata (never from column names alone).
-- Expected : FK list with SalWorkingDay or SalCashDrawerLog as parent or child.
-- Status   : Executed 2026-12-07 (sqlcmd, ReadUser, QA-Company DB)
SELECT fk.name                                                    AS FK_Name,
       OBJECT_NAME(fk.parent_object_id)                           AS Child_Table,
       COL_NAME(fkc.parent_object_id, fkc.parent_column_id)       AS Child_Column,
       OBJECT_NAME(fk.referenced_object_id)                       AS Parent_Table,
       COL_NAME(fkc.referenced_object_id, fkc.referenced_column_id) AS Parent_Column
FROM sys.foreign_keys fk
JOIN sys.foreign_key_columns fkc ON fkc.constraint_object_id = fk.object_id
WHERE OBJECT_NAME(fk.parent_object_id)     LIKE '%WorkingDay%'
   OR OBJECT_NAME(fk.referenced_object_id) LIKE '%WorkingDay%'
   OR OBJECT_NAME(fk.parent_object_id)     LIKE '%CashDrawer%'
   OR OBJECT_NAME(fk.referenced_object_id) LIKE '%CashDrawer%'
ORDER BY Parent_Table, Child_Table;
GO

-- A4
-- Test case: Preparation (settings)
-- Purpose  : EOD settings and their options as stored in the database.
-- Expected : AllowOpenCloseWorkingDay, HideNetCash, AutoCloseDay, AllowEODDiscrepancy, keep, left cash and reminder settings.
-- Status   : Executed 2026-12-07 (sqlcmd, ReadUser, QA-Company DB)
SELECT s.ID, s.SettingCode, s.SettingName, s.SettingValue AS CurrentValue,
       o.SettingOptionCode, o.SettingOptionName, o.SettingValue AS OptionValue
FROM GenLkpSetting s
LEFT JOIN GenLkpSettingOption o ON o.SettingID = s.ID
WHERE s.SettingCode LIKE '%EOD%'      OR s.SettingCode LIKE '%WorkingDay%' OR s.SettingCode LIKE '%NetCash%'
   OR s.SettingCode LIKE '%CloseDay%' OR s.SettingCode LIKE '%LeftCash%'   OR s.SettingCode LIKE '%Reminder%'
   OR s.SettingCode LIKE '%Keep%'     OR s.SettingCode LIKE '%Pending%'    OR s.SettingCode LIKE '%Discrepancy%'
   OR s.SettingCode LIKE '%Holding%'  OR s.SettingCode LIKE '%Closing%'
ORDER BY s.SettingCode, o.ID;
GO

-- A5
-- Test case: Preparation (permissions)
-- Purpose  : Permissions of the story.
-- Expected : ViewCloseDayScreen, EditNetAmountValue, AllowVoidHoldingVoucher (and ViewTransferFundScreen).
-- Status   : Executed 2026-12-07 (sqlcmd, ReadUser, QA-Company DB)
SELECT p.ID, p.SystemPermissionCode, p.SystemPermissionName
FROM SecLkpSystemPermission p
WHERE p.SystemPermissionCode LIKE '%CloseDay%'       OR p.SystemPermissionCode LIKE '%NetAmount%'
   OR p.SystemPermissionCode LIKE '%HoldingVoucher%' OR p.SystemPermissionCode LIKE '%TransferFund%'
   OR p.SystemPermissionCode LIKE '%WorkingDay%'     OR p.SystemPermissionCode LIKE '%Drawer%';
GO

-- A6
-- Test case: Preparation (drawer reasons, section 7)
-- Purpose  : Reasons offered when opening the cash drawer during EOD.
-- Expected : Five reasons of section 7.1 (count, add cash, remove cash, take to deposit, left in drawer).
-- Status   : Executed 2026-12-07 (sqlcmd, ReadUser, QA-Company DB)
SELECT r.ID, r.CashDrawerReasonCode, r.CashDrawerReasonName
FROM SalLkpCashDrawerReason r
ORDER BY r.ID;
GO

-- A7
-- Test case: Preparation (settings)
-- Purpose  : Tables that hold the company or branch value of a setting (the lookup holds only the default).
-- Expected : A company/branch setting table with SettingID.
-- Status   : Executed 2026-12-07 (sqlcmd, ReadUser, QA-Company DB)
SELECT c.TABLE_NAME, c.COLUMN_NAME
FROM INFORMATION_SCHEMA.COLUMNS c
WHERE c.COLUMN_NAME = 'SettingID'
ORDER BY c.TABLE_NAME;
GO

-- A8
-- Test case: Preparation (counted payment)
-- Purpose  : Denominations of the company currency used by the cash calculator.
-- Expected : Bills and coins with their values; none duplicated (bug 1193).
-- Status   : Executed 2026-12-07 (sqlcmd, ReadUser, QA-Company DB)
SELECT d.ID, d.CurrencyDenominationCode, d.CurrencyDenominationName, d.CurrencyDenominationValue
FROM GenCompanyCurrencyDenomination cd
JOIN GenLkpCurrencyDenomination d ON d.ID = cd.CurrencyDenominationID
ORDER BY d.CurrencyDenominationValue DESC;
GO

-- A9
-- Test case: Preparation (current data)
-- Purpose  : Working days per branch, open or closed, with the number of documents in each.
-- Expected : Open days (IsClosed = 0) ordered oldest to newest, as the Close Day list should show them.
-- Status   : Executed 2026-12-07 (sqlcmd, ReadUser, QA-Company DB)
SELECT b.BranchName, w.WorkingDayNumber, w.WorkingDayDate, w.IsClosed, w.OpenDate, w.CloseDate,
       (SELECT COUNT(*) FROM SalInvoice   i WHERE i.WorkingDayID = w.ID) AS Invoices,
       (SELECT COUNT(*) FROM SalWorkOrder o WHERE o.WorkingDayID = w.ID) AS WorkOrders,
       (SELECT COUNT(*) FROM SalReturn    r WHERE r.WorkingDayID = w.ID) AS Returns
FROM SalWorkingDay w
LEFT JOIN GenBranch b ON b.ID = w.BranchID
WHERE w.IsClosed = 0
ORDER BY b.BranchName, w.WorkingDayDate;
GO

-- A10
-- Test case: Preparation (settings)
-- Purpose  : Values of the EOD settings set at company, branch, terminal or user level (they override the lookup default).
-- Expected : One row per level that sets a value; the value MAC1 uses comes from the most specific level.
-- Status   : Executed 2026-12-07 (sqlcmd, ReadUser, QA-Company DB)
SELECT 'Company' AS SettingLevel, NULL AS BranchName, s.SettingCode, v.SettingValue, v.ModifiedOn
FROM GenSettingValueCompany v
JOIN GenLkpSetting s ON s.ID = v.SettingID
WHERE s.ID IN (15, 21, 22, 23, 33, 34, 35, 36, 37, 38, 39, 40, 41, 42, 47, 54)
UNION ALL
SELECT 'Branch', b.BranchName, s.SettingCode, v.SettingValue, v.ModifiedOn
FROM GenSettingValueBranch v
JOIN GenLkpSetting s ON s.ID = v.SettingID
LEFT JOIN GenBranch b ON b.ID = v.BranchID
WHERE s.ID IN (15, 21, 22, 23, 33, 34, 35, 36, 37, 38, 39, 40, 41, 42, 47, 54)
ORDER BY SettingCode, SettingLevel, BranchName;
GO

-- =====================================================================
-- Section B: Screen walkthrough before upload   |   2026-12-07   |   Build 1.2.566 (906)
-- =====================================================================

-- B1
-- Test case: TC-CD-009, TC-CD-051 (left midway)
-- Purpose  : State of the oldest open day of branch Alshellah after opening and leaving the screen without Lock Day.
-- Expected : TO_11000017 (2026-11-02) still IsClosed = 0, no counted rows, no drawer log rows.
-- Status   : Verified 2026-12-07 (IsClosed 0, 0 counted rows, 0 log rows after leaving the screen)
SELECT w.WorkingDayNumber, w.WorkingDayDate, w.IsClosed, w.ModifiedOn,
       (SELECT COUNT(*) FROM SalWorkingDayCashCounted c WHERE c.WorkingDayID = w.ID) AS CountedRows,
       (SELECT COUNT(*) FROM SalCashDrawerLog l         WHERE l.WorkingDayID = w.ID) AS DrawerLogRows
FROM SalWorkingDay w
JOIN GenBranch b ON b.ID = w.BranchID
WHERE b.BranchName = 'Alshellah' AND w.WorkingDayNumber = 'TO_11000017';
GO

-- B2
-- Test case: TC-CD-026, TC-CD-033
-- Purpose  : Payments per method of day TO_11000017, to compare with No. of Vouchers and Calculated on Counted Payment.
-- Expected : Cash 2 vouchers 628.00, Mada Pay 1 voucher 4,931.22 (screen 2026-12-07).
-- Status   : Executed 2026-12-07 (sqlcmd, ReadUser, QA-Company DB)
SELECT pm.PaymentMethodName,
       COUNT(DISTINCT r.ID) AS Vouchers,
       SUM(p.PaymentAmount) AS Amount
FROM SalInvoiceReceiptPayment p
JOIN SalInvoiceReceipt r  ON r.ID  = p.InvoiceReceiptID
JOIN SalInvoiceReceiptInvoice ri ON ri.InvoiceReceiptID = r.ID
JOIN SalInvoice i         ON i.ID  = ri.InvoiceID
JOIN SalWorkingDay w      ON w.ID  = i.WorkingDayID
JOIN GenLkpPaymentMethod pm ON pm.ID = p.PaymentMethodID
WHERE w.WorkingDayNumber = 'TO_11000017'
GROUP BY pm.PaymentMethodName;
GO

-- B3
-- Test case: TC-CD-009
-- Purpose  : Who opened each open day of Alshellah (list shows "Role User" for 2026-11-17) and the two rows of 2026-11-19.
-- Expected : Supervisor/cashier on the list = opening user.
-- Status   : Executed 2026-12-07 (sqlcmd, ReadUser, QA-Company DB)
SELECT w.WorkingDayNumber, w.WorkingDayDate, u.UserName, u.FullName, w.OpenDate
FROM SalWorkingDay w
JOIN GenBranch b ON b.ID = w.BranchID
JOIN SecSystemUser u ON u.ID = w.OpenSystemUserID
WHERE b.BranchName = 'Alshellah' AND w.IsClosed = 0 AND w.WorkingDayDate BETWEEN '2026-11-17' AND '2026-11-19'
ORDER BY w.WorkingDayDate, w.OpenDate;
GO

-- B4
-- Test case: TC-CD-033
-- Purpose  : Opening amounts of day TO_11000017, to explain Calculated Cash 628.00 on screen vs 528.00 cash receipts (B2). The day has no returns (A9).
-- Expected : If OpenBalanceCashAmount = 100, Calculated Cash = opening balance + cash received (to confirm with the business).
-- Status   : Executed 2026-12-07 (sqlcmd, ReadUser, QA-Company DB)
SELECT w.WorkingDayNumber, w.OpenActualCashAmount, w.OpenSystemCashAmount, w.OpenBalanceCashAmount
FROM SalWorkingDay w
WHERE w.WorkingDayNumber = 'TO_11000017';
GO

-- B5
-- Test case: TC-CD-032 (Calculated Cash), TC-CD-047 (Dashboard after closing), new Expected Cash cases
-- Purpose  : Cash per open working day of branch Alshellah (opening + cash received - cash refunded - deposits),
--            with a running total oldest to newest, to compare with Expected Cash Balance on the POS Dashboard
--            (18,625.05 at 09:25 on 2026-12-07) and with Calculated Cash on Counted Payment for each day.
-- Expected : User 2026-12-07: Expected Cash Balance carries the cash of earlier open days; closing a day should
--            remove that day's cash (less Left in Drawer) from it. Exact formula to confirm (KB section 5 item 16).
-- Status   : Executed 2026-12-07 09:30: 24 open days, RunningNet 16,071.16 + today's opening 100 = 16,171.16;
--            Dashboard 18,625.05 (gap 2,453.89, not explained yet). Day DayCash = Calculated Cash (628.00 for TO_11000017).
WITH OpenDays AS (
    SELECT w.ID, w.WorkingDayNumber, w.WorkingDayDate, w.OpenDate, w.OpenBalanceCashAmount AS Opening
    FROM SalWorkingDay w
    JOIN GenBranch b ON b.ID = w.BranchID
    WHERE b.BranchName = 'Alshellah' AND w.IsClosed = 0
),
CashIn AS (
    SELECT i.WorkingDayID, SUM(p.PaymentAmount) AS Amount
    FROM SalInvoiceReceiptPayment p
    JOIN SalInvoiceReceiptInvoice ri ON ri.InvoiceReceiptID = p.InvoiceReceiptID
    JOIN SalInvoice i               ON i.ID = ri.InvoiceID
    JOIN GenLkpPaymentMethod m      ON m.ID = p.PaymentMethodID
    WHERE m.PaymentMethodName = 'Cash'
    GROUP BY i.WorkingDayID
),
CashOut AS (
    SELECT r.WorkingDayID, SUM(p.PaymentAmount) AS Amount
    FROM SalReturnReceiptPayment p
    JOIN SalReturnReceiptReturn rr ON rr.ReturnReceiptID = p.ReturnReceiptID
    JOIN SalReturn r               ON r.ID = rr.ReturnID
    JOIN GenLkpPaymentMethod m     ON m.ID = p.PaymentMethodID
    WHERE m.PaymentMethodName = 'Cash'
    GROUP BY r.WorkingDayID
),
Deposits AS (
    SELECT d.WorkingDayID, SUM(d.DepositAmount) AS Amount
    FROM SalBankDepositWorkingDay d
    GROUP BY d.WorkingDayID
)
SELECT o.WorkingDayNumber, CONVERT(varchar(16), o.OpenDate, 120) AS Opened,
       o.Opening,
       ISNULL(ci.Amount, 0) AS CashIn,
       ISNULL(co.Amount, 0) AS CashOut,
       ISNULL(dp.Amount, 0) AS Deposited,
       o.Opening + ISNULL(ci.Amount, 0) - ISNULL(co.Amount, 0) AS DayCash,
       SUM(ISNULL(ci.Amount, 0) - ISNULL(co.Amount, 0) - ISNULL(dp.Amount, 0))
           OVER (ORDER BY o.OpenDate ROWS UNBOUNDED PRECEDING) AS RunningNet
FROM OpenDays o
LEFT JOIN CashIn   ci ON ci.WorkingDayID = o.ID
LEFT JOIN CashOut  co ON co.WorkingDayID = o.ID
LEFT JOIN Deposits dp ON dp.WorkingDayID = o.ID
ORDER BY o.OpenDate;
GO

-- B6
-- Test case: TC-CD-047
-- Purpose  : Find the 2,453.89 gap between B5 (16,171.16) and Expected Cash Balance 18,625.05.
--            Rule (user 2026-12-07): Expected Cash = cash of the working days not closed.
-- Expected : One combination of the parts below equals 18,625.05.
-- Status   : Written
WITH OpenDays AS (
    SELECT w.ID FROM SalWorkingDay w JOIN GenBranch b ON b.ID = w.BranchID
    WHERE b.BranchName = 'Alshellah' AND w.IsClosed = 0
)
SELECT 'A1 openings of open days' AS Item, SUM(w.OpenBalanceCashAmount) AS Amount
FROM SalWorkingDay w WHERE w.ID IN (SELECT ID FROM OpenDays)
UNION ALL
SELECT 'A2 cash in, invoices of open days', SUM(p.PaymentAmount)
FROM SalInvoiceReceiptPayment p
JOIN SalInvoiceReceiptInvoice ri ON ri.InvoiceReceiptID = p.InvoiceReceiptID
JOIN SalInvoice i ON i.ID = ri.InvoiceID
JOIN GenLkpPaymentMethod m ON m.ID = p.PaymentMethodID
WHERE m.PaymentMethodName = 'Cash' AND i.WorkingDayID IN (SELECT ID FROM OpenDays)
UNION ALL
SELECT 'A3 cash out, returns of open days', SUM(p.PaymentAmount)
FROM SalReturnReceiptPayment p
JOIN SalReturnReceiptReturn rr ON rr.ReturnReceiptID = p.ReturnReceiptID
JOIN SalReturn r ON r.ID = rr.ReturnID
JOIN GenLkpPaymentMethod m ON m.ID = p.PaymentMethodID
WHERE m.PaymentMethodName = 'Cash' AND r.WorkingDayID IN (SELECT ID FROM OpenDays)
UNION ALL
SELECT 'B1 cash receipts of the branch, all days', SUM(p.PaymentAmount)
FROM SalInvoiceReceiptPayment p
JOIN SalInvoiceReceipt rc ON rc.ID = p.InvoiceReceiptID
JOIN GenBranch b ON b.ID = rc.BranchID
JOIN GenLkpPaymentMethod m ON m.ID = p.PaymentMethodID
WHERE m.PaymentMethodName = 'Cash' AND b.BranchName = 'Alshellah'
UNION ALL
SELECT 'B2 cash refunds of the branch, all days', SUM(p.PaymentAmount)
FROM SalReturnReceiptPayment p
JOIN SalReturnReceipt rc ON rc.ID = p.ReturnReceiptID
JOIN GenBranch b ON b.ID = rc.BranchID
JOIN GenLkpPaymentMethod m ON m.ID = p.PaymentMethodID
WHERE m.PaymentMethodName = 'Cash' AND b.BranchName = 'Alshellah'
UNION ALL
SELECT 'C1 closed days: count', COUNT(*)
FROM SalWorkingDay w JOIN GenBranch b ON b.ID = w.BranchID
WHERE b.BranchName = 'Alshellah' AND w.IsClosed = 1
UNION ALL
SELECT 'C2 closed days: left in drawer', SUM(w.CloseLeftCashAmount)
FROM SalWorkingDay w JOIN GenBranch b ON b.ID = w.BranchID
WHERE b.BranchName = 'Alshellah' AND w.IsClosed = 1
UNION ALL
SELECT 'D1 cash receipts with no invoice link', SUM(p.PaymentAmount)
FROM SalInvoiceReceiptPayment p
JOIN SalInvoiceReceipt rc ON rc.ID = p.InvoiceReceiptID
JOIN GenBranch b ON b.ID = rc.BranchID
JOIN GenLkpPaymentMethod m ON m.ID = p.PaymentMethodID
WHERE m.PaymentMethodName = 'Cash' AND b.BranchName = 'Alshellah'
  AND NOT EXISTS (SELECT 1 FROM SalInvoiceReceiptInvoice ri WHERE ri.InvoiceReceiptID = rc.ID);
GO

-- B7
-- Test case: TC-CD-047
-- Purpose  : Recalculate Expected Cash without counting a payment twice when one receipt pays several invoices
--            (B6 A2 18,006.05 is 500.00 above B5). Part 1 lists such receipts; part 2 gives the totals.
-- Expected : Openings + cash in (each payment once) - cash out = Expected Cash Balance 18,625.05 (Dashboard 09:25).
-- Status   : Written
WITH OpenDays AS (
    SELECT w.ID FROM SalWorkingDay w JOIN GenBranch b ON b.ID = w.BranchID
    WHERE b.BranchName = 'Alshellah' AND w.IsClosed = 0
)
SELECT rc.InvoiceReceiptNumber,
       COUNT(DISTINCT ri.InvoiceID)    AS LinkedInvoices,
       COUNT(DISTINCT i.WorkingDayID)  AS WorkingDays,
       COUNT(od.ID)                    AS LinksToOpenDays
FROM SalInvoiceReceipt rc
JOIN SalInvoiceReceiptInvoice ri ON ri.InvoiceReceiptID = rc.ID
JOIN SalInvoice i ON i.ID = ri.InvoiceID
LEFT JOIN OpenDays od ON od.ID = i.WorkingDayID
GROUP BY rc.InvoiceReceiptNumber
HAVING COUNT(DISTINCT ri.InvoiceID) > 1;

WITH OpenDays AS (
    SELECT w.ID FROM SalWorkingDay w JOIN GenBranch b ON b.ID = w.BranchID
    WHERE b.BranchName = 'Alshellah' AND w.IsClosed = 0
),
CashInOnce AS (
    SELECT DISTINCT p.ID, p.PaymentAmount
    FROM SalInvoiceReceiptPayment p
    JOIN SalInvoiceReceiptInvoice ri ON ri.InvoiceReceiptID = p.InvoiceReceiptID
    JOIN SalInvoice i ON i.ID = ri.InvoiceID
    JOIN GenLkpPaymentMethod m ON m.ID = p.PaymentMethodID
    WHERE m.PaymentMethodName = 'Cash' AND i.WorkingDayID IN (SELECT ID FROM OpenDays)
),
CashOutOnce AS (
    SELECT DISTINCT p.ID, p.PaymentAmount
    FROM SalReturnReceiptPayment p
    JOIN SalReturnReceiptReturn rr ON rr.ReturnReceiptID = p.ReturnReceiptID
    JOIN SalReturn r ON r.ID = rr.ReturnID
    JOIN GenLkpPaymentMethod m ON m.ID = p.PaymentMethodID
    WHERE m.PaymentMethodName = 'Cash' AND r.WorkingDayID IN (SELECT ID FROM OpenDays)
)
SELECT 'Openings'        AS Item, SUM(w.OpenBalanceCashAmount) AS Amount FROM SalWorkingDay w WHERE w.ID IN (SELECT ID FROM OpenDays)
UNION ALL
SELECT 'Cash in (once)',  SUM(PaymentAmount) FROM CashInOnce
UNION ALL
SELECT 'Cash out (once)', SUM(PaymentAmount) FROM CashOutOnce
UNION ALL
SELECT 'Expected = Openings + In - Out',
       (SELECT SUM(w.OpenBalanceCashAmount) FROM SalWorkingDay w WHERE w.ID IN (SELECT ID FROM OpenDays))
     + (SELECT SUM(PaymentAmount) FROM CashInOnce)
     - (SELECT SUM(PaymentAmount) FROM CashOutOnce);
GO

-- =====================================================================
-- Section C: Story update review 432 + 431 (Open Day) integration   |   2026-12-22
-- 432 rev 121 (2026-12-17): "Add log for all actions in closing screen"; rev 127 AC lists SalWorkingDayLog and
-- SalWorkingDayPaymentCounted. 431 revs 85-94 (2026-12-15/16): Lift in drawer, DisplayLiftCashBalance,
-- DisplayStartbalanceValue, DefaultStartCashBalanceAmount, EditStartBalance, MustCloseDayBeforeOpening.
-- =====================================================================

-- C1
-- Test case: Preparation (mapping, story update)
-- Purpose  : Columns of the two tables new in the 432 AC (rev 127): the working day log and the payment counted table.
-- Expected : SalWorkingDayLog and SalWorkingDayPaymentCounted exist with their columns (other AC tables are mapped in A1).
-- Status   : Executed 2026-12-22 in SSMS (ReadUser, QA - Company), screenshot US432_db_Cn_raw.png
SELECT c.TABLE_NAME, c.ORDINAL_POSITION, c.COLUMN_NAME, c.DATA_TYPE, c.IS_NULLABLE
FROM INFORMATION_SCHEMA.COLUMNS c
WHERE c.TABLE_NAME IN ('SalWorkingDayLog', 'SalWorkingDayPaymentCounted')
ORDER BY c.TABLE_NAME, c.ORDINAL_POSITION;
GO

-- C2
-- Test case: Preparation (mapping, story update)
-- Purpose  : Foreign keys of the new tables, from metadata.
-- Expected : SalWorkingDayLog and SalWorkingDayPaymentCounted link to SalWorkingDay (and to users or payment methods).
-- Status   : Executed 2026-12-22 in SSMS (ReadUser, QA - Company), screenshot US432_db_Cn_raw.png
SELECT fk.name AS FK_Name,
       OBJECT_NAME(fk.parent_object_id) AS Child_Table, COL_NAME(fkc.parent_object_id, fkc.parent_column_id) AS Child_Column,
       OBJECT_NAME(fk.referenced_object_id) AS Parent_Table, COL_NAME(fkc.referenced_object_id, fkc.referenced_column_id) AS Parent_Column
FROM sys.foreign_keys fk
JOIN sys.foreign_key_columns fkc ON fkc.constraint_object_id = fk.object_id
WHERE OBJECT_NAME(fk.parent_object_id) IN ('SalWorkingDayLog', 'SalWorkingDayPaymentCounted')
   OR OBJECT_NAME(fk.referenced_object_id) IN ('SalWorkingDayLog', 'SalWorkingDayPaymentCounted')
ORDER BY Child_Table, Child_Column;
GO

-- C3
-- Test case: Preparation (settings, 431 + 432)
-- Purpose  : Open Day and Close Day settings after the story changes, with the branch value of Alshellah.
-- Expected : DisplayLiftCashBalance, DisplayStartbalanceValue, DefaultStartCashBalanceAmount, MustCloseDayBeforeOpening,
--            WorkingDayStartTime/EndTime, TillMode, AllowKeepPendingVouchersInEOD, AllowOpenCloseWorkingDay, HideNetCash.
-- Status   : Executed 2026-12-22 in SSMS (ReadUser, QA - Company), screenshot US432_db_Cn_raw.png
SELECT s.ID, s.SettingCode, s.SettingValue AS DefaultValue,
       (SELECT TOP 1 v.SettingValue FROM GenSettingValueCompany v WHERE v.SettingID = s.ID) AS CompanyValue,
       (SELECT TOP 1 v.SettingValue FROM GenSettingValueBranch v JOIN GenBranch b ON b.ID = v.BranchID
         WHERE v.SettingID = s.ID AND b.BranchName = 'Alshellah') AS AlshellahValue,
       STUFF((SELECT ', ' + o.SettingOptionName + '=' + o.SettingValue FROM GenLkpSettingOption o WHERE o.SettingID = s.ID FOR XML PATH('')), 1, 2, '') AS Options
FROM GenLkpSetting s
WHERE s.SettingCode LIKE '%Lift%' OR s.SettingCode LIKE '%StartBalance%' OR s.SettingCode LIKE '%StartCash%'
   OR s.SettingCode LIKE '%WorkingDay%' OR s.SettingCode LIKE '%CloseDay%' OR s.SettingCode LIKE '%Till%'
   OR s.SettingCode LIKE '%EOD%' OR s.SettingCode LIKE '%NetCash%' OR s.SettingCode LIKE '%LeftCash%'
   OR s.SettingCode LIKE '%Keep%' OR s.SettingCode LIKE '%Discrepancy%' OR s.SettingCode LIKE '%Opening%'
ORDER BY s.SettingCode;
GO

-- C4
-- Test case: Preparation (permissions, 431 + 432)
-- Purpose  : Permissions of both stories after the changes.
-- Expected : CloseWorkingDay, EditNetAmountValue, OpenCashDrawer, EditStartBalance, OpenWorkingDay (or similar).
-- Status   : Executed 2026-12-22 in SSMS (ReadUser, QA - Company), screenshot US432_db_Cn_raw.png
SELECT p.ID, p.SystemPermissionCode, p.SystemPermissionName
FROM SecLkpSystemPermission p
WHERE p.SystemPermissionCode LIKE '%Day%' OR p.SystemPermissionCode LIKE '%Balance%' OR p.SystemPermissionCode LIKE '%Drawer%'
   OR p.SystemPermissionCode LIKE '%NetAmount%' OR p.SystemPermissionCode LIKE '%Void%' OR p.SystemPermissionCode LIKE '%Holding%'
ORDER BY p.ID;
GO

-- C5
-- Test case: Preparation (current data)
-- Purpose  : Working days of Alshellah now (open and closed), with close amounts and rows in the new tables.
-- Expected : Closed days have IsClosed = 1 and close amounts; log and payment counted rows exist for closed days.
-- Status   : Executed 2026-12-22 in SSMS (ReadUser, QA - Company), screenshot US432_db_Cn_raw.png
SELECT w.WorkingDayNumber, CONVERT(varchar(10), w.WorkingDayDate, 120) AS DayDate, w.IsClosed,
       CONVERT(varchar(16), w.OpenDate, 120) AS Opened, CONVERT(varchar(16), w.CloseDate, 120) AS Closed,
       w.OpenBalanceCashAmount, w.CloseSystemCashAmount, w.CloseActualCashAmount, w.CloseDepositCashAmount, w.CloseLeftCashAmount,
       (SELECT COUNT(*) FROM SalWorkingDayCashCounted c WHERE c.WorkingDayID = w.ID) AS CashCountedRows,
       (SELECT COUNT(*) FROM SalCashDrawerLog l WHERE l.WorkingDayID = w.ID) AS DrawerLogRows
FROM SalWorkingDay w
JOIN GenBranch b ON b.ID = w.BranchID
WHERE b.BranchName = 'Alshellah'
ORDER BY w.WorkingDayDate DESC, w.OpenDate DESC;
GO

-- C6
-- Test case: Preparation (log, 432 "Add log for all actions in closing screen", 6.2, 6.3)
-- Purpose  : Open and close history of the Alshellah days in SalWorkingDayLog, newest first, with the user.
-- Expected : One row per open and per close (IsClosed 0 or 1) with the amounts of that moment; reopen visible as a new row.
-- Status   : Executed 2026-12-22 in SSMS (ReadUser, QA - Company), screenshot US432_db_Cn_raw.png
SELECT TOP 40 w.WorkingDayNumber, CONVERT(varchar(10), w.WorkingDayDate, 120) AS DayDate,
       l.IsClosed, CONVERT(varchar(19), l.CreatedDate, 120) AS LogTime, u.UserName,
       l.OpenBalanceCashAmount, l.CloseSystemCashAmount, l.CloseActualCashAmount, l.CloseDepositCashAmount, l.CloseLeftCashAmount,
       w.IsClosed AS DayIsClosedNow
FROM SalWorkingDayLog l
JOIN SalWorkingDay w ON w.ID = l.WorkingDayID
JOIN GenBranch b ON b.ID = w.BranchID
LEFT JOIN SecSystemUser u ON u.ID = l.SystemUserID
WHERE b.BranchName = 'Alshellah'
ORDER BY l.CreatedDate DESC;
GO

-- C7
-- Test case: TC-CD-053, TC-CD-061
-- Purpose  : Day 2026-11-16 after the walkthrough of build 1.2.610 (counted 910, Left 2000 typed, drawer opened without a reason, left with the back arrow).
-- Expected : IsClosed = 0, all close amounts 0, no counted rows, no drawer log rows, no working day log rows from 2026-12-22 for this day.
-- Status   : Verified 2026-12-22 in SSMS (ReadUser, QA - Company): IsClosed 0, amounts 0, no counted, drawer or log rows
SELECT w.WorkingDayNumber, CONVERT(varchar(10), w.WorkingDayDate, 120) AS DayDate, w.IsClosed,
       w.OpenBalanceCashAmount, w.CloseSystemCashAmount, w.CloseActualCashAmount, w.CloseDepositCashAmount, w.CloseLeftCashAmount,
       (SELECT COUNT(*) FROM SalWorkingDayCashCounted c WHERE c.WorkingDayID = w.ID) AS CountedRows,
       (SELECT COUNT(*) FROM SalCashDrawerLog l WHERE l.WorkingDayID = w.ID) AS DrawerLogRows,
       (SELECT COUNT(*) FROM SalWorkingDayLog g WHERE g.WorkingDayID = w.ID) AS DayLogRows, w.ModifiedOn
FROM SalWorkingDay w
JOIN GenBranch b ON b.ID = w.BranchID
WHERE b.BranchName = 'Alshellah' AND w.WorkingDayDate = '2026-11-16';
GO

-- =====================================================================
-- Section D: Execution of the test cases   |   2026-12-23   |   Build 1.2.610 (950)
-- =====================================================================

-- D1
-- Test case: TC-CD-001 (mapping: how a user gets a permission)
-- Purpose  : Security tables that link users, roles and permissions, with their foreign keys.
-- Expected : A path from SecSystemUser to SecLkpSystemPermission through a role table.
-- Status   : Executed 2026-12-23 in SSMS (ReadUser, QA - Company): 6 rows, no foreign key from a user to a role
SELECT OBJECT_NAME(f.parent_object_id) AS ChildTable, COL_NAME(c.parent_object_id, c.parent_column_id) AS ChildColumn,
       OBJECT_NAME(f.referenced_object_id) AS ParentTable, COL_NAME(c.referenced_object_id, c.referenced_column_id) AS ParentColumn
FROM sys.foreign_keys f
JOIN sys.foreign_key_columns c ON c.constraint_object_id = f.object_id
WHERE OBJECT_NAME(f.referenced_object_id) IN ('SecLkpSystemPermission', 'SecRole', 'SecSystemUser')
  AND OBJECT_NAME(f.parent_object_id) LIKE 'Sec%'
  AND COL_NAME(c.parent_object_id, c.parent_column_id) NOT LIKE '%CreatedBy%'
  AND COL_NAME(c.parent_object_id, c.parent_column_id) NOT LIKE '%ModifiedBy%'
ORDER BY ParentTable, ChildTable;
GO

-- D2
-- Test case: TC-CD-001 (mapping: how a user gets a permission)
-- Purpose  : Columns of the user, role and role permission tables found with D1.
-- Expected : A role column on the user (or user branch) table and the role column of SecSystemRolePagePermission.
-- Status   : Executed 2026-12-23 in SSMS (ReadUser, QA - Company): no role column on SecSystemUser; SecSystemRolePagePermission has RoleID
SELECT c.TABLE_NAME, STRING_AGG(CONVERT(varchar(max), c.COLUMN_NAME), ', ') WITHIN GROUP (ORDER BY c.ORDINAL_POSITION) AS ColumnNames
FROM INFORMATION_SCHEMA.COLUMNS c
WHERE c.TABLE_NAME IN ('SecSystemUserBranch', 'SecSystemRolePagePermission', 'SecSystemRole')
   OR (c.TABLE_NAME LIKE 'Sec%Role%' AND c.COLUMN_NAME LIKE '%ID')
   OR (c.TABLE_NAME = 'SecSystemUser' AND (c.COLUMN_NAME LIKE '%Role%' OR c.COLUMN_NAME LIKE '%UserName%' OR c.COLUMN_NAME LIKE '%Admin%'))
GROUP BY c.TABLE_NAME
ORDER BY c.TABLE_NAME;
GO

-- D3
-- Test case: TC-CD-001, TC-CD-003
-- Purpose  : Open working days of Alshellah, oldest first, to compare with the Opened Working Days list and to prove nothing changed.
-- Expected : Same rows before and after the cases; the list on screen shows the same days in the same order.
-- Status   : Executed 2026-12-23 11:32 in SSMS (ReadUser, QA - Company), before TC-CD-003: 28 open days, screenshot TC-CD-003_db_D3_before.png; 12:04 after it: 28, screenshot TC-CD-003_db_D3_after.png
SELECT COUNT(*) OVER () AS OpenDays, w.WorkingDayNumber, CONVERT(varchar(10), w.WorkingDayDate, 120) AS DayDate, w.IsClosed,
       CONVERT(varchar(16), w.OpenDate, 120) AS Opened, w.OpenBalanceCashAmount, CONVERT(varchar(19), w.ModifiedOn, 120) AS ModifiedOn,
       (SELECT COUNT(*) FROM SalWorkingDayLog l WHERE l.WorkingDayID = w.ID) AS LogRows
FROM SalWorkingDay w
JOIN GenBranch b ON b.ID = w.BranchID
WHERE b.BranchName = 'Alshellah' AND w.IsClosed = 0
ORDER BY w.WorkingDayDate, w.OpenDate;
GO

-- D4
-- Test case: TC-CD-001, TC-CD-002 (mapping: how a user gets a permission)
-- Purpose  : Every table with a role column, and every column that could tie SecSystemUser to a role.
-- Expected : One table links the user to a RoleID; otherwise the role of a user is not readable in this database.
-- Status   : Executed 2026-12-23 in SSMS (ReadUser, QA - Company): the link is FrmPermissionPolicyRolePermissionPolicyUser (RolesID)
SELECT c.TABLE_NAME, c.COLUMN_NAME, c.DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS c
WHERE c.COLUMN_NAME LIKE '%Role%'
   OR (c.TABLE_NAME IN ('SecSystemUser', 'SecSystemUserLoginInfo') AND c.COLUMN_NAME LIKE '%ID')
ORDER BY c.TABLE_NAME, c.ORDINAL_POSITION;
GO

-- D5
-- Test case: TC-CD-001, TC-CD-002
-- Purpose  : Roles that hold the permission CloseWorkingDay.
-- Expected : At least one RoleID, the role of the QA user among them.
-- Status   : Executed 2026-12-23 in SSMS (ReadUser, QA - Company): 1 role holds permission 8, screenshot TC-CD-001_db_D5.png
SELECT p.ID AS PermissionID, p.SystemPermissionCode, r.RoleID, COUNT(*) AS PermissionRows
FROM SecLkpSystemPermission p
LEFT JOIN SecSystemRolePagePermission r ON r.SystemPermissionID = p.ID
WHERE p.SystemPermissionCode = 'CloseWorkingDay'
GROUP BY p.ID, p.SystemPermissionCode, r.RoleID
ORDER BY r.RoleID;
GO

-- D6
-- Test case: TC-CD-001, TC-CD-002
-- Purpose  : Does the QA user hold CloseWorkingDay, and does usernot? Roles per user through FrmPermissionPolicyRolePermissionPolicyUser.
-- Expected : HasCloseWorkingDay = 1 for the QA user. For TC-CD-002 a user with 0 is needed.
-- Status   : Verified 2026-12-23 in SSMS (ReadUser, QA - Company): M98 = 1 and usernot = 1, screenshot TC-CD-001_db_D6.png
SELECT u.UserName, COUNT(DISTINCT ur.RolesID) AS Roles,
       MAX(CASE WHEN p.SystemPermissionCode = 'CloseWorkingDay' THEN 1 ELSE 0 END) AS HasCloseWorkingDay
FROM SecSystemUser u
LEFT JOIN FrmPermissionPolicyRolePermissionPolicyUser ur ON ur.UsersID = u.ID
LEFT JOIN SecSystemRolePagePermission r ON r.RoleID = ur.RolesID
LEFT JOIN SecLkpSystemPermission p ON p.ID = r.SystemPermissionID
WHERE u.UserName IN ('m.alshellah', 'm98', 'usernot')
GROUP BY u.UserName
ORDER BY u.UserName;
GO

-- D7
-- Test case: TC-CD-002
-- Purpose  : Users without CloseWorkingDay in any of their roles, candidates for the no-permission case.
-- Expected : At least one active user with HasCloseWorkingDay = 0 that belongs to branch Alshellah.
-- Status   : Executed 2026-12-23 in SSMS (ReadUser, QA - Company): 10 users have no CloseWorkingDay row, Role among them. No row does not mean denied, see D10
SELECT u.UserName, COUNT(DISTINCT ur.RolesID) AS Roles,
       MAX(CASE WHEN p.SystemPermissionCode = 'CloseWorkingDay' THEN 1 ELSE 0 END) AS HasCloseWorkingDay,
       COUNT(DISTINCT r.SystemPermissionID) AS OtherPermissions
FROM SecSystemUser u
LEFT JOIN FrmPermissionPolicyRolePermissionPolicyUser ur ON ur.UsersID = u.ID
LEFT JOIN SecSystemRolePagePermission r ON r.RoleID = ur.RolesID
LEFT JOIN SecLkpSystemPermission p ON p.ID = r.SystemPermissionID
GROUP BY u.UserName
ORDER BY HasCloseWorkingDay, u.UserName;
GO

-- D8
-- Test case: TC-CD-002 (mapping: allowed state and role flags)
-- Purpose  : Columns of the role permission, permission, page and role tables, to read the allowed state and any administrator flag.
-- Expected : A state column on SecSystemRolePagePermission and the role table with its name.
-- Status   : Executed 2026-12-23 in SSMS (ReadUser, QA - Company): SystemPermissionTypeID on SecSystemRolePagePermission; IsAdministrative and PermissionPolicy on FrmPermissionPolicyRoleBase
SELECT c.TABLE_NAME, c.COLUMN_NAME, c.DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS c
WHERE c.TABLE_NAME IN ('SecSystemRolePagePermission', 'SecLkpSystemPermission', 'SecLkpSystemPage', 'SecSystemPage')
   OR c.TABLE_NAME LIKE 'SecLkp%State%'
   OR c.TABLE_NAME LIKE 'FrmPermissionPolicyRole%'
ORDER BY c.TABLE_NAME, c.ORDINAL_POSITION;
GO

-- D9
-- Test case: TC-CD-002
-- Purpose  : Every permission row on closing or opening the day held by the roles of Role and M98, with its state columns.
-- Expected : No CloseWorkingDay or ViewCloseDayScreen row for Role; M98 holds it.
-- Status   : Executed 2026-12-23 in SSMS (ReadUser, QA - Company): M98 holds CloseWorkingDay (page 2, type 1) through role Default
SELECT u.UserName, p.SystemPermissionCode, r.*
FROM SecSystemUser u
JOIN FrmPermissionPolicyRolePermissionPolicyUser ur ON ur.UsersID = u.ID
JOIN SecSystemRolePagePermission r ON r.RoleID = ur.RolesID
JOIN SecLkpSystemPermission p ON p.ID = r.SystemPermissionID
WHERE u.UserName IN ('Role', 'M98')
  AND (p.SystemPermissionCode LIKE '%Day%' OR p.SystemPermissionCode LIKE '%Close%' OR p.SystemPermissionCode LIKE '%View%')
ORDER BY u.UserName, p.SystemPermissionCode;
GO

-- D10
-- Test case: TC-CD-002
-- Purpose  : Roles of Role, usernot and M98 with the administrator flag and policy (an administrative role could bypass the permission rows).
-- Expected : IsAdministrative = 0 for every role of Role.
-- Status   : Executed 2026-12-23 in SSMS (ReadUser, QA - Company): Role = Branch Manager, IsAdministrative 0, PermissionPolicy 2 (the screen says Allowed by the default policy)
SELECT u.UserName, b.*
FROM SecSystemUser u
JOIN FrmPermissionPolicyRolePermissionPolicyUser ur ON ur.UsersID = u.ID
JOIN FrmPermissionPolicyRoleBase b ON b.ID = ur.RolesID
WHERE u.UserName IN ('Role', 'usernot', 'M98')
ORDER BY u.UserName;
GO

-- D11
-- Test case: TC-CD-002
-- Purpose  : Permission rows of the role Branch Manager on the Close Day page (SystemPageID 2), during the temporary Deny and after the restore.
-- Expected : During: View and CloseWorkingDay with the Deny type. After: View as Allow and no CloseWorkingDay row (as before the test).
-- Status   : Verified 2026-12-23 in SSMS (ReadUser, QA - Company): during the test both rows type 3 (Deny); after the restore View type 1 and no CloseWorkingDay row
SELECT b.Name AS RoleName, b.PermissionPolicy, r.SystemPageID, p.SystemPermissionCode, r.SystemPermissionTypeID, r.ModifiedOn
FROM FrmPermissionPolicyRoleBase b
LEFT JOIN SecSystemRolePagePermission r ON r.RoleID = b.ID AND r.SystemPageID = 2
LEFT JOIN SecLkpSystemPermission p ON p.ID = r.SystemPermissionID
WHERE b.Name = 'Branch Manager'
ORDER BY p.SystemPermissionCode;
GO
