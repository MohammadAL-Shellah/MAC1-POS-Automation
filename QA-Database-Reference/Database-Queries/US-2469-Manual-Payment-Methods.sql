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

-- =====================================================================
-- Section D: Scope change, Credit Card with card types   |   2026-12-10
-- Story 2469 rev 14 and 15 (2026-12-09): Visa, Mada and Master are replaced by one manual method
--   "Credit Card"; the card type (Visa, MasterCard, Mada) comes from the Portal form
--   "Credit Card Type List" (Finance > Credit Card Type, table FinCreditCardType). stc Qitaf lost
--   the Redeemed Points field. New rules: no more than one digital method per invoice, and the
--   same digital method may not be used twice.
-- Build 1.2.584 (10 Dec 2026), Portal / API / DB 2026.12.10.1.
-- The card type is saved in PaymentInfoJson as CreditCardTypeID (no FK constraint, logical link
--   to FinCreditCardType.ID). Payment method IDs changed on 2026-12-10 10:12:34:
--   before: 1 Cash, 2 Mada, 3 Visa, 4 Master, 5 Hala, 6 Tabby, 7 Tamara, 8 MISPay, 9 Qitaf,
--           10 Mokafaa, 11 Tasheel
--   now   : 1 Cash, 2 CreditCard, 3 Mokafaa, 4 Tasheel, 5 Hala, 6 Tabby, 7 Tamara, 8 MISPay,
--           9 Qitaf (10 and 11 removed). Q1 and its expected result describe the state of 2026-12-08.
-- =====================================================================

-- Q11
-- Test case: L0 (payment methods list after the scope change)
-- Purpose  : The lookup after the change: one Credit Card method, Mokafaa and Tasheel moved to 3 and 4.
-- Expected : 9 rows: 1 Cash, 2 Credit Card, 3 Al Rajhi Mokafaa, 4 Tasheel, 5 Hala, 6 Tabby, 7 Tamara,
--            8 MISPay, 9 stc Qitaf; no Mada, Visa or Master.
-- Status   : Verified 2026-12-10 11:30 (SSMS care_qa, QA-Company DB): 9 rows as expected, IDs 2 to 4 changed 2026-12-10 10:12:34
SELECT ID, PaymentMethodCode, PaymentMethodName, ModifiedOn
FROM GenLkpPaymentMethod
ORDER BY ID;
GO

-- Q12
-- Test case: L0 (card types from the Portal)
-- Purpose  : Card types defined on the Portal form "Credit Card Type List" with their status.
-- Expected : Visa, MasterCard, Mada Submitted; Test Cancelled. Only Submitted types show in the
--            MAC1 Type list.
-- Status   : Verified 2026-12-10 11:29 (SSMS): Mada, MasterCard, Visa Submitted, Test Cancelled (10:23:36); MAC1 Type list = Visa, MasterCard, Mada
--            Verified again 2026-12-10 17:46 (run 88, TC-PM-036): QA_CARD_20261210 Cancelled (17:28:29) after it was added and used once; 5 rows
SELECT ct.ID,
       ct.CreditCardTypeName,
       ds.DocumentStatusName,
       ct.ModifiedOn
FROM FinCreditCardType ct
JOIN GenLkpDocumentStatus ds ON ds.ID = ct.DocumentStatusID
ORDER BY ct.CreditCardTypeName;
GO

-- Q13
-- Test case: Credit Card payment with a type (WO - TO_11000337, Visa, 100.00, 2026-12-10)
-- Purpose  : Full chain of the invoice paid with Credit Card, with the card type name read from the JSON.
-- Expected : One payment line, PaymentMethodID 2, amount 100, PaymentInfoJson with CreditCardTypeID of
--            Visa, CardNumber masked to the last 4 digits, TransactionNo TRX-CC-1001; Paid = Total.
-- Status   : Verified 2026-12-10 11:29 (SSMS): INV - TO_11000224 (WO - TO_11000337), Credit Card 100, Visa, CardNumber '**** **** **** 4444' (masked), TransactionNo TRX-CC-1001, Paid = Total, Remaining 0, receipt TO_11000220
SELECT i.InvoiceNumber,
       i.InvoiceDate,
       i.InvoiceTotalAmount        AS TotalAmount,
       ri.InvoicePaidAmount        AS PaidAmount,
       ri.InvoiceRemainingAmount   AS RemainingAmount,
       r.InvoiceReceiptNumber,
       r.InvoiceReceiptTotalAmount AS ReceiptTotal,
       p.PaymentMethodID,
       m.PaymentMethodName,
       p.PaymentAmount,
       ct.CreditCardTypeName,
       JSON_VALUE(p.PaymentInfoJson, '$.CardNumber')    AS CardNumber,
       JSON_VALUE(p.PaymentInfoJson, '$.TransactionNo') AS TransactionNo,
       p.PaymentInfoJson
FROM SalInvoice i
JOIN SalInvoiceReceiptInvoice ri ON ri.InvoiceID = i.ID
JOIN SalInvoiceReceipt r         ON r.ID = ri.InvoiceReceiptID
JOIN SalInvoiceReceiptPayment p  ON p.InvoiceReceiptID = r.ID
JOIN GenLkpPaymentMethod m       ON m.ID = p.PaymentMethodID
LEFT JOIN FinCreditCardType ct   ON ct.ID = TRY_CAST(JSON_VALUE(p.PaymentInfoJson, '$.CreditCardTypeID') AS uniqueidentifier)
WHERE i.BranchID = 'FF31FB19-E1C3-4F75-834B-7341CFE74817'
  AND i.InvoiceDate >= '20261210 11:20'
ORDER BY i.InvoiceDate, p.PaymentMethodID;
GO

-- Q14
-- Test case: data migration of the old Mada, Visa and Master lines
-- Purpose  : All Credit Card lines (method 2) grouped by card type, with the invoice date range and
--            how many carry the new fields (CardNumber or TransactionNo).
-- Expected : Every line of method 2 has a CreditCardTypeID; lines made before 2026-12-10 carry only
--            the type (old Mada, Visa, Master lines moved to Credit Card with the matching type).
-- Status   : Verified 2026-12-10 11:29 (SSMS): Mada 73 lines (0 with new fields), MasterCard 75 (4), Test 2 (1), Visa 55 (2); no method 2 line without a type
--            Verified again 2026-12-10 17:46 (run 88): Mada 77 (4), MasterCard 80 (9), QA_CARD_20261210 1 (1, kept after the type was cancelled), Test 2 (1), Visa 57 (4)
SELECT ct.CreditCardTypeName,
       COUNT(*)                         AS PaymentLines,
       SUM(CASE WHEN JSON_VALUE(p.PaymentInfoJson, '$.CardNumber') IS NOT NULL
                  OR JSON_VALUE(p.PaymentInfoJson, '$.TransactionNo') IS NOT NULL THEN 1 ELSE 0 END) AS WithNewFields,
       MIN(i.InvoiceDate)               AS FirstInvoice,
       MAX(i.InvoiceDate)               AS LastInvoice
FROM SalInvoiceReceiptPayment p
JOIN SalInvoiceReceiptInvoice ri ON ri.InvoiceReceiptID = p.InvoiceReceiptID
JOIN SalInvoice i                ON i.ID = ri.InvoiceID
LEFT JOIN FinCreditCardType ct   ON ct.ID = TRY_CAST(JSON_VALUE(p.PaymentInfoJson, '$.CreditCardTypeID') AS uniqueidentifier)
WHERE p.PaymentMethodID = 2
GROUP BY ct.CreditCardTypeName
ORDER BY ct.CreditCardTypeName;
GO

-- Q15
-- Test case: data migration of Mokafaa and Tasheel (IDs 10 and 11 to 3 and 4)
-- Purpose  : The invoices of 2026-12-08 paid with Mokafaa and Tasheel keep their method under the new IDs.
-- Expected : INV - TO_11000199 Mokafaa 40 (ID 3) and MISPay 60, INV - TO_11000201 and 209 Tasheel (ID 4),
--            JSON unchanged.
-- Status   : Verified 2026-12-10 11:29 (SSMS): INV - TO_11000199 Al Rajhi Mokafaa ID 3 (40) and MISPay 8 (60), INV - TO_11000201 and 209 Tasheel ID 4, JSON unchanged
SELECT i.InvoiceNumber,
       p.PaymentMethodID,
       m.PaymentMethodName,
       p.PaymentAmount,
       p.PaymentInfoJson
FROM SalInvoice i
JOIN SalInvoiceReceiptInvoice ri ON ri.InvoiceID = i.ID
JOIN SalInvoiceReceiptPayment p  ON p.InvoiceReceiptID = ri.InvoiceReceiptID
JOIN GenLkpPaymentMethod m       ON m.ID = p.PaymentMethodID
WHERE i.InvoiceNumber IN ('INV - TO_11000199', 'INV - TO_11000201', 'INV - TO_11000209')
ORDER BY i.InvoiceNumber, p.PaymentMethodID;
GO

-- =====================================================================
-- Section E: Run 4 of the test cases (WO - TO_11000344 to 351)   |   2026-12-10
-- Build 1.2.586 (build 926, 10 Dec 2026), Portal / API / DB 2026.12.10.6, terminal TO_11.
-- Vehicles 5281DRB (WO 344 to 349 and 351) and 5282GZT (WO 350). WO 350 and 351 stay Pending.
-- Cases: TC-PM-014, 020, 023, 033, 035, 036, 037 (and 008, 021 on screen only).
-- =====================================================================

-- Q16
-- Test case: TC-PM-014, 023, 035, 036, 037 (invoices of run 4)
-- Purpose  : Totals chain per invoice and payment line for the invoices made from 17:00 on 2026-12-10,
--            with the card type read from the JSON.
-- Expected : Paid = Total, Remaining 0, ReceiptTotal = SumOfPaymentLines. stc Qitaf 100 (ID 9);
--            MISPay 60 (ID 8) + Cash 40; one Al Rajhi Mokafaa line of 100 (ID 3); Credit Card 100 (ID 2)
--            with type QA_CARD_20261210, MasterCard and Mada.
-- Status   : Verified 2026-12-10 17:46 (SSMS care_qa, QA-Company DB): 7 rows; INV - TO_11000230 stc Qitaf 9 100; 231 Cash 40 + MISPay 60; 232 one Al Rajhi Mokafaa line 3 100; 233 Credit Card QA_CARD_20261210 **** 3636 TRX-R4-036; 234 MasterCard **** 5100; 235 Mada **** 9090; all Paid = Total, Remaining 0, ReceiptTotal = SumOfPaymentLines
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
       p.PaymentAmount,
       ct.CreditCardTypeName,
       JSON_VALUE(p.PaymentInfoJson, '$.CardNumber')    AS CardNumber,
       JSON_VALUE(p.PaymentInfoJson, '$.TransactionNo') AS TransactionNo
FROM SalInvoice i
JOIN SalInvoiceReceiptInvoice ri ON ri.InvoiceID = i.ID
JOIN SalInvoiceReceipt r         ON r.ID = ri.InvoiceReceiptID
JOIN SalInvoiceReceiptPayment p  ON p.InvoiceReceiptID = r.ID
JOIN GenLkpPaymentMethod m       ON m.ID = p.PaymentMethodID
LEFT JOIN FinCreditCardType ct   ON ct.ID = TRY_CAST(JSON_VALUE(p.PaymentInfoJson, '$.CreditCardTypeID') AS uniqueidentifier)
WHERE i.BranchID = 'FF31FB19-E1C3-4F75-834B-7341CFE74817'
  AND i.InvoiceDate >= '20261210 17:00'
ORDER BY i.InvoiceDate, p.PaymentMethodID;
GO

-- Q17
-- Test case: TC-PM-014, 020, 023, 037 (fields saved per payment line, run 4)
-- Purpose  : PaymentInfoJson split into one row per field for the run 4 invoices.
-- Expected : stc Qitaf: HolderName, HolderMobileNumber (with country code), QitafMemberNumber QM5281014,
--            TransactionReferenceNo TR-R4-014, ApprovalCode AP-R4-014, CashierNotes; no RedeemedPoints.
--            No line holds the rejected mobile values 'abcd' or '5' (TC-PM-020).
-- Status   : Verified 2026-12-10 17:46 (SSMS): 20 rows; stc Qitaf 6 keys with the typed values, HolderMobileNumber 962771367208, no RedeemedPoints; merged Mokafaa line keeps HolderMobileNumber and TransactionReferenceNo TR-R4-037; Credit Card lines CardNumber masked, CreditCardTypeID, TransactionNo; no 'abcd' or '5'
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
WHERE i.BranchID = 'FF31FB19-E1C3-4F75-834B-7341CFE74817'
  AND i.InvoiceDate >= '20261210 17:00'
ORDER BY i.InvoiceDate, p.PaymentMethodID, j.[key];
GO

-- Q18
-- Test case: TC-PM-023, 037 (no second digital method, no repeated method on one invoice)
-- Purpose  : Per invoice of 2026-12-10: payment lines, digital methods (all except 1 Cash and 2 Credit Card)
--            and the largest number of lines of one method.
-- Expected : Run 4 invoices (from 17:00): DigitalMethods 0 or 1 and MaxLinesOfOneMethod 1.
--            Earlier invoices of the day are listed for reference (made before build 1.2.586 or by others).
-- Status   : Verified 2026-12-10 17:47 (SSMS): 16 invoices of the day; run 88 INV - TO_11000230 to 235 DigitalMethods 0 or 1, MaxLinesOfOneMethod 1. Earlier, by others: 221 two Mokafaa lines, 223 Tamara + MISPay, 225/226/229 Credit Card 2 or 3 times
SELECT i.InvoiceNumber,
       i.InvoiceDate,
       COUNT(*)                                                         AS PaymentLines,
       COUNT(DISTINCT CASE WHEN p.PaymentMethodID NOT IN (1, 2) THEN p.PaymentMethodID END) AS DigitalMethods,
       (SELECT MAX(c.Lines)
          FROM (SELECT COUNT(*) AS Lines
                  FROM SalInvoiceReceiptPayment p3
                 WHERE p3.InvoiceReceiptID = ri.InvoiceReceiptID
                 GROUP BY p3.PaymentMethodID) c)                         AS MaxLinesOfOneMethod,
       STRING_AGG(m.PaymentMethodName, ' + ')                           AS Methods
FROM SalInvoice i
JOIN SalInvoiceReceiptInvoice ri ON ri.InvoiceID = i.ID
JOIN SalInvoiceReceiptPayment p  ON p.InvoiceReceiptID = ri.InvoiceReceiptID
JOIN GenLkpPaymentMethod m       ON m.ID = p.PaymentMethodID
WHERE i.BranchID = 'FF31FB19-E1C3-4F75-834B-7341CFE74817'
  AND i.InvoiceDate >= '20261210'
GROUP BY i.InvoiceNumber, i.InvoiceDate, ri.InvoiceReceiptID
ORDER BY i.InvoiceDate;
GO

-- Q19
-- Test case: stock chain check for run 4 (Car Wash only)
-- Purpose  : Work orders of run 4 with their status, item, whether the item is a service, and the stock
--            documents and store transactions they created.
-- Expected : Every line is Car Wash, a service (IsService 1): no Stock Out lines and no InvStoreTransaction
--            rows, so stock and Inventory Value do not change. WO 350 and 351 not completed (Pending).
-- Status   : Verified 2026-12-10 17:47 (SSMS): 8 rows, all Car Wash (IsService 1), StockOutLines 0, StoreTransactions 0; WO 344 to 349 Submitted, 350 and 351 New (Pending); every WO has 1 Stock Out header with no lines
SELECT w.WorkOrderNumber,
       ds.DocumentStatusName,
       w.WorkOrderTotalAmount,
       wi.ItemID,
       wi.ItemQuantity,
       (SELECT COUNT(*) FROM InvItemService s WHERE s.ID = wi.ItemID)                     AS IsService,
       (SELECT COUNT(*) FROM InvStockOut so WHERE so.RefDocumentID = w.ID)                AS StockOuts,
       (SELECT COUNT(*) FROM InvStockOutItem l
          JOIN InvStockOut so ON so.ID = l.StockOutID WHERE so.RefDocumentID = w.ID)      AS StockOutLines,
       (SELECT COUNT(*) FROM InvStoreTransaction st WHERE st.DocumentID = w.ID)           AS StoreTransactions
FROM SalWorkOrder w
JOIN SalWorkOrderItem wi        ON wi.WorkOrderID = w.ID
JOIN GenLkpDocumentStatus ds    ON ds.ID = w.DocumentStatusID
WHERE w.BranchID = 'FF31FB19-E1C3-4F75-834B-7341CFE74817'
  AND w.WorkOrderNumber BETWEEN 'WO - TO_11000344' AND 'WO - TO_11000351'
ORDER BY w.WorkOrderNumber;
GO
