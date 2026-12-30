-- =====================================================================
-- General queries (not tied to one story)
-- Environment: QA - Company database on qadb.minerets.com,55009, ReadUser (SELECT only)
-- Use: any lookup that is not part of a story test (schema checks, finding a document, IDs, setup data).
-- Every query is added at the end with a comment: date, purpose, and the story or question it served.
-- Branch Alshellah = 'ff31fb19-e1c3-4f75-834b-7341cfe74817'
-- =====================================================================

-- Format of each query: see README.md, 'Query block format'. Use '-- For :' instead of '-- Test case:'.

-- =====================================================================
-- Section: MAC1 local Sync storage (SQLite)   |   2026-11-22   |   Build 1.2.498 (About)
-- Database: copy of %LOCALAPPDATA%\Minerets\MineretsMacOne\Data\<id>.db (SQLite, not SSMS)
-- =====================================================================

-- For : G-L1 Work Order is saved as one JSON in the sync file
-- Purpose  : Structure of the local Sync and Work Order tables.
-- Expected : Schema lookup, no expected value.
-- Status   : Executed (schema read, latest DB)
SELECT name, sql FROM sqlite_master
WHERE type = 'table' AND (name LIKE 'Sync%' OR name LIKE 'SalWorkOrder%');

-- For : G-L2 Work Order is saved as one JSON in the sync file
-- Purpose  : Upload rows by status, with the first bytes of the payload to identify its format.
-- Expected : Lookup, no expected value.
-- Status   : Executed (SyncUpload empty in all 3 copies, no rows returned)
SELECT u.UploadStatusID, s.SyncUploadStatusName, COUNT(*) AS UploadRows,
       CAST(MIN(u.ModifiedOn) AS TEXT) AS FirstTicks, CAST(MAX(u.ModifiedOn) AS TEXT) AS LastTicks,
       MAX(length(u.UploadData)) AS MaxBytes, hex(substr(u.UploadData, 1, 48)) AS FirstBytes
FROM SyncUpload u
LEFT JOIN SyncLkpUploadStatus s ON s.ID = u.UploadStatusID
GROUP BY u.UploadStatusID;

-- For : G-L3 Work Order is saved as one JSON in the sync file
-- Purpose  : Number and date range of local Work Orders.
-- Expected : Lookup, no expected value.
-- Status   : Executed (184, 0 and 13 Work Orders)
SELECT COUNT(*) AS WorkOrders, datetime((MIN(WorkOrderDate) - 621355968000000000) / 10000000, 'unixepoch') AS FirstDate,
       datetime((MAX(ModifiedOn) - 621355968000000000) / 10000000, 'unixepoch') AS LastModified
FROM SalWorkOrder;

-- For : G-L4 Work Order is saved as one JSON in the sync file
-- Purpose  : Confirm whether any upload or delete rows are waiting.
-- Expected : Lookup, no expected value.
-- Status   : Executed (UploadRows 0 in all 3 copies)
SELECT (SELECT COUNT(*) FROM SyncUpload) AS UploadRows,
       (SELECT COUNT(*) FROM SyncDelete) AS DeleteRows,
       (SELECT freelist_count FROM pragma_freelist_count) AS FreePages,
       (SELECT journal_mode FROM pragma_journal_mode) AS JournalMode;

-- For : G-L5 Work Order is saved as one JSON in the sync file
-- Purpose  : All local rows of WO-TO_11000184 with save time, to compare with its recovered JSON payload.
-- Expected : Rows changed at 09:46:21 are in the JSON, deleted discount rows are gone.
-- Status   : Executed (header and service at 09:46:21 match the JSON, item at 09:46:10 is not in it)
WITH w AS (SELECT '113b1d33-6895-4cb2-9c60-c3a9fa1f42dd' AS ID),
r AS (
  SELECT 'Header' AS Part, ID, ModifiedOn, WorkOrderTotalAmount AS Amount, WorkOrderNumber AS Info FROM SalWorkOrder WHERE ID = (SELECT ID FROM w)
  UNION ALL SELECT 'Item', ID, ModifiedOn, ItemTotalAmount, ItemID FROM SalWorkOrderItem WHERE WorkOrderID = (SELECT ID FROM w)
  UNION ALL SELECT 'ItemTax', ID, ModifiedOn, TaxAmount, TaxID FROM SalWorkOrderItemTax WHERE WorkOrderID = (SELECT ID FROM w)
  UNION ALL SELECT 'ItemDiscount', ID, ModifiedOn, DiscountAmount, DiscountID FROM SalWorkOrderItemDiscount WHERE WorkOrderID = (SELECT ID FROM w)
  UNION ALL SELECT 'ItemBatch', ID, ModifiedOn, ItemQuantity, ItemBatchID FROM SalWorkOrderItemBatch WHERE WorkOrderID = (SELECT ID FROM w)
  UNION ALL SELECT 'Discount', ID, ModifiedOn, DiscountAmount, DiscountID FROM SalWorkOrderDiscount WHERE WorkOrderID = (SELECT ID FROM w)
  UNION ALL SELECT 'Service', ID, ModifiedOn, NextServiceMiles, ItemID FROM SalWorkOrderService WHERE WorkOrderID = (SELECT ID FROM w)
  UNION ALL SELECT 'PackageItem', ID, ModifiedOn, ItemTotalAmount, ItemID FROM SalWorkOrderServicePackageItem WHERE WorkOrderID = (SELECT ID FROM w)
  UNION ALL SELECT 'PackageService', ID, ModifiedOn, ItemTotalAmount, ItemID FROM SalWorkOrderServicePackageService WHERE WorkOrderID = (SELECT ID FROM w)
  UNION ALL SELECT 'PackageServiceItem', ID, ModifiedOn, ItemTotalAmount, ItemID FROM SalWorkOrderServicePackageServiceItem WHERE WorkOrderID = (SELECT ID FROM w)
)
SELECT Part, ID, Amount, Info, datetime((ModifiedOn - 621355968000000000) / 10000000, 'unixepoch') AS ModifiedAt FROM r;

-- For : G-L6 Work Order is saved as one JSON in the sync file
-- Purpose  : Live read only capture of upload rows, polled during each save, before the app deletes them.
-- Expected : One row per save, whose JSON holds the full Work Order (rule given by Mohammad 2026-11-22).
-- Status   : Executed (8 saves, one row each, 7 full, note save partial: Failed)
SELECT ID, UploadIndex, UploadStatusID, UploadError, UploadData, CAST(ModifiedOn AS TEXT) AS Ticks
FROM SyncUpload;

-- For : G-S1 Work Order is saved as one JSON in the sync file (SQL Server, run in SSMS)
-- Purpose  : WO-TO_11000185 on the server after upload, to compare with the screen and the last JSON.
-- Expected : One header with 180.00, discount 17.39, tax 23.48 and the note, one item qty 2, no service, one discount.
-- Status   : Verified (server matches screen and last JSON)
SELECT w.WorkOrderNumber, w.WorkOrderTotalAmount AS Total, w.WorkOrderDiscountAmount AS Disc,
       w.WorkOrderTaxAmount AS Tax, w.WorkOrderNote AS Note,
       (SELECT COUNT(*) FROM SalWorkOrder x WHERE x.WorkOrderNumber = w.WorkOrderNumber AND x.BranchID = w.BranchID) AS Headers,
       (SELECT COUNT(*) FROM SalWorkOrderItem i WHERE i.WorkOrderID = w.ID) AS Items,
       (SELECT SUM(i.ItemQuantity) FROM SalWorkOrderItem i WHERE i.WorkOrderID = w.ID) AS Qty,
       (SELECT COUNT(*) FROM SalWorkOrderItemTax t WHERE t.WorkOrderID = w.ID) AS Taxes,
       (SELECT COUNT(*) FROM SalWorkOrderService s WHERE s.WorkOrderID = w.ID) AS Svc,
       (SELECT COUNT(*) FROM SalWorkOrderDiscount d WHERE d.WorkOrderID = w.ID) AS Discs,
       (SELECT COUNT(*) FROM InvStockOut o WHERE o.RefDocumentID = w.ID) AS StockOut,
       (SELECT COUNT(*) FROM InvStockOutItem oi JOIN InvStockOut o ON o.ID = oi.StockOutID WHERE o.RefDocumentID = w.ID) AS StockLines,
       (SELECT COUNT(*) FROM InvStoreTransaction st WHERE st.DocumentID = w.ID) AS StoreTx
FROM SalWorkOrder w
WHERE w.ID = '573db207-deef-4b60-84bd-f7106773f4f7';

-- For : G-L7 Work Order is saved as one JSON in the sync file
-- Purpose  : Whether Car Wash is a service, to judge the stock out without lines.
-- Expected : A service has an InvItemService row and moves no stock.
-- Status   : Executed (Car Wash is a service)
SELECT i.ID, i.ItemTypeID, (SELECT COUNT(*) FROM InvItemService s WHERE s.ID = i.ID) AS IsService
FROM InvItem i
WHERE i.ID = '03005c7f-591b-43cc-992f-061eb3481fee';

select * from syncupload where TerminalID = 'B966DDAA-3A3F-485E-A7CF-45F6662E2783' order by ModifiedOn desc
select * from GenTerminal where BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817'
select * from SalWorkOrderItem where WorkOrderID = '43A6FDE2-38B6-4446-93B6-799A2A39ECDD' order by ModifiedOn desc

-- For      : G-Q1 Empty Stock Out headers (question e-20261120-009), QA - Company, branch Alshellah
-- Purpose  : Stock Out documents of November with no lines, with the document they belong to (Work Order or invoice) and its status.
-- Expected : Shows which service-only or voided Work Orders created a Stock Out header without lines. Second part: how many Stock Outs have lines and how many are empty.
-- Status   : Executed 23/11, second part FAILED (Msg 144: subquery in GROUP BY). Replaced by G-Q1b.
SELECT StockOut.StockOutNumber                      AS Stock_Out_No,
       CONVERT(varchar(19), StockOut.StockOutDate, 120) AS Stock_Out_Date,
       COALESCE(WO.WorkOrderNumber, Inv.InvoiceNumber, '?') AS Source_Document,
       CASE WHEN WO.ID IS NOT NULL THEN 'Work Order' WHEN Inv.ID IS NOT NULL THEN 'Invoice' ELSE 'Other' END AS Source_Type,
       Status.DocumentStatusName                    AS Source_Status
FROM   InvStockOut AS StockOut
LEFT JOIN SalWorkOrder AS WO  ON WO.ID  = StockOut.RefDocumentID
LEFT JOIN SalInvoice   AS Inv ON Inv.ID = StockOut.RefDocumentID
LEFT JOIN GenLkpDocumentStatus AS Status ON Status.ID = COALESCE(WO.DocumentStatusID, Inv.DocumentStatusID)
WHERE  StockOut.BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817'
  AND  StockOut.StockOutDate >= '2026-11-01'
  AND  NOT EXISTS (SELECT 1 FROM InvStockOutItem AS Line WHERE Line.StockOutID = StockOut.ID)
ORDER BY StockOut.StockOutDate;

SELECT CASE WHEN EXISTS (SELECT 1 FROM InvStockOutItem AS Line WHERE Line.StockOutID = StockOut.ID)
            THEN 'With lines' ELSE 'Empty (0 lines)' END AS Stock_Out_Kind,
       COUNT(*) AS Documents
FROM   InvStockOut AS StockOut
WHERE  StockOut.BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND StockOut.StockOutDate >= '2026-11-01'
GROUP BY CASE WHEN EXISTS (SELECT 1 FROM InvStockOutItem AS Line WHERE Line.StockOutID = StockOut.ID)
              THEN 'With lines' ELSE 'Empty (0 lines)' END;

-- For      : G-Q2 Inventory counts per item x store (answer to e-20261115-154 and e-20261120-075), QA - Company, branch Alshellah
-- Purpose  : Every item and store pair of the two branch stores (a stock movement or a store setup row), its quantity, minimum and category, counted per category.
-- Expected : Compare with the Inventory tab: All 363, In Stock 353, Low Stock 1, Out of Stock 12, Negative 22 (23/11). Rule used: below 0 Negative, 0 Out of Stock, above 0 and up to the minimum Low Stock, otherwise In Stock. Only submitted items (DocumentStatusID 2).
-- Status   : Written 23/11
WITH Pairs AS (
    SELECT ItemID, StoreID FROM InvStoreTransaction WHERE StoreID IN ('621d731d-a397-43a7-aa4d-6dc8be591db7', 'f833caab-dc19-43e6-8c0e-f36b80763596')
    UNION
    SELECT ItemID, StoreID FROM InvStoreItem        WHERE StoreID IN ('621d731d-a397-43a7-aa4d-6dc8be591db7', 'f833caab-dc19-43e6-8c0e-f36b80763596')
),
Stock AS (
    SELECT Pairs.ItemID, Pairs.StoreID,
           ISNULL((SELECT SUM(Trx.BaseItemQuantity) FROM InvStoreTransaction AS Trx
                   WHERE Trx.ItemID = Pairs.ItemID AND Trx.StoreID = Pairs.StoreID), 0) AS Quantity,
           Setup.ItemMinQuantity AS Min_Quantity
    FROM   Pairs
    JOIN   InvItem AS Item ON Item.ID = Pairs.ItemID AND Item.DocumentStatusID = 2
    LEFT JOIN InvStoreItem AS Setup ON Setup.ItemID = Pairs.ItemID AND Setup.StoreID = Pairs.StoreID
)
SELECT CASE WHEN Quantity < 0 THEN '4 Negative'
            WHEN Quantity = 0 THEN '3 Out of Stock'
            WHEN Min_Quantity IS NOT NULL AND Quantity <= Min_Quantity THEN '2 Low Stock'
            ELSE '1 In Stock' END AS Category,
       COUNT(*) AS Item_Store_Pairs
FROM   Stock
GROUP BY CASE WHEN Quantity < 0 THEN '4 Negative'
              WHEN Quantity = 0 THEN '3 Out of Stock'
              WHEN Min_Quantity IS NOT NULL AND Quantity <= Min_Quantity THEN '2 Low Stock'
              ELSE '1 In Stock' END
UNION ALL
SELECT '0 All pairs', COUNT(*) FROM Stock
ORDER BY Category;

-- For      : G-Q1b Count of Stock Outs with and without lines (G-Q1 second part, corrected)
-- Purpose  : How many Stock Out documents of November in branch Alshellah have lines and how many are empty.
-- Expected : Two rows: With lines and Empty (0 lines).
-- Status   : Written 23/11
SELECT Docs.Stock_Out_Kind, COUNT(*) AS Documents
FROM  (SELECT CASE WHEN (SELECT COUNT(*) FROM InvStockOutItem AS Line WHERE Line.StockOutID = StockOut.ID) > 0
                   THEN 'With lines' ELSE 'Empty (0 lines)' END AS Stock_Out_Kind
       FROM   InvStockOut AS StockOut
       WHERE  StockOut.BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND StockOut.StockOutDate >= '2026-11-01') AS Docs
GROUP BY Docs.Stock_Out_Kind;

-- For      : G-T1 Stock Out headers (simple, one table)
-- Purpose  : All Stock Out documents of branch Alshellah from 22/11, every column.
-- Expected : RefDocumentID shows the Work Order or invoice each one belongs to.
-- Status   : Written 23/11
SELECT * FROM InvStockOut WHERE BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND StockOutDate >= '2026-11-22' ORDER BY StockOutDate;

-- For      : G-T2 Stock Out lines (simple, one table)
-- Purpose  : All lines of the Stock Outs in G-T1, every column. A Stock Out with no row here is empty.
-- Expected : Compare StockOutID with the ID column of G-T1.
-- Status   : Written 23/11
SELECT * FROM InvStockOutItem WHERE StockOutID IN (SELECT ID FROM InvStockOut WHERE BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND StockOutDate >= '2026-11-22');

-- For      : G-T3 Work Orders (simple, one table)
-- Purpose  : All Work Orders of branch Alshellah from 22/11, every column.
-- Expected : Their ID matches RefDocumentID in G-T1.
-- Status   : Written 23/11
SELECT * FROM SalWorkOrder WHERE BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817' AND WorkOrderDate >= '2026-11-22' ORDER BY WorkOrderDate;

-- For      : G-T4 Store setup per item (simple, one table)
-- Purpose  : All item rows of the two branch stores with min and max, every column.
-- Expected : One row per item x store that has a setup.
-- Status   : Written 23/11
SELECT * FROM InvStoreItem WHERE StoreID IN ('621d731d-a397-43a7-aa4d-6dc8be591db7', 'f833caab-dc19-43e6-8c0e-f36b80763596');

-- For      : G-T5 Stock per item x store (one table, summed)
-- Purpose  : Quantity of every item in each of the two branch stores, from the store transactions.
-- Expected : One row per item x store; Quantity below 0 Negative, 0 Out of Stock.
-- Status   : Written 23/11
SELECT ItemID, StoreID, SUM(BaseItemQuantity) AS Quantity, COUNT(*) AS Movements FROM InvStoreTransaction WHERE StoreID IN ('621d731d-a397-43a7-aa4d-6dc8be591db7', 'f833caab-dc19-43e6-8c0e-f36b80763596') GROUP BY ItemID, StoreID ORDER BY Quantity;

-- For      : G-T6 Inventory counts per item x store, split by item status and item kind
-- Purpose  : Every item x store pair of the two branch stores (movement or setup), grouped by item status (Submitted or other), item kind (service or stock item) and stock category.
-- Expected : Find which group makes the difference between the database pairs and the Inventory tab: All 363, In Stock 353, Low 1, Out of Stock 12, Negative 22.
-- Status   : Written 23/11
WITH Pairs AS (
    SELECT ItemID, StoreID FROM InvStoreTransaction WHERE StoreID IN ('621d731d-a397-43a7-aa4d-6dc8be591db7', 'f833caab-dc19-43e6-8c0e-f36b80763596')
    UNION
    SELECT ItemID, StoreID FROM InvStoreItem WHERE StoreID IN ('621d731d-a397-43a7-aa4d-6dc8be591db7', 'f833caab-dc19-43e6-8c0e-f36b80763596')
),
Stock AS (
    SELECT Pairs.ItemID,
           CASE WHEN Item.DocumentStatusID = 2 THEN 'Submitted' ELSE 'Not submitted' END AS Item_Status,
           CASE WHEN EXISTS (SELECT 1 FROM InvItemService AS Svc WHERE Svc.ID = Pairs.ItemID) THEN 'Service' ELSE 'Stock item' END AS Item_Kind,
           ISNULL((SELECT SUM(Trx.BaseItemQuantity) FROM InvStoreTransaction AS Trx WHERE Trx.ItemID = Pairs.ItemID AND Trx.StoreID = Pairs.StoreID), 0) AS Quantity,
           Setup.ItemMinQuantity AS Min_Quantity
    FROM   Pairs
    JOIN   InvItem AS Item ON Item.ID = Pairs.ItemID
    LEFT JOIN InvStoreItem AS Setup ON Setup.ItemID = Pairs.ItemID AND Setup.StoreID = Pairs.StoreID
),
Classified AS (
    SELECT Item_Status, Item_Kind,
           CASE WHEN Quantity < 0 THEN '4 Negative' WHEN Quantity = 0 THEN '3 Out of Stock'
                WHEN Min_Quantity IS NOT NULL AND Quantity <= Min_Quantity THEN '2 Low Stock' ELSE '1 In Stock' END AS Category
    FROM Stock
)
SELECT Item_Status, Item_Kind, Category, COUNT(*) AS Pairs
FROM   Classified
GROUP BY Item_Status, Item_Kind, Category
ORDER BY Item_Status DESC, Item_Kind, Category



-- For      : G-T7 Columns of the stock in and stock out tables
-- Purpose  : Column names of InvStockIn, InvStockInItem, InvStockOut, InvStockOutItem and InvItemUnit, to write G-T6 from these tables.
-- Expected : Store, item or item unit, and quantity columns.
-- Status   : Written 23/11
SELECT TABLE_NAME, STRING_AGG(COLUMN_NAME, ', ') WITHIN GROUP (ORDER BY ORDINAL_POSITION) AS Columns
FROM   INFORMATION_SCHEMA.COLUMNS
WHERE  TABLE_NAME IN ('InvStockIn', 'InvStockInItem', 'InvStockOut', 'InvStockOutItem', 'InvItemUnit')
GROUP BY TABLE_NAME;

-- For      : G-T8 Inventory counts per item x store from Stock In and Stock Out documents
-- Purpose  : Same as G-T6, but the quantity of each item x store = submitted Stock In lines - submitted Stock Out lines (base quantity), instead of InvStoreTransaction.
-- Expected : Compare with G-T6 and with the Inventory tab: All 363, In Stock 353, Low 1, Out of Stock 12, Negative 22.
-- Status   : Written 23/11
WITH Moves AS (
    SELECT Unit.ItemID, Doc.StoreID, Line.BaseItemQuantity AS Quantity
    FROM   InvStockInItem AS Line
    JOIN   InvStockIn     AS Doc  ON Doc.ID  = Line.StockInID
    JOIN   InvItemUnit    AS Unit ON Unit.ID = Line.ItemUnitID
    WHERE  Doc.StoreID IN ('621d731d-a397-43a7-aa4d-6dc8be591db7', 'f833caab-dc19-43e6-8c0e-f36b80763596') AND Doc.DocumentStatusID = 2
    UNION ALL
    SELECT Unit.ItemID, Doc.StoreID, -Line.BaseItemQuantity
    FROM   InvStockOutItem AS Line
    JOIN   InvStockOut     AS Doc  ON Doc.ID  = Line.StockOutID
    JOIN   InvItemUnit     AS Unit ON Unit.ID = Line.ItemUnitID
    WHERE  Doc.StoreID IN ('621d731d-a397-43a7-aa4d-6dc8be591db7', 'f833caab-dc19-43e6-8c0e-f36b80763596') AND Doc.DocumentStatusID = 2
),
Stock AS (
    SELECT Moves.ItemID, Moves.StoreID, SUM(Moves.Quantity) AS Quantity,
           CASE WHEN Item.DocumentStatusID = 2 THEN 'Submitted' ELSE 'Not submitted' END AS Item_Status,
           CASE WHEN EXISTS (SELECT 1 FROM InvItemService AS Svc WHERE Svc.ID = Moves.ItemID) THEN 'Service' ELSE 'Stock item' END AS Item_Kind,
           MAX(Setup.ItemMinQuantity) AS Min_Quantity
    FROM   Moves
    JOIN   InvItem AS Item ON Item.ID = Moves.ItemID
    LEFT JOIN InvStoreItem AS Setup ON Setup.ItemID = Moves.ItemID AND Setup.StoreID = Moves.StoreID
    GROUP BY Moves.ItemID, Moves.StoreID, Item.DocumentStatusID
),
Classified AS (
    SELECT Item_Status, Item_Kind,
           CASE WHEN Quantity < 0 THEN '4 Negative' WHEN Quantity = 0 THEN '3 Out of Stock'
                WHEN Min_Quantity IS NOT NULL AND Quantity <= Min_Quantity THEN '2 Low Stock' ELSE '1 In Stock' END AS Category
    FROM Stock
)
SELECT Item_Status, Item_Kind, Category, COUNT(*) AS Pairs
FROM   Classified
GROUP BY Item_Status, Item_Kind, Category
ORDER BY Item_Status DESC, Item_Kind, Category;


-- For      : G-T9 Items with no stock in (no opening balance, no adjustment, no purchase)
-- Purpose  : First result: source types of submitted Stock In documents in the two branch stores, with a sample number. Second result: submitted stock items x store that have Stock Out lines but no Stock In line at all.
-- Expected : The user expects 3 items with no opening balance or adjustment.
-- Status   : Written 23/11
SELECT Doc.RefDocumentTypeID, COUNT(DISTINCT Doc.ID) AS Stock_In_Documents, MIN(Doc.StockInNumber) AS Sample_No
FROM   InvStockIn AS Doc
WHERE  Doc.StoreID IN ('621d731d-a397-43a7-aa4d-6dc8be591db7', 'f833caab-dc19-43e6-8c0e-f36b80763596') AND Doc.DocumentStatusID = 2
GROUP BY Doc.RefDocumentTypeID;

SELECT Item.ItemName, Item.ItemNumber, Store.StoreName,
       -SUM(Line.BaseItemQuantity) AS Quantity, COUNT(*) AS Stock_Out_Lines
FROM   InvStockOutItem AS Line
JOIN   InvStockOut     AS Doc   ON Doc.ID   = Line.StockOutID
JOIN   InvItemUnit     AS Unit  ON Unit.ID  = Line.ItemUnitID
JOIN   InvItem         AS Item  ON Item.ID  = Unit.ItemID AND Item.DocumentStatusID = 2
JOIN   InvStore        AS Store ON Store.ID = Doc.StoreID
WHERE  Doc.StoreID IN ('621d731d-a397-43a7-aa4d-6dc8be591db7', 'f833caab-dc19-43e6-8c0e-f36b80763596') AND Doc.DocumentStatusID = 2
  AND  NOT EXISTS (SELECT 1 FROM InvItemService AS Svc WHERE Svc.ID = Item.ID)
  AND  NOT EXISTS (SELECT 1
                   FROM   InvStockInItem AS InLine
                   JOIN   InvStockIn     AS InDoc  ON InDoc.ID  = InLine.StockInID
                   JOIN   InvItemUnit    AS InUnit ON InUnit.ID = InLine.ItemUnitID
                   WHERE  InUnit.ItemID = Item.ID AND InDoc.StoreID = Doc.StoreID AND InDoc.DocumentStatusID = 2)
GROUP BY Item.ItemName, Item.ItemNumber, Store.StoreName
ORDER BY Item.ItemName;

-- For      : G-T10 Inventory counts with the developer rules (branch Alshellah)
-- Purpose  : Count items the way the dashboard does: submitted Product and ProductPackage items of the branch, every item x branch store pair (movement or InvStoreItem row), items with no pair count as Out of Stock, each category counts distinct items.
-- Expected : Same as the Inventory tab of 23/11: All 363, In Stock 353, Low Stock 1, Out of Stock 12, Negative 22.
-- Status   : Written 23/11
WITH BranchStores AS (
    SELECT ID AS StoreID FROM InvStore WHERE IsApplyToAllBranch = 1
    UNION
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
    SELECT ItemID,
           CASE WHEN Quantity < 0 THEN '4 Negative'
                WHEN Quantity = 0 THEN '3 Out of Stock'
                WHEN Min_Quantity > 0 AND Quantity <= Min_Quantity THEN '2 Low Stock'
                ELSE '1 In Stock' END AS Category
    FROM   Rows
)
SELECT Category, COUNT(DISTINCT ItemID) AS Items, COUNT(*) AS Item_Store_Rows
FROM   Classified
GROUP BY Category
UNION ALL
SELECT '0 All', COUNT(DISTINCT ItemID), COUNT(*) FROM Classified
ORDER BY Category;

-- For      : G-T11 Negative and Out of Stock items by name (developer rules, branch Alshellah)
-- Purpose  : The item x store rows behind the Negative (29) and Out of Stock (11) counts of G-T10, with item name, number, store, quantity, to compare row by row with the Inventory tab (Negative 22, Out of Stock 12).
-- Expected : Shows which 7 negative items and which out of stock item differ from the screen.
-- Status   : Written 23/11
WITH BranchStores AS (
    SELECT ID AS StoreID FROM InvStore WHERE IsApplyToAllBranch = 1
    UNION
    SELECT StoreID FROM InvStoreBranch WHERE BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817'
),
Items AS (
    SELECT Item.ID AS ItemID FROM InvItem AS Item
    WHERE  Item.DocumentStatusID = 2 AND Item.ItemTypeID IN (1, 3)
      AND (Item.IsApplyToAllBranch = 1 OR EXISTS (SELECT 1 FROM InvItemBranch AS IB WHERE IB.ItemID = Item.ID AND IB.BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817'))
),
Pairs AS (
    SELECT Trx.ItemID, Trx.StoreID FROM InvStoreTransaction AS Trx
    WHERE  Trx.StoreID IN (SELECT StoreID FROM BranchStores) AND Trx.ItemID IN (SELECT ItemID FROM Items)
    UNION
    SELECT Setup.ItemID, Setup.StoreID FROM InvStoreItem AS Setup
    WHERE  Setup.StoreID IN (SELECT StoreID FROM BranchStores) AND Setup.ItemID IN (SELECT ItemID FROM Items)
),
Rows AS (
    SELECT Items.ItemID, Pairs.StoreID,
           ISNULL((SELECT SUM(Trx.BaseItemQuantity) FROM InvStoreTransaction AS Trx WHERE Trx.ItemID = Items.ItemID AND Trx.StoreID = Pairs.StoreID), 0) AS Quantity
    FROM   Items LEFT JOIN Pairs ON Pairs.ItemID = Items.ItemID
)
SELECT CASE WHEN Rows.Quantity < 0 THEN 'Negative' ELSE 'Out of Stock' END AS Category,
       Item.ItemName, Item.ItemNumber, ISNULL(Store.StoreName, '-- no store') AS Store_Name,
       CASE WHEN EXISTS (SELECT 1 FROM InvStoreBranch AS SB WHERE SB.StoreID = Rows.StoreID AND SB.BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817') THEN 'Branch store' ELSE 'All-branch store' END AS Store_Kind,
       Rows.Quantity
FROM   Rows
JOIN   InvItem AS Item ON Item.ID = Rows.ItemID
LEFT JOIN InvStore AS Store ON Store.ID = Rows.StoreID
WHERE  Rows.Quantity <= 0
ORDER BY Category, Store_Kind, Item.ItemName;

-- For      : G-T12 Inventory counts with the developer rules, branch stores only (InvStoreBranch)
-- Purpose  : Same as G-T10 but without the IsApplyToAllBranch stores. Count items the way the dashboard does: submitted Product and ProductPackage items of the branch, every item x branch store pair (movement or InvStoreItem row), items with no pair count as Out of Stock, each category counts distinct items.
-- Expected : Same as the Inventory tab of 23/11: All 363, In Stock 353, Low Stock 1, Out of Stock 12, Negative 22.
-- Status   : Written 23/11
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
    SELECT ItemID,
           CASE WHEN Quantity < 0 THEN '4 Negative'
                WHEN Quantity = 0 THEN '3 Out of Stock'
                WHEN Min_Quantity > 0 AND Quantity <= Min_Quantity THEN '2 Low Stock'
                ELSE '1 In Stock' END AS Category
    FROM   Rows
)
SELECT Category, COUNT(DISTINCT ItemID) AS Items, COUNT(*) AS Item_Store_Rows
FROM   Classified
GROUP BY Category
UNION ALL
SELECT '0 All', COUNT(DISTINCT ItemID), COUNT(*) FROM Classified
ORDER BY Category;




-- =============================================================================
-- G-ITEM-QTY  Quantity of one item per store (2026-11-26)
-- Item ID  : 79d096de-5880-4414-b445-c61ef7f10e48
-- Purpose  : current quantity per store from InvStoreTransaction, compare with
--            CURRENT Qty on the POS Dashboard Inventory tab
-- Status   : Written
-- =============================================================================
SELECT  Trx.StoreID,
        Store.StoreName                               AS Store_Name,
        SUM(Trx.BaseItemQuantity)                     AS Current_Quantity,
        SUM(CASE WHEN Trx.BaseItemQuantity > 0 THEN Trx.BaseItemQuantity ELSE 0 END) AS Total_In,
        SUM(CASE WHEN Trx.BaseItemQuantity < 0 THEN -Trx.BaseItemQuantity ELSE 0 END) AS Total_Out,
        COUNT(*)                                      AS Movements
FROM    InvStoreTransaction AS Trx
LEFT JOIN InvStore         AS Store ON Store.ID = Trx.StoreID
WHERE   Trx.ItemID = '79d096de-5880-4414-b445-c61ef7f10e48'
GROUP BY Trx.StoreID, Store.StoreName
ORDER BY Store_Name;

-- =====================================================================
-- Section: Regression Runner DB checks   |   2026-12-17   |   tool tools/regression-runner (app/data/checks.json is the source the tool runs)
-- The tool runs these read only, with the values as SQL parameters, and saves the exact SQL and the CSV of every run in its run folder.
-- Run the whole section as one batch in SSMS: the DECLARE values below are examples from Regression Run 84 (02/12/2026, build 1.2.554).
-- =====================================================================
DECLARE @BranchID uniqueidentifier = 'ff31fb19-e1c3-4f75-834b-7341cfe74817';   -- Alshellah
DECLARE @StoreIDs nvarchar(4000) = N'621d731d-a397-43a7-aa4d-6dc8be591db7,f833caab-dc19-43e6-8c0e-f36b80763596';
DECLARE @WoNo nvarchar(4000) = N'TO_11000267', @InvNo nvarchar(4000) = N'TO_11000178', @RtnNo nvarchar(4000) = N'TO_11000026';
DECLARE @Day date = '2026-12-02', @Item nvarchar(4000) = N'Tire - Item', @Customer nvarchar(4000) = N'QA_REG84', @Plate nvarchar(4000) = N'8484RGB';

-- For      : G-RR1 Regression Runner check 'wo': Work Order: header, lines, invoice and stock links
-- Purpose  : Shows the Work Order as saved: vehicle, status, totals and every line. Compare with the WO screen.
-- Expected : Header totals and lines equal the cart. A voided WO has no linked invoice and no store rows.
-- Status   : Executed 17/12 (tool self-test): WO - TO_11000267 Car Wash + Tire, 521.74 + 78.26 = 600.00, same as R3
-- Work Order header
SELECT wo.WorkOrderNumber, ds.DocumentStatusName AS WO_Status, v.VehiclePlate, c.CustomerName AS Vehicle_Customer, wo.PriceListID,
       wo.WorkOrderBeforeTaxAmount AS Before_Tax, wo.WorkOrderDiscountAmount AS Discount, wo.WorkOrderTaxAmount AS Tax, wo.WorkOrderTotalAmount AS Total,
       wo.WorkOrderDate,
       (SELECT COUNT(*) FROM SalWorkOrderInvoice l WHERE l.WorkOrderID = wo.ID) AS Linked_Invoices,
       (SELECT COUNT(*) FROM InvStoreTransaction t WHERE t.DocumentID = wo.ID) AS Store_Rows_On_WO
FROM   SalWorkOrder wo
JOIN   AutVehicle v ON v.ID = wo.VehicleID
LEFT JOIN SalCustomer c ON c.ID = v.CustomerID
LEFT JOIN GenLkpDocumentStatus ds ON ds.ID = wo.DocumentStatusID
WHERE  wo.BranchID = @BranchID AND wo.WorkOrderNumber LIKE '%' + @WoNo
ORDER BY wo.WorkOrderDate DESC;
-- Work Order lines
SELECT i.ItemName,
       CASE WHEN EXISTS (SELECT 1 FROM InvItemService s WHERE s.ID = i.ID) THEN 'Service' ELSE 'Stock item' END AS Item_Kind,
       li.ItemQuantity, li.ItemPrice, li.ItemBeforeTaxAmount AS Before_Tax, li.ItemTaxAmount AS Tax, li.ItemTotalAmount AS Total
FROM   SalWorkOrderItem li
JOIN   SalWorkOrder wo ON wo.ID = li.WorkOrderID
JOIN   InvItem i ON i.ID = li.ItemID
WHERE  wo.BranchID = @BranchID AND wo.WorkOrderNumber LIKE '%' + @WoNo
ORDER BY i.ItemName;

-- For      : G-RR2 Regression Runner check 'wo-payment': Invoice and payments of a Work Order
-- Purpose  : The Sales Invoice created when the WO was paid, its totals, and every payment line with its method and details.
-- Expected : One invoice per paid WO. Payments add up to the invoice total. Card type, card number (masked) and the manual method details match what was typed.
-- Status   : Executed 17/12 (tool self-test): WO TO_11000270 Cash 40 + Credit Card 60 type Mada, same as R11 after the 10/12 card type migration
-- Invoice of the Work Order
SELECT inv.InvoiceNumber, inv.InvoiceDate, inv.DocumentStatusID AS Invoice_Status,
       inv.InvoiceBeforeDiscountAmount AS Before_Discount, inv.InvoiceDiscountAmount AS Discount,
       inv.InvoiceBeforeTaxAmount AS Before_Tax, inv.InvoiceTaxAmount AS Tax, inv.InvoiceTotalAmount AS Total
FROM   SalInvoice inv
JOIN   SalWorkOrderInvoice link ON link.InvoiceID = inv.ID
JOIN   SalWorkOrder wo ON wo.ID = link.WorkOrderID
WHERE  wo.BranchID = @BranchID AND wo.WorkOrderNumber LIKE '%' + @WoNo;
-- Payment lines
SELECT inv.InvoiceNumber, r.InvoiceReceiptNumber, r.InvoiceReceiptDate, ri.InvoicePaidAmount AS Paid, ri.InvoiceRemainingAmount AS Remaining,
       m.PaymentMethodName, p.PaymentAmount, ct.CreditCardTypeName AS Card_Type,
       JSON_VALUE(p.PaymentInfoJson, '$.CardNumber') AS Card_Number, JSON_VALUE(p.PaymentInfoJson, '$.TransactionNo') AS Transaction_No,
       p.PaymentInfoJson
FROM   SalInvoice inv
JOIN   SalWorkOrderInvoice link ON link.InvoiceID = inv.ID
JOIN   SalWorkOrder wo ON wo.ID = link.WorkOrderID
JOIN   SalInvoiceReceiptInvoice ri ON ri.InvoiceID = inv.ID
JOIN   SalInvoiceReceipt r ON r.ID = ri.InvoiceReceiptID
JOIN   SalInvoiceReceiptPayment p ON p.InvoiceReceiptID = r.ID
JOIN   GenLkpPaymentMethod m ON m.ID = p.PaymentMethodID
LEFT JOIN FinCreditCardType ct ON ct.ID = TRY_CAST(JSON_VALUE(p.PaymentInfoJson, '$.CreditCardTypeID') AS uniqueidentifier)
WHERE  wo.BranchID = @BranchID AND wo.WorkOrderNumber LIKE '%' + @WoNo
ORDER BY r.InvoiceReceiptDate, m.PaymentMethodName;

-- For      : G-RR3 Regression Runner check 'invoice-stock': Stock movements of an invoice
-- Purpose  : Store transaction rows written for the invoice (sale rows are negative; a return of this invoice adds positive rows on the same invoice), and the current quantity of those items per store.
-- Expected : One negative row per stock item sold, at the item cost. A service has no row. The current quantity equals CURRENT Qty on the POS Dashboard Inventory tab.
-- Status   : Executed 17/12 (tool self-test): INV - TO_11000178 Tire -1 at 55.00 (R5) and the return rows +1 on the same invoice (KB section 5 item 3)
-- Store transactions of the invoice
SELECT inv.InvoiceNumber, i.ItemName, s.StoreName, t.BaseItemQuantity AS Quantity, t.ItemCost, t.BaseItemQuantity * t.ItemCost AS Value, t.DocumentDate, t.DocumentTypeID
FROM   InvStoreTransaction t
JOIN   SalInvoice inv ON inv.ID = t.DocumentID
JOIN   InvItem i ON i.ID = t.ItemID
LEFT JOIN InvStore s ON s.ID = t.StoreID
WHERE  inv.BranchID = @BranchID AND inv.InvoiceNumber LIKE '%' + @InvNo
ORDER BY t.DocumentDate, i.ItemName;
-- Current quantity of these items per store
SELECT i.ItemName, s.StoreName, SUM(t.BaseItemQuantity) AS Current_Quantity,
       (SELECT MAX(si.ItemMinQuantity) FROM InvStoreItem si WHERE si.ItemID = t.ItemID AND si.StoreID = t.StoreID) AS Min_Quantity,
       COUNT(*) AS Movements
FROM   InvStoreTransaction t
JOIN   InvItem i ON i.ID = t.ItemID
LEFT JOIN InvStore s ON s.ID = t.StoreID
WHERE  t.ItemID IN (SELECT t2.ItemID FROM InvStoreTransaction t2 JOIN SalInvoice inv ON inv.ID = t2.DocumentID
                    WHERE inv.BranchID = @BranchID AND inv.InvoiceNumber LIKE '%' + @InvNo)
GROUP BY i.ItemName, s.StoreName, t.ItemID, t.StoreID
ORDER BY i.ItemName, s.StoreName;

-- For      : G-RR4 Regression Runner check 'return': Return: header, original invoice and refund
-- Purpose  : The Sales Return, the invoice it returns, how it was refunded, and the stock rows on the original invoice.
-- Expected : Return total equals the returned amount. Refund is Cash (business rule). Stock items come back as positive rows at the same cost.
-- Status   : Executed 17/12 (tool self-test): RTN - TO_11000026 599.997, refund Cash, same as R6
-- Return and its original invoice
SELECT r.ReturnNumber, r.ReturnDate, r.ReturnBeforeTaxAmount AS Before_Tax, r.ReturnTaxAmount AS Tax, r.ReturnTotalAmount AS Total,
       inv.InvoiceNumber AS Original_Invoice, inv.InvoiceTotalAmount AS Invoice_Total
FROM   SalReturn r
LEFT JOIN SalInvoice inv ON inv.ID = r.InvoiceID
WHERE  r.BranchID = @BranchID AND r.ReturnNumber LIKE '%' + @RtnNo;
-- Refund lines
SELECT r.ReturnNumber, rr.ReturnReceiptDate, m.PaymentMethodName, p.PaymentAmount
FROM   SalReturn r
JOIN   SalReturnReceiptReturn rrr ON rrr.ReturnID = r.ID
JOIN   SalReturnReceipt rr ON rr.ID = rrr.ReturnReceiptID
JOIN   SalReturnReceiptPayment p ON p.ReturnReceiptID = rr.ID
JOIN   GenLkpPaymentMethod m ON m.ID = p.PaymentMethodID
WHERE  r.BranchID = @BranchID AND r.ReturnNumber LIKE '%' + @RtnNo;
-- Stock rows on the original invoice (sale and return)
SELECT i.ItemName, s.StoreName, t.BaseItemQuantity AS Quantity, t.ItemCost, t.DocumentDate, t.DocumentTypeID
FROM   SalReturn r
JOIN   InvStoreTransaction t ON t.DocumentID = r.InvoiceID
JOIN   InvItem i ON i.ID = t.ItemID
LEFT JOIN InvStore s ON s.ID = t.StoreID
WHERE  r.BranchID = @BranchID AND r.ReturnNumber LIKE '%' + @RtnNo
ORDER BY t.DocumentDate;

-- For      : G-RR5 Regression Runner check 'day': Day figures: sales, VAT, Work Orders and payments
-- Purpose  : The figures behind the POS Dashboard Overview and Executive Summary for one date in the branch.
-- Expected : Daily Sales = invoice total minus return total. Output VAT = invoice VAT minus return VAT. Input VAT = purchase VAT minus purchase return VAT. Payment rows equal the Cash tab.
-- Status   : Executed 17/12 (tool self-test) for 02/12: 9 invoices 1356.45, 1 return 600.00, day TO_11000043
-- Invoices and returns of the day
SELECT 'Invoices' AS Documents, COUNT(*) AS Count_, SUM(InvoiceTotalAmount) AS Total_Incl_VAT, SUM(InvoiceBeforeTaxAmount) AS Net_Excl_VAT, SUM(InvoiceTaxAmount) AS VAT
FROM   SalInvoice WHERE BranchID = @BranchID AND CAST(InvoiceDate AS DATE) = @Day AND DocumentStatusID = 2
UNION ALL
SELECT 'Invoices not submitted', COUNT(*), SUM(InvoiceTotalAmount), NULL, NULL
FROM   SalInvoice WHERE BranchID = @BranchID AND CAST(InvoiceDate AS DATE) = @Day AND DocumentStatusID <> 2
UNION ALL
SELECT 'Returns', COUNT(*), SUM(ReturnTotalAmount), SUM(ReturnBeforeTaxAmount), SUM(ReturnTaxAmount)
FROM   SalReturn WHERE BranchID = @BranchID AND CAST(ReturnDate AS DATE) = @Day;
-- Working days opened on that date
SELECT WorkingDayNumber, OpenDate, OpenBalanceCashAmount AS Opening_Cash, IsClosed
FROM   SalWorkingDay
WHERE  BranchID = @BranchID AND CAST(OpenDate AS DATE) = @Day
ORDER BY OpenDate;
-- Work Orders of those working days by status
SELECT ds.DocumentStatusName AS WO_Status, COUNT(*) AS Work_Orders, SUM(wo.WorkOrderTotalAmount) AS Total
FROM   SalWorkOrder wo
JOIN   SalWorkingDay wd ON wd.ID = wo.WorkingDayID
LEFT JOIN GenLkpDocumentStatus ds ON ds.ID = wo.DocumentStatusID
WHERE  wo.BranchID = @BranchID AND CAST(wd.OpenDate AS DATE) = @Day
GROUP BY ds.DocumentStatusName
ORDER BY ds.DocumentStatusName;
-- Received and refunded per payment method
SELECT m.PaymentMethodName, SUM(p.PaymentAmount) AS Received,
       ISNULL((SELECT SUM(rp.PaymentAmount) FROM SalReturnReceiptPayment rp JOIN SalReturnReceipt rr ON rr.ID = rp.ReturnReceiptID
               WHERE rr.BranchID = @BranchID AND CAST(rr.ReturnReceiptDate AS DATE) = @Day AND rp.PaymentMethodID = m.ID), 0) AS Refunded
FROM   SalInvoiceReceiptPayment p
JOIN   SalInvoiceReceipt r ON r.ID = p.InvoiceReceiptID
JOIN   GenLkpPaymentMethod m ON m.ID = p.PaymentMethodID
WHERE  r.BranchID = @BranchID AND CAST(r.InvoiceReceiptDate AS DATE) = @Day
GROUP BY m.PaymentMethodName, m.ID
ORDER BY m.PaymentMethodName;
-- Input VAT: purchase invoices and purchase returns
SELECT 'Purchase invoices' AS Documents, COUNT(*) AS Count_, SUM(InvoiceTaxAmount) AS VAT
FROM   ProInvoice WHERE BranchID = @BranchID AND CAST(InvoiceDate AS DATE) = @Day AND DocumentStatusID = 2
UNION ALL
SELECT 'Purchase returns', COUNT(*), SUM(ReturnTaxAmount)
FROM   ProReturn WHERE BranchID = @BranchID AND CAST(ReturnDate AS DATE) = @Day AND DocumentStatusID = 2;

-- For      : G-RR6 Regression Runner check 'day-invoices': Each invoice and return of the day (Executive Summary change)
-- Purpose  : Every invoice of the date in time order with the change it makes when it is paid: Daily Sales = total, Net Sales = before tax, Output VAT = tax, Cost = cost of the items sold (negative store rows of the invoice), Gross Profit = net minus cost. Then the returns of the date with the cost they put back.
-- Expected : Running totals give the Executive Summary after each invoice. A return reverses its part: Daily Sales and Output VAT go down by the return total and VAT; Gross Profit goes down by the return net minus Cost_Returned.
-- Status   : Written 17/12 (sale cost split from returned cost after the self-test; first version executed)
-- Invoices of the day with running totals
WITH x AS (
  SELECT inv.InvoiceNumber, wo.WorkOrderNumber, inv.InvoiceDate AS Invoice_Time, inv.DocumentStatusID AS Invoice_Status,
         inv.InvoiceTotalAmount AS Total, inv.InvoiceBeforeTaxAmount AS Net, inv.InvoiceTaxAmount AS VAT,
         ISNULL((SELECT SUM(-t.BaseItemQuantity * t.ItemCost) FROM InvStoreTransaction t WHERE t.DocumentID = inv.ID AND t.BaseItemQuantity < 0), 0) AS Cost
  FROM   SalInvoice inv
  LEFT JOIN SalWorkOrderInvoice link ON link.InvoiceID = inv.ID
  LEFT JOIN SalWorkOrder wo ON wo.ID = link.WorkOrderID
  WHERE  inv.BranchID = @BranchID AND CAST(inv.InvoiceDate AS DATE) = @Day)
SELECT InvoiceNumber, WorkOrderNumber, CONVERT(varchar(8), Invoice_Time, 108) AS Time_, Invoice_Status, Total, Net, VAT, Cost, Net - Cost AS Gross_Profit,
       SUM(Total) OVER (ORDER BY Invoice_Time ROWS UNBOUNDED PRECEDING) AS Running_Sales,
       SUM(VAT) OVER (ORDER BY Invoice_Time ROWS UNBOUNDED PRECEDING) AS Running_VAT,
       SUM(Net - Cost) OVER (ORDER BY Invoice_Time ROWS UNBOUNDED PRECEDING) AS Running_Gross_Profit
FROM   x ORDER BY Invoice_Time;
-- Returns of the day with the cost put back
SELECT r.ReturnNumber, CONVERT(varchar(8), r.ReturnDate, 108) AS Time_, inv.InvoiceNumber AS Original_Invoice,
       r.ReturnTotalAmount AS Total, r.ReturnBeforeTaxAmount AS Net, r.ReturnTaxAmount AS VAT,
       ISNULL((SELECT SUM(t.BaseItemQuantity * t.ItemCost) FROM InvStoreTransaction t WHERE t.DocumentID = r.InvoiceID AND t.BaseItemQuantity > 0), 0) AS Cost_Returned_All_Returns_Of_Invoice
FROM   SalReturn r
LEFT JOIN SalInvoice inv ON inv.ID = r.InvoiceID
WHERE  r.BranchID = @BranchID AND CAST(r.ReturnDate AS DATE) = @Day
ORDER BY r.ReturnDate;

-- For      : G-RR7 Regression Runner check 'item-stock': Quantity of one item per store
-- Purpose  : Current quantity of an item in every store, from the store transactions, with total in, total out and the minimum quantity.
-- Expected : Current quantity equals CURRENT Qty on the POS Dashboard Inventory tab for the same item and store. Expected quantity = quantity before + in - out.
-- Status   : Executed 17/12 (tool self-test, rows returned)
-- Quantity per item and store
SELECT i.ItemName, i.ItemNumber, s.StoreName, SUM(t.BaseItemQuantity) AS Current_Quantity,
       SUM(CASE WHEN t.BaseItemQuantity > 0 THEN t.BaseItemQuantity ELSE 0 END) AS Total_In,
       SUM(CASE WHEN t.BaseItemQuantity < 0 THEN -t.BaseItemQuantity ELSE 0 END) AS Total_Out,
       (SELECT MAX(si.ItemMinQuantity) FROM InvStoreItem si WHERE si.ItemID = t.ItemID AND si.StoreID = t.StoreID) AS Min_Quantity,
       COUNT(*) AS Movements, MAX(t.DocumentDate) AS Last_Movement
FROM   InvStoreTransaction t
JOIN   InvItem i ON i.ID = t.ItemID
LEFT JOIN InvStore s ON s.ID = t.StoreID
WHERE  i.ItemName LIKE '%' + @Item + '%'
GROUP BY i.ItemName, i.ItemNumber, s.StoreName, t.ItemID, t.StoreID
ORDER BY i.ItemName, s.StoreName;

-- For      : G-RR8 Regression Runner check 'stock-status': Stock status counts in the branch stores
-- Purpose  : Every item and store pair of the branch stores (Settings, Store IDs) with its calculated status: below 0 Negative, 0 Out of Stock, above 0 and up to the minimum Low Stock, otherwise In Stock.
-- Expected : Counts compare with the Inventory card and tab (In Stock, Low, Out of Stock, Negative). The second result lists the Negative, Out of Stock and Low rows by name.
-- Status   : Executed 17/12 (tool self-test, rows returned)
-- Count per status
WITH Bal AS (
  SELECT t.StoreID, t.ItemID, SUM(t.BaseItemQuantity) AS Qty
  FROM   InvStoreTransaction t
  WHERE  t.StoreID IN (SELECT TRY_CAST(LTRIM(RTRIM(value)) AS uniqueidentifier) FROM STRING_SPLIT(@StoreIDs, ','))
  GROUP BY t.StoreID, t.ItemID),
Cls AS (
  SELECT b.*, si.ItemMinQuantity AS Min_Qty,
         CASE WHEN b.Qty < 0 THEN 'Negative' WHEN b.Qty = 0 THEN 'Out of Stock'
              WHEN si.ItemMinQuantity IS NOT NULL AND b.Qty <= si.ItemMinQuantity THEN 'Low Stock' ELSE 'In Stock' END AS Status_Calc
  FROM   Bal b JOIN InvItem i ON i.ID = b.ItemID AND i.DocumentStatusID = 2
  LEFT JOIN InvStoreItem si ON si.StoreID = b.StoreID AND si.ItemID = b.ItemID)
SELECT Status_Calc, COUNT(*) AS Item_Store_Rows FROM Cls GROUP BY Status_Calc
UNION ALL SELECT 'Total', COUNT(*) FROM Cls;
-- Negative, Out of Stock and Low rows
WITH Bal AS (
  SELECT t.StoreID, t.ItemID, SUM(t.BaseItemQuantity) AS Qty
  FROM   InvStoreTransaction t
  WHERE  t.StoreID IN (SELECT TRY_CAST(LTRIM(RTRIM(value)) AS uniqueidentifier) FROM STRING_SPLIT(@StoreIDs, ','))
  GROUP BY t.StoreID, t.ItemID)
SELECT CASE WHEN b.Qty < 0 THEN 'Negative' WHEN b.Qty = 0 THEN 'Out of Stock' ELSE 'Low Stock' END AS Status_Calc,
       i.ItemName, s.StoreName, b.Qty AS Quantity, si.ItemMinQuantity AS Min_Qty
FROM   Bal b JOIN InvItem i ON i.ID = b.ItemID AND i.DocumentStatusID = 2
LEFT JOIN InvStore s ON s.ID = b.StoreID
LEFT JOIN InvStoreItem si ON si.StoreID = b.StoreID AND si.ItemID = b.ItemID
WHERE  b.Qty <= 0 OR (si.ItemMinQuantity IS NOT NULL AND b.Qty <= si.ItemMinQuantity)
ORDER BY Status_Calc, i.ItemName;

-- For      : G-RR9 Regression Runner check 'customer': Customer and vehicle
-- Purpose  : A customer created or changed in the Portal, its vehicles, and a vehicle by plate with its customer and price list.
-- Expected : Submitted customer and vehicle (status 2) with the values entered in the Portal, and the vehicle linked to the customer, before checking that they reach the app after Sync.
-- Status   : Executed 17/12 (tool self-test, rows returned)
-- Customer and its vehicles
SELECT c.CustomerName, c.DocumentStatusID AS Customer_Status, c.CurrencyID, c.CustomerMobileNumber, c.PriceListID,
       v.VehiclePlate, v.DocumentStatusID AS Vehicle_Status
FROM   SalCustomer c
LEFT JOIN AutVehicle v ON v.CustomerID = c.ID
WHERE  @Customer <> '' AND c.CustomerName LIKE '%' + @Customer + '%'
ORDER BY c.CustomerName;
-- Vehicle by plate
SELECT v.VehiclePlate, v.DocumentStatusID AS Vehicle_Status, c.CustomerName, c.PriceListID AS Customer_Price_List
FROM   AutVehicle v
LEFT JOIN SalCustomer c ON c.ID = v.CustomerID
WHERE  @Plate <> '' AND v.VehiclePlate LIKE '%' + @Plate + '%';

-- For      : G-RR10 Regression Runner check 'item-setup': Item: status, prices and service reminder setup
-- Purpose  : An item by name: its status and type, its price on every price list, and its service reminder interval (source of the sticker next mileage and next date).
-- Expected : WO line price equals the price list price including VAT (ItemPrice x 1.15). Sticker next mileage = current mileage + ServiceEveryMiles.
-- Status   : Executed 17/12 (tool self-test, rows returned)
-- Item status and type
SELECT i.ItemName, i.ItemNumber, i.DocumentStatusID AS Item_Status, i.ItemTypeID,
       CASE WHEN EXISTS (SELECT 1 FROM InvItemService s WHERE s.ID = i.ID) THEN 'Service' ELSE 'Stock item' END AS Item_Kind
FROM   InvItem i
WHERE  i.ItemName LIKE '%' + @Item + '%'
ORDER BY i.ItemName;
-- Price on each price list
SELECT i.ItemName, pli.PriceListID, pli.ItemPrice AS Price_Excl_VAT, ROUND(pli.ItemPrice * 1.15, 2) AS Price_Incl_VAT_15
FROM   SalPriceListItem pli
JOIN   InvItemUnit u ON u.ID = pli.ItemUnitID
JOIN   InvItem i ON i.ID = u.ItemID
WHERE  i.ItemName LIKE '%' + @Item + '%'
ORDER BY i.ItemName, pli.PriceListID;
-- Service reminder setup
SELECT i.ItemName, s.ServiceEveryMiles, s.ServiceEveryPeriodTypeID, s.ServiceEveryPeriodTypeValue
FROM   InvItemService s
JOIN   InvItem i ON i.ID = s.ID
WHERE  i.ItemName LIKE '%' + @Item + '%'
ORDER BY i.ItemName;

-- For      : G-RR11 Regression Runner check 'payment-setup': Payment methods and Credit Card types
-- Purpose  : The payment method list and the card types defined on the Portal form Credit Card Type List with their status.
-- Expected : Only Submitted card types are offered in the MAC1 Type list.
-- Status   : Executed 17/12 (tool self-test, rows returned)
-- Payment methods
SELECT ID, PaymentMethodCode, PaymentMethodName, ModifiedOn
FROM   GenLkpPaymentMethod
ORDER BY ID;
-- Credit Card types
SELECT ct.CreditCardTypeName, ds.DocumentStatusName, ct.ModifiedOn
FROM   FinCreditCardType ct
JOIN   GenLkpDocumentStatus ds ON ds.ID = ct.DocumentStatusID
ORDER BY ct.CreditCardTypeName;

-- For      : G-RR12 Regression Runner check 'stores': Stores of the company (for Settings)
-- Purpose  : Store names and IDs, to fill the branch store IDs in Settings.
-- Expected : Lookup, no expected value.
-- Status   : Executed 17/12 (tool self-test, rows returned)
-- Stores
SELECT ID, StoreName FROM InvStore ORDER BY StoreName;

-- For      : G-RR13 Regression Runner check 'branches': Branches of the company (for Settings)
-- Purpose  : Branch rows, to fill the branch ID in Settings.
-- Expected : Lookup, no expected value.
-- Status   : Executed 17/12 (tool self-test, rows returned)
-- Branches
SELECT TOP 50 * FROM GenBranch;
-- For      : G-RR14 Regression Runner check 'return-by-invoice': Returns of an invoice (for the automatic run)
-- Purpose  : Finds the credit note (RTN number) made from an invoice, so the automatic return case (TC-WO-065) can check it.
-- Expected : One return of the invoice made by the run (17/12: INV - TO_11000260 gave RTN - TO_11000031, 25.00).
-- Status   : Executed 17/12 (automatic run of TC-WO-065, row returned and matched the Return Completed dialog)
-- Returns of the invoice
DECLARE @InvNo NVARCHAR(50) = N'TO_11000260';
SELECT TOP 10 r.ReturnNumber, r.ReturnDate, r.ReturnTotalAmount AS Total, inv.InvoiceNumber AS Original_Invoice
FROM   SalReturn r
JOIN   SalInvoice inv ON inv.ID = r.InvoiceID
WHERE  r.BranchID = @BranchID AND inv.InvoiceNumber LIKE '%' + @InvNo
ORDER BY r.ReturnDate DESC;


-- For      : G-RR15 Regression Runner team readiness, Phase 1 investigation: InvStoreBranch keys
-- Purpose  : Confirm from the metadata how InvStoreBranch links stores to branches (columns, primary key,
--            foreign keys), before the tool uses it to tie a tester's stores to the tester's branch.
-- Expected : Unknown until run (no assumption): columns, PK and FKs as the metadata gives them.
-- Status   : Executed and Verified 19/12: columns ID, StoreID, BranchID, IsDefault, ModifiedOn; PK_InvStoreBranch (ID);
--            UQ_InvStoreBranch_StoreID_BranchID; FK_InvStoreBranch_GenBranch (BranchID -> GenBranch.ID);
--            FK_InvStoreBranch_InvStore (StoreID -> InvStore.ID). Alshellah: 3 stores (Select Items, Mohammad Store Branch - 2,
--            Mohammad store - Branch Store = IsDefault 1); all three have InvStore.IsApplyToAllBranch = 1.
-- Q1 Columns
SELECT c.column_id, c.name AS ColumnName, t.name AS TypeName, c.is_nullable
FROM   sys.columns c JOIN sys.types t ON t.user_type_id = c.user_type_id
WHERE  c.object_id = OBJECT_ID('InvStoreBranch')
ORDER BY c.column_id;
-- Q2 Primary key and unique indexes
SELECT i.name AS IndexName, i.is_primary_key, i.is_unique, COL_NAME(ic.object_id, ic.column_id) AS ColumnName
FROM   sys.indexes i JOIN sys.index_columns ic ON ic.object_id = i.object_id AND ic.index_id = i.index_id
WHERE  i.object_id = OBJECT_ID('InvStoreBranch') AND (i.is_primary_key = 1 OR i.is_unique = 1)
ORDER BY i.name, ic.key_ordinal;
-- Q3 Foreign keys from InvStoreBranch
SELECT fk.name AS FkName, COL_NAME(fkc.parent_object_id, fkc.parent_column_id) AS FromColumn,
       OBJECT_NAME(fkc.referenced_object_id) AS ToTable, COL_NAME(fkc.referenced_object_id, fkc.referenced_column_id) AS ToColumn
FROM   sys.foreign_keys fk JOIN sys.foreign_key_columns fkc ON fkc.constraint_object_id = fk.object_id
WHERE  fk.parent_object_id = OBJECT_ID('InvStoreBranch')
ORDER BY fk.name;
-- Q4 Stores linked to the branch Alshellah (rows, read only)
SELECT sb.*, s.StoreName
FROM   InvStoreBranch sb JOIN InvStore s ON s.ID = sb.StoreID
WHERE  sb.BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817';

-- [G-REG1] start
-- Used by  : Regression preparation, TC-POS-087 (inactive item that has stock)
-- Purpose  : Cancelled items (DocumentStatusID 3) with stock left in the two stores of branch Alshellah.
-- Expected : At least one row. InvItem has no Active column: inactive means Document Status Cancelled.
-- Status   : Executed 23/12/2026 (sqlcmd): Washer Fluid 001 qty 91, value 991.00; Air Filter 039 qty 50, value 500.00 (Branch Store)
SELECT i.ItemNumber, i.ItemName, st.DocumentStatusName, s.StoreName,
       SUM(t.BaseItemQuantity) AS Qty, SUM(t.BaseItemQuantity * t.ItemCost) AS CostValue
FROM   InvItem i
JOIN   GenLkpDocumentStatus st ON st.ID = i.DocumentStatusID
JOIN   InvStoreTransaction t ON t.ItemID = i.ID
JOIN   InvStore s ON s.ID = t.StoreID
WHERE  i.DocumentStatusID = 3
  AND  t.StoreID IN ('621d731d-a397-43a7-aa4d-6dc8be591db7', 'f833caab-dc19-43e6-8c0e-f36b80763596')
GROUP BY i.ItemNumber, i.ItemName, st.DocumentStatusName, s.StoreName
HAVING SUM(t.BaseItemQuantity) <> 0
ORDER BY i.ItemNumber, s.StoreName;
-- [G-REG1] end

-- [G-REG2] start
-- Used by  : Regression preparation, TC-POS-035 (Input VAT)
-- Purpose  : Latest purchase invoices of branch Alshellah with date, status and VAT.
-- Expected : On the day of the run, one Submitted invoice (DocumentStatusID 2) with VAT dated that day.
-- Status   : Executed 23/12/2026 (sqlcmd): last Submitted one is PR - TO_11000005 of 02/12/2026, VAT 15.00
SELECT TOP 5 InvoiceNumber, InvoiceDate, DocumentStatusID, InvoiceTotalAmount, InvoiceTaxAmount
FROM   ProInvoice
WHERE  BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817'
ORDER BY InvoiceDate DESC;
-- [G-REG2] end

-- =====================================================================
-- Section G-MAP: Review of the whole database   |   2026-12-30   |   read only, run with sqlcmd
-- =====================================================================

-- For      : System map, foreign keys of the database
-- Purpose  : Every foreign key with both tables and columns.
-- Status   : Executed 30/12/2026: 1,681 rows, saved in system-map/foreign_keys.csv
-- [G-MAP1] start
SELECT f.name, tp.name AS TableName, cp.name AS ColumnName, tr.name AS RefTable, cr.name AS RefColumn
FROM   sys.foreign_keys f
JOIN   sys.foreign_key_columns c ON c.constraint_object_id = f.object_id
JOIN   sys.tables tp ON tp.object_id = f.parent_object_id
JOIN   sys.columns cp ON cp.object_id = c.parent_object_id AND cp.column_id = c.parent_column_id
JOIN   sys.tables tr ON tr.object_id = f.referenced_object_id
JOIN   sys.columns cr ON cr.object_id = c.referenced_object_id AND cr.column_id = c.referenced_column_id
ORDER BY tp.name, cp.name;
-- [G-MAP1] end

-- For      : Knowledge base section 5, items 1 to 5
-- Purpose  : Source documents of Stock In that exist in each document table.
-- Status   : Executed 30/12/2026. Same check for InvStockOut and InvStoreTransaction (DocumentID).
-- [G-MAP2] start
SELECT s.RefDocumentTypeID, COUNT(DISTINCT s.RefDocumentID) AS Documents,
       COUNT(DISTINCT a.ID) AS StockAdjustment, COUNT(DISTINCT o.ID) AS OpeningBalance,
       COUNT(DISTINCT p.ID) AS PurchaseInvoice, COUNT(DISTINCT i.ID) AS SalesInvoice
FROM   InvStockIn s
LEFT JOIN InvStockAdjustment a ON a.ID = s.RefDocumentID
LEFT JOIN InvOpeningBalance  o ON o.ID = s.RefDocumentID
LEFT JOIN ProInvoice         p ON p.ID = s.RefDocumentID
LEFT JOIN SalInvoice         i ON i.ID = s.RefDocumentID
GROUP BY s.RefDocumentTypeID;
-- [G-MAP2] end

-- For      : Knowledge base section 5, item 2
-- Purpose  : Stock In typed Sales Invoice compared with the time of the return of the same invoice.
-- Status   : Executed 30/12/2026: 71 of 71 within 2 minutes
-- [G-MAP3] start
SELECT COUNT(*) AS StockInOfReturns,
       SUM(CASE WHEN ABS(DATEDIFF(second, si.StockInDate, r.ReturnDate)) < 120 THEN 1 ELSE 0 END) AS SameTime
FROM   InvStockIn si
JOIN   SalReturn r ON r.InvoiceID = si.RefDocumentID
WHERE  si.RefDocumentTypeID = 40007;
-- [G-MAP3] end

-- For      : Knowledge base section 5, item 46
-- Purpose  : Status of the Stock Out header per status of its Work Order.
-- Status   : Executed 30/12/2026
-- [G-MAP4] start
SELECT w.DocumentStatusID AS WoStatus, so.DocumentStatusID AS StockOutStatus, COUNT(*) AS Headers
FROM   SalWorkOrder w
LEFT JOIN InvStockOut so ON so.RefDocumentID = w.ID
GROUP BY w.DocumentStatusID, so.DocumentStatusID;
-- [G-MAP4] end

-- For      : Knowledge base section 5, items 41 and 47
-- Purpose  : Credit note of each return, and returns without a working day.
-- Status   : Executed 30/12/2026: 71 returns, 71 credit notes with the same total, 38 without a day
-- [G-MAP5] start
SELECT COUNT(*) AS Returns, COUNT(DISTINCT cr.CreditNoteID) AS CreditNotes,
       SUM(CASE WHEN cn.CreditNoteTotalAmount = r.ReturnTotalAmount THEN 1 ELSE 0 END) AS SameTotal,
       SUM(CASE WHEN r.WorkingDayID IS NULL THEN 1 ELSE 0 END) AS NoWorkingDay
FROM   SalReturn r
LEFT JOIN SalReturnInvoice ri ON ri.ReturnID = r.ID
LEFT JOIN SalCreditNoteReturnInvoice cr ON cr.ReturnInvoiceID = ri.ID
LEFT JOIN SalCreditNote cn ON cn.ID = cr.CreditNoteID;
-- [G-MAP5] end

-- For      : Knowledge base section 5, item 48
-- Purpose  : Deposits of closed days compared with the bank deposits made for them.
-- Status   : Executed 30/12/2026: 213 closed days, 122 with a deposit, 106 not in a bank deposit
-- [G-MAP6] start
SELECT COUNT(*) AS ClosedDays,
       SUM(CASE WHEN w.CloseDepositCashAmount > 0 THEN 1 ELSE 0 END) AS WithDeposit,
       SUM(CASE WHEN w.CloseDepositCashAmount > 0 AND x.Banked IS NULL THEN 1 ELSE 0 END) AS NotBanked
FROM   SalWorkingDay w
LEFT JOIN (SELECT WorkingDayID, SUM(DepositAmount) AS Banked FROM SalBankDepositWorkingDay GROUP BY WorkingDayID) x ON x.WorkingDayID = w.ID
WHERE  w.IsClosed = 1;
-- [G-MAP6] end

-- For      : Stories 1011 and 1872, item 50
-- Purpose  : Refund flag of each payment method on the branches.
-- Status   : Executed 30/12/2026
-- [G-MAP7] start
SELECT m.PaymentMethodName, x.IsAllowRefund, COUNT(*) AS Branches
FROM   GenBranchPaymentMethod x
JOIN   GenLkpPaymentMethod m ON m.ID = x.PaymentMethodID
GROUP BY m.PaymentMethodName, x.IsAllowRefund
ORDER BY m.PaymentMethodName;
-- [G-MAP7] end

-- For      : Item 51
-- Purpose  : Where the price list of each Work Order comes from.
-- Status   : Executed 30/12/2026: customer 278, branch 716, other 0
-- [G-MAP8] start
SELECT x.Source, COUNT(*) AS WorkOrders
FROM  (SELECT CASE WHEN w.PriceListID = c.PriceListID THEN 'Customer list'
                   WHEN w.PriceListID = b.PriceListID THEN 'Branch list' ELSE 'Other' END AS Source
       FROM SalWorkOrder w JOIN SalCustomer c ON c.ID = w.CustomerID JOIN GenBranch b ON b.ID = w.BranchID) x
GROUP BY x.Source;
-- [G-MAP8] end

-- For      : Item 52
-- Purpose  : Visit count of each vehicle compared with its completed Work Orders.
-- Status   : Executed 30/12/2026: 22 vehicles, 13 equal
-- [G-MAP9] start
SELECT COUNT(*) AS Vehicles, SUM(CASE WHEN l.VisitCount = x.Completed THEN 1 ELSE 0 END) AS SameCount
FROM   SalWorkOrderVehicleLastVisit l
CROSS APPLY (SELECT COUNT(*) AS Completed FROM SalWorkOrder w WHERE w.VehicleID = l.VehicleID AND w.DocumentStatusID = 2) x;
-- [G-MAP9] end

-- For      : Item 53
-- Purpose  : Electronic invoices per status, with the date of the last one.
-- Status   : Executed 30/12/2026: 25 Rejected, 3 Failed, last on 26/10/2026
-- [G-MAP10] start
SELECT s.ElectronicInvoiceStatusName, e.DocumentTypeID, COUNT(*) AS Documents, MAX(e.DocumentDate) AS LastDate
FROM   SalElectronicInvoice e
JOIN   SalLkpElectronicInvoiceStatus s ON s.ID = e.ElectronicInvoiceStatusID
GROUP BY s.ElectronicInvoiceStatusName, e.DocumentTypeID;
-- [G-MAP10] end

-- For      : Items 56 and 57
-- Purpose  : Submitted purchase invoices with their Stock In and number of stock movements.
-- Status   : Executed 30/12/2026: PR - TO_10000008 and 009 have no movement. Same check for ProReturn and InvStockOut.
-- [G-MAP11] start
SELECT p.InvoiceNumber, p.InvoiceDate, b.BranchName, si.StockInNumber, si.DocumentStatusID AS StockInStatus,
       (SELECT COUNT(*) FROM InvStoreTransaction t WHERE t.DocumentID = p.ID) AS Movements
FROM   ProInvoice p
JOIN   GenBranch b ON b.ID = p.BranchID
LEFT JOIN InvStockIn si ON si.RefDocumentID = p.ID
WHERE  p.DocumentStatusID = 2
ORDER BY p.InvoiceDate DESC;
-- [G-MAP11] end
