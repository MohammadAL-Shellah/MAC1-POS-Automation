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

-- D12
-- Test case: Preparation (who created the pending vouchers, before any Void, Complete or Keep)
-- Purpose  : Columns of SalWorkOrder and SalInvoice that hold the user, status, totals and shift data.
-- Expected : A creator column and the IsShiftedEOD columns on both tables.
-- Status   : Executed 2026-12-23 in SSMS (ReadUser, QA - Company)
SELECT c.TABLE_NAME, STRING_AGG(CONVERT(varchar(max), c.COLUMN_NAME), ', ') WITHIN GROUP (ORDER BY c.ORDINAL_POSITION) AS ColumnNames
FROM INFORMATION_SCHEMA.COLUMNS c
WHERE c.TABLE_NAME IN ('SalWorkOrder', 'SalInvoice')
  AND (c.COLUMN_NAME LIKE '%User%' OR c.COLUMN_NAME LIKE '%Creat%' OR c.COLUMN_NAME LIKE '%Status%' OR c.COLUMN_NAME LIKE '%Shift%'
    OR c.COLUMN_NAME LIKE '%Total%' OR c.COLUMN_NAME LIKE '%Amount%' OR c.COLUMN_NAME LIKE '%Number%' OR c.COLUMN_NAME LIKE '%Contract%' OR c.COLUMN_NAME LIKE '%Day%')
GROUP BY c.TABLE_NAME;
GO

-- D13
-- Test case: TC-CD-008, TC-CD-012, TC-CD-013
-- Purpose  : Pending (status 1) and completed (status 2) documents of every open day of Alshellah, to compare with Holding Vouchers and Completed on the list.
-- Expected : Holding Vouchers = PendingWO + PendingInv, Completed = the completed documents.
-- Status   : Verified 2026-12-23 in SSMS (ReadUser, QA - Company)
SELECT w.WorkingDayNumber, CONVERT(varchar(10), w.WorkingDayDate, 120) AS DayDate, w.OpenBalanceCashAmount AS OpenBal,
       (SELECT COUNT(*) FROM SalWorkOrder o WHERE o.WorkingDayID = w.ID AND o.DocumentStatusID = 1) AS PendingWO,
       (SELECT COUNT(*) FROM SalInvoice   i WHERE i.WorkingDayID = w.ID AND i.DocumentStatusID = 1) AS PendingInv,
       (SELECT COUNT(*) FROM SalWorkOrder o WHERE o.WorkingDayID = w.ID AND o.DocumentStatusID = 2) AS CompletedWO,
       (SELECT COUNT(*) FROM SalInvoice   i WHERE i.WorkingDayID = w.ID AND i.DocumentStatusID = 2) AS CompletedInv,
       (SELECT COUNT(*) FROM SalReturn    r WHERE r.WorkingDayID = w.ID) AS Returns,
       (SELECT STRING_AGG(CONVERT(varchar(max), o.WorkOrderNumber), ', ') FROM SalWorkOrder o WHERE o.WorkingDayID = w.ID AND o.DocumentStatusID = 1) AS PendingWONumbers
FROM SalWorkingDay w
JOIN GenBranch b ON b.ID = w.BranchID
WHERE b.BranchName = 'Alshellah' AND w.IsClosed = 0
ORDER BY w.WorkingDayDate, w.OpenDate;
GO

-- D14
-- Test case: TC-CD-008
-- Purpose  : Documents of the first open days of Alshellah by type and status, to explain Completed 2 on the first row of 19/11 and 9 on 22/11.
-- Expected : A set of documents that adds up to the Completed column of the list for every day.
-- Status   : Verified 2026-12-23 in SSMS (ReadUser, QA - Company): the 19/11 11:11 day has only cancelled WOs
SELECT CONVERT(varchar(10), w.WorkingDayDate, 120) AS DayDate, CONVERT(varchar(16), w.OpenDate, 120) AS Opened, d.DocType, s.DocumentStatusName, COUNT(*) AS Docs
FROM SalWorkingDay w
JOIN GenBranch b ON b.ID = w.BranchID
JOIN (SELECT WorkingDayID, DocumentStatusID, 'WO' AS DocType FROM SalWorkOrder
      UNION ALL SELECT WorkingDayID, DocumentStatusID, 'Invoice' FROM SalInvoice
      UNION ALL SELECT WorkingDayID, DocumentStatusID, 'Return' FROM SalReturn) d ON d.WorkingDayID = w.ID
JOIN GenLkpDocumentStatus s ON s.ID = d.DocumentStatusID
WHERE b.BranchName = 'Alshellah' AND w.IsClosed = 0 AND w.WorkingDayDate BETWEEN '2026-11-16' AND '2026-11-25'
GROUP BY w.WorkingDayDate, w.OpenDate, d.DocType, s.DocumentStatusName
ORDER BY w.WorkingDayDate, w.OpenDate, d.DocType, s.DocumentStatusName;
GO

-- D15
-- Test case: TC-CD-062
-- Purpose  : Drawer log rows of day 2026-11-16 written by Open Cash Drawer, one per reason and note.
-- Expected : Five rows from 2026-12-23 with the user, the day and the notes 'QA TC-CD-062 reason 1' to 'reason 5'.
-- Status   : Verified 2026-12-23 in SSMS (ReadUser, QA - Company): 5 rows
SELECT w.WorkingDayNumber, u.UserName, l.*
FROM SalCashDrawerLog l
JOIN SalWorkingDay w ON w.ID = l.WorkingDayID
JOIN GenBranch b ON b.ID = w.BranchID
LEFT JOIN SecSystemUser u ON u.ID = l.SystemUserID
WHERE b.BranchName = 'Alshellah' AND w.WorkingDayDate = '2026-11-16';
GO

-- D16
-- Test case: TC-CD-008
-- Purpose  : Every table that is linked to a working day (foreign key or WorkingDayID column), to find what else counts as Completed.
-- Expected : A document table besides SalWorkOrder, SalInvoice and SalReturn.
-- Status   : Executed 2026-12-23 in SSMS (ReadUser, QA - Company)
SELECT t.name AS TableName, c.name AS ColumnName, SUM(p.rows) AS TableRows
FROM sys.columns c
JOIN sys.tables t ON t.object_id = c.object_id
JOIN sys.partitions p ON p.object_id = t.object_id AND p.index_id IN (0, 1)
WHERE c.name LIKE '%WorkingDayID%'
GROUP BY t.name, c.name
ORDER BY t.name, c.name;
GO

-- D17
-- Test case: TC-CD-062
-- Purpose  : Reason saved for each drawer log row of day 2026-11-16.
-- Expected : reason 1 = Count Payment In Cash Box, 2 = Add Cash, 3 = Remove Cash, 4 = Take Money To Deposit, 5 = Left Cash In Drawer.
-- Status   : Verified 2026-12-23 in SSMS (ReadUser, QA - Company): 5 rows with reason and note
SELECT l.CreatedDate, l.ReasonNote, r.CashDrawerReasonName, x.*
FROM SalCashDrawerLog l
JOIN SalCashDrawerLogReason x ON x.CashDrawerLogID = l.ID
JOIN SalLkpCashDrawerReason r ON r.ID = x.CashDrawerReasonID
JOIN SalWorkingDay w ON w.ID = l.WorkingDayID
JOIN GenBranch b ON b.ID = w.BranchID
WHERE b.BranchName = 'Alshellah' AND w.WorkingDayDate = '2026-11-16'
ORDER BY l.CreatedDate;
GO

-- D18
-- Test case: TC-CD-043, TC-CD-045, TC-CD-067, TC-CD-097 (log)
-- Purpose  : Days of Alshellah closed on 2026-12-23: saved close values, note and counted rows, to compare with the Z-Report.
-- Expected : 2026-11-16: IsClosed 1, system 910, counted 910, deposit 860, left 50, note 'QA note TC-CD-045', one close log row.
-- Status   : Verified 2026-12-23 in SSMS (ReadUser, QA - Company): equal to the Z-Reports
SELECT w.WorkingDayNumber, CONVERT(varchar(10), w.WorkingDayDate, 120) AS DayDate, w.IsClosed, CONVERT(varchar(19), w.CloseDate, 120) AS Closed,
       w.OpenBalanceCashAmount AS OpenBal, w.CloseSystemCashAmount AS SystemCash, w.CloseActualCashAmount AS Counted,
       w.CloseDepositCashAmount AS Deposit, w.CloseLeftCashAmount AS LeftCash, w.WorkingDayNote,
       (SELECT COUNT(*) FROM SalWorkingDayLog l WHERE l.WorkingDayID = w.ID AND l.IsClosed = 1) AS CloseLogRows,
       (SELECT COUNT(*) FROM SalWorkingDayPaymentCounted c WHERE c.WorkingDayID = w.ID) AS PaymentCountedRows,
       (SELECT COUNT(*) FROM SalWorkingDayCashCounted c WHERE c.WorkingDayID = w.ID) AS CashCountedRows
FROM SalWorkingDay w
JOIN GenBranch b ON b.ID = w.BranchID
WHERE b.BranchName = 'Alshellah' AND w.CloseDate >= '2026-12-23'
ORDER BY w.WorkingDayDate, w.OpenDate;
GO

-- D19
-- Test case: TC-CD-045, TC-CD-032
-- Purpose  : Counted value saved per payment method for the days closed on 2026-12-23 (new table, was missing on 2026-12-22).
-- Expected : 2026-11-16: Cash 910 and Hala 30, as on the Z-Report.
-- Status   : Verified 2026-12-23 in SSMS (ReadUser, QA - Company): Cash 910, Hala 30
SELECT w.WorkingDayNumber, CONVERT(varchar(10), w.WorkingDayDate, 120) AS DayDate, c.*
FROM SalWorkingDayPaymentCounted c
JOIN SalWorkingDay w ON w.ID = c.WorkingDayID
ORDER BY w.WorkingDayDate;
GO

-- D20
-- Test case: TC-CD-008, TC-CD-032, TC-CD-043
-- Purpose  : Cash refunds near 2026-11-19 with their own working day and their return time, for the two open days of 2026-11-19 (both TO_11000030).
--            Close Day shows Completed 2 and system cash 25.10 for the day opened at 11:11 (opening 150.00, no documents).
-- Expected : Refunds belong only to the day opened at 11:27. If they add up to 124.90, Close Day also takes them off the 11:11 day.
-- Status   : Verified 2026-12-23 in SSMS (ReadUser, QA - Company): both returns belong to the 11:27 day
SELECT w.WorkingDayNumber, CONVERT(varchar(16), w.OpenDate, 120) AS DayOpened, w.OpenBalanceCashAmount AS Opening, r.ReturnNumber,
       CONVERT(varchar(19), r.ReturnDate, 120) AS ReturnDate, m.PaymentMethodName, p.PaymentAmount
FROM SalReturn r
JOIN SalWorkingDay w ON w.ID = r.WorkingDayID
JOIN GenBranch b ON b.ID = w.BranchID
JOIN SalReturnReceiptReturn rr ON rr.ReturnID = r.ID
JOIN SalReturnReceiptPayment p ON p.ReturnReceiptID = rr.ReturnReceiptID
JOIN GenLkpPaymentMethod m ON m.ID = p.PaymentMethodID
WHERE b.BranchName = 'Alshellah' AND r.ReturnDate >= '2026-11-18' AND r.ReturnDate < '2026-11-27'
ORDER BY r.ReturnDate;
GO

-- D21
-- Test case: TC-CD-032, TC-CD-043, TC-CD-072, TC-CD-073
-- Purpose  : For every day closed on 2026-12-23: system amount saved per payment method against the receipts and refunds of the day (opening balance added to Cash).
-- Expected : Difference 0 for every row. Only rows with a difference above 0.01 are listed, with the number of rows checked.
-- Status   : Verified 2026-12-23 in SSMS (ReadUser, QA - Company): 171 rows, 1 difference (19/11 11:11 Cash, draft e-20261223-004)
WITH Calc AS (
    SELECT c.WorkingDayID, w.WorkingDayNumber, w.WorkingDayDate, w.OpenDate, m.PaymentMethodName, c.SystemAmount, c.ActualAmount,
           CASE WHEN m.PaymentMethodName = 'Cash' THEN w.OpenBalanceCashAmount ELSE 0 END
         + ISNULL((SELECT SUM(p.PaymentAmount) FROM SalInvoiceReceiptPayment p
                   WHERE p.PaymentMethodID = c.PaymentMethodID AND p.InvoiceReceiptID IN
                        (SELECT ri.InvoiceReceiptID FROM SalInvoiceReceiptInvoice ri JOIN SalInvoice i ON i.ID = ri.InvoiceID WHERE i.WorkingDayID = c.WorkingDayID)), 0)
         - ISNULL((SELECT SUM(p.PaymentAmount) FROM SalReturnReceiptPayment p
                   WHERE p.PaymentMethodID = c.PaymentMethodID AND p.ReturnReceiptID IN
                        (SELECT rr.ReturnReceiptID FROM SalReturnReceiptReturn rr JOIN SalReturn r ON r.ID = rr.ReturnID WHERE r.WorkingDayID = c.WorkingDayID)), 0) AS Calculated
    FROM SalWorkingDayPaymentCounted c
    JOIN SalWorkingDay w ON w.ID = c.WorkingDayID
    JOIN GenBranch b ON b.ID = w.BranchID
    JOIN GenLkpPaymentMethod m ON m.ID = c.PaymentMethodID
    WHERE b.BranchName = 'Alshellah' AND w.IsClosed = 1 AND w.CloseDate >= '2026-12-23'
)
SELECT 'Rows checked' AS Item, COUNT(*) AS N, NULL AS DayOpened, NULL AS Method, SUM(SystemAmount) AS SystemAmount, SUM(Calculated) AS Calculated FROM Calc
UNION ALL
SELECT 'Difference', 1, CONVERT(varchar(16), OpenDate, 120), PaymentMethodName, SystemAmount, Calculated FROM Calc WHERE ABS(SystemAmount - Calculated) > 0.01;
GO

-- D22
-- Test case: TC-CD-025
-- Purpose  : Payment methods of the system with their order, to compare with Counted Payment.
-- Expected : Same methods in the same order as on screen (Cash, Credit Card, Al Rajhi Mokafaa, Tasheel, Hala, Tabby, Tamara, MISPay, STC Pay).
-- Status   : Verified 2026-12-23 in SSMS (ReadUser, QA - Company): 9 methods, method 9 is named stc Qitaf
SELECT m.*
FROM GenLkpPaymentMethod m
ORDER BY m.ID;
GO

-- D23
-- Test case: TC-CD-096
-- Purpose  : Close values of all working days of Alshellah from 2026-11-23 to 2026-12-23, closed and open, to compare with the End of Day report.
-- Expected : The report shows the same system cash, counted cash and close time for closed days, and does not show open days (IsClosed 0) as closed.
-- Status   : Verified 2026-12-23 in SSMS (ReadUser, QA - Company): 26 days, 9 open; MISMATCH with the End of Day report (Bug 3086)
SELECT w.WorkingDayNumber, CONVERT(varchar(10), w.WorkingDayDate, 120) AS DayDate, w.IsClosed, CONVERT(varchar(19), w.OpenDate, 120) AS Opened,
       CONVERT(varchar(19), w.CloseDate, 120) AS Closed, w.OpenBalanceCashAmount AS OpenBal, w.CloseSystemCashAmount AS SystemCash,
       w.CloseActualCashAmount AS Counted, w.CloseActualCashAmount - w.CloseSystemCashAmount AS Variance,
       w.CloseDepositCashAmount AS Deposit, w.CloseLeftCashAmount AS LeftCash
FROM SalWorkingDay w
JOIN GenBranch b ON b.ID = w.BranchID
WHERE b.BranchName = 'Alshellah' AND w.WorkingDayDate >= '2026-11-23' AND w.WorkingDayDate < '2026-12-24'
ORDER BY w.WorkingDayDate, w.OpenDate;
GO

-- D24
-- Test case: TC-CD-096
-- Purpose  : Cash receipts and cash refunds of 2026-12-01 and 2026-12-02 with their document date and working day.
--            The End of Day report shows Cash In 500 and Expected Cash 600 for 2026-12-01, Close Day saved system cash 100.
-- Expected : The cash of the documents that belong to working day 2026-12-01 explains one of the two values.
-- Status   : Executed 2026-12-23 in SSMS (ReadUser, QA - Company): no paid document on working day 2026-12-01
SELECT 'Invoice' AS DocType, i.InvoiceNumber AS DocNumber, i.DocumentStatusID, CONVERT(varchar(19), i.InvoiceDate, 120) AS DocDate,
       w.WorkingDayNumber, CONVERT(varchar(10), w.WorkingDayDate, 120) AS DayDate, m.PaymentMethodName, p.PaymentAmount
FROM SalInvoice i
JOIN SalWorkingDay w ON w.ID = i.WorkingDayID
JOIN GenBranch b ON b.ID = w.BranchID
JOIN SalInvoiceReceiptInvoice ri ON ri.InvoiceID = i.ID
JOIN SalInvoiceReceiptPayment p ON p.InvoiceReceiptID = ri.InvoiceReceiptID
JOIN GenLkpPaymentMethod m ON m.ID = p.PaymentMethodID
WHERE b.BranchName = 'Alshellah' AND w.WorkingDayDate >= '2026-12-01' AND w.WorkingDayDate < '2026-12-03'
UNION ALL
SELECT 'Return', r.ReturnNumber, r.DocumentStatusID, CONVERT(varchar(19), r.ReturnDate, 120),
       w.WorkingDayNumber, CONVERT(varchar(10), w.WorkingDayDate, 120), m.PaymentMethodName, -p.PaymentAmount
FROM SalReturn r
JOIN SalWorkingDay w ON w.ID = r.WorkingDayID
JOIN GenBranch b ON b.ID = w.BranchID
JOIN SalReturnReceiptReturn rr ON rr.ReturnID = r.ID
JOIN SalReturnReceiptPayment p ON p.ReturnReceiptID = rr.ReturnReceiptID
JOIN GenLkpPaymentMethod m ON m.ID = p.PaymentMethodID
WHERE b.BranchName = 'Alshellah' AND w.WorkingDayDate >= '2026-12-01' AND w.WorkingDayDate < '2026-12-03'
ORDER BY DayDate, DocDate;
GO

-- D25
-- Test case: TC-CD-096
-- Purpose  : Paid invoices of Alshellah whose invoice date is not the date of their working day (made after midnight on a day still open).
--            End of Day shows 500 too little cash on 2026-11-30 and 500 too much on 2026-12-01.
-- Expected : A cash invoice of 500 dated 2026-12-01 that belongs to working day 2026-11-30.
-- Status   : Verified 2026-12-23 in SSMS (ReadUser, QA - Company): INV - TO_11000174, 499.997, dated 2026-12-01, working day 2026-11-30
SELECT i.InvoiceNumber, i.DocumentStatusID, CONVERT(varchar(19), i.InvoiceDate, 120) AS InvoiceDate, w.WorkingDayNumber,
       CONVERT(varchar(10), w.WorkingDayDate, 120) AS DayDate, m.PaymentMethodName, p.PaymentAmount
FROM SalInvoice i
JOIN SalWorkingDay w ON w.ID = i.WorkingDayID
JOIN GenBranch b ON b.ID = w.BranchID
JOIN SalInvoiceReceiptInvoice ri ON ri.InvoiceID = i.ID
JOIN SalInvoiceReceiptPayment p ON p.InvoiceReceiptID = ri.InvoiceReceiptID
JOIN GenLkpPaymentMethod m ON m.ID = p.PaymentMethodID
WHERE b.BranchName = 'Alshellah' AND CAST(i.InvoiceDate AS date) <> CAST(w.WorkingDayDate AS date)
ORDER BY i.InvoiceDate;
GO

-- D26
-- Test case: TC-CD-091
-- Purpose  : Cash deposits of Alshellah with the working days they belong to, newest first, next to the Cash to Deposit saved by Close Day.
-- Expected : The deposit of 2026-12-23 (slip QA091-2312) is linked to TO_11000029 (2026-11-18) with 260, equal to CloseDepositCashAmount.
-- Status   : Verified 2026-12-23 in SSMS (ReadUser, QA - Company): TO_11000009 linked to TO_11000029 with 260
SELECT TOP 10 w.WorkingDayNumber, CONVERT(varchar(10), w.WorkingDayDate, 120) AS DayDate, w.IsClosed, w.CloseDepositCashAmount AS CashToDeposit,
       w.CloseLeftCashAmount AS LeftCash, l.DepositAmount AS LinkedAmount, d.*
FROM SalBankDepositWorkingDay l
JOIN SalBankDeposit d ON d.ID = l.BankDepositID
JOIN SalWorkingDay w ON w.ID = l.WorkingDayID
JOIN GenBranch b ON b.ID = w.BranchID
WHERE b.BranchName = 'Alshellah'
ORDER BY d.ModifiedOn DESC;
GO

-- D27
-- Test case: TC-CD-012, 014 to 024, 070, 071
-- Purpose  : Pending Work Orders of Alshellah on open days with user, plate and items, to know which ones may be used for Void, Complete and Keep.
-- Expected : The same number per day as Holding Vouchers on Close Day (20/12: 1, 21/12: 1, 22/12: 2).
-- Status   : Verified 2026-12-23 in SSMS (ReadUser, QA - Company): 4 pending WOs, all by M98
SELECT w.WorkingDayNumber, CONVERT(varchar(10), w.WorkingDayDate, 120) AS DayDate, o.WorkOrderNumber, u.UserName, v.VehiclePlate,
       (SELECT COUNT(*) FROM SalWorkOrderItem i WHERE i.WorkOrderID = o.ID) AS Items, o.*
FROM SalWorkOrder o
JOIN SalWorkingDay w ON w.ID = o.WorkingDayID
JOIN GenBranch b ON b.ID = w.BranchID
LEFT JOIN SecSystemUser u ON u.ID = o.SystemUserID
LEFT JOIN AutVehicle v ON v.ID = o.VehicleID
WHERE b.BranchName = 'Alshellah' AND w.IsClosed = 0 AND o.DocumentStatusID = 1
ORDER BY w.WorkingDayDate, o.WorkOrderNumber;
GO

-- D28
-- Test case: TC-CD-014 to 022, 070, 071, 085, 092
-- Purpose  : Status, working day and shift data of the four Work Orders used for Void, Complete and Keep, with their invoice.
-- Expected : Nothing changes before Close Day is confirmed. After it: void = cancelled, complete = submitted with an invoice, keep = next day and IsShiftedEOD 1.
-- Status   : Verified (2026-12-23)
SELECT o.WorkOrderNumber, s.DocumentStatusName, w.WorkingDayNumber, CONVERT(varchar(10), w.WorkingDayDate, 120) AS DayDate, o.IsShiftedEOD,
       f.WorkingDayNumber AS ShiftedFrom, CONVERT(varchar(19), o.ModifiedOn, 120) AS ModifiedOn,
       (SELECT STRING_AGG(i.InvoiceNumber, ', ') FROM SalWorkOrderInvoice wi JOIN SalInvoice i ON i.ID = wi.InvoiceID WHERE wi.WorkOrderID = o.ID) AS Invoices
FROM SalWorkOrder o
JOIN SalWorkingDay w ON w.ID = o.WorkingDayID
JOIN GenLkpDocumentStatus s ON s.ID = o.DocumentStatusID
LEFT JOIN SalWorkingDay f ON f.ID = o.ShiftedFromWorkingDayID
WHERE o.WorkOrderNumber IN ('WO - TO_11000371', 'WO - TO_11000373', 'WO - TO_11000377', 'WO - TO_11000547')
ORDER BY o.WorkOrderNumber;
GO

-- D29
-- Test case: TC-CD-014, TC-CD-018, TC-CD-094
-- Purpose  : Items of the four Work Orders with the current quantity per store, to compare before and after Void, Complete and Keep.
-- Expected : Only the completed Work Order lowers the quantity, once, by its item quantity.
-- Status   : Verified (2026-12-23)
SELECT o.WorkOrderNumber, i.ItemNumber, i.ItemName, st.StoreName,
       (SELECT SUM(t.BaseItemQuantity) FROM InvStoreTransaction t WHERE t.ItemID = i.ID AND t.StoreID = st.ID) AS CurrentQty,
       (SELECT CONVERT(varchar(19), MAX(t.DocumentDate), 120) FROM InvStoreTransaction t WHERE t.ItemID = i.ID AND t.StoreID = st.ID) AS LastMove,
       oi.*
FROM SalWorkOrder o
JOIN SalWorkOrderItem oi ON oi.WorkOrderID = o.ID
JOIN InvItem i ON i.ID = oi.ItemID
JOIN InvStore st ON st.StoreName = 'Mohammad store - Branch Store'
WHERE o.WorkOrderNumber IN ('WO - TO_11000371', 'WO - TO_11000373', 'WO - TO_11000377', 'WO - TO_11000547')
ORDER BY o.WorkOrderNumber, i.ItemNumber, st.StoreName;
GO

-- D30
-- Test case: TC-CD-018, TC-CD-094, TC-CD-097
-- Purpose  : Invoice of the completed Work Order with its date, working day and payment.
-- Expected : INV - TO_11000380 belongs to working day 2026-12-21 (the day being closed), 5,320.00 Cash.
-- Status   : Verified (2026-12-23)
SELECT i.InvoiceNumber, s.DocumentStatusName, CONVERT(varchar(19), i.InvoiceDate, 120) AS InvoiceDate, w.WorkingDayNumber,
       CONVERT(varchar(10), w.WorkingDayDate, 120) AS DayDate, i.InvoiceTotalAmount, i.InvoiceBeforeTaxAmount, m.PaymentMethodName, p.PaymentAmount
FROM SalInvoice i
JOIN SalWorkingDay w ON w.ID = i.WorkingDayID
JOIN GenLkpDocumentStatus s ON s.ID = i.DocumentStatusID
LEFT JOIN SalInvoiceReceiptInvoice ri ON ri.InvoiceID = i.ID
LEFT JOIN SalInvoiceReceiptPayment p ON p.InvoiceReceiptID = ri.InvoiceReceiptID
LEFT JOIN GenLkpPaymentMethod m ON m.ID = p.PaymentMethodID
WHERE i.InvoiceNumber = 'INV - TO_11000380';
GO

-- D31
-- Test case: TC-CD-014, TC-CD-018, TC-CD-094
-- Purpose  : Every stock movement of the branch store on 2026-12-23 with the quantity of the item before and after it.
-- Expected : Only the parts of the completed Work Order move out, once. The voided Work Order has no rows.
-- Status   : Verified (2026-12-23)
SELECT x.* FROM (
    SELECT it.ItemNumber, it.ItemName, st.StoreName, CONVERT(varchar(19), t.DocumentDate, 120) AS DocumentDate, dt.DocumentTypeName,
           t.BaseItemQuantity AS Qty, t.ItemCost,
           SUM(t.BaseItemQuantity) OVER (PARTITION BY t.ItemID, t.StoreID ORDER BY t.DocumentDate, t.ID ROWS UNBOUNDED PRECEDING) AS QtyAfter, inv.InvoiceNumber
    FROM InvStoreTransaction t
    JOIN InvItem it ON it.ID = t.ItemID
    JOIN InvStore st ON st.ID = t.StoreID
    LEFT JOIN GenLkpDocumentType dt ON dt.ID = t.DocumentTypeID
    LEFT JOIN SalInvoice inv ON inv.ID = t.DocumentID
) x
WHERE x.StoreName = 'Mohammad store - Branch Store' AND x.DocumentDate >= '2026-12-27'
ORDER BY x.DocumentDate, x.ItemNumber;
GO

select * from InvStoreTransaction order by ModifiedOn desc 
select * from SalInvoiceItem order by ModifiedOn desc 

-- D32
-- Test case: TC-CD-018, TC-CD-094
-- Purpose  : Parts of Package 1 saved on WO - TO_11000377 (8 packages) and WO - TO_11000373 (1 package), to compare with the stock that moved out.
-- Expected : Parts of 8 packages = 8 times the parts of 1 package, and the same quantities as in InvStoreTransaction.
-- Status   : Verified (2026-12-23)
SELECT o.WorkOrderNumber, i.ItemNumber, i.ItemName, p.*
FROM SalWorkOrderServicePackageItem p
JOIN SalWorkOrder o ON o.ID = p.WorkOrderID
JOIN InvItem i ON i.ID = p.ItemID
WHERE o.WorkOrderNumber IN ('WO - TO_11000377', 'WO - TO_11000373', 'WO - TO_11000550')
ORDER BY o.WorkOrderNumber, i.ItemNumber;
GO

-- D33
-- Test case: TC-CD-018, TC-CD-094
-- Purpose  : Quantity of Package 1 on the Work Order row next to the saved quantity of each part, for the 8 package and the 1 package Work Orders.
-- Expected : Not stated in the story. Shows if the saved part quantity follows the package quantity.
-- Status   : Verified (2026-12-23)
SELECT o.WorkOrderNumber, pk.ItemName AS PackageName, oi.ItemQuantity AS PackageQty, x.PartType, i.ItemNumber, i.ItemName,
       x.ItemQuantity AS PartQty, x.BaseItemQuantity AS PartBaseQty, x.ItemTotalAmount
FROM (
    SELECT 'Item' AS PartType, WorkOrderID, WorkOrderItemID, ItemID, ItemQuantity, BaseItemQuantity, ItemTotalAmount FROM SalWorkOrderServicePackageItem
    UNION ALL
    SELECT 'Service item', WorkOrderID, WorkOrderItemID, ItemID, ItemQuantity, BaseItemQuantity, ItemTotalAmount FROM SalWorkOrderServicePackageServiceItem
) x
JOIN SalWorkOrder o ON o.ID = x.WorkOrderID
JOIN SalWorkOrderItem oi ON oi.ID = x.WorkOrderItemID
JOIN InvItem pk ON pk.ID = oi.ItemID
JOIN InvItem i ON i.ID = x.ItemID
WHERE o.WorkOrderNumber IN ('WO - TO_11000377', 'WO - TO_11000373', 'WO - TO_11000550')
ORDER BY o.WorkOrderNumber, x.PartType, i.ItemNumber;
GO

-- D34
-- Test case: TC-CD-012, TC-CD-018, TC-CD-022, TC-CD-094
-- Purpose  : New Work Orders of 2026-12-23 on 5281DRB and 5282GZT with their saved items and the number of saved package parts.
-- Expected : Same items, quantities and totals as the cart on the screen.
-- Status   : Verified (2026-12-23)
SELECT o.WorkOrderNumber, v.VehiclePlate, s.DocumentStatusName, w.WorkingDayNumber, o.IsShiftedEOD, CONVERT(varchar(19), o.ModifiedOn, 120) AS ModifiedOn,
       i.ItemNumber, i.ItemName, oi.ItemQuantity, oi.ItemTotalAmount,
       (SELECT COUNT(*) FROM SalWorkOrderServicePackageItem p WHERE p.WorkOrderItemID = oi.ID) AS PartItems,
       (SELECT COUNT(*) FROM SalWorkOrderServicePackageServiceItem p WHERE p.WorkOrderItemID = oi.ID) AS ServiceParts
FROM SalWorkOrder o
JOIN SalWorkingDay w ON w.ID = o.WorkingDayID
JOIN GenLkpDocumentStatus s ON s.ID = o.DocumentStatusID
LEFT JOIN AutVehicle v ON v.ID = o.VehicleID
LEFT JOIN SalWorkOrderItem oi ON oi.WorkOrderID = o.ID
LEFT JOIN InvItem i ON i.ID = oi.ItemID
WHERE o.WorkOrderNumber IN ('WO - TO_11000549', 'WO - TO_11000550', 'WO - TO_11000551', 'WO - TO_11000552')
ORDER BY o.WorkOrderNumber, i.ItemNumber;
GO

-- D35
-- Test case: TC-CD-056, 057, 060, 069, 086 and the repeated close and reopen cases
-- Purpose  : Working days of Alshellah dated 2026-12-23 as they are now, then every log row of them, oldest first.
-- Expected : One day only. One log row per open, close and reopen, in order, with the user and the amounts of that moment.
-- Status   : Verified
SELECT 'Day now' AS RowType, w.WorkingDayNumber, w.IsClosed, CONVERT(varchar(19), w.CloseDate, 120) AS LogTime, NULL AS UserName, w.OpenBalanceCashAmount AS OpenBal,
       w.CloseSystemCashAmount AS SystemCash, w.CloseActualCashAmount AS Counted, w.CloseDepositCashAmount AS Deposit, w.CloseLeftCashAmount AS LeftCash, w.WorkingDayNote AS Note
FROM SalWorkingDay w JOIN GenBranch b ON b.ID = w.BranchID
WHERE b.BranchName = 'Alshellah' AND w.WorkingDayDate >= '2026-12-23' AND w.WorkingDayDate < '2026-12-24'
UNION ALL
SELECT 'Log', w.WorkingDayNumber, l.IsClosed, CONVERT(varchar(19), l.CreatedDate, 120), u.UserName, l.OpenBalanceCashAmount,
       l.CloseSystemCashAmount, l.CloseActualCashAmount, l.CloseDepositCashAmount, l.CloseLeftCashAmount, NULL
FROM SalWorkingDayLog l JOIN SalWorkingDay w ON w.ID = l.WorkingDayID JOIN GenBranch b ON b.ID = w.BranchID LEFT JOIN SecSystemUser u ON u.ID = l.SystemUserID
WHERE b.BranchName = 'Alshellah' AND w.WorkingDayDate >= '2026-12-23' AND w.WorkingDayDate < '2026-12-24'
ORDER BY RowType, LogTime;
GO

-- D36
-- Test case: TC-CD-060, 069 and the repeated close and reopen cases
-- Purpose  : Counted rows per payment method saved for the day 2026-12-23. Shows if a second close replaces, adds to or repeats the rows of the first close.
-- Expected : Not stated in the story (question e-20261223-007). The total must equal the money of the day once.
-- Status   : Verified
SELECT w.WorkingDayNumber, m.PaymentMethodName, c.*
FROM SalWorkingDayPaymentCounted c JOIN SalWorkingDay w ON w.ID = c.WorkingDayID JOIN GenBranch b ON b.ID = w.BranchID JOIN GenLkpPaymentMethod m ON m.ID = c.PaymentMethodID
WHERE b.BranchName = 'Alshellah' AND w.WorkingDayDate >= '2026-12-23' AND w.WorkingDayDate < '2026-12-24'
ORDER BY m.ID;
GO

-- D37
-- Test case: the repeated close and reopen cases
-- Purpose  : Every payment and refund on the working day 2026-12-23, to calculate the right cash by hand after each cycle.
-- Expected : Opening 500 + cash receipts - cash refunds = cash of the whole day.
-- Status   : Verified
SELECT 'Invoice' AS DocType, i.InvoiceNumber AS DocNumber, CONVERT(varchar(19), i.InvoiceDate, 120) AS DocDate, w.WorkingDayNumber, m.PaymentMethodName, p.PaymentAmount AS Amount
FROM SalInvoice i JOIN SalWorkingDay w ON w.ID = i.WorkingDayID JOIN GenBranch b ON b.ID = w.BranchID
JOIN SalInvoiceReceiptInvoice ri ON ri.InvoiceID = i.ID JOIN SalInvoiceReceiptPayment p ON p.InvoiceReceiptID = ri.InvoiceReceiptID JOIN GenLkpPaymentMethod m ON m.ID = p.PaymentMethodID
WHERE b.BranchName = 'Alshellah' AND w.WorkingDayDate >= '2026-12-23' AND w.WorkingDayDate < '2026-12-24'
UNION ALL
SELECT 'Return', r.ReturnNumber, CONVERT(varchar(19), r.ReturnDate, 120), w.WorkingDayNumber, m.PaymentMethodName, -p.PaymentAmount
FROM SalReturn r JOIN SalWorkingDay w ON w.ID = r.WorkingDayID JOIN GenBranch b ON b.ID = w.BranchID
JOIN SalReturnReceiptReturn rr ON rr.ReturnID = r.ID JOIN SalReturnReceiptPayment p ON p.ReturnReceiptID = rr.ReturnReceiptID JOIN GenLkpPaymentMethod m ON m.ID = p.PaymentMethodID
WHERE b.BranchName = 'Alshellah' AND w.WorkingDayDate >= '2026-12-23' AND w.WorkingDayDate < '2026-12-24'
ORDER BY DocDate;
GO

-- D38
-- Test case: TC-CD-050, 084 and the repeated close and reopen cases (return while the working day is closed)
-- Purpose  : Returns RTN - TO_11000021 and later, with the working day they were saved on and its close time (open and closed days compared).
-- Expected : No return is saved between a close and the next reopen (story 5.4 and 5.4.1).
-- Status   : Verified
SELECT r.ReturnNumber, CONVERT(varchar(19), r.ReturnDate, 120) AS ReturnDate, w.WorkingDayNumber, w.IsClosed AS DayIsClosed,
       CONVERT(varchar(19), w.CloseDate, 120) AS DayCloseDate, m.PaymentMethodName, p.PaymentAmount
FROM SalReturn r LEFT JOIN SalWorkingDay w ON w.ID = r.WorkingDayID
LEFT JOIN SalReturnReceiptReturn rr ON rr.ReturnID = r.ID
LEFT JOIN SalReturnReceiptPayment p ON p.ReturnReceiptID = rr.ReturnReceiptID
LEFT JOIN GenLkpPaymentMethod m ON m.ID = p.PaymentMethodID
WHERE r.ReturnNumber >= 'RTN - TO_11000021' AND r.ReturnNumber < 'RTN - TO_11000060'
ORDER BY r.ReturnDate DESC;
GO

-- D39
-- Test case: TC-CD-056, 069 (flag canceled/removed, story 6.3) and HideNumpadfromClosingDay (story 10.1.5, added 2026-12-23)
-- Purpose  : Columns of the working day tables, and any column in the database with Numpad in its name.
-- Expected : A column that marks a close as canceled or removed, and the HideNumpadfromClosingDay setting.
-- Status   : Verified
SELECT c.TABLE_NAME, c.COLUMN_NAME, c.DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS c
WHERE c.TABLE_NAME IN ('SalWorkingDay', 'SalWorkingDayLog') OR c.COLUMN_NAME LIKE '%Numpad%'
ORDER BY CASE WHEN c.COLUMN_NAME LIKE '%Numpad%' THEN 0 ELSE 1 END, CASE WHEN c.TABLE_NAME = 'SalWorkingDayLog' THEN 1 ELSE 0 END, c.ORDINAL_POSITION;
GO

-- D40
-- Test case: TC-CD-022, TC-CD-024, TC-CD-085, TC-CD-100, TC-CD-119
-- Purpose  : Kept Work Orders and the two Work Orders made for the Keep test: status, working day and shifted columns.
-- Expected : Before the close IsShiftedEOD is empty; after Keep and close it is 1 with the day it was kept from.
-- Status   : Verified (2026-12-23)
SELECT o.WorkOrderNumber, v.VehiclePlate, s.DocumentStatusName, w.WorkingDayNumber, w.IsClosed, o.IsShiftedEOD, f.WorkingDayNumber AS ShiftedFrom, CONVERT(varchar(19), o.ModifiedOn, 120) AS ModifiedOn
FROM SalWorkOrder o
JOIN SalWorkingDay w ON w.ID = o.WorkingDayID
JOIN GenLkpDocumentStatus s ON s.ID = o.DocumentStatusID
LEFT JOIN AutVehicle v ON v.ID = o.VehicleID
LEFT JOIN SalWorkingDay f ON f.ID = o.ShiftedFromWorkingDayID
WHERE o.WorkOrderNumber IN ('WO - TO_11000371', 'WO - TO_11000554', 'WO - TO_11000555', 'WO - TO_11000556')
ORDER BY o.WorkOrderNumber;
GO

-- D41
-- Test case: TC-CD-063, TC-CD-102
-- Purpose  : Open Cash Drawer rows written on 2026-12-23, with user and reason.
-- Expected : No row of the user Role while Open Cash Drawer is Deny for its role.
-- Status   : Verified (2026-12-23)
SELECT CONVERT(varchar(19), l.CreatedDate, 120) AS CreatedDate, l.SystemUserID, u.UserName, r.CashDrawerReasonName, l.ReasonNote, w.WorkingDayNumber
FROM SalCashDrawerLog l
LEFT JOIN SalWorkingDay w ON w.ID = l.WorkingDayID
LEFT JOIN SecSystemUser u ON u.ID = l.SystemUserID
LEFT JOIN SalCashDrawerLogReason x ON x.CashDrawerLogID = l.ID
LEFT JOIN SalLkpCashDrawerReason r ON r.ID = x.CashDrawerReasonID
WHERE l.CreatedDate >= '2026-12-23'
ORDER BY l.CreatedDate DESC;
GO

-- D42
-- Test case: TC-CD-017, TC-CD-037, TC-CD-063, TC-CD-078, TC-CD-102
-- Purpose  : Saved permissions of the role Branch Manager for void, net amount, drawer and start balance, on every page.
-- Expected : During the test type 3 (Deny) on the changed ones; after the restore the same rows as before the test.
-- Status   : Verified (2026-12-23)
SELECT b.Name AS RoleName, r.SystemPageID, p.SystemPermissionCode, r.SystemPermissionTypeID, CONVERT(varchar(19), r.ModifiedOn, 120) AS ModifiedOn
FROM FrmPermissionPolicyRoleBase b
JOIN SecSystemRolePagePermission r ON r.RoleID = b.ID
JOIN SecLkpSystemPermission p ON p.ID = r.SystemPermissionID
WHERE b.Name = 'Branch Manager' AND (r.SystemPageID = 2 OR p.SystemPermissionCode LIKE '%Drawer%' OR p.SystemPermissionCode LIKE '%Balance%')
ORDER BY r.SystemPageID, p.SystemPermissionCode;
GO

-- D43
-- Test case: TC-CD-063
-- Purpose  : Every column that links a page to a permission, to find on which POS screens Open Cash Drawer exists.
-- Expected : The table that lists the permissions of each page.
-- Status   : Verified (2026-12-23)
SELECT c.TABLE_NAME, c.COLUMN_NAME, c.DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS c
WHERE c.TABLE_NAME LIKE 'Sec%Page%'
ORDER BY c.TABLE_NAME, c.ORDINAL_POSITION;
GO

-- D44
-- Test case: TC-CD-056, TC-CD-069
-- Purpose  : Full note of the drawer log row written by a reopen: it keeps the values of the close that is cancelled.
-- Expected : One row per reopen with the close date, the user and the amounts of the close before.
-- Status   : Verified (2026-12-23)
SELECT CONVERT(varchar(19), l.CreatedDate, 120) AS CreatedDate, LEN(l.ReasonNote) AS NoteLength, SUBSTRING(l.ReasonNote, 1, 130) AS Note1, SUBSTRING(l.ReasonNote, 131, 200) AS Note2
FROM SalCashDrawerLog l
JOIN SalCashDrawerLogReason x ON x.CashDrawerLogID = l.ID
JOIN SalLkpCashDrawerReason r ON r.ID = x.CashDrawerReasonID
WHERE l.CreatedDate >= '2026-12-23' AND r.CashDrawerReasonName = 'Working Day Reopened'
ORDER BY l.CreatedDate DESC;
GO

-- D45
-- Test case: TC-CD-063
-- Purpose  : Pages on which the permission Open Cash Drawer can be set.
-- Expected : Only the pages that were set to Deny in the test (1 Open Day, 3 Workorder).
-- Status   : Verified (2026-12-23)
SELECT pp.SystemPageID, p.SystemPermissionCode
FROM SecLkpSystemPagePermission pp
JOIN SecLkpSystemPermission p ON p.ID = pp.SystemPermissionID
WHERE p.SystemPermissionCode = 'OpenCashDrawer' OR pp.SystemPageID = 2
ORDER BY p.SystemPermissionCode, pp.SystemPageID;
GO

-- D46
-- Test case: TC-CD-023, TC-CD-059 (access card)
-- Purpose  : Which tables and columns hold the access card / PIN code (names only, no codes are read).
-- Expected : Metadata rows only.
-- Status   : Verified (2026-12-23)
SELECT t.TABLE_NAME, c.COLUMN_NAME, c.DATA_TYPE, c.CHARACTER_MAXIMUM_LENGTH AS MaxLen
FROM INFORMATION_SCHEMA.TABLES t
JOIN INFORMATION_SCHEMA.COLUMNS c ON c.TABLE_NAME = t.TABLE_NAME
WHERE t.TABLE_NAME LIKE '%AccessCard%' OR c.COLUMN_NAME LIKE '%AccessCard%'
   OR c.COLUMN_NAME LIKE '%PinCode%' OR c.COLUMN_NAME LIKE '%PIN'
ORDER BY t.TABLE_NAME, c.ORDINAL_POSITION;
GO

-- D47
-- Test case: TC-CD-023, TC-CD-059 (access card)
-- Purpose  : One code typed in the test was accepted: is it the PIN of a user? Put the typed code in place of <typed code>.
-- Expected : A user row when the code is a real PIN; no row means the check accepts a code that belongs to nobody.
-- Status   : Executed (2026-12-23), code not kept
SELECT u.ID, u.UserName, u.IsActive, 'code is the PIN of this user' AS Match
FROM SecSystemUser u
WHERE u.PinCode = '<typed code>';
GO

-- D48
-- Test case: TC-CD-031, 044, 058, 059 and the setting cases
-- Purpose  : Last log rows of the working day, newest first (D35 shows more rows than one screen).
-- Expected : One row per close and reopen in the test; no row for a refused reopen.
-- Status   : Verified (2026-12-23)
SELECT TOP 10 w.WorkingDayNumber, l.IsClosed, CONVERT(varchar(19), l.CreatedDate, 120) AS LogTime, u.UserName, l.OpenBalanceCashAmount AS OpenBal,
       l.CloseSystemCashAmount AS SystemCash, l.CloseActualCashAmount AS Counted, l.CloseDepositCashAmount AS Deposit, l.CloseLeftCashAmount AS LeftCash
FROM SalWorkingDayLog l
JOIN SalWorkingDay w ON w.ID = l.WorkingDayID
JOIN GenBranch b ON b.ID = w.BranchID
LEFT JOIN SecSystemUser u ON u.ID = l.SystemUserID
WHERE b.BranchName = 'Alshellah'
ORDER BY l.CreatedDate DESC;
GO

-- D49
-- Test case: Preparation (pending work orders at the end of the run)
-- Purpose  : Columns of the vehicle table, to find the vehicles that QA created.
-- Expected : Metadata rows only.
-- Status   : Verified (2026-12-23)
SELECT c.ORDINAL_POSITION AS Pos, c.COLUMN_NAME, c.DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS c
WHERE c.TABLE_NAME = 'AutVehicle'
  AND (c.COLUMN_NAME LIKE '%Plate%' OR c.COLUMN_NAME LIKE 'Created%' OR c.COLUMN_NAME LIKE '%Branch%' OR c.COLUMN_NAME LIKE '%Customer%' OR c.COLUMN_NAME LIKE 'Is%')
ORDER BY c.ORDINAL_POSITION;
GO

-- D50
-- Test case: TC-CD-046, TC-CD-097
-- Purpose  : Payments dated 2026-12-23 grouped by the working day of the invoice, to compare the printed End Of Day
--            report (Cash In 7,000.00, Expected Cash 7,410.00) with the Z-Report on the screen (cash 2,090.00).
-- Expected : Only working day 2026-12-23 counts in its End Of Day report: cash 1,680.00.
-- Status   : Verified (2026-12-23)
SELECT w.WorkingDayNumber, CONVERT(varchar(10), w.WorkingDayDate, 120) AS WorkingDay, COUNT(DISTINCT i.ID) AS Invoices,
       MIN(i.InvoiceNumber) AS FirstInvoice, MAX(i.InvoiceNumber) AS LastInvoice,
       SUM(CASE WHEN m.PaymentMethodName = 'Cash' THEN p.PaymentAmount ELSE 0 END) AS CashIn,
       SUM(CASE WHEN m.PaymentMethodName <> 'Cash' THEN p.PaymentAmount ELSE 0 END) AS OtherPayments,
       SUM(p.PaymentAmount) AS AllPayments
FROM SalInvoice i JOIN SalWorkingDay w ON w.ID = i.WorkingDayID JOIN GenBranch b ON b.ID = w.BranchID
JOIN SalInvoiceReceiptInvoice ri ON ri.InvoiceID = i.ID JOIN SalInvoiceReceiptPayment p ON p.InvoiceReceiptID = ri.InvoiceReceiptID
JOIN GenLkpPaymentMethod m ON m.ID = p.PaymentMethodID
WHERE b.BranchName = 'Alshellah' AND i.InvoiceDate >= '2026-12-23' AND i.InvoiceDate < '2026-12-24'
GROUP BY w.WorkingDayNumber, w.WorkingDayDate
ORDER BY w.WorkingDayDate;
GO

-- D51
-- Test case: TC-CD-095 and the pending Work Orders at the end of the run
-- Purpose  : Last Work Orders of the branch with vehicle, status, total, working day and invoice.
-- Expected : WO 559 Completed 50.00 with an invoice; WO 560 Voided without an invoice.
-- Status   : Verified (2026-12-23)
SELECT TOP 15 o.WorkOrderNumber, v.VehiclePlate, s.DocumentStatusName, o.WorkOrderTotalAmount, CONVERT(varchar(19), o.WorkOrderDate, 120) AS WorkOrderDate, w.WorkingDayNumber, w.IsClosed,
       (SELECT STRING_AGG(i.InvoiceNumber, ', ') FROM SalWorkOrderInvoice wi JOIN SalInvoice i ON i.ID = wi.InvoiceID WHERE wi.WorkOrderID = o.ID) AS Invoices
FROM SalWorkOrder o
JOIN SalWorkingDay w ON w.ID = o.WorkingDayID
JOIN GenBranch b ON b.ID = w.BranchID
JOIN GenLkpDocumentStatus s ON s.ID = o.DocumentStatusID
LEFT JOIN AutVehicle v ON v.ID = o.VehicleID
WHERE b.BranchName = 'Alshellah'
ORDER BY o.WorkOrderNumber DESC;
GO

-- D52
-- Test case: stock chain check of the run on 2026-12-23
-- Purpose  : Quantity in and out per item of the branch store on 2026-12-23 against the quantity before the day.
-- Expected : Quantity before + movement of the day = quantity after; every movement has a document. A service moves no stock.
-- Status   : Verified (2026-12-23)
SELECT it.ItemNumber, it.ItemName, CASE WHEN EXISTS (SELECT 1 FROM InvItemService s WHERE s.ID = it.ID) THEN 'Service' ELSE 'Stock item' END AS ItemKind,
       SUM(CASE WHEN t.DocumentDate < '2026-12-23' THEN t.BaseItemQuantity ELSE 0 END) AS QtyBefore,
       SUM(CASE WHEN t.DocumentDate >= '2026-12-23' AND t.BaseItemQuantity > 0 THEN t.BaseItemQuantity ELSE 0 END) AS QtyIn,
       SUM(CASE WHEN t.DocumentDate >= '2026-12-23' AND t.BaseItemQuantity < 0 THEN t.BaseItemQuantity ELSE 0 END) AS QtyOut,
       SUM(t.BaseItemQuantity) AS QtyAfter,
       STRING_AGG(CASE WHEN t.DocumentDate >= '2026-12-23' THEN dt.DocumentTypeName + ' ' + CONVERT(varchar(5), t.DocumentDate, 108) END, ', ') AS Movements
FROM InvStoreTransaction t
JOIN InvItem it ON it.ID = t.ItemID
JOIN InvStore st ON st.ID = t.StoreID
LEFT JOIN GenLkpDocumentType dt ON dt.ID = t.DocumentTypeID
WHERE st.StoreName = 'Mohammad store - Branch Store'
GROUP BY it.ID, it.ItemNumber, it.ItemName
HAVING SUM(CASE WHEN t.DocumentDate >= '2026-12-23' THEN 1 ELSE 0 END) > 0
ORDER BY it.ItemNumber;
GO

-- D53
-- Test case: stock chain check, sales returns of a service
-- Purpose  : Every stock row of a service item in the branch store, to see which document writes stock for a service.
-- Expected : No rows, because a service holds no stock.
-- Status   : Verified (2026-12-23)
SELECT it.ItemNumber, it.ItemName, dt.DocumentTypeName, CONVERT(varchar(19), t.DocumentDate, 120) AS DocumentDate, t.BaseItemQuantity AS Qty, t.ItemCost
FROM InvStoreTransaction t
JOIN InvItem it ON it.ID = t.ItemID
JOIN InvItemService s ON s.ID = it.ID
JOIN InvStore st ON st.ID = t.StoreID
LEFT JOIN GenLkpDocumentType dt ON dt.ID = t.DocumentTypeID
WHERE st.StoreName = 'Mohammad store - Branch Store'
ORDER BY t.DocumentDate DESC;
GO

-- D54
-- Test case: TC-CD-055
-- Purpose  : Last working days of the branch with the number of invoices, returns and Work Orders and the values saved at the close,
--            to find days closed without any transaction and days that were opened while the day before was still open.
-- Expected : A day without documents closes with 0 or only its opening balance; Opened and Closed show which days were open together.
-- Status   : Verified (2026-12-23)
SELECT TOP 18 w.WorkingDayNumber, CONVERT(varchar(10), w.WorkingDayDate, 120) AS DayDate, CONVERT(varchar(16), w.OpenDate, 120) AS Opened, CONVERT(varchar(16), w.CloseDate, 120) AS Closed, w.IsClosed,
       (SELECT COUNT(*) FROM SalInvoice i WHERE i.WorkingDayID = w.ID) AS Invoices, (SELECT COUNT(*) FROM SalReturn r WHERE r.WorkingDayID = w.ID) AS Returns, (SELECT COUNT(*) FROM SalWorkOrder o WHERE o.WorkingDayID = w.ID) AS WOs,
       w.OpenBalanceCashAmount AS OpenBal, w.CloseSystemCashAmount AS SystemCash, w.CloseActualCashAmount AS Counted, w.CloseLeftCashAmount AS LeftCash, w.CloseDepositCashAmount AS Deposit
FROM SalWorkingDay w JOIN GenBranch b ON b.ID = w.BranchID
WHERE b.BranchName = 'Alshellah'
ORDER BY w.OpenDate DESC;
GO

-- D55
-- Test case: Preparation (5 pending Work Orders asked by the user)
-- Purpose  : Vehicles of QA customers and the QA vehicles, with the number of open Work Orders (status New).
-- Expected : At least 5 vehicles without an open Work Order.
-- Status   : Verified (2026-12-23)
SELECT v.VehiclePlate, c.CustomerName, v.DocumentStatusID AS VehicleStatus,
       (SELECT COUNT(*) FROM SalWorkOrder o WHERE o.VehicleID = v.ID AND o.DocumentStatusID = 1) AS OpenWOs
FROM AutVehicle v
LEFT JOIN SalCustomer c ON c.ID = v.CustomerID
WHERE c.CustomerName LIKE 'QA%' OR v.VehiclePlate IN ('5281DRB', '5282GZT', '1111BBB')
ORDER BY OpenWOs, v.VehiclePlate;
GO

-- D56
-- Test case: TC-CD-022, TC-CD-024, TC-CD-051, TC-CD-085
-- Purpose  : Work Orders kept from 2026-12-23 (and WO 371 kept on 2026-12-20): status, working day, shifted columns and invoice, before and after the next Open Day.
-- Expected : After the close IsShiftedEOD = 1 and ShiftedFrom = TO_11000059; after the next Open Day the WorkingDayNumber is the new day.
-- Status   : Verified (2026-12-24)
SELECT o.WorkOrderNumber, v.VehiclePlate, s.DocumentStatusName, w.WorkingDayNumber, w.IsClosed, o.IsShiftedEOD, f.WorkingDayNumber AS ShiftedFrom, CONVERT(varchar(19), o.ModifiedOn, 120) AS ModifiedOn,
       (SELECT STRING_AGG(i.InvoiceNumber + ' on ' + iw.WorkingDayNumber, ', ') FROM SalWorkOrderInvoice wi JOIN SalInvoice i ON i.ID = wi.InvoiceID JOIN SalWorkingDay iw ON iw.ID = i.WorkingDayID WHERE wi.WorkOrderID = o.ID) AS Invoices
FROM SalWorkOrder o
JOIN SalWorkingDay w ON w.ID = o.WorkingDayID
JOIN GenLkpDocumentStatus s ON s.ID = o.DocumentStatusID
LEFT JOIN AutVehicle v ON v.ID = o.VehicleID
LEFT JOIN SalWorkingDay f ON f.ID = o.ShiftedFromWorkingDayID
WHERE o.IsShiftedEOD = 1
   OR o.WorkOrderNumber IN ('WO - TO_11000371', 'WO - TO_11000556', 'WO - TO_11000558', 'WO - TO_11000562', 'WO - TO_11000563', 'WO - TO_11000564', 'WO - TO_11000565', 'WO - TO_11000566')
ORDER BY o.WorkOrderNumber DESC;
GO

-- D57
-- Test case: TC-CD-084
-- Purpose  : Tables that can hold a user log or event, with their row count, to look for the cancelled start balance.
-- Expected : A table with a row for the cancellation (story 431, 4.4.2).
-- Status   : Verified (2026-12-24)
SELECT t.name AS TableName, SUM(p.rows) AS TableRows, MAX(t.create_date) AS CreatedOn
FROM sys.tables t
JOIN sys.partitions p ON p.object_id = t.object_id AND p.index_id IN (0, 1)
WHERE t.name LIKE '%Log%' OR t.name LIKE '%Audit%' OR t.name LIKE '%History%' OR t.name LIKE '%Event%' OR t.name LIKE '%Session%'
GROUP BY t.name
HAVING SUM(p.rows) > 0
ORDER BY t.name;
GO

-- D58
-- Test case: TC-CD-024 (Executive Summary and stock check of the kept Work Order)
-- Purpose  : Invoice of the kept WO on the new working day, with total, payment method and the number of stock rows made on 2026-12-24.
-- Expected : INV - TO_11000391 on TO_11000060, total 50.00, Cash 50.00; a service moves no stock (0 rows).
-- Status   : Verified (2026-12-24)
SELECT i.InvoiceNumber, w.WorkingDayNumber, CONVERT(varchar(19), i.InvoiceDate, 120) AS InvoiceDate, i.InvoiceTotalAmount, m.PaymentMethodName, p.PaymentAmount,
       (SELECT COUNT(*) FROM InvStoreTransaction t JOIN InvStore st ON st.ID = t.StoreID WHERE st.StoreName = 'Mohammad store - Branch Store' AND t.DocumentDate >= '2026-12-24') AS StockRowsToday
FROM SalInvoice i
JOIN SalWorkingDay w ON w.ID = i.WorkingDayID
JOIN SalInvoiceReceiptInvoice ri ON ri.InvoiceID = i.ID
JOIN SalInvoiceReceiptPayment p ON p.InvoiceReceiptID = ri.InvoiceReceiptID
JOIN GenLkpPaymentMethod m ON m.ID = p.PaymentMethodID
WHERE i.InvoiceNumber = 'INV - TO_11000391';
GO

-- D59
-- Test case: TC-CD-024 (Bug 3324)
-- Purpose  : The two shifted flags on the Work Orders kept on 2026-12-23 and on the invoices made from them.
-- Expected : An invoice made from a kept Work Order has IsShiftedEOD and ShiftedFromWorkingDayID filled (user, 2026-12-27).
-- Status   : Verified (2026-12-27): INV 391 and 392 NULL, 0 invoices with flags
SELECT o.WorkOrderNumber, w.WorkingDayNumber AS WODay, o.IsShiftedEOD AS WO_IsShiftedEOD, o.ShiftedFromWorkingDayID AS WO_ShiftedFrom,
       i.InvoiceNumber, iw.WorkingDayNumber AS InvoiceDay, i.IsShiftedEOD AS INV_IsShiftedEOD, i.ShiftedFromWorkingDayID AS INV_ShiftedFrom,
       (SELECT COUNT(*) FROM SalInvoice x WHERE x.IsShiftedEOD IS NOT NULL OR x.ShiftedFromWorkingDayID IS NOT NULL) AS InvoicesWithFlags
FROM SalWorkOrder o
JOIN SalWorkingDay w ON w.ID = o.WorkingDayID
LEFT JOIN SalWorkOrderInvoice wi ON wi.WorkOrderID = o.ID
LEFT JOIN SalInvoice i ON i.ID = wi.InvoiceID
LEFT JOIN SalWorkingDay iw ON iw.ID = i.WorkingDayID
WHERE o.WorkOrderNumber IN ('WO - TO_11000556', 'WO - TO_11000558', 'WO - TO_11000562', 'WO - TO_11000563', 'WO - TO_11000564', 'WO - TO_11000565', 'WO - TO_11000566')
   OR i.ID = '3E25AFBB-9239-4201-A02E-A8037490E5F5'
ORDER BY o.WorkOrderNumber;
GO

-- D60
-- Test case: TC-CD-021, TC-CD-022, TC-CD-085 (Bug 3324)
-- Purpose  : For the kept Work Orders: the date they were opened, the working day of that date, the day they are on now and the day in ShiftedFromWorkingDayID.
-- Expected : ShiftedFromWorkingDayID is the working day on which the Work Order was opened (user, 2026-12-27).
-- Status   : Verified (2026-12-27): 5 kept Work Orders show TO_11000061 instead of the day they were opened
SELECT o.WorkOrderNumber, o.ID, s.DocumentStatusName, CONVERT(varchar(19), o.WorkOrderDate, 120) AS WorkOrderDate,
       (SELECT STRING_AGG(d.WorkingDayNumber, ', ') FROM SalWorkingDay d WHERE d.BranchID = o.BranchID AND CAST(d.WorkingDayDate AS date) = CAST(o.WorkOrderDate AS date)) AS DayOfThatDate,
       w.WorkingDayNumber AS CurrentDay, CONVERT(varchar(10), w.WorkingDayDate, 120) AS CurrentDayDate, w.IsClosed, o.IsShiftedEOD, f.WorkingDayNumber AS ShiftedFrom, CONVERT(varchar(19), o.ModifiedOn, 120) AS ModifiedOn
FROM SalWorkOrder o
JOIN SalWorkingDay w ON w.ID = o.WorkingDayID
JOIN GenLkpDocumentStatus s ON s.ID = o.DocumentStatusID
LEFT JOIN SalWorkingDay f ON f.ID = o.ShiftedFromWorkingDayID
WHERE o.WorkingDayID = '918281FB-15E4-4FCD-9E8A-B4AE94517BB8'
ORDER BY o.WorkOrderNumber;
GO

-- D61
-- Test case: Close and reopen of 2026-12-27 (asked by the user)
-- Purpose  : Working day of 2026-12-27 as it is now, then every open, close and reopen row, oldest first.
-- Expected : One row per open, close and reopen with the amounts of that moment.
-- Status   : Executed 2026-12-27 in SSMS (ReadUser)
SELECT 'Day now' AS RowType, w.WorkingDayNumber, w.IsClosed, CONVERT(varchar(19), w.CloseDate, 120) AS LogTime, NULL AS UserName, w.OpenBalanceCashAmount AS OpenBal,
       w.CloseSystemCashAmount AS SystemCash, w.CloseActualCashAmount AS Counted, w.CloseDepositCashAmount AS Deposit, w.CloseLeftCashAmount AS LeftCash, w.WorkingDayNote AS Note
FROM SalWorkingDay w JOIN GenBranch b ON b.ID = w.BranchID
WHERE b.BranchName = 'Alshellah' AND w.WorkingDayDate >= '2026-12-27' AND w.WorkingDayDate < '2026-12-28'
UNION ALL
SELECT 'Log', w.WorkingDayNumber, l.IsClosed, CONVERT(varchar(19), l.CreatedDate, 120), u.UserName, l.OpenBalanceCashAmount,
       l.CloseSystemCashAmount, l.CloseActualCashAmount, l.CloseDepositCashAmount, l.CloseLeftCashAmount, NULL
FROM SalWorkingDayLog l JOIN SalWorkingDay w ON w.ID = l.WorkingDayID JOIN GenBranch b ON b.ID = w.BranchID LEFT JOIN SecSystemUser u ON u.ID = l.SystemUserID
WHERE b.BranchName = 'Alshellah' AND w.WorkingDayDate >= '2026-12-27' AND w.WorkingDayDate < '2026-12-28'
ORDER BY RowType, LogTime;
GO

-- D62
-- Test case: Close and reopen of 2026-12-27 (asked by the user)
-- Purpose  : Every payment and refund on the working day of 2026-12-27.
-- Expected : Opening + cash receipts - cash refunds - deposits = expected cash.
-- Status   : Executed 2026-12-27 in SSMS (ReadUser)
SELECT 'Invoice' AS DocType, i.InvoiceNumber AS DocNumber, CONVERT(varchar(19), i.InvoiceDate, 120) AS DocDate, w.WorkingDayNumber, m.PaymentMethodName, p.PaymentAmount AS Amount
FROM SalInvoice i JOIN SalWorkingDay w ON w.ID = i.WorkingDayID JOIN GenBranch b ON b.ID = w.BranchID
JOIN SalInvoiceReceiptInvoice ri ON ri.InvoiceID = i.ID JOIN SalInvoiceReceiptPayment p ON p.InvoiceReceiptID = ri.InvoiceReceiptID JOIN GenLkpPaymentMethod m ON m.ID = p.PaymentMethodID
WHERE b.BranchName = 'Alshellah' AND w.WorkingDayDate >= '2026-12-27' AND w.WorkingDayDate < '2026-12-28'
UNION ALL
SELECT 'Return', r.ReturnNumber, CONVERT(varchar(19), r.ReturnDate, 120), w.WorkingDayNumber, m.PaymentMethodName, -p.PaymentAmount
FROM SalReturn r JOIN SalWorkingDay w ON w.ID = r.WorkingDayID JOIN GenBranch b ON b.ID = w.BranchID
JOIN SalReturnReceiptReturn rr ON rr.ReturnID = r.ID JOIN SalReturnReceiptPayment p ON p.ReturnReceiptID = rr.ReturnReceiptID JOIN GenLkpPaymentMethod m ON m.ID = p.PaymentMethodID
WHERE b.BranchName = 'Alshellah' AND w.WorkingDayDate >= '2026-12-27' AND w.WorkingDayDate < '2026-12-28'
ORDER BY DocDate;
GO

-- D63
-- Test case: Close and reopen of 2026-12-27 (asked by the user)
-- Purpose  : Counted rows per payment method saved for the day 2026-12-27.
-- Expected : System and counted value per method.
-- Status   : Executed 2026-12-27 in SSMS (ReadUser)
SELECT w.WorkingDayNumber, m.PaymentMethodName, c.*
FROM SalWorkingDayPaymentCounted c JOIN SalWorkingDay w ON w.ID = c.WorkingDayID JOIN GenBranch b ON b.ID = w.BranchID JOIN GenLkpPaymentMethod m ON m.ID = c.PaymentMethodID
WHERE b.BranchName = 'Alshellah' AND w.WorkingDayDate >= '2026-12-27' AND w.WorkingDayDate < '2026-12-28'
ORDER BY m.ID;
GO

-- D64
-- Test case: Close and reopen of 2026-12-27 (asked by the user)
-- Purpose  : Drawer log rows of 2026-12-27 with reason and the full note (the reopen row keeps the values of the close before).
-- Expected : One row per drawer opening and per reopen.
-- Status   : Executed 2026-12-27 in SSMS (ReadUser)
SELECT CONVERT(varchar(19), l.CreatedDate, 120) AS CreatedDate, u.UserName, r.CashDrawerReasonName, SUBSTRING(l.ReasonNote, 1, 130) AS Note1, SUBSTRING(l.ReasonNote, 131, 200) AS Note2
FROM SalCashDrawerLog l
JOIN SalWorkingDay w ON w.ID = l.WorkingDayID
LEFT JOIN SecSystemUser u ON u.ID = l.SystemUserID
LEFT JOIN SalCashDrawerLogReason x ON x.CashDrawerLogID = l.ID
LEFT JOIN SalLkpCashDrawerReason r ON r.ID = x.CashDrawerReasonID
WHERE w.ID = '918281FB-15E4-4FCD-9E8A-B4AE94517BB8'
ORDER BY l.CreatedDate;
GO

-- D67
-- Purpose  : The working day now and every open, close and reopen row.
-- Expected : Last close: system 710.00, counted 710.00, deposit 710.00, left 0. Day: 860.00.
-- Status   : Written
SELECT 'Day now' AS RowType, w.WorkingDayNumber, w.IsClosed, CONVERT(varchar(19), w.CloseDate, 120) AS LogTime, w.OpenBalanceCashAmount AS OpenBal,
       w.CloseSystemCashAmount AS SystemCash, w.CloseActualCashAmount AS Counted, w.CloseDepositCashAmount AS Deposit, w.CloseLeftCashAmount AS LeftCash
FROM SalWorkingDay w WHERE w.WorkingDayNumber = 'TO_11000062'
UNION ALL
SELECT 'Log', w.WorkingDayNumber, l.IsClosed, CONVERT(varchar(19), l.CreatedDate, 120), l.OpenBalanceCashAmount, l.CloseSystemCashAmount, l.CloseActualCashAmount, l.CloseDepositCashAmount, l.CloseLeftCashAmount
FROM SalWorkingDayLog l JOIN SalWorkingDay w ON w.ID = l.WorkingDayID WHERE w.WorkingDayNumber = 'TO_11000062'
ORDER BY RowType, LogTime;

-- D68
-- Purpose  : Every payment of the day.
-- Expected : 4 invoices, Cash, total 860.00.
-- Status   : Written
SELECT i.InvoiceNumber, CONVERT(varchar(19), i.InvoiceDate, 120) AS InvoiceDate, i.InvoiceTotalAmount, m.PaymentMethodName, p.PaymentAmount, SUM(p.PaymentAmount) OVER () AS DayTotal
FROM SalInvoice i JOIN SalWorkingDay w ON w.ID = i.WorkingDayID
JOIN SalInvoiceReceiptInvoice ri ON ri.InvoiceID = i.ID JOIN SalInvoiceReceiptPayment p ON p.InvoiceReceiptID = ri.InvoiceReceiptID JOIN GenLkpPaymentMethod m ON m.ID = p.PaymentMethodID
WHERE w.WorkingDayNumber = 'TO_11000062' ORDER BY i.InvoiceDate;
GO

-- D65
-- Purpose  : The five Work Orders kept for the next day: status and the two shifted flags.
-- Expected : Not invoiced, IsShiftedEOD = 1, ShiftedFrom = TO_11000062.
-- Status   : Written
SELECT o.WorkOrderNumber, v.VehiclePlate, s.DocumentStatusName, w.WorkingDayNumber, w.IsClosed, o.IsShiftedEOD, f.WorkingDayNumber AS ShiftedFrom, CONVERT(varchar(19), o.ModifiedOn, 120) AS ModifiedOn,
       (SELECT COUNT(*) FROM SalWorkOrderInvoice wi WHERE wi.WorkOrderID = o.ID) AS Invoices
FROM SalWorkOrder o JOIN SalWorkingDay w ON w.ID = o.WorkingDayID JOIN GenLkpDocumentStatus s ON s.ID = o.DocumentStatusID
LEFT JOIN AutVehicle v ON v.ID = o.VehicleID LEFT JOIN SalWorkingDay f ON f.ID = o.ShiftedFromWorkingDayID
WHERE o.WorkOrderNumber IN ('WO - TO_11000573', 'WO - TO_11000574', 'WO - TO_11000575', 'WO - TO_11000576', 'WO - TO_11000577')
ORDER BY o.WorkOrderNumber;

-- D66
-- Purpose  : Counted rows per payment method of the day.
-- Expected : Cash close row 860.00 / 860.00 (150.00 + 710.00).
-- Status   : Written
SELECT w.WorkingDayNumber, m.PaymentMethodName, c.IsClosed, c.SystemAmount, c.ActualAmount, CONVERT(varchar(19), c.ModifiedOn, 120) AS ModifiedOn
FROM SalWorkingDayPaymentCounted c JOIN SalWorkingDay w ON w.ID = c.WorkingDayID JOIN GenLkpPaymentMethod m ON m.ID = c.PaymentMethodID
WHERE w.WorkingDayNumber = 'TO_11000062' ORDER BY m.ID, c.IsClosed;
GO

-- D69
-- Purpose  : Day 2026-12-29 (and the day before): the saved day, then every open, close and reopen row of 2026-12-29.
-- Expected : Expected cash of each session = opening or left cash + cash sales - cash refunds; the day row adds up all closes.
-- Status   : Written
SELECT 'Day now' AS RowType, w.WorkingDayNumber, w.IsClosed, CONVERT(varchar(19), w.OpenDate, 120) AS OpenTime, CONVERT(varchar(19), w.CloseDate, 120) AS LogTime, w.OpenBalanceCashAmount AS OpenBal, w.CloseSystemCashAmount AS SystemCash, w.CloseActualCashAmount AS Counted, w.CloseDepositCashAmount AS Deposit, w.CloseLeftCashAmount AS LeftCash
FROM SalWorkingDay w JOIN GenBranch b ON b.ID = w.BranchID WHERE b.BranchName = 'Alshellah' AND w.OpenDate >= '2026-12-28'
UNION ALL
SELECT 'Log', w.WorkingDayNumber, l.IsClosed, NULL, CONVERT(varchar(19), l.CreatedDate, 120), l.OpenBalanceCashAmount, l.CloseSystemCashAmount, l.CloseActualCashAmount, l.CloseDepositCashAmount, l.CloseLeftCashAmount
FROM SalWorkingDayLog l JOIN SalWorkingDay w ON w.ID = l.WorkingDayID JOIN GenBranch b ON b.ID = w.BranchID WHERE b.BranchName = 'Alshellah' AND l.CreatedDate >= '2026-12-29'
ORDER BY RowType, LogTime;
-- D70
-- Purpose  : Every payment and refund of 2026-12-29 on terminal TO_11, also without a working day.
-- Expected : The totals per session and method equal the closes of D69 and the rows of D71.
-- Status   : Written
SELECT 'Invoice' AS DocType, i.InvoiceNumber AS DocNumber, CONVERT(varchar(19), i.InvoiceDate, 120) AS DocDate, w.WorkingDayNumber, i.DocumentStatusID AS DocStatus, i.InvoiceTotalAmount AS DocTotal, m.PaymentMethodName, p.PaymentAmount AS Amount
FROM SalInvoice i LEFT JOIN SalWorkingDay w ON w.ID = i.WorkingDayID LEFT JOIN SalInvoiceReceiptInvoice ri ON ri.InvoiceID = i.ID LEFT JOIN SalInvoiceReceiptPayment p ON p.InvoiceReceiptID = ri.InvoiceReceiptID LEFT JOIN GenLkpPaymentMethod m ON m.ID = p.PaymentMethodID
WHERE i.InvoiceNumber LIKE '%TO[_]11%' AND i.InvoiceDate >= '2026-12-29'
UNION ALL
SELECT 'Return', r.ReturnNumber, CONVERT(varchar(19), r.ReturnDate, 120), w.WorkingDayNumber, r.DocumentStatusID, NULL, m.PaymentMethodName, -p.PaymentAmount
FROM SalReturn r LEFT JOIN SalWorkingDay w ON w.ID = r.WorkingDayID LEFT JOIN SalReturnReceiptReturn rr ON rr.ReturnID = r.ID LEFT JOIN SalReturnReceiptPayment p ON p.ReturnReceiptID = rr.ReturnReceiptID LEFT JOIN GenLkpPaymentMethod m ON m.ID = p.PaymentMethodID
WHERE r.ReturnNumber LIKE '%TO[_]11%' AND r.ReturnDate >= '2026-12-29'
ORDER BY DocDate;


-- D73
-- Purpose  : Returns of 2026-12-29 with the original invoice, its working day and how it was paid; then the drawer log of the day.
-- Expected : The refund is not more than the paid amount; one drawer log row per drawer opening and reopen.
-- Status   : Written
SELECT r.ReturnNumber, CONVERT(varchar(19), r.ReturnDate, 120) AS ReturnDate, i.InvoiceNumber, CONVERT(varchar(19), i.InvoiceDate, 120) AS InvoiceDate, w.WorkingDayNumber AS InvoiceDay, i.InvoiceTotalAmount, m.PaymentMethodName AS PaidBy, p.PaymentAmount AS PaidAmount
FROM SalReturn r JOIN SalInvoice i ON i.ID = r.InvoiceID LEFT JOIN SalWorkingDay w ON w.ID = i.WorkingDayID LEFT JOIN SalInvoiceReceiptInvoice ri ON ri.InvoiceID = i.ID LEFT JOIN SalInvoiceReceiptPayment p ON p.InvoiceReceiptID = ri.InvoiceReceiptID LEFT JOIN GenLkpPaymentMethod m ON m.ID = p.PaymentMethodID
WHERE r.ReturnNumber LIKE '%TO[_]11%' AND r.ReturnDate >= '2026-12-29';
SELECT CONVERT(varchar(19), l.CreatedDate, 120) AS CreatedDate, r.CashDrawerReasonName, SUBSTRING(l.ReasonNote, 1, 130) AS Note1, SUBSTRING(l.ReasonNote, 131, 200) AS Note2
FROM SalCashDrawerLog l JOIN SalWorkingDay w ON w.ID = l.WorkingDayID LEFT JOIN SalCashDrawerLogReason x ON x.CashDrawerLogID = l.ID LEFT JOIN SalLkpCashDrawerReason r ON r.ID = x.CashDrawerReasonID
WHERE w.WorkingDayNumber = 'TO_11000063' ORDER BY l.CreatedDate;

-- D71
-- Purpose  : Counted rows per payment method of the day opened on 2026-12-29.
-- Expected : One Open Day row (IsClosed 0) and the close rows (IsClosed 1) with the total of the day per method.
-- Status   : Written
SELECT w.WorkingDayNumber, m.PaymentMethodName, c.IsClosed, c.SystemAmount, c.ActualAmount, CONVERT(varchar(19), c.ModifiedOn, 120) AS ModifiedOn
FROM SalWorkingDayPaymentCounted c JOIN SalWorkingDay w ON w.ID = c.WorkingDayID JOIN GenBranch b ON b.ID = w.BranchID JOIN GenLkpPaymentMethod m ON m.ID = c.PaymentMethodID
WHERE b.BranchName = 'Alshellah' AND w.OpenDate >= '2026-12-29' ORDER BY w.WorkingDayNumber, m.ID, c.IsClosed;
-- D72
-- Purpose  : The five Work Orders kept on 2026-12-28 and every Work Order now on the new day: working day, shifted flags, invoice.
-- Expected : The kept Work Orders are on the new day with IsShiftedEOD = 1 and ShiftedFrom = TO_11000062.
-- Status   : Written
SELECT o.WorkOrderNumber, CONVERT(varchar(19), o.WorkOrderDate, 120) AS WODate, s.DocumentStatusName, w.WorkingDayNumber, o.IsShiftedEOD, f.WorkingDayNumber AS ShiftedFrom, i.InvoiceNumber, i.IsShiftedEOD AS INV_Shifted, fi.WorkingDayNumber AS INV_ShiftedFrom, CONVERT(varchar(19), o.ModifiedOn, 120) AS ModifiedOn
FROM SalWorkOrder o JOIN SalWorkingDay w ON w.ID = o.WorkingDayID JOIN GenBranch b ON b.ID = w.BranchID JOIN GenLkpDocumentStatus s ON s.ID = o.DocumentStatusID LEFT JOIN SalWorkingDay f ON f.ID = o.ShiftedFromWorkingDayID
LEFT JOIN SalWorkOrderInvoice wi ON wi.WorkOrderID = o.ID LEFT JOIN SalInvoice i ON i.ID = wi.InvoiceID LEFT JOIN SalWorkingDay fi ON fi.ID = i.ShiftedFromWorkingDayID
WHERE b.BranchName = 'Alshellah' AND (w.OpenDate >= '2026-12-29' OR o.WorkOrderNumber BETWEEN 'WO - TO_11000573' AND 'WO - TO_11000577') ORDER BY o.WorkOrderNumber;

-- D74
-- Purpose  : Retest of Bug 3477 (build 1.2.624): day TO_11000063 after one more reopen and close, with every open, close and reopen row.
-- Expected : The close with system -50, counted 0 and deposit 0 does not change the day totals: system 50, counted 100, deposit 100.
-- Status   : Written (2026-12-29)
SELECT 'Day now' AS RowType, w.WorkingDayNumber, w.IsClosed, CONVERT(varchar(19), w.CloseDate, 120) AS LogTime, w.OpenBalanceCashAmount AS OpenBal, w.CloseSystemCashAmount AS SystemCash, w.CloseActualCashAmount AS Counted, w.CloseDepositCashAmount AS Deposit, w.CloseLeftCashAmount AS LeftCash
FROM SalWorkingDay w WHERE w.WorkingDayNumber = 'TO_11000063'
UNION ALL
SELECT 'Log', w.WorkingDayNumber, l.IsClosed, CONVERT(varchar(19), l.CreatedDate, 120), l.OpenBalanceCashAmount, l.CloseSystemCashAmount, l.CloseActualCashAmount, l.CloseDepositCashAmount, l.CloseLeftCashAmount
FROM SalWorkingDayLog l JOIN SalWorkingDay w ON w.ID = l.WorkingDayID WHERE w.WorkingDayNumber = 'TO_11000063'
ORDER BY RowType, LogTime;
SELECT m.PaymentMethodName, c.IsClosed, c.SystemAmount, c.ActualAmount, CONVERT(varchar(19), c.ModifiedOn, 120) AS ModifiedOn
FROM SalWorkingDayPaymentCounted c JOIN SalWorkingDay w ON w.ID = c.WorkingDayID JOIN GenLkpPaymentMethod m ON m.ID = c.PaymentMethodID
WHERE w.WorkingDayNumber = 'TO_11000063' ORDER BY m.ID, c.IsClosed;
