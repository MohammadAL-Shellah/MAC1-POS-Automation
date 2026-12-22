-- =====================================================================
-- Story US-214  POS Dashboard (MacOne app)
-- Environment: QA/Test database, read only (SELECT queries only)
-- Branch Alshellah = 'ff31fb19-e1c3-4f75-834b-7341cfe74817'
-- Stores = '621d731d-a397-43a7-aa4d-6dc8be591db7', 'f833caab-dc19-43e6-8c0e-f36b80763596'
-- Format: every query has Test case, Purpose, Expected and Status (README.md, "Query block format").
-- Note 2026-12-10: payment methods Mada (2), Visa (3) and Master (4) were merged into Credit Card (ID 2) with a card type in
--   PaymentInfoJson.CreditCardTypeID (FinCreditCardType); Mokafaa and Tasheel moved to IDs 3 and 4. Expected results written
--   before that date name the old methods; a re-run today shows Credit Card. See US-2469 Q11 to Q15.
-- Status: Written = in the file, Executed = run in SSMS, Verified = result matched the screen.
-- Reading tips: DocumentStatusID 2 = Submitted (confirmed). Returns are shown as negative amounts.
-- Layout rewritten for readability on 2026-11-21; logic and results unchanged (checked by running the file before and after).
-- =====================================================================

-- =====================================================================
-- Section A: Dashboard KPI checks   |   2026-11-20   |   Build 1.2.498 (Run 8)
-- =====================================================================

-- Test case: TC-005 Calculate Overview Daily Sales with discount and returns
--            TC-013 Count today's confirmed invoices and fully paid invoices
--            TC-034 Calculate Output VAT net of sales-return VAT
--            TC-043 Calculate Sales Total Sales, Net Sales, and invoice count
--            TC-077 Show Daily Sales including VAT and Daily Net Sales excluding VAT in the Executive Summary
-- Purpose  : Today's invoices and returns: count, total incl. VAT, net, VAT and discount.
-- Expected : Daily Sales = invoices total minus returns total; counts and VAT as on the Overview.
-- Status   : Verified (TC-005, Runs 73 and 74)
-- Invoices of today
SELECT 'Invoices'                   AS Document_Type,
       COUNT(*)                     AS Documents_Count,
       SUM(InvoiceTotalAmount)      AS Total_Incl_VAT,
       SUM(InvoiceBeforeTaxAmount)  AS Net_Excl_VAT,
       SUM(InvoiceTaxAmount)        AS VAT_Amount,
       SUM(InvoiceDiscountAmount)   AS Discount_Amount
FROM   SalInvoice
WHERE  BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817'   -- branch Alshellah
  AND  InvoiceDate >= '2026-11-20'

UNION ALL

-- Returns of today
SELECT 'Returns',
       COUNT(*),
       SUM(ReturnTotalAmount),
       SUM(ReturnBeforeTaxAmount),
       SUM(ReturnTaxAmount),
       SUM(ReturnDiscountAmount)
FROM   SalReturn
WHERE  BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817'
  AND  ReturnDate >= '2026-11-20';

-- Test case: TC-008 Calculate Overview sales growth for non-zero yesterday sales
--            TC-039 Apply a valid custom Sales date range
--            TC-078 Include documents on the boundary dates of a custom range
-- Purpose  : Invoices of 18/11 and 19/11, to check yesterday sales.
-- Expected : Yesterday total used by the growth percentage.
-- Status   : Executed
SELECT InvoiceNumber      AS Invoice_No,
       InvoiceDate        AS Invoice_Date,
       InvoiceTotalAmount AS Total_Incl_VAT
FROM   SalInvoice
WHERE  BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817'
  AND  InvoiceDate >= '2026-11-18'
  AND  InvoiceDate <  '2026-11-20'      -- 18/11 and 19/11
ORDER BY InvoiceDate;

-- Test case: TC-022 Calculate Expected Cash Balance from the current session's cash movements
--            TC-027 Show payment-method values and transaction count for the current business day
--            TC-074 Calculate Expected Cash using the refund example
-- Purpose  : Amounts received and refunded today per payment method.
-- Expected : Same amounts per method as the Overview chart and the Cash tab.
-- Status   : Verified (Run 74)
SELECT Method.PaymentMethodName   AS Payment_Method,
       SUM(Payment.PaymentAmount) AS Received_Amount,
       -- refunds paid back with the same method today
       ISNULL((SELECT SUM(RefundPayment.PaymentAmount)
               FROM   SalReturnReceiptPayment RefundPayment
               JOIN   SalReturnReceipt RefundReceipt ON RefundReceipt.ID = RefundPayment.ReturnReceiptID
               WHERE  RefundReceipt.BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817'
                 AND  RefundReceipt.ReturnReceiptDate >= '2026-11-20'
                 AND  RefundPayment.PaymentMethodID = Method.ID), 0) AS Refunded_Amount
FROM   SalInvoiceReceiptPayment Payment
JOIN   SalInvoiceReceipt   Receipt ON Receipt.ID = Payment.InvoiceReceiptID
JOIN   GenLkpPaymentMethod Method  ON Method.ID  = Payment.PaymentMethodID
WHERE  Receipt.BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817'
  AND  Receipt.InvoiceReceiptDate >= '2026-11-20'
GROUP BY Method.PaymentMethodName, Method.ID;

-- Test case: TC-021 Show cash register session details
--            TC-022 Calculate Expected Cash Balance from the current session's cash movements
--            TC-061 Show the Cash tab's current-session register summary
-- Purpose  : Today's working day with its opening cash and invoice count.
-- Expected : Opening cash as on the Cash Register card.
-- Status   : Verified (Run 74)
SELECT WorkDay.OpenDate              AS Opened_At,
       WorkDay.OpenBalanceCashAmount AS Opening_Cash,
       WorkDay.IsClosed              AS Is_Closed,
       (SELECT COUNT(*) FROM SalInvoice Inv WHERE Inv.WorkingDayID = WorkDay.ID) AS Invoices_Count
FROM   SalWorkingDay WorkDay
WHERE  WorkDay.BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817'
  AND  WorkDay.OpenDate >= '2026-11-20'
ORDER BY WorkDay.OpenDate;

-- Test case: TC-038 Populate MTD, QTD, and YTD date ranges
--            TC-042 Preserve Sales date range across All, Refunds, and Invoices
--            TC-045 Calculate Average Invoice Value
-- Purpose  : Sales MTD from 01/11: invoice and return totals.
-- Expected : Same MTD totals as the Sales tab.
-- Status   : Executed
SELECT 'Invoices'                  AS Document_Type,
       COUNT(*)                    AS Documents_Count,
       SUM(InvoiceTotalAmount)     AS Total_Incl_VAT,
       SUM(InvoiceBeforeTaxAmount) AS Net_Excl_VAT
FROM   SalInvoice
WHERE  BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817'
  AND  InvoiceDate >= '2026-11-01'      -- month to date

UNION ALL

SELECT 'Returns',
       COUNT(*),
       SUM(ReturnTotalAmount),
       SUM(ReturnBeforeTaxAmount)
FROM   SalReturn
WHERE  BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817'
  AND  ReturnDate >= '2026-11-01';

-- Test case: TC-058 Calculate Cash tab payment totals
--            TC-059 Apply Cash tab selected day or date range
-- Purpose  : Cash tab MTD: received and refunded, cash versus electronic.
-- Expected : Net Cash and Net Electronic as on the Cash tab.
-- Status   : Executed
-- Money received on invoices
SELECT 'Received' AS Movement,
       CASE WHEN Method.PaymentMethodName = 'Cash' THEN 'Cash' ELSE 'Electronic' END AS Payment_Kind,
       SUM(Payment.PaymentAmount) AS Amount
FROM   SalInvoiceReceiptPayment Payment
JOIN   SalInvoiceReceipt   Receipt ON Receipt.ID = Payment.InvoiceReceiptID
JOIN   GenLkpPaymentMethod Method  ON Method.ID  = Payment.PaymentMethodID
WHERE  Receipt.BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817'
  AND  Receipt.InvoiceReceiptDate >= '2026-11-01'
GROUP BY CASE WHEN Method.PaymentMethodName = 'Cash' THEN 'Cash' ELSE 'Electronic' END

UNION ALL

-- Money refunded on returns
SELECT 'Refunded',
       CASE WHEN Method.PaymentMethodName = 'Cash' THEN 'Cash' ELSE 'Electronic' END,
       SUM(Payment.PaymentAmount)
FROM   SalReturnReceiptPayment Payment
JOIN   SalReturnReceipt    Receipt ON Receipt.ID = Payment.ReturnReceiptID
JOIN   GenLkpPaymentMethod Method  ON Method.ID  = Payment.PaymentMethodID
WHERE  Receipt.BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817'
  AND  Receipt.ReturnReceiptDate >= '2026-11-01'
GROUP BY CASE WHEN Method.PaymentMethodName = 'Cash' THEN 'Cash' ELSE 'Electronic' END;

-- Test case: TC-017 Count total Work Orders for the current business day
--            TC-018 Calculate Work Order status counts and rates
--            TC-052 Apply WO Info period and custom date filters
--            TC-053 Calculate WO Info totals and customers served
--            TC-054 Calculate WO Info Pending, Completed, and Voided rates
-- Purpose  : Work Orders by status, today and earlier this month, with customers.
-- Expected : Same WO counts per status as the Overview and WO Info.
-- Status   : Executed
SELECT CASE WHEN WO.WorkOrderDate >= '2026-11-20' THEN 'Today' ELSE 'Before today' END AS Period,
       Status.DocumentStatusName     AS WO_Status,
       COUNT(*)                      AS WO_Count,
       COUNT(DISTINCT WO.CustomerID) AS Customers_Count
FROM   SalWorkOrder WO
JOIN   GenLkpDocumentStatus Status ON Status.ID = WO.DocumentStatusID
WHERE  WO.BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817'
  AND  WO.WorkOrderDate >= '2026-11-01'
GROUP BY CASE WHEN WO.WorkOrderDate >= '2026-11-20' THEN 'Today' ELSE 'Before today' END,
         Status.DocumentStatusName;

-- Test case: TC-025 Rank Top Selling items by sales value
--            TC-026 Open the Top Selling report from View All
--            TC-073 Show Top Selling when fewer than five items, or no items, were sold
-- Purpose  : Items sold today ranked by sales value (Top Selling).
-- Expected : Same items and order as Top Selling Today.
-- Status   : Verified (Run 74)
SELECT Item.ItemName             AS Item_Name,
       SUM(Line.ItemQuantity)    AS Quantity_Sold,
       SUM(Line.ItemTotalAmount) AS Sales_Value
FROM   SalInvoiceItem Line
JOIN   SalInvoice Inv  ON Inv.ID  = Line.InvoiceID
JOIN   InvItem    Item ON Item.ID = Line.ItemID
WHERE  Inv.BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817'
  AND  Inv.InvoiceDate >= '2026-11-20'
GROUP BY Item.ItemName
ORDER BY Sales_Value DESC;

-- Test case: TC-031 Calculate Gross Profit
-- Purpose  : Cost per invoice line today (COGS, first version).
-- Expected : Sum of cost for Gross Profit. Note: no quantity factor, use Q9b in Section C.
-- Status   : Executed
SELECT Inv.InvoiceNumber          AS Invoice_No,
       Cost.ItemCost              AS Line_Cost,
       Inv.InvoiceBeforeTaxAmount AS Invoice_Net_Excl_VAT
FROM   SalInvoiceItemCost Cost
JOIN   SalInvoice Inv ON Inv.ID = Cost.InvoiceID
WHERE  Inv.BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817'
  AND  Inv.InvoiceDate >= '2026-11-20';

-- Test case: TC-019 Calculate inventory item status counts
--            TC-020 Open inventory exception lists from the Overview
--            TC-064 Calculate Inventory tab counts
--            TC-072 Count items with stock movement or a Min/Max setup in the selected branch
-- Purpose  : Negative and positive stock counts in the branch stores.
-- Expected : Same counts as the Inventory tab.
-- Status   : Executed
-- Step 1: stock balance of each item in each branch store
WITH StockBalance AS (
    SELECT StoreID, ItemID, SUM(BaseItemQuantity) AS Balance_Qty
    FROM   InvStoreTransaction
    WHERE  StoreID IN ('621d731d-a397-43a7-aa4d-6dc8be591db7', 'f833caab-dc19-43e6-8c0e-f36b80763596')
    GROUP BY StoreID, ItemID),
-- Step 2: keep submitted items, and mark whether each item is applied to the branch
ItemsInScope AS (
    SELECT StockBalance.Balance_Qty,
           CASE WHEN Item.IsApplyToAllBranch = 1
                  OR EXISTS (SELECT 1 FROM InvItemBranch ItemBranch
                             WHERE ItemBranch.ItemID = Item.ID
                               AND ItemBranch.BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817')
                THEN 'Applied to branch' ELSE 'Not applied' END AS Branch_Scope
    FROM   StockBalance
    JOIN   InvItem Item ON Item.ID = StockBalance.ItemID
    JOIN   GenLkpDocumentStatus Status ON Status.ID = Item.DocumentStatusID
    WHERE  Status.DocumentStatusName = 'Submitted')
-- Step 3: count negative and positive balances
SELECT Branch_Scope,
       SUM(CASE WHEN Balance_Qty < 0 THEN 1 ELSE 0 END) AS Negative_Count,
       SUM(CASE WHEN Balance_Qty > 0 THEN 1 ELSE 0 END) AS Positive_Count,
       COUNT(*)                                         AS Rows_With_Movement
FROM   ItemsInScope
GROUP BY Branch_Scope;

-- Test case: TC-063 Show Low Stock based on Min Quantity and positive stock
--            TC-065 Show inventory grid values and status
--            TC-066 Search Inventory by Item Name and Item Number
-- Purpose  : Tire - Item stock per store with min and max.
-- Expected : Same quantity, min and max as the Inventory grid.
-- Status   : Executed
SELECT Store.StoreName                AS Store_Name,
       SUM(Trx.BaseItemQuantity)      AS Stock_Qty,
       MAX(StoreItem.ItemMinQuantity) AS Min_Qty,
       MAX(StoreItem.ItemMaxQuantity) AS Max_Qty
FROM   InvStoreTransaction Trx
JOIN   InvItem  Item  ON Item.ID  = Trx.ItemID
JOIN   InvStore Store ON Store.ID = Trx.StoreID
LEFT JOIN InvStoreItem StoreItem ON StoreItem.StoreID = Trx.StoreID AND StoreItem.ItemID = Trx.ItemID
WHERE  Item.ItemNumber = 'TO_1000001'      -- Tire - Item
  AND  Trx.StoreID IN ('621d731d-a397-43a7-aa4d-6dc8be591db7', 'f833caab-dc19-43e6-8c0e-f36b80763596')
GROUP BY Store.StoreName;

-- Test case: TC-029 Calculate current Inventory Value
--            TC-062 Calculate Inventory tab Stock Value
-- Purpose  : Inventory Value = quantity x transaction cost, items applied to the branch.
-- Expected : Same value as Inventory Value on the Executive Summary.
-- Status   : Executed
-- Step 1: quantity and value (qty x cost) of each item in each branch store
WITH StockBalance AS (
    SELECT Trx.StoreID, Trx.ItemID,
           SUM(Trx.BaseItemQuantity)                AS Balance_Qty,
           SUM(Trx.BaseItemQuantity * Trx.ItemCost) AS Balance_Value
    FROM   InvStoreTransaction Trx
    WHERE  Trx.StoreID IN ('621d731d-a397-43a7-aa4d-6dc8be591db7', 'f833caab-dc19-43e6-8c0e-f36b80763596')
    GROUP BY Trx.StoreID, Trx.ItemID)
-- Step 2: total per store, only items applied to the branch
SELECT Store.StoreName                 AS Store_Name,
       SUM(StockBalance.Balance_Value) AS Value_Qty_x_Cost,
       SUM(CASE WHEN StockBalance.Balance_Qty > 0 THEN StockBalance.Balance_Qty END) AS Positive_Qty
FROM   StockBalance
JOIN   InvItem  Item  ON Item.ID  = StockBalance.ItemID
JOIN   InvStore Store ON Store.ID = StockBalance.StoreID
WHERE  Item.IsApplyToAllBranch = 1
   OR  EXISTS (SELECT 1 FROM InvItemBranch ItemBranch
               WHERE ItemBranch.ItemID = Item.ID
                 AND ItemBranch.BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817')
GROUP BY Store.StoreName;

-- Test case: TC-029 Calculate current Inventory Value
--            TC-035 Calculate Input VAT net of purchase-return VAT
-- Purpose  : Today's latest stock movements (purchase and sales).
-- Expected : The purchase adds stock at its cost; sales remove it.
-- Status   : Executed
SELECT TOP 8
       Item.ItemNumber      AS Item_No,
       Trx.BaseItemQuantity AS Base_Qty,
       Trx.ItemCost         AS Unit_Cost,
       Trx.DocumentDate     AS Movement_Date,
       Store.StoreName      AS Store_Name
FROM   InvStoreTransaction Trx
JOIN   InvItem  Item  ON Item.ID  = Trx.ItemID
JOIN   InvStore Store ON Store.ID = Trx.StoreID
WHERE  Trx.DocumentDate >= '2026-11-20'
ORDER BY Trx.DocumentDate DESC;

-- Test case: TC-029 Calculate current Inventory Value
-- Purpose  : Air Filter 041 balance per store before and after PR-TO_11000003.
-- Expected : Stock rises by the purchased base quantity only.
-- Status   : Executed
SELECT Store.StoreName                          AS Store_Name,
       SUM(Trx.BaseItemQuantity)                AS Qty_Now,
       SUM(Trx.BaseItemQuantity * Trx.ItemCost) AS Value_Now,
       SUM(CASE WHEN Trx.DocumentDate < '2026-11-20 15:48'      -- before the purchase invoice
                THEN Trx.BaseItemQuantity ELSE 0 END) AS Qty_Before_Purchase
FROM   InvStoreTransaction Trx
JOIN   InvItem  Item  ON Item.ID  = Trx.ItemID
JOIN   InvStore Store ON Store.ID = Trx.StoreID
WHERE  Item.ItemNumber = 'NEW-ITEM-0041'      -- Air Filter 041
  AND  Trx.StoreID IN ('621d731d-a397-43a7-aa4d-6dc8be591db7', 'f833caab-dc19-43e6-8c0e-f36b80763596')
GROUP BY Store.StoreName;

-- Test case: TC-029 Calculate current Inventory Value
-- Purpose  : Air Filter 041 units (packing size) and price.
-- Expected : Packing size explains base units per Each.
-- Status   : Executed
SELECT Unit.PackingSize AS Packing_Size,
       Unit.IsDefault   AS Is_Default_Unit,
       Price.ItemPrice  AS Price
FROM   InvItem Item
JOIN   InvItemUnit Unit ON Unit.ItemID = Item.ID
LEFT JOIN SalPriceListItem Price ON Price.ItemUnitID = Unit.ID
WHERE  Item.ItemNumber = 'NEW-ITEM-0041';

-- =====================================================================
-- Section B: Stock chain checks after each transaction   |   2026-11-20   |   Build 1.2.498
-- =====================================================================

-- Test case: none (supporting check)
-- Purpose  : Every Stock In and Stock Out of the day linked to its source document, item lines and store transactions (change the date for another day).
-- Expected : Every stock document has a source document and matching quantities.
-- Status   : Executed
-- Step 1: all Stock In and Stock Out documents of the day
WITH StockDocs AS (
    SELECT 'IN' AS Direction, ID, StockInNumber AS Stock_Doc_No, RefDocumentID AS Source_ID, StockInDate AS Doc_Date, StoreID
    FROM   InvStockIn
    WHERE  BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND StockInDate  >= '2026-11-20'
    UNION ALL
    SELECT 'OUT', ID, StockOutNumber, RefDocumentID, StockOutDate, StoreID
    FROM   InvStockOut
    WHERE  BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND StockOutDate >= '2026-11-20')
-- Step 2: find the source document of each one, and compare the quantities
SELECT StockDocs.Direction,
       StockDocs.Stock_Doc_No,
       COALESCE(Inv.InvoiceNumber, Ret.ReturnNumber, WO.WorkOrderNumber, PurInv.InvoiceNumber, '?') AS Source_Doc_No,
       CASE WHEN Inv.ID    IS NOT NULL THEN 'Sales Invoice'
            WHEN Ret.ID    IS NOT NULL THEN 'Sales Return'
            WHEN WO.ID     IS NOT NULL THEN 'Work Order'
            WHEN PurInv.ID IS NOT NULL THEN 'Purchase Invoice'
            ELSE 'NOT LINKED' END AS Source_Type,
       WOStatus.DocumentStatusName AS WO_Status,
       Store.StoreName             AS Store_Name,
       (SELECT COUNT(*) FROM InvStockInItem  L WHERE L.StockInID  = StockDocs.ID)
     + (SELECT COUNT(*) FROM InvStockOutItem L WHERE L.StockOutID = StockDocs.ID) AS Item_Lines,
       (SELECT SUM(L.BaseItemQuantity) FROM InvStockInItem  L WHERE L.StockInID  = StockDocs.ID) AS In_Base_Qty,
       (SELECT SUM(L.BaseItemQuantity) FROM InvStockOutItem L WHERE L.StockOutID = StockDocs.ID) AS Out_Base_Qty,
       (SELECT SUM(T.BaseItemQuantity) FROM InvStoreTransaction T WHERE T.DocumentID = StockDocs.Source_ID) AS Store_Trx_Base_Qty
FROM   StockDocs
LEFT JOIN SalInvoice   Inv    ON Inv.ID    = StockDocs.Source_ID
LEFT JOIN SalReturn    Ret    ON Ret.ID    = StockDocs.Source_ID
LEFT JOIN SalWorkOrder WO     ON WO.ID     = StockDocs.Source_ID
LEFT JOIN GenLkpDocumentStatus WOStatus ON WOStatus.ID = WO.DocumentStatusID
LEFT JOIN ProInvoice   PurInv ON PurInv.ID = StockDocs.Source_ID
LEFT JOIN InvStore     Store  ON Store.ID  = StockDocs.StoreID
ORDER BY StockDocs.Doc_Date;

-- Test case: none (supporting check)
-- Purpose  : The day's store transactions with item type.
-- Expected : Service items do not move stock.
-- Status   : Executed
SELECT DocType.DocumentTypeName            AS Document_Type,
       Item.ItemNumber                     AS Item_No,
       Item.ItemName                       AS Item_Name,
       ItemType.ItemTypeName               AS Item_Type,
       Trx.ItemQuantity                    AS Qty,
       Trx.BaseItemQuantity                AS Base_Qty,
       Trx.ItemCost                        AS Unit_Cost,
       Trx.BaseItemQuantity * Trx.ItemCost AS Movement_Value,
       Store.StoreName                     AS Store_Name,
       Trx.DocumentDate                    AS Movement_Date,
       (SELECT InvoiceNumber FROM SalInvoice D WHERE D.ID = Trx.DocumentID) AS Linked_Invoice,
       (SELECT ReturnNumber  FROM SalReturn  D WHERE D.ID = Trx.DocumentID) AS Linked_Return,
       (SELECT InvoiceNumber FROM ProInvoice D WHERE D.ID = Trx.DocumentID) AS Linked_Purchase
FROM   InvStoreTransaction Trx
JOIN   GenLkpDocumentType DocType ON DocType.ID = Trx.DocumentTypeID
JOIN   InvItem Item ON Item.ID = Trx.ItemID
LEFT JOIN InvLkpItemType ItemType ON ItemType.ID = Item.ItemTypeID
JOIN   InvStore Store ON Store.ID = Trx.StoreID
WHERE  Trx.DocumentDate >= '2026-11-20'
  AND  Trx.StoreID IN ('621d731d-a397-43a7-aa4d-6dc8be591db7', 'f833caab-dc19-43e6-8c0e-f36b80763596')
ORDER BY Trx.DocumentDate;

-- Test case: none (supporting check)
-- Purpose  : Service items that hold stock in the branch stores.
-- Expected : No rows.
-- Status   : Executed
SELECT Item.ItemNumber           AS Item_No,
       Item.ItemName             AS Item_Name,
       Store.StoreName           AS Store_Name,
       SUM(Trx.BaseItemQuantity) AS Stock_Qty
FROM   InvStoreTransaction Trx
JOIN   InvItem        Item    ON Item.ID    = Trx.ItemID
JOIN   InvItemService Service ON Service.ID = Item.ID        -- only service items
JOIN   InvStore       Store   ON Store.ID   = Trx.StoreID
WHERE  Trx.StoreID IN ('621d731d-a397-43a7-aa4d-6dc8be591db7', 'f833caab-dc19-43e6-8c0e-f36b80763596')
GROUP BY Item.ItemNumber, Item.ItemName, Store.StoreName
HAVING SUM(Trx.BaseItemQuantity) <> 0;

-- Test case: none (supporting check)
-- Purpose  : Batch cost written by today's purchases.
-- Expected : One batch cost per purchased item.
-- Status   : Executed
SELECT Item.ItemNumber             AS Item_No,
       Batch.BatchNumber           AS Batch_No,
       BatchCost.ItemBatchCost     AS Batch_Cost,
       BatchCost.ItemBatchCostDate AS Cost_Date
FROM   InvItemBatchCost BatchCost
JOIN   InvItemBatch Batch ON Batch.ID = BatchCost.ID
JOIN   InvItem      Item  ON Item.ID  = Batch.ItemID
WHERE  BatchCost.ItemBatchCostDate >= '2026-11-20';

-- =====================================================================
-- Section C: Run 9 (DevOps Test Run 74)   |   2026-11-20   |   Build 1.2.498
-- =====================================================================
-- Note: Section A "COGS today" sums ItemCost per line without quantity. Use Q9b below (base qty x cost), which matches the dashboard.

-- Test case: TC-008 Calculate Overview sales growth for non-zero yesterday sales
--            TC-039 Apply a valid custom Sales date range
--            TC-078 Include documents on the boundary dates of a custom range
-- Purpose  : Q2: net sales per day for the last days, for the growth percentage.
-- Expected : Today and yesterday sales as used by the growth KPI.
-- Status   : Verified (Run 74)
SELECT CAST(DocDate AS date)                            AS Sales_Day,
       SUM(Amount)                                      AS Net_Sales_Incl_VAT,
       SUM(CASE WHEN DocType = 'INV' THEN 1 ELSE 0 END) AS Invoices_Count,
       SUM(CASE WHEN DocType = 'RET' THEN 1 ELSE 0 END) AS Returns_Count
FROM (
    SELECT 'INV' AS DocType, InvoiceDate AS DocDate, InvoiceTotalAmount AS Amount
    FROM   SalInvoice
    WHERE  BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND InvoiceDate >= '2026-11-17'
    UNION ALL
    SELECT 'RET', ReturnDate, -ReturnTotalAmount          -- returns as negative
    FROM   SalReturn
    WHERE  BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND ReturnDate >= '2026-11-17'
) AS AllDocs
GROUP BY CAST(DocDate AS date)
ORDER BY Sales_Day;

-- Test case: TC-017 Count total Work Orders for the current business day
--            TC-018 Calculate Work Order status counts and rates
--            TC-052 Apply WO Info period and custom date filters
--            TC-053 Calculate WO Info totals and customers served
--            TC-054 Calculate WO Info Pending, Completed, and Voided rates
-- Purpose  : Q7: Work Orders today by status, with customers and amount.
-- Expected : Same counts as the Overview and WO Info.
-- Status   : Verified (Run 74)
SELECT Status.DocumentStatusName     AS WO_Status,
       COUNT(*)                      AS WO_Count,
       COUNT(DISTINCT WO.CustomerID) AS Customers_Count,
       SUM(WO.WorkOrderTotalAmount)  AS WO_Amount
FROM   SalWorkOrder WO
JOIN   GenLkpDocumentStatus Status ON Status.ID = WO.DocumentStatusID
WHERE  WO.BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817'
  AND  WO.WorkOrderDate >= '2026-11-20'
GROUP BY Status.DocumentStatusName;

-- Test case: TC-031 Calculate Gross Profit
--            TC-032 Calculate Gross Margin percentage
-- Purpose  : Q9: COGS today = unit cost x quantity on sold lines, less returned lines.
-- Expected : Gross Profit cost. Note: understates (sales unit, not base unit).
-- Status   : Executed
-- Part 1: cost of each sold line
SELECT 'Sold'                            AS Part,
       Inv.InvoiceNumber                 AS Document_No,
       Item.ItemName                     AS Item_Name,
       Line.ItemQuantity                 AS Qty,
       Cost.ItemCost                     AS Unit_Cost,
       Cost.ItemCost * Line.ItemQuantity AS Line_Cost
FROM   SalInvoiceItemCost Cost
JOIN   SalInvoice     Inv  ON Inv.ID  = Cost.InvoiceID
JOIN   SalInvoiceItem Line ON Line.ID = Cost.InvoiceItemID
JOIN   InvItem        Item ON Item.ID = Cost.ItemID
WHERE  Inv.BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817'
  AND  Inv.InvoiceDate >= '2026-11-20'

UNION ALL

-- Part 2: cost of each returned line (negative)
SELECT 'Returned',
       Ret.ReturnNumber,
       Item.ItemName,
       Line.ItemQuantity,
       Cost.ItemCost,
       -Cost.ItemCost * Line.ItemQuantity
FROM   SalReturnItemCost Cost
JOIN   SalReturn     Ret  ON Ret.ID  = Cost.ReturnID
JOIN   SalReturnItem Line ON Line.ID = Cost.ReturnItemID
JOIN   InvItem       Item ON Item.ID = Line.ItemID
WHERE  Ret.BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817'
  AND  Ret.ReturnDate >= '2026-11-20'

UNION ALL

-- Part 3: total COGS = sold cost minus returned cost
SELECT 'TOTAL COGS', NULL, NULL, NULL, NULL,
       (SELECT SUM(Cost.ItemCost * Line.ItemQuantity)
        FROM   SalInvoiceItemCost Cost
        JOIN   SalInvoice     Inv  ON Inv.ID  = Cost.InvoiceID
        JOIN   SalInvoiceItem Line ON Line.ID = Cost.InvoiceItemID
        WHERE  Inv.BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND Inv.InvoiceDate >= '2026-11-20')
     - ISNULL((SELECT SUM(Cost.ItemCost * Line.ItemQuantity)
               FROM   SalReturnItemCost Cost
               JOIN   SalReturn     Ret  ON Ret.ID  = Cost.ReturnID
               JOIN   SalReturnItem Line ON Line.ID = Cost.ReturnItemID
               WHERE  Ret.BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND Ret.ReturnDate >= '2026-11-20'), 0);

-- Test case: TC-031 Calculate Gross Profit
--            TC-032 Calculate Gross Margin percentage
-- Purpose  : Q9b: cost of sales and returns today from store transactions (base qty x cost).
-- Expected : Cost behind Gross Profit and Gross Margin.
-- Status   : Verified (Run 74)
SELECT DocType.DocumentTypeName                  AS Document_Type,
       Item.ItemName                             AS Item_Name,
       SUM(Trx.BaseItemQuantity)                 AS Base_Qty,
       MAX(Trx.ItemCost)                         AS Unit_Cost,
       -SUM(Trx.BaseItemQuantity * Trx.ItemCost) AS Cost_Out
FROM   InvStoreTransaction Trx
JOIN   GenLkpDocumentType DocType ON DocType.ID = Trx.DocumentTypeID
JOIN   InvItem Item ON Item.ID = Trx.ItemID
WHERE  Trx.DocumentDate >= '2026-11-20'
  AND  Trx.StoreID IN ('621d731d-a397-43a7-aa4d-6dc8be591db7', 'f833caab-dc19-43e6-8c0e-f36b80763596')
GROUP BY ROLLUP (DocType.DocumentTypeName, Item.ItemName);     -- ROLLUP adds subtotal and total rows

-- Test case: TC-019 Calculate inventory item status counts
--            TC-020 Open inventory exception lists from the Overview
--            TC-064 Calculate Inventory tab counts
--            TC-072 Count items with stock movement or a Min/Max setup in the selected branch
-- Purpose  : Q10: stock classification per item and store, including store items without movement.
-- Expected : Same counts as the Inventory tab (did not match, see TC-019).
-- Status   : Executed
-- Step 1: stock balance of each item in each branch store
WITH StockBalance AS (
    SELECT StoreID, ItemID, SUM(BaseItemQuantity) AS Balance_Qty
    FROM   InvStoreTransaction
    WHERE  StoreID IN ('621d731d-a397-43a7-aa4d-6dc8be591db7', 'f833caab-dc19-43e6-8c0e-f36b80763596')
    GROUP BY StoreID, ItemID),
-- Step 2: every item and store pair: with movement, or set up in the store (InvStoreItem)
ItemStorePairs AS (
    SELECT StoreID, ItemID FROM StockBalance
    UNION
    SELECT StoreID, ItemID FROM InvStoreItem
    WHERE  StoreID IN ('621d731d-a397-43a7-aa4d-6dc8be591db7', 'f833caab-dc19-43e6-8c0e-f36b80763596')),
-- Step 3: balance and min quantity of submitted items applied to the branch
ItemsInScope AS (
    SELECT ISNULL(StockBalance.Balance_Qty, 0) AS Balance_Qty,
           StoreItem.ItemMinQuantity           AS Min_Qty
    FROM   ItemStorePairs Pair
    JOIN   InvItem Item ON Item.ID = Pair.ItemID
    JOIN   GenLkpDocumentStatus Status ON Status.ID = Item.DocumentStatusID
    LEFT JOIN StockBalance ON StockBalance.StoreID = Pair.StoreID AND StockBalance.ItemID = Pair.ItemID
    LEFT JOIN InvStoreItem StoreItem ON StoreItem.StoreID = Pair.StoreID AND StoreItem.ItemID = Pair.ItemID
    WHERE  Status.DocumentStatusName = 'Submitted'
      AND  (Item.IsApplyToAllBranch = 1
            OR EXISTS (SELECT 1 FROM InvItemBranch ItemBranch
                       WHERE ItemBranch.ItemID = Item.ID
                         AND ItemBranch.BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817')))
-- Step 4: count per stock status
SELECT COUNT(*)                                         AS Total_Pairs,
       SUM(CASE WHEN Balance_Qty < 0 THEN 1 ELSE 0 END) AS Negative_Stock,
       SUM(CASE WHEN Balance_Qty = 0 THEN 1 ELSE 0 END) AS Out_Of_Stock,
       SUM(CASE WHEN Balance_Qty > 0 AND Min_Qty IS NOT NULL AND Balance_Qty < Min_Qty THEN 1 ELSE 0 END) AS Low_Stock,
       SUM(CASE WHEN Balance_Qty > 0 AND (Min_Qty IS NULL OR Balance_Qty >= Min_Qty) THEN 1 ELSE 0 END)  AS In_Stock
FROM   ItemsInScope;

-- Test case: none (supporting check)
-- Purpose  : Helper: columns of the COGS and store item tables (schema check).
-- Expected : Column names for the queries above.
-- Status   : Executed
SELECT TABLE_NAME                    AS Table_Name,
       STRING_AGG(COLUMN_NAME, ', ') AS Columns
FROM   INFORMATION_SCHEMA.COLUMNS
WHERE  TABLE_NAME IN ('SalInvoiceItemCost', 'SalReturnItemCost', 'InvStoreItem')
GROUP BY TABLE_NAME;

-- Test case: TC-011 Open Daily Sales report filtered to the business date
--            TC-014 Open Fully Paid and Fully Refunded invoice lists
--            TC-015 Calculate Fully Paid and Fully Refunded counts
--            TC-016 Show refunds separately from sales on the Overview
--            TC-069 Count Fully Refunded invoices on Overview
-- Purpose  : Q11: today's invoices with amount, paid and returned amounts.
-- Expected : Same invoices and statuses as the Overview drill-downs.
-- Status   : Verified (Run 74)
SELECT Inv.InvoiceNumber      AS Invoice_No,
       Inv.InvoiceTotalAmount AS Invoice_Amount,
       -- total paid on this invoice
       ISNULL((SELECT SUM(Payment.PaymentAmount)
               FROM   SalInvoiceReceiptPayment Payment
               JOIN   SalInvoiceReceiptInvoice ReceiptInv ON ReceiptInv.InvoiceReceiptID = Payment.InvoiceReceiptID
               WHERE  ReceiptInv.InvoiceID = Inv.ID), 0) AS Paid_Amount,
       -- total returned from this invoice
       ISNULL((SELECT SUM(Ret.ReturnTotalAmount)
               FROM   SalReturn Ret
               WHERE  Ret.InvoiceID = Inv.ID), 0)        AS Returned_Amount
FROM   SalInvoice Inv
WHERE  Inv.BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817'
  AND  Inv.InvoiceDate >= '2026-11-20'
ORDER BY Inv.InvoiceNumber;

-- Test case: TC-012 Open Sales Return List filtered to the business date
--            TC-016 Show refunds separately from sales on the Overview
--            TC-069 Count Fully Refunded invoices on Overview
-- Purpose  : Q12: today's sales returns with their original invoice.
-- Expected : Same refunds as the Refunds list.
-- Status   : Verified (Run 74)
SELECT Ret.ReturnNumber      AS Return_No,
       Ret.ReturnDate        AS Return_Date,
       Ret.ReturnTotalAmount AS Return_Amount,
       Inv.InvoiceNumber     AS Original_Invoice,
       Inv.InvoiceDate       AS Invoice_Date
FROM   SalReturn Ret
LEFT JOIN SalInvoice Inv ON Inv.ID = Ret.InvoiceID
WHERE  Ret.BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817'
  AND  Ret.ReturnDate >= '2026-11-20';

-- Test case: TC-029 Calculate current Inventory Value
--            TC-062 Calculate Inventory tab Stock Value
-- Purpose  : Q13: Inventory Value = base qty x transaction cost per store.
-- Expected : Same as Inventory Value (did not match: 659,992.41 vs screen 78,689.00).
-- Status   : Verified (mismatch reported)
-- Step 1: quantity and value of each item in each branch store
WITH StockBalance AS (
    SELECT Trx.StoreID, Trx.ItemID,
           SUM(Trx.BaseItemQuantity)                AS Balance_Qty,
           SUM(Trx.BaseItemQuantity * Trx.ItemCost) AS Balance_Value
    FROM   InvStoreTransaction Trx
    WHERE  Trx.StoreID IN ('621d731d-a397-43a7-aa4d-6dc8be591db7', 'f833caab-dc19-43e6-8c0e-f36b80763596')
    GROUP BY Trx.StoreID, Trx.ItemID)
-- Step 2: value per store and total, submitted items applied to the branch
SELECT ISNULL(Store.StoreName, 'TOTAL') AS Store_Name,
       SUM(StockBalance.Balance_Value)  AS Value_Qty_x_Cost,
       SUM(CASE WHEN StockBalance.Balance_Qty > 0 THEN StockBalance.Balance_Value ELSE 0 END) AS Value_Positive_Stock_Only
FROM   StockBalance
JOIN   InvItem  Item  ON Item.ID  = StockBalance.ItemID
JOIN   InvStore Store ON Store.ID = StockBalance.StoreID
JOIN   GenLkpDocumentStatus Status ON Status.ID = Item.DocumentStatusID
WHERE  Status.DocumentStatusName = 'Submitted'
  AND  (Item.IsApplyToAllBranch = 1
        OR EXISTS (SELECT 1 FROM InvItemBranch ItemBranch
                   WHERE ItemBranch.ItemID = Item.ID
                     AND ItemBranch.BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817'))
GROUP BY ROLLUP (Store.StoreName);     -- ROLLUP adds the TOTAL row

-- Test case: TC-053 Calculate WO Info totals and customers served
--            TC-054 Calculate WO Info Pending, Completed, and Voided rates
-- Purpose  : Q14: Work Orders today: total, distinct customers and count per status.
-- Expected : Same totals and rates as WO Info.
-- Status   : Verified (Run 74)
SELECT COUNT(*)                      AS Total_WOs,
       COUNT(DISTINCT WO.CustomerID) AS Distinct_Customers,
       SUM(CASE WHEN Status.DocumentStatusName = 'New'       THEN 1 ELSE 0 END) AS Pending,     -- New = Pending
       SUM(CASE WHEN Status.DocumentStatusName = 'Submitted' THEN 1 ELSE 0 END) AS Completed,   -- Submitted = Completed
       SUM(CASE WHEN Status.DocumentStatusName = 'Cancelled' THEN 1 ELSE 0 END) AS Voided       -- Cancelled = Voided
FROM   SalWorkOrder WO
JOIN   GenLkpDocumentStatus Status ON Status.ID = WO.DocumentStatusID
WHERE  WO.BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817'
  AND  WO.WorkOrderDate >= '2026-11-20';

-- Test case: TC-063 Show Low Stock based on Min Quantity and positive stock
--            TC-065 Show inventory grid values and status
--            TC-066 Search Inventory by Item Name and Item Number
-- Purpose  : Q15: inventory grid quantity, min and max per store for sample items.
-- Expected : Same values as the Inventory grid.
-- Status   : Verified (Run 74)
SELECT Item.ItemName                  AS Item_Name,
       Item.ItemNumber                AS Item_No,
       Store.StoreName                AS Store_Name,
       SUM(Trx.BaseItemQuantity)      AS Stock_Qty,
       MAX(StoreItem.ItemMinQuantity) AS Min_Qty,
       MAX(StoreItem.ItemMaxQuantity) AS Max_Qty
FROM   InvStoreTransaction Trx
JOIN   InvItem  Item  ON Item.ID  = Trx.ItemID
JOIN   InvStore Store ON Store.ID = Trx.StoreID
LEFT JOIN InvStoreItem StoreItem ON StoreItem.StoreID = Trx.StoreID AND StoreItem.ItemID = Trx.ItemID
WHERE  Item.ItemNumber IN ('TO_1000001', '45251-T2G-A00YMC', 'NEW-ITEM-0041', 'NEW-ITEM-0046')
  AND  Trx.StoreID IN ('621d731d-a397-43a7-aa4d-6dc8be591db7', 'f833caab-dc19-43e6-8c0e-f36b80763596')
GROUP BY Item.ItemName, Item.ItemNumber, Store.StoreName
ORDER BY Item.ItemNumber, Store.StoreName;

-- =====================================================================
-- Section D: Relationship verification for the Knowledge Base   |   2026-11-20
-- =====================================================================
-- Note on Stock chain check 1 (Section B): Stock In rows for sales returns carry RefDocumentID = the SalInvoice ID
-- (see R2), so the SalReturn join there never matches and returns show as 'Sales Invoice'. Use RefDocumentTypeID to label.

-- Test case: none (supporting check)
-- Purpose  : KB1: foreign keys of every table used in this file (metadata).
-- Expected : List of real FK constraints.
-- Status   : Verified
SELECT OBJECT_NAME(FK.parent_object_id)     + '.' + ChildCol.name  AS Child_Column,
       OBJECT_NAME(FK.referenced_object_id) + '.' + ParentCol.name AS Parent_Column,
       FK.name                                                     AS FK_Name
FROM   sys.foreign_keys FK
JOIN   sys.foreign_key_columns FKCol ON FKCol.constraint_object_id = FK.object_id
JOIN   sys.columns ChildCol  ON ChildCol.object_id  = FKCol.parent_object_id     AND ChildCol.column_id  = FKCol.parent_column_id
JOIN   sys.columns ParentCol ON ParentCol.object_id = FKCol.referenced_object_id AND ParentCol.column_id = FKCol.referenced_column_id
WHERE  OBJECT_NAME(FK.parent_object_id) IN ('SalInvoice','SalReturn','SalInvoiceReceipt','SalInvoiceReceiptPayment','SalInvoiceReceiptInvoice','SalReturnReceipt','SalReturnReceiptPayment','SalWorkingDay','SalWorkOrder','SalInvoiceItem','SalInvoiceItemCost','SalReturnItem','SalReturnItemCost','InvStoreTransaction','InvItem','InvStoreItem','InvItemBranch','InvItemUnit','SalPriceListItem','InvStockIn','InvStockOut','InvStockInItem','InvStockOutItem','InvItemBatch','InvItemBatchCost','InvItemService')
ORDER BY 1;

-- Test case: none (supporting check)
-- Purpose  : KB2 to KB5: links without an FK constraint, checked on records (R1 SalReturn.InvoiceID, R2 Stock In/Out RefDocumentID, R3 InvStoreTransaction.DocumentID, R4 receipts linked to invoices).
-- Expected : Every reference resolves to its parent record.
-- Status   : Verified (R1, R4), Executed (R2, R3)
-- R1: does every return point to an existing invoice?
SELECT 'R1'                                                                          AS Check_Name,
       COUNT(*)                                                                      AS Total_Returns,
       SUM(CASE WHEN Ret.InvoiceID IS NULL THEN 1 ELSE 0 END)                        AS Without_Invoice,
       SUM(CASE WHEN Ret.InvoiceID IS NOT NULL AND Inv.ID IS NULL THEN 1 ELSE 0 END) AS Invoice_Not_Found
FROM   SalReturn Ret
LEFT JOIN SalInvoice Inv ON Inv.ID = Ret.InvoiceID;

-- R2: what does RefDocumentID of Stock In / Stock Out point to, per reference type?
SELECT 'R2' AS Check_Name, Direction, Ref_Type, COUNT(*) AS Rows_Count,
       SUM(Is_SalInvoice)   AS In_SalInvoice,
       SUM(Is_SalReturn)    AS In_SalReturn,
       SUM(Is_SalWorkOrder) AS In_SalWorkOrder,
       SUM(Is_ProInvoice)   AS In_ProInvoice
FROM (
    SELECT StockDocs.Direction,
           DocType.DocumentTypeName AS Ref_Type,
           CASE WHEN Inv.ID    IS NULL THEN 0 ELSE 1 END AS Is_SalInvoice,
           CASE WHEN Ret.ID    IS NULL THEN 0 ELSE 1 END AS Is_SalReturn,
           CASE WHEN WO.ID     IS NULL THEN 0 ELSE 1 END AS Is_SalWorkOrder,
           CASE WHEN PurInv.ID IS NULL THEN 0 ELSE 1 END AS Is_ProInvoice
    FROM (SELECT 'IN'  AS Direction, RefDocumentID AS Ref_ID, RefDocumentTypeID AS Ref_Type_ID FROM InvStockIn
          UNION ALL
          SELECT 'OUT', RefDocumentID, RefDocumentTypeID FROM InvStockOut) AS StockDocs
    LEFT JOIN GenLkpDocumentType DocType ON DocType.ID = StockDocs.Ref_Type_ID
    LEFT JOIN SalInvoice   Inv    ON Inv.ID    = StockDocs.Ref_ID
    LEFT JOIN SalReturn    Ret    ON Ret.ID    = StockDocs.Ref_ID
    LEFT JOIN SalWorkOrder WO     ON WO.ID     = StockDocs.Ref_ID
    LEFT JOIN ProInvoice   PurInv ON PurInv.ID = StockDocs.Ref_ID
) AS Checked
GROUP BY Direction, Ref_Type
ORDER BY 2, 3;

-- R3: what does DocumentID of a store transaction point to, per document type?
SELECT 'R3' AS Check_Name, DocumentTypeName AS Document_Type, COUNT(*) AS Rows_Count,
       SUM(Is_SalInvoice) AS In_SalInvoice,
       SUM(Is_SalReturn)  AS In_SalReturn,
       SUM(Is_ProInvoice) AS In_ProInvoice,
       SUM(Is_StockDoc)   AS Is_StockInOut_ID,
       SUM(Via_StockRef)  AS Via_Stock_Ref
FROM (
    SELECT DocType.DocumentTypeName,
           CASE WHEN Inv.ID    IS NULL THEN 0 ELSE 1 END AS Is_SalInvoice,
           CASE WHEN Ret.ID    IS NULL THEN 0 ELSE 1 END AS Is_SalReturn,
           CASE WHEN PurInv.ID IS NULL THEN 0 ELSE 1 END AS Is_ProInvoice,
           CASE WHEN StIn.ID IS NULL AND StOut.ID IS NULL THEN 0 ELSE 1 END AS Is_StockDoc,
           CASE WHEN EXISTS (SELECT 1 FROM InvStockIn  S WHERE S.RefDocumentID = Trx.DocumentID)
                  OR EXISTS (SELECT 1 FROM InvStockOut S WHERE S.RefDocumentID = Trx.DocumentID)
                THEN 1 ELSE 0 END AS Via_StockRef
    FROM   InvStoreTransaction Trx
    JOIN   GenLkpDocumentType DocType ON DocType.ID = Trx.DocumentTypeID
    LEFT JOIN SalInvoice  Inv    ON Inv.ID    = Trx.DocumentID
    LEFT JOIN SalReturn   Ret    ON Ret.ID    = Trx.DocumentID
    LEFT JOIN ProInvoice  PurInv ON PurInv.ID = Trx.DocumentID
    LEFT JOIN InvStockIn  StIn   ON StIn.ID   = Trx.DocumentID
    LEFT JOIN InvStockOut StOut  ON StOut.ID  = Trx.DocumentID
) AS Checked
GROUP BY DocumentTypeName
ORDER BY 2;

-- R4: how many invoice receipts are linked to at least one invoice?
SELECT 'R4' AS Check_Name, COUNT(*) AS Total_Receipts, SUM(Has_Invoice) AS Receipts_With_Invoice
FROM (
    SELECT CASE WHEN EXISTS (SELECT 1 FROM SalInvoiceReceiptInvoice ReceiptInv
                             WHERE ReceiptInv.InvoiceReceiptID = Receipt.ID)
                THEN 1 ELSE 0 END AS Has_Invoice
    FROM   SalInvoiceReceipt Receipt
) AS Checked;

-- =====================================================================
-- Section E: Close Day 20/11, Cash Deposit and Open Day 21/11   |   2026-11-21   |   Build 1.2.498
-- =====================================================================

-- Test case: TC-075 Exclude cash deposits from Expected Cash Balance
-- Purpose  : Q1: opening cash of 21/11, close of 20/11 and the linked cash deposit.
-- Expected : Deposit linked to the closed day; opening cash 100.
-- Status   : Executed
SELECT WorkDay.OpenDate               AS Opened_At,
       WorkDay.CloseDate              AS Closed_At,
       WorkDay.IsClosed               AS Is_Closed,
       WorkDay.OpenBalanceCashAmount  AS Opening_Cash,
       WorkDay.OpenActualCashAmount   AS Opening_Cash_Counted,
       WorkDay.CloseSystemCashAmount  AS Closing_Cash_System,
       WorkDay.CloseDepositCashAmount AS Closing_Deposit,
       WorkDay.CloseLeftCashAmount    AS Closing_Left_In_Drawer,
       Deposit.BankDepositNumber      AS Deposit_No,
       Deposit.DocumentStatusID       AS Deposit_Status,
       DayLink.DepositAmount          AS Linked_Deposit_Amount
FROM   SalWorkingDay WorkDay
LEFT JOIN SalBankDepositWorkingDay DayLink ON DayLink.WorkingDayID = WorkDay.ID
LEFT JOIN SalBankDeposit           Deposit ON Deposit.ID = DayLink.BankDepositID
WHERE  WorkDay.OpenDate >= '20261120 15:00'
ORDER BY WorkDay.OpenDate;

-- Test case: TC-071 Count a pending Work Order carried over from a previous business day
--            TC-067 Show negative sales growth and a full drop to zero
-- Purpose  : Q2: WO-182 carried to the next day and its invoice INV-137.
-- Expected : WO moved to the 21/11 working day.
-- Status   : Executed
SELECT WO.WorkOrderNumber      AS WO_No,
       WO.WorkOrderDate        AS WO_Date,
       WO.DocumentStatusID     AS WO_Status_ID,
       WO.IsShiftedEOD         AS Carried_At_Close_Day,
       WO.WorkOrderTotalAmount AS WO_Amount,
       WorkDay.OpenDate        AS Working_Day_Opened,
       FromDay.OpenDate        AS Carried_From_Day_Opened,
       Inv.InvoiceNumber       AS Invoice_No,
       Inv.InvoiceDate         AS Invoice_Date,
       Inv.InvoiceTotalAmount  AS Invoice_Amount
FROM   SalWorkOrder WO
JOIN   SalWorkingDay WorkDay ON WorkDay.ID = WO.WorkingDayID
LEFT JOIN SalWorkingDay FromDay ON FromDay.ID = WO.ShiftedFromWorkingDayID
LEFT JOIN SalInvoice Inv ON Inv.InvoiceNumber LIKE '%11000137'
WHERE  WO.WorkOrderNumber LIKE '%11000182';

-- Test case: TC-067 Show negative sales growth and a full drop to zero
-- Purpose  : Q3: net sales 20/11 versus 21/11 for the growth percentage.
-- Expected : (100 - 2,270) / 2,270 = -95.6%, as on the Overview.
-- Status   : Verified
SELECT CAST(Inv.InvoiceDate AS date) AS Sales_Day,
       COUNT(*)                      AS Invoices_Count,
       SUM(Inv.InvoiceTotalAmount)   AS Invoiced_Amount,
       -- confirmed returns made on the same day
       (SELECT ISNULL(SUM(Ret.ReturnTotalAmount), 0)
        FROM   SalReturn Ret
        WHERE  CAST(Ret.ReturnDate AS date) = CAST(Inv.InvoiceDate AS date)
          AND  Ret.DocumentStatusID = 2) AS Returned_Amount
FROM   SalInvoice Inv
WHERE  Inv.DocumentStatusID = 2               -- confirmed
  AND  Inv.InvoiceDate >= '2026-11-20'
  AND  Inv.InvoiceDate <  '2026-11-22'
GROUP BY CAST(Inv.InvoiceDate AS date);

-- =====================================================================
-- Section F: Sales custom date range   |   2026-11-21   |   Build 1.2.498 (Run 75)
-- =====================================================================

-- Test case: TC-078 Include documents on the boundary dates of a custom range
-- Purpose  : Q4: confirmed invoices and returns per day 16/11 to 21/11, with first and last document time (all branches).
-- Expected : Shows which documents sit near the day boundaries.
-- Status   : Executed
SELECT CAST(DocDate AS date)                  AS Doc_Day,
       DocType                                AS Document_Type,
       COUNT(*)                               AS Documents_Count,
       SUM(Amount)                            AS Amount,
       CONVERT(varchar(8), MIN(DocDate), 108) AS First_Time,
       CONVERT(varchar(8), MAX(DocDate), 108) AS Last_Time
FROM (
    SELECT InvoiceDate AS DocDate, 'Invoice' AS DocType, InvoiceTotalAmount AS Amount
    FROM   SalInvoice
    WHERE  DocumentStatusID = 2
    UNION ALL
    SELECT ReturnDate, 'Return', -ReturnTotalAmount
    FROM   SalReturn
    WHERE  DocumentStatusID = 2
) AS AllDocs
WHERE  DocDate >= '2026-11-16'
  AND  DocDate <  '2026-11-22'
GROUP BY CAST(DocDate AS date), DocType
ORDER BY Doc_Day, Document_Type;

-- Test case: TC-041 Refresh date range when changing period or manually editing dates
--            TC-078 Include documents on the boundary dates of a custom range
-- Purpose  : Q5: every document of branch Alshellah 17/11 to 20/11 with its exact time.
-- Expected : INV-121 17/11 22:48:48, INV-122 18/11 08:51:57, INV-129 20/11 15:38:22.
-- Status   : Verified (Run 75)
SELECT CAST(DocDate AS date)             AS Doc_Day,
       DocType                           AS Document_Type,
       DocNumber                         AS Document_No,
       CONVERT(varchar(8), DocDate, 108) AS Doc_Time,
       Amount
FROM (
    SELECT InvoiceDate AS DocDate, 'Invoice' AS DocType, InvoiceNumber AS DocNumber, InvoiceTotalAmount AS Amount
    FROM   SalInvoice
    WHERE  DocumentStatusID = 2
      AND  BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817'   -- branch Alshellah
    UNION ALL
    SELECT ReturnDate, 'Return', ReturnNumber, -ReturnTotalAmount
    FROM   SalReturn
    WHERE  DocumentStatusID = 2
      AND  BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817'
) AS AllDocs
WHERE  DocDate >= '2026-11-17'
  AND  DocDate <  '2026-11-21'
ORDER BY DocDate;

-- Test case: TC-041 Refresh date range when changing period or manually editing dates
--            TC-078 Include documents on the boundary dates of a custom range
-- Purpose  : Q6: totals of the custom range 18/11 to 19/11 for branch Alshellah.
-- Expected : 7 invoices, 2 refunds, 1,507.59, as on the Sales tab.
-- Status   : Verified (Run 75)
-- Step 1: all invoices and returns of the branch in one list (returns as minus)
-- Step 2: count and add them up for 18/11 to 19/11
SELECT SUM(CASE WHEN DocType = 'Invoice' THEN 1 ELSE 0 END)      AS Invoices_Count,
       SUM(CASE WHEN DocType = 'Return'  THEN 1 ELSE 0 END)      AS Refunds_Count,
       SUM(Amount)                                               AS Total_Sales,
       SUM(CASE WHEN DocType = 'Return' THEN -Amount ELSE 0 END) AS Refunds_Amount
FROM (
    -- Confirmed invoices
    SELECT InvoiceDate AS DocDate, 'Invoice' AS DocType, InvoiceTotalAmount AS Amount
    FROM   SalInvoice
    WHERE  DocumentStatusID = 2
      AND  BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817'   -- branch Alshellah
    UNION ALL
    -- Confirmed returns, as negative amounts
    SELECT ReturnDate, 'Return', -ReturnTotalAmount
    FROM   SalReturn
    WHERE  DocumentStatusID = 2
      AND  BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817'
) AS AllDocs
WHERE  DocDate >= '2026-11-18'    -- From 18/11
  AND  DocDate <  '2026-11-20';   -- To 19/11 (up to the end of the day)

-- =====================================================================
-- Section G: Zero-sales checks in Demo Company   |   2026-11-21   |   Build 1.2.498
-- =====================================================================

-- Test case: none (supporting check)
-- Purpose  : G1: find the table and column that hold the company name, to identify the Demo Company database.
-- Expected : One company table with a name column.
-- Status   : Executed (GenCompany.CompanyName)
SELECT TABLE_NAME  AS Table_Name,
       COLUMN_NAME AS Column_Name
FROM   INFORMATION_SCHEMA.COLUMNS
WHERE  COLUMN_NAME LIKE '%Company%Name%'
ORDER BY TABLE_NAME;

-- Test case: TC-010 Show zero growth when both days have zero sales
--            TC-033 Handle zero net sales in Gross Margin
-- Purpose  : G2: find the Demo Company database and count its invoices and returns for yesterday (20/11) and today (21/11).
-- Expected : Demo Company has 0 invoices and 0 returns on both days.
-- Status   : Executed. Result: no readable database has CompanyName = Demo Company (11 databases listed); MacOne_165d415d66034069b7b0171a6c242a6e is not readable by ReadUser. DB check for Demo Company is blocked.
-- Builds one SELECT per MacOne database that has GenCompany and SalInvoice, then runs them all together.
DECLARE @Sql nvarchar(max) = N'';
SELECT @Sql = @Sql + CASE WHEN @Sql = N'' THEN N'' ELSE N' UNION ALL ' END
     + N'SELECT ''' + name + N''' AS Database_Name,
              (SELECT TOP 1 CompanyName FROM ' + QUOTENAME(name) + N'.dbo.GenCompany) AS Company_Name,
              (SELECT COUNT(*) FROM ' + QUOTENAME(name) + N'.dbo.SalInvoice WHERE InvoiceDate >= ''2026-11-20'' AND InvoiceDate < ''2026-11-21'') AS Invoices_Yesterday,
              (SELECT COUNT(*) FROM ' + QUOTENAME(name) + N'.dbo.SalInvoice WHERE InvoiceDate >= ''2026-11-21'') AS Invoices_Today,
              (SELECT COUNT(*) FROM ' + QUOTENAME(name) + N'.dbo.SalReturn  WHERE ReturnDate  >= ''2026-11-20'') AS Returns_Yesterday_And_Today,
              (SELECT COUNT(*) FROM ' + QUOTENAME(name) + N'.dbo.SalInvoice) AS Invoices_All_Time'
FROM   sys.databases
WHERE  name LIKE 'MacOne[_]%'
  AND  HAS_DBACCESS(name) = 1                                                -- only databases this user can read
  AND  OBJECT_ID(QUOTENAME(name) + '.dbo.GenCompany') IS NOT NULL
  AND  OBJECT_ID(QUOTENAME(name) + '.dbo.SalInvoice') IS NOT NULL;
EXEC sp_executesql @Sql;

-- Test case: TC-010 Show zero growth when both days have zero sales
--            TC-033 Handle zero net sales in Gross Margin
-- Purpose  : G3: Demo Company database (given by the user): company name, invoices and returns yesterday (20/11) and today (21/11).
-- Expected : Company Demo Company; 0 invoices and 0 returns on both days, so growth 0% and Gross Margin 0%.
-- Status   : Executed 21/11 17:03: Msg 916, ReadUser cannot access this database. Executed 22/11 13:11: Msg 229, SELECT denied on SalReturn. Verified 22/11 13:35 (Run 77): Demo Company, all counts 0.
SELECT (SELECT TOP 1 CompanyName FROM MacOne_165d415d66034069b7b0171a6c242a6e.dbo.GenCompany)                AS Company_Name,
       (SELECT COUNT(*) FROM MacOne_165d415d66034069b7b0171a6c242a6e.dbo.SalInvoice
        WHERE  InvoiceDate >= '2026-11-20' AND InvoiceDate < '2026-11-21')                                    AS Invoices_Yesterday,
       (SELECT COUNT(*) FROM MacOne_165d415d66034069b7b0171a6c242a6e.dbo.SalInvoice
        WHERE  InvoiceDate >= '2026-11-21')                                                                   AS Invoices_Today,
       (SELECT COUNT(*) FROM MacOne_165d415d66034069b7b0171a6c242a6e.dbo.SalReturn
        WHERE  ReturnDate >= '2026-11-20')                                                                    AS Returns_Yesterday_And_Today,
       (SELECT COUNT(*) FROM MacOne_165d415d66034069b7b0171a6c242a6e.dbo.SalInvoice)                          AS Invoices_All_Time;

-- Test case: TC-010, TC-033 (access check)
-- Purpose  : G4: show which Demo Company tables needed for the zero-sales checks ReadUser can read.
-- Expected : Can_Select = 1 for every table.
-- Status   : Executed 22/11 13:12: Can_Select = 0 on all 11 tables. Verified 22/11 13:34: Can_Select = 1 on all 11 after access was given.
SELECT Needed.Table_Name,
       HAS_PERMS_BY_NAME('MacOne_165d415d66034069b7b0171a6c242a6e.dbo.' + Needed.Table_Name,
                         'OBJECT',
                         'SELECT') AS Can_Select
FROM  (VALUES ('GenCompany'),
              ('SalInvoice'),
              ('SalInvoiceItem'),
              ('SalInvoiceItemCost'),
              ('SalInvoiceReceiptPayment'),
              ('SalReturn'),
              ('SalReturnItem'),
              ('SalReturnItemCost'),
              ('SalReturnReceiptPayment'),
              ('SalWorkOrder'),
              ('SalWorkingDay')) AS Needed (Table_Name);

-- Test case: TC-009, TC-082 (preparation)
-- Purpose  : G5: row counts of the Demo Company setup tables needed to make one sale.
-- Expected : Rows exist for branch, terminal, payment method, item, price list and customer.
-- Status   : Executed 22/11: branch, terminal, customer and price list exist; 0 items, price list items, stores, payment methods, document numbers and working days. A sale is not possible yet.
SELECT Tbl.name        AS Table_Name,
       SUM(Part.rows)  AS Row_Count
FROM   MacOne_165d415d66034069b7b0171a6c242a6e.sys.tables     AS Tbl
JOIN   MacOne_165d415d66034069b7b0171a6c242a6e.sys.partitions AS Part
       ON Part.object_id = Tbl.object_id
WHERE  Part.index_id IN (0, 1)                                                -- table rows only, not its indexes
  AND (   Tbl.name LIKE '%Branch%'
       OR Tbl.name LIKE '%Terminal%'
       OR Tbl.name LIKE '%PaymentMethod%'
       OR Tbl.name LIKE '%PriceList%'
       OR Tbl.name LIKE '%Bay%'
       OR Tbl.name IN ('InvItem', 'InvStore', 'SalCustomer', 'SalWorkingDay', 'SalWorkOrder', 'SalInvoice'))
GROUP BY Tbl.name
ORDER BY Row_Count DESC,
         Table_Name;

-- Test case: TC-082 Show a refunds-only period with zero gross sales
-- Purpose  : G6: days in QA - Company (all branches) that have returns and no invoices.
-- Expected : At least one day, to apply as From = To on the Sales tab.
-- Status   : Executed 22/11: 0 rows, no refunds-only day exists in any branch.
SELECT Ret.BranchID,
       CAST(Ret.ReturnDate AS date) AS Refunds_Only_Day,
       COUNT(*)                     AS Refunds_Count,
       SUM(Ret.ReturnTotalAmount)   AS Refunds_Amount
FROM   SalReturn AS Ret
WHERE  Ret.DocumentStatusID = 2                                               -- 2 = Submitted
  AND  NOT EXISTS (SELECT 1
                   FROM   SalInvoice AS Inv
                   WHERE  Inv.DocumentStatusID = 2
                     AND  Inv.BranchID = Ret.BranchID
                     AND  CAST(Inv.InvoiceDate AS date) = CAST(Ret.ReturnDate AS date))
GROUP BY Ret.BranchID,
         CAST(Ret.ReturnDate AS date)
ORDER BY Refunds_Only_Day DESC;

-- Test case: TC-009 Show New Sales when yesterday is zero and today is positive
-- Purpose  : G7: for each QA - Company branch, sales yesterday (21/11) and today (22/11), and what it has to make a sale.
-- Expected : A branch with 0 documents yesterday and payment methods and terminals set up.
-- Status   : Executed 22/11: branch 35B06942 has 0 documents yesterday and 2 invoices today.
SELECT Branch.ID AS Branch_ID,
       (SELECT COUNT(*) FROM SalInvoice
        WHERE  BranchID = Branch.ID AND DocumentStatusID = 2
          AND  InvoiceDate >= '2026-11-21' AND InvoiceDate < '2026-11-22') AS Invoices_Yesterday,
       (SELECT COUNT(*) FROM SalReturn
        WHERE  BranchID = Branch.ID AND DocumentStatusID = 2
          AND  ReturnDate >= '2026-11-21' AND ReturnDate < '2026-11-22')   AS Returns_Yesterday,
       (SELECT COUNT(*) FROM SalInvoice
        WHERE  BranchID = Branch.ID AND DocumentStatusID = 2
          AND  InvoiceDate >= '2026-11-22')                                AS Invoices_Today,
       (SELECT COUNT(*) FROM SalReturn
        WHERE  BranchID = Branch.ID AND DocumentStatusID = 2
          AND  ReturnDate >= '2026-11-22')                                 AS Returns_Today,
       (SELECT COUNT(*) FROM GenBranchPaymentMethod
        WHERE  BranchID = Branch.ID)                                       AS Payment_Methods,
       (SELECT COUNT(*) FROM GenTerminal
        WHERE  BranchID = Branch.ID)                                       AS Terminals
FROM   GenBranch AS Branch;

-- Test case: TC-009 Show New Sales when yesterday is zero and today is positive
-- Purpose  : G8: the candidate branch, its terminal, and today's invoices with the terminal and user that made them.
-- Expected : Positive sales today, all in branch 35B06942.
-- Status   : Executed 22/11: 2 invoices today, 25.00 + 25.00 = 50.00, made on terminal TO_12 (device R-ABUDELLEH).
SELECT *
FROM   GenBranch
WHERE  ID = '35B06942-427B-4226-8AC3-A255B9174385';

SELECT *
FROM   GenTerminal
WHERE  BranchID = '35B06942-427B-4226-8AC3-A255B9174385';

SELECT InvoiceNumber      AS Invoice_Number,
       InvoiceDate        AS Invoice_Date,
       InvoiceTotalAmount AS Total_Incl_VAT,
       TerminalID         AS Terminal_ID,
       SystemUserID       AS User_ID
FROM   SalInvoice
WHERE  BranchID = '35B06942-427B-4226-8AC3-A255B9174385'
  AND  DocumentStatusID = 2                                                   -- 2 = Submitted
  AND  InvoiceDate >= '2026-11-22';

-- Test case: TC-006 Include confirmed sales regardless of payment method or collection
-- Purpose  : G9: find the columns that hold a credit limit in QA - Company.
-- Expected : The table and column of the customer credit limit.
-- Status   : Executed 22/11: SalCustomer.IsCustomerCredit, SalCustomer.CustomerCreditLimitValue and SalCustomerContract limits.
SELECT TABLE_NAME  AS Table_Name,
       COLUMN_NAME AS Column_Name
FROM   INFORMATION_SCHEMA.COLUMNS
WHERE  COLUMN_NAME LIKE '%Credit%'
ORDER BY TABLE_NAME;

-- Test case: TC-006 Include confirmed sales regardless of payment method or collection
-- Purpose  : G10: customers and contracts in QA - Company that could buy on credit.
-- Expected : At least one customer with credit allowed and a limit above 0.
-- Status   : Executed 22/11: one credit customer (8AF26251) with limit 3.00, no contract with a limit. Too low for TC-006 (200 JOD credit invoice).
SELECT ID,
       DocumentStatusID,
       IsCustomerCredit         AS Is_Credit,
       CustomerCreditLimitValue AS Credit_Limit,
       *
FROM   SalCustomer
WHERE  IsCustomerCredit = 1
   OR  CustomerCreditLimitValue > 0;

SELECT *
FROM   SalCustomerContract
WHERE  CustomerContractCreditLimitValue > 0;


-- Test case: TC-045, 047, 073, 083, 085 (zero-data check); TC-009 (preparation)
-- Purpose  : G11: confirm that this database is the company open in MAC1 and that it has no transactions.
-- Expected : Company 91105c94, Branch efd545c0, Terminal b966ddaa, items as in MAC1, 0 transactions.
-- Status   : Verified 22/11 16:41: IDs match MAC1, 20 items, 0 invoices, returns, work orders, payments and working days. Verified against the screens (Run 78).
SELECT GETDATE()                                                  AS Server_Time,
       (SELECT TOP 1 ID          FROM MacOne_165d415d66034069b7b0171a6c242a6e.dbo.GenCompany)  AS Company_ID,
       (SELECT TOP 1 CompanyName FROM MacOne_165d415d66034069b7b0171a6c242a6e.dbo.GenCompany)  AS Company_Name,
       (SELECT TOP 1 ID          FROM MacOne_165d415d66034069b7b0171a6c242a6e.dbo.GenBranch)   AS Branch_ID,
       (SELECT TOP 1 ID          FROM MacOne_165d415d66034069b7b0171a6c242a6e.dbo.GenTerminal) AS Terminal_ID,
       (SELECT COUNT(*) FROM MacOne_165d415d66034069b7b0171a6c242a6e.dbo.InvItem)              AS Items,
       (SELECT COUNT(*) FROM MacOne_165d415d66034069b7b0171a6c242a6e.dbo.SalInvoice)           AS Invoices,
       (SELECT COUNT(*) FROM MacOne_165d415d66034069b7b0171a6c242a6e.dbo.SalReturn)            AS Returns,
       (SELECT COUNT(*) FROM MacOne_165d415d66034069b7b0171a6c242a6e.dbo.SalWorkOrder)         AS Work_Orders,
       (SELECT COUNT(*) FROM MacOne_165d415d66034069b7b0171a6c242a6e.dbo.SalInvoiceReceiptPayment) AS Payments,
       (SELECT COUNT(*) FROM MacOne_165d415d66034069b7b0171a6c242a6e.dbo.SalReturnReceiptPayment)  AS Refund_Payments,
       (SELECT COUNT(*) FROM MacOne_165d415d66034069b7b0171a6c242a6e.dbo.SalWorkingDay)        AS Working_Days;

-- Test case: TC-009 New Sales; TC-032 Gross Margin; stock chain of the sale
-- Purpose  : G12: yesterday and today sales, payment, and Stock Out to store transaction chain in Demo Company.
-- Expected : Yesterday 0. Today one invoice 5.00 paid in Cash. One Stock Out with one line, linked, quantity -1.
-- Status   : Verified 22/11 20:29 (Run 79): yesterday 0, invoice 5.00, Cash 5.00, Stock Out 1 line, store qty -1, cost 10.00.
SELECT (SELECT COUNT(*) FROM MacOne_165d415d66034069b7b0171a6c242a6e.dbo.SalInvoice WHERE InvoiceDate >= '2026-11-21' AND InvoiceDate < '2026-11-22') AS Inv_21,
       (SELECT COUNT(*) FROM MacOne_165d415d66034069b7b0171a6c242a6e.dbo.SalReturn) AS Returns_All,
       I.InvoiceNumber, I.InvoiceDate, I.InvoiceTotalAmount AS Total, I.InvoiceBeforeTaxAmount AS Net, I.InvoiceTaxAmount AS VAT,
       (SELECT SUM(P.PaymentAmount) FROM MacOne_165d415d66034069b7b0171a6c242a6e.dbo.SalInvoiceReceiptPayment P JOIN MacOne_165d415d66034069b7b0171a6c242a6e.dbo.GenLkpPaymentMethod M ON M.ID = P.PaymentMethodID WHERE M.PaymentMethodName = 'Cash') AS Cash_Paid,
       (SELECT COUNT(*) FROM MacOne_165d415d66034069b7b0171a6c242a6e.dbo.InvStockOut O WHERE O.RefDocumentID = I.ID OR O.RefDocumentID IN (SELECT ID FROM MacOne_165d415d66034069b7b0171a6c242a6e.dbo.SalWorkOrder)) AS StockOut,
       (SELECT COUNT(*) FROM MacOne_165d415d66034069b7b0171a6c242a6e.dbo.InvStockOutItem L JOIN MacOne_165d415d66034069b7b0171a6c242a6e.dbo.InvStockOut O ON O.ID = L.StockOutID WHERE O.RefDocumentID = I.ID OR O.RefDocumentID IN (SELECT ID FROM MacOne_165d415d66034069b7b0171a6c242a6e.dbo.SalWorkOrder)) AS StockOut_Lines,
       (SELECT SUM(T.BaseItemQuantity) FROM MacOne_165d415d66034069b7b0171a6c242a6e.dbo.InvStoreTransaction T WHERE T.DocumentID = I.ID) AS Store_Qty,
       (SELECT SUM(T.BaseItemQuantity * T.ItemCost) FROM MacOne_165d415d66034069b7b0171a6c242a6e.dbo.InvStoreTransaction T WHERE T.DocumentID = I.ID) AS Store_Cost
FROM   MacOne_165d415d66034069b7b0171a6c242a6e.dbo.SalInvoice I;

-- =====================================================================
-- Section H: Run 80, full execution from scratch   |   2026-11-22   |   Build 1.2.498
-- QA - Company, branch Alshellah. Every query names its database.
-- =====================================================================

-- Test case: TC-005, 008, 013, 034, 037, 038, 039, 042, 043, 045, 077
-- Purpose  : H1: invoices and returns of each period shown on the screens, up to the capture time (22/11 21:04).
-- Expected : Sales = invoices minus returns. Same totals, net, VAT and counts as Overview and Sales.
-- Status   : Verified 22/11 (Run 80): all six periods match the screens.
SELECT Period.Period_Name,
       Inv.Inv_Count,
       Ret.Ret_Count,
       Inv.Total - Ret.Total     AS Sales_Incl_VAT,
       Inv.Net   - Ret.Net       AS Sales_Excl_VAT,
       Inv.VAT   - Ret.VAT       AS Output_VAT,
       Inv.Discount,
       Inv.Total                 AS Invoices_Total,
       Ret.Total                 AS Returns_Total
FROM  (VALUES (1, 'Daily 22/11',     '2026-11-22', '2026-11-22 21:04:30'),
              (2, 'Yesterday 21/11', '2026-11-21', '2026-11-22'),
              (3, 'Custom 18/11',    '2026-11-18', '2026-11-19'),
              (4, 'MTD from 01/11',  '2026-11-01', '2026-11-22 21:04:30'),
              (5, 'QTD from 01/10',  '2026-10-01', '2026-11-22 21:04:30'),
              (6, 'YTD from 01/01',  '2026-01-01', '2026-11-22 21:04:30')) AS Period (Sort_No, Period_Name, From_Date, Before_Date)
CROSS APPLY (SELECT COUNT(*)                                AS Inv_Count,
                    ISNULL(SUM(InvoiceTotalAmount), 0)      AS Total,
                    ISNULL(SUM(InvoiceBeforeTaxAmount), 0)  AS Net,
                    ISNULL(SUM(InvoiceTaxAmount), 0)        AS VAT,
                    ISNULL(SUM(InvoiceDiscountAmount), 0)   AS Discount
             FROM   SalInvoice
             WHERE  BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817'
               AND  InvoiceDate >= Period.From_Date
               AND  InvoiceDate <  Period.Before_Date) AS Inv
CROSS APPLY (SELECT COUNT(*)                                AS Ret_Count,
                    ISNULL(SUM(ReturnTotalAmount), 0)       AS Total,
                    ISNULL(SUM(ReturnBeforeTaxAmount), 0)   AS Net,
                    ISNULL(SUM(ReturnTaxAmount), 0)         AS VAT
             FROM   SalReturn
             WHERE  BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817'
               AND  ReturnDate >= Period.From_Date
               AND  ReturnDate <  Period.Before_Date) AS Ret
ORDER BY Period.Sort_No;

-- Test case: TC-017, 021, 023, 053, 054, 058, 061, 071
-- Purpose  : H2: today's Work Orders, payments per method, refunds and the open working day (screens of 22/11 21:14).
-- Expected : Same WO counts and customers, same amount per method, same opening date and cash as the screens.
-- Status   : Verified 22/11 21:17 (Run 80): all nine rows match the screens.
SELECT '1 Work Orders' AS Check_Name, Status.DocumentStatusName AS Detail,
       COUNT(*) AS Row_Count, NULL AS Amount, NULL AS Date_Time
FROM   SalWorkOrder AS WO
JOIN   GenLkpDocumentStatus AS Status ON Status.ID = WO.DocumentStatusID
WHERE  WO.BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND WO.WorkOrderDate >= '2026-11-22' AND WO.WorkOrderDate < '2026-11-22 21:15:00'
GROUP BY Status.DocumentStatusName
UNION ALL
SELECT '2 Customers served', 'Distinct customers', COUNT(DISTINCT CustomerID), NULL, NULL
FROM   SalWorkOrder
WHERE  BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND WorkOrderDate >= '2026-11-22' AND WorkOrderDate < '2026-11-22 21:15:00'
UNION ALL
SELECT '3 Received', Method.PaymentMethodName, COUNT(*), SUM(Payment.PaymentAmount), NULL
FROM   SalInvoiceReceiptPayment AS Payment
JOIN   SalInvoiceReceipt AS Receipt ON Receipt.ID = Payment.InvoiceReceiptID
JOIN   GenLkpPaymentMethod AS Method ON Method.ID = Payment.PaymentMethodID
WHERE  Receipt.BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND Receipt.InvoiceReceiptDate >= '2026-11-22' AND Receipt.InvoiceReceiptDate < '2026-11-22 21:15:00'
GROUP BY Method.PaymentMethodName
UNION ALL
SELECT '4 Refunded', 'All methods', COUNT(*), ISNULL(SUM(Payment.PaymentAmount), 0), NULL
FROM   SalReturnReceiptPayment AS Payment
JOIN   SalReturnReceipt AS Receipt ON Receipt.ID = Payment.ReturnReceiptID
WHERE  Receipt.BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND Receipt.ReturnReceiptDate >= '2026-11-22' AND Receipt.ReturnReceiptDate < '2026-11-22 21:15:00'
UNION ALL
SELECT '5 Open working day', 'Opening cash', 1, OpenBalanceCashAmount, OpenDate
FROM   SalWorkingDay
WHERE  BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND OpenDate >= '2026-11-22'
ORDER BY Check_Name, Detail;

-- Test case: TC-059, 086 (Cash tab QTD against Sales QTD)
-- Purpose  : H3: per month, invoices total against the money received and refunded.
-- Expected : Cash QTD 96,439.12 received equals the receipts. Shows where Sales QTD (103,964.34) differs from receipts.
-- Status   : Verified 22/11 21:20 (Run 80): Cash tab equals receipts. October invoices exceed receipts by 7,525.22 (question logged).
SELECT Period.Month_Name,
       (SELECT SUM(InvoiceTotalAmount)
        FROM   SalInvoice
        WHERE  BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817'
          AND  InvoiceDate >= Period.From_Date AND InvoiceDate < Period.Before_Date) AS Invoices_Total,
       (SELECT SUM(Payment.PaymentAmount)
        FROM   SalInvoiceReceiptPayment AS Payment
        JOIN   SalInvoiceReceipt AS Receipt ON Receipt.ID = Payment.InvoiceReceiptID
        WHERE  Receipt.BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817'
          AND  Receipt.InvoiceReceiptDate >= Period.From_Date AND Receipt.InvoiceReceiptDate < Period.Before_Date) AS Received,
       (SELECT SUM(Payment.PaymentAmount)
        FROM   SalReturnReceiptPayment AS Payment
        JOIN   SalReturnReceipt AS Receipt ON Receipt.ID = Payment.ReturnReceiptID
        WHERE  Receipt.BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817'
          AND  Receipt.ReturnReceiptDate >= Period.From_Date AND Receipt.ReturnReceiptDate < Period.Before_Date) AS Refunded
FROM  (VALUES ('October',        '2026-10-01', '2026-11-01'),
              ('November to 22', '2026-11-01', '2026-11-22 21:19:00'),
              ('QTD',            '2026-10-01', '2026-11-22 21:19:00')) AS Period (Month_Name, From_Date, Before_Date);

-- Test case: TC-026, 031, 032, 045, 047, 055, 083
-- Purpose  : H4: Work Orders of 18/11, documents of the empty day 25/11, items sold today and cost of goods sold today.
-- Expected : Same WO counts as the screen, 0 documents on 25/11, same items as Top Selling, Gross Profit = 1,010.87 - COGS.
-- Status   : Verified 22/11 (18/11: 2 and 4, 25/11: 0, same 4 items, COGS 143.00).
SELECT '1 WO 18/11' AS Check_Name, Status.DocumentStatusName AS Detail, CAST(COUNT(*) AS decimal(18, 2)) AS Quantity, NULL AS Amount
FROM   SalWorkOrder AS WO
JOIN   GenLkpDocumentStatus AS Status ON Status.ID = WO.DocumentStatusID
WHERE  WO.BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND WO.WorkOrderDate >= '2026-11-18' AND WO.WorkOrderDate < '2026-11-19'
GROUP BY Status.DocumentStatusName
UNION ALL
SELECT '2 Empty 25/11', 'Invoices', COUNT(*), SUM(InvoiceTotalAmount)
FROM   SalInvoice
WHERE  BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND InvoiceDate >= '2026-11-25' AND InvoiceDate < '2026-11-26'
UNION ALL
SELECT '2 Empty 25/11', 'Returns', COUNT(*), SUM(ReturnTotalAmount)
FROM   SalReturn
WHERE  BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND ReturnDate >= '2026-11-25' AND ReturnDate < '2026-11-26'
UNION ALL
SELECT '2 Empty 25/11', 'Work Orders', COUNT(*), NULL
FROM   SalWorkOrder
WHERE  BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND WorkOrderDate >= '2026-11-25' AND WorkOrderDate < '2026-11-26'
UNION ALL
SELECT '3 Sold today', Item.ItemName, SUM(Line.ItemQuantity), SUM(Line.ItemTotalAmount)
FROM   SalInvoiceItem AS Line
JOIN   SalInvoice AS Inv ON Inv.ID = Line.InvoiceID
JOIN   InvItem AS Item ON Item.ID = Line.ItemID
WHERE  Inv.BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND Inv.InvoiceDate >= '2026-11-22' AND Inv.InvoiceDate < '2026-11-22 21:30:00'
GROUP BY Item.ItemName
UNION ALL
SELECT '4 COGS today', 'Store quantity x cost', SUM(Trx.BaseItemQuantity), SUM(Trx.BaseItemQuantity * Trx.ItemCost)
FROM   InvStoreTransaction AS Trx
JOIN   SalInvoice AS Inv ON Inv.ID = Trx.DocumentID
WHERE  Inv.BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND Inv.InvoiceDate >= '2026-11-22' AND Inv.InvoiceDate < '2026-11-22 21:30:00'
ORDER BY Check_Name, Amount DESC;

-- Test case: TC-021, 029, 038, 087 (schema check before the Run 80 queries)
-- Purpose  : H5: metadata of the working day, financial year, stock adjustment and item tables, with the foreign keys of SalWorkingDay.
-- Expected : Column names and linked tables for the next queries (no assumed names).
-- Status   : Executed 22/11 (24 rows, long column lists cut in the grid, see H6).
SELECT TABLE_NAME AS Table_Name, STRING_AGG(CAST(COLUMN_NAME AS nvarchar(max)), ', ') AS Columns
FROM   INFORMATION_SCHEMA.COLUMNS
WHERE  TABLE_NAME IN ('SalWorkingDay', 'InvItem')
   OR  TABLE_NAME LIKE '%Fiscal%' OR TABLE_NAME LIKE '%Financial%' OR TABLE_NAME LIKE 'Inv%Adjust%'
GROUP BY TABLE_NAME
UNION ALL
SELECT 'FK SalWorkingDay: ' + FromCol.name, ToSchema.name + '.' + ToTable.name
FROM   sys.foreign_key_columns AS Link
JOIN   sys.tables  AS FromTable ON FromTable.object_id = Link.parent_object_id AND FromTable.name = 'SalWorkingDay'
JOIN   sys.columns AS FromCol   ON FromCol.object_id = Link.parent_object_id AND FromCol.column_id = Link.parent_column_id
JOIN   sys.tables  AS ToTable   ON ToTable.object_id = Link.referenced_object_id
JOIN   sys.schemas AS ToSchema  ON ToSchema.schema_id = ToTable.schema_id;

-- Test case: TC-021, 038, 087 (schema check before the Run 80 queries)
-- Purpose  : H6: only the columns for day number and opener, financial year start and inactive items.
-- Expected : One row per column, with the table it references when it has a foreign key.
-- Status   : Executed 22/11 (WorkingDayNumber, OpenSystemUserID to SecSystemUser, GenCompany.CompanyFiscalMonthID, no inactive column in InvItem).
SELECT Tbl.name AS Table_Name, Col.name AS Column_Name, RefTable.name AS References_Table
FROM   sys.tables AS Tbl
JOIN   sys.columns AS Col ON Col.object_id = Tbl.object_id
LEFT JOIN sys.foreign_key_columns AS Link ON Link.parent_object_id = Col.object_id AND Link.parent_column_id = Col.column_id
LEFT JOIN sys.tables AS RefTable ON RefTable.object_id = Link.referenced_object_id
WHERE (Tbl.name = 'SalWorkingDay' AND (Col.name LIKE '%Number%' OR Col.name LIKE '%User%' OR Col.name LIKE '%By%' OR RefTable.name LIKE '%User%'))
   OR (Tbl.name = 'InvItem' AND (Col.name LIKE '%Active%' OR Col.name LIKE '%Disable%'))
   OR (Col.name LIKE '%FiscalMonth%ID' AND Tbl.name NOT LIKE '%Language')
ORDER BY Table_Name, Column_Name;

-- Test case: TC-021, 038 (schema check before the Run 80 queries)
-- Purpose  : H7: name columns of the system user and fiscal month tables.
-- Expected : The column that holds the opener name and the fiscal month name.
-- Status   : Executed 22/11 (UserName, CompanyFiscalMonthName).
SELECT TABLE_NAME AS Table_Name, COLUMN_NAME AS Column_Name, DATA_TYPE AS Data_Type
FROM   INFORMATION_SCHEMA.COLUMNS
WHERE  (TABLE_NAME = 'SecSystemUser' AND COLUMN_NAME LIKE '%Name%')
   OR   TABLE_NAME = 'GenLkpCompanyFiscalMonth'
   OR  (TABLE_NAME = 'GenCompany' AND COLUMN_NAME = 'CompanyFiscalMonthID')
ORDER BY Table_Name, Column_Name;

-- Test case: TC-021, 038, 085
-- Purpose  : H8: open day number and opener, first month of the financial year, money received and refunded on the empty day 25/11.
-- Expected : TO_11000033 opened by m.alshellah, YTD starts in that month, 0 payments and 0 refunds on 25/11.
-- Status   : Verified 22/11 for day number and 0 payments. Opener UserName is M98 (see H9), fiscal month is NULL.
SELECT '1 Open day' AS Check_Name, CAST(WorkDay.WorkingDayNumber AS nvarchar(100)) AS Detail, CAST(Opener.UserName AS nvarchar(100)) AS Value
FROM   SalWorkingDay AS WorkDay
JOIN   SecSystemUser AS Opener ON Opener.ID = WorkDay.OpenSystemUserID
WHERE  WorkDay.BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND WorkDay.OpenDate >= '2026-11-22'
UNION ALL
SELECT '2 Financial year starts', CAST(Company.CompanyName AS nvarchar(100)), CAST(FirstMonth.CompanyFiscalMonthName AS nvarchar(100))
FROM   GenCompany AS Company
LEFT JOIN GenLkpCompanyFiscalMonth AS FirstMonth ON FirstMonth.ID = Company.CompanyFiscalMonthID
UNION ALL
SELECT '3 Empty 25/11', 'Receipts', CAST(COUNT(*) AS nvarchar(100))
FROM   SalInvoiceReceipt
WHERE  BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND InvoiceReceiptDate >= '2026-11-25' AND InvoiceReceiptDate < '2026-11-26'
UNION ALL
SELECT '3 Empty 25/11', 'Refund receipts', CAST(COUNT(*) AS nvarchar(100))
FROM   SalReturnReceipt
WHERE  BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND ReturnReceiptDate >= '2026-11-25' AND ReturnReceiptDate < '2026-11-26'
ORDER BY Check_Name, Detail;

-- Test case: TC-021, 038
-- Purpose  : H9: the opener's user name and full name, and the raw fiscal month value of the company.
-- Expected : One of the opener names is the one on the Cash Register card; the fiscal month shows whether a start is configured.
-- Status   : Verified 22/11 (FullName m.alshellah matches the card). Fiscal month is NULL, business question logged.
SELECT WorkDay.WorkingDayNumber AS Day_No, Opener.UserName AS User_Name, Opener.FullName AS Full_Name,
       (SELECT TOP 1 CompanyFiscalMonthID FROM GenCompany) AS Fiscal_Month_ID
FROM   SalWorkingDay AS WorkDay
JOIN   SecSystemUser AS Opener ON Opener.ID = WorkDay.OpenSystemUserID
WHERE  WorkDay.BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND WorkDay.OpenDate >= '2026-11-22';

-- Test case: TC-019, 020, 029, 062, 063, 064, 072
-- Purpose  : H10: inventory snapshot before the test transactions of 22/11 evening: distinct items and item-store rows per stock state, and value.
-- Expected : Screen of 21:43: All 363, In Stock 353, Low 1, Out of Stock 12, Negative 22, Stock Value 83,474.00.
-- Status   : Executed 22/11 21:4x. Matches only Low 1 and Negative 22. All 492, in stock 357, out 137, value 659,849.41: counting basis not confirmed.
WITH Balance AS (
    SELECT StoreID, ItemID, SUM(BaseItemQuantity) AS Qty, SUM(BaseItemQuantity * ItemCost) AS Stock_Value
    FROM   InvStoreTransaction
    WHERE  StoreID IN ('621d731d-a397-43a7-aa4d-6dc8be591db7', 'f833caab-dc19-43e6-8c0e-f36b80763596')
    GROUP BY StoreID, ItemID),
Pairs AS (
    SELECT StoreID, ItemID FROM Balance
    UNION
    SELECT StoreID, ItemID FROM InvStoreItem
    WHERE  StoreID IN ('621d731d-a397-43a7-aa4d-6dc8be591db7', 'f833caab-dc19-43e6-8c0e-f36b80763596')),
StockRows AS (
    SELECT Item.ID AS ItemID, ISNULL(Balance.Qty, 0) AS Qty, Balance.Stock_Value, Setup.ItemMinQuantity AS Min_Qty
    FROM   InvItem AS Item
    JOIN   GenLkpDocumentStatus AS Status ON Status.ID = Item.DocumentStatusID AND Status.DocumentStatusName = 'Submitted'
    LEFT JOIN Pairs   ON Pairs.ItemID = Item.ID
    LEFT JOIN Balance ON Balance.ItemID = Item.ID AND Balance.StoreID = Pairs.StoreID
    LEFT JOIN InvStoreItem AS Setup ON Setup.ItemID = Item.ID AND Setup.StoreID = Pairs.StoreID
    WHERE  Item.IsApplyToAllBranch = 1
       OR  EXISTS (SELECT 1 FROM InvItemBranch AS Link
                   WHERE Link.ItemID = Item.ID AND Link.BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817'))
SELECT '1 All' AS Stock_State, COUNT(DISTINCT ItemID) AS Distinct_Items, COUNT(*) AS Item_Store_Rows, SUM(Stock_Value) AS Qty_x_Cost FROM StockRows
UNION ALL
SELECT '2 In stock (qty > 0)', COUNT(DISTINCT ItemID), COUNT(*), SUM(Stock_Value) FROM StockRows WHERE Qty > 0
UNION ALL
SELECT '3 Low (0 < qty <= min)', COUNT(DISTINCT ItemID), COUNT(*), SUM(Stock_Value) FROM StockRows WHERE Qty > 0 AND Qty <= Min_Qty
UNION ALL
SELECT '4 Out of stock (qty = 0)', COUNT(DISTINCT ItemID), COUNT(*), SUM(Stock_Value) FROM StockRows WHERE Qty = 0
UNION ALL
SELECT '5 Negative (qty < 0)', COUNT(DISTINCT ItemID), COUNT(*), SUM(Stock_Value) FROM StockRows WHERE Qty < 0
ORDER BY Stock_State;

-- Test case: TC-005, 025, 027, 031, 068, 074, 079 (data T1) and stock chain
-- Purpose  : H11: invoice INV-TO_11000140 of WO-TO_11000190: totals, lines, payments, stock documents and store transactions.
-- Expected : 473.51 incl. VAT, discount, six lines, Cash 300.00 and Mada 173.51, stock out only for Sticker Item, linked to its document.
-- Status   : Verified 22/11 (473.51, six lines, 300.00 and 173.51, Stock Out TO_11000201 qty 1, cost 88.00).
WITH Src AS (
    SELECT ID, InvoiceTotalAmount FROM SalInvoice
    WHERE  BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND InvoiceNumber LIKE '%11000140'),
Docs AS (
    SELECT ID FROM Src
    UNION ALL
    SELECT ID FROM SalWorkOrder WHERE BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND WorkOrderNumber LIKE '%11000190')
SELECT '1 Invoice' AS Check_Name, 'Total incl. VAT' AS Detail, CAST(NULL AS decimal(18, 3)) AS Quantity, InvoiceTotalAmount AS Amount FROM Src
UNION ALL
SELECT '2 Line', Item.ItemName, Line.ItemQuantity, Line.ItemTotalAmount
FROM   SalInvoiceItem AS Line
JOIN   Src ON Src.ID = Line.InvoiceID
JOIN   InvItem AS Item ON Item.ID = Line.ItemID
UNION ALL
SELECT '3 Payment', Method.PaymentMethodName, NULL, Pay.PaymentAmount
FROM   SalInvoiceReceiptInvoice AS Link
JOIN   Src ON Src.ID = Link.InvoiceID
JOIN   SalInvoiceReceiptPayment AS Pay ON Pay.InvoiceReceiptID = Link.InvoiceReceiptID
JOIN   GenLkpPaymentMethod AS Method ON Method.ID = Pay.PaymentMethodID
UNION ALL
SELECT '4 Stock Out ' + CAST(StockOut.StockOutNumber AS nvarchar(50)),
       'Item lines: ' + CAST((SELECT COUNT(*) FROM InvStockOutItem AS OutLine WHERE OutLine.StockOutID = StockOut.ID) AS nvarchar(10)),
       (SELECT SUM(OutLine.BaseItemQuantity) FROM InvStockOutItem AS OutLine WHERE OutLine.StockOutID = StockOut.ID), NULL
FROM   InvStockOut AS StockOut
JOIN   Docs ON Docs.ID = StockOut.RefDocumentID
UNION ALL
SELECT '5 Store transaction (cost)', Item.ItemName, Trx.BaseItemQuantity, Trx.BaseItemQuantity * Trx.ItemCost
FROM   InvStoreTransaction AS Trx
JOIN   Docs ON Docs.ID = Trx.DocumentID
JOIN   InvItem AS Item ON Item.ID = Trx.ItemID
ORDER BY Check_Name, Detail;

-- Test case: TC-022, 023, 046, 074, 076 (data T2) and stock chain
-- Purpose  : H12: invoice INV-TO_11000141 of WO-TO_11000191: totals, line, payment, stock document and store transaction.
-- Expected : 210.00 incl. VAT, one Sticker Item line, Mada 210.00, one Stock Out of 1 linked to its document.
-- Status   : Verified 22/11 (210.00, Mada, Stock Out TO_11000202 qty 1, cost 88.00).
WITH Src AS (
    SELECT ID, InvoiceTotalAmount FROM SalInvoice
    WHERE  BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND InvoiceNumber LIKE '%11000141'),
Docs AS (
    SELECT ID FROM Src
    UNION ALL
    SELECT ID FROM SalWorkOrder WHERE BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND WorkOrderNumber LIKE '%11000191')
SELECT '1 Invoice' AS Check_Name, 'Total incl. VAT' AS Detail, CAST(NULL AS decimal(18, 3)) AS Quantity, InvoiceTotalAmount AS Amount FROM Src
UNION ALL
SELECT '2 Line', Item.ItemName, Line.ItemQuantity, Line.ItemTotalAmount
FROM   SalInvoiceItem AS Line
JOIN   Src ON Src.ID = Line.InvoiceID
JOIN   InvItem AS Item ON Item.ID = Line.ItemID
UNION ALL
SELECT '3 Payment', Method.PaymentMethodName, NULL, Pay.PaymentAmount
FROM   SalInvoiceReceiptInvoice AS Link
JOIN   Src ON Src.ID = Link.InvoiceID
JOIN   SalInvoiceReceiptPayment AS Pay ON Pay.InvoiceReceiptID = Link.InvoiceReceiptID
JOIN   GenLkpPaymentMethod AS Method ON Method.ID = Pay.PaymentMethodID
UNION ALL
SELECT '4 Stock Out ' + CAST(StockOut.StockOutNumber AS nvarchar(50)),
       'Item lines: ' + CAST((SELECT COUNT(*) FROM InvStockOutItem AS OutLine WHERE OutLine.StockOutID = StockOut.ID) AS nvarchar(10)),
       (SELECT SUM(OutLine.BaseItemQuantity) FROM InvStockOutItem AS OutLine WHERE OutLine.StockOutID = StockOut.ID), NULL
FROM   InvStockOut AS StockOut
JOIN   Docs ON Docs.ID = StockOut.RefDocumentID
UNION ALL
SELECT '5 Store transaction (cost)', Item.ItemName, Trx.BaseItemQuantity, Trx.BaseItemQuantity * Trx.ItemCost
FROM   InvStoreTransaction AS Trx
JOIN   Docs ON Docs.ID = Trx.DocumentID
JOIN   InvItem AS Item ON Item.ID = Trx.ItemID
ORDER BY Check_Name, Detail;

-- Test case: TC-005, 012, 016, 022, 027, 031, 034, 046, 068, 069, 074, 076, 077 (data T1 to T3) and stock chain of RTN-TO_11000020
-- Purpose  : H13: totals of 22/11 up to 21:59 after the return, money per method, the return's original invoice, stock in and COGS.
-- Expected : Sales 1,606.01, net 1,435.66, VAT 170.35, refunds 210.00 in Cash, stock +1 for INV-141, Gross Profit 1,204.66 = net - COGS.
-- Status   : Verified 22/11 (all values match, Stock In TO_11000040 qty 1, COGS 231.00).
WITH Inv AS (
    SELECT * FROM SalInvoice WHERE BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND InvoiceDate >= '2026-11-22' AND InvoiceDate < '2026-11-22 21:59:30'),
Ret AS (
    SELECT * FROM SalReturn WHERE BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND ReturnDate >= '2026-11-22' AND ReturnDate < '2026-11-22 21:59:30')
SELECT '1 Invoices' AS Check_Name, 'Count, total' AS Detail, CAST(COUNT(*) AS decimal(18, 2)) AS Quantity, SUM(InvoiceTotalAmount) AS Amount FROM Inv
UNION ALL SELECT '1 Invoices', 'Discount', NULL, SUM(InvoiceDiscountAmount) FROM Inv
UNION ALL SELECT '2 Return', CAST(Ret.ReturnNumber AS nvarchar(40)) + ' of ' + CAST(Orig.InvoiceNumber AS nvarchar(40)), NULL, Ret.ReturnTotalAmount
          FROM Ret JOIN SalInvoice AS Orig ON Orig.ID = Ret.InvoiceID
UNION ALL SELECT '3 Net day', 'Sales incl. VAT', NULL, (SELECT SUM(InvoiceTotalAmount) FROM Inv) - (SELECT SUM(ReturnTotalAmount) FROM Ret)
UNION ALL SELECT '3 Net day', 'Sales excl. VAT', NULL, (SELECT SUM(InvoiceBeforeTaxAmount) FROM Inv) - (SELECT SUM(ReturnBeforeTaxAmount) FROM Ret)
UNION ALL SELECT '3 Net day', 'Output VAT', NULL, (SELECT SUM(InvoiceTaxAmount) FROM Inv) - (SELECT SUM(ReturnTaxAmount) FROM Ret)
UNION ALL SELECT '4 Received', Method.PaymentMethodName, COUNT(*), SUM(Pay.PaymentAmount)
          FROM SalInvoiceReceiptPayment AS Pay
          JOIN SalInvoiceReceipt AS Receipt ON Receipt.ID = Pay.InvoiceReceiptID
          JOIN GenLkpPaymentMethod AS Method ON Method.ID = Pay.PaymentMethodID
          WHERE Receipt.BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND Receipt.InvoiceReceiptDate >= '2026-11-22' AND Receipt.InvoiceReceiptDate < '2026-11-22 21:59:30'
          GROUP BY Method.PaymentMethodName
UNION ALL SELECT '5 Refunded', Method.PaymentMethodName, COUNT(*), SUM(Pay.PaymentAmount)
          FROM SalReturnReceiptPayment AS Pay
          JOIN SalReturnReceipt AS Receipt ON Receipt.ID = Pay.ReturnReceiptID
          JOIN GenLkpPaymentMethod AS Method ON Method.ID = Pay.PaymentMethodID
          WHERE Receipt.BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND Receipt.ReturnReceiptDate >= '2026-11-22' AND Receipt.ReturnReceiptDate < '2026-11-22 21:59:30'
          GROUP BY Method.PaymentMethodName
UNION ALL SELECT '6 Stock In', CAST(StockIn.StockInNumber AS nvarchar(40)),
          (SELECT SUM(InLine.BaseItemQuantity) FROM InvStockInItem AS InLine WHERE InLine.StockInID = StockIn.ID), NULL
          FROM InvStockIn AS StockIn
          WHERE StockIn.RefDocumentID IN (SELECT ID FROM Ret UNION ALL SELECT InvoiceID FROM Ret)
UNION ALL SELECT '7 INV-141 and return', 'Net store movement', SUM(Trx.BaseItemQuantity), SUM(Trx.BaseItemQuantity * Trx.ItemCost)
          FROM InvStoreTransaction AS Trx
          WHERE Trx.DocumentID IN (SELECT ID FROM Ret UNION ALL SELECT InvoiceID FROM Ret)
UNION ALL SELECT '8 COGS day', 'Store quantity x cost', SUM(Trx.BaseItemQuantity), SUM(Trx.BaseItemQuantity * Trx.ItemCost)
          FROM InvStoreTransaction AS Trx
          WHERE Trx.DocumentID IN (SELECT ID FROM Inv UNION SELECT ID FROM Ret)
ORDER BY Check_Name, Detail;

-- Test case: TC-068, 079 (data T4) and stock chain
-- Purpose  : H14: every document of 22/11 up to 22:05 with lines, quantity and methods, the day net, and stock movement of INV-TO_11000142.
-- Expected : INV-142 one line of qty 2 paid Master 200.00 with no stock movement, day net 1,806.01.
-- Status   : Verified 22/11 (INV-142: 1 line, qty 2, Master, no movement. Day net 1,806.01).
WITH Inv AS (
    SELECT ID, InvoiceNumber, InvoiceTotalAmount FROM SalInvoice
    WHERE  BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND InvoiceDate >= '2026-11-22' AND InvoiceDate < '2026-11-22 22:05:30'),
Ret AS (
    SELECT ID, ReturnNumber, ReturnTotalAmount FROM SalReturn
    WHERE  BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND ReturnDate >= '2026-11-22' AND ReturnDate < '2026-11-22 22:05:30')
SELECT CAST(Inv.InvoiceNumber AS nvarchar(40)) AS Document_No,
       (SELECT COUNT(*) FROM SalInvoiceItem AS Line WHERE Line.InvoiceID = Inv.ID) AS Line_Count,
       (SELECT SUM(Line.ItemQuantity) FROM SalInvoiceItem AS Line WHERE Line.InvoiceID = Inv.ID) AS Total_Qty,
       (SELECT STRING_AGG(CAST(Method.PaymentMethodName AS nvarchar(50)), ' + ')
        FROM SalInvoiceReceiptInvoice AS Link
        JOIN SalInvoiceReceiptPayment AS Pay ON Pay.InvoiceReceiptID = Link.InvoiceReceiptID
        JOIN GenLkpPaymentMethod AS Method ON Method.ID = Pay.PaymentMethodID
        WHERE Link.InvoiceID = Inv.ID) AS Methods,
       Inv.InvoiceTotalAmount AS Amount,
       (SELECT SUM(Trx.BaseItemQuantity) FROM InvStoreTransaction AS Trx WHERE Trx.DocumentID = Inv.ID) AS Stock_Qty
FROM   Inv
UNION ALL
SELECT CAST(Ret.ReturnNumber AS nvarchar(40)), NULL, NULL, 'Return', -Ret.ReturnTotalAmount, NULL FROM Ret
UNION ALL
SELECT 'ZZ Day net', NULL, NULL, NULL, (SELECT SUM(InvoiceTotalAmount) FROM Inv) - (SELECT SUM(ReturnTotalAmount) FROM Ret), NULL
ORDER BY Document_No;

-- Test case: TC-051, 057, 081
-- Purpose  : H15: every Work Order of 22/11 up to 22:12 with status and amount, to compare with the WO info exports.
-- Expected : Nine rows: 1 New, 5 Submitted, 3 Cancelled, same numbers and amounts as the exported files.
-- Status   : Verified 22/11 (nine rows, same as the five exported files).
SELECT WO.WorkOrderNumber AS WO_No, WO.WorkOrderDate AS WO_Date, Status.DocumentStatusName AS WO_Status, WO.WorkOrderTotalAmount AS Amount
FROM   SalWorkOrder AS WO
JOIN   GenLkpDocumentStatus AS Status ON Status.ID = WO.DocumentStatusID
WHERE  WO.BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND WO.WorkOrderDate >= '2026-11-22' AND WO.WorkOrderDate < '2026-11-22 22:12:30'
ORDER BY WO.WorkOrderNumber DESC;

-- Test case: TC-066 (and stock effect of T1 to T3)
-- Purpose  : H16: items with 'Sticker' in the name that have stock rows in the branch stores, with quantity per store.
-- Expected : The rows of the 22:13 search: Oil Change Sticker Roll 50, Sticker Item 55 and -3.
-- Status   : Verified 22/11 (same three rows and quantities).
SELECT Item.ItemName AS Item_Name, Item.ItemNumber AS Item_No, Store.StoreName AS Store_Name, SUM(Trx.BaseItemQuantity) AS Stock_Qty
FROM   InvStoreTransaction AS Trx
JOIN   InvItem AS Item ON Item.ID = Trx.ItemID
JOIN   InvStore AS Store ON Store.ID = Trx.StoreID
WHERE  Trx.StoreID IN ('621d731d-a397-43a7-aa4d-6dc8be591db7', 'f833caab-dc19-43e6-8c0e-f36b80763596')
  AND (Item.ItemName LIKE '%Sticker%' OR Item.ItemNumber LIKE '%Sticker%')
GROUP BY Item.ItemName, Item.ItemNumber, Store.StoreName
ORDER BY Item_Name, Store_Name;

-- Test case: TC-056 (schema check)
-- Purpose  : H17: foreign keys of SalWorkOrder for customer, vehicle, bay and technician, with the name columns of those tables.
-- Expected : The tables and columns behind Customer, Plate Number, Bay Name and Tech on WO info.
-- Status   : Executed 22/11 (SalCustomer, AutVehicle, AutBay, SecSystemUser by foreign key).
SELECT FromCol.name AS WO_Column, ToTable.name AS References_Table,
       (SELECT STRING_AGG(CAST(NameCol.name AS nvarchar(max)), ', ')
        FROM sys.columns AS NameCol
        WHERE NameCol.object_id = ToTable.object_id AND (NameCol.name LIKE '%Name' OR NameCol.name LIKE '%Plate%' OR NameCol.name LIKE '%VIN%')) AS Name_Columns
FROM   sys.foreign_key_columns AS Link
JOIN   sys.tables  AS FromTable ON FromTable.object_id = Link.parent_object_id AND FromTable.name = 'SalWorkOrder'
JOIN   sys.columns AS FromCol   ON FromCol.object_id = Link.parent_object_id AND FromCol.column_id = Link.parent_column_id
JOIN   sys.tables  AS ToTable   ON ToTable.object_id = Link.referenced_object_id
WHERE  FromCol.name LIKE '%Customer%' OR FromCol.name LIKE '%Vehicle%' OR FromCol.name LIKE '%Bay%' OR FromCol.name LIKE '%User%' OR FromCol.name LIKE '%Tech%' OR FromCol.name LIKE '%Employee%'
ORDER BY WO_Column;

-- Test case: TC-056
-- Purpose  : H18: customer, plate, bay, technician, VIN, amount and status behind each WO info row of 22/11 up to 22:12.
-- Expected : Same values as the nine rows of WO info; VIN 1GNSKRKD5NR245817 only on WO-TO_11000189.
-- Status   : Verified 22/11 (nine rows, every column matches).
SELECT WO.WorkOrderNumber AS WO_No, Cust.CustomerName AS Customer, Car.VehiclePlate AS Plate, Bay.BayName AS Bay,
       Tech.FullName AS Technician, Car.VehicleVin AS VIN, WO.WorkOrderTotalAmount AS Amount, Status.DocumentStatusName AS WO_Status
FROM   SalWorkOrder AS WO
JOIN   GenLkpDocumentStatus AS Status ON Status.ID = WO.DocumentStatusID
LEFT JOIN SalCustomer   AS Cust ON Cust.ID = WO.CustomerID
LEFT JOIN AutVehicle    AS Car  ON Car.ID  = WO.VehicleID
LEFT JOIN AutBay        AS Bay  ON Bay.ID  = WO.BayID
LEFT JOIN SecSystemUser AS Tech ON Tech.ID = WO.SystemUserID
WHERE  WO.BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND WO.WorkOrderDate >= '2026-11-22' AND WO.WorkOrderDate < '2026-11-22 22:12:30'
ORDER BY WO.WorkOrderNumber DESC;

-- Test case: TC-065
-- Purpose  : H19: name, number, store, quantity, min and max behind the Inventory rows captured at 21:43 (first rows and Low Stock row).
-- Expected : Front Brake Rotors 300 and 0 (10, 100), 97 and 200 (5, 100), Air Filter 041 96 and 4, Tire - Item Branch 2: 4 (10, 100).
-- Status   : Verified 22/11 (every compared value matches).
SELECT Item.ItemName AS Item_Name, Item.ItemNumber AS Item_No, Store.StoreName AS Store_Name,
       (SELECT SUM(Trx.BaseItemQuantity) FROM InvStoreTransaction AS Trx WHERE Trx.ItemID = Item.ID AND Trx.StoreID = Store.ID) AS Stock_Qty,
       Setup.ItemMinQuantity AS Min_Qty, Setup.ItemMaxQuantity AS Max_Qty
FROM   InvItem AS Item
CROSS JOIN InvStore AS Store
LEFT JOIN InvStoreItem AS Setup ON Setup.ItemID = Item.ID AND Setup.StoreID = Store.ID
WHERE  Item.ItemNumber IN ('45251-T2G-A00YMC', '45288851-T2G-A00YMC', 'NEW-ITEM-0041', 'TO_1000001')
  AND  Store.ID IN ('621d731d-a397-43a7-aa4d-6dc8be591db7', 'f833caab-dc19-43e6-8c0e-f36b80763596')
ORDER BY Item_Name, Store_Name;

-- Test case: TC-084 (data T5) and stock chain
-- Purpose  : H20: WO-TO_11000193 after Complete, its invoice and payment, WO counts of the day and any stock movement.
-- Expected : WO Submitted 30.00, INV-TO_11000143 30.00 Mada, counts 1 New, 6 Submitted, 3 Cancelled, no stock movement (service).
-- Status   : Verified 22/11 (all values match).
SELECT '1 Work Order' AS Check_Name, CAST(WO.WorkOrderNumber AS nvarchar(40)) + ' ' + Status.DocumentStatusName AS Detail, WO.WorkOrderTotalAmount AS Amount
FROM   SalWorkOrder AS WO JOIN GenLkpDocumentStatus AS Status ON Status.ID = WO.DocumentStatusID
WHERE  WO.BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND WO.WorkOrderNumber LIKE '%11000193'
UNION ALL
SELECT '2 Invoice', CAST(Inv.InvoiceNumber AS nvarchar(40)) + ' ' + Method.PaymentMethodName, Pay.PaymentAmount
FROM   SalInvoice AS Inv
JOIN   SalInvoiceReceiptInvoice AS Link ON Link.InvoiceID = Inv.ID
JOIN   SalInvoiceReceiptPayment AS Pay ON Pay.InvoiceReceiptID = Link.InvoiceReceiptID
JOIN   GenLkpPaymentMethod AS Method ON Method.ID = Pay.PaymentMethodID
WHERE  Inv.BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND Inv.InvoiceNumber LIKE '%11000143'
UNION ALL
SELECT '3 WO count today', Status.DocumentStatusName, COUNT(*)
FROM   SalWorkOrder AS WO JOIN GenLkpDocumentStatus AS Status ON Status.ID = WO.DocumentStatusID
WHERE  WO.BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND WO.WorkOrderDate >= '2026-11-22' AND WO.WorkOrderDate < '2026-11-22 22:23:30'
GROUP BY Status.DocumentStatusName
UNION ALL
SELECT '4 Store transactions', 'Rows for INV-143', COUNT(*)
FROM   InvStoreTransaction AS Trx
WHERE  Trx.DocumentID IN (SELECT Inv.ID FROM SalInvoice AS Inv WHERE Inv.BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND Inv.InvoiceNumber LIKE '%11000143')
ORDER BY Check_Name, Detail;

-- Test case: TC-035, 036 (schema check)
-- Purpose  : H21: amount, date, branch and number columns of the purchase invoice and purchase return tables.
-- Expected : The columns needed to prove Input VAT.
-- Status   : Executed 22/11 (17 columns).
SELECT TABLE_NAME AS Table_Name, COLUMN_NAME AS Column_Name
FROM   INFORMATION_SCHEMA.COLUMNS
WHERE  TABLE_NAME IN ('ProInvoice', 'ProReturn')
  AND (COLUMN_NAME LIKE '%Amount%' OR COLUMN_NAME LIKE '%Date' OR COLUMN_NAME LIKE '%Number' OR COLUMN_NAME = 'BranchID')
ORDER BY Table_Name, Column_Name;

-- Test case: TC-035, 036 (data T6) and stock chain
-- Purpose  : H22: purchase PR-TO_11000004, Input and Output VAT of 22/11 up to 22:27, purchase returns, stock in of the purchase.
-- Expected : Purchase tax 30.00, 0 purchase returns, Output 200.35, so Net VAT Payable 170.35. Stock in 2 linked to the purchase.
-- Status   : Verified 22/11 (30.00, 200.35, Stock In TO_11000041: 4 base units = 2 Each x packing 2, see H23).
WITH Pur AS (
    SELECT ID, InvoiceNumber, InvoiceTotalAmount, InvoiceTaxAmount FROM ProInvoice
    WHERE  BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND InvoiceDate >= '2026-11-22' AND InvoiceDate < '2026-11-22 22:27:30')
SELECT '1 Purchase' AS Check_Name, CAST(InvoiceNumber AS nvarchar(40)) AS Detail, CAST(NULL AS decimal(18, 3)) AS Quantity, InvoiceTotalAmount AS Amount FROM Pur
UNION ALL SELECT '2 Input VAT', 'Purchase tax', NULL, SUM(InvoiceTaxAmount) FROM Pur
UNION ALL SELECT '2 Input VAT', 'Purchase returns (count)', COUNT(*), NULL FROM ProReturn WHERE BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND ReturnDate >= '2026-11-22' AND ReturnDate < '2026-11-22 22:27:30'
UNION ALL SELECT '3 Output VAT', 'Invoices minus returns', NULL,
          (SELECT SUM(InvoiceTaxAmount) FROM SalInvoice WHERE BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND InvoiceDate >= '2026-11-22' AND InvoiceDate < '2026-11-22 22:27:30')
        - (SELECT SUM(ReturnTaxAmount) FROM SalReturn WHERE BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND ReturnDate >= '2026-11-22' AND ReturnDate < '2026-11-22 22:27:30')
UNION ALL SELECT '4 Stock In', CAST(StockIn.StockInNumber AS nvarchar(40)),
          (SELECT SUM(InLine.BaseItemQuantity) FROM InvStockInItem AS InLine WHERE InLine.StockInID = StockIn.ID), NULL
          FROM InvStockIn AS StockIn WHERE StockIn.RefDocumentID IN (SELECT ID FROM Pur)
UNION ALL SELECT '5 Store transaction (cost)', 'Purchase', SUM(Trx.BaseItemQuantity), SUM(Trx.BaseItemQuantity * Trx.ItemCost)
          FROM InvStoreTransaction AS Trx WHERE Trx.DocumentID IN (SELECT ID FROM Pur)
ORDER BY Check_Name, Detail;

-- Test case: TC-035 (stock chain of data T6)
-- Purpose  : H23: units and packing size of Air Filter 041, to explain Stock In 4 for a purchase of 2 Each.
-- Expected : Packing size 2 for the purchased unit, so 2 Each = 4 base units.
-- Status   : Verified 22/11 (default unit packing size 2).
SELECT Unit.PackingSize AS Packing_Size, Unit.IsDefault AS Is_Default_Unit
FROM   InvItem AS Item
JOIN   InvItemUnit AS Unit ON Unit.ItemID = Item.ID
WHERE  Item.ItemNumber = 'NEW-ITEM-0041';

-- Test case: TC-035 (data T7) and stock chain
-- Purpose  : H24: purchase returns saved on 22/11, their tax, stock out, and Input VAT after them.
-- Expected : One return 115.00 with tax 15.00, stock out of 2 base units, Input VAT 30.00 - 15.00 = 15.00.
-- Status   : Verified 22/11 (115.00, tax 15.00, Input VAT 15.00, stock -2 base).
WITH Ret AS (
    SELECT ID, ReturnNumber, ReturnTotalAmount, ReturnTaxAmount FROM ProReturn
    WHERE  BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND ReturnDate >= '2026-11-22' AND ReturnDate < '2026-11-23')
SELECT '1 Purchase return' AS Check_Name, CAST(ReturnNumber AS nvarchar(40)) AS Detail, CAST(NULL AS decimal(18, 3)) AS Quantity, ReturnTotalAmount AS Amount FROM Ret
UNION ALL SELECT '2 Return count and tax', 'All of 22/11', COUNT(*), SUM(ReturnTaxAmount) FROM Ret
UNION ALL SELECT '3 Input VAT', 'Purchase tax - return tax', NULL,
          (SELECT SUM(InvoiceTaxAmount) FROM ProInvoice WHERE BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND InvoiceDate >= '2026-11-22' AND InvoiceDate < '2026-11-23')
        - ISNULL((SELECT SUM(ReturnTaxAmount) FROM Ret), 0)
UNION ALL SELECT '4 Stock Out', CAST(StockOut.StockOutNumber AS nvarchar(40)),
          (SELECT SUM(OutLine.BaseItemQuantity) FROM InvStockOutItem AS OutLine WHERE OutLine.StockOutID = StockOut.ID), NULL
          FROM InvStockOut AS StockOut WHERE StockOut.RefDocumentID IN (SELECT ID FROM Ret)
UNION ALL SELECT '5 Store transaction (cost)', 'Purchase return', SUM(Trx.BaseItemQuantity), SUM(Trx.BaseItemQuantity * Trx.ItemCost)
          FROM InvStoreTransaction AS Trx WHERE Trx.DocumentID IN (SELECT ID FROM Ret)
ORDER BY Check_Name, Detail;

-- Test case: TC-035 (stock chain of data T7)
-- Purpose  : H25: every Stock Out header numbered TO_11000205, with its date, source and line count.
-- Expected : One Stock Out header for the purchase return.
-- Status   : Verified 22/11: MISMATCH, two headers with the same number and source, one without lines (bug draft).
SELECT StockOut.ID AS Stock_Out_ID, StockOut.StockOutNumber AS Stock_Out_No, StockOut.StockOutDate AS Stock_Out_Date, StockOut.RefDocumentID AS Source_ID,
       (SELECT COUNT(*) FROM InvStockOutItem AS OutLine WHERE OutLine.StockOutID = StockOut.ID) AS Item_Lines
FROM   InvStockOut AS StockOut
WHERE  StockOut.BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND StockOut.StockOutNumber LIKE '%11000205';

-- Test case: TC-003, 004, 028, 087
-- Purpose  : H26: payment methods of the branch and not of the branch, inactive item Air Filter 039, documents of the other branches today, user count.
-- Expected : Chart shows only the branch methods. Air Filter 039 is Cancelled with stock. Other branches' documents are not in Alshellah figures.
-- Status   : Verified 22/11 (five methods, 0 others, Cancelled with 50, other branches 675.00 outside 1,836.01).
SELECT '1 Methods of Alshellah' AS Check_Name, STRING_AGG(CAST(Method.PaymentMethodName AS nvarchar(max)), ', ') AS Detail, CAST(COUNT(*) AS decimal(18, 2)) AS Value
FROM   GenBranchPaymentMethod AS Link
JOIN   GenLkpPaymentMethod AS Method ON Method.ID = Link.PaymentMethodID
WHERE  Link.BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817'
UNION ALL
SELECT '2 Methods not of Alshellah', STRING_AGG(CAST(Method.PaymentMethodName AS nvarchar(max)), ', '), COUNT(*)
FROM   GenLkpPaymentMethod AS Method
WHERE  NOT EXISTS (SELECT 1 FROM GenBranchPaymentMethod AS Link WHERE Link.BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND Link.PaymentMethodID = Method.ID)
UNION ALL
SELECT '3 Air Filter 039 (qty in branch stores)', CAST(Status.DocumentStatusName AS nvarchar(max)),
       (SELECT SUM(Trx.BaseItemQuantity) FROM InvStoreTransaction AS Trx
        WHERE Trx.ItemID = Item.ID AND Trx.StoreID IN ('621d731d-a397-43a7-aa4d-6dc8be591db7', 'f833caab-dc19-43e6-8c0e-f36b80763596'))
FROM   InvItem AS Item
JOIN   GenLkpDocumentStatus AS Status ON Status.ID = Item.DocumentStatusID
WHERE  Item.ItemNumber = 'NEW-ITEM-0039'
UNION ALL
SELECT '4 Other branches today', 'Invoices (count)', COUNT(*) FROM SalInvoice WHERE BranchID <> 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND InvoiceDate >= '2026-11-22' AND InvoiceDate < '2026-11-23'
UNION ALL
SELECT '4 Other branches today', 'Invoices (total)', SUM(InvoiceTotalAmount) FROM SalInvoice WHERE BranchID <> 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND InvoiceDate >= '2026-11-22' AND InvoiceDate < '2026-11-23'
UNION ALL
SELECT '4 Other branches today', 'Work Orders (count)', COUNT(*) FROM SalWorkOrder WHERE BranchID <> 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND WorkOrderDate >= '2026-11-22' AND WorkOrderDate < '2026-11-23'
UNION ALL
SELECT '5 Alshellah today', 'Invoices minus returns', (SELECT SUM(InvoiceTotalAmount) FROM SalInvoice WHERE BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND InvoiceDate >= '2026-11-22' AND InvoiceDate < '2026-11-22 22:39:00')
       - (SELECT SUM(ReturnTotalAmount) FROM SalReturn WHERE BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND ReturnDate >= '2026-11-22' AND ReturnDate < '2026-11-22 22:39:00')
UNION ALL
SELECT '6 System users', 'All users of the company', COUNT(*) FROM SecSystemUser
ORDER BY Check_Name, Detail;

-- Test case: TC-028 (data T8) and stock chain
-- Purpose  : H27: payment rows of INV-TO_11000144, received and refunded per method today, stock rows of the invoice.
-- Expected : Only Visa 30.00 on INV-144 (no cancelled Cash 10.00). Cash 740.00 - 210.00 = 530.00 and Visa 210.00 as on the chart. No stock row (service).
-- Status   : Verified 22/11 (Visa 30.00 only, all methods match the chart, 0 stock rows).
SELECT '1 INV-144 payment' AS Check_Name, CAST(Method.PaymentMethodName AS nvarchar(60)) AS Detail, Pay.PaymentAmount AS Amount
FROM   SalInvoice AS Inv
JOIN   SalInvoiceReceiptInvoice AS Link ON Link.InvoiceID = Inv.ID
JOIN   SalInvoiceReceiptPayment AS Pay ON Pay.InvoiceReceiptID = Link.InvoiceReceiptID
JOIN   GenLkpPaymentMethod AS Method ON Method.ID = Pay.PaymentMethodID
WHERE  Inv.BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND Inv.InvoiceNumber LIKE '%11000144'
UNION ALL
SELECT '2 Received today', CAST(Method.PaymentMethodName AS nvarchar(60)), SUM(Pay.PaymentAmount)
FROM   SalInvoiceReceiptPayment AS Pay
JOIN   SalInvoiceReceipt AS Receipt ON Receipt.ID = Pay.InvoiceReceiptID
JOIN   GenLkpPaymentMethod AS Method ON Method.ID = Pay.PaymentMethodID
WHERE  Receipt.BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND Receipt.InvoiceReceiptDate >= '2026-11-22' AND Receipt.InvoiceReceiptDate < '2026-11-22 22:48:00'
GROUP BY Method.PaymentMethodName
UNION ALL
SELECT '3 Refunded today', 'All methods', SUM(Pay.PaymentAmount)
FROM   SalReturnReceiptPayment AS Pay
JOIN   SalReturnReceipt AS Receipt ON Receipt.ID = Pay.ReturnReceiptID
WHERE  Receipt.BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND Receipt.ReturnReceiptDate >= '2026-11-22' AND Receipt.ReturnReceiptDate < '2026-11-22 22:48:00'
UNION ALL
SELECT '4 Store transactions', 'Rows of INV-144', COUNT(*)
FROM   InvStoreTransaction AS Trx
WHERE  Trx.DocumentID IN (SELECT Inv.ID FROM SalInvoice AS Inv WHERE Inv.BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND Inv.InvoiceNumber LIKE '%11000144')
ORDER BY Check_Name, Detail;

-- Test case: TC-063 (data T9, before Submit)
-- Purpose  : H28: the existing stock adjustments numbered 11000005 and 11000006 before the new adjustment is submitted.
-- Expected : One existing TO_11000005 of 13/11. Its ID and date must stay the same after Submit.
-- Status   : Executed 22/11 (one TO_11000005 of 13/11 before Submit).
SELECT ID AS Adjustment_ID, AdjustmentNumber AS Adjustment_No, AdjustmentDate AS Adjustment_Date
FROM   InvStockAdjustment
WHERE  AdjustmentNumber LIKE '%11000005' OR AdjustmentNumber LIKE '%11000006' OR AdjustmentDate >= '2026-11-22'
ORDER BY AdjustmentDate;

-- Test case: TC-063 (data T9, safety check)
-- Purpose  : H29: stock footprint of the existing TO_11000005 of 13/11 and Tire - Item balance per branch store, before Submit.
-- Expected : Tire Branch-2 = 4. The 13/11 footprint must be identical after Submit.
-- Status   : Executed 22/11 (old footprint 2 rows, 14 units, one Stock In; Tire Branch-2 = 4).
SELECT 'Old adjustment transactions' AS Check_Name, CAST(COUNT(*) AS varchar(50)) AS Detail, SUM(Trx.BaseItemQuantity) AS Quantity
FROM   InvStoreTransaction AS Trx
WHERE  Trx.DocumentID = '68F90B7B-A0EC-4A4A-9011-22A8F2282CAD'
   OR  Trx.DocumentID IN (SELECT ID FROM InvStockIn WHERE RefDocumentID = '68F90B7B-A0EC-4A4A-9011-22A8F2282CAD')
   OR  Trx.DocumentID IN (SELECT ID FROM InvStockOut WHERE RefDocumentID = '68F90B7B-A0EC-4A4A-9011-22A8F2282CAD')
UNION ALL
SELECT 'Old adjustment Stock In headers', CAST(COUNT(*) AS varchar(50)), NULL FROM InvStockIn WHERE RefDocumentID = '68F90B7B-A0EC-4A4A-9011-22A8F2282CAD'
UNION ALL
SELECT 'Old adjustment Stock Out headers', CAST(COUNT(*) AS varchar(50)), NULL FROM InvStockOut WHERE RefDocumentID = '68F90B7B-A0EC-4A4A-9011-22A8F2282CAD'
UNION ALL
SELECT 'Tire - Item balance', CAST(Trx.StoreID AS varchar(50)), SUM(Trx.BaseItemQuantity)
FROM   InvStoreTransaction AS Trx
JOIN   InvItem AS Item ON Item.ID = Trx.ItemID
WHERE  Item.ItemNumber = 'TO_1000001' AND Trx.StoreID IN ('621d731d-a397-43a7-aa4d-6dc8be591db7', 'f833caab-dc19-43e6-8c0e-f36b80763596')
GROUP BY Trx.StoreID;

-- Test case: TC-063, TC-030 (data T9, after Submit)
-- Purpose  : H30: every adjustment numbered TO_11000005, its Stock In, its store movement, and the Tire - Item balance after T9.
-- Expected : T9 +6 at cost 55 (330.00), Tire Branch-2 = 10, 13/11 footprint still 14. One number should mean one document.
-- Status   : Verified 22/11 (+6, 330.00, balance 10, old document unchanged). FINDING: two documents share one number (bug draft e-20261122-022).
SELECT '1 Adjustment' AS Check_Name, CAST(Adj.ID AS varchar(50)) AS Document_ID, CONVERT(varchar(19), Adj.AdjustmentDate, 120) AS Detail,
       (SELECT SUM(Trx.BaseItemQuantity) FROM InvStoreTransaction AS Trx
        WHERE Trx.DocumentID = Adj.ID OR Trx.DocumentID IN (SELECT ID FROM InvStockIn WHERE RefDocumentID = Adj.ID)) AS Quantity,
       (SELECT SUM(Trx.BaseItemQuantity * Trx.ItemCost) FROM InvStoreTransaction AS Trx
        WHERE Trx.DocumentID = Adj.ID OR Trx.DocumentID IN (SELECT ID FROM InvStockIn WHERE RefDocumentID = Adj.ID)) AS Cost_Value
FROM   InvStockAdjustment AS Adj
WHERE  Adj.AdjustmentNumber LIKE '%TO_11000005'
UNION ALL
SELECT '2 Stock In', CAST(StockIn.RefDocumentID AS varchar(50)), CAST(StockIn.StockInNumber AS varchar(50)),
       (SELECT SUM(InLine.BaseItemQuantity) FROM InvStockInItem AS InLine WHERE InLine.StockInID = StockIn.ID), NULL
FROM   InvStockIn AS StockIn
WHERE  StockIn.RefDocumentID IN (SELECT ID FROM InvStockAdjustment WHERE AdjustmentNumber LIKE '%TO_11000005')
UNION ALL
SELECT '3 Tire - Item balance', CAST(Trx.StoreID AS varchar(50)), 'Branch store', SUM(Trx.BaseItemQuantity), NULL
FROM   InvStoreTransaction AS Trx
JOIN   InvItem AS Item ON Item.ID = Trx.ItemID
WHERE  Item.ItemNumber = 'TO_1000001' AND Trx.StoreID IN ('621d731d-a397-43a7-aa4d-6dc8be591db7', 'f833caab-dc19-43e6-8c0e-f36b80763596')
GROUP BY Trx.StoreID
ORDER BY Check_Name, Detail;

-- Test case: TC-067 (Case B), TC-033, TC-073 (Case B), TC-071 (start state)
-- Purpose  : H31: branch Alshellah on 23/11 before any sale: documents of today, sales of yesterday, working days, and WO-TO_11000189.
-- Expected : Today 0 invoices, 0 returns, 0 Work Orders. Yesterday invoices minus returns 1,866.01. WO-189 created 22/11 and still New.
-- Status   : Verified 23/11 08:33 (0, 0, 0; yesterday 2,076.01 - 210.00 = 1,866.01; days of 21/11 and 22/11 both still open; WO-189 New, 22/11 21:13).
SELECT '1 Today' AS Check_Name, 'Invoices' AS Detail, CAST(COUNT(*) AS decimal(18,2)) AS Value, NULL AS Extra
FROM   SalInvoice WHERE BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND InvoiceDate >= '2026-11-23'
UNION ALL
SELECT '1 Today', 'Returns', COUNT(*), NULL FROM SalReturn WHERE BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND ReturnDate >= '2026-11-23'
UNION ALL
SELECT '1 Today', 'Work Orders', COUNT(*), NULL FROM SalWorkOrder WHERE BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND WorkOrderDate >= '2026-11-23'
UNION ALL
SELECT '2 Yesterday', 'Invoices total', (SELECT SUM(InvoiceTotalAmount) FROM SalInvoice WHERE BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND InvoiceDate >= '2026-11-22' AND InvoiceDate < '2026-11-23'), NULL
UNION ALL
SELECT '2 Yesterday', 'Returns total', (SELECT SUM(ReturnTotalAmount) FROM SalReturn WHERE BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND ReturnDate >= '2026-11-22' AND ReturnDate < '2026-11-23'), NULL
UNION ALL
SELECT '3 Working day', CONVERT(varchar(19), WorkDay.OpenDate, 120), WorkDay.OpenBalanceCashAmount, CASE WHEN WorkDay.IsClosed = 1 THEN 'Closed' ELSE 'Open' END
FROM   SalWorkingDay AS WorkDay WHERE WorkDay.BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND WorkDay.OpenDate >= '2026-11-21'
UNION ALL
SELECT '4 WO-189', CONVERT(varchar(19), WO.WorkOrderDate, 120), WO.WorkOrderTotalAmount, Status.DocumentStatusName
FROM   SalWorkOrder AS WO
JOIN   GenLkpDocumentStatus AS Status ON Status.ID = WO.DocumentStatusID
WHERE  WO.WorkOrderNumber LIKE '%11000189'
ORDER BY Check_Name, Detail;

-- Test case: TC-082, TC-075 (start), TC-069 (earlier-day return)
-- Purpose  : H32: RTN-TO_11000021 of INV-TO_11000143, refund payment, stock documents and movement, today's sales and returns, opening cash of today.
-- Expected : One return today of 30.00 refunded in Cash, 0 invoices today, opening cash 200.00, expected cash 200 - 30 = 170.00, no stock movement for a service.
-- Status   : Verified 23/11 08:40 (30.00 Cash, 0 invoices, 1 return, day 200.00 open). FINDING: Stock In TO_11000043 +1 for a service item (draft e-20261120-007).
WITH Ret AS (SELECT ID, InvoiceID FROM SalReturn WHERE ReturnNumber LIKE '%11000021' AND BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817')
SELECT '1 Return' AS Check_Name, Doc.ReturnNumber AS Detail, Doc.ReturnTotalAmount AS Amount, CONVERT(varchar(19), Doc.ReturnDate, 120) AS Extra
FROM   SalReturn AS Doc JOIN Ret ON Ret.ID = Doc.ID
UNION ALL
SELECT '2 Refund payment', Method.PaymentMethodName, Pay.PaymentAmount, NULL
FROM   SalReturnReceiptPayment AS Pay
JOIN   SalReturnReceipt AS Receipt ON Receipt.ID = Pay.ReturnReceiptID
JOIN   GenLkpPaymentMethod AS Method ON Method.ID = Pay.PaymentMethodID
WHERE  Receipt.BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND Receipt.ReturnReceiptDate >= '2026-11-23'
UNION ALL
SELECT '3 Today', 'Invoices', COUNT(*), NULL FROM SalInvoice WHERE BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND InvoiceDate >= '2026-11-23'
UNION ALL
SELECT '3 Today', 'Returns', COUNT(*), CAST(SUM(ReturnTotalAmount) AS varchar(30)) FROM SalReturn WHERE BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND ReturnDate >= '2026-11-23'
UNION ALL
SELECT '4 Working day', CONVERT(varchar(19), WorkDay.OpenDate, 120), WorkDay.OpenBalanceCashAmount, CASE WHEN WorkDay.IsClosed = 1 THEN 'Closed' ELSE 'Open' END
FROM   SalWorkingDay AS WorkDay WHERE WorkDay.BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND WorkDay.OpenDate >= '2026-11-23'
UNION ALL
SELECT '5 Stock In', CAST(StockIn.StockInNumber AS varchar(50)),
       (SELECT SUM(InLine.BaseItemQuantity) FROM InvStockInItem AS InLine WHERE InLine.StockInID = StockIn.ID), NULL
FROM   InvStockIn AS StockIn WHERE StockIn.RefDocumentID IN (SELECT ID FROM Ret UNION ALL SELECT InvoiceID FROM Ret)
UNION ALL
SELECT '6 Store movement', 'Return and invoice', SUM(Trx.BaseItemQuantity), CAST(COUNT(*) AS varchar(10)) + ' rows'
FROM   InvStoreTransaction AS Trx WHERE Trx.DocumentID IN (SELECT ID FROM Ret UNION ALL SELECT InvoiceID FROM Ret)
ORDER BY Check_Name, Detail;

-- Test case: TC-046, TC-069, TC-079
-- Purpose  : H33: invoices and returns of 22/11 and 23/11 by document date, with discount, status, original invoice date and refund methods; returns not submitted.
-- Expected : 22/11 returns 210.00 only; 23/11 returns 30.00 (invoice of 22/11) and 100.00 (invoice of 23/11), both Cash; return rate base = invoices + discounts.
-- Status   : Executed 23/11 08:50, FAILED (Msg 402: varchar + uniqueidentifier in part 6), no rows. Replaced by H34.
SELECT '1 Invoices' AS Check_Name, CONVERT(varchar(10), Inv.InvoiceDate, 120) AS Day, COUNT(*) AS Docs,
       SUM(Inv.InvoiceTotalAmount) AS Total_Amount, SUM(Inv.InvoiceDiscountAmount) AS Discount, NULL AS Extra
FROM   SalInvoice AS Inv
WHERE  Inv.BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND Inv.InvoiceDate >= '2026-11-22' AND Inv.DocumentStatusID = 2
GROUP BY CONVERT(varchar(10), Inv.InvoiceDate, 120)
UNION ALL
SELECT '2 Returns', CONVERT(varchar(10), Ret.ReturnDate, 120), COUNT(*), SUM(Ret.ReturnTotalAmount), SUM(Ret.ReturnDiscountAmount), NULL
FROM   SalReturn AS Ret
WHERE  Ret.BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND Ret.ReturnDate >= '2026-11-22' AND Ret.DocumentStatusID = 2
GROUP BY CONVERT(varchar(10), Ret.ReturnDate, 120)
UNION ALL
SELECT '3 Return of ' + Inv.InvoiceNumber, CONVERT(varchar(10), Ret.ReturnDate, 120), 1, Ret.ReturnTotalAmount, NULL, 'Invoice date ' + CONVERT(varchar(10), Inv.InvoiceDate, 120)
FROM   SalReturn AS Ret JOIN SalInvoice AS Inv ON Inv.ID = Ret.InvoiceID
WHERE  Ret.BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND Ret.ReturnDate >= '2026-11-22'
UNION ALL
SELECT '4 Returns not submitted', 'All dates', COUNT(*), NULL, NULL, NULL
FROM   SalReturn AS Ret WHERE Ret.BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND Ret.DocumentStatusID <> 2
UNION ALL
SELECT '5 Payments of ' + Inv.InvoiceNumber, Method.PaymentMethodName, 1, Pay.PaymentAmount, NULL, NULL
FROM   SalInvoiceReceiptPayment AS Pay
JOIN   SalInvoiceReceiptInvoice AS Link ON Link.InvoiceReceiptID = Pay.InvoiceReceiptID
JOIN   SalInvoice AS Inv ON Inv.ID = Link.InvoiceID
JOIN   GenLkpPaymentMethod AS Method ON Method.ID = Pay.PaymentMethodID
WHERE  Inv.InvoiceNumber LIKE '%1100014[56]'
UNION ALL
SELECT '6 Refund ' + Receipt.ID, Method.PaymentMethodName, 1, Pay.PaymentAmount, NULL, CONVERT(varchar(19), Receipt.ReturnReceiptDate, 120)
FROM   SalReturnReceiptPayment AS Pay
JOIN   SalReturnReceipt AS Receipt ON Receipt.ID = Pay.ReturnReceiptID
JOIN   GenLkpPaymentMethod AS Method ON Method.ID = Pay.PaymentMethodID
WHERE  Receipt.BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND Receipt.ReturnReceiptDate >= '2026-11-23'
ORDER BY Check_Name, Day;

-- Test case: TC-046, TC-069, TC-079
-- Purpose  : H34 (H33 corrected): invoices and returns of 22/11 and 23/11 by document date, with discount, status, original invoice date and refund methods; returns not submitted.
-- Expected : 22/11 returns 210.00 only; 23/11 returns 30.00 (invoice of 22/11) and 100.00 (invoice of 23/11), both Cash; return rate base = invoices + discounts.
-- Status   : Verified 23/11 08:52 (22/11: 2,076.01, discount 103.48, return 210.00; 23/11: 325.01, returns 30.00 and 100.00 in Cash; 0 returns not submitted).
SELECT '1 Invoices' AS Check_Name, CONVERT(varchar(10), Inv.InvoiceDate, 120) AS Day, COUNT(*) AS Docs,
       SUM(Inv.InvoiceTotalAmount) AS Total_Amount, SUM(Inv.InvoiceDiscountAmount) AS Discount, NULL AS Extra
FROM   SalInvoice AS Inv
WHERE  Inv.BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND Inv.InvoiceDate >= '2026-11-22' AND Inv.DocumentStatusID = 2
GROUP BY CONVERT(varchar(10), Inv.InvoiceDate, 120)
UNION ALL
SELECT '2 Returns', CONVERT(varchar(10), Ret.ReturnDate, 120), COUNT(*), SUM(Ret.ReturnTotalAmount), SUM(Ret.ReturnDiscountAmount), NULL
FROM   SalReturn AS Ret
WHERE  Ret.BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND Ret.ReturnDate >= '2026-11-22' AND Ret.DocumentStatusID = 2
GROUP BY CONVERT(varchar(10), Ret.ReturnDate, 120)
UNION ALL
SELECT '3 Return of ' + Inv.InvoiceNumber, CONVERT(varchar(10), Ret.ReturnDate, 120), 1, Ret.ReturnTotalAmount, NULL, 'Invoice date ' + CONVERT(varchar(10), Inv.InvoiceDate, 120)
FROM   SalReturn AS Ret JOIN SalInvoice AS Inv ON Inv.ID = Ret.InvoiceID
WHERE  Ret.BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND Ret.ReturnDate >= '2026-11-22'
UNION ALL
SELECT '4 Returns not submitted', 'All dates', COUNT(*), NULL, NULL, NULL
FROM   SalReturn AS Ret WHERE Ret.BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND Ret.DocumentStatusID <> 2
UNION ALL
SELECT '5 Payments of ' + Inv.InvoiceNumber, Method.PaymentMethodName, 1, Pay.PaymentAmount, NULL, NULL
FROM   SalInvoiceReceiptPayment AS Pay
JOIN   SalInvoiceReceiptInvoice AS Link ON Link.InvoiceReceiptID = Pay.InvoiceReceiptID
JOIN   SalInvoice AS Inv ON Inv.ID = Link.InvoiceID
JOIN   GenLkpPaymentMethod AS Method ON Method.ID = Pay.PaymentMethodID
WHERE  Inv.InvoiceNumber LIKE '%1100014[56]'
UNION ALL
SELECT '6 Refund ' + CAST(Receipt.ID AS varchar(36)), Method.PaymentMethodName, 1, Pay.PaymentAmount, NULL, CONVERT(varchar(19), Receipt.ReturnReceiptDate, 120)
FROM   SalReturnReceiptPayment AS Pay
JOIN   SalReturnReceipt AS Receipt ON Receipt.ID = Pay.ReturnReceiptID
JOIN   GenLkpPaymentMethod AS Method ON Method.ID = Pay.PaymentMethodID
WHERE  Receipt.BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND Receipt.ReturnReceiptDate >= '2026-11-23'
ORDER BY Check_Name, Day;

-- Test case: TC-071
-- Purpose  : H35: Work Orders of branch Alshellah dated 23/11 and WO-TO_11000189, with status, WO date, working day, carry-over flags and invoice date.
-- Expected : 195, 196 Completed; 197 New; 198 Cancelled. WO-189 was created 22/11 21:13 (H31) and completed today: is its WO date still 22/11?
-- Status   : Executed 23/11 09:02, FAILED (Msg 207: SalInvoice has no WorkOrderID), no rows. Replaced by H36.
SELECT WO.WorkOrderNumber AS WO_No, Status.DocumentStatusName AS WO_Status, CONVERT(varchar(19), WO.WorkOrderDate, 120) AS WO_Date,
       CONVERT(varchar(19), WorkDay.OpenDate, 120) AS Working_Day_Opened, WO.IsShiftedEOD AS Carried_At_Close_Day,
       CONVERT(varchar(19), FromDay.OpenDate, 120) AS Carried_From_Day, WO.WorkOrderTotalAmount AS Amount,
       (SELECT TOP 1 Inv.InvoiceNumber + ' ' + CONVERT(varchar(19), Inv.InvoiceDate, 120) FROM SalInvoice AS Inv WHERE Inv.WorkOrderID = WO.ID) AS Invoice
FROM   SalWorkOrder AS WO
JOIN   GenLkpDocumentStatus AS Status ON Status.ID = WO.DocumentStatusID
LEFT JOIN SalWorkingDay AS WorkDay ON WorkDay.ID = WO.WorkingDayID
LEFT JOIN SalWorkingDay AS FromDay ON FromDay.ID = WO.ShiftedFromWorkingDayID
WHERE  WO.BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND (WO.WorkOrderDate >= '2026-11-23' OR WO.WorkOrderNumber LIKE '%11000189')
ORDER BY WO.WorkOrderNumber;

-- Test case: TC-071
-- Purpose  : H36 (H35 without the invoice column): Work Orders of branch Alshellah dated 23/11 and WO-TO_11000189, with status, WO date, working day, carry-over flags.
-- Expected : 195, 196 Completed; 197 New; 198 Cancelled. WO-189 was created 22/11 21:13 (H31) and completed today: is its WO date still 22/11?
-- Status   : Verified 23/11 09:03. FINDING: WO-189 WorkOrderDate changed from 22/11 21:13 (H31) to 23/11 08:58:58 and moved to the working day of 23/11 on completion, not carried over (bug draft).
SELECT WO.WorkOrderNumber AS WO_No, Status.DocumentStatusName AS WO_Status, CONVERT(varchar(19), WO.WorkOrderDate, 120) AS WO_Date,
       CONVERT(varchar(19), WorkDay.OpenDate, 120) AS Working_Day_Opened, WO.IsShiftedEOD AS Carried_At_Close_Day,
       CONVERT(varchar(19), FromDay.OpenDate, 120) AS Carried_From_Day, WO.WorkOrderTotalAmount AS Amount
FROM   SalWorkOrder AS WO
JOIN   GenLkpDocumentStatus AS Status ON Status.ID = WO.DocumentStatusID
LEFT JOIN SalWorkingDay AS WorkDay ON WorkDay.ID = WO.WorkingDayID
LEFT JOIN SalWorkingDay AS FromDay ON FromDay.ID = WO.ShiftedFromWorkingDayID
WHERE  WO.BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND (WO.WorkOrderDate >= '2026-11-23' OR WO.WorkOrderNumber LIKE '%11000189')
ORDER BY WO.WorkOrderNumber;

-- Test case: TC-078
-- Purpose  : H37: invoices and returns of branch Alshellah dated in the first or last hour of a day (November), to pick boundary ranges.
-- Expected : Documents near 00:00 and 23:59 that can serve as From and To boundary documents.
-- Status   : Executed 23/11 09:08 (8 invoices, 0 returns; 14/11 00:44 and 23:36, 21/11 00:10).
SELECT 'Invoice' AS Doc_Type, InvoiceNumber AS Doc_No, CONVERT(varchar(19), InvoiceDate, 120) AS Doc_Date, InvoiceTotalAmount AS Amount
FROM   SalInvoice
WHERE  BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND InvoiceDate >= '2026-11-01' AND DocumentStatusID = 2
  AND (DATEPART(hour, InvoiceDate) = 0 OR DATEPART(hour, InvoiceDate) = 23)
UNION ALL
SELECT 'Return', ReturnNumber, CONVERT(varchar(19), ReturnDate, 120), ReturnTotalAmount
FROM   SalReturn
WHERE  BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND ReturnDate >= '2026-11-01' AND DocumentStatusID = 2
  AND (DATEPART(hour, ReturnDate) = 0 OR DATEPART(hour, ReturnDate) = 23)
ORDER BY Doc_Date;

-- Test case: TC-078
-- Purpose  : H38: invoices and returns of branch Alshellah per range by document date: 14/11 only, 14/11 to 20/11, and the boundary documents INV-82, INV-97, INV-137.
-- Expected : 14/11 includes INV-82 (00:44) and INV-97 (23:36); 14/11 to 20/11 excludes INV-137 (21/11 00:10). Counts and totals to compare with the Sales tab.
-- Status   : Verified 23/11 09:10 (14/11: 16 invoices 18,125.11, 0 returns; 14-20/11: 55 invoices 27,386.48, 3 returns 149.90; INV-82 00:44, INV-97 23:36, INV-137 21/11 00:10).
SELECT '1 Range 14/11' AS Check_Name, 'Invoices' AS Detail, COUNT(*) AS Docs, SUM(InvoiceTotalAmount) AS Amount
FROM   SalInvoice WHERE BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND DocumentStatusID = 2 AND InvoiceDate >= '2026-11-14' AND InvoiceDate < '2026-11-15'
UNION ALL
SELECT '1 Range 14/11', 'Returns', COUNT(*), SUM(ReturnTotalAmount)
FROM   SalReturn WHERE BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND DocumentStatusID = 2 AND ReturnDate >= '2026-11-14' AND ReturnDate < '2026-11-15'
UNION ALL
SELECT '2 Range 14/11-20/11', 'Invoices', COUNT(*), SUM(InvoiceTotalAmount)
FROM   SalInvoice WHERE BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND DocumentStatusID = 2 AND InvoiceDate >= '2026-11-14' AND InvoiceDate < '2026-11-21'
UNION ALL
SELECT '2 Range 14/11-20/11', 'Returns', COUNT(*), SUM(ReturnTotalAmount)
FROM   SalReturn WHERE BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND DocumentStatusID = 2 AND ReturnDate >= '2026-11-14' AND ReturnDate < '2026-11-21'
UNION ALL
SELECT '3 Boundary ' + InvoiceNumber, CONVERT(varchar(19), InvoiceDate, 120), 1, InvoiceTotalAmount
FROM   SalInvoice WHERE BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND (InvoiceNumber LIKE '%11000082' OR InvoiceNumber LIKE '%11000097' OR InvoiceNumber LIKE '%11000137')
ORDER BY Check_Name, Detail;

-- Test case: TC-075
-- Purpose  : H39: working day of 23/11 after Close Day (counted cash, deposit, left in drawer) and the linked cash deposit TO_11000005 with its status.
-- Expected : Day closed, system cash 455.01, deposit 100.00, left 355.01; deposit 100.00 Submitted and linked to the day. Expected Cash after the deposit = 355.01.
-- Status   : Verified 23/11 09:24 (closed 09:20:10, system 455.01, deposit 100.00, left 355.01, TO_11000005 Submitted linked 100.00). Dashboard still shows 455.01 (draft e-20261120-076).
SELECT CONVERT(varchar(19), WorkDay.OpenDate, 120)  AS Opened_At,
       CONVERT(varchar(19), WorkDay.CloseDate, 120) AS Closed_At,
       WorkDay.IsClosed               AS Is_Closed,
       WorkDay.OpenBalanceCashAmount  AS Opening_Cash,
       WorkDay.CloseSystemCashAmount  AS Closing_Cash_System,
       WorkDay.CloseDepositCashAmount AS Closing_Deposit,
       WorkDay.CloseLeftCashAmount    AS Closing_Left_In_Drawer,
       Deposit.BankDepositNumber      AS Deposit_No,
       Status.DocumentStatusName      AS Deposit_Status,
       DayLink.DepositAmount          AS Linked_Deposit_Amount
FROM   SalWorkingDay AS WorkDay
LEFT JOIN SalBankDepositWorkingDay AS DayLink ON DayLink.WorkingDayID = WorkDay.ID
LEFT JOIN SalBankDeposit AS Deposit ON Deposit.ID = DayLink.BankDepositID
LEFT JOIN GenLkpDocumentStatus AS Status ON Status.ID = Deposit.DocumentStatusID
WHERE  WorkDay.BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND WorkDay.OpenDate >= '2026-11-23'
ORDER BY WorkDay.OpenDate;

-- Test case: file rebuild (foreign keys)
-- Purpose  : Foreign keys between the sales, work order, stock and working day tables: child column -> parent table, one row per child table.
-- Expected : The verified ID links used by the rebuilt query files.
-- Status   : Written 23/11
SELECT ChildTable.name AS Child_Table,
       STRING_AGG(CAST(ChildCol.name + ' -> ' + ParentTable.name AS nvarchar(max)), ' | ') WITHIN GROUP (ORDER BY ChildCol.name) AS Links
FROM   sys.foreign_key_columns AS Link
JOIN   sys.tables  AS ChildTable  ON ChildTable.object_id  = Link.parent_object_id
JOIN   sys.columns AS ChildCol    ON ChildCol.object_id    = Link.parent_object_id AND ChildCol.column_id = Link.parent_column_id
JOIN   sys.tables  AS ParentTable ON ParentTable.object_id = Link.referenced_object_id
WHERE  ChildTable.name IN ('SalWorkOrder','SalWorkOrderItem','SalInvoice','SalInvoiceItem','SalInvoiceReceipt','SalInvoiceReceiptInvoice','SalInvoiceReceiptPayment','SalReturn','SalReturnItem','SalReturnReceipt','SalReturnReceiptPayment','SalWorkingDay','SalBankDeposit','SalBankDepositWorkingDay','InvStockIn','InvStockInItem','InvStockOut','InvStockOutItem','InvStoreTransaction','InvItemUnit','InvStoreItem','InvItemBranch','InvStoreBranch','InvStockAdjustment','InvStockAdjustmentItem')
  AND  ParentTable.name NOT IN ('SecSystemUser','GenLkpDocumentStatus','GenLkpDocumentType','GenTerminal')
GROUP BY ChildTable.name
ORDER BY ChildTable.name;

-- Test case: file rebuild (foreign keys between the core tables)
-- Purpose  : One row per foreign key between the core sales, work order, stock and working day tables (lookup tables left out).
-- Expected : The verified ID links used by the rebuilt query files.
-- Status   : Written 23/11
SELECT ChildTable.name AS Child_Table, ChildCol.name AS Child_Column, ParentTable.name AS Parent_Table
FROM   sys.foreign_key_columns AS Link
JOIN   sys.tables  AS ChildTable  ON ChildTable.object_id  = Link.parent_object_id
JOIN   sys.columns AS ChildCol    ON ChildCol.object_id    = Link.parent_object_id AND ChildCol.column_id = Link.parent_column_id
JOIN   sys.tables  AS ParentTable ON ParentTable.object_id = Link.referenced_object_id
WHERE  ChildTable.name IN ('SalWorkOrder','SalWorkOrderItem','SalInvoice','SalInvoiceItem','SalInvoiceReceipt','SalInvoiceReceiptInvoice','SalInvoiceReceiptPayment','SalReturn','SalReturnItem','SalReturnReceipt','SalReturnReceiptPayment','SalWorkingDay','SalBankDeposit','SalBankDepositWorkingDay','InvStockIn','InvStockInItem','InvStockOut','InvStockOutItem','InvStoreTransaction','InvItemUnit','InvStoreItem','InvItemBranch','InvStoreBranch','InvStockAdjustment','InvStockAdjustmentItem','InvItem','InvStore','InvItemBatch') AND ParentTable.name IN ('SalWorkOrder','SalWorkOrderItem','SalInvoice','SalInvoiceItem','SalInvoiceReceipt','SalInvoiceReceiptInvoice','SalInvoiceReceiptPayment','SalReturn','SalReturnItem','SalReturnReceipt','SalReturnReceiptPayment','SalWorkingDay','SalBankDeposit','SalBankDepositWorkingDay','InvStockIn','InvStockInItem','InvStockOut','InvStockOutItem','InvStoreTransaction','InvItemUnit','InvStoreItem','InvItemBranch','InvStoreBranch','InvStockAdjustment','InvStockAdjustmentItem','InvItem','InvStore','InvItemBatch')
ORDER BY ChildTable.name, ChildCol.name;

-- Test case: file rebuild (ID columns without a foreign key)
-- Purpose  : Every column ending in ID in the sales documents and receipts, to find the Work Order - invoice and return - receipt links that have no foreign key.
-- Expected : Columns such as RefDocumentID or WorkOrderID that hold another document's ID.
-- Status   : Written 23/11
SELECT TABLE_NAME AS Table_Name, STRING_AGG(CAST(COLUMN_NAME AS nvarchar(max)), ', ') WITHIN GROUP (ORDER BY ORDINAL_POSITION) AS ID_Columns
FROM   INFORMATION_SCHEMA.COLUMNS
WHERE  TABLE_NAME IN ('SalInvoice','SalWorkOrder','SalReturn','SalReturnReceipt','SalReturnReceiptPayment','SalInvoiceReceipt')
  AND  COLUMN_NAME LIKE '%ID' AND COLUMN_NAME NOT IN ('ID','BranchID','TerminalID','SystemUserID','CustomerID','CurrencyID','DocumentStatusID','DocumentTypeID','PriceListID','CreatedBy','ModifiedBy')
GROUP BY TABLE_NAME;

-- Test case: file rebuild (Work Order to invoice link)
-- Purpose  : Whether a paid Work Order and its invoice share the same ID (WO-TO_11000195 and INV-TO_11000145, WO-TO_11000196 and INV-TO_11000146), and the Work Order columns that mention Invoice.
-- Expected : Same ID on both rows if the invoice reuses the Work Order ID.
-- Status   : Written 23/11
SELECT 'Work Order' AS Doc, WorkOrderNumber AS Doc_No, CAST(ID AS varchar(36)) AS Doc_ID FROM SalWorkOrder WHERE WorkOrderNumber LIKE '%1100019[56]'
UNION ALL
SELECT 'Invoice', InvoiceNumber, CAST(ID AS varchar(36)) FROM SalInvoice WHERE InvoiceNumber LIKE '%1100014[56]'
UNION ALL
SELECT 'WO column', COLUMN_NAME, NULL FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_NAME = 'SalWorkOrder' AND (COLUMN_NAME LIKE '%Invoice%' OR COLUMN_NAME LIKE '%Ref%')
ORDER BY Doc, Doc_No;

-- Test case: file rebuild (link tables)
-- Purpose  : Tables and columns that could link a Work Order to its invoice, or a return to its refund receipt: any table with a WorkOrder column, and any column of the return receipt tables.
-- Expected : A link table or column, if one exists.
-- Status   : Written 23/11
SELECT TABLE_NAME AS Table_Name, COLUMN_NAME AS Column_Name
FROM   INFORMATION_SCHEMA.COLUMNS
WHERE  (COLUMN_NAME LIKE '%WorkOrder%' AND TABLE_NAME NOT LIKE 'SalWorkOrder%')
   OR  (TABLE_NAME LIKE 'SalReturnReceipt%' AND COLUMN_NAME LIKE '%ID')
ORDER BY Table_Name, Column_Name;

-- =====================================================================
-- Section H: Run 80, Demo Company   |   2026-11-24   |   Build 1.2.498
-- Demo Company has its own database: choose it in the SSMS list (USE line below).
-- =====================================================================

-- Test case: TC-010 Show zero growth when both days have zero sales
-- Purpose  : H40: Demo Company invoices, returns and Work Orders of yesterday (23/11) and today (24/11), each table on its own, then the day totals.
-- Expected : No invoice, return or Work Order on 23/11 and 24/11, so both days are 0 and growth shows 0%.
-- Status   : Written, Executed, Verified 24/11 (0 and 0, matched UI)
USE MacOne_165d415d66034069b7b0171a6c242a6e;
SELECT * FROM SalInvoice   WHERE InvoiceDate   >= '2026-11-23' AND InvoiceDate   < '2026-11-25';
SELECT * FROM SalReturn    WHERE ReturnDate    >= '2026-11-23' AND ReturnDate    < '2026-11-25';
SELECT * FROM SalWorkOrder WHERE WorkOrderDate >= '2026-11-23' AND WorkOrderDate < '2026-11-25';
SELECT Days.Day,
       (SELECT COUNT(*) FROM SalInvoice WHERE CAST(InvoiceDate AS date) = Days.Day) AS Invoices,
       ISNULL((SELECT SUM(InvoiceTotalAmount) FROM SalInvoice WHERE CAST(InvoiceDate AS date) = Days.Day), 0)
     - ISNULL((SELECT SUM(ReturnTotalAmount)  FROM SalReturn  WHERE CAST(ReturnDate  AS date) = Days.Day), 0) AS Net_Sales
FROM  (SELECT CAST('2026-11-23' AS date) AS Day UNION ALL SELECT CAST('2026-11-24' AS date)) AS Days;

-- Test case: TC-009 Show New Sales when yesterday is zero and today is positive
-- Purpose  : H41: Demo Company after the 24/11 sale (WO TO_1000005 carried from 22/11, paid 39.50 Cash): sales of 23/11 and 24/11, then the invoice and its chain, each table on its own and linked by ID.
-- Expected : 23/11 net 0, 24/11 one invoice 39.50 paid Cash. Invoice linked to the WO by SalWorkOrderInvoice, a Stock Out with lines and store movements at the item cost.
-- Status   : Written, Executed, Verified 24/11 (MATCH with UI)
USE MacOne_165d415d66034069b7b0171a6c242a6e;
SELECT Days.Day,
       (SELECT COUNT(*) FROM SalInvoice WHERE CAST(InvoiceDate AS date) = Days.Day) AS Invoices,
       ISNULL((SELECT SUM(InvoiceTotalAmount) FROM SalInvoice WHERE CAST(InvoiceDate AS date) = Days.Day), 0)
     - ISNULL((SELECT SUM(ReturnTotalAmount)  FROM SalReturn  WHERE CAST(ReturnDate  AS date) = Days.Day), 0) AS Net_Sales
FROM  (SELECT CAST('2026-11-23' AS date) AS Day UNION ALL SELECT CAST('2026-11-24' AS date)) AS Days;
SELECT * FROM SalInvoice WHERE InvoiceDate >= '2026-11-24';
SELECT * FROM SalWorkOrderInvoice WHERE InvoiceID IN (SELECT ID FROM SalInvoice WHERE InvoiceDate >= '2026-11-24');
SELECT * FROM SalWorkOrder WHERE ID IN (SELECT WorkOrderID FROM SalWorkOrderInvoice WHERE InvoiceID IN (SELECT ID FROM SalInvoice WHERE InvoiceDate >= '2026-11-24'));
SELECT * FROM SalInvoiceReceiptPayment WHERE InvoiceReceiptID IN (SELECT InvoiceReceiptID FROM SalInvoiceReceiptInvoice WHERE InvoiceID IN (SELECT ID FROM SalInvoice WHERE InvoiceDate >= '2026-11-24'));
SELECT * FROM InvStockOut WHERE RefDocumentID IN (SELECT ID FROM SalInvoice WHERE InvoiceDate >= '2026-11-24') OR RefDocumentID IN (SELECT WorkOrderID FROM SalWorkOrderInvoice WHERE InvoiceID IN (SELECT ID FROM SalInvoice WHERE InvoiceDate >= '2026-11-24'));
SELECT * FROM InvStoreTransaction WHERE DocumentID IN (SELECT ID FROM SalInvoice WHERE InvoiceDate >= '2026-11-24');

-- ============================================================================
-- Section I: Bug retests on build 1.2.504, QA - Company | 2026-11-24
-- ============================================================================

-- Test case: TC-019 Bug 2286 retest, Inventory counts after the Store filter fix
-- Purpose  : H42: Same rules as G-T12 (General-Queries): submitted Product and ProductPackage items of branch Alshellah, every item x branch store pair (InvStoreBranch), items with no pair count as Out of Stock. First result: each category as distinct items and as item x store rows. Second result: the same per store, to compare with the search for one store.
-- Expected : UI on 24/11 12:54: All 363, In Stock 353, Low Stock 1, Out of Stock 12, Negative 21; search "Mohammad Store Branch - 2" shows 27/390 results.
-- Status   : Written, Executed, Verified 24/11. All stores matches UI (363, 353, 1, 12, 21; 390 rows). Branch - 2: 27 rows = 3 In, 1 Low, 2 Out, 21 Negative; UI cards unchanged by the search
WITH BranchStores AS (
    SELECT StoreID FROM InvStoreBranch WHERE BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817'
),
Items AS (
    SELECT Item.ID AS ItemID
    FROM   InvItem AS Item
    WHERE  Item.DocumentStatusID = 2
      AND  Item.ItemTypeID IN (1, 3)
      AND (Item.IsApplyToAllBranch = 1
           OR EXISTS (SELECT 1 FROM InvItemBranch AS IB WHERE IB.ItemID = Item.ID AND IB.BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817'))
),
Pairs AS (
    SELECT Trx.ItemID, Trx.StoreID
    FROM   InvStoreTransaction AS Trx
    WHERE  Trx.StoreID IN (SELECT StoreID FROM BranchStores) AND Trx.ItemID IN (SELECT ItemID FROM Items)
    UNION
    SELECT Setup.ItemID, Setup.StoreID
    FROM   InvStoreItem AS Setup
    WHERE  Setup.StoreID IN (SELECT StoreID FROM BranchStores) AND Setup.ItemID IN (SELECT ItemID FROM Items)
),
Rows AS (
    SELECT Items.ItemID, Pairs.StoreID,
           ISNULL((SELECT SUM(Trx.BaseItemQuantity) FROM InvStoreTransaction AS Trx
                   WHERE Trx.ItemID = Items.ItemID AND Trx.StoreID = Pairs.StoreID), 0) AS Quantity,
           ISNULL((SELECT MAX(Setup.ItemMinQuantity) FROM InvStoreItem AS Setup
                   WHERE Setup.ItemID = Items.ItemID AND Setup.StoreID = Pairs.StoreID), 0) AS Min_Quantity
    FROM   Items
    LEFT JOIN Pairs ON Pairs.ItemID = Items.ItemID
),
Classified AS (
    SELECT Rows.ItemID, ISNULL(Store.StoreName, '(no store)') AS Store_Name,
           CASE WHEN Quantity < 0 THEN '4 Negative'
                WHEN Quantity = 0 THEN '3 Out of Stock'
                WHEN Min_Quantity > 0 AND Quantity <= Min_Quantity THEN '2 Low Stock'
                ELSE '1 In Stock' END AS Category
    FROM   Rows
    LEFT JOIN InvStore AS Store ON Store.ID = Rows.StoreID
)
SELECT 'All stores' AS Scope, Category, COUNT(DISTINCT ItemID) AS Items, COUNT(*) AS Item_Store_Rows
FROM   Classified GROUP BY Category
UNION ALL
SELECT 'All stores', '0 All', COUNT(DISTINCT ItemID), COUNT(*) FROM Classified
UNION ALL
SELECT Store_Name, Category, COUNT(DISTINCT ItemID), COUNT(*)
FROM   Classified GROUP BY Store_Name, Category
UNION ALL
SELECT Store_Name, '0 All', COUNT(DISTINCT ItemID), COUNT(*)
FROM   Classified GROUP BY Store_Name
ORDER BY Scope, Category;

-- ============================================================================
-- Section J: Executive Summary, the tables behind each line | 2026-11-24
-- Company : QA - Company (pick its database in SSMS, no prefix in the queries)
-- Branch  : Alshellah  = 'ff31fb19-e1c3-4f75-834b-7341cfe74817'
-- Day     : 24/11/2026 (change the two dates to check another day)
-- Each table is queried on its own. Run one query at a time (select it, F5).
-- Status  : Written 24/11
-- ============================================================================


-- ----------------------------------------------------------------------------
-- J1. GenBranch: the branch itself
-- Used by : every line (all figures are for this branch only)
-- Returns : one row, the branch name and ID that SalInvoice.BranchID and SalReturn.BranchID point to.
-- ----------------------------------------------------------------------------
SELECT *
FROM   GenBranch
WHERE  ID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817';


-- ----------------------------------------------------------------------------
-- J2. SalWorkingDay: the working days of the branch
-- Used by : every daily figure (an invoice belongs to one working day through SalInvoice.WorkingDayID)
-- Returns : the days opened on or after 23/11, with open and close time and opening cash.
-- ----------------------------------------------------------------------------
SELECT *
FROM   SalWorkingDay
WHERE  BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817'
  AND  OpenDate >= '2026-11-23'
ORDER BY OpenDate;


-- ----------------------------------------------------------------------------
-- J3. SalInvoice: sales invoices of the day
-- Used by : Daily Sales (InvoiceTotalAmount), Daily Net Sales (InvoiceBeforeTaxAmount),
--           Output VAT (InvoiceTaxAmount), and the Net Sales part of Gross Profit and Gross Margin
-- Returns : one row per invoice of the branch on that day.
-- ----------------------------------------------------------------------------
SELECT *
FROM   SalInvoice
WHERE  BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817'
  AND  InvoiceDate >= '2026-11-24' AND InvoiceDate < '2026-11-25'
ORDER BY InvoiceDate;


-- ----------------------------------------------------------------------------
-- J4. SalReturn: sales returns of the day
-- Used by : subtracted from Daily Sales (ReturnTotalAmount), Daily Net Sales (ReturnBeforeTaxAmount)
--           and Output VAT (ReturnTaxAmount)
-- Returns : one row per return of the branch on that day. InvoiceID is the original invoice
--           (logical link, no FK).
-- ----------------------------------------------------------------------------
SELECT *
FROM   SalReturn
WHERE  BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817'
  AND  ReturnDate >= '2026-11-24' AND ReturnDate < '2026-11-25'
ORDER BY ReturnDate;


-- ----------------------------------------------------------------------------
-- J5. GenLkpDocumentType: the document types
-- Used by : Gross Profit (to know which store movements are sales and which are returns)
-- Returns : every document type with its ID, to read InvStoreTransaction.DocumentTypeID.
-- ----------------------------------------------------------------------------
SELECT *
FROM   GenLkpDocumentType;


-- ----------------------------------------------------------------------------
-- J6. InvStoreTransaction: stock movements of the day
-- Used by : Gross Profit, the COGS part = BaseItemQuantity x ItemCost of sale and return movements
-- Returns : one row per item per document that moved stock on that day (sales, returns, purchases,
--           adjustments). DocumentID points to the document, DocumentTypeID to J5.
-- ----------------------------------------------------------------------------
SELECT *
FROM   InvStoreTransaction
WHERE  DocumentDate >= '2026-11-24' AND DocumentDate < '2026-11-25'
ORDER BY DocumentDate;


-- ----------------------------------------------------------------------------
-- J7. InvStoreBranch: which stores belong to the branch
-- Used by : Inventory Value (only these stores are counted, KB item 14)
-- Returns : one row per store linked to the branch.
-- ----------------------------------------------------------------------------
SELECT *
FROM   InvStoreBranch
WHERE  BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817';


-- ----------------------------------------------------------------------------
-- J8. InvStore: the stores
-- Used by : Inventory Value (store names behind J7)
-- Returns : the stores of the branch, with name and settings such as IsApplyToAllBranch.
-- ----------------------------------------------------------------------------
SELECT *
FROM   InvStore
WHERE  ID IN (SELECT StoreID FROM InvStoreBranch WHERE BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817');


-- ----------------------------------------------------------------------------
-- J9. InvItem: the items
-- Used by : Inventory Value (which items are stock items: ItemTypeID 1 Product, 3 Product Package;
--           services have no stock)
-- Returns : every submitted item (DocumentStatusID = 2) with its type.
-- ----------------------------------------------------------------------------
SELECT *
FROM   InvItem
WHERE  DocumentStatusID = 2
ORDER BY ItemName;


-- ----------------------------------------------------------------------------
-- J10. InvStoreTransaction: all stock movements of the branch stores
-- Used by : Inventory Value. Current quantity = SUM(BaseItemQuantity) per item and store,
--           cost = ItemCost. The exact formula is still unknown (KB item 6), so compare with care.
-- Returns : every movement ever made in the branch stores (large result).
-- ----------------------------------------------------------------------------
SELECT *
FROM   InvStoreTransaction
WHERE  StoreID IN (SELECT StoreID FROM InvStoreBranch WHERE BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817')
ORDER BY ItemID, StoreID, DocumentDate;


-- ----------------------------------------------------------------------------
-- J11. ProInvoice: purchase invoices
-- Used by : Input VAT (tax of purchase invoices)
-- Returns : the purchase invoices. The date and tax column names are not verified yet, so the
--           query lists all rows; read the columns and filter by the day afterwards.
-- ----------------------------------------------------------------------------
SELECT *
FROM   ProInvoice;


-- ----------------------------------------------------------------------------
-- J12. Purchase return table: name not verified yet
-- Used by : Input VAT (tax of purchase returns, subtracted)
-- Returns : the tables whose name looks like a purchase return, to find the right one.
--           This is a lookup only; the table is not confirmed.
-- ----------------------------------------------------------------------------
SELECT name AS Table_Name
FROM   sys.tables
WHERE  name LIKE 'Pro%Return%'
ORDER BY name;

-- ============================================================================
-- Section K: Executive Summary, one query per calculation | 2026-11-24
-- Company : QA - Company   Branch: Alshellah   Day: 24/11/2026
-- To check another day, change the dates '2026-11-24' and '2026-11-25' in each query.
-- Run one query at a time (select it, F5).
-- Status  : Written 24/11
-- ============================================================================


-- ----------------------------------------------------------------------------
-- K1. Daily Sales, Daily Net Sales, Output VAT: invoice by invoice
-- Shows   : every invoice and every return of the day with its three amounts.
--           Returns are shown negative so the column totals in K2 are simple sums.
-- ----------------------------------------------------------------------------
SELECT 'Invoice'                  AS Document_Kind,
       InvoiceNumber              AS Document_No,
       InvoiceDate                AS Document_Date,
       InvoiceTotalAmount         AS Incl_VAT,
       InvoiceBeforeTaxAmount     AS Excl_VAT,
       InvoiceTaxAmount           AS VAT
FROM   SalInvoice
WHERE  BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817'
  AND  InvoiceDate >= '2026-11-24' AND InvoiceDate < '2026-11-25'
UNION ALL
SELECT 'Return',
       ReturnNumber,
       ReturnDate,
       -ReturnTotalAmount,
       -ReturnBeforeTaxAmount,
       -ReturnTaxAmount
FROM   SalReturn
WHERE  BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817'
  AND  ReturnDate >= '2026-11-24' AND ReturnDate < '2026-11-25'
ORDER BY Document_Date;


-- ----------------------------------------------------------------------------
-- K2. Daily Sales, Daily Net Sales, Output VAT: totals
-- Formula : Daily Sales     = invoices Incl. VAT  - returns Incl. VAT
--           Daily Net Sales = invoices Excl. VAT  - returns Excl. VAT
--           Output VAT      = invoices VAT        - returns VAT
-- Compare : Daily Sales (Incl. VAT), Daily Net Sales (Excl. VAT), Output VAT on the screen.
-- ----------------------------------------------------------------------------
SELECT ISNULL((SELECT SUM(InvoiceTotalAmount)     FROM SalInvoice WHERE BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND InvoiceDate >= '2026-11-24' AND InvoiceDate < '2026-11-25'), 0)
     - ISNULL((SELECT SUM(ReturnTotalAmount)      FROM SalReturn  WHERE BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND ReturnDate  >= '2026-11-24' AND ReturnDate  < '2026-11-25'), 0) AS Daily_Sales_Incl_VAT,
       ISNULL((SELECT SUM(InvoiceBeforeTaxAmount) FROM SalInvoice WHERE BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND InvoiceDate >= '2026-11-24' AND InvoiceDate < '2026-11-25'), 0)
     - ISNULL((SELECT SUM(ReturnBeforeTaxAmount)  FROM SalReturn  WHERE BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND ReturnDate  >= '2026-11-24' AND ReturnDate  < '2026-11-25'), 0) AS Daily_Net_Sales_Excl_VAT,
       ISNULL((SELECT SUM(InvoiceTaxAmount)       FROM SalInvoice WHERE BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND InvoiceDate >= '2026-11-24' AND InvoiceDate < '2026-11-25'), 0)
     - ISNULL((SELECT SUM(ReturnTaxAmount)        FROM SalReturn  WHERE BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND ReturnDate  >= '2026-11-24' AND ReturnDate  < '2026-11-25'), 0) AS Output_VAT;


-- ----------------------------------------------------------------------------
-- K3. COGS: line by line
-- Shows   : every stock movement of today's invoices, with its document type, item, store,
--           base quantity, unit cost and line cost (base quantity x cost).
--           Return movements also carry the original invoice ID (KB section 5 item 3),
--           so they appear here with their own document type.
--           Service items have no stock movement, so they add no cost.
-- ----------------------------------------------------------------------------
SELECT Inv.InvoiceNumber                     AS Invoice_No,
       DocType.DocumentTypeName              AS Movement_Type,
       Item.ItemName                         AS Item_Name,
       Store.StoreName                       AS Store_Name,
       Trx.BaseItemQuantity                  AS Base_Qty,
       Trx.ItemCost                          AS Unit_Cost,
       Trx.BaseItemQuantity * Trx.ItemCost   AS Line_Cost
FROM   InvStoreTransaction AS Trx
JOIN   SalInvoice          AS Inv     ON Inv.ID     = Trx.DocumentID
JOIN   InvItem             AS Item    ON Item.ID    = Trx.ItemID
JOIN   InvStore            AS Store   ON Store.ID   = Trx.StoreID
JOIN   GenLkpDocumentType  AS DocType ON DocType.ID = Trx.DocumentTypeID
WHERE  Inv.BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817'
  AND  Inv.InvoiceDate >= '2026-11-24' AND Inv.InvoiceDate < '2026-11-25'
ORDER BY Inv.InvoiceNumber, Item.ItemName;


-- ----------------------------------------------------------------------------
-- K4. Gross Profit and Gross Margin
-- Formula : COGS          = SUM(base quantity x unit cost) of K3   (same rule as H4, verified 22/11)
--           Gross Profit  = Daily Net Sales (K2) - COGS
--           Gross Margin  = Gross Profit / Daily Net Sales x 100   (0 when Net Sales is 0)
-- Compare : screen on 24/11: Net Sales 434.78, Gross Profit 379.78, Gross Margin 87.35% (so COGS 55.00).
-- ----------------------------------------------------------------------------
WITH NetSales AS (
    SELECT ISNULL((SELECT SUM(InvoiceBeforeTaxAmount) FROM SalInvoice WHERE BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND InvoiceDate >= '2026-11-24' AND InvoiceDate < '2026-11-25'), 0)
         - ISNULL((SELECT SUM(ReturnBeforeTaxAmount)  FROM SalReturn  WHERE BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND ReturnDate  >= '2026-11-24' AND ReturnDate  < '2026-11-25'), 0) AS Amount
),
Cogs AS (
    SELECT ISNULL(SUM(Trx.BaseItemQuantity * Trx.ItemCost), 0) AS Amount
    FROM   InvStoreTransaction AS Trx
    JOIN   SalInvoice          AS Inv ON Inv.ID = Trx.DocumentID
    WHERE  Inv.BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817'
      AND  Inv.InvoiceDate >= '2026-11-24' AND Inv.InvoiceDate < '2026-11-25'
)
SELECT NetSales.Amount                                   AS Daily_Net_Sales,
       Cogs.Amount                                       AS COGS,
       NetSales.Amount - Cogs.Amount                     AS Gross_Profit,
       CASE WHEN NetSales.Amount = 0 THEN 0
            ELSE ROUND((NetSales.Amount - Cogs.Amount) * 100.0 / NetSales.Amount, 2) END AS Gross_Margin_Pct
FROM   NetSales, Cogs;


-- ----------------------------------------------------------------------------
-- K5. Input VAT: columns of the purchase tables first
-- Formula : Input VAT = VAT of purchase invoices - VAT of purchase returns (story rule).
-- Shows   : the column names of every Pro... table, so the date and tax columns can be chosen.
--           The final Input VAT query is written after these names are read (no guessed names).
-- ----------------------------------------------------------------------------
SELECT TABLE_NAME  AS Table_Name,
       COLUMN_NAME AS Column_Name,
       DATA_TYPE   AS Data_Type
FROM   INFORMATION_SCHEMA.COLUMNS
WHERE  TABLE_NAME LIKE 'Pro%'
  AND (COLUMN_NAME LIKE '%Date%' OR COLUMN_NAME LIKE '%Tax%' OR COLUMN_NAME LIKE '%Branch%' OR COLUMN_NAME LIKE '%Number%')
ORDER BY TABLE_NAME, COLUMN_NAME;


-- ----------------------------------------------------------------------------
-- K6. Net VAT Payable
-- Formula : Output VAT (K2) - Input VAT (K5).
--           Today Input VAT is 0.00 on the screen, so Net VAT Payable = Output VAT.
--           Not repeated as its own query until the Input VAT query exists.
-- ----------------------------------------------------------------------------


-- ----------------------------------------------------------------------------
-- K7. Inventory Value: candidate formula, NOT confirmed
-- Formula : SUM over branch stores of (current base quantity x item cost of its latest movement).
--           The real formula is unknown (KB section 5 item 6). Use this to compare only; a
--           mismatch is expected until development gives the rule.
-- Compare : screen on 24/11: 95,410.00.
-- ----------------------------------------------------------------------------
WITH Balance AS (
    SELECT Trx.ItemID, Trx.StoreID, SUM(Trx.BaseItemQuantity) AS Qty
    FROM   InvStoreTransaction AS Trx
    WHERE  Trx.StoreID IN (SELECT StoreID FROM InvStoreBranch WHERE BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817')
    GROUP BY Trx.ItemID, Trx.StoreID
),
LastCost AS (
    SELECT Balance.ItemID, Balance.StoreID, Balance.Qty,
           (SELECT TOP 1 Trx.ItemCost FROM InvStoreTransaction AS Trx
            WHERE  Trx.ItemID = Balance.ItemID AND Trx.StoreID = Balance.StoreID
            ORDER BY Trx.DocumentDate DESC) AS Unit_Cost
    FROM   Balance
)
SELECT SUM(Qty * Unit_Cost)                              AS Value_All_Rows,
       SUM(CASE WHEN Qty > 0 THEN Qty * Unit_Cost END)   AS Value_Positive_Qty_Only
FROM   LastCost;


-- ============================================================================
-- Section L: Post-QA Quick Validation, QA - Company | 2026-11-25 | Build 1.2.508
-- ============================================================================

-- Test case: Post-QA happy path, Overview, Sales, WO Info and Cash of 25/11
-- Purpose  : L1: Today's invoices and returns (count, incl. VAT, excl. VAT, VAT) and every Work Order the WO Info tab lists today, with status and date.
-- Expected : UI 25/11 10:40: Invoices 1 (500.00), Refunds 500.00, Daily Sales 0.00, Net Sales 0.00; WO 202 Completed 25/11, WO 199 Pending 24/11, WO 197 Pending 23/11.
-- Status   : Written, Executed, Verified 25/11. Matches UI: invoice INV-TO_11000150 500.00 and return RTN-TO_11000025 500.00 (net 0.00, VAT 65.22 both ways); WO 202 Submitted 25/11, WO 199 New 24/11, WO 197 New 23/11
SELECT 'Invoice' AS Kind, InvoiceNumber AS Doc_No, InvoiceDate AS Doc_Date,
       InvoiceTotalAmount AS Incl_VAT, InvoiceBeforeTaxAmount AS Excl_VAT, InvoiceTaxAmount AS VAT, NULL AS WO_Status
FROM   SalInvoice
WHERE  BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817'
  AND  InvoiceDate >= '2026-11-25' AND InvoiceDate < '2026-11-26'
UNION ALL
SELECT 'Return', ReturnNumber, ReturnDate,
       -ReturnTotalAmount, -ReturnBeforeTaxAmount, -ReturnTaxAmount, NULL
FROM   SalReturn
WHERE  BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817'
  AND  ReturnDate >= '2026-11-25' AND ReturnDate < '2026-11-26'
UNION ALL
SELECT 'Work Order', WO.WorkOrderNumber, WO.WorkOrderDate,
       WO.WorkOrderTotalAmount, NULL, NULL, Status.DocumentStatusName
FROM   SalWorkOrder AS WO
JOIN   GenLkpDocumentStatus AS Status ON Status.ID = WO.DocumentStatusID
WHERE  WO.BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817'
  AND  WO.WorkOrderDate >= '2026-11-23'
ORDER BY Kind, Doc_Date;

-- Test case: Post-QA happy path, Inventory tab and Overview inventory card of 25/11
-- Purpose  : L2: Same rules as H42 (Section I), run again on 25/11 after Bug 2286 was closed. Each stock category as distinct items and item x store rows, all branch stores and per store.
-- Expected : UI 25/11 10:41: All 367, In Stock 355, Low Stock 1, Out of Stock 11, Negative 0, Stock Value 86,674.00.
-- Status   : Written, Executed, Verified 25/11. MISMATCH: DB 363 items / 390 rows (In 357, Low 1, Out 11, Negative 21, all 21 in Branch - 2); UI 367 (355, 1, 11, Negative 0). UI store filter lists Branch - 2 with 4 items, DB has 27 pairs
WITH BranchStores AS (
    SELECT StoreID FROM InvStoreBranch WHERE BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817'
),
Items AS (
    SELECT Item.ID AS ItemID
    FROM   InvItem AS Item
    WHERE  Item.DocumentStatusID = 2
      AND  Item.ItemTypeID IN (1, 3)
      AND (Item.IsApplyToAllBranch = 1
           OR EXISTS (SELECT 1 FROM InvItemBranch AS IB WHERE IB.ItemID = Item.ID AND IB.BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817'))
),
Pairs AS (
    SELECT Trx.ItemID, Trx.StoreID
    FROM   InvStoreTransaction AS Trx
    WHERE  Trx.StoreID IN (SELECT StoreID FROM BranchStores) AND Trx.ItemID IN (SELECT ItemID FROM Items)
    UNION
    SELECT Setup.ItemID, Setup.StoreID
    FROM   InvStoreItem AS Setup
    WHERE  Setup.StoreID IN (SELECT StoreID FROM BranchStores) AND Setup.ItemID IN (SELECT ItemID FROM Items)
),
Rows AS (
    SELECT Items.ItemID, Pairs.StoreID,
           ISNULL((SELECT SUM(Trx.BaseItemQuantity) FROM InvStoreTransaction AS Trx
                   WHERE Trx.ItemID = Items.ItemID AND Trx.StoreID = Pairs.StoreID), 0) AS Quantity,
           ISNULL((SELECT MAX(Setup.ItemMinQuantity) FROM InvStoreItem AS Setup
                   WHERE Setup.ItemID = Items.ItemID AND Setup.StoreID = Pairs.StoreID), 0) AS Min_Quantity
    FROM   Items
    LEFT JOIN Pairs ON Pairs.ItemID = Items.ItemID
),
Classified AS (
    SELECT Rows.ItemID, ISNULL(Store.StoreName, '(no store)') AS Store_Name,
           CASE WHEN Quantity < 0 THEN '4 Negative'
                WHEN Quantity = 0 THEN '3 Out of Stock'
                WHEN Min_Quantity > 0 AND Quantity <= Min_Quantity THEN '2 Low Stock'
                ELSE '1 In Stock' END AS Category
    FROM   Rows
    LEFT JOIN InvStore AS Store ON Store.ID = Rows.StoreID
)
SELECT 'All stores' AS Scope, Category, COUNT(DISTINCT ItemID) AS Items, COUNT(*) AS Item_Store_Rows
FROM   Classified GROUP BY Category
UNION ALL
SELECT 'All stores', '0 All', COUNT(DISTINCT ItemID), COUNT(*) FROM Classified
UNION ALL
SELECT Store_Name, Category, COUNT(DISTINCT ItemID), COUNT(*)
FROM   Classified GROUP BY Store_Name, Category
UNION ALL
SELECT Store_Name, '0 All', COUNT(DISTINCT ItemID), COUNT(*)
FROM   Classified GROUP BY Store_Name
ORDER BY Scope, Category;

-- Test case: Bug 2294 retest, completing a Work Order from an earlier day keeps its creation date
-- Purpose  : L3: WO-TO_11000197 (created 23/11, completed 25/11 10:45 with Cash 25.00): its WorkOrderDate and status, and the invoice its completion created (through SalWorkOrderInvoice) with the invoice date.
-- Expected : WorkOrderDate stays 2026-11-23 08:56:23 (value in L1 before completion); status Submitted; one invoice of 25.00 dated 25/11.
-- Status   : Written, Executed, Verified 25/11. Passed: WO_Date 2026-11-23 08:56:23 unchanged, Submitted, invoice INV - TO_11000151 25.00 dated 2026-11-25 10:44:50
SELECT WO.WorkOrderNumber      AS WO_No,
       WO.WorkOrderDate        AS WO_Date,
       Status.DocumentStatusName AS WO_Status,
       WO.WorkOrderTotalAmount AS WO_Total,
       Inv.InvoiceNumber       AS Invoice_No,
       Inv.InvoiceDate         AS Invoice_Date,
       Inv.InvoiceTotalAmount  AS Invoice_Total
FROM   SalWorkOrder AS WO
JOIN   GenLkpDocumentStatus AS Status ON Status.ID = WO.DocumentStatusID
LEFT JOIN SalWorkOrderInvoice AS Link ON Link.WorkOrderID = WO.ID
LEFT JOIN SalInvoice AS Inv ON Inv.ID = Link.InvoiceID
WHERE  WO.WorkOrderNumber = 'WO - TO_11000197';

-- Test case: Post-QA Inventory, rows missing from the UI per branch store
-- Purpose  : L4: For each branch store, item rows that have stock movements (InvStoreTransaction) split by whether the item is still set up in the store (InvStoreItem), with their stock category. Checks if the UI shows only items set up in the store.
-- Expected : UI 25/11: Branch Store 363 items, Branch - 2 4 items.
-- Status   : Written, Executed 25/11: error Msg 144 (subquery in GROUP BY). Replaced by L4b
WITH Moved AS (
    SELECT Trx.StoreID, Trx.ItemID, SUM(Trx.BaseItemQuantity) AS Quantity
    FROM   InvStoreTransaction AS Trx
    WHERE  Trx.StoreID IN (SELECT StoreID FROM InvStoreBranch WHERE BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817')
    GROUP BY Trx.StoreID, Trx.ItemID
)
SELECT Store.StoreName AS Store_Name,
       CASE WHEN EXISTS (SELECT 1 FROM InvStoreItem AS Setup WHERE Setup.StoreID = Moved.StoreID AND Setup.ItemID = Moved.ItemID)
            THEN 'Set up in store' ELSE 'NOT set up in store' END AS Store_Setup,
       CASE WHEN Quantity < 0 THEN 'Negative' WHEN Quantity = 0 THEN 'Zero' ELSE 'Positive' END AS Quantity_Sign,
       COUNT(*) AS Item_Rows
FROM   Moved
JOIN   InvStore AS Store ON Store.ID = Moved.StoreID
GROUP BY Store.StoreName,
         CASE WHEN EXISTS (SELECT 1 FROM InvStoreItem AS Setup WHERE Setup.StoreID = Moved.StoreID AND Setup.ItemID = Moved.ItemID)
              THEN 'Set up in store' ELSE 'NOT set up in store' END,
         CASE WHEN Quantity < 0 THEN 'Negative' WHEN Quantity = 0 THEN 'Zero' ELSE 'Positive' END
ORDER BY Store_Name, Store_Setup, Quantity_Sign;

-- Test case: Post-QA Inventory, rows missing from the UI per branch store (corrected)
-- Purpose  : L4b: Same as L4 with the setup flag computed in a CTE first. Per branch store: item rows with stock movements, split by store setup (InvStoreItem) and quantity sign.
-- Expected : UI 25/11: Branch Store 363 items, Branch - 2 4 items.
-- Status   : Written, Executed, Verified 25/11. Branch Store: 360 moved rows, none set up in InvStoreItem, yet shown in UI. Branch - 2: 33 moved rows = 22 Negative and 8 Positive NOT set up (hidden in UI) and 3 Positive set up (shown). UI shows Branch - 2 rows only when set up in the store
WITH Moved AS (
    SELECT Trx.StoreID, Trx.ItemID, SUM(Trx.BaseItemQuantity) AS Quantity
    FROM   InvStoreTransaction AS Trx
    WHERE  Trx.StoreID IN (SELECT StoreID FROM InvStoreBranch WHERE BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817')
    GROUP BY Trx.StoreID, Trx.ItemID
),
Flagged AS (
    SELECT Moved.StoreID,
           CASE WHEN EXISTS (SELECT 1 FROM InvStoreItem AS Setup WHERE Setup.StoreID = Moved.StoreID AND Setup.ItemID = Moved.ItemID)
                THEN 'Set up in store' ELSE 'NOT set up in store' END AS Store_Setup,
           CASE WHEN Quantity < 0 THEN 'Negative' WHEN Quantity = 0 THEN 'Zero' ELSE 'Positive' END AS Quantity_Sign
    FROM   Moved
)
SELECT Store.StoreName AS Store_Name, Flagged.Store_Setup, Flagged.Quantity_Sign, COUNT(*) AS Item_Rows
FROM   Flagged
JOIN   InvStore AS Store ON Store.ID = Flagged.StoreID
GROUP BY Store.StoreName, Flagged.Store_Setup, Flagged.Quantity_Sign
ORDER BY Store_Name, Store_Setup, Quantity_Sign;



----------------------------------------------------------------------------------



-- ============================================================================
-- Section J: Executive Summary, the tables behind each line | 2026-11-24
-- Company : QA - Company (pick its database in SSMS, no prefix in the queries)
-- Branch  : Alshellah  = 'ff31fb19-e1c3-4f75-834b-7341cfe74817'
-- Day     : 24/11/2026 (change the two dates to check another day)
-- Each table is queried on its own. Run one query at a time (select it, F5).
-- Status  : Written 24/11
-- ============================================================================


-- ----------------------------------------------------------------------------
-- J1. GenBranch: the branch itself
-- Used by : every line (all figures are for this branch only)
-- Returns : one row, the branch name and ID that SalInvoice.BranchID and SalReturn.BranchID point to.
-- ----------------------------------------------------------------------------
SELECT *
FROM   GenBranch
WHERE  ID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817';


-- ----------------------------------------------------------------------------
-- J2. SalWorkingDay: the working days of the branch
-- Used by : every daily figure (an invoice belongs to one working day through SalInvoice.WorkingDayID)
-- Returns : the days opened on or after 23/11, with open and close time and opening cash.
-- ----------------------------------------------------------------------------
SELECT *
FROM   SalWorkingDay
WHERE  BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817'
  AND  OpenDate >= '2026-11-23'
ORDER BY OpenDate;


-- ----------------------------------------------------------------------------
-- J3. SalInvoice: sales invoices of the day
-- Used by : Daily Sales (InvoiceTotalAmount), Daily Net Sales (InvoiceBeforeTaxAmount),
--           Output VAT (InvoiceTaxAmount), and the Net Sales part of Gross Profit and Gross Margin
-- Returns : one row per invoice of the branch on that day.
-- ----------------------------------------------------------------------------
SELECT *
FROM   SalInvoice
WHERE  BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817'
  AND  InvoiceDate >= '2026-11-24' AND InvoiceDate < '2026-11-25'
ORDER BY InvoiceDate;


-- ----------------------------------------------------------------------------
-- J4. SalReturn: sales returns of the day
-- Used by : subtracted from Daily Sales (ReturnTotalAmount), Daily Net Sales (ReturnBeforeTaxAmount)
--           and Output VAT (ReturnTaxAmount)
-- Returns : one row per return of the branch on that day. InvoiceID is the original invoice
--           (logical link, no FK).
-- ----------------------------------------------------------------------------
SELECT *
FROM   SalReturn
WHERE  BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817'
  AND  ReturnDate >= '2026-11-24' AND ReturnDate < '2026-11-25'
ORDER BY ReturnDate;


-- ----------------------------------------------------------------------------
-- J5. GenLkpDocumentType: the document types
-- Used by : Gross Profit (to know which store movements are sales and which are returns)
-- Returns : every document type with its ID, to read InvStoreTransaction.DocumentTypeID.
-- ----------------------------------------------------------------------------
SELECT *
FROM   GenLkpDocumentType;


-- ----------------------------------------------------------------------------
-- J6. InvStoreTransaction: stock movements of the day
-- Used by : Gross Profit, the COGS part = BaseItemQuantity x ItemCost of sale and return movements
-- Returns : one row per item per document that moved stock on that day (sales, returns, purchases,
--           adjustments). DocumentID points to the document, DocumentTypeID to J5.
-- ----------------------------------------------------------------------------
SELECT *
FROM   InvStoreTransaction
WHERE  DocumentDate >= '2026-11-24' AND DocumentDate < '2026-11-25'
and StoreID in ('621D731D-A397-43A7-AA4D-6DC8BE591DB7','F833CAAB-DC19-43E6-8C0E-F36B80763596')
ORDER BY DocumentDate;

select * from InvStore

-- ----------------------------------------------------------------------------
-- J7. InvStoreBranch: which stores belong to the branch
-- Used by : Inventory Value (only these stores are counted, KB item 14)
-- Returns : one row per store linked to the branch.
-- ----------------------------------------------------------------------------
SELECT *
FROM   InvStoreBranch
WHERE  BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817';


-- ----------------------------------------------------------------------------
-- J8. InvStore: the stores
-- Used by : Inventory Value (store names behind J7)
-- Returns : the stores of the branch, with name and settings such as IsApplyToAllBranch.
-- ----------------------------------------------------------------------------
SELECT *
FROM   InvStore
WHERE  ID IN (SELECT StoreID FROM InvStoreBranch WHERE BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817');


-- ----------------------------------------------------------------------------
-- J9. InvItem: the items
-- Used by : Inventory Value (which items are stock items: ItemTypeID 1 Product, 3 Product Package;
--           services have no stock)
-- Returns : every submitted item (DocumentStatusID = 2) with its type.
-- ----------------------------------------------------------------------------
SELECT *
FROM   InvItem
WHERE  DocumentStatusID = 2
ORDER BY ItemName;


-- ----------------------------------------------------------------------------
-- J10. InvStoreTransaction: all stock movements of the branch stores
-- Used by : Inventory Value. Current quantity = SUM(BaseItemQuantity) per item and store,
--           cost = ItemCost. The exact formula is still unknown (KB item 6), so compare with care.
-- Returns : every movement ever made in the branch stores (large result).
-- ----------------------------------------------------------------------------
SELECT *
FROM   InvStoreTransaction
WHERE  StoreID IN (SELECT StoreID FROM InvStoreBranch WHERE BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817')
ORDER BY ItemID, StoreID, DocumentDate;


-- ----------------------------------------------------------------------------
-- J11. ProInvoice: purchase invoices
-- Used by : Input VAT (tax of purchase invoices)
-- Returns : the purchase invoices. The date and tax column names are not verified yet, so the
--           query lists all rows; read the columns and filter by the day afterwards.
-- ----------------------------------------------------------------------------
SELECT *
FROM   ProInvoice;


-- ----------------------------------------------------------------------------
-- J12. Purchase return table: name not verified yet
-- Used by : Input VAT (tax of purchase returns, subtracted)
-- Returns : the tables whose name looks like a purchase return, to find the right one.
--           This is a lookup only; the table is not confirmed.
-- ----------------------------------------------------------------------------
SELECT name AS Table_Name
FROM   sys.tables
WHERE  name LIKE 'Pro%Return%'
ORDER BY name;


-- ============================================================================
-- Section K: Executive Summary, one query per calculation | 2026-11-24
-- Company : QA - Company   Branch: Alshellah   Day: 24/11/2026
-- To check another day, change the dates '2026-11-24' and '2026-11-25' in each query.
-- Run one query at a time (select it, F5).
-- Status  : Written 24/11
-- ============================================================================


-- ----------------------------------------------------------------------------
-- K1. Daily Sales, Daily Net Sales, Output VAT: invoice by invoice
-- Shows   : every invoice and every return of the day with its three amounts.
--           Returns are shown negative so the column totals in K2 are simple sums.
-- ----------------------------------------------------------------------------
SELECT 'Invoice'                  AS Document_Kind,
       InvoiceNumber              AS Document_No,
       InvoiceDate                AS Document_Date,
       InvoiceTotalAmount         AS Incl_VAT,
       InvoiceBeforeTaxAmount     AS Excl_VAT,
       InvoiceTaxAmount           AS VAT
FROM   SalInvoice
WHERE  BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817'
  AND  InvoiceDate >= '2026-11-24' AND InvoiceDate < '2026-11-25'
UNION ALL
SELECT 'Return',
       ReturnNumber,
       ReturnDate,
       -ReturnTotalAmount,
       -ReturnBeforeTaxAmount,
       -ReturnTaxAmount
FROM   SalReturn
WHERE  BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817'
  AND  ReturnDate >= '2026-11-24' AND ReturnDate < '2026-11-25'
ORDER BY Document_Date;


-- ----------------------------------------------------------------------------
-- K2. Daily Sales, Daily Net Sales, Output VAT: totals
-- Formula : Daily Sales     = invoices Incl. VAT  - returns Incl. VAT
--           Daily Net Sales = invoices Excl. VAT  - returns Excl. VAT
--           Output VAT      = invoices VAT        - returns VAT
-- Compare : Daily Sales (Incl. VAT), Daily Net Sales (Excl. VAT), Output VAT on the screen.
-- ----------------------------------------------------------------------------
SELECT ISNULL((SELECT SUM(InvoiceTotalAmount)     FROM SalInvoice WHERE BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND InvoiceDate >= '2026-11-24' AND InvoiceDate < '2026-11-25'), 0)
     - ISNULL((SELECT SUM(ReturnTotalAmount)      FROM SalReturn  WHERE BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND ReturnDate  >= '2026-11-24' AND ReturnDate  < '2026-11-25'), 0) AS Daily_Sales_Incl_VAT,
       ISNULL((SELECT SUM(InvoiceBeforeTaxAmount) FROM SalInvoice WHERE BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND InvoiceDate >= '2026-11-24' AND InvoiceDate < '2026-11-25'), 0)
     - ISNULL((SELECT SUM(ReturnBeforeTaxAmount)  FROM SalReturn  WHERE BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND ReturnDate  >= '2026-11-24' AND ReturnDate  < '2026-11-25'), 0) AS Daily_Net_Sales_Excl_VAT,
       ISNULL((SELECT SUM(InvoiceTaxAmount)       FROM SalInvoice WHERE BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND InvoiceDate >= '2026-11-24' AND InvoiceDate < '2026-11-25'), 0)
     - ISNULL((SELECT SUM(ReturnTaxAmount)        FROM SalReturn  WHERE BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND ReturnDate  >= '2026-11-24' AND ReturnDate  < '2026-11-25'), 0) AS Output_VAT;


-- ----------------------------------------------------------------------------
-- K3. COGS: line by line
-- Shows   : every stock movement of today's invoices, with its document type, item, store,
--           base quantity, unit cost and line cost (base quantity x cost).
--           Return movements also carry the original invoice ID (KB section 5 item 3),
--           so they appear here with their own document type.
--           Service items have no stock movement, so they add no cost.
-- ----------------------------------------------------------------------------
SELECT Inv.InvoiceNumber                     AS Invoice_No,
       DocType.DocumentTypeName              AS Movement_Type,
       Item.ItemName                         AS Item_Name,
       Store.StoreName                       AS Store_Name,
       Trx.BaseItemQuantity                  AS Base_Qty,
       Trx.ItemCost                          AS Unit_Cost,
       Trx.BaseItemQuantity * Trx.ItemCost   AS Line_Cost
FROM   InvStoreTransaction AS Trx
JOIN   SalInvoice          AS Inv     ON Inv.ID     = Trx.DocumentID
JOIN   InvItem             AS Item    ON Item.ID    = Trx.ItemID
JOIN   InvStore            AS Store   ON Store.ID   = Trx.StoreID
JOIN   GenLkpDocumentType  AS DocType ON DocType.ID = Trx.DocumentTypeID
WHERE  Inv.BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817'
  AND  Inv.InvoiceDate >= '2026-11-24' AND Inv.InvoiceDate < '2026-11-25'
ORDER BY Inv.InvoiceNumber, Item.ItemName;


-- ----------------------------------------------------------------------------
-- K4. Gross Profit and Gross Margin
-- Formula : COGS          = SUM(base quantity x unit cost) of K3   (same rule as H4, verified 22/11)
--           Gross Profit  = Daily Net Sales (K2) - COGS
--           Gross Margin  = Gross Profit / Daily Net Sales x 100   (0 when Net Sales is 0)
-- Compare : screen on 24/11: Net Sales 434.78, Gross Profit 379.78, Gross Margin 87.35% (so COGS 55.00).
-- ----------------------------------------------------------------------------
WITH NetSales AS (
    SELECT ISNULL((SELECT SUM(InvoiceBeforeTaxAmount) FROM SalInvoice WHERE BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND InvoiceDate >= '2026-11-24' AND InvoiceDate < '2026-11-25'), 0)
         - ISNULL((SELECT SUM(ReturnBeforeTaxAmount)  FROM SalReturn  WHERE BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND ReturnDate  >= '2026-11-24' AND ReturnDate  < '2026-11-25'), 0) AS Amount
),
Cogs AS (
    SELECT ISNULL(SUM(Trx.BaseItemQuantity * Trx.ItemCost), 0) AS Amount
    FROM   InvStoreTransaction AS Trx
    JOIN   SalInvoice          AS Inv ON Inv.ID = Trx.DocumentID
    WHERE  Inv.BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817'
      AND  Inv.InvoiceDate >= '2026-11-24' AND Inv.InvoiceDate < '2026-11-25'
)
SELECT NetSales.Amount                                   AS Daily_Net_Sales,
       Cogs.Amount                                       AS COGS,
       NetSales.Amount - Cogs.Amount                     AS Gross_Profit,
       CASE WHEN NetSales.Amount = 0 THEN 0
            ELSE ROUND((NetSales.Amount - Cogs.Amount) * 100.0 / NetSales.Amount, 2) END AS Gross_Margin_Pct
FROM   NetSales, Cogs;


-- ----------------------------------------------------------------------------
-- K5. Input VAT: columns of the purchase tables first
-- Formula : Input VAT = VAT of purchase invoices - VAT of purchase returns (story rule).
-- Shows   : the column names of every Pro... table, so the date and tax columns can be chosen.
--           The final Input VAT query is written after these names are read (no guessed names).
-- ----------------------------------------------------------------------------
SELECT TABLE_NAME  AS Table_Name,
       COLUMN_NAME AS Column_Name,
       DATA_TYPE   AS Data_Type
FROM   INFORMATION_SCHEMA.COLUMNS
WHERE  TABLE_NAME LIKE 'Pro%'
  AND (COLUMN_NAME LIKE '%Date%' OR COLUMN_NAME LIKE '%Tax%' OR COLUMN_NAME LIKE '%Branch%' OR COLUMN_NAME LIKE '%Number%')
ORDER BY TABLE_NAME, COLUMN_NAME;


-- ----------------------------------------------------------------------------
-- K6. Net VAT Payable
-- Formula : Output VAT (K2) - Input VAT (K5).
--           Today Input VAT is 0.00 on the screen, so Net VAT Payable = Output VAT.
--           Not repeated as its own query until the Input VAT query exists.
-- ----------------------------------------------------------------------------


-- ----------------------------------------------------------------------------
-- K7. Inventory Value: candidate formula, NOT confirmed
-- Formula : SUM over branch stores of (current base quantity x item cost of its latest movement).
--           The real formula is unknown (KB section 5 item 6). Use this to compare only; a
--           mismatch is expected until development gives the rule.
-- Compare : screen on 24/11: 95,410.00.
-- ----------------------------------------------------------------------------
WITH Balance AS (
    SELECT Trx.ItemID, Trx.StoreID, SUM(Trx.BaseItemQuantity) AS Qty
    FROM   InvStoreTransaction AS Trx
    WHERE  Trx.StoreID IN (SELECT StoreID FROM InvStoreBranch WHERE BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817')
    GROUP BY Trx.ItemID, Trx.StoreID
),
LastCost AS (
    SELECT Balance.ItemID, Balance.StoreID, Balance.Qty,
           (SELECT TOP 1 Trx.ItemCost FROM InvStoreTransaction AS Trx
            WHERE  Trx.ItemID = Balance.ItemID AND Trx.StoreID = Balance.StoreID
            ORDER BY Trx.DocumentDate DESC) AS Unit_Cost
    FROM   Balance
)
SELECT SUM(Qty * Unit_Cost)                              AS Value_All_Rows,
       SUM(CASE WHEN Qty > 0 THEN Qty * Unit_Cost END)   AS Value_Positive_Qty_Only
FROM   LastCost;

-- Test case: Expected Cash Balance check 26/11 (user question)
-- Purpose  : L5: where 16,737.80 comes from. Day TO_11000037 opened 26/11 09:02 with 500.00 and no sales; compare with branch totals of all days.
-- Expected : Expected Cash = Opening 500.00 + today's cash sales - today's cash refunds = 500.00.
-- Status   : Executed 26/11 09:15 (42 rows: all-days cash received 39,491.93, cash refunded 16,255.90, openings 6,121.00, deposits 2,707.80; no simple sum gives 16,737.80, see L5b).
SELECT '1 Day ' + CONVERT(varchar(16), WorkDay.OpenDate, 120) AS Check_Name, WorkDay.OpenBalanceCashAmount AS Amount,
       WorkDay.CloseSystemCashAmount AS Close_System, WorkDay.CloseLeftCashAmount AS Close_Left
FROM   SalWorkingDay AS WorkDay WHERE WorkDay.BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817'
UNION ALL
SELECT '2 All days: cash received', SUM(Pay.PaymentAmount), NULL, NULL
FROM   SalInvoiceReceiptPayment AS Pay
JOIN   SalInvoiceReceipt AS Receipt ON Receipt.ID = Pay.InvoiceReceiptID
JOIN   GenLkpPaymentMethod AS Method ON Method.ID = Pay.PaymentMethodID
WHERE  Receipt.BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND Method.PaymentMethodName = 'Cash'
UNION ALL
SELECT '3 All days: cash refunded', SUM(Pay.PaymentAmount), NULL, NULL
FROM   SalReturnReceiptPayment AS Pay
JOIN   SalReturnReceipt AS Receipt ON Receipt.ID = Pay.ReturnReceiptID
JOIN   GenLkpPaymentMethod AS Method ON Method.ID = Pay.PaymentMethodID
WHERE  Receipt.BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND Method.PaymentMethodName = 'Cash'
UNION ALL
SELECT '4 All days: opening balances', SUM(OpenBalanceCashAmount), SUM(CloseSystemCashAmount), SUM(CloseLeftCashAmount)
FROM   SalWorkingDay WHERE BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817'
UNION ALL
SELECT '5 All days: cash deposits', SUM(DayLink.DepositAmount), NULL, NULL
FROM   SalBankDepositWorkingDay AS DayLink
JOIN   SalWorkingDay AS WorkDay ON WorkDay.ID = DayLink.WorkingDayID
WHERE  WorkDay.BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817'
ORDER BY Check_Name;

-- Test case: Expected Cash Balance check 26/11 (user question)
-- Purpose  : L5b: cash in and out per working day of the branch (by document date between day openings), with a running total from the newest day back, to find which days make 16,737.80.
-- Expected : Only today's day (500.00 opening, no cash movement) should count.
-- Status   : Executed 26/11 09:20 (38 days; no window of days gives 16,737.80; day 25/11 TO_11000036 still IsClosed = 0 while 26/11 is open; 14 earlier days never closed). Local app DB has the same totals.
WITH Days AS (
    SELECT WorkDay.OpenDate, WorkDay.OpenBalanceCashAmount AS Opening, WorkDay.IsClosed,
           LEAD(WorkDay.OpenDate, 1, '2100-01-01') OVER (ORDER BY WorkDay.OpenDate) AS Next_Open
    FROM   SalWorkingDay AS WorkDay WHERE WorkDay.BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817'
),
Flow AS (
    SELECT Days.OpenDate, Days.Opening, Days.IsClosed,
           ISNULL((SELECT SUM(Pay.PaymentAmount) FROM SalInvoiceReceiptPayment AS Pay
                   JOIN SalInvoiceReceipt AS Receipt ON Receipt.ID = Pay.InvoiceReceiptID
                   JOIN GenLkpPaymentMethod AS Method ON Method.ID = Pay.PaymentMethodID
                   WHERE Receipt.BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND Method.PaymentMethodName = 'Cash'
                     AND Receipt.InvoiceReceiptDate >= Days.OpenDate AND Receipt.InvoiceReceiptDate < Days.Next_Open), 0) AS Cash_In,
           ISNULL((SELECT SUM(Pay.PaymentAmount) FROM SalReturnReceiptPayment AS Pay
                   JOIN SalReturnReceipt AS Receipt ON Receipt.ID = Pay.ReturnReceiptID
                   JOIN GenLkpPaymentMethod AS Method ON Method.ID = Pay.PaymentMethodID
                   WHERE Receipt.BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND Method.PaymentMethodName = 'Cash'
                     AND Receipt.ReturnReceiptDate >= Days.OpenDate AND Receipt.ReturnReceiptDate < Days.Next_Open), 0) AS Cash_Out
    FROM   Days
)
SELECT CONVERT(varchar(16), OpenDate, 120) AS Day_Opened, IsClosed AS Is_Closed, Opening, Cash_In, Cash_Out,
       Cash_In - Cash_Out AS Net_Cash,
       SUM(Cash_In - Cash_Out) OVER (ORDER BY OpenDate DESC ROWS UNBOUNDED PRECEDING) AS Net_From_Newest
FROM   Flow
ORDER BY OpenDate DESC;

-- =====================================================================
-- Section R: Release Regression Run 84   |   2026-12-02   |   Build 1.2.554, Portal 2026.12.2.7
-- =====================================================================

-- Test case: Regression Run 84 baseline (runbook 13.1.6)
-- Purpose  : Today's invoices and returns before the run starts.
-- Expected : Invoices 3, total 257.25, net 236.74, VAT 20.51; returns 0 (Executive Summary at 16:27).
-- Status   : Verified (Run 84 baseline, 16:27, matches the Executive Summary)
SELECT 'Invoices' AS Document_Type, COUNT(*) AS Documents_Count,
       SUM(InvoiceTotalAmount) AS Total_Incl_VAT, SUM(InvoiceBeforeTaxAmount) AS Net_Excl_VAT,
       SUM(InvoiceTaxAmount) AS VAT_Amount, SUM(InvoiceDiscountAmount) AS Discount_Amount
FROM   SalInvoice
WHERE  BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND InvoiceDate >= '2026-12-02'
UNION ALL
SELECT 'Returns', COUNT(*), SUM(ReturnTotalAmount), SUM(ReturnBeforeTaxAmount), SUM(ReturnTaxAmount), SUM(ReturnDiscountAmount)
FROM   SalReturn
WHERE  BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND ReturnDate >= '2026-12-02';

-- Test case: Regression Run 84 baseline (runbook 13.1.6)
-- Purpose  : Today's working day and payments per method before the run.
-- Expected : Opening cash 100.00; Master 157.25, Mada 100.00.
-- Status   : Verified (Run 84 baseline, 16:27, matches the Executive Summary)
SELECT WorkDay.WorkingDayNumber, WorkDay.OpenDate, WorkDay.OpenBalanceCashAmount AS Opening_Cash, WorkDay.IsClosed
FROM   SalWorkingDay WorkDay
WHERE  WorkDay.BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND WorkDay.OpenDate >= '2026-12-02';

SELECT Method.PaymentMethodName AS Payment_Method, SUM(Payment.PaymentAmount) AS Received_Amount
FROM   SalInvoiceReceiptPayment Payment
JOIN   SalInvoiceReceipt   Receipt ON Receipt.ID = Payment.InvoiceReceiptID
JOIN   GenLkpPaymentMethod Method  ON Method.ID  = Payment.PaymentMethodID
WHERE  Receipt.BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND Receipt.InvoiceReceiptDate >= '2026-12-02'
GROUP BY Method.PaymentMethodName;

-- [R3] start
-- Test case: TC-WO-001, TC-WO-010, TC-WO-020, TC-WO-031 (Regression Run 84)
-- Purpose  : WO TO_11000267 header and lines after Car Wash and Tire were added.
-- Expected : WO on 5281DRB, Bay - 01, no price list (branch default); Car Wash 1 x 86.96 + Tire 1 x 434.78; before tax 521.74, tax 78.26, total 600.00.
-- Status   : Executed
SELECT wo.WorkOrderNumber, wo.DocumentStatusID, v.VehiclePlate, wo.PriceListID,
       wo.WorkOrderBeforeTaxAmount, wo.WorkOrderTaxAmount, wo.WorkOrderTotalAmount
FROM   SalWorkOrder wo JOIN AutVehicle v ON v.ID = wo.VehicleID
WHERE  wo.WorkOrderNumber LIKE '%TO_11000267';
SELECT i.ItemName, li.ItemQuantity, li.ItemPrice, li.DefinitionItemPrice, li.ItemBeforeTaxAmount, li.ItemTaxAmount, li.ItemTotalAmount
FROM   SalWorkOrderItem li JOIN SalWorkOrder wo ON wo.ID = li.WorkOrderID JOIN InvItem i ON i.ID = li.ItemID
WHERE  wo.WorkOrderNumber LIKE '%TO_11000267';
-- [R3] end

-- [R4] start
-- Test case: TC-WO-040, TC-WO-050 (Regression Run 84)
-- Purpose  : Invoice created from WO TO_11000267, its number, totals and payment method.
-- Expected : One new invoice, total 600.00, net 521.74, VAT 78.26, paid 600.00 Cash; WO status changes from Open.
-- Status   : Executed
SELECT inv.InvoiceNumber, inv.InvoiceDate, inv.InvoiceBeforeTaxAmount, inv.InvoiceTaxAmount, inv.InvoiceTotalAmount, wo.WorkOrderNumber, wo.DocumentStatusID AS WO_Status
FROM   SalInvoice inv JOIN SalWorkOrderInvoice link ON link.InvoiceID = inv.ID JOIN SalWorkOrder wo ON wo.ID = link.WorkOrderID   -- linking table (FK metadata)
WHERE  wo.WorkOrderNumber LIKE '%TO_11000267';
SELECT m.PaymentMethodName, p.PaymentAmount, r.InvoiceReceiptDate
FROM   SalInvoiceReceiptPayment p JOIN SalInvoiceReceipt r ON r.ID = p.InvoiceReceiptID
JOIN   GenLkpPaymentMethod m ON m.ID = p.PaymentMethodID
WHERE  r.BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND r.InvoiceReceiptDate >= '2026-12-02 16:30';
-- [R4] end

-- [R5] start
-- Test case: TC-WO-070 (Regression Run 84), stock quantity check
-- Purpose  : Store transactions of INV - TO_11000178 and the Tire balance per branch store after the sale.
-- Expected : One Tire row, quantity -1, cost 55.00, DocumentID = invoice ID; store balance before - 1 (before: 8 and 30). Car Wash (service) has no row.
-- Status   : Executed
SELECT i.ItemName, t.StoreID, t.BaseItemQuantity, t.ItemCost, t.DocumentDate, dt.ID AS DocumentTypeID
FROM   InvStoreTransaction t JOIN InvItem i ON i.ID = t.ItemID
JOIN   SalInvoice inv ON inv.ID = t.DocumentID
LEFT JOIN GenLkpDocumentType dt ON dt.ID = t.DocumentTypeID
WHERE  inv.InvoiceNumber = 'INV - TO_11000178';
SELECT t.StoreID, SUM(t.BaseItemQuantity) AS Qty_Now
FROM   InvStoreTransaction t
WHERE  t.ItemID = '420DF5D9-376F-405C-BA38-9D4C53C6A883'   -- Tire - Item
  AND  t.StoreID IN ('621d731d-a397-43a7-aa4d-6dc8be591db7','f833caab-dc19-43e6-8c0e-f36b80763596')
GROUP BY t.StoreID;
-- [R5] end

-- [R6] start
-- Test case: TC-WO-065, TC-POS-005, TC-POS-022, TC-POS-031 (Regression Run 84)
-- Purpose  : Return RTN - TO_11000026 of INV - TO_11000178 and today's totals after it.
-- Expected : Return 600.00 (521.74 + 78.26) refunded in Cash; today: invoices 857.25, returns 600.00, Daily Sales 257.25; Tire back +1 at 55.00.
-- Status   : Executed
SELECT r.ReturnNumber, r.ReturnTotalAmount, r.ReturnBeforeTaxAmount, r.ReturnTaxAmount, r.ReturnDate
FROM   SalReturn r WHERE r.ReturnNumber = 'RTN - TO_11000026';
SELECT m.PaymentMethodName, p.PaymentAmount
FROM   SalReturnReceiptPayment p JOIN SalReturnReceipt rr ON rr.ID = p.ReturnReceiptID JOIN GenLkpPaymentMethod m ON m.ID = p.PaymentMethodID
WHERE  rr.BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND rr.ReturnReceiptDate >= '2026-12-02';
SELECT 'Invoices' AS Doc, COUNT(*) AS Cnt, SUM(InvoiceTotalAmount) AS Total, SUM(InvoiceBeforeTaxAmount) AS Net, SUM(InvoiceTaxAmount) AS VAT
FROM SalInvoice WHERE BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND InvoiceDate >= '2026-12-02'
UNION ALL
SELECT 'Returns', COUNT(*), SUM(ReturnTotalAmount), SUM(ReturnBeforeTaxAmount), SUM(ReturnTaxAmount)
FROM SalReturn WHERE BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND ReturnDate >= '2026-12-02';
SELECT t.StoreID, t.BaseItemQuantity, t.ItemCost, t.DocumentDate FROM InvStoreTransaction t
WHERE t.ItemID = '420DF5D9-376F-405C-BA38-9D4C53C6A883' AND t.DocumentDate >= '2026-12-02 16:30' ORDER BY t.DocumentDate;
-- [R6] end

-- [R7] start
-- Test case: TC-SST-013, TC-SST-038 (Regression Run 84)
-- Purpose  : Reminder setup of QA_SST Oil Change Service (source of Next mileage and Next date).
-- Expected : Interval used by the sticker = ServiceEveryMiles and the period (UI shows +2,000 km and +6 months).
-- Status   : Executed
SELECT i.ItemName, s.ServiceEveryMiles, s.ServiceEveryPeriodTypeID, s.ServiceEveryPeriodTypeValue
FROM   InvItemService s JOIN InvItem i ON i.ID = s.ID   -- one row per service item (shared ID)
WHERE  i.ItemName IN ('QA_SST Oil Change Service', 'Standard Oil Change Service');
-- [R7] end

-- [R8] start
-- Test case: TC-SST-038 (Regression Run 84), WO TO_11000268 payment rounding
-- Purpose  : Invoice of WO TO_11000268 (QA_SST Oil Change Service 50.00) and every payment row on it.
-- Expected : One invoice 50.00; payments add up to the invoice total. Observed: WO total 50.002, first Confirm with 50.00 left 0.002 due.
-- Status   : Executed
SELECT inv.InvoiceNumber, inv.InvoiceTotalAmount, inv.InvoiceBeforeTaxAmount, inv.InvoiceTaxAmount, inv.InvoiceDate
FROM   SalInvoice inv JOIN SalWorkOrderInvoice link ON link.InvoiceID = inv.ID JOIN SalWorkOrder wo ON wo.ID = link.WorkOrderID
WHERE  wo.WorkOrderNumber LIKE '%TO_11000268';
SELECT m.PaymentMethodName, p.PaymentAmount, r.InvoiceReceiptDate
FROM   SalInvoiceReceiptPayment p JOIN SalInvoiceReceipt r ON r.ID = p.InvoiceReceiptID JOIN GenLkpPaymentMethod m ON m.ID = p.PaymentMethodID
WHERE  r.BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND r.InvoiceReceiptDate >= '2026-12-02 17:05';
-- [R8] end

-- [R9] start
-- Test case: TC-VIS-014 (Regression Run 84)
-- Purpose  : Line added from Vehicle Advisory on WO TO_11000269 (1111BBB).
-- Expected : One SalWorkOrderItem row Battery 70Ah, qty 1, 85.00 + 12.75 = 97.75.
-- Status   : Executed
SELECT wo.WorkOrderNumber, i.ItemName, li.ItemQuantity, li.ItemPrice, li.ItemTaxAmount, li.ItemTotalAmount
FROM   SalWorkOrderItem li JOIN SalWorkOrder wo ON wo.ID = li.WorkOrderID JOIN InvItem i ON i.ID = li.ItemID
WHERE  wo.WorkOrderNumber LIKE '%TO_11000269';
-- [R9] end

-- [R10] start
-- Test case: REG-INT-001, REG-APP-003 (Regression Run 84)
-- Purpose  : Customer QA_REG84 Customer and vehicle 8484RGB created in the Portal.
-- Expected : Customer submitted (status 2) with currency 1; vehicle 8484RGB linked to it (AutVehicle.CustomerID).
-- Status   : Executed
SELECT c.CustomerName, c.DocumentStatusID, c.CurrencyID, c.CustomerMobileNumber, v.VehiclePlate, v.DocumentStatusID AS Vehicle_Status
FROM   SalCustomer c LEFT JOIN AutVehicle v ON v.CustomerID = c.ID
WHERE  c.CustomerName = 'QA_REG84 Customer';
-- [R10] end

-- [R11] start
-- Test case: TC-WO-043, TC-WO-047, TC-SOC-039 (Regression Run 84)
-- Purpose  : Invoice of WO TO_11000270 (Car Wash 100.00) paid Cash 40 + Mada 60.
-- Expected : One invoice 100.00; two payment rows Cash 40.00 and Mada 60.00 on the same receipt.
-- Status   : Executed
SELECT inv.InvoiceNumber, inv.InvoiceTotalAmount, m.PaymentMethodName, p.PaymentAmount, r.InvoiceReceiptDate
FROM   SalInvoice inv JOIN SalWorkOrderInvoice link ON link.InvoiceID = inv.ID JOIN SalWorkOrder wo ON wo.ID = link.WorkOrderID
JOIN   SalInvoiceReceiptInvoice ri ON ri.InvoiceID = inv.ID JOIN SalInvoiceReceipt r ON r.ID = ri.InvoiceReceiptID
JOIN   SalInvoiceReceiptPayment p ON p.InvoiceReceiptID = r.ID JOIN GenLkpPaymentMethod m ON m.ID = p.PaymentMethodID
WHERE  wo.WorkOrderNumber LIKE '%TO_11000270';
-- [R11] end

-- [R12] start
-- Test case: TC-WO-071 (Regression Run 84)
-- Purpose  : Store transactions of INV - TO_11000180 (Car Wash service only).
-- Expected : No InvStoreTransaction row for the invoice.
-- Status   : Executed
SELECT COUNT(*) AS Store_Rows
FROM   InvStoreTransaction t JOIN SalInvoice inv ON inv.ID = t.DocumentID
WHERE  inv.InvoiceNumber = 'INV - TO_11000180';
-- [R12] end

-- [R13] start
-- Test case: TC-WO-022, TC-WO-033 (Regression Run 84)
-- Purpose  : WO TO_11000272 Car Wash 100.00 with 10 percent transaction discount: discount base and VAT.
-- Expected : VAT after discount: before discount 86.96, discount 8.70 (10 percent of net), before tax 78.26, tax 11.74, total 90.00.
-- Status   : Executed
SELECT inv.InvoiceNumber, inv.InvoiceBeforeDiscountAmount, inv.InvoiceDiscountAmount, inv.InvoiceBeforeTaxAmount, inv.InvoiceTaxAmount, inv.InvoiceTotalAmount
FROM   SalInvoice inv JOIN SalWorkOrderInvoice link ON link.InvoiceID = inv.ID JOIN SalWorkOrder wo ON wo.ID = link.WorkOrderID
WHERE  wo.WorkOrderNumber LIKE '%TO_11000272';
-- [R13] end

-- [R14] start
-- Test case: TC-WO-060, TC-WO-072 (Regression Run 84)
-- Purpose  : WO TO_11000269 (1111BBB, Battery 70Ah) after Void: status, invoice link and store transactions.
-- Expected : WO cancelled (not Submitted), no invoice, no InvStoreTransaction for it; Battery 70Ah balance unchanged.
-- Status   : Executed
SELECT wo.WorkOrderNumber, wo.DocumentStatusID, (SELECT COUNT(*) FROM SalWorkOrderInvoice l WHERE l.WorkOrderID = wo.ID) AS Invoices,
       (SELECT COUNT(*) FROM InvStoreTransaction t WHERE t.DocumentID = wo.ID) AS Store_Rows
FROM   SalWorkOrder wo WHERE wo.WorkOrderNumber LIKE '%TO_11000269';
SELECT ds.ID, ds.DocumentStatusName FROM GenLkpDocumentStatus ds WHERE ds.ID IN (1, 2, 3, 4);
-- [R14] end

-- [R15] start
-- Test case: TC-WO-021 (Regression Run 84)
-- Purpose  : Customer price list of 4114BDR and the price of QA_INT Service 1114 on each price list.
-- Expected : Customer of 4114BDR has a price list (Main Price List); the WO uses its price, not the branch Default list.
-- Status   : Executed
SELECT v.VehiclePlate, c.CustomerName, c.PriceListID
FROM   AutVehicle v JOIN SalCustomer c ON c.ID = v.CustomerID WHERE v.VehiclePlate = '4114BDR';
SELECT pli.PriceListID, pli.ItemPrice, ROUND(pli.ItemPrice * 1.15, 2) AS Price_Incl_VAT
FROM   SalPriceListItem pli JOIN InvItemUnit u ON u.ID = pli.ItemUnitID JOIN InvItem i ON i.ID = u.ItemID
WHERE  i.ItemName = 'QA_INT Service 1114';
-- [R15] end

-- [R16] start
-- Test case: TC-POS-007, 013, 017, 071, 027, 034, 035, 036 (Regression Run 84, 18:06)
-- Purpose  : All Overview and Executive Summary figures of today from the database.
-- Expected : Same values as the Overview at 17:57 (Daily Sales 597.25, invoices 8, returns 600.00, Output VAT 64.86, Input VAT 0.00, WOs 23 = 1 + 8 + 14, Cash 180.01, Mada 260.00, Master 157.25).
-- Status   : Executed
DECLARE @B UNIQUEIDENTIFIER = 'ff31fb19-e1c3-4f75-834b-7341cfe74817', @D DATE = '2026-12-02';
SELECT 'Invoices' AS Doc, COUNT(*) AS Cnt, SUM(InvoiceTotalAmount) AS Total, SUM(InvoiceBeforeTaxAmount) AS Net, SUM(InvoiceTaxAmount) AS VAT
FROM SalInvoice WHERE BranchID = @B AND CAST(InvoiceDate AS DATE) = @D AND DocumentStatusID = 2
UNION ALL SELECT 'Invoices not submitted', COUNT(*), SUM(InvoiceTotalAmount), NULL, NULL FROM SalInvoice WHERE BranchID = @B AND CAST(InvoiceDate AS DATE) = @D AND DocumentStatusID <> 2
UNION ALL SELECT 'Returns', COUNT(*), SUM(ReturnTotalAmount), SUM(ReturnBeforeTaxAmount), SUM(ReturnTaxAmount) FROM SalReturn WHERE BranchID = @B AND CAST(ReturnDate AS DATE) = @D;
-- Work Orders created today by current status (1 New = Pending, 2 Submitted = Completed, 3 Cancelled = Voided)
SELECT wo.DocumentStatusID, COUNT(*) AS Cnt FROM SalWorkOrder wo
JOIN SalWorkingDay wd ON wd.ID = wo.WorkingDayID WHERE wo.BranchID = @B AND wd.WorkingDayNumber = 'TO_11000043' GROUP BY wo.DocumentStatusID;
-- Payments per method minus refunds per method
SELECT m.PaymentMethodName, SUM(p.PaymentAmount) AS Received,
       ISNULL((SELECT SUM(rp.PaymentAmount) FROM SalReturnReceiptPayment rp JOIN SalReturnReceipt rr ON rr.ID = rp.ReturnReceiptID
               WHERE rr.BranchID = @B AND CAST(rr.ReturnReceiptDate AS DATE) = @D AND rp.PaymentMethodID = m.ID), 0) AS Refunded
FROM SalInvoiceReceiptPayment p JOIN SalInvoiceReceipt r ON r.ID = p.InvoiceReceiptID JOIN GenLkpPaymentMethod m ON m.ID = p.PaymentMethodID
WHERE r.BranchID = @B AND CAST(r.InvoiceReceiptDate AS DATE) = @D GROUP BY m.PaymentMethodName, m.ID;
-- Input VAT: purchase invoices and purchase returns of today
SELECT 'Purchase invoices' AS Doc, COUNT(*) AS Cnt, SUM(InvoiceTaxAmount) AS VAT FROM ProInvoice WHERE BranchID = @B AND CAST(InvoiceDate AS DATE) = @D AND DocumentStatusID = 2
UNION ALL SELECT 'Purchase returns', COUNT(*), SUM(ReturnTaxAmount) FROM ProReturn WHERE BranchID = @B AND CAST(ReturnDate AS DATE) = @D AND DocumentStatusID = 2;
-- [R16] end

-- [R17] start
-- Test case: TC-POS-035, TC-POS-036, TC-POS-029 (Regression Run 84)
-- Purpose  : Purchase invoice PR - TO_11000005 (Air Filter 041, 100.00 + 15.00) and its store transaction.
-- Expected : Input VAT 15.00 today; Air Filter +1 at cost 100.00 in Branch Store; Inventory Value expected +100.00 (UI showed +95.64).
-- Status   : Executed
SELECT pi.InvoiceNumber, pi.InvoiceTaxAmount, i.ItemName, t.StoreID, t.BaseItemQuantity, t.ItemCost
FROM   ProInvoice pi JOIN InvStoreTransaction t ON t.DocumentID = pi.ID JOIN InvItem i ON i.ID = t.ItemID
WHERE  pi.InvoiceNumber = 'PR - TO_11000005';
SELECT SUM(t.BaseItemQuantity) AS Qty_All_Stores, SUM(t.BaseItemQuantity * t.ItemCost) AS Value_Qty_x_Cost
FROM   InvStoreTransaction t JOIN InvItem i ON i.ID = t.ItemID WHERE i.ItemName = 'Air Filter 041';
-- [R17] end

-- [R18] start
-- Test case: TC-POS-019, TC-POS-063 (Regression Run 84, 18:05)
-- Purpose  : Stock status per item and store in the branch stores: Negative (< 0), Out of Stock (= 0), Low (0 < qty <= min), In Stock.
-- Expected : Overview/Inventory tab: 379 rows, In Stock 362, Low 1 (Tire - Item, Branch - 2: 8 <= min 10), Out 16, Negative 0.
-- Status   : Executed
WITH Bal AS (
    SELECT t.StoreID, t.ItemID, SUM(t.BaseItemQuantity) AS Qty
    FROM   InvStoreTransaction t
    WHERE  t.StoreID IN ('621d731d-a397-43a7-aa4d-6dc8be591db7', 'f833caab-dc19-43e6-8c0e-f36b80763596')
    GROUP BY t.StoreID, t.ItemID),
Cls AS (
    SELECT b.*, si.ItemMinQuantity AS MinQty,
           CASE WHEN b.Qty < 0 THEN 'Negative' WHEN b.Qty = 0 THEN 'Out of Stock'
                WHEN si.ItemMinQuantity IS NOT NULL AND b.Qty <= si.ItemMinQuantity THEN 'Low Stock' ELSE 'In Stock' END AS Status_Calc
    FROM   Bal b JOIN InvItem i ON i.ID = b.ItemID AND i.DocumentStatusID = 2
    LEFT JOIN InvStoreItem si ON si.StoreID = b.StoreID AND si.ItemID = b.ItemID)
SELECT Status_Calc, COUNT(*) AS Rows_Cnt FROM Cls GROUP BY Status_Calc
UNION ALL SELECT 'Total', COUNT(*) FROM Cls;
-- [R18] end

-- [R21] start
-- Test case: Executive Summary check of every WO invoice (Regression Run 84, 2026-12-02), done on 2026-12-03 on request
-- Purpose  : Each WO invoice of 02/12 in branch Alshellah, in time order, with the change it should make on the Executive Summary:
--            Daily Sales (incl. VAT) = total, Net Sales = before tax, Output VAT = tax, cost = stock out x cost, Gross Profit = net - cost,
--            Inventory Value = - cost. Running totals give the card after each WO.
-- Expected : Sum of all lines plus the non-WO invoices minus returns = the end-of-day card (R16).
-- Status   : Executed
WITH x AS (
  SELECT inv.InvoiceNumber, wo.WorkOrderNumber, inv.InvoiceDate AS InvTime,
         inv.InvoiceTotalAmount AS Total, inv.InvoiceBeforeTaxAmount AS Net, inv.InvoiceTaxAmount AS VAT,
         ISNULL((SELECT SUM(-t.BaseItemQuantity * t.ItemCost) FROM InvStoreTransaction t WHERE t.DocumentID = inv.ID), 0) AS Cost
  FROM   SalInvoice inv
  JOIN   SalWorkOrderInvoice link ON link.InvoiceID = inv.ID       -- linking table (FK metadata)
  JOIN   SalWorkOrder wo ON wo.ID = link.WorkOrderID
  WHERE  inv.BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND inv.InvoiceDate >= '2026-12-02' AND inv.InvoiceDate < '2026-12-03')
SELECT InvoiceNumber, WorkOrderNumber, CONVERT(varchar(8), InvTime, 108) AS Tm, Total, Net, VAT, Cost, Net - Cost AS GrossProfit,
       SUM(Total) OVER (ORDER BY InvTime) AS Run_Sales, SUM(VAT) OVER (ORDER BY InvTime) AS Run_VAT, SUM(Net - Cost) OVER (ORDER BY InvTime) AS Run_GP
FROM x ORDER BY InvTime;
SELECT 'Non-WO invoices' AS Doc, COUNT(*) AS Cnt, SUM(InvoiceTotalAmount) AS Total, SUM(InvoiceTaxAmount) AS VAT
FROM   SalInvoice inv WHERE inv.BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND inv.InvoiceDate >= '2026-12-02' AND inv.InvoiceDate < '2026-12-03'
  AND  NOT EXISTS (SELECT 1 FROM SalWorkOrderInvoice l WHERE l.InvoiceID = inv.ID);
-- [R21] end

-- [R22] start
-- Test case: Executive Summary check of WO invoices (Regression Run 84), follow-up of R21
-- Purpose  : Store transaction rows of every WO invoice of 02/12 (cost source for Gross Profit and Inventory Value), item type and cost columns.
-- Expected : One row per stock item sold, quantity negative, ItemCost = batch cost; services have no row.
-- Status   : Executed
SELECT inv.InvoiceNumber, i.ItemName, t.BaseItemQuantity, t.ItemCost, t.DocumentDate
FROM   InvStoreTransaction t JOIN InvItem i ON i.ID = t.ItemID
JOIN   SalInvoice inv ON inv.ID = t.DocumentID
WHERE  inv.InvoiceNumber IN ('INV - TO_11000175','INV - TO_11000176','INV - TO_11000177','INV - TO_11000178','INV - TO_11000179',
                             'INV - TO_11000180','INV - TO_11000181','INV - TO_11000182','INV - TO_11000183')
ORDER BY t.DocumentDate;
SELECT inv.InvoiceNumber, i.ItemName, li.*
FROM   SalInvoiceItem li JOIN SalInvoice inv ON inv.ID = li.InvoiceID JOIN InvItem i ON i.ID = li.ItemID
WHERE  inv.InvoiceNumber IN ('INV - TO_11000175','INV - TO_11000176','INV - TO_11000177','INV - TO_11000178','INV - TO_11000179',
                             'INV - TO_11000180','INV - TO_11000181','INV - TO_11000182','INV - TO_11000183')
ORDER BY inv.InvoiceNumber;
-- [R22] end

-- [R23] start
-- Test case: retest of draft e-20261202-014 (paid WO left as open cart after X on Share Options), 2026-12-03, build 1.2.554
-- Purpose  : WO TO_11000280 (5281DRB, Cash 100) and TO_11000281 (8484RGB, Cash 40 + Mada 60): status, invoices and payments; one invoice each expected.
-- Expected : Each WO DocumentStatusID 2, exactly one linked invoice of 100.00, payments add up to 100.00, no second receipt.
-- Status   : Executed
SELECT wo.WorkOrderNumber, wo.DocumentStatusID AS WO_Status, inv.InvoiceNumber, inv.InvoiceTotalAmount, inv.InvoiceDate
FROM   SalWorkOrder wo
LEFT JOIN SalWorkOrderInvoice link ON link.WorkOrderID = wo.ID      -- linking table (FK metadata)
LEFT JOIN SalInvoice inv ON inv.ID = link.InvoiceID
WHERE  wo.WorkOrderNumber IN ('WO - TO_11000280','WO - TO_11000281');
SELECT inv.InvoiceNumber, m.PaymentMethodName, p.PaymentAmount, r.InvoiceReceiptDate
FROM   SalInvoice inv JOIN SalWorkOrderInvoice link ON link.InvoiceID = inv.ID
JOIN   SalInvoiceReceiptInvoice ri ON ri.InvoiceID = inv.ID JOIN SalInvoiceReceipt r ON r.ID = ri.InvoiceReceiptID   -- receipt-invoice linking table
JOIN   SalInvoiceReceiptPayment p ON p.InvoiceReceiptID = r.ID JOIN GenLkpPaymentMethod m ON m.ID = p.PaymentMethodID
JOIN   SalWorkOrder wo ON wo.ID = link.WorkOrderID
WHERE  wo.WorkOrderNumber IN ('WO - TO_11000280','WO - TO_11000281') ORDER BY r.InvoiceReceiptDate;
-- [R23] end

-- ============================================================================================================
-- Section R, Regression Run 89 (Smoke), build 1.2.606, Portal 2026.12.21.2, 2026-12-21, QA - Company, branch Alshellah
-- Run each block in SSMS on the QA - Company database (MacOne_255b989c...).
-- ============================================================================================================

-- [R24] start
-- Test case: TC-WO-001, TC-WO-010, TC-WO-020, TC-WO-031, TC-WO-050, TC-VIS-014 (Regression Run 89)
-- Purpose  : The work orders of the run, their status and the invoice each one made.
-- Expected : 508, 509, 510 status 2 (Submitted) with one invoice each (INV 359 600.00, 360 50.00, 361 25.00);
--            511 (1111BBB, Battery 70Ah), 512 (sticker check) and 514 (8989RGB, REG-INT-001 check) voided (status 3) with no invoice.
-- Status   : Verified (Run 89, 2026-12-21, result matches the screen)
SELECT wo.WorkOrderNumber, wo.DocumentStatusID AS WO_Status, v.VehiclePlate,
       inv.InvoiceNumber, inv.InvoiceBeforeTaxAmount AS Net, inv.InvoiceTaxAmount AS VAT, inv.InvoiceTotalAmount AS Total, inv.InvoiceDate
FROM   SalWorkOrder wo
JOIN   AutVehicle v ON v.ID = wo.VehicleID
LEFT JOIN SalWorkOrderInvoice link ON link.WorkOrderID = wo.ID          -- linking table (FK metadata)
LEFT JOIN SalInvoice inv ON inv.ID = link.InvoiceID
WHERE  wo.WorkOrderNumber IN ('WO - TO_11000508', 'WO - TO_11000509', 'WO - TO_11000510', 'WO - TO_11000511', 'WO - TO_11000512', 'WO - TO_11000514')
ORDER BY wo.WorkOrderNumber;
-- [R24] end

-- [R25] start
-- Test case: TC-WO-031, TC-VIS-014 (Regression Run 89)
-- Purpose  : The lines of the run's work orders (item, quantity, price, net, tax).
-- Expected : 508 Car Wash 1 x 86.96 and Tire - Item 1 x 434.78; 509 QA_SST Oil Change Service 43.48; 510 QA_SST Brake Check 21.74;
--            511 Battery 70Ah 1 x 85.00 + 12.75 (the removed Oil Change line not present).
-- Status   : Verified (Run 89, 2026-12-21, result matches the screen)
SELECT wo.WorkOrderNumber, i.ItemName, li.*
FROM   SalWorkOrderItem li
JOIN   SalWorkOrder wo ON wo.ID = li.WorkOrderID
JOIN   InvItem i ON i.ID = li.ItemID
WHERE  wo.WorkOrderNumber IN ('WO - TO_11000508', 'WO - TO_11000509', 'WO - TO_11000510', 'WO - TO_11000511', 'WO - TO_11000512')
ORDER BY wo.WorkOrderNumber;
-- [R25] end

-- [R26] start
-- Test case: TC-WO-040, TC-PM-011 (Regression Run 89)
-- Purpose  : Every payment line of the run's invoices, with the Tabby details.
-- Expected : INV 359 Cash 600.00; INV 360 Tabby 50.00 with HolderName 'QA Run89 Holder', HolderEmail 'qa.run89@example.com',
--            TabbyPaymentNo 'TB-RUN89-001', ReferenceNo 'REF-RUN89-001', ApprovalCode 'APR-89', CashierNotes 'Smoke Run 89 Tabby';
--            INV 361 Cash 25.00.
-- Status   : Verified (Run 89, 2026-12-21, result matches the screen)
SELECT inv.InvoiceNumber, m.PaymentMethodName, p.PaymentMethodID, p.PaymentAmount, r.InvoiceReceiptDate,
       JSON_VALUE(p.PaymentInfoJson, '$.HolderName')         AS HolderName,
       JSON_VALUE(p.PaymentInfoJson, '$.HolderMobileNumber') AS HolderMobile,
       JSON_VALUE(p.PaymentInfoJson, '$.HolderEmail')        AS HolderEmail,
       JSON_VALUE(p.PaymentInfoJson, '$.TabbyPaymentNo')     AS TabbyPaymentNo,
       JSON_VALUE(p.PaymentInfoJson, '$.ReferenceNo')        AS ReferenceNo,
       JSON_VALUE(p.PaymentInfoJson, '$.ApprovalCode')       AS ApprovalCode,
       JSON_VALUE(p.PaymentInfoJson, '$.CashierNotes')       AS CashierNotes
FROM   SalInvoice inv
JOIN   SalInvoiceReceiptInvoice ri ON ri.InvoiceID = inv.ID                  -- receipt-invoice linking table
JOIN   SalInvoiceReceipt r ON r.ID = ri.InvoiceReceiptID
JOIN   SalInvoiceReceiptPayment p ON p.InvoiceReceiptID = r.ID
JOIN   GenLkpPaymentMethod m ON m.ID = p.PaymentMethodID
WHERE  inv.InvoiceNumber IN ('INV - TO_11000359', 'INV - TO_11000360', 'INV - TO_11000361')
ORDER BY inv.InvoiceNumber;
-- [R26] end

-- [R27] start
-- Test case: TC-WO-070, TC-WO-065 (Regression Run 89), stock quantity check
-- Purpose  : Store rows of the run's invoices and the Tire - Item balance per store.
-- Expected : INV 359: Tire - Item -1 at cost 55.00 in Mohammad Store Branch - 2 (balance 2 -> 1); Car Wash, Oil Change and Brake Check
--            are services with no row; the return of INV 361 (service) adds no row.
-- Status   : Executed (Run 89, 2026-12-21): Tire row and balance as expected; the return of INV 361 added a +1 row for the
--            service QA_SST Brake Check at cost 0 (known, closed draft e-20261120-007)
SELECT inv.InvoiceNumber, i.ItemName, s.StoreName, t.BaseItemQuantity, t.ItemCost, t.DocumentDate
FROM   InvStoreTransaction t
JOIN   InvItem i ON i.ID = t.ItemID
JOIN   InvStore s ON s.ID = t.StoreID
JOIN   SalInvoice inv ON inv.ID = t.DocumentID
WHERE  inv.InvoiceNumber IN ('INV - TO_11000359', 'INV - TO_11000360', 'INV - TO_11000361')
ORDER BY t.DocumentDate;
SELECT s.StoreName, SUM(t.BaseItemQuantity) AS Qty_Now
FROM   InvStoreTransaction t
JOIN   InvStore s ON s.ID = t.StoreID
WHERE  t.ItemID = '420DF5D9-376F-405C-BA38-9D4C53C6A883'      -- Tire - Item
GROUP BY s.StoreName;
-- [R27] end

-- [R28] start
-- Test case: TC-WO-065 (Regression Run 89)
-- Purpose  : Return RTN - TO_11000036 of INV - TO_11000361 and its Cash refund.
-- Expected : Return 25.00 (21.74 + 3.26), one refund line Cash 25.00.
-- Status   : Verified (Run 89, 2026-12-21, result matches the screen)
SELECT r.ReturnNumber, r.ReturnDate, r.ReturnBeforeTaxAmount, r.ReturnTaxAmount, r.ReturnTotalAmount, r.DocumentStatusID
FROM   SalReturn r
WHERE  r.ReturnNumber = 'RTN - TO_11000036';
SELECT rr.ReturnReceiptDate, m.PaymentMethodName, p.PaymentAmount
FROM   SalReturnReceiptPayment p
JOIN   SalReturnReceipt rr ON rr.ID = p.ReturnReceiptID
JOIN   GenLkpPaymentMethod m ON m.ID = p.PaymentMethodID
WHERE  rr.BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND CAST(rr.ReturnReceiptDate AS DATE) = '2026-12-21';
-- [R28] end

-- [R29] start
-- Test case: TC-POS-005, TC-POS-022, TC-POS-031 and the Executive Summary check (Regression Run 89)
-- Purpose  : Today's totals of branch Alshellah from the database, to compare with the Overview and Cash tabs.
-- Expected : Invoices 675.00 (net 586.96, VAT 88.04); returns 25.00 (21.74, 3.26); Daily Sales 650.00, Net 565.22, VAT 84.78;
--            Cash received 625.00, refunded 25.00; Tabby 50.00; cost of goods 55.00, Gross Profit 510.22.
-- Status   : Verified (Run 89, 2026-12-21, result matches the screen)
DECLARE @B UNIQUEIDENTIFIER = 'ff31fb19-e1c3-4f75-834b-7341cfe74817', @D DATE = '2026-12-21';
SELECT 'Invoices' AS Doc, COUNT(*) AS Cnt, SUM(InvoiceTotalAmount) AS Total, SUM(InvoiceBeforeTaxAmount) AS Net, SUM(InvoiceTaxAmount) AS VAT
FROM   SalInvoice WHERE BranchID = @B AND CAST(InvoiceDate AS DATE) = @D AND DocumentStatusID = 2
UNION ALL
SELECT 'Returns', COUNT(*), SUM(ReturnTotalAmount), SUM(ReturnBeforeTaxAmount), SUM(ReturnTaxAmount)
FROM   SalReturn WHERE BranchID = @B AND CAST(ReturnDate AS DATE) = @D;
SELECT m.PaymentMethodName, SUM(p.PaymentAmount) AS Received
FROM   SalInvoiceReceiptPayment p
JOIN   SalInvoiceReceipt r ON r.ID = p.InvoiceReceiptID
JOIN   GenLkpPaymentMethod m ON m.ID = p.PaymentMethodID
WHERE  r.BranchID = @B AND CAST(r.InvoiceReceiptDate AS DATE) = @D
GROUP BY m.PaymentMethodName;
SELECT SUM(-t.BaseItemQuantity * t.ItemCost) AS COGS_Today
FROM   InvStoreTransaction t
JOIN   SalInvoice inv ON inv.ID = t.DocumentID
WHERE  inv.BranchID = @B AND CAST(inv.InvoiceDate AS DATE) = @D;
-- [R29] end

-- ============================================================================================================
-- Section S, Regression Run 90 (Smoke + Core + Full), build 1.2.606, Portal 2026.12.21.2, 2026-12-21, QA - Company, branch Alshellah
-- Run each block in SSMS on the QA - Company database (MacOne_255b989c...).
-- ============================================================================================================

-- [S1] start
-- Test case: TC-WO-001, TC-WO-010, TC-WO-031, TC-WO-040, TC-WO-050 (Regression Run 90)
-- Purpose  : WO - TO_11000515 (5281DRB, Bay - 01), its lines with tax, and invoice INV - TO_11000364 with its payment.
-- Expected : WO status 2 with one invoice 500.30 (net 448.09, VAT 52.21) as on the screen; lines RService, Sticker Item,
--            QA_SST AC Check, Item Price -01; one Cash payment 500.30.
-- Status   : Written
SELECT wo.WorkOrderNumber, wo.DocumentStatusID AS WO_Status, v.VehiclePlate, inv.InvoiceNumber,
       inv.InvoiceBeforeTaxAmount AS Net, inv.InvoiceTaxAmount AS VAT, inv.InvoiceTotalAmount AS Total
FROM   SalWorkOrder wo
JOIN   AutVehicle v ON v.ID = wo.VehicleID
LEFT JOIN SalWorkOrderInvoice link ON link.WorkOrderID = wo.ID
LEFT JOIN SalInvoice inv ON inv.ID = link.InvoiceID
WHERE  wo.WorkOrderNumber = 'WO - TO_11000515';
SELECT i.ItemName, i.ItemTypeID, li.*
FROM   SalWorkOrderItem li
JOIN   SalWorkOrder wo ON wo.ID = li.WorkOrderID
JOIN   InvItem i ON i.ID = li.ItemID
WHERE  wo.WorkOrderNumber = 'WO - TO_11000515';
SELECT inv.InvoiceNumber, m.PaymentMethodName, p.PaymentAmount
FROM   SalInvoice inv
JOIN   SalInvoiceReceiptInvoice ri ON ri.InvoiceID = inv.ID
JOIN   SalInvoiceReceipt r ON r.ID = ri.InvoiceReceiptID
JOIN   SalInvoiceReceiptPayment p ON p.InvoiceReceiptID = r.ID
JOIN   GenLkpPaymentMethod m ON m.ID = p.PaymentMethodID
WHERE  inv.InvoiceNumber = 'INV - TO_11000364';
-- [S1] end

-- [S2] start
-- Test case: TC-WO-070, TC-WO-071, stock quantity check, TC-POS-031 Gross Profit (Regression Run 90)
-- Purpose  : Store rows written by INV - TO_11000364 (products only, at item cost) and today's cost of goods sold.
-- Expected : one Stock Out row per product line at its cost, no row for the services; Inventory Value fell by 162.00 on the
--            dashboard, so the cost of the rows should add up to 162.00; Gross Profit = Net Sales - COGS.
-- Status   : Written
SELECT inv.InvoiceNumber, i.ItemName, s.StoreName, t.BaseItemQuantity, t.ItemCost, t.BaseItemQuantity * t.ItemCost AS CostValue
FROM   InvStoreTransaction t
JOIN   InvItem i ON i.ID = t.ItemID
JOIN   InvStore s ON s.ID = t.StoreID
JOIN   SalInvoice inv ON inv.ID = t.DocumentID
WHERE  inv.InvoiceNumber = 'INV - TO_11000364';
DECLARE @B UNIQUEIDENTIFIER = 'ff31fb19-e1c3-4f75-834b-7341cfe74817', @D DATE = '2026-12-21';
SELECT SUM(-t.BaseItemQuantity * t.ItemCost) AS COGS_Today
FROM   InvStoreTransaction t
JOIN   SalInvoice inv ON inv.ID = t.DocumentID
WHERE  inv.BranchID = @B AND CAST(inv.InvoiceDate AS DATE) = @D;
-- [S2] end

-- [S3] start
-- Test case: stock quantity check after INV - TO_11000364, TC-POS-019, TC-POS-017, TC-POS-071 (Regression Run 90)
-- Purpose  : Current quantity per store of Sticker Item and Item Price -01 (running total of InvStoreTransaction), and today's
--            work orders of branch Alshellah by status.
-- Expected : Sticker Item in Mohammad store - Branch Store = 44 as on the Inventory tab; WOs today 9 (6 status 2, 3 status 3).
-- Status   : Written
SELECT i.ItemName, s.StoreName, SUM(t.BaseItemQuantity) AS Qty_Now
FROM   InvStoreTransaction t
JOIN   InvItem i ON i.ID = t.ItemID
JOIN   InvStore s ON s.ID = t.StoreID
WHERE  i.ItemName IN ('Sticker Item', 'Item Price -01')
GROUP BY i.ItemName, s.StoreName
ORDER BY i.ItemName, s.StoreName;
SELECT wo.DocumentStatusID, COUNT(*) AS WOs
FROM   SalWorkOrder wo
WHERE  wo.BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND CAST(wo.WorkOrderDate AS DATE) = '2026-12-21'
GROUP BY wo.DocumentStatusID;
-- [S3] end

-- [S4] start
-- Test case: TC-PM-011, TC-PM-017, TC-PM-022, TC-PM-024, TC-WO-063 (Regression Run 90)
-- Purpose  : WO - TO_11000429 (5282GZT, opened 18/12/2026 by the tool, completed today) and the two payment lines of
--            INV - TO_11000365 with the Tabby details saved in PaymentInfoJson.
-- Expected : WO date 2026-12-18, invoice date 2026-12-21, total 302.36; Tabby 200.00 with HolderName 'عميل تابي - QA #90',
--            HolderMobileNumber with 771367208, HolderEmail 'qa.run90@example.com', TabbyPaymentNo 'TB-RUN90-001',
--            ReferenceNo 'REF-RUN90/001', ApprovalCode 'APR-90', CashierNotes 'ملاحظة: دفعة جزئية & Run 90'; Cash 102.36.
-- Status   : Written
SELECT wo.WorkOrderNumber, wo.WorkOrderDate, wo.DocumentStatusID, inv.InvoiceNumber, inv.InvoiceDate, inv.InvoiceTotalAmount
FROM   SalWorkOrder wo
LEFT JOIN SalWorkOrderInvoice link ON link.WorkOrderID = wo.ID
LEFT JOIN SalInvoice inv ON inv.ID = link.InvoiceID
WHERE  wo.WorkOrderNumber = 'WO - TO_11000429';
SELECT m.PaymentMethodName, p.PaymentAmount, j.[key], j.[value]
FROM   SalInvoice inv
JOIN   SalInvoiceReceiptInvoice ri ON ri.InvoiceID = inv.ID
JOIN   SalInvoiceReceipt r ON r.ID = ri.InvoiceReceiptID
JOIN   SalInvoiceReceiptPayment p ON p.InvoiceReceiptID = r.ID
JOIN   GenLkpPaymentMethod m ON m.ID = p.PaymentMethodID
OUTER APPLY OPENJSON(p.PaymentInfoJson) j
WHERE  inv.InvoiceNumber = 'INV - TO_11000365'
ORDER BY m.PaymentMethodName;
-- [S4] end

-- [S5] start
-- Test case: TC-WO-065, TC-POS-005, TC-POS-022, TC-POS-031, TC-POS-034, TC-POS-043, TC-POS-046, Executive Summary (Regression Run 90)
-- Purpose  : Return RTN - TO_11000037 of INV - TO_11000366 with its Cash refund, and today's totals of branch Alshellah
--            after the Run 90 documents (INV 364, 365, 366 and RTN 37).
-- Expected : RTN 37 = 40.00 (34.78 + 5.22), refund Cash 40.00; invoices 8 = 1,918.28 (net 1,707.19, VAT 211.09)... minus returns
--            65.00 (56.52, 8.48) gives Daily Sales 1,853.28, Net 1,637.63 (Overview), Output VAT 215.65 after returns;
--            COGS today 85.00 (55.00 + 30.00 Item Price - 02), Gross Profit 1,552.63 as on the Executive Summary.
-- Status   : Written
SELECT r.ReturnNumber, r.ReturnDate, r.ReturnBeforeTaxAmount, r.ReturnTaxAmount, r.ReturnTotalAmount, r.DocumentStatusID
FROM   SalReturn r
WHERE  r.ReturnNumber = 'RTN - TO_11000037';
DECLARE @B5 UNIQUEIDENTIFIER = 'ff31fb19-e1c3-4f75-834b-7341cfe74817', @D5 DATE = '2026-12-21';
SELECT 'Invoices' AS Doc, COUNT(*) AS Cnt, SUM(InvoiceTotalAmount) AS Total, SUM(InvoiceBeforeTaxAmount) AS Net, SUM(InvoiceTaxAmount) AS VAT
FROM   SalInvoice WHERE BranchID = @B5 AND CAST(InvoiceDate AS DATE) = @D5 AND DocumentStatusID = 2
UNION ALL
SELECT 'Returns', COUNT(*), SUM(ReturnTotalAmount), SUM(ReturnBeforeTaxAmount), SUM(ReturnTaxAmount)
FROM   SalReturn WHERE BranchID = @B5 AND CAST(ReturnDate AS DATE) = @D5;
SELECT m.PaymentMethodName, SUM(p.PaymentAmount) AS Refunded
FROM   SalReturnReceiptPayment p
JOIN   SalReturnReceipt rr ON rr.ID = p.ReturnReceiptID
JOIN   GenLkpPaymentMethod m ON m.ID = p.PaymentMethodID
WHERE  rr.BranchID = @B5 AND CAST(rr.ReturnReceiptDate AS DATE) = @D5
GROUP BY m.PaymentMethodName;
SELECT inv.InvoiceNumber, i.ItemName, t.BaseItemQuantity, t.ItemCost
FROM   InvStoreTransaction t
JOIN   InvItem i ON i.ID = t.ItemID
JOIN   SalInvoice inv ON inv.ID = t.DocumentID
WHERE  inv.BranchID = @B5 AND CAST(inv.InvoiceDate AS DATE) = @D5
ORDER BY inv.InvoiceNumber;
-- [S5] end

-- [S6] start
-- Test case: TC-VIS-014, TC-WO-043, TC-PM-034, TC-WO-072 (Regression Run 90)
-- Purpose  : WO - TO_11000517 (1111BBB, Battery 70Ah from VIS + RService) paid Cash 100.00 + Credit Card Visa 97.75, and
--            WO - TO_11000518 (Sticker Item) voided: status 3, no invoice and no store row.
-- Expected : 517 status 2 with one invoice 197.75; payments Cash 100.00 and Credit Card 97.75 with CreditCardTypeID of Visa,
--            masked CardNumber and TransactionNo TX-RUN90-01; 518 status 3, no invoice, no InvStoreTransaction row.
-- Status   : Written
SELECT wo.WorkOrderNumber, wo.DocumentStatusID, inv.InvoiceNumber, inv.InvoiceTotalAmount, i.ItemName, li.ItemQuantity, li.ItemPrice
FROM   SalWorkOrder wo
LEFT JOIN SalWorkOrderInvoice link ON link.WorkOrderID = wo.ID
LEFT JOIN SalInvoice inv ON inv.ID = link.InvoiceID
LEFT JOIN SalWorkOrderItem li ON li.WorkOrderID = wo.ID
LEFT JOIN InvItem i ON i.ID = li.ItemID
WHERE  wo.WorkOrderNumber IN ('WO - TO_11000517', 'WO - TO_11000518')
ORDER BY wo.WorkOrderNumber;
SELECT m.PaymentMethodName, p.PaymentAmount, j.[key], j.[value]
FROM   SalWorkOrder wo
JOIN   SalWorkOrderInvoice link ON link.WorkOrderID = wo.ID
JOIN   SalInvoiceReceiptInvoice ri ON ri.InvoiceID = link.InvoiceID
JOIN   SalInvoiceReceipt r ON r.ID = ri.InvoiceReceiptID
JOIN   SalInvoiceReceiptPayment p ON p.InvoiceReceiptID = r.ID
JOIN   GenLkpPaymentMethod m ON m.ID = p.PaymentMethodID
OUTER APPLY OPENJSON(p.PaymentInfoJson) j
WHERE  wo.WorkOrderNumber = 'WO - TO_11000517';
SELECT COUNT(*) AS StoreRows_WO518
FROM   InvStoreTransaction t
JOIN   SalWorkOrder wo ON wo.ID = t.DocumentID
WHERE  wo.WorkOrderNumber = 'WO - TO_11000518';
-- [S6] end

-- [S7] start
-- Test case: TC-CPR-003 Company Profile (Regression Run 90)
-- Purpose  : Company record shown on Company Profile > Information (name, VAT number, address, contact).
-- Expected : QA - Company, Automotive, VAT 312345678912333, Saudi Arabia, jedah, jedah 1, 12332, Jedah Street, 1233, maca,
--            966512225477 as on the screen.
-- Status   : Written
SELECT j.[key] AS Field, j.[value] AS Value                 -- one row per column of the company record
FROM   OPENJSON((SELECT TOP 1 * FROM GenCompany FOR JSON PATH, WITHOUT_ARRAY_WRAPPER)) j
WHERE  j.[value] IS NOT NULL AND j.[key] NOT LIKE '%ID';
-- [S7] end

-- [S8] start
-- Test case: TC-WOR-003 Work Order Detail report count (Regression Run 90)
-- Purpose  : Work orders of vehicle 1111BBB dated 21/11/2026 to 21/12/2026, to compare with the 36 pages of the report.
-- Expected : 36 work orders, the last two WO - TO_11000517 (status 2, 197.75) and WO - TO_11000518 (status 3).
-- Status   : Written
SELECT COUNT(*) AS WOs_1111BBB, MIN(wo.WorkOrderDate) AS FirstWO, MAX(wo.WorkOrderDate) AS LastWO
FROM   SalWorkOrder wo
JOIN   AutVehicle v ON v.ID = wo.VehicleID
WHERE  v.VehiclePlate = '1111BBB' AND CAST(wo.WorkOrderDate AS DATE) BETWEEN '2026-11-21' AND '2026-12-21';
SELECT x.DocumentStatusID, x.Lines, COUNT(*) AS WOs
FROM  (SELECT wo.DocumentStatusID,
              CASE WHEN EXISTS (SELECT 1 FROM SalWorkOrderItem li WHERE li.WorkOrderID = wo.ID) THEN 'has lines' ELSE 'no lines' END AS Lines
       FROM   SalWorkOrder wo
       JOIN   AutVehicle v ON v.ID = wo.VehicleID
       WHERE  v.VehiclePlate = '1111BBB' AND CAST(wo.WorkOrderDate AS DATE) BETWEEN '2026-11-21' AND '2026-12-21') x
GROUP BY x.DocumentStatusID, x.Lines;
-- [S8] end

-- [S9] start
-- Test case: TC-IFP-016, TC-IFS-009 (Regression Run 90)
-- Purpose  : The two items made on My items > New item: QA Run90 Product (TO_11000015, General, New Items, Each, 15 %, 57.50)
--            and QA Run90 Service (TO_11000016, Services Group, Each, 15 %, 46.00); and the price tables that hold their price.
-- Expected : both in InvItem, active, taxable, with their type (1 product, 2 service); a price row 50.00 / 40.00 net
--            (57.50 / 46.00 with VAT) in the price list table.
-- Status   : Written
SELECT i.ItemNumber, j.[key] AS Field, j.[value] AS Value     -- one row per filled column of each new item
FROM   InvItem i
CROSS APPLY OPENJSON((SELECT i2.* FROM InvItem i2 WHERE i2.ID = i.ID FOR JSON PATH, WITHOUT_ARRAY_WRAPPER)) j
WHERE  i.ItemNumber IN ('TO_11000015', 'TO_11000016') AND j.[value] IS NOT NULL AND j.[key] NOT IN ('ID')
ORDER BY i.ItemNumber;
SELECT t.name AS PriceTable FROM sys.tables t WHERE t.name LIKE '%Price%' ORDER BY t.name;   -- metadata: where prices are kept
SELECT i.ItemNumber, x.js AS PriceListItemRow                   -- price rows that point to the new items (column names not assumed)
FROM   InvItem i
CROSS APPLY (SELECT (SELECT p.* FOR JSON PATH, WITHOUT_ARRAY_WRAPPER) AS js FROM SalPriceListItem p) x
WHERE  i.ItemNumber IN ('TO_11000015', 'TO_11000016') AND x.js LIKE '%' + CAST(i.ID AS VARCHAR(36)) + '%';
-- [S9] end

-- [S10] start
-- Test case: TC-OB-017 Opening Balance submit (Regression Run 90), stock quantity check
-- Purpose  : Store rows of QA Run90 Product (TO_11000015) after OP - TO_11000023 (Mohammad store - Branch Store, 5 x 30.00).
-- Expected : one +5 row at ItemCost 30.00 in Mohammad store - Branch Store, running total 5.
-- Status   : Written
SELECT s.StoreName, t.BaseItemQuantity, t.ItemCost, t.DocumentDate, t.DocumentTypeID,
       SUM(t.BaseItemQuantity) OVER (PARTITION BY t.StoreID ORDER BY t.DocumentDate) AS RunningQty
FROM   InvStoreTransaction t
JOIN   InvItem i ON i.ID = t.ItemID
JOIN   InvStore s ON s.ID = t.StoreID
WHERE  i.ItemNumber = 'TO_11000015';
-- [S10] end

-- ============================================================================================================
-- Section R, Regression Run 91 (Smoke + Core + Full), build 1.2.606, Portal 2026.12.21.2, 2026-12-22, QA - Company, branch Alshellah
-- ============================================================================================================

-- [R30] start
-- Test case: TC-POS-022, TC-CD-025, REG-APP-002 (Regression Run 91), user request 2026-12-22: check the money of the days not closed
-- Purpose  : Every working day of branch Alshellah that is not closed, with its opening cash, cash received (each payment once),
--            cash refunded and net, oldest first, with a running total; then the grand total = Expected Cash Balance.
-- Expected : Grand total = Expected Cash Balance on the POS Dashboard (21,993.66 at 01:29 after day 13/11 was closed with 406.50
--            deposited and day TO_11000058 opened with 500.00; before: 21,900.16).
-- Status   : Written, Executed and Verified 22/12/2026 in SSMS (Regression Run 91)
WITH OpenDays AS (
    SELECT w.ID, w.WorkingDayNumber, w.OpenBalanceCashAmount
    FROM   SalWorkingDay w JOIN GenBranch b ON b.ID = w.BranchID
    WHERE  b.BranchName = 'Alshellah' AND w.IsClosed = 0
),
CashIn AS (
    SELECT DISTINCT p.ID, p.PaymentAmount, i.WorkingDayID
    FROM   SalInvoiceReceiptPayment p
    JOIN   SalInvoiceReceiptInvoice ri ON ri.InvoiceReceiptID = p.InvoiceReceiptID        -- receipt-invoice linking table
    JOIN   SalInvoice i ON i.ID = ri.InvoiceID
    JOIN   GenLkpPaymentMethod m ON m.ID = p.PaymentMethodID
    WHERE  m.PaymentMethodName = 'Cash'
),
CashOut AS (
    SELECT DISTINCT p.ID, p.PaymentAmount, r.WorkingDayID
    FROM   SalReturnReceiptPayment p
    JOIN   SalReturnReceiptReturn rr ON rr.ReturnReceiptID = p.ReturnReceiptID            -- receipt-return linking table
    JOIN   SalReturn r ON r.ID = rr.ReturnID
    JOIN   GenLkpPaymentMethod m ON m.ID = p.PaymentMethodID
    WHERE  m.PaymentMethodName = 'Cash'
),
Dep AS (
    SELECT d.WorkingDayID, SUM(d.DepositAmount) AS Amount
    FROM   SalBankDepositWorkingDay d                                                  -- deposit-working day linking table
    GROUP BY d.WorkingDayID
),
PerDay AS (
    SELECT d.WorkingDayNumber, w.OpenDate,
           d.OpenBalanceCashAmount                                                   AS Opening,
           ISNULL((SELECT SUM(PaymentAmount) FROM CashIn  c WHERE c.WorkingDayID = d.ID), 0) AS CashIn,
           ISNULL((SELECT SUM(PaymentAmount) FROM CashOut c WHERE c.WorkingDayID = d.ID), 0) AS CashOut,
           ISNULL((SELECT Amount FROM Dep x WHERE x.WorkingDayID = d.ID), 0)                AS Deposited
    FROM   OpenDays d JOIN SalWorkingDay w ON w.ID = d.ID
)
SELECT WorkingDayNumber, CONVERT(varchar(10), OpenDate, 120) AS Opened, Opening, CashIn, CashOut, Deposited,
       Opening + CashIn - CashOut - Deposited AS DayNet,
       SUM(Opening + CashIn - CashOut - Deposited) OVER (ORDER BY OpenDate, WorkingDayNumber) AS RunningTotal
INTO   #R30
FROM   PerDay;
SELECT COUNT(*) AS OpenDays, SUM(Opening) AS Openings, SUM(CashIn) AS CashIn, SUM(CashOut) AS CashOut, SUM(Deposited) AS Deposited,
       SUM(Opening + CashIn - CashOut - Deposited)               AS A_AllOpenings_In_Out_Dep,
       500 + SUM(CashIn - CashOut - Deposited)                   AS B_TodayOpening_In_Out_Dep,
       500 + SUM(CashIn - CashOut)                               AS C_TodayOpening_In_Out
FROM   #R30;
SELECT * FROM #R30 ORDER BY Opened, WorkingDayNumber;
DROP TABLE #R30;
-- [R30] end

-- [R31] start
-- Test case: TC-WO-001, 010, 012, 013, 031, 033, 040, 050, 072, TC-WO-004, TC-VIS-014, TC-SPD-004, TC-ITD-010 (Regression Run 91)
-- Purpose  : The work orders of Run 91 (WO - TO_11000524 to 533), their status, vehicle and invoice.
-- Expected : 524 (5281DRB) INV 369 799.99; 525 (5282GZT) INV 370 202.35; 526 (5281DRB) INV 371 40.00; 527 (1111BBB) INV 372 197.75;
--            528 voided; 529 (5281DRB) INV 373 90.00; 530 (9191RGB) INV 374 100.00; 531 (5282GZT) INV 375 260.00; 532 voided; 533 deleted or empty.
-- Status   : Written, Executed and Verified 22/12/2026 in SSMS (Regression Run 91)
SELECT wo.WorkOrderNumber, wo.DocumentStatusID AS WO_Status, v.VehiclePlate,
       inv.InvoiceNumber, inv.InvoiceBeforeTaxAmount AS Net, inv.InvoiceDiscountAmount AS Disc, inv.InvoiceTaxAmount AS VAT, inv.InvoiceTotalAmount AS Total
FROM   SalWorkOrder wo
JOIN   AutVehicle v ON v.ID = wo.VehicleID
LEFT JOIN SalWorkOrderInvoice link ON link.WorkOrderID = wo.ID          -- linking table (FK metadata)
LEFT JOIN SalInvoice inv ON inv.ID = link.InvoiceID
WHERE  wo.WorkOrderNumber BETWEEN 'WO - TO_11000524' AND 'WO - TO_11000533'
ORDER BY wo.WorkOrderNumber;
-- [R31] end

-- [R32] start
-- Test case: TC-WO-040, 043, TC-PM-011, 017, 020, 022, 024, 028 (Regression Run 91), and the card number masking of draft e-20261221-011
-- Purpose  : Every payment line of the Run 91 invoices with its method and details (Tabby Arabic text, Credit Card number, Tasheel).
-- Expected : INV 369 Cash 799.99; 370 Tabby 150.00 (Holder 'عميل تابي - QA #91', notes 'ملاحظة: دفعة جزئية & Run 91') + Cash 52.35;
--            371 Cash 40; 372 Cash 100 + Credit Card Visa 97.75 (card number masked?); 373 Cash 90; 374 Tasheel 100; 375 Cash 260.
-- Status   : Written, Executed and Verified 22/12/2026 in SSMS (Regression Run 91)
SELECT inv.InvoiceNumber, m.PaymentMethodName, p.PaymentMethodID, p.PaymentAmount,
       JSON_VALUE(p.PaymentInfoJson, '$.HolderName')   AS HolderName,
       JSON_VALUE(p.PaymentInfoJson, '$.CashierNotes') AS CashierNotes,
       JSON_VALUE(p.PaymentInfoJson, '$.ReferenceNo')  AS ReferenceNo,
       JSON_VALUE(p.PaymentInfoJson, '$.CardNumber')   AS CardNumber,
       p.PaymentInfoJson
FROM   SalInvoice inv
JOIN   SalInvoiceReceiptInvoice ri ON ri.InvoiceID = inv.ID                  -- receipt-invoice linking table
JOIN   SalInvoiceReceipt r ON r.ID = ri.InvoiceReceiptID
JOIN   SalInvoiceReceiptPayment p ON p.InvoiceReceiptID = r.ID
JOIN   GenLkpPaymentMethod m ON m.ID = p.PaymentMethodID
WHERE  inv.InvoiceNumber BETWEEN 'INV - TO_11000369' AND 'INV - TO_11000376'
ORDER BY inv.InvoiceNumber, m.PaymentMethodName;
-- [R32] end

-- [R33] start
-- Test case: TC-WO-070, 071, TC-WO-065, TC-POS-031, TC-POS-029 (Regression Run 91), stock and cost check
-- Purpose  : Store rows written by the Run 91 invoices and the return (item, store, quantity, cost), to explain Gross Profit
--            (screen implies cost 140.00) against Inventory Value (fell 95.00: Tire 55 + Item Price - 02 30 + Battery 10).
-- Expected : products only: Tire - Item -1, Item Price - 02 -1, Battery 70Ah -1, Sticker Item -1; services no row.
-- Status   : Written, Executed and Verified 22/12/2026 in SSMS (Regression Run 91)
SELECT inv.InvoiceNumber, i.ItemName, s.StoreName, t.BaseItemQuantity, t.ItemCost, -t.BaseItemQuantity * t.ItemCost AS CostOut, t.DocumentDate
FROM   InvStoreTransaction t
JOIN   InvItem i ON i.ID = t.ItemID
JOIN   InvStore s ON s.ID = t.StoreID
JOIN   SalInvoice inv ON inv.ID = t.DocumentID
WHERE  inv.InvoiceNumber BETWEEN 'INV - TO_11000369' AND 'INV - TO_11000376'
ORDER BY t.DocumentDate;
-- [R33] end

-- [R34] start
-- Test case: TC-WO-065, TC-POS-046, TC-PM-029 (Regression Run 91)
-- Purpose  : Return RTN - TO_11000038 of INV - TO_11000371 and its Cash refund.
-- Expected : 34.78 + 5.22 = 40.00, one Cash refund line 40.00.
-- Status   : Written, Executed and Verified 22/12/2026 in SSMS (Regression Run 91)
SELECT r.ReturnNumber, r.ReturnDate, r.ReturnBeforeTaxAmount, r.ReturnTaxAmount, r.ReturnTotalAmount, r.DocumentStatusID,
       (SELECT SUM(p.PaymentAmount) FROM SalReturnReceiptPayment p JOIN SalReturnReceiptReturn rr ON rr.ReturnReceiptID = p.ReturnReceiptID WHERE rr.ReturnID = r.ID) AS Refunded
FROM   SalReturn r
WHERE  r.ReturnNumber = 'RTN - TO_11000038';
-- [R34] end

-- [R35] start
-- Test case: TC-POS-005, 013, 022, 023, 027, 034, 036, 043, 058, 074, TC-PM-026, 028 (Regression Run 91)
-- Purpose  : Totals of 22/12/2026 for branch Alshellah: invoices, returns, payments per method, cost of goods.
-- Expected : Daily Sales 1,650.09 at the end of the sale flow (7 invoices 1,690.09 minus return 40.00) once INV 375 is in;
--            cash 1,252.34 received, 40.00 refunded; Tabby 150.00, Credit Card 97.75, Tasheel 100.00.
-- Status   : Written, Executed and Verified 22/12/2026 in SSMS (Regression Run 91)
DECLARE @B91 UNIQUEIDENTIFIER = 'ff31fb19-e1c3-4f75-834b-7341cfe74817', @D91 DATE = '2026-12-22';
SELECT 'Invoices' AS Doc, COUNT(*) AS Cnt, SUM(InvoiceTotalAmount) AS Total, SUM(InvoiceBeforeTaxAmount) AS Net, SUM(InvoiceTaxAmount) AS VAT
FROM   SalInvoice WHERE BranchID = @B91 AND CAST(InvoiceDate AS DATE) = @D91 AND DocumentStatusID = 2
UNION ALL
SELECT 'Returns', COUNT(*), SUM(ReturnTotalAmount), SUM(ReturnBeforeTaxAmount), SUM(ReturnTaxAmount)
FROM   SalReturn WHERE BranchID = @B91 AND CAST(ReturnDate AS DATE) = @D91;
SELECT m.PaymentMethodName, SUM(p.PaymentAmount) AS Received
FROM   SalInvoiceReceiptPayment p
JOIN   SalInvoiceReceipt r ON r.ID = p.InvoiceReceiptID
JOIN   GenLkpPaymentMethod m ON m.ID = p.PaymentMethodID
WHERE  r.BranchID = @B91 AND CAST(r.InvoiceReceiptDate AS DATE) = @D91
GROUP BY m.PaymentMethodName;
SELECT SUM(-t.BaseItemQuantity * t.ItemCost) AS COGS_Today
FROM   InvStoreTransaction t JOIN SalInvoice inv ON inv.ID = t.DocumentID
WHERE  inv.BranchID = @B91 AND CAST(inv.InvoiceDate AS DATE) = @D91;
-- [R35] end

-- [R36] start
-- Test case: TC-IFP-016, TC-OB-017, TC-OB-022, TC-OB-023 (Regression Run 91), stock quantity check
-- Purpose  : The new product QA Run91 Product (TO_11000017) in InvItem, its price row, and its store rows after OP - TO_11000024.
-- Expected : InvItem row (product, active, taxable); price row 50.00 net (57.50 with VAT); one +5 row at 30.00 in Mohammad store - Branch Store.
-- Status   : Written, Executed and Verified 22/12/2026 in SSMS (Regression Run 91)
SELECT i.ItemNumber, j.[key] AS Field, j.[value] AS Value
FROM   InvItem i
CROSS APPLY OPENJSON((SELECT i2.* FROM InvItem i2 WHERE i2.ID = i.ID FOR JSON PATH, WITHOUT_ARRAY_WRAPPER)) j
WHERE  i.ItemNumber = 'TO_11000017' AND j.[value] IS NOT NULL AND j.[key] NOT IN ('ID');
SELECT i.ItemNumber, x.js AS PriceListItemRow
FROM   InvItem i
CROSS APPLY (SELECT (SELECT p.* FOR JSON PATH, WITHOUT_ARRAY_WRAPPER) AS js FROM SalPriceListItem p) x
WHERE  i.ItemNumber = 'TO_11000017' AND x.js LIKE '%' + CAST(i.ID AS VARCHAR(36)) + '%';
SELECT s.StoreName, t.BaseItemQuantity, t.ItemCost, t.DocumentDate
FROM   InvStoreTransaction t JOIN InvItem i ON i.ID = t.ItemID JOIN InvStore s ON s.ID = t.StoreID
WHERE  i.ItemNumber = 'TO_11000017';
-- [R36] end

-- [R37] start
-- Test case: TC-WO-004, TC-VEH-015, REG-INT-001, TC-MIL-011 (Regression Run 91)
-- Purpose  : Vehicle 9191RGB made in the app (KIA SPORTAGE 2026, customer QA_REG89 Customer) and the mileage of WO 524 on 5281DRB.
-- Expected : AutVehicle row 9191RGB with its customer and year 2026; WO 524 mileage 53000.
-- Status   : Written, Executed and Verified 22/12/2026 in SSMS (Regression Run 91)
SELECT v.VehiclePlate, v.VehicleVin, v.VehicleYear, c.CustomerName, v.DocumentStatusID
FROM   AutVehicle v LEFT JOIN SalCustomer c ON c.ID = v.CustomerID
WHERE  v.VehiclePlate IN ('9191RGB', '9292RGB');
SELECT wo.WorkOrderNumber, j.[key] AS Field, j.[value] AS Value
FROM   SalWorkOrder wo
CROSS APPLY OPENJSON((SELECT w2.* FROM SalWorkOrder w2 WHERE w2.ID = wo.ID FOR JSON PATH, WITHOUT_ARRAY_WRAPPER)) j
WHERE  wo.WorkOrderNumber = 'WO - TO_11000524' AND j.[key] LIKE '%ileage%';
-- [R37] end

-- [R38] start
-- Test case: TC-WOR-003 Work Order Detail report count (Regression Run 91)
-- Purpose  : Work orders of vehicle 5282GZT dated 22/11/2026 to 22/12/2026, to compare with the 30 pages of the report.
-- Expected : 30 work orders with lines (one page per WO), the rest without lines or voided.
-- Status   : Written, Executed and Verified 22/12/2026 in SSMS (Regression Run 91)
SELECT x.DocumentStatusID, x.Lines, COUNT(*) AS WOs
FROM  (SELECT wo.DocumentStatusID,
              CASE WHEN EXISTS (SELECT 1 FROM SalWorkOrderItem li WHERE li.WorkOrderID = wo.ID) THEN 'has lines' ELSE 'no lines' END AS Lines
       FROM   SalWorkOrder wo
       JOIN   AutVehicle v ON v.ID = wo.VehicleID
       WHERE  v.VehiclePlate = '5282GZT' AND CAST(wo.WorkOrderDate AS DATE) BETWEEN '2026-11-22' AND '2026-12-22') x
GROUP BY x.DocumentStatusID, x.Lines;
-- [R38] end

-- [R39] start
-- Test case: TC-RPE-006 Inventory Balance report (Regression Run 91)
-- Purpose  : Store rows of Sticker Item (TO_11000008) in Mohammad store - Branch Store, with the running total.
-- Expected : balance 55 before 22/11/2026, then -2, -2, -1, -2, -3, -1, -1 = 43 on 22/12/2026 (report closing balance 43).
-- Status   : Written, Executed and Verified 22/12/2026 in SSMS (Regression Run 91)
SELECT s.StoreName, CONVERT(varchar(10), t.DocumentDate, 120) AS DocDate, t.BaseItemQuantity, t.ItemCost,
       SUM(t.BaseItemQuantity) OVER (PARTITION BY t.StoreID ORDER BY t.DocumentDate ROWS UNBOUNDED PRECEDING) AS RunningQty
FROM   InvStoreTransaction t JOIN InvItem i ON i.ID = t.ItemID JOIN InvStore s ON s.ID = t.StoreID
WHERE  i.ItemNumber = 'TO_11000008'
ORDER BY s.StoreName, t.DocumentDate;
-- [R39] end

-- [R40] start
-- Test case: TC-CUS-004, TC-MOB-006, TC-IFP-007 (Regression Run 91)
-- Purpose  : The customers and items created in Run 91: phone stored with 966, company customer saved without VAT number,
--            item without barcode and the item with barcode 1234567890 (only one).
-- Expected : 'QA Run91 MOB' 966519191091; 'QA Run91 ZATCA Co' 966512919104, no VAT number; TO_11000018 no barcode;
--            TO_11000019 barcode 1234567890; no TO_11000020.
-- Status   : Written, Executed and Verified 22/12/2026 in SSMS (Regression Run 91)
SELECT c.CustomerName, c.CustomerMobileNumber, c.DocumentStatusID, js.[value] AS VatNumber
FROM   SalCustomer c
OUTER APPLY (SELECT j.[value] FROM OPENJSON((SELECT c2.* FROM SalCustomer c2 WHERE c2.ID = c.ID FOR JSON PATH, WITHOUT_ARRAY_WRAPPER)) j
             WHERE j.[key] LIKE '%Vat%' OR j.[key] LIKE '%Tax%Number%') js
WHERE  c.CustomerName LIKE 'QA Run91%';
SELECT i.ItemNumber, i.ItemName, j.[key] AS Field, j.[value] AS Value
FROM   InvItem i
CROSS APPLY OPENJSON((SELECT i2.* FROM InvItem i2 WHERE i2.ID = i.ID FOR JSON PATH, WITHOUT_ARRAY_WRAPPER)) j
WHERE  i.ItemNumber IN ('TO_11000018', 'TO_11000019', 'TO_11000020') AND j.[key] LIKE '%arcode%';
SELECT COUNT(*) AS ItemsWithBarcode1234567890
FROM   InvItem i
CROSS APPLY OPENJSON((SELECT i2.* FROM InvItem i2 WHERE i2.ID = i.ID FOR JSON PATH, WITHOUT_ARRAY_WRAPPER)) j
WHERE  j.[key] LIKE '%arcode%' AND j.[value] = '1234567890';
-- [R40] end

-- [R41] start
-- Test case: TC-IFP-007 (Regression Run 91)
-- Purpose  : Find the table that stores item barcodes (InvItem has no barcode column, R40), from the metadata.
-- Expected : one or more tables with a column named like Barcode.
-- Status   : Written, Executed and Verified 22/12/2026 in SSMS (Regression Run 91)
SELECT TABLE_NAME, COLUMN_NAME, DATA_TYPE
FROM   INFORMATION_SCHEMA.COLUMNS
WHERE  COLUMN_NAME LIKE '%arcode%'
ORDER BY TABLE_NAME;
-- [R41] end

-- [R42] start
-- Test case: TC-IFP-007 (Regression Run 91)
-- Purpose  : Barcode rows (InvItemUnitBarcode, found by R41) with value 1234567890, and the barcode rows of TO_11000018 to 020.
-- Expected : exactly one row with 1234567890 (item TO_11000019); TO_11000018 has no barcode row; TO_11000020 does not exist.
-- Status   : Written, Executed and Verified 22/12/2026 in SSMS (Regression Run 91)
SELECT b.ItemBarcode, (SELECT b2.* FROM InvItemUnitBarcode b2 WHERE b2.ID = b.ID FOR JSON PATH, WITHOUT_ARRAY_WRAPPER) AS BarcodeRow
FROM   InvItemUnitBarcode b
WHERE  b.ItemBarcode = '1234567890';
SELECT i.ItemNumber, i.ItemName, i.ID AS ItemID
FROM   InvItem i
WHERE  i.ItemNumber IN ('TO_11000018', 'TO_11000019', 'TO_11000020');
-- [R42] end

-- [R43] start
-- Test case: TC-POS-087 Exclude inactive items from Inventory (Regression Run 91)
-- Purpose  : Items that are not active and still have stock rows in a store of branch Alshellah, with their quantity and value,
--            to search them on the POS Dashboard Inventory tab (Item Details in MAC1 has no Active switch for an existing item).
-- Expected : the inactive items listed here are not shown on the Inventory tab and are not in its counts or Stock Value.
-- Status   : Executed 22/12/2026 in SSMS: 0 rows
SELECT i.ItemNumber, i.ItemName, j.[key] AS ActiveField, j.[value] AS ActiveValue, s.StoreName,
       SUM(t.BaseItemQuantity) AS Qty, SUM(t.BaseItemQuantity * t.ItemCost) AS CostValue
FROM   InvItem i
CROSS APPLY OPENJSON((SELECT i2.* FROM InvItem i2 WHERE i2.ID = i.ID FOR JSON PATH, WITHOUT_ARRAY_WRAPPER)) j
JOIN   InvStoreTransaction t ON t.ItemID = i.ID
JOIN   InvStore s ON s.ID = t.StoreID
WHERE  j.[key] LIKE '%Active%' AND j.[value] IN ('false', '0')
GROUP BY i.ItemNumber, i.ItemName, j.[key], j.[value], s.StoreName
ORDER BY i.ItemNumber;
-- [R43] end

-- [R44] start
-- Test case: TC-PM-011 full Tabby (WO - TO_11000537), TC-PM-026 Tamara (WO - TO_11000538) (Regression Run 91)
-- Purpose  : The invoices of WO 537 and 538 and their payment lines with every field of PaymentInfoJson.
-- Expected : WO 537 one Tabby line 100.00 with Holder 'QA Run91 Tabby Full', email qa.run91@example.com, TB-RUN91-011,
--            REF-RUN91-011, AP91011, notes 'Run 91 full Tabby'; WO 538 one Tamara line 100.00 with Holder 'QA Run91 Tamara'.
-- Status   : Written, Executed and Verified 22/12/2026 in SSMS (Regression Run 91)
SELECT wo.WorkOrderNumber, inv.InvoiceNumber, inv.InvoiceTotalAmount, m.PaymentMethodName, p.PaymentAmount, p.PaymentInfoJson
FROM   SalWorkOrder wo
JOIN   SalWorkOrderInvoice link ON link.WorkOrderID = wo.ID                     -- linking table (FK metadata)
JOIN   SalInvoice inv ON inv.ID = link.InvoiceID
JOIN   SalInvoiceReceiptInvoice ri ON ri.InvoiceID = inv.ID                    -- receipt-invoice linking table
JOIN   SalInvoiceReceiptPayment p ON p.InvoiceReceiptID = ri.InvoiceReceiptID
JOIN   GenLkpPaymentMethod m ON m.ID = p.PaymentMethodID
WHERE  wo.WorkOrderNumber IN ('WO - TO_11000537', 'WO - TO_11000538')
ORDER BY wo.WorkOrderNumber;
-- [R44] end

-- [R45] start
-- Test case: TC-CUS-014 Customer created on the Work Order and synced (Regression Run 91)
-- Purpose  : Customer 'QA Run91 WO Customer' (made inside the New Vehicle step of the WO flow), vehicle 9393RGB and
--            WO - TO_11000539 on the server database after Sync Completed.
-- Expected : one customer row 966519191093, vehicle 9393RGB (TOYOTA CAMRY 2026) linked to it, WO 539 with that customer and INV 100.00.
-- Status   : Written, Executed and Verified 22/12/2026 in SSMS (Regression Run 91)
SELECT c.CustomerName, c.CustomerMobileNumber, c.DocumentStatusID, v.VehiclePlate, v.VehicleVin, v.VehicleYear
FROM   SalCustomer c LEFT JOIN AutVehicle v ON v.CustomerID = c.ID
WHERE  c.CustomerName = 'QA Run91 WO Customer';
SELECT wo.WorkOrderNumber, wo.DocumentStatusID, c.CustomerName, v.VehiclePlate, inv.InvoiceNumber, inv.InvoiceTotalAmount
FROM   SalWorkOrder wo
JOIN   AutVehicle v ON v.ID = wo.VehicleID
LEFT JOIN SalCustomer c ON c.ID = wo.CustomerID
LEFT JOIN SalWorkOrderInvoice link ON link.WorkOrderID = wo.ID          -- linking table (FK metadata)
LEFT JOIN SalInvoice inv ON inv.ID = link.InvoiceID
WHERE  wo.WorkOrderNumber = 'WO - TO_11000539';
-- [R45] end

-- [R46] start
-- Test case: TC-IFSP-012 Labor Only package (Regression Run 91)
-- Purpose  : Package 'QA Run91 Pkg Labor' (TO_11000020, Car Wash + Battery Inspection, no items) made in MAC1: its InvItem row,
--            its price list rows, to explain why the WO catalog search does not find it.
-- Expected : InvItem row; a price row of 105.75 with VAT (100.00 + 5.75) if the price is the sum of the services.
-- Status   : Executed 22/12/2026 in SSMS: item row, no price list row
SELECT i.ItemNumber, i.ItemName, j.[key] AS Field, j.[value] AS Value
FROM   InvItem i
CROSS APPLY OPENJSON((SELECT i2.* FROM InvItem i2 WHERE i2.ID = i.ID FOR JSON PATH, WITHOUT_ARRAY_WRAPPER)) j
WHERE  i.ItemNumber = 'TO_11000020' AND j.[value] IS NOT NULL;
SELECT i.ItemNumber, x.js AS PriceListItemRow
FROM   InvItem i
CROSS APPLY (SELECT (SELECT p.* FOR JSON PATH, WITHOUT_ARRAY_WRAPPER) AS js FROM SalPriceListItem p) x
WHERE  i.ItemNumber = 'TO_11000020' AND x.js LIKE '%' + CAST(i.ID AS VARCHAR(36)) + '%';
-- [R46] end

-- [R47] start
-- Test case: TC-BAY-005, TC-BAY-007 (Regression Run 91)
-- Purpose  : All bays with every field (status, branch, capacity, occupied), to see why the two Portal bays made in Run 91
--            (Bay - QA_R91_CAP1 capacity 1, Bay - QA_R91_CAP0 capacity 0) are not offered on the MAC1 Add Bay step.
-- Expected : the Run 91 bays on branch Alshellah, submitted, like Bay - 01, Bay - 02 and Bay - QA_INT.
-- Status   : Executed 22/12/2026 in SSMS: no Run 91 bay (Portal Submit failed)
SELECT j.[key] AS Field,
       MAX(CASE WHEN b.BayName = 'Bay - 01 '         THEN j.[value] END) AS [Bay - 01],
       MAX(CASE WHEN b.BayName = 'Bay - QA_R91_CAP1' THEN j.[value] END) AS [QA_R91_CAP1],
       MAX(CASE WHEN b.BayName = 'Bay - QA_R91_CAP0' THEN j.[value] END) AS [QA_R91_CAP0]
FROM   AutBay b
CROSS APPLY OPENJSON((SELECT b2.* FROM AutBay b2 WHERE b2.ID = b.ID FOR JSON PATH, WITHOUT_ARRAY_WRAPPER)) j
WHERE  b.BayName IN ('Bay - 01 ', 'Bay - QA_R91_CAP1', 'Bay - QA_R91_CAP0')
GROUP BY j.[key];
-- [R47] end

-- [R48] start
-- Test case: TC-BAY-005, TC-BAY-007 (Regression Run 91)
-- Purpose  : Bays whose name contains R91 or that changed on 22/12/2026 (R47 found no bay with the exact Run 91 names).
-- Expected : the two bays submitted in the Portal at 04:17 to 04:19.
-- Status   : Executed 22/12/2026 in SSMS: 0 rows
SELECT BayName, MaximumVehicleCapacity, DocumentStatusID, BranchID, ModifiedOn
FROM   AutBay
WHERE  BayName LIKE '%R91%' OR ModifiedOn >= '2026-12-22'
ORDER BY ModifiedOn DESC;
-- [R48] end

-- [R49] start
-- Test case: TC-IFS-009 New service on the WO price list (Regression Run 91)
-- Purpose  : Service 'QA Run91 Service' (TO_11000021, price 50.00) made in MAC1: its price list rows and its line on WO - TO_11000541.
-- Expected : a price row of 50.00 on the price list of the WO; WO 541 one line 50.00, invoice 50.00 paid in Cash.
-- Status   : Written, Executed and Verified 22/12/2026 in SSMS (Regression Run 91)
SELECT i.ItemNumber, x.js AS PriceListItemRow
FROM   InvItem i
CROSS APPLY (SELECT (SELECT p.* FOR JSON PATH, WITHOUT_ARRAY_WRAPPER) AS js FROM SalPriceListItem p) x
WHERE  i.ItemNumber = 'TO_11000021' AND x.js LIKE '%' + CAST(i.ID AS VARCHAR(36)) + '%';
SELECT wo.WorkOrderNumber, inv.InvoiceNumber, inv.InvoiceBeforeTaxAmount AS Net, inv.InvoiceTaxAmount AS VAT, inv.InvoiceTotalAmount AS Total
FROM   SalWorkOrder wo
JOIN   SalWorkOrderInvoice link ON link.WorkOrderID = wo.ID                     -- linking table (FK metadata)
JOIN   SalInvoice inv ON inv.ID = link.InvoiceID
WHERE  wo.WorkOrderNumber = 'WO - TO_11000541';
-- [R49] end

-- [R50] start
-- Test case: TC-VIS-021 VIS results do not create or change items (Regression Run 91)
-- Purpose  : Count of items and the newest item, run before and after the Vehicle Advisory (VIS) step on 1111BBB.
-- Expected : the same count and the same newest item before and after VIS (21 Run 91 items end at TO_11000021).
-- Status   : Written, Executed and Verified 22/12/2026 in SSMS (Regression Run 91)
SELECT COUNT(*) AS Items, MAX(ItemNumber) AS MaxItemNumber, SYSDATETIME() AS CheckedAt FROM InvItem;
-- [R50] end

-- [R51] start
-- Test case: TC-POS-078 Both ends of a custom range are included (Regression Run 91)
-- Purpose  : Submitted invoices and returns of branch Alshellah per day on 20/12, 21/12 and 22/12/2026, to compare with the Sales tab
--            for From = To = 22/12 (11 invoices, 1 refund, 2,000.09) and From 21/12 To 22/12 (21 invoices, 3 refunds, 4,101.12).
-- Expected : 21/12 + 22/12 = 21 invoices and 3 returns; 20/12 not counted.
-- Status   : Written, Executed and Verified 22/12/2026 in SSMS (Regression Run 91)
DECLARE @B78 UNIQUEIDENTIFIER = 'ff31fb19-e1c3-4f75-834b-7341cfe74817';
SELECT CAST(InvoiceDate AS DATE) AS DocDay, 'Invoices' AS Doc, COUNT(*) AS Cnt, SUM(InvoiceTotalAmount) AS Total
FROM   SalInvoice WHERE BranchID = @B78 AND DocumentStatusID = 2 AND CAST(InvoiceDate AS DATE) BETWEEN '2026-12-20' AND '2026-12-22'
GROUP BY CAST(InvoiceDate AS DATE)
UNION ALL
SELECT CAST(ReturnDate AS DATE), 'Returns', COUNT(*), SUM(ReturnTotalAmount)
FROM   SalReturn WHERE BranchID = @B78 AND CAST(ReturnDate AS DATE) BETWEEN '2026-12-20' AND '2026-12-22'
GROUP BY CAST(ReturnDate AS DATE)
ORDER BY DocDay, Doc;
-- [R51] end

-- [R52] start
-- Test case: TC-POS-019, TC-POS-063 Inventory stock states (Regression Run 91)
-- Purpose  : Same rules as L2 (25/11): every active product of branch Alshellah per item and store, classified Negative (< 0),
--            Out of Stock (= 0), Low Stock (0 < qty <= min) or In Stock, to compare with the Inventory tab of 22/12/2026 04:13.
-- Expected : UI All 408, In Stock 366, Low Stock 1, Out of Stock 40, Negative 1 (item x store rows), Stock Value 693,096.56.
-- Status   : Executed 22/12/2026 in SSMS: MISMATCH with the Inventory tab (see TC-POS-019)
WITH BranchStores AS (
    SELECT StoreID FROM InvStoreBranch WHERE BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817'
),
Items AS (
    SELECT Item.ID AS ItemID
    FROM   InvItem AS Item
    WHERE  Item.DocumentStatusID = 2
      AND  Item.ItemTypeID IN (1, 3)
      AND (Item.IsApplyToAllBranch = 1
           OR EXISTS (SELECT 1 FROM InvItemBranch AS IB WHERE IB.ItemID = Item.ID AND IB.BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817'))
),
Pairs AS (
    SELECT Trx.ItemID, Trx.StoreID
    FROM   InvStoreTransaction AS Trx
    WHERE  Trx.StoreID IN (SELECT StoreID FROM BranchStores) AND Trx.ItemID IN (SELECT ItemID FROM Items)
    UNION
    SELECT Setup.ItemID, Setup.StoreID
    FROM   InvStoreItem AS Setup
    WHERE  Setup.StoreID IN (SELECT StoreID FROM BranchStores) AND Setup.ItemID IN (SELECT ItemID FROM Items)
),
Rows AS (
    SELECT Items.ItemID, Pairs.StoreID,
           ISNULL((SELECT SUM(Trx.BaseItemQuantity) FROM InvStoreTransaction AS Trx
                   WHERE Trx.ItemID = Items.ItemID AND Trx.StoreID = Pairs.StoreID), 0) AS Quantity,
           ISNULL((SELECT MAX(Setup.ItemMinQuantity) FROM InvStoreItem AS Setup
                   WHERE Setup.ItemID = Items.ItemID AND Setup.StoreID = Pairs.StoreID), 0) AS Min_Quantity
    FROM   Items
    LEFT JOIN Pairs ON Pairs.ItemID = Items.ItemID
),
Classified AS (
    SELECT Rows.ItemID, ISNULL(Store.StoreName, '(no store)') AS Store_Name,
           CASE WHEN Quantity < 0 THEN '4 Negative'
                WHEN Quantity = 0 THEN '3 Out of Stock'
                WHEN Min_Quantity > 0 AND Quantity <= Min_Quantity THEN '2 Low Stock'
                ELSE '1 In Stock' END AS Category
    FROM   Rows
    LEFT JOIN InvStore AS Store ON Store.ID = Rows.StoreID
)
SELECT Category, COUNT(DISTINCT ItemID) AS Items, COUNT(*) AS Item_Store_Rows
FROM   Classified GROUP BY Category
UNION ALL
SELECT '0 All', COUNT(DISTINCT ItemID), COUNT(*) FROM Classified
ORDER BY Category;
-- [R52] end

-- [R53] start
-- Test case: TC-RPE-011 End of Day report (Regression Run 91, continued 22/12/2026)
-- Purpose  : Every stored field of the working days of 13/11/2026 (closed in Run 91 at 01:26 with 406.50 counted) and 22/11/2026
--            (not closed), next to each other, to compare with the End of Day report (13/11: Expected 521.50, Actual 406.50,
--            Difference -115.00, Closed By m.alshellah, Closing At 01:26:21; 22/11: Status Submitted, Closed By m.alshellah,
--            Closing At 09:45:42 = Open At, Expected 845.00, Actual 0.00).
-- Expected : 13/11 IsClosed = 1 with its closing user and time; 22/11 IsClosed = 0 and no closing user or time.
-- Status   : Executed 22/12/2026 in SSMS: MISMATCH with the End of Day report (see TC-RPE-011)
SELECT j.[key] AS Field,
       MAX(CASE WHEN CAST(w.OpenDate AS DATE) = '2026-11-13' THEN j.[value] END) AS Day_13_11,
       MAX(CASE WHEN CAST(w.OpenDate AS DATE) = '2026-11-22' THEN j.[value] END) AS Day_22_11
FROM   SalWorkingDay w
JOIN   GenBranch b ON b.ID = w.BranchID
CROSS APPLY OPENJSON((SELECT w2.* FROM SalWorkingDay w2 WHERE w2.ID = w.ID FOR JSON PATH, WITHOUT_ARRAY_WRAPPER)) j
WHERE  b.BranchName = 'Alshellah' AND CAST(w.OpenDate AS DATE) IN ('2026-11-13', '2026-11-22')
GROUP BY j.[key]
ORDER BY j.[key];
-- [R53] end

-- [R54] start
-- Test case: TC-OB-004 Opening Balance date before the system start date; TC-WF-002 / TC-WF-004 EnableWorkflow (Regression Run 91, continued)
-- Purpose  : Company and branch settings whose code mentions a start date or the workflow, and company columns with a start date,
--            to know the system start date of QA - Company and the current EnableWorkflow value.
-- Expected : one start date setting (or column) and EnableWorkflow at company level.
-- Status   : Executed 22/12/2026 in SSMS: no start date setting
SELECT 'Company' AS SettingLevel, NULL AS BranchName, s.ID, s.SettingCode, v.SettingValue, v.ModifiedOn
FROM   GenSettingValueCompany v JOIN GenLkpSetting s ON s.ID = v.SettingID
WHERE  s.SettingCode LIKE '%Start%' OR s.SettingCode LIKE '%Workflow%' OR s.SettingCode LIKE '%Date%'
UNION ALL
SELECT 'Branch', b.BranchName, s.ID, s.SettingCode, v.SettingValue, v.ModifiedOn
FROM   GenSettingValueBranch v JOIN GenLkpSetting s ON s.ID = v.SettingID LEFT JOIN GenBranch b ON b.ID = v.BranchID
WHERE  s.SettingCode LIKE '%Start%' OR s.SettingCode LIKE '%Workflow%' OR s.SettingCode LIKE '%Date%';
SELECT TABLE_NAME, COLUMN_NAME FROM INFORMATION_SCHEMA.COLUMNS
WHERE  (COLUMN_NAME LIKE '%Start%Date%' OR COLUMN_NAME LIKE '%Workflow%') AND TABLE_NAME LIKE 'Gen%';
-- [R54] end

-- [R55] start
-- Test case: TC-OB-004, TC-WF-002, TC-WF-004 (Regression Run 91, continued)
-- Purpose  : The settings whose code mentions a start date, a system date or the workflow, and the meaning of the values of
--            setting 52 EnableWorkflow (R54: Alshellah = 1, Rahaf and czf = 2).
-- Expected : the name of the system start date setting with its company value; EnableWorkflow options (Yes / No).
-- Status   : Executed 22/12/2026 in SSMS: no start date setting
SELECT s.ID, s.SettingCode,
       (SELECT TOP 1 v.SettingValue FROM GenSettingValueCompany v WHERE v.SettingID = s.ID) AS CompanyValue,
       (SELECT COUNT(*) FROM GenSettingValueBranch v WHERE v.SettingID = s.ID) AS BranchValues
FROM   GenLkpSetting s
WHERE  s.SettingCode LIKE '%Start%' OR s.SettingCode LIKE '%System%' OR s.SettingCode LIKE '%Workflow%' OR s.SettingCode LIKE '%Opening%'
ORDER BY s.ID;
SELECT TABLE_NAME, COLUMN_NAME FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_NAME LIKE 'GenLkpSetting%Option%' OR TABLE_NAME LIKE 'GenSettingOption%';
-- [R55] end

-- [R56] start
-- Test case: TC-IFSP-013, TC-IFSP-014 (Regression Run 91, continued)
-- Purpose  : The Labor & Item packages made in MAC1: QA Run91 Pkg LI (TO_11000022, Car Wash without any item, price 150.00) and
--            QA Run91 Pkg LI2 (TO_11000023, Car Wash with item 1 QA_IG_General_01 qty 2 editable, item 2 QA_AUTO_MW9967RN_ITM010 qty 1
--            not editable, price 200.00): the tables that hold the editable flag, the package rows and their price list rows.
-- Expected : LI should not exist (no item); LI2 with two item lines (editable 1 and 0) and a price row, so it can be sold on a WO.
-- Status   : Executed 22/12/2026 in SSMS (second version, JSON match for SalPriceListItem)
SELECT TABLE_NAME, COLUMN_NAME FROM INFORMATION_SCHEMA.COLUMNS WHERE COLUMN_NAME LIKE '%Editable%';
SELECT i.ItemNumber, i.ItemName, i.DocumentStatusID, i.ItemTypeID,
       (SELECT COUNT(*) FROM SalPriceListItem p
        WHERE (SELECT p.* FOR JSON PATH, WITHOUT_ARRAY_WRAPPER) LIKE '%' + CAST(i.ID AS VARCHAR(36)) + '%') AS PriceListRows
FROM   InvItem i
WHERE  i.ItemNumber IN ('TO_11000020', 'TO_11000022', 'TO_11000023', 'SP - 00001');
-- [R56] end

-- [R57] start
-- Test case: TC-IFSP-012, TC-IFSP-013, TC-IFSP-014 (Regression Run 91, continued)
-- Purpose  : The InvItem fields of Package 1 (SP - 00001, made in the Portal, offered on the WO) next to QA Run91 Pkg LI2
--            (TO_11000023, made in MAC1, not offered), only the fields that differ, plus the business category links of both.
-- Expected : a field such as the business category or branch link that is set for Package 1 and missing for the MAC1 package.
-- Status   : Executed 22/12/2026 in SSMS
WITH F AS (
    SELECT i.ItemNumber, j.[key] AS Field, j.[value] AS Value
    FROM   InvItem i
    CROSS APPLY OPENJSON((SELECT i2.* FROM InvItem i2 WHERE i2.ID = i.ID FOR JSON PATH, INCLUDE_NULL_VALUES, WITHOUT_ARRAY_WRAPPER)) j
    WHERE  i.ItemNumber IN ('SP - 00001', 'TO_11000023')
)
SELECT Field, MAX(CASE WHEN ItemNumber = 'SP - 00001' THEN Value END) AS Package1_Portal,
              MAX(CASE WHEN ItemNumber = 'TO_11000023' THEN Value END) AS PkgLI2_MAC1
FROM   F GROUP BY Field
HAVING ISNULL(MAX(CASE WHEN ItemNumber = 'SP - 00001' THEN Value END), '~') <> ISNULL(MAX(CASE WHEN ItemNumber = 'TO_11000023' THEN Value END), '~')
   AND Field NOT IN ('ID', 'ItemNumber', 'ItemName', 'CreatedOn', 'ModifiedOn', 'ItemCode');
SELECT TABLE_NAME FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_NAME LIKE 'InvItem%Categor%' OR TABLE_NAME LIKE 'InvItemBranch%';
-- [R57] end

-- [R58] start
-- Test case: TC-WO-082 New item from the Portal reaches the WO catalog (Regression Run 91, continued)
-- Purpose  : Service QA Run91 Portal Service (QA-R91-PRT-01) submitted in the Portal at 09:35 with Is Apply To All Business Category.
-- Expected : one InvItem row, status 2, IsApplyToAllBusinessCategory = 1.
-- Status   : Executed 22/12/2026 in SSMS: 0 rows after the first Submit (unit missing); row present after the second Submit (portal list)
SELECT i.ItemNumber, i.ItemName, i.DocumentStatusID, i.ItemTypeID, i.IsApplyToAllBusinessCategory, i.CreatedOn
FROM   InvItem i
WHERE  i.ItemNumber = 'QA-R91-PRT-01' OR i.ItemName LIKE 'QA Run91 Portal%';
-- [R58] end

-- [R59] start
-- Test case: TC-WF-002, TC-WF-004 EnableWorkflow (Regression Run 91, continued)
-- Purpose  : The options of setting 52 EnableWorkflow (meaning of the values 1 and 2) and the branch values, before the approved
--            change of branch Alshellah to "No" (to be restored after the two cases).
-- Expected : options Yes / No with their SettingValue; Alshellah = 1 today.
-- Status   : Written, Executed and Verified 22/12/2026 in SSMS (Regression Run 91, continued)
SELECT o.SettingOptionCode, o.SettingOptionName, o.SettingValue FROM GenLkpSettingOption o WHERE o.SettingID = 52;
SELECT b.BranchName, v.SettingValue, v.ModifiedOn
FROM   GenSettingValueBranch v LEFT JOIN GenBranch b ON b.ID = v.BranchID
WHERE  v.SettingID = 52;
-- [R59] end

-- [R60] start
-- Test case: TC-WF-002, TC-WF-004 built-in workflow with EnableWorkflow = No on branch Alshellah (Regression Run 91, continued)
-- Purpose  : Opening balance OP - TO_11000025 (QA Run91 NoBarcode TO_11000018, 2 x 10.00) saved as draft then submitted in MAC1
--            at about 09:47 with EnableWorkflow = No: its status, its stock rows, and the tables that may keep a status history.
-- Expected : status Submitted (2); one store row +2 at cost 10.00 in Mohammad store - Branch Store; history New > Draft > Submit if kept.
-- Status   : Written, Executed and Verified 22/12/2026 in SSMS (Regression Run 91, continued)
SELECT TABLE_NAME FROM INFORMATION_SCHEMA.TABLES
WHERE  TABLE_NAME LIKE '%History%' OR TABLE_NAME LIKE '%StatusLog%' OR TABLE_NAME LIKE '%WorkflowLog%' OR TABLE_NAME LIKE '%DocumentLog%';
SELECT TABLE_NAME FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_NAME LIKE 'InvOpening%';
SELECT s.StoreName, i.ItemNumber, t.BaseItemQuantity, t.ItemCost, t.DocumentDate
FROM   InvStoreTransaction t JOIN InvItem i ON i.ID = t.ItemID JOIN InvStore s ON s.ID = t.StoreID
WHERE  i.ItemNumber = 'TO_11000018';
-- [R60] end

-- [R61] start
-- Test case: TC-RPE-003 Daily Sales Report (Regression Run 91, bug draft e-20261221-012)
-- Purpose  : For every invoice and return of branch Alshellah on 22/12/2026: the payment methods and amounts actually received or
--            refunded, and the real cost of goods from the store rows, to compare with the Daily Sales Report columns
--            Payment Method, Payment Amount and COGS (report shows them empty, 0.00 and equal to Net Sales).
-- Expected : methods such as Tabby + Cash, Cash + Credit Card, Tasheel, Tamara; paid amount = invoice total; COGS = item cost only.
-- Status   : Written, Executed and Verified 22/12/2026 in SSMS (evidence for bug draft e-20261221-012)
DECLARE @B61 UNIQUEIDENTIFIER = 'ff31fb19-e1c3-4f75-834b-7341cfe74817', @D61 DATE = '2026-12-22';
SELECT inv.InvoiceNumber AS DocNo, inv.InvoiceTotalAmount AS Total, inv.InvoiceBeforeTaxAmount AS NetWoVat,
       (SELECT STRING_AGG(m.PaymentMethodName + ' ' + FORMAT(p.PaymentAmount, 'N2'), ' + ')
        FROM SalInvoiceReceiptInvoice ri JOIN SalInvoiceReceiptPayment p ON p.InvoiceReceiptID = ri.InvoiceReceiptID
        JOIN GenLkpPaymentMethod m ON m.ID = p.PaymentMethodID WHERE ri.InvoiceID = inv.ID)              AS PaymentMethods,
       (SELECT SUM(p.PaymentAmount) FROM SalInvoiceReceiptInvoice ri
        JOIN SalInvoiceReceiptPayment p ON p.InvoiceReceiptID = ri.InvoiceReceiptID WHERE ri.InvoiceID = inv.ID) AS PaidAmount,
       ISNULL((SELECT SUM(-t.BaseItemQuantity * t.ItemCost) FROM InvStoreTransaction t WHERE t.DocumentID = inv.ID), 0) AS RealCOGS
FROM   SalInvoice inv
WHERE  inv.BranchID = @B61 AND CAST(inv.InvoiceDate AS DATE) = @D61 AND inv.DocumentStatusID = 2
UNION ALL
SELECT r.ReturnNumber, -r.ReturnTotalAmount, -r.ReturnBeforeTaxAmount,
       (SELECT STRING_AGG(m.PaymentMethodName + ' ' + FORMAT(p.PaymentAmount, 'N2'), ' + ')
        FROM SalReturnReceiptReturn rr JOIN SalReturnReceiptPayment p ON p.ReturnReceiptID = rr.ReturnReceiptID
        JOIN GenLkpPaymentMethod m ON m.ID = p.PaymentMethodID WHERE rr.ReturnID = r.ID),
       -(SELECT SUM(p.PaymentAmount) FROM SalReturnReceiptReturn rr
         JOIN SalReturnReceiptPayment p ON p.ReturnReceiptID = rr.ReturnReceiptID WHERE rr.ReturnID = r.ID),
       ISNULL((SELECT SUM(-t.BaseItemQuantity * t.ItemCost) FROM InvStoreTransaction t WHERE t.DocumentID = r.ID), 0)
FROM   SalReturn r
WHERE  r.BranchID = @B61 AND CAST(r.ReturnDate AS DATE) = @D61
ORDER BY DocNo;
-- [R61] end

-- [R62] start
-- Test case: TC-RPE-011 End of Day report (Regression Run 91, bug draft e-20261222-005)
-- Purpose  : The cash of working day TO_11000024 (13/11/2026, closed 22/12 01:26 with 406.50): payments received per method and
--            refunds per method of its documents, to explain the report figures Cash Sales 842.50, Cash In 515.00, Cash Out 93.50,
--            Other Payment 442.50, Expected 521.50, against the system cash 406.50 stored at the close.
-- Expected : opening 100.00 + cash received - cash refunded = 406.50.
-- Status   : Written, Executed and Verified 22/12/2026 in SSMS: received Cash 400.00 + Credit Card 442.50, 3 invoices 842.50,
--            no return linked by WorkingDayID (evidence BUG2_5 for bug draft e-20261222-005 v2)
DECLARE @W62 UNIQUEIDENTIFIER = (SELECT ID FROM SalWorkingDay WHERE WorkingDayNumber = 'TO_11000024');
SELECT 'Received' AS Kind, m.PaymentMethodName, COUNT(DISTINCT p.ID) AS Lines, SUM(p.PaymentAmount) AS Amount
FROM   SalInvoiceReceiptPayment p
JOIN   (SELECT DISTINCT ri.InvoiceReceiptID FROM SalInvoiceReceiptInvoice ri JOIN SalInvoice i ON i.ID = ri.InvoiceID WHERE i.WorkingDayID = @W62) x
       ON x.InvoiceReceiptID = p.InvoiceReceiptID
JOIN   GenLkpPaymentMethod m ON m.ID = p.PaymentMethodID
GROUP BY m.PaymentMethodName
UNION ALL
SELECT 'Refunded', m.PaymentMethodName, COUNT(DISTINCT p.ID), SUM(p.PaymentAmount)
FROM   SalReturnReceiptPayment p
JOIN   (SELECT DISTINCT rr.ReturnReceiptID FROM SalReturnReceiptReturn rr JOIN SalReturn r ON r.ID = rr.ReturnID WHERE r.WorkingDayID = @W62) x
       ON x.ReturnReceiptID = p.ReturnReceiptID
JOIN   GenLkpPaymentMethod m ON m.ID = p.PaymentMethodID
GROUP BY m.PaymentMethodName;
SELECT 'Invoices' AS Doc, COUNT(*) AS Cnt, SUM(InvoiceTotalAmount) AS Total FROM SalInvoice WHERE WorkingDayID = @W62 AND DocumentStatusID = 2
UNION ALL SELECT 'Returns', COUNT(*), SUM(ReturnTotalAmount) FROM SalReturn WHERE WorkingDayID = @W62;
-- [R62] end

-- [R63] start
-- Test case: TC-RPE-011 End of Day report (Regression Run 91, bug draft e-20261222-005)
-- Purpose  : Cash drawer movements (Cash In / Cash Out) and returns linked to working day TO_11000024 (13/11/2026), to explain the
--            report Cash In 515.00 and Cash Out 93.50 next to the cash received 400.00 (R62).
-- Expected : the source of 515.00 and 93.50.
-- Status   : Written, Executed and Verified 22/12/2026 in SSMS: only one SalCashDrawerLog row for the day (the close, 22/12 01:26,
--            no amounts); no Cash In movement explains 515.00 (evidence BUG2_6 for bug draft e-20261222-005 v2)
DECLARE @W63 UNIQUEIDENTIFIER = (SELECT ID FROM SalWorkingDay WHERE WorkingDayNumber = 'TO_11000024');
SELECT TABLE_NAME FROM INFORMATION_SCHEMA.COLUMNS WHERE COLUMN_NAME = 'WorkingDayID' ORDER BY TABLE_NAME;
SELECT j.[key] AS Field, j.[value] AS Value
FROM   SalCashDrawerLog d CROSS APPLY OPENJSON((SELECT d2.* FROM SalCashDrawerLog d2 WHERE d2.ID = d.ID FOR JSON PATH, WITHOUT_ARRAY_WRAPPER)) j
WHERE  d.WorkingDayID = @W63;
SELECT j.[key] AS Field, j.[value] AS Value
FROM   SalWorkingDayCashCounted c CROSS APPLY OPENJSON((SELECT c2.* FROM SalWorkingDayCashCounted c2 WHERE c2.ID = c.ID FOR JSON PATH, WITHOUT_ARRAY_WRAPPER)) j
WHERE  c.WorkingDayID = @W63 AND j.[key] LIKE '%Amount%';
-- [R63] end
