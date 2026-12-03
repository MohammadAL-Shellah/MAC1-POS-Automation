-- =====================================================================
-- Story US-1718  myShop POS - Vehicle Advisory (VIS) in Work Order (MacOne app)
-- Environment: QA/Test database on qadb.minerets.com,55009 (ReadUser), read only (SELECT queries only)
-- Pick the company database in SSMS before running (no database prefix in queries).
-- QA vehicles: 5281DRB Sportage, 5282GZT Tahoe (my customers). Never 1111AAA.
-- Scope note: Development field (2026-11-25): "anything related to license now not supported".
-- Format: every query has Test case, Purpose, Expected and Status (README.md, "Query block format").
-- Status: Written = in the file, Executed = run in SSMS, Verified = result matched the screen.
-- Created 2026-11-26. Build: read from System & Devices > About before execution.
-- =====================================================================

-- =====================================================================
-- Section A: Schema discovery (screen-to-database mapping)   |   2026-11-26   |   Build: TBD
-- =====================================================================

-- Test case: Preparation (mapping)
-- Purpose  : Find any table or column created for VIS, fitment, compatibility, advisory, OEM, usage or maintenance intervals.
-- Expected : List of new objects for the story; empty result means VIS data is not stored in this database.
-- Status   : Executed 2026-11-30 (whole file run by mistake while setting up the selection; results not reviewed yet)
SELECT t.TABLE_NAME, c.COLUMN_NAME, c.DATA_TYPE, c.IS_NULLABLE
FROM INFORMATION_SCHEMA.TABLES t
JOIN INFORMATION_SCHEMA.COLUMNS c ON c.TABLE_NAME = t.TABLE_NAME
WHERE t.TABLE_NAME LIKE '%VIS%' OR t.TABLE_NAME LIKE '%Fitment%' OR t.TABLE_NAME LIKE '%Compatib%'
   OR t.TABLE_NAME LIKE '%Advis%' OR t.TABLE_NAME LIKE '%Usage%' OR t.TABLE_NAME LIKE '%License%'
   OR c.COLUMN_NAME LIKE '%Fitment%' OR c.COLUMN_NAME LIKE '%Compatib%' OR c.COLUMN_NAME LIKE '%OEM%'
   OR c.COLUMN_NAME LIKE '%NextDue%' OR c.COLUMN_NAME LIKE '%Interval%' OR c.COLUMN_NAME LIKE '%Mileage%'
   OR c.COLUMN_NAME LIKE '%Viscosity%' OR c.COLUMN_NAME LIKE '%OilGrade%'
ORDER BY t.TABLE_NAME, c.ORDINAL_POSITION;

-- Test case: Preparation (mapping)
-- Purpose  : Columns of the vehicle tables (VIN, Make, Model, Year, mileage) used by the fitment lookup and the VIN flow.
-- Expected : AutVehicle and related lookup tables with their columns.
-- Status   : Written
SELECT TABLE_NAME, COLUMN_NAME, DATA_TYPE, IS_NULLABLE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME LIKE 'Aut%'
ORDER BY TABLE_NAME, ORDINAL_POSITION;

-- Test case: Preparation (mapping)
-- Purpose  : Foreign keys of the vehicle and Work Order tables, from metadata (never from column names alone).
-- Expected : FK list for AutVehicle, SalWorkOrder and their line tables.
-- Status   : Written
SELECT fk.name                                   AS FK_Name,
       OBJECT_NAME(fk.parent_object_id)          AS Child_Table,
       COL_NAME(fkc.parent_object_id, fkc.parent_column_id)         AS Child_Column,
       OBJECT_NAME(fk.referenced_object_id)      AS Parent_Table,
       COL_NAME(fkc.referenced_object_id, fkc.referenced_column_id) AS Parent_Column
FROM sys.foreign_keys fk
JOIN sys.foreign_key_columns fkc ON fkc.constraint_object_id = fk.object_id
WHERE OBJECT_NAME(fk.parent_object_id) LIKE 'Aut%'
   OR OBJECT_NAME(fk.parent_object_id) LIKE 'SalWorkOrder%'
   OR OBJECT_NAME(fk.referenced_object_id) LIKE 'Aut%'
ORDER BY Child_Table, Child_Column;

-- Test case: Preparation (mapping)
-- Purpose  : Item columns used for matching VIS results (item code, kind, status) and service interval setup.
-- Expected : Column list of InvItem and InvItemService.
-- Status   : Written
SELECT TABLE_NAME, COLUMN_NAME, DATA_TYPE, IS_NULLABLE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME IN ('InvItem', 'InvItemService', 'InvLkpItemType')
ORDER BY TABLE_NAME, ORDINAL_POSITION;

-- =====================================================================
-- Section B: Test data for my QA vehicles   |   2026-11-26   |   Build: TBD
-- =====================================================================

-- Test case: Preparation (test data)
-- Purpose  : My QA vehicles with plate, VIN and all vehicle columns, to know which have full details and which need the VIN flow.
-- Expected : 5281DRB and 5282GZT rows.
-- Status   : Written
SELECT *
FROM AutVehicle
WHERE VehiclePlate IN ('5281DRB', '5282GZT');

-- Test case: Preparation (History tab baseline)
-- Purpose  : Work Orders of my QA vehicles, newest first, as the baseline for the History tab (visit date, WO number, status, user).
-- Expected : Visits listed in the History tab (N and status rules pending business questions).
-- Status   : Written
SELECT v.VehiclePlate,
       wo.*
FROM SalWorkOrder wo
JOIN AutVehicle v ON v.ID = wo.VehicleID
WHERE v.VehiclePlate IN ('5281DRB', '5282GZT')
ORDER BY v.VehiclePlate, wo.WorkOrderDate DESC;

-- =====================================================================
-- Section C: Execution checks, run 1   |   2026-11-30   |   Build 1.2.532   |   QA - Company
-- Vehicle 1111BBB NISSAN NAVARA 2019. WO TO_11000248 (paid 97.75 Cash, Battery 70Ah x1), WO TO_11000249 (empty draft).
-- =====================================================================

-- Test case: TC-VIS-003 Open VIS directly for a vehicle that has full details
-- Purpose  : The VIS vehicle row (plate, VIN and all details) to compare with the Vehicle Advisory header.
-- Expected : One row for 1111BBB, VIN VSKVD3C4XKA111192, NISSAN NAVARA 2019.
-- Status   : Verified 2026-11-30 (1 row: 1111BBB, VIN VSKVD3C4XKA111192, VehicleYear 2019)
SELECT *
FROM AutVehicle
WHERE VehiclePlate = '1111BBB';

-- Test case: TC-VIS-012 Show the Add button only beside matching customer items
--            TC-VIS-030 Show only compatible items when the filter is enabled
--            TC-VIS-021 Do not create or change customer items from VIS results
-- Purpose  : The customer items shown by VIS (compatible item and oil item) by their exact code.
-- Expected : Battery 70Ah with code 1520865F0E and engine oil - f with code 8847, one row each; no new item created on 30/11.
-- Status   : Verified 2026-11-30 (2 rows: 8847 engine oil - f, 1520865F0E Battery 70Ah)
SELECT ID, ItemNumber, ItemName, *
FROM InvItem
WHERE ItemNumber IN ('1520865F0E', '8847')
   OR ItemName IN ('Battery 70Ah', 'engine oil - f');

-- Test case: TC-VIS-021 Do not create or change customer items from VIS results
-- Purpose  : Item count of the company, to compare before and after a VIS session (run twice).
-- Expected : Same count before and after.
-- Status   : Verified 2026-11-30 (507 before and 507 after a VIS session)
SELECT COUNT(*) AS Item_Count
FROM InvItem;

-- Test case: TC-VIS-014 Add a compatible customer item to the Work Order
--            TC-VIS-023 Close VIS without adding items
--            TC-VIS-049 Save and pay a Work Order with an item added from VIS
-- Purpose  : Work Orders of 1111BBB today with their lines.
-- Expected : TO_11000248 with one line Battery 70Ah, qty 1, total 97.75 (85.00 + VAT 12.75); TO_11000249 without lines.
-- Status   : Verified 2026-11-30 (TO_11000248 status 2, one line Battery 70Ah qty 1; TO_11000249 status 1, no lines; 245 and 246 status 3)
SELECT WO.WorkOrderNumber,
       WO.WorkOrderDate,
       WO.DocumentStatusID,
       Line.*
FROM SalWorkOrder WO
JOIN AutVehicle Vehicle      ON Vehicle.ID = WO.VehicleID
LEFT JOIN SalWorkOrderItem Line ON Line.WorkOrderID = WO.ID
WHERE Vehicle.VehiclePlate = '1111BBB'
  AND WO.WorkOrderDate >= '2026-11-30'
ORDER BY WO.WorkOrderNumber;

-- Test case: TC-VIS-049 Save and pay a Work Order with an item added from VIS
-- Purpose  : Invoice created by the payment of TO_11000248 and its lines and cost.
-- Expected : One invoice 97.75 (net 85.00, VAT 12.75) linked by SalWorkOrderInvoice, one line Battery 70Ah; the line cost explains Gross Profit 30.00 or the stock drop 10.00.
-- Status   : Verified 2026-11-30 (INV - TO_11000173: 97.75, 85.00, 12.75; line ItemCost 55.00)
SELECT WO.WorkOrderNumber,
       Inv.InvoiceNumber,
       Inv.InvoiceTotalAmount,
       Inv.InvoiceBeforeTaxAmount,
       Inv.InvoiceTaxAmount,
       InvLine.*,
       LineCost.*
FROM SalWorkOrder WO
JOIN SalWorkOrderInvoice Link      ON Link.WorkOrderID = WO.ID
JOIN SalInvoice Inv                ON Inv.ID = Link.InvoiceID
JOIN SalInvoiceItem InvLine        ON InvLine.InvoiceID = Inv.ID
LEFT JOIN SalInvoiceItemCost LineCost ON LineCost.InvoiceItemID = InvLine.ID
WHERE WO.WorkOrderNumber LIKE '%11000248%';

-- Test case: TC-VIS-049 Save and pay a Work Order with an item added from VIS (stock chain)
-- Purpose  : Store movements of Battery 70Ah: quantity and cost of each movement and the running quantity.
-- Expected : A new out movement of 1 on 30/11; running quantity 50 before and 49 after; the cost used (10.00 or 55.00).
-- Status   : Verified 2026-11-30 (store BAA3D0EB in 100 at 55; store F833CAAB in 50 at 10, out 1 at 55 on 30/11, running 49)
SELECT ST.*,
       SUM(ST.BaseItemQuantity) OVER (PARTITION BY ST.StoreID ORDER BY ST.ID ROWS UNBOUNDED PRECEDING) AS Running_Qty
FROM InvStoreTransaction ST
JOIN InvItem Item ON Item.ID = ST.ItemID
WHERE Item.ItemNumber = '1520865F0E'
ORDER BY ST.ID;

-- Test case: TC-VIS-049 Save and pay a Work Order with an item added from VIS (batch cost)
-- Purpose  : Batch costs of Battery 70Ah, to know which cost is right (stock drop 10.00 against Gross Profit cost 55.00).
-- Expected : The cost per unit of the batch consumed by the sale.
-- Status   : Verified 2026-11-30 (one default batch, ItemBatchCost 55.00 dated 03/11)
SELECT Batch.*, BatchCost.*
FROM InvItemBatch Batch
JOIN InvItem Item ON Item.ID = Batch.ItemID
LEFT JOIN InvItemBatchCost BatchCost ON BatchCost.ID = Batch.ID
WHERE Item.ItemNumber = '1520865F0E';

-- Test case: TC-VIS-050 Show the completed Work Order in Vehicle History on the next visit
-- Purpose  : Work Orders of 1111BBB newest first, to compare with the Vehicle History list.
-- Expected : TO_11000248 (30/11, 97.75) first, then TO_11000237, 235, 229, 228 (29/11).
-- Status   : Verified 2026-11-30 (status 2 WOs 248, 237, 235, 229, 228 = Vehicle History list; status 1 and 3 not shown)
SELECT WO.WorkOrderNumber, WO.WorkOrderDate, WO.DocumentStatusID, WO.*
FROM SalWorkOrder WO
JOIN AutVehicle Vehicle ON Vehicle.ID = WO.VehicleID
WHERE Vehicle.VehiclePlate = '1111BBB'
ORDER BY WO.WorkOrderDate DESC, WO.WorkOrderNumber DESC;

-- Test case: TC-VIS-003 Open VIS directly for a vehicle that has full details
-- Purpose  : Make and Model names of 1111BBB (C1 returns only their IDs), to compare with the header NISSAN NAVARA - 2019.
-- Expected : Make NISSAN, Model NAVARA, year 2019.
-- Status   : Verified 2026-11-30 (NISSAN, FitmentMakeRef 125; NAVARA, FitmentModelRef 2513)
SELECT Vehicle.VehiclePlate,
       Vehicle.VehicleVin,
       Make.*,
       Model.*
FROM AutVehicle Vehicle
LEFT JOIN AutVehicleMake  Make  ON Make.ID  = Vehicle.VehicleMakeID
LEFT JOIN AutVehicleModel Model ON Model.ID = Vehicle.VehicleModelID
WHERE Vehicle.VehiclePlate = '1111BBB';

-- [R19] start
-- Test case: TC-VIS-021 (Regression Run 84)
-- Purpose  : InvItem count and the VIS item rows, before and after a VIS session with Add.
-- Expected : Same count and same values before and after (VIS creates or changes no item).
-- Status   : Executed
SELECT COUNT(*) AS Item_Count, MAX(ModifiedOn) AS Last_Modified FROM InvItem;
SELECT ItemName, ModifiedOn FROM InvItem WHERE ItemName IN ('Battery 70Ah', 'engine oil - f');
-- [R19] end

-- [R20] start
-- Test case: TC-VIS-050 (Regression Run 84)
-- Purpose  : Submitted Work Orders of 1111BBB, newest first (Vehicle History list).
-- Expected : Same order as Vehicle History: WO TO_11000263 (02/12, 100.00) on top; voided WO TO_11000269 not listed.
-- Status   : Executed
SELECT TOP 6 wo.WorkOrderNumber, wo.DocumentStatusID, wo.WorkOrderTotalAmount, wo.ModifiedOn
FROM   SalWorkOrder wo JOIN AutVehicle v ON v.ID = wo.VehicleID
WHERE  v.VehiclePlate = '1111BBB' AND wo.DocumentStatusID = 2
ORDER BY wo.ModifiedOn DESC;
-- [R20] end
