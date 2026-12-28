-- =====================================================================
-- US-497 myShop POS - WO - Item Details (Normal)
-- Environment: QA - Company database on qadb.minerets.com,55009 (SELECT only)
-- Branch Alshellah = 'ff31fb19-e1c3-4f75-834b-7341cfe74817'
-- Items: Tire - Item (TO_1000001), Sticker Item (TO_11000008)
-- =====================================================================

-- =====================================================================
-- Section A: Item Details shows Out of Stock while the item has stock   |   2026-12-27   |   Build 1.2.615
-- =====================================================================

-- [A1]
-- Test case: TC-ITD-008 Show the real stock quantity and Out of Stock
-- Purpose  : Current quantity of both items in each store of the branch, from the stock transactions.
-- Expected : Sum of the stock movements: Sticker Item 42 and 77, Tire - Item 1 and 0. Available quantity = this sum minus the pieces in open Work Orders (A4), rule given by the user on 27/12/2026.
-- Status   : Verified 27/12/2026 11:56 (SSMS): 42, 77, 1 and 0, same as the Dashboard. Item Details shows Out of Stock: Bug 3345 (draft e-20261227-005)
SELECT i.ItemNumber, i.ItemName, s.StoreName, sb.IsDefault AS DefaultStore,
       CAST(SUM(t.BaseItemQuantity) AS decimal(18,2)) AS CurrentQty,
       COUNT(*) AS StockRows, MAX(t.DocumentDate) AS LastMovement
FROM   InvStoreTransaction t
JOIN   InvItem i         ON i.ID = t.ItemID
JOIN   InvStore s        ON s.ID = t.StoreID
JOIN   InvStoreBranch sb ON sb.StoreID = s.ID
WHERE  i.ItemNumber IN ('TO_11000008', 'TO_1000001')
  AND  sb.BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817'
GROUP BY i.ItemNumber, i.ItemName, s.StoreName, sb.IsDefault
ORDER BY i.ItemName, sb.IsDefault DESC;
GO

-- [A2]
-- Test case: TC-ITD-008 Show the real stock quantity and Out of Stock
-- Purpose  : How the quantity is built: in and out per store and document type.
-- Expected : In minus out gives the quantity of A1.
-- Status   : Verified 27/12/2026 11:56 (SSMS): in minus out equals A1
SELECT i.ItemName, s.StoreName, dt.DocumentTypeName,
       CAST(SUM(CASE WHEN t.BaseItemQuantity > 0 THEN t.BaseItemQuantity ELSE 0 END) AS decimal(18,2)) AS QtyIn,
       CAST(SUM(CASE WHEN t.BaseItemQuantity < 0 THEN -t.BaseItemQuantity ELSE 0 END) AS decimal(18,2)) AS QtyOut
FROM   InvStoreTransaction t
JOIN   InvItem i              ON i.ID = t.ItemID
JOIN   InvStore s             ON s.ID = t.StoreID
JOIN   InvStoreBranch sb      ON sb.StoreID = s.ID
JOIN   GenLkpDocumentType dt  ON dt.ID = t.DocumentTypeID
WHERE  i.ItemNumber IN ('TO_11000008', 'TO_1000001')
  AND  sb.BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817'
GROUP BY i.ItemName, s.StoreName, dt.DocumentTypeName
ORDER BY i.ItemName, s.StoreName, dt.DocumentTypeName;
GO

-- [A3]
-- Test case: TC-ITD-008 Show the real stock quantity and Out of Stock
-- Purpose  : Store set for Work Orders on the Branch form, tab Document Type Warehouses, and its stock rows.
-- Expected : Lookup, to see if a setting explains the wrong quantity.
-- Status   : Executed 27/12/2026 (sqlcmd): Work Order = Mohammad store - Warehouse Store, 0 stock rows, not linked to the branch
SELECT dt.DocumentTypeName, s.StoreName AS WarehouseForDocumentType, w.ModifiedOn,
       (SELECT COUNT(*) FROM InvStoreTransaction t WHERE t.StoreID = s.ID) AS StockRowsInStore,
       (SELECT COUNT(*) FROM InvStoreBranch b WHERE b.StoreID = s.ID AND b.BranchID = w.BranchID) AS LinkedToBranch
FROM   GenBranchDocumentTypeDefaultWarehouse w
JOIN   GenLkpDocumentType dt ON dt.ID = w.DocumentTypeID
JOIN   InvStore s            ON s.ID = w.WarehouseID
WHERE  w.BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817';
GO

-- [A4]
-- Test case: TC-ITD-008 Show the real stock quantity and Out of Stock
-- Purpose  : Open (New) Work Orders of the branch that hold one of the two items.
-- Expected : These pieces are not available, so the Dashboard should show Tire - Item 0, Out of Stock (rule given by the user on 27/12/2026).
-- Status   : Executed 27/12/2026 11:57 (SSMS): WO - TO_11000371 holds 1 piece of each item. The Dashboard still shows Tire - Item 1, In Stock: Bug 3345 (draft e-20261227-005)
SELECT i.ItemName, w.WorkOrderNumber, ds.DocumentStatusName, w.WorkOrderDate,
       CAST(l.BaseItemQuantity AS decimal(18,2)) AS QtyInWorkOrder
FROM   SalWorkOrderItem l
JOIN   SalWorkOrder w         ON w.ID = l.WorkOrderID
JOIN   InvItem i              ON i.ID = l.ItemID
JOIN   GenLkpDocumentStatus ds ON ds.ID = w.DocumentStatusID
WHERE  i.ItemNumber IN ('TO_11000008', 'TO_1000001')
  AND  w.BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817'
  AND  w.DocumentStatusID = 1
ORDER BY i.ItemName, w.WorkOrderDate;
GO

-- [A5]
-- Test case: TC-ITD-008 Show the real stock quantity and Out of Stock
-- Purpose  : Parameters of the procedure InvItemStockGet, named in the error message of the Item Details screen.
-- Expected : Lookup. The message says that @DocumentTypeID is not a parameter of this procedure.
-- Status   : Written. ReadUser has no right to see procedures (0 visible), so this gives no rows
SELECT o.name AS ProcedureName, o.create_date AS CreatedOn, o.modify_date AS ModifiedOn,
       p.parameter_id AS ParameterNo, p.name AS ParameterName, TYPE_NAME(p.user_type_id) AS DataType
FROM   sys.objects o
LEFT JOIN sys.parameters p ON p.object_id = o.object_id
WHERE  o.name = 'InvItemStockGet'
ORDER BY p.parameter_id;
GO

-- =====================================================================
-- Section B: Retest of Bug 3345   |   2026-12-28   |   Build 1.2.618, product environment 2026.12.27.4
-- =====================================================================

-- [B1]
-- Test case: TC-ITD-008 Show the real stock quantity and Out of Stock (retest of Bug 3345)
-- Purpose  : Stock movements, pieces in open Work Orders and the available quantity, per item and store of the branch.
-- Expected : AvailableQty is the same as CURRENT Qty on the Dashboard. An open Work Order takes its pieces from the default store.
-- Status   : Verified 28/12/2026 14:24 (SSMS), WO 571 open with 2 pieces: 39, 77, 0 and 0, same as the Dashboard
SELECT q.ItemName, q.StoreName, q.MovementsQty, q.InOpenWorkOrders, q.MovementsQty - q.InOpenWorkOrders AS AvailableQty
FROM  (SELECT i.ItemName, s.StoreName, sb.IsDefault,
              CAST(SUM(t.BaseItemQuantity) AS decimal(18,2)) AS MovementsQty,
              CAST(CASE WHEN sb.IsDefault = 1 THEN ISNULL((SELECT SUM(l.BaseItemQuantity) FROM SalWorkOrderItem l
                     JOIN SalWorkOrder w ON w.ID = l.WorkOrderID
                     WHERE l.ItemID = i.ID AND w.BranchID = sb.BranchID AND w.DocumentStatusID = 1), 0) ELSE 0 END AS decimal(18,2)) AS InOpenWorkOrders
       FROM   InvStoreTransaction t
       JOIN   InvItem i         ON i.ID = t.ItemID
       JOIN   InvStore s        ON s.ID = t.StoreID
       JOIN   InvStoreBranch sb ON sb.StoreID = s.ID
       WHERE  i.ItemNumber IN ('TO_11000008', 'TO_1000001')
         AND  sb.BranchID = 'ff31fb19-e1c3-4f75-834b-7341cfe74817'
       GROUP BY i.ID, i.ItemName, s.StoreName, sb.IsDefault, sb.BranchID) q
ORDER BY q.ItemName, q.IsDefault DESC;
GO

-- [B2]
-- Test case: TC-ITD-008 Show the real stock quantity and Out of Stock (retest of Bug 3345)
-- Purpose  : Status, invoice and stock movements of the three Work Orders of the retest.
-- Expected : 569 Cancelled without movement, 570 Submitted with -1 of each item, 571 without movement.
-- Status   : Verified 28/12/2026 14:24 (SSMS): as expected, invoice INV - TO_11000398. WO 571 was cancelled afterwards
SELECT w.WorkOrderNumber, ds.DocumentStatusName, i.ItemName, CAST(l.BaseItemQuantity AS decimal(18,2)) AS QtyInWorkOrder,
       v.InvoiceNumber, CAST(t.BaseItemQuantity AS decimal(18,2)) AS StockMovement, CAST(t.ItemCost AS decimal(18,2)) AS ItemCost
FROM   SalWorkOrder w
JOIN   GenLkpDocumentStatus ds ON ds.ID = w.DocumentStatusID
LEFT JOIN SalWorkOrderItem l   ON l.WorkOrderID = w.ID
LEFT JOIN InvItem i            ON i.ID = l.ItemID
LEFT JOIN SalWorkOrderInvoice k ON k.WorkOrderID = w.ID
LEFT JOIN SalInvoice v         ON v.ID = k.InvoiceID
LEFT JOIN InvStoreTransaction t ON t.DocumentID = v.ID AND t.ItemID = l.ItemID
WHERE  w.WorkOrderNumber IN ('WO - TO_11000569', 'WO - TO_11000570', 'WO - TO_11000571')
ORDER BY w.WorkOrderNumber, i.ItemName;
GO
