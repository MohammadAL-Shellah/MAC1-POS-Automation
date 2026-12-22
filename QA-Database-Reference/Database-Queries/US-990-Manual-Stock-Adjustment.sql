-- =====================================================================
-- Story US-990  myShop POS - Manual Stock Adjustment (MacOne app)
-- Environment: QA/Test database on qadb.minerets.com,55009 (ReadUser), read only (SELECT queries only)
-- Pick the company database in SSMS before running (no database prefix in queries).
-- Scope notes: Development field: InvStockAdjustment (header), InvStockAdjustmentItem (lines),
--   InvStockAdjustmentMediaDataObject (attachments), InvLkpStockAdjustmentType (reasons), InvStockAdjustmentItemSerialBatch,
--   InvStoreItem (store balances), InvStoreTransaction (ledger); GenLkpDocumentStatus (Approved, Posted added),
--   GenLkpDocumentType, GenLkpWorkflowReasonEntryMode, GenLkpSetting / GenLkpSettingOption (approval mode settings),
--   SecLkpSystemPermission (Create, Approve, Post, ...).
-- Earlier QA on this story (Sep to Nov 2026): Bugs 1340, 1342, 1343, 1346, 1348, 1350, 1387, 1791, 2287 (all Closed).
-- Known from US-214 (KB row 5, Partially Verified): InvStockIn.RefDocumentID holds InvStockAdjustment.ID for Stock In
--   adjustments (22/11, build 1.2.498); Stock Out side not checked yet.
-- Format: every query has Test case, Purpose, Expected and Status (README.md, "Query block format").
-- Status: Written = in the file, Executed = run in SSMS, Verified = result matched the screen.
-- Created 2026-12-22. Build: read from System & Devices > About before execution.
-- =====================================================================

-- =====================================================================
-- Section A: Schema discovery (screen-to-database mapping)   |   2026-12-22
-- =====================================================================

-- [A1] start
-- Test case: Preparation (mapping)
-- Purpose  : Columns of the stock adjustment tables named in the Development field.
-- Expected : InvStockAdjustment, InvStockAdjustmentItem, InvStockAdjustmentMediaDataObject, InvLkpStockAdjustmentType,
--            InvStockAdjustmentItemSerialBatch, with their status, type, reason, store, quantity and cost columns.
-- Status   : Written, Executed 22/12/2026 in SSMS: 11 tables, 20 rows. Besides the Development list there is a request layer:
--            InvStockAdjustmentRequest (header: DocumentStatusID, StoreID, AdjustmentRequestNumber, Note, Date),
--            InvStockAdjustmentRequestItem (ItemUnitID, ItemStatusID, ItemQuantity, BaseItemQuantity, no cost),
--            ...RequestItemLog, ...RequestItemSerialBatch(Log), InvStockAdjustmentRequestStockAdjustment (RequestID,
--            StockAdjustmentID, StockAdjustmentTypeID) and InvStockAdjustmentTypeReason (StockAdjustmentTypeID, Reason).
--            InvStockAdjustment: AdjustmentTypeID, AdjustmentTypeReasonID, AdjustmentNumber, ReferenceDocument?, AdjustmentNote?,
--            AdjustmentDate; InvStockAdjustmentItem: StockAdjustmentTypeID, ItemStatusID, ItemUnitID, ItemQuantity,
--            BaseItemQuantity, ItemCost, ItemNote?. No Require Notes / Require Attachment flag column on the reason tables.
SELECT c.TABLE_NAME,
       MIN(c.ORDINAL_POSITION) AS From_Pos,                               -- 7 columns per row
       STRING_AGG(c.COLUMN_NAME + IIF(c.IS_NULLABLE = 'YES', '?', ''), ', ')
         WITHIN GROUP (ORDER BY c.ORDINAL_POSITION) AS Columns_In_Order   -- ? = nullable
FROM   INFORMATION_SCHEMA.COLUMNS c
WHERE  c.TABLE_NAME LIKE '%StockAdjustment%'
GROUP BY c.TABLE_NAME, (c.ORDINAL_POSITION - 1) / 7
ORDER BY c.TABLE_NAME, From_Pos;
-- [A1] end

-- [A2] start
-- Test case: Preparation (mapping)
-- Purpose  : Foreign keys of the stock adjustment tables, from metadata (never from column names alone).
-- Expected : header to store, branch, status, reason; line to header, item, unit; attachment and serial/batch to line or header.
-- Status   : Written, Executed 22/12/2026 in SSMS: 54 FKs. InvStockAdjustment -> InvLkpStockAdjustmentType (AdjustmentTypeID),
--            InvStockAdjustmentTypeReason (AdjustmentTypeID + AdjustmentTypeReasonID), GenBranch, GenLkpDocumentStatus,
--            GenLkpDocumentType, InvStore, SecSystemUser, GenTerminal. Item -> header, InvItemStatus, InvItemUnit, type.
--            MediaDataObject -> header and FrmMediaDataObject (attachments only on InvStockAdjustment, not on the request).
--            Request tables -> GenBranch, status, type, store, user, terminal; RequestStockAdjustment -> request, adjustment, type.
--            InvStockTakingStockAdjustment -> InvStockTaking (stock taking also makes adjustments). No FK from InvStoreTransaction.
SELECT fk.name                                                      AS FK_Name,
       OBJECT_NAME(fk.parent_object_id)                             AS Child_Table,
       COL_NAME(fkc.parent_object_id, fkc.parent_column_id)         AS Child_Column,
       OBJECT_NAME(fk.referenced_object_id)                         AS Parent_Table,
       COL_NAME(fkc.referenced_object_id, fkc.referenced_column_id) AS Parent_Column
FROM   sys.foreign_keys fk
JOIN   sys.foreign_key_columns fkc ON fkc.constraint_object_id = fk.object_id
WHERE  OBJECT_NAME(fk.parent_object_id)     LIKE '%StockAdjustment%'
   OR  OBJECT_NAME(fk.referenced_object_id) LIKE '%StockAdjustment%'
ORDER BY Child_Table, Child_Column;
-- [A2] end

-- [A3] start
-- Test case: Preparation (mapping)
-- Purpose  : Adjustment types and their reasons, and the document statuses used by the request and the adjustment.
-- Expected : types IN and OUT; the reasons of the story per type; statuses New, Submitted, Approved, Posted, Cancelled.
-- Status   : Written, Executed 22/12/2026 in SSMS: types 1 StockIn, 2 StockOut (no 'Both'). Reasons in QA - Company: Stock In:
--            'Stock Adjustment Reason', 'Stock out reson', 'test'; Stock Out: 'Stock out reason' (no Require Notes / Attachment
--            flags). GenLkpDocumentStatus has only 1 New, 2 Submitted, 3 Cancelled: no Approved or Posted (Development says added).
SELECT t.ID AS TypeID, t.StockAdjustmentTypeCode, t.StockAdjustmentTypeName, r.ID AS ReasonID, r.StockAdjustmentTypeReason
FROM   InvLkpStockAdjustmentType t
LEFT JOIN InvStockAdjustmentTypeReason r ON r.StockAdjustmentTypeID = t.ID
ORDER BY t.ID, r.StockAdjustmentTypeReason;
SELECT ID, DocumentStatusCode, DocumentStatusName FROM GenLkpDocumentStatus ORDER BY ID;
-- [A3] end

-- [A4] start
-- Test case: Preparation (mapping)
-- Purpose  : Settings and permissions for stock adjustment: AllowNegativeInventory, RequireAttachmentByReason, approval mode,
--            and the Create, Edit Draft, Submit, Approve, Post, Cancel, Print permissions.
-- Expected : the settings with their options; one permission row per action of the story.
-- Status   : Written, Executed 22/12/2026 in SSMS: 44 StockAdjustmentApprovalMode (1 Full Workflow, 2 Post Immediately; default 1),
--            45 AllowNegativeInventory (1 Yes, 2 No; default 2), 46 RequireAttachmentByReason (1 Yes, 2 No; default 2), 52 EnableWorkflow.
--            Permissions: 17 StockAdjustmentSubmit, 18 Approve, 19 Post, 20 Cancel (no Create, Edit Draft or Print permission).
SELECT s.ID, s.SettingCode, s.SettingName, s.SettingValue AS CurrentValue,
       o.SettingOptionCode, o.SettingOptionName, o.SettingValue AS OptionValue
FROM   GenLkpSetting s
LEFT JOIN GenLkpSettingOption o ON o.SettingID = s.ID
WHERE  s.SettingCode LIKE '%Negative%' OR s.SettingCode LIKE '%Attachment%' OR s.SettingCode LIKE '%Adjust%'
   OR  s.SettingCode LIKE '%Workflow%' OR s.SettingCode LIKE '%Approv%'
ORDER BY s.ID, o.SettingValue;
SELECT p.*
FROM   SecLkpSystemPermission p
WHERE  p.SystemPermissionCode LIKE '%Adjust%' OR p.SystemPermissionCode LIKE '%StockAdj%';
-- [A4] end

-- [A5] start
-- Test case: Preparation (mapping)
-- Purpose  : The latest adjustment requests, the adjustments made from them (one per type?) and their statuses.
-- Expected : request -> one InvStockAdjustment per type (IN / OUT) through InvStockAdjustmentRequestStockAdjustment.
-- Status   : Written, Executed 22/12/2026 in SSMS: 0 rows. No adjustment request in QA - Company: the request tables are not used yet.
SELECT TOP (15)
       rq.AdjustmentRequestNumber, rs.DocumentStatusName AS RequestStatus, rq.AdjustmentRequestDate,
       t.StockAdjustmentTypeName  AS Type, a.AdjustmentNumber, ast.DocumentStatusName AS AdjStatus,
       rr.StockAdjustmentTypeReason AS Reason, a.ReferenceDocument, a.AdjustmentNote,
       (SELECT COUNT(*) FROM InvStockAdjustmentRequestItem ri WHERE ri.AdjustmentRequestID = rq.ID) AS RequestLines,
       (SELECT COUNT(*) FROM InvStockAdjustmentItem ai WHERE ai.StockAdjustmentID = a.ID)          AS AdjLines
FROM   InvStockAdjustmentRequest rq
JOIN   GenLkpDocumentStatus rs ON rs.ID = rq.DocumentStatusID
LEFT JOIN InvStockAdjustmentRequestStockAdjustment x ON x.AdjustmentRequestID = rq.ID
LEFT JOIN InvStockAdjustment a   ON a.ID = x.StockAdjustmentID
LEFT JOIN GenLkpDocumentStatus ast ON ast.ID = a.DocumentStatusID
LEFT JOIN InvLkpStockAdjustmentType t ON t.ID = x.StockAdjustmentTypeID
LEFT JOIN InvStockAdjustmentTypeReason rr ON rr.ID = a.AdjustmentTypeReasonID
ORDER BY rq.AdjustmentRequestDate DESC;
-- [A5] end

-- [A6] start
-- Test case: Preparation (mapping)
-- Purpose  : What a posted adjustment writes in the store ledger (KB row 5: Stock In side seen on 22/11, Stock Out side not
--            checked): the store transaction rows of the latest adjustments, directly or through a Stock In / Stock Out header.
-- Expected : IN -> rows with positive BaseItemQuantity; OUT -> negative; cost = line ItemCost.
-- Status   : Written, Executed 22/12/2026 in SSMS: ledger rows are written with InvStoreTransaction.DocumentID = InvStockAdjustment.ID
--            (no Stock In / Stock Out header in between): IN +qty, OUT -qty, at the line cost; adjustments with no ledger row (NULL)
--            are not submitted. Some lines have ItemCost 0 (TO_12000018, TO_12000019). Join is per document, not per item (mapping only).
SELECT TOP (30) a.AdjustmentNumber, t.StockAdjustmentTypeName AS Type, ai.BaseItemQuantity AS LineQty, ai.ItemCost AS LineCost,
       st.BaseItemQuantity AS LedgerQty, st.ItemCost AS LedgerCost,
       IIF(st.DocumentID = a.ID, 'adjustment', 'stock in/out header') AS LinkedThrough
FROM   InvStockAdjustment a
JOIN   InvLkpStockAdjustmentType t ON t.ID = a.AdjustmentTypeID
JOIN   InvStockAdjustmentItem ai   ON ai.StockAdjustmentID = a.ID
LEFT JOIN InvStoreTransaction st
       ON st.DocumentID = a.ID
       OR st.DocumentID IN (SELECT si.ID FROM InvStockIn  si WHERE si.RefDocumentID = a.ID)
       OR st.DocumentID IN (SELECT so.ID FROM InvStockOut so WHERE so.RefDocumentID = a.ID)
ORDER BY a.AdjustmentDate DESC;
-- [A6] end