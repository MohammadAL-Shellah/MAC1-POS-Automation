-- Story US-432. Opens and closes of 2026-12-29 made by the user (TO_11000063). Read only, SELECT only.
-- Same queries are at the end of the US-432-Closing-Day.sql tab in SSMS (that tab is not saved yet).

-- D69
-- Purpose  : Day 2026-12-29 (and the day before): the saved day, then every open, close and reopen row of 2026-12-29.
-- Expected : Expected cash of each session = opening or left cash + cash sales - cash refunds; the day row adds up all closes.
-- Status   : Verified (2026-12-29, SSMS)
SELECT 'Day now' AS RowType, w.WorkingDayNumber, w.IsClosed, CONVERT(varchar(19), w.OpenDate, 120) AS OpenTime, CONVERT(varchar(19), w.CloseDate, 120) AS LogTime, w.OpenBalanceCashAmount AS OpenBal, w.CloseSystemCashAmount AS SystemCash, w.CloseActualCashAmount AS Counted, w.CloseDepositCashAmount AS Deposit, w.CloseLeftCashAmount AS LeftCash
FROM SalWorkingDay w JOIN GenBranch b ON b.ID = w.BranchID WHERE b.BranchName = 'Alshellah' AND w.OpenDate >= '2026-12-28'
UNION ALL
SELECT 'Log', w.WorkingDayNumber, l.IsClosed, NULL, CONVERT(varchar(19), l.CreatedDate, 120), l.OpenBalanceCashAmount, l.CloseSystemCashAmount, l.CloseActualCashAmount, l.CloseDepositCashAmount, l.CloseLeftCashAmount
FROM SalWorkingDayLog l JOIN SalWorkingDay w ON w.ID = l.WorkingDayID JOIN GenBranch b ON b.ID = w.BranchID WHERE b.BranchName = 'Alshellah' AND l.CreatedDate >= '2026-12-29'
ORDER BY RowType, LogTime;
-- D70
-- Purpose  : Every payment and refund of 2026-12-29 on terminal TO_11, also without a working day.
-- Expected : The totals per session and method equal the closes of D69 and the rows of D71.
-- Status   : Verified (2026-12-29, SSMS)
SELECT 'Invoice' AS DocType, i.InvoiceNumber AS DocNumber, CONVERT(varchar(19), i.InvoiceDate, 120) AS DocDate, w.WorkingDayNumber, i.DocumentStatusID AS DocStatus, i.InvoiceTotalAmount AS DocTotal, m.PaymentMethodName, p.PaymentAmount AS Amount
FROM SalInvoice i LEFT JOIN SalWorkingDay w ON w.ID = i.WorkingDayID LEFT JOIN SalInvoiceReceiptInvoice ri ON ri.InvoiceID = i.ID LEFT JOIN SalInvoiceReceiptPayment p ON p.InvoiceReceiptID = ri.InvoiceReceiptID LEFT JOIN GenLkpPaymentMethod m ON m.ID = p.PaymentMethodID
WHERE i.InvoiceNumber LIKE '%TO[_]11%' AND i.InvoiceDate >= '2026-12-29'
UNION ALL
SELECT 'Return', r.ReturnNumber, CONVERT(varchar(19), r.ReturnDate, 120), w.WorkingDayNumber, r.DocumentStatusID, NULL, m.PaymentMethodName, -p.PaymentAmount
FROM SalReturn r LEFT JOIN SalWorkingDay w ON w.ID = r.WorkingDayID LEFT JOIN SalReturnReceiptReturn rr ON rr.ReturnID = r.ID LEFT JOIN SalReturnReceiptPayment p ON p.ReturnReceiptID = rr.ReturnReceiptID LEFT JOIN GenLkpPaymentMethod m ON m.ID = p.PaymentMethodID
WHERE r.ReturnNumber LIKE '%TO[_]11%' AND r.ReturnDate >= '2026-12-29'
ORDER BY DocDate;
-- D71
-- Purpose  : Counted rows per payment method of the day opened on 2026-12-29.
-- Expected : One Open Day row (IsClosed 0) and the close rows (IsClosed 1) with the total of the day per method.
-- Status   : Verified (2026-12-29, SSMS)
SELECT w.WorkingDayNumber, m.PaymentMethodName, c.IsClosed, c.SystemAmount, c.ActualAmount, CONVERT(varchar(19), c.ModifiedOn, 120) AS ModifiedOn
FROM SalWorkingDayPaymentCounted c JOIN SalWorkingDay w ON w.ID = c.WorkingDayID JOIN GenBranch b ON b.ID = w.BranchID JOIN GenLkpPaymentMethod m ON m.ID = c.PaymentMethodID
WHERE b.BranchName = 'Alshellah' AND w.OpenDate >= '2026-12-29' ORDER BY w.WorkingDayNumber, m.ID, c.IsClosed;
-- D72
-- Purpose  : The five Work Orders kept on 2026-12-28 and every Work Order now on the new day: working day, shifted flags, invoice.
-- Expected : The kept Work Orders are on the new day with IsShiftedEOD = 1 and ShiftedFrom = TO_11000062.
-- Status   : Verified (2026-12-29, SSMS)
SELECT o.WorkOrderNumber, CONVERT(varchar(19), o.WorkOrderDate, 120) AS WODate, s.DocumentStatusName, w.WorkingDayNumber, o.IsShiftedEOD, f.WorkingDayNumber AS ShiftedFrom, i.InvoiceNumber, i.IsShiftedEOD AS INV_Shifted, fi.WorkingDayNumber AS INV_ShiftedFrom, CONVERT(varchar(19), o.ModifiedOn, 120) AS ModifiedOn
FROM SalWorkOrder o JOIN SalWorkingDay w ON w.ID = o.WorkingDayID JOIN GenBranch b ON b.ID = w.BranchID JOIN GenLkpDocumentStatus s ON s.ID = o.DocumentStatusID LEFT JOIN SalWorkingDay f ON f.ID = o.ShiftedFromWorkingDayID
LEFT JOIN SalWorkOrderInvoice wi ON wi.WorkOrderID = o.ID LEFT JOIN SalInvoice i ON i.ID = wi.InvoiceID LEFT JOIN SalWorkingDay fi ON fi.ID = i.ShiftedFromWorkingDayID
WHERE b.BranchName = 'Alshellah' AND (w.OpenDate >= '2026-12-29' OR o.WorkOrderNumber BETWEEN 'WO - TO_11000573' AND 'WO - TO_11000577') ORDER BY o.WorkOrderNumber;
-- D73
-- Purpose  : Returns of 2026-12-29 with the original invoice, its working day and how it was paid; then the drawer log of the day.
-- Expected : The refund is not more than the paid amount; one drawer log row per drawer opening and reopen.
-- Status   : Verified (2026-12-29, SSMS)
SELECT r.ReturnNumber, CONVERT(varchar(19), r.ReturnDate, 120) AS ReturnDate, i.InvoiceNumber, CONVERT(varchar(19), i.InvoiceDate, 120) AS InvoiceDate, w.WorkingDayNumber AS InvoiceDay, i.InvoiceTotalAmount, m.PaymentMethodName AS PaidBy, p.PaymentAmount AS PaidAmount
FROM SalReturn r JOIN SalInvoice i ON i.ID = r.InvoiceID LEFT JOIN SalWorkingDay w ON w.ID = i.WorkingDayID LEFT JOIN SalInvoiceReceiptInvoice ri ON ri.InvoiceID = i.ID LEFT JOIN SalInvoiceReceiptPayment p ON p.InvoiceReceiptID = ri.InvoiceReceiptID LEFT JOIN GenLkpPaymentMethod m ON m.ID = p.PaymentMethodID
WHERE r.ReturnNumber LIKE '%TO[_]11%' AND r.ReturnDate >= '2026-12-29';
SELECT CONVERT(varchar(19), l.CreatedDate, 120) AS CreatedDate, r.CashDrawerReasonName, SUBSTRING(l.ReasonNote, 1, 130) AS Note1, SUBSTRING(l.ReasonNote, 131, 200) AS Note2
FROM SalCashDrawerLog l JOIN SalWorkingDay w ON w.ID = l.WorkingDayID LEFT JOIN SalCashDrawerLogReason x ON x.CashDrawerLogID = l.ID LEFT JOIN SalLkpCashDrawerReason r ON r.ID = x.CashDrawerReasonID
WHERE w.WorkingDayNumber = 'TO_11000063' ORDER BY l.CreatedDate;
-- D74
-- Purpose  : Retest of Bug 3477 (build 1.2.624): day TO_11000063 after one more reopen and close, with every open, close and reopen row.
-- Expected : The close with system -50, counted 0 and deposit 0 does not change the day totals: system 50, counted 100, deposit 100.
-- Status   : Verified (2026-12-29, SSMS, 16:50)
SELECT 'Day now' AS RowType, w.WorkingDayNumber, w.IsClosed, CONVERT(varchar(19), w.CloseDate, 120) AS LogTime, w.OpenBalanceCashAmount AS OpenBal, w.CloseSystemCashAmount AS SystemCash, w.CloseActualCashAmount AS Counted, w.CloseDepositCashAmount AS Deposit, w.CloseLeftCashAmount AS LeftCash
FROM SalWorkingDay w WHERE w.WorkingDayNumber = 'TO_11000063'
UNION ALL
SELECT 'Log', w.WorkingDayNumber, l.IsClosed, CONVERT(varchar(19), l.CreatedDate, 120), l.OpenBalanceCashAmount, l.CloseSystemCashAmount, l.CloseActualCashAmount, l.CloseDepositCashAmount, l.CloseLeftCashAmount
FROM SalWorkingDayLog l JOIN SalWorkingDay w ON w.ID = l.WorkingDayID WHERE w.WorkingDayNumber = 'TO_11000063'
ORDER BY RowType, LogTime;
SELECT m.PaymentMethodName, c.IsClosed, c.SystemAmount, c.ActualAmount, CONVERT(varchar(19), c.ModifiedOn, 120) AS ModifiedOn
FROM SalWorkingDayPaymentCounted c JOIN SalWorkingDay w ON w.ID = c.WorkingDayID JOIN GenLkpPaymentMethod m ON m.ID = c.PaymentMethodID
WHERE w.WorkingDayNumber = 'TO_11000063' ORDER BY m.ID, c.IsClosed;
