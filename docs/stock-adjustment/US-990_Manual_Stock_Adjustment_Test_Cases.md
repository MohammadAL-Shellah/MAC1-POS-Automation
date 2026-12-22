# MAC1 Manual Stock Adjustment: Test Cases

## 1. Document purpose

Manual test cases for User Story 990 "myShop POS - Manual Stock Adjustment".

| Item | Value |
|---|---|
| Target | MAC1 desktop application (POS), QA environment, company QA - Company, branch Alshellah |
| Screen | Manual Stock Adjustment (POS menu) |
| Story state | Resolved 23/11/2026 (Saif Aladwan); assigned to Rahaf Abudelleh; QA Task 1351 (Mohammad) and Test Execution Task 1734 (Rahaf) Active |
| Earlier QA | Bugs 1340, 1342, 1343, 1346, 1348, 1350, 1387, 1791, 2287 (all Closed): retested here |
| Azure DevOps | Uploaded 2026-12-22 (approved by the user): plan 1882 "MAC1 - POS", requirement suite 3087 of User Story 990 (Tested By). TC-SA-001 to 053 = IDs 3088 to 3140 in order, map in US-990_Test_Cases_DevOps_IDs.json |
| SQL file | [US-990-Manual-Stock-Adjustment.sql](../../QA-Database-Reference/Database-Queries/US-990-Manual-Stock-Adjustment.sql) (mapping A1 to A6 Executed 22/12/2026) |
| Created | 2026-12-22 |
| Order | Logical flow: open screen, fill, validate, draft, submit, workflow, stock rules, attachments, integration, failure |

## 2. What the database shows (22/12/2026, before execution)

1. Tables: header InvStockAdjustment, lines InvStockAdjustmentItem, attachments InvStockAdjustmentMediaDataObject, batches InvStockAdjustmentItemSerialBatch, types InvLkpStockAdjustmentType (1 Stock In, 2 Stock Out), reasons InvStockAdjustmentTypeReason (reason per type).
2. Also present and not named in the story: InvStockAdjustmentRequest with its items, logs and batches, and InvStockAdjustmentRequestStockAdjustment (request to adjustment per type). No row in QA - Company.
3. Document statuses: only 1 New, 2 Submitted, 3 Cancelled. No Approved or Posted.
4. Settings: 44 StockAdjustmentApprovalMode (Full Workflow / Post Immediately), 45 AllowNegativeInventory (Yes / No, default No), 46 RequireAttachmentByReason (Yes / No, default No), 52 EnableWorkflow.
5. Permissions: StockAdjustmentSubmit, Approve, Post, Cancel. No Create, Edit Draft or Print permission.
6. Reasons: no Require Notes or Require Attachment flag column. QA - Company has test reasons only.
7. Stock ledger: a submitted adjustment writes InvStoreTransaction rows with DocumentID = adjustment ID (IN +qty, OUT -qty, at the line cost).

## 3. General test data

1. Users: m.alshellah (all permissions) and usernot (to remove single permissions; never type wrong passwords with m98).
2. Two stores of branch Alshellah (main store plus a second store).
3. Products: P1 with stock above 20; P2 with stock 0; P3 sold in a pack unit (for example Box of 12); P4 with batches (if any); one service item (must not be listed).
4. Settings changed only with approval and restored after the case: 44, 45, 46, 52.
5. Before and after each submitted adjustment: POS Dashboard Inventory tab (CURRENT Qty, status, counters) and the Executive Summary card (Inventory Value), with screenshots.

## 4. Business questions (to raise before execution)

| # | Question | Cases waiting |
|---|---|---|
| Q1 | The story flow is New > Submitted > Approved > Posted, and the Development field says Approved and Posted were added, but GenLkpDocumentStatus has only New, Submitted and Cancelled. What statuses does a document pass through in Full Workflow mode, and when is stock updated? | 027 to 031 |
| Q2 | The story lists permissions Create Adjustment, Edit Draft and Print. The database has only Submit, Approve, Post and Cancel. Which permission controls opening the screen, creating, editing a draft and printing? | 002, 032, 048 |
| Q3 | Reasons have no Require Notes or Require Attachment flag in the database. Where is this set per reason (Portal screen, workflow reason entry mode)? Are the story reasons (Opening Stock, Damaged, Expired, ...) seeded, or does each company define them, and where? | 011, 039, 040 |
| Q4 | Reason type "Both" is in the story; types are only Stock In and Stock Out. Is "Both" in scope? | 011 |
| Q5 | The grid has Reason and Notes per line, but lines store only ItemNote. Is a reason per line in scope? | 019 |
| Q6 | Limits: decimals in quantity, maximum quantity, note length, attachment file types and size. | 010, 018, 042 |
| Q7 | Is the same item allowed twice in one document? | 016 |
| Q8 | Can a Submitted (posted) adjustment be cancelled, and does that reverse the stock? | 035 |
| Q9 | Which screen uses the InvStockAdjustmentRequest tables (approval request)? | 027 to 031 |
| Q10 | Unit Cost: taken from the item cost (batch cost) or entered by the user? Some existing lines have cost 0. | 014 |
| Q11 | Does a manual adjustment show on the Portal (inventory, reports)? | 049 |

Note for the user (not for the business): Rahaf has Test Execution Task 1734 Active on this story, with QA delivery date 21/12. Agree who runs which part, to avoid duplicate work.

## 5. Test cases

Expected results come from the story text. Where the story does not say, the case names its question (Q#) and waits.

### 5.1 Access and screen

| ID | Title | Category | Steps (preconditions first) | Expected result | DB check |
|---|---|---|---|---|---|
| TC-SA-001 | Open Manual Stock Adjustment from the POS menu | Positive / UI | User with permission. Open the POS menu, open Manual Stock Adjustment, open a new document | Screen opens. Header: Adjustment No., Document Status, Adjustment Type (IN / OUT), Adjustment Reason, Store, Branch (read only), Adjustment Date, Reference Document, User, Notes. Grid: Item, Item Description, Item Kind, Unit, Store Balance, Adjustment Qty, New Balance, Item Status, Unit Cost, Total Cost, Reason, Notes | None |
| TC-SA-002 | User without permission cannot open or create | Negative / Permission | usernot without the stock adjustment permission (Q2). Open the POS menu | The menu item is hidden or the screen refuses access | SecLkpSystemPermission and the role of usernot |
| TC-SA-003 | Header defaults | Positive | Open a new document | Branch = current branch, read only; User = logged in user; Adjustment Date filled with date and time; Adjustment No. given automatically | After save: BranchID, SystemUserID, TerminalID, AdjustmentDate, AdjustmentNumber |

### 5.2 Header and line validations

| ID | Title | Category | Steps | Expected result | DB check |
|---|---|---|---|---|---|
| TC-SA-004 | Store is mandatory | Negative | Fill all except Store, save and submit | Validation message; nothing saved | No new InvStockAdjustment row |
| TC-SA-005 | Adjustment Type is mandatory | Negative | Fill all except Type, save and submit | Validation message; nothing saved | No new row |
| TC-SA-006 | Adjustment Reason is mandatory (retest Bug 1350) | Negative | Fill all except Reason | Save Draft disabled or validation message; nothing saved | No new row |
| TC-SA-007 | At least one item is required | Negative | Fill header, no lines, submit | Validation message "at least one item"; nothing submitted | No ledger row |
| TC-SA-008 | Zero quantity is not allowed | Boundary | Line with quantity 0, submit | Validation message; not submitted | No ledger row |
| TC-SA-009 | Negative quantity is not allowed | Negative | Type -5 in Adjustment Qty for IN, then for OUT | Rejected (IN positive only; OUT entered positive) | No ledger row |
| TC-SA-010 | Quantity limits: 1, decimals, very large number | Boundary | Quantity 1; 0.5; 999999999 (Q6) | 1 accepted; decimals and maximum as answered in Q6 | ItemQuantity, BaseItemQuantity |
| TC-SA-011 | Reason list follows the type | Positive | Choose IN and open the reasons, then choose OUT | IN shows only IN reasons, OUT only OUT reasons (Q3, Q4 for "Both") | InvStockAdjustmentTypeReason per type (A3) |

### 5.3 Items and grid

| ID | Title | Category | Steps | Expected result | DB check |
|---|---|---|---|---|---|
| TC-SA-012 | Item search lists products only (retest Bug 1340) | Positive / Negative | Search an item by name; search the service item | Products found; service item not listed | Item kind of the line item |
| TC-SA-013 | Add item by barcode scan | Alternative | Type or scan the barcode of P1 | P1 added as a line with its unit | InvItemUnitBarcode of P1 |
| TC-SA-014 | Grid values: balance, new balance, cost | Positive | Add P1 qty 5 on IN, then on OUT | Store Balance = current quantity; New Balance = balance + 5 (IN) or balance - 5 (OUT, example 25 - 3 = 22); Total Cost = qty x Unit Cost (Q10 for the source of the cost) | Running total in InvStoreTransaction for P1 in the store; ItemCost |
| TC-SA-015 | Remove a line before saving (retest Bug 1342) | Positive | Add two items, remove one, save | Removed line is gone; one line saved | One InvStockAdjustmentItem row |
| TC-SA-016 | Same item twice in one document | Boundary | Add P1, then P1 again | As answered in Q7 (merge, block or allow) | Lines of the document |
| TC-SA-017 | Several items in one document | Positive | Add P1, P2, P3 with different quantities, save | All lines saved with their quantities | 3 lines, quantities match the screen |
| TC-SA-018 | Notes and Reference Document | Positive / Boundary | Multi-line note with Arabic and special characters, a Reference Document; then very long text (Q6) | Saved and shown again the same | AdjustmentNote, ReferenceDocument |
| TC-SA-019 | Reason and Notes per line | Positive | Fill line Reason and line Notes | Saved per line (Q5 for line reason) | ItemNote |

### 5.4 Draft lifecycle

| ID | Title | Category | Steps | Expected result | DB check |
|---|---|---|---|---|---|
| TC-SA-020 | Save as draft does not move stock | Positive | IN adjustment for P1, save as draft | Status New; Dashboard CURRENT Qty of P1 unchanged | DocumentStatusID 1; no InvStoreTransaction row |
| TC-SA-021 | Edit a draft, then submit (retest Bug 1346) | State | Open the draft, change quantity, add an item, save, submit | Changes kept; submit works after adding an item | Lines updated; ledger rows after submit only |
| TC-SA-022 | Adjustment numbers are unique (retest Bug 2287) | Data integrity | Create two documents one after the other, and one after reopening MAC1 | Each document has its own number | No AdjustmentNumber twice in InvStockAdjustment |
| TC-SA-023 | Cancel a draft | State | Open a draft, Cancel | Status Cancelled; document read only; stock unchanged | DocumentStatusID 3; no ledger row |
| TC-SA-024 | Leave the screen with unsaved changes | Alternative | Fill a document, leave the screen without saving | Behaviour recorded (prompt or discard); no data saved without the user's choice | No partial row |

### 5.5 Submit and post (approval mode)

| ID | Title | Category | Steps | Expected result | DB check |
|---|---|---|---|---|---|
| TC-SA-025 | Post Immediately: IN adjustment updates stock at once | Positive / Integration | Setting 44 = Post Immediately (or workflow disabled). IN P1 qty 5, submit | Stock of P1 in the store increases by 5 at once | Status Submitted; ledger +5 at line cost; quantity before + 5 = after |
| TC-SA-026 | Post Immediately: OUT adjustment updates stock at once | Positive / Integration | OUT P1 qty 3 (enough stock), submit | Stock of P1 decreases by 3 | Ledger -3; quantity before - 3 = after |
| TC-SA-027 | Full Workflow: submit does not move stock yet | State | Setting 44 = Full Workflow. IN P1 qty 2, submit | Status Submitted, stock unchanged until approved and posted (Q1, Q9) | No ledger row after submit |
| TC-SA-028 | Full Workflow: approve | State | Approver opens the submitted document, Approve | Status Approved; stock still unchanged (Q1) | Status column; no ledger row |
| TC-SA-029 | Full Workflow: post updates stock (retest Bug 1387) | State / Integration | Post the approved document | Status Posted; stock updated; data stays on the screen after approve and post | Ledger +2 |
| TC-SA-030 | Approve without the Approve permission | Negative / Permission | usernot without StockAdjustmentApprove | Approve not available or refused | Status unchanged |
| TC-SA-031 | Post without the Post permission | Negative / Permission | usernot without StockAdjustmentPost | Post not available or refused | No ledger row |
| TC-SA-032 | Submit and Cancel without permission | Negative / Permission | usernot without StockAdjustmentSubmit, then without StockAdjustmentCancel | Submit, then Cancel not available or refused | Status unchanged |
| TC-SA-033 | Submitted document cannot be edited | State | Open a submitted document, try to change a quantity or add a line | Fields read only | Lines unchanged |
| TC-SA-034 | Submit twice by double click | Failure | Double click Submit | One document, one set of ledger rows | No duplicate ledger rows or numbers |
| TC-SA-035 | Cancel a submitted adjustment | State | Cancel a submitted (posted) document | As answered in Q8 (blocked, or cancelled with stock reversed) | Status; reversing ledger rows if any |

### 5.6 Stock rules and settings

| ID | Title | Category | Steps | Expected result | DB check |
|---|---|---|---|---|---|
| TC-SA-036 | OUT above balance, negative stock not allowed | Negative | Setting 45 = No. OUT P2 (balance 0) qty 1, submit | Not posted; message "Insufficient stock quantity for the selected item." | No ledger row |
| TC-SA-037 | OUT above balance, negative stock allowed | Alternative | Setting 45 = Yes. Same OUT, submit | Posted; balance becomes -1; Dashboard status Negative | Ledger -1; running total -1 |
| TC-SA-038 | OUT equal to the balance | Boundary | OUT P1 qty = its full balance | Posted; balance 0; Dashboard status Out of Stock | Running total 0 |
| TC-SA-039 | Reason that requires notes | Negative | Reason set to require notes (Q3). Submit without notes, then with notes | Blocked without notes; submits with notes | AdjustmentNote |
| TC-SA-040 | Reason that requires an attachment | Negative | Setting 46 = Yes and a reason that requires an attachment (Q3). Submit without a file, then with one | Blocked without a file; submits with a file | InvStockAdjustmentMediaDataObject row |
| TC-SA-041 | Attach an image and a document | Positive | Attach a PNG and a PDF, save, reopen | Both attached and can be opened | Two MediaDataObject rows for the document |
| TC-SA-042 | Attachment limits | Boundary | Unsupported file type; very large file (Q6) | Rejected with a message, as answered in Q6 | No row for a rejected file |

### 5.7 Integration

| ID | Title | Category | Steps | Expected result | DB check |
|---|---|---|---|---|---|
| TC-SA-043 | POS Dashboard Inventory after IN and OUT (retest Bug 1343) | Integration | Before and after TC-SA-025 and 026, open the Inventory tab for P1 | CURRENT Qty = before + in - out; status and top counters change accordingly | InvStoreTransaction running total; InvStoreItem |
| TC-SA-044 | Executive Summary Inventory Value | Integration | Before and after TC-SA-025 and 026, read the card | Inventory Value changes by qty x cost (raise a question if the formula is unclear) | Qty x cost of the ledger rows |
| TC-SA-045 | Item with batches | Integration | IN and OUT for P4 with a batch | Batch chosen or created as the screen asks; batch balance changes | InvStockAdjustmentItemSerialBatch; ledger per batch |
| TC-SA-046 | Item in a pack unit | Integration | IN P3 qty 1 Box of 12 | Stock increases by 12 base units | ItemQuantity 1, BaseItemQuantity 12; ledger +12 |
| TC-SA-047 | Adjustment in a second store | Integration | IN P1 in the second store | Only the second store changes | Ledger StoreID = second store |
| TC-SA-048 | Print draft and original voucher | Integration | Print a draft, then a submitted document (Share Option document Stock Adjustment) | Draft and original printouts as configured (Q2 for the permission) | None |
| TC-SA-049 | Stock Adjustment report and Portal | Integration | Open the Stock Adjustment report (Run 91 TC-RPE-008); check the Portal (Q11) | The new documents appear with quantity, reason and user | Same documents as InvStockAdjustment |
| TC-SA-050 | Switch between IN and OUT keeps notes clear (retest Bug 1791) | Regression | Type notes on IN, switch to OUT and back | Notes behave clearly as fixed in Bug 1791 | None |

### 5.8 Failure, recovery and data integrity

| ID | Title | Category | Steps | Expected result | DB check |
|---|---|---|---|---|---|
| TC-SA-051 | Connection lost while submitting | Failure | Disconnect the network, submit, reconnect, retry | Clear error; no half saved document; retry succeeds once | Header, lines and ledger complete, no duplicates |
| TC-SA-052 | Adjustment type table structure (retest Bug 1348) | Data integrity | Read the type and reason tables | IN and OUT types with their reasons, as fixed in Bug 1348 | A3 |
| TC-SA-053 | Data integrity after the full run | Data integrity | After all cases, compare documents, lines and ledger | Each submitted line has its ledger rows; drafts and cancelled have none; no orphan rows | Counts per document |

## 6. Coverage summary

### 6.1 Story to test cases

| Story part | Cases | Coverage |
|---|---|---|
| Business process (IN and OUT reasons) | 011, 025, 026 | Covered (reason list waits for Q3, Q4) |
| Access control and permissions | 001, 002, 030 to 032, 048 | Covered (Create, Edit Draft and Print wait for Q2) |
| Header fields | 001, 003 to 006, 018 | Covered |
| Details grid | 012 to 019 | Covered (line reason waits for Q5, cost source for Q10) |
| Quantity rules (IN positive, OUT entered positive) | 008 to 010, 014 | Covered (limits wait for Q6) |
| Item selection (search, barcode) | 012, 013 | Covered |
| Attachments and notes | 039 to 042 | Covered (wait for Q3, Q6) |
| Approval workflow and posting | 020 to 035 | Covered (Full Workflow waits for Q1, Q9; cancel after post for Q8) |
| Validations (store, type, reason, item, zero) | 004 to 008 | Covered |
| Stock validation and AllowNegativeInventory | 036 to 038 | Covered |
| Settings RequireAttachmentByReason, approval mode | 025, 027, 040 | Covered |
| Earlier bugs | 006, 012, 015, 021, 022, 029, 043, 050, 052 | Covered (all 9 bugs) |
| Integration (dashboard, executive summary, batches, units, stores, print, report, Portal) | 043 to 049 | Covered (Portal waits for Q11) |
| Failure and data integrity | 034, 051, 053 | Covered |

### 6.2 Not covered and why

1. Stock taking adjustments (InvStockTakingStockAdjustment): another story; out of scope.
2. Request tables: not covered until Q9 is answered.

### 6.3 Regression impact

1. Inventory ledger and balances (InvStoreTransaction, InvStoreItem): every sale, WO, return and purchase reads the same balance.
2. POS Dashboard Inventory tab and Executive Summary (Story 214).
3. Selling an item whose stock went to 0 or negative (invoice and WO with AllowNegativeInventory).
4. Stock Adjustment report (Run 91 TC-RPE-008) and Share Options document Stock Adjustment (Story 1041).
5. Permissions screen (Story 1299) and workflow settings (Story 1561, setting 52).
