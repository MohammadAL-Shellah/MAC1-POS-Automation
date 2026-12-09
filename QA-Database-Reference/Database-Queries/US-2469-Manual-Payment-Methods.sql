-- =====================================================================
-- Story US-2469  myShop POS - Add a new payment method (Manual)   |   QA Task 2479
-- Environment: QA/Test database on qadb.minerets.com,55009 (ReadUser), read only (SELECT queries only)
-- Pick the company database in SSMS before running (no database prefix in queries).
-- Scope: 6 manual payment methods (Tabby, Tamara, MISPay, stc Qitaf, Al Rajhi Mokafaa, Tasheel) on the
--   MAC1 Payment screen; their detail fields are saved as JSON in SalInvoiceReceiptPayment.PaymentInfoJson.
-- Chain: SalInvoice -> SalInvoiceReceiptInvoice (InvoiceID) -> SalInvoiceReceipt (InvoiceReceiptID)
--   -> SalInvoiceReceiptPayment (InvoiceReceiptID) -> GenLkpPaymentMethod (PaymentMethodID).
-- Format: every query has Test case, Purpose, Expected and Status (README.md, "Query block format").
-- Status: Written = in the file, Executed = run, Verified = result matched the screen.
-- Created 2026-12-08 (quick check requested by the user, branch Alshellah, vehicle 1111AAA).
-- =====================================================================

-- =====================================================================
-- Section A: Lookup and structure   |   2026-12-08
-- =====================================================================

-- Q1
-- Test case: L0 (payment methods list)
-- Purpose  : The 6 new payment methods exist in the lookup with their IDs.
-- Expected : IDs 6 to 11: Tabby, Tamara, MISPay, Qitaf (stc Qitaf), Mokafaa (Al Rajhi Mokafaa), Tasheel.
-- Status   : Verified 2026-12-08 (sqlcmd ReadUser; SSMS login care_qa, QA-Company DB): IDs 6 to 11 added 2026-12-08 13:34:09
SELECT ID, PaymentMethodCode, PaymentMethodName, ModifiedOn
FROM GenLkpPaymentMethod
ORDER BY ID;
GO

-- Q2
-- Test case: L0 (structure)
-- Purpose  : Columns of the payment line table.
-- Expected : PaymentMethodID, PaymentAmount, BasePaymentAmount, CurrencyID, ConversionRate, PaymentInfoJson.
-- Status   : Verified 2026-12-08 (sqlcmd)
SELECT c.COLUMN_NAME, c.DATA_TYPE, c.CHARACTER_MAXIMUM_LENGTH, c.IS_NULLABLE
FROM INFORMATION_SCHEMA.COLUMNS c
WHERE c.TABLE_NAME = 'SalInvoiceReceiptPayment'
ORDER BY c.ORDINAL_POSITION;
GO

-- =====================================================================
-- Section B: Invoices paid with the new methods   |   2026-12-08
-- =====================================================================

-- Q3
-- Test case: A to F, G (all test invoices INV - TO_11000197 to INV - TO_11000201)
-- Purpose  : Full chain per invoice: totals, receipt, sum of payment lines, method, amount and the saved JSON.
-- Expected : Paid = Total, Remaining = 0, receipt total = sum of payment lines, one line per method,
--            PaymentMethodID matches the method chosen, JSON holds the fields entered on the screen.
-- Status   : Verified 2026-12-08 (sqlcmd): all 5 invoices match the screen
SELECT i.InvoiceNumber,
       i.InvoiceBeforeTaxAmount  AS NetAmount,
       i.InvoiceTaxAmount        AS VatAmount,
       i.InvoiceTotalAmount      AS TotalAmount,
       ri.InvoicePaidAmount      AS PaidAmount,
       ri.InvoiceRemainingAmount AS RemainingAmount,
       r.InvoiceReceiptNumber,
       r.InvoiceReceiptTotalAmount,
       (SELECT SUM(p2.PaymentAmount)
          FROM SalInvoiceReceiptPayment p2
         WHERE p2.InvoiceReceiptID = r.ID) AS SumOfPaymentLines,
       m.PaymentMethodName,
       p.PaymentMethodID,
       p.PaymentAmount,
       p.BasePaymentAmount,
       p.CurrencyID,
       p.PaymentInfoJson
FROM SalInvoice i
JOIN SalInvoiceReceiptInvoice ri ON ri.InvoiceID = i.ID
JOIN SalInvoiceReceipt r         ON r.ID = ri.InvoiceReceiptID
JOIN SalInvoiceReceiptPayment p  ON p.InvoiceReceiptID = r.ID
JOIN GenLkpPaymentMethod m       ON m.ID = p.PaymentMethodID
WHERE i.InvoiceNumber IN ('INV - TO_11000197', 'INV - TO_11000198', 'INV - TO_11000199',
                          'INV - TO_11000200', 'INV - TO_11000201')
ORDER BY i.InvoiceNumber, p.PaymentMethodID;
GO

-- Q4
-- Test case: G (Cash tab, Payment Methods table)
-- Purpose  : Received amount per payment method for the business day, to compare with the POS Dashboard Cash tab.
-- Expected : Same amounts as the Cash tab rows (Tabby 1,000, Tamara 100, MISPay 60, stc Qitaf 70,
--            Al Rajhi Mokafaa 40, Tasheel 100 on 2026-12-08).
-- Status   : Verified 2026-12-08 (sqlcmd; SSMS 15:16): Cash 130, Mada 499.997 (screen 500.00), Tabby 1000, Tamara 100,
--            MISPay 60, stc Qitaf 70, Al Rajhi Mokafaa 40, Tasheel 100; all match the Cash tab
SELECT m.PaymentMethodName, SUM(p.PaymentAmount) AS Received, COUNT(*) AS PaymentLines
FROM SalInvoiceReceiptPayment p
JOIN SalInvoiceReceipt r   ON r.ID = p.InvoiceReceiptID
JOIN GenLkpPaymentMethod m ON m.ID = p.PaymentMethodID
WHERE r.BranchID = 'FF31FB19-E1C3-4F75-834B-7341CFE74817'
  AND r.InvoiceReceiptDate >= '20261208' AND r.InvoiceReceiptDate < '20261209'
GROUP BY m.PaymentMethodName, p.PaymentMethodID
ORDER BY p.PaymentMethodID;
GO

-- =====================================================================
-- Section C: Compact views of Q3 for readable SSMS screenshots   |   2026-12-08
-- =====================================================================

-- Q5
-- Test case: A to F (totals chain per invoice and payment line)
-- Purpose  : Same rows as Q3 without the JSON column: invoice total, paid, remaining, receipt total,
--            sum of payment lines, method and amount.
-- Expected : Paid = Total, Remaining = 0, ReceiptTotal = SumOfPaymentLines for every invoice;
--            one line per method with the amount entered on the screen.
-- Status   : Verified 2026-12-08 (SSMS, login care_qa, QA-Company DB): matches the Payment screen and Q3
SELECT i.InvoiceNumber,
       i.InvoiceTotalAmount        AS TotalAmount,
       ri.InvoicePaidAmount        AS PaidAmount,
       ri.InvoiceRemainingAmount   AS RemainingAmount,
       r.InvoiceReceiptNumber,
       r.InvoiceReceiptTotalAmount AS ReceiptTotal,
       (SELECT SUM(p2.PaymentAmount)
          FROM SalInvoiceReceiptPayment p2
         WHERE p2.InvoiceReceiptID = r.ID) AS SumOfPaymentLines,
       p.PaymentMethodID,
       m.PaymentMethodName,
       p.PaymentAmount
FROM SalInvoice i
JOIN SalInvoiceReceiptInvoice ri ON ri.InvoiceID = i.ID
JOIN SalInvoiceReceipt r         ON r.ID = ri.InvoiceReceiptID
JOIN SalInvoiceReceiptPayment p  ON p.InvoiceReceiptID = r.ID
JOIN GenLkpPaymentMethod m       ON m.ID = p.PaymentMethodID
WHERE i.InvoiceNumber IN ('INV - TO_11000197', 'INV - TO_11000198', 'INV - TO_11000199',
                          'INV - TO_11000200', 'INV - TO_11000201')
ORDER BY i.InvoiceNumber, p.PaymentMethodID;
GO

-- Q6
-- Test case: A to F (details saved per payment line)
-- Purpose  : The JSON saved for each payment line of the test invoices.
-- Expected : Keys and values equal to the fields filled on the Payment screen; empty optional fields absent;
--            Cash line {}.
-- Status   : Verified 2026-12-08 (SSMS, login care_qa, QA-Company DB): matches the Payment screen and Q3
SELECT i.InvoiceNumber,
       m.PaymentMethodName,
       p.PaymentAmount,
       p.PaymentInfoJson
FROM SalInvoice i
JOIN SalInvoiceReceiptInvoice ri ON ri.InvoiceID = i.ID
JOIN SalInvoiceReceiptPayment p  ON p.InvoiceReceiptID = ri.InvoiceReceiptID
JOIN GenLkpPaymentMethod m       ON m.ID = p.PaymentMethodID
WHERE i.InvoiceNumber IN ('INV - TO_11000197', 'INV - TO_11000198', 'INV - TO_11000199',
                          'INV - TO_11000200', 'INV - TO_11000201')
ORDER BY i.InvoiceNumber, p.PaymentMethodID;
GO

-- Q7
-- Test case: A to F (details saved per payment line, one row per field)
-- Purpose  : Q6 with the JSON split into one row per key (OPENJSON), so every saved field and value is readable.
-- Expected : For each payment line the keys and values typed on the Payment screen; Cash line has no rows.
-- Status   : Verified 2026-12-08 (SSMS, login care_qa, QA-Company DB): matches the Payment screen and Q3
SELECT i.InvoiceNumber,
       m.PaymentMethodName,
       p.PaymentAmount,
       j.[key]   AS FieldKey,
       j.[value] AS FieldValue
FROM SalInvoice i
JOIN SalInvoiceReceiptInvoice ri ON ri.InvoiceID = i.ID
JOIN SalInvoiceReceiptPayment p  ON p.InvoiceReceiptID = ri.InvoiceReceiptID
JOIN GenLkpPaymentMethod m       ON m.ID = p.PaymentMethodID
CROSS APPLY OPENJSON(p.PaymentInfoJson) j
WHERE i.InvoiceNumber IN ('INV - TO_11000197', 'INV - TO_11000198', 'INV - TO_11000199',
                          'INV - TO_11000200', 'INV - TO_11000201')
ORDER BY i.InvoiceNumber, p.PaymentMethodID;
GO

-- =====================================================================
-- Section D: Run 2 of the test cases (WO-TO_11000313 onwards)   |   2026-12-08
-- =====================================================================

-- Q8
-- Test case: TC-PM-012 to 017, 022, 025, 027, 028 (invoices of run 2)
-- Purpose  : Totals chain per invoice and payment line for every invoice created from 16:00 on 2026-12-08.
-- Expected : Paid = Total, Remaining 0, ReceiptTotal = SumOfPaymentLines; one line per method with its ID.
-- Status   : Verified 2026-12-08 (SSMS 17:35): INV - TO_11000202 to 211 Paid = Total, Remaining 0, one line each, IDs as paid
SELECT i.InvoiceNumber,
       i.InvoiceDate,
       i.InvoiceTotalAmount        AS TotalAmount,
       ri.InvoicePaidAmount        AS PaidAmount,
       ri.InvoiceRemainingAmount   AS RemainingAmount,
       r.InvoiceReceiptTotalAmount AS ReceiptTotal,
       (SELECT SUM(p2.PaymentAmount)
          FROM SalInvoiceReceiptPayment p2
         WHERE p2.InvoiceReceiptID = r.ID) AS SumOfPaymentLines,
       p.PaymentMethodID,
       m.PaymentMethodName,
       p.PaymentAmount
FROM SalInvoice i
JOIN SalInvoiceReceiptInvoice ri ON ri.InvoiceID = i.ID
JOIN SalInvoiceReceipt r         ON r.ID = ri.InvoiceReceiptID
JOIN SalInvoiceReceiptPayment p  ON p.InvoiceReceiptID = r.ID
JOIN GenLkpPaymentMethod m       ON m.ID = p.PaymentMethodID
WHERE i.BranchID = 'FF31FB19-E1C3-4F75-834B-7341CFE74817'
  AND i.InvoiceDate >= '20261208 16:00'
ORDER BY i.InvoiceDate, p.PaymentMethodID;
GO

-- Q9
-- Test case: TC-PM-012 to 017, 022 (fields saved per payment line, run 2)
-- Purpose  : PaymentInfoJson split into one row per field for the run 2 invoices.
-- Expected : The keys and values typed on the Payment screen; empty optional fields absent.
-- Status   : Verified 2026-12-08 (SSMS 17:35): 36 rows, values as typed on the screen
SELECT i.InvoiceNumber,
       m.PaymentMethodName,
       j.[key]   AS FieldKey,
       j.[value] AS FieldValue
FROM SalInvoice i
JOIN SalInvoiceReceiptInvoice ri ON ri.InvoiceID = i.ID
JOIN SalInvoiceReceiptPayment p  ON p.InvoiceReceiptID = ri.InvoiceReceiptID
JOIN GenLkpPaymentMethod m       ON m.ID = p.PaymentMethodID
CROSS APPLY OPENJSON(p.PaymentInfoJson) j
WHERE i.BranchID = 'FF31FB19-E1C3-4F75-834B-7341CFE74817'
  AND i.InvoiceDate >= '20261208 16:00'
ORDER BY i.InvoiceDate, p.PaymentMethodID;
GO

-- Q10
-- Test case: TC-PM-029 (return of an invoice paid with a new method)
-- Purpose  : Refund lines of the returns made on 2026-12-08 in the branch, with their method.
-- Expected : The return of the Tabby invoice has one refund line with PaymentMethodID 1 (Cash).
-- Status   : Verified 2026-12-08 (SSMS 17:35): RTN - TO_11000028 for INV - TO_11000207 (Tabby) refunded with PaymentMethodID 1 Cash 100
SELECT rt.ReturnNumber,
       rt.ReturnDate,
       i.InvoiceNumber            AS OriginalInvoice,
       rt.ReturnTotalAmount,
       rr.ReturnReceiptNumber,
       rp.PaymentMethodID         AS RefundMethodID,
       m.PaymentMethodName        AS RefundMethod,
       rp.PaymentAmount           AS RefundAmount,
       rp.PaymentInfoJson,
       (SELECT TOP 1 m2.PaymentMethodName
          FROM SalInvoiceReceiptInvoice ri2
          JOIN SalInvoiceReceiptPayment p2 ON p2.InvoiceReceiptID = ri2.InvoiceReceiptID
          JOIN GenLkpPaymentMethod m2      ON m2.ID = p2.PaymentMethodID
         WHERE ri2.InvoiceID = i.ID) AS OriginalPaymentMethod
FROM SalReturn rt
JOIN SalInvoice i                    ON i.ID = rt.InvoiceID
JOIN SalReturnReceiptReturn rrr      ON rrr.ReturnID = rt.ID
JOIN SalReturnReceipt rr             ON rr.ID = rrr.ReturnReceiptID
JOIN SalReturnReceiptPayment rp      ON rp.ReturnReceiptID = rr.ID
JOIN GenLkpPaymentMethod m           ON m.ID = rp.PaymentMethodID
WHERE rt.BranchID = 'FF31FB19-E1C3-4F75-834B-7341CFE74817'
  AND rt.ReturnDate >= '20261208'
ORDER BY rt.ReturnDate;
GO
