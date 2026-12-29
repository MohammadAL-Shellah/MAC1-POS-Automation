-- Story US-432. Close of 2026-12-28 on build 1.2.620 (asked by the user). Read only, SELECT only.
-- Same queries as D65 to D68 at the end of the US-432-Closing-Day.sql tab in SSMS (that tab is not saved yet).

-- D65
-- Purpose  : The five Work Orders kept for the next day: status and the two shifted flags.
-- Expected : Not invoiced, IsShiftedEOD = 1, ShiftedFrom = TO_11000062.
-- Status   : Verified (2026-12-28, SSMS)
SELECT o.WorkOrderNumber, v.VehiclePlate, s.DocumentStatusName, w.WorkingDayNumber, w.IsClosed, o.IsShiftedEOD, f.WorkingDayNumber AS ShiftedFrom, CONVERT(varchar(19), o.ModifiedOn, 120) AS ModifiedOn,
       (SELECT COUNT(*) FROM SalWorkOrderInvoice wi WHERE wi.WorkOrderID = o.ID) AS Invoices
FROM SalWorkOrder o JOIN SalWorkingDay w ON w.ID = o.WorkingDayID JOIN GenLkpDocumentStatus s ON s.ID = o.DocumentStatusID
LEFT JOIN AutVehicle v ON v.ID = o.VehicleID LEFT JOIN SalWorkingDay f ON f.ID = o.ShiftedFromWorkingDayID
WHERE o.WorkOrderNumber IN ('WO - TO_11000573', 'WO - TO_11000574', 'WO - TO_11000575', 'WO - TO_11000576', 'WO - TO_11000577')
ORDER BY o.WorkOrderNumber;

-- D66
-- Purpose  : Counted rows per payment method of the day.
-- Expected : Cash close row 860.00 / 860.00 (150.00 + 710.00).
-- Status   : Verified (2026-12-28, SSMS)
SELECT w.WorkingDayNumber, m.PaymentMethodName, c.IsClosed, c.SystemAmount, c.ActualAmount, CONVERT(varchar(19), c.ModifiedOn, 120) AS ModifiedOn
FROM SalWorkingDayPaymentCounted c JOIN SalWorkingDay w ON w.ID = c.WorkingDayID JOIN GenLkpPaymentMethod m ON m.ID = c.PaymentMethodID
WHERE w.WorkingDayNumber = 'TO_11000062' ORDER BY m.ID, c.IsClosed;
GO

-- D67
-- Purpose  : The working day now and every open, close and reopen row.
-- Expected : Last close: system 710.00, counted 710.00, deposit 710.00, left 0. Day: 860.00.
-- Status   : Verified (2026-12-28, SSMS)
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
-- Status   : Verified (2026-12-28, SSMS)
SELECT i.InvoiceNumber, CONVERT(varchar(19), i.InvoiceDate, 120) AS InvoiceDate, i.InvoiceTotalAmount, m.PaymentMethodName, p.PaymentAmount, SUM(p.PaymentAmount) OVER () AS DayTotal
FROM SalInvoice i JOIN SalWorkingDay w ON w.ID = i.WorkingDayID
JOIN SalInvoiceReceiptInvoice ri ON ri.InvoiceID = i.ID JOIN SalInvoiceReceiptPayment p ON p.InvoiceReceiptID = ri.InvoiceReceiptID JOIN GenLkpPaymentMethod m ON m.ID = p.PaymentMethodID
WHERE w.WorkingDayNumber = 'TO_11000062' ORDER BY i.InvoiceDate;
GO
