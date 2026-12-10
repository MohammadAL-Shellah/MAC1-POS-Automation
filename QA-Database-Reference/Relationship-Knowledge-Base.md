# Screen and Database Relationship Knowledge Base

## 1. Purpose
Reusable project knowledge of how MacOne (MAC1) and portal screens, UI fields, business workflows and SQL Server tables are connected. Read it before investigating any new Story, and re-validate the entries that Story touches.

## 2. Rules
1. Only Verified relationships are project knowledge. Verified means confirmed by database metadata (sys.foreign_keys, key columns), real records and application behavior together.
2. Never infer a relationship from similar column names alone.
3. Partially Verified, Assumed and Unknown items go in section 5 until confirmed; never treated as facts.
4. Every entry names its evidence: SQL query reference (file and query number) and screenshot folder.
5. When a later Story contradicts an entry, mark it "Needs re-check" with the date and Story, then fix or remove it after verification.
6. Each entry records the build it was last verified on.

## 3. Verified relationships

| # | Screen | UI field or action | Table.Column | Related table.column | Relationship type | Expected DB behavior | Verification result | SQL ref | Story | Build | Last verified |
|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | POS Dashboard, Overview | Daily Sales, Net Sales, VAT, Invoices | SalInvoice.BranchID, InvoiceTotalAmount, InvoiceBeforeTaxAmount, InvoiceTaxAmount | GenBranch.ID (FK_SalInvoice_GenBranch); SalReturn.BranchID (FK_SalReturn_GenBranch) | Many to one | Sales of the day = invoices of the branch minus returns of the branch | Matched UI, TC-005 runs 73 and 74 | Index 1, 31 | 214 | 1.2.498 | 2026-11-20 |
| 2 | POS Dashboard, Payments | Received and refunded per payment method | SalInvoiceReceiptPayment.InvoiceReceiptID, PaymentMethodID; SalReturnReceiptPayment.ReturnReceiptID, PaymentMethodID | SalInvoiceReceipt.ID, SalReturnReceipt.ID, GenLkpPaymentMethod.ID (FKs) | Many to one | Each payment line belongs to one receipt and one method | Matched UI, run 74; re-verified with the six manual methods (IDs 6 to 11), Cash tab rows equal Q4, runs 85 and 86; 2026-12-10 (1.2.584): lookup now 1 Cash, 2 Credit Card, 3 Al Rajhi Mokafaa, 4 Tasheel, 5 Hala, 6 to 9, Cash tab shows one Credit Card row | Index 3, 31; US-2469 Q4, Q5, Q8, Q11 | 214, 2469 | 1.2.584 | 2026-12-10 |
| 3 | POS Dashboard, Register | Opening cash, invoices of the working day | SalInvoice.WorkingDayID | SalWorkingDay.ID (FK_SalInvoice_SalWorkingDay); SalReturn and SalWorkOrder also have WorkingDayID FKs | Many to one | Every invoice belongs to one working day; opening cash is SalWorkingDay.OpenBalanceCashAmount | Matched UI, run 74 | Index 4, 31 | 214 | 1.2.498 | 2026-11-20 |
| 4 | POS Dashboard, Top Selling | Item, quantity, sold value | SalInvoiceItem.InvoiceID, ItemID | SalInvoice.ID, InvItem.ID (FKs) | Many to one | Top Selling = invoice lines of the branch grouped by item | Matched UI, run 74 | Index 8, 31 | 214 | 1.2.498 | 2026-11-20 |
| 5 | POS Dashboard, Work Orders | Count per status, distinct customers | SalWorkOrder.DocumentStatusID, CustomerID | GenLkpDocumentStatus.ID, SalCustomer.ID (FKs) | Many to one | Pending = New, Completed = Submitted, Voided = Cancelled | Matched UI, run 74 | Index 21, 29, 31 | 214 | 1.2.498 | 2026-11-20 |
| 6 | POS Dashboard, invoice list | Paid amount per invoice | SalInvoiceReceiptInvoice.InvoiceReceiptID, InvoiceID | SalInvoiceReceipt.ID, SalInvoice.ID (FKs) | Junction, many to many (receipt to invoice) | Payments reach an invoice only through this table; 346 of 346 receipts linked | Matched UI, run 74; re-verified 15 invoices of story 2469 (one receipt each, ReceiptTotal = sum of payment lines) | Index 26, 31, 35; US-2469 Q5, Q8 | 214, 2469 | 1.2.577 | 2026-12-08 |
| 7 | POS Dashboard, returns | Return with its original invoice | SalReturn.InvoiceID | SalInvoice.ID (no FK constraint; logical link) | Many to one | 38 of 38 returns resolve to an invoice, none null; RTN - TO_11000028 resolves to INV - TO_11000207 | Matched UI, run 74 and Full Return screen 08/12 | Index 27, 32; US-2469 Q10 | 214, 2469 | 1.2.577 | 2026-12-08 |
| 8 | POS Dashboard, Inventory grid | Quantity, Min, Max per store | InvStoreTransaction.StoreID, ItemID, BaseItemQuantity; InvStoreItem.ItemMinQuantity, ItemMaxQuantity | InvStore.ID, InvItem.ID (FKs on both tables) | Many to one; InvStoreItem one row per store and item | Qty = sum of base qty of store transactions; min and max from InvStoreItem | Matched UI, run 74 | Index 30, 31 | 214 | 1.2.498 | 2026-11-20 |
| 9 | POS Dashboard, Gross Profit | COGS today | InvStoreTransaction.BaseItemQuantity x ItemCost, DocumentTypeID | GenLkpDocumentType.ID (FK) | Many to one | COGS = base qty x cost of the day's sale and return transactions | 792.00 matched UI, run 74 | Index 23 | 214 | 1.2.498 | 2026-11-20 |
| 10 | POS Dashboard, WO info | Customer, Plate Number, Bay Name, Tech, VIN search | SalWorkOrder.CustomerID, VehicleID, BayID, SystemUserID | SalCustomer.ID, AutVehicle.ID (VehiclePlate, VehicleVin), AutBay.ID, SecSystemUser.ID (FKs) | Many to one | Tech = SecSystemUser.FullName of the Work Order user | Matched UI, nine of nine rows, TC-056 run 80 | Index 70, 71 | 214 | 1.2.498 | 2026-11-22 |
| 11 | POS Dashboard, Register | Open Day Number, Opened By | SalWorkingDay.WorkingDayNumber, OpenSystemUserID | SecSystemUser.ID (FK) | Many to one | Opened By = SecSystemUser.FullName, not UserName | Matched UI, TC-021 run 80 | Index 59, 62 | 214 | 1.2.498 | 2026-11-22 |
| 12 | MAC1 POS, Payment screen | Manual payment method card (Tabby, Tamara, MISPay, stc Qitaf, Al Rajhi Mokafaa, Tasheel) and its detail fields | SalInvoiceReceiptPayment.PaymentMethodID, PaymentAmount, PaymentInfoJson | GenLkpPaymentMethod.ID (FK_SalInvoiceReceiptPayment_GenLkpPaymentMethod): 6 Tabby, 7 Tamara, 8 MISPay, 9 stc Qitaf, 3 Al Rajhi Mokafaa, 4 Tasheel since 2026-12-10 (10 and 11 until then, lines moved by the update, US-2469 Q15) | Many to one | One payment line per method chosen (split = one line each, same receipt); the detail fields typed on the screen are saved as JSON in PaymentInfoJson, only the filled ones; Cash line {} | Matched UI and DB for 15 invoices and all six methods, Test Runs 85 and 86 | US-2469 Q1, Q3, Q5 to Q9 | 2469 | 1.2.577 | 2026-12-08 |
| 13 | MAC1 POS, Full Return | Refund of a returned invoice | SalReturnReceiptReturn.ReturnID, ReturnReceiptID; SalReturnReceiptPayment.ReturnReceiptID, PaymentMethodID | SalReturn.ID, SalReturnReceipt.ID (FK_SalReturnReceiptReturn_SalReturn, FK_SalReturnReceiptReturn_SalReturnReceipt); GenLkpPaymentMethod.ID (FK) | Junction (return to refund receipt), then many to one | Refund path SalReturn to SalReturnReceiptReturn to SalReturnReceipt to SalReturnReceiptPayment; a return of an invoice paid with a manual method refunds with PaymentMethodID 1 (Cash) | RTN - TO_11000028: Cash 100, Cash tab Cash Refunds +100, electronic refunds 0 | US-2469 Q10 | 214, 2469 | 1.2.577 | 2026-12-08 |
| 14 | MAC1 POS, Payment screen, Credit Card | Type list (Visa, MasterCard, Mada) and the fields Credit Number, Transaction Number | SalInvoiceReceiptPayment.PaymentMethodID = 2 and PaymentInfoJson keys CreditCardTypeID, CardNumber, TransactionNo | FinCreditCardType.ID via JSON CreditCardTypeID (logical link, no FK constraint); FinCreditCardType.DocumentStatusID to GenLkpDocumentStatus.ID (FK_FinCreditCardType_GenLkpDocumentStatus) | Many to one | One Credit Card method; the card type chosen on the screen is saved as the FinCreditCardType ID inside PaymentInfoJson; CardNumber is saved masked (only the last 4 digits); the Type list offers only types with Document Status Submitted on the Portal form Credit Card Type List (Finance > Credit Card Type) | INV - TO_11000224 (Visa, 100, card 4111...4444 saved as '**** **** **** 4444', TRX-CC-1001) matched UI and DB; Type list = Visa, MasterCard, Mada, the Cancelled type Test not offered | US-2469 Q12, Q13, Q14 | 2469 | 1.2.584 | 2026-12-10 |

## 4. Cross-screen data flows (verified)

| # | Flow | Origin screen and action | Screens where the data appears | Tables written | Indirect changes (status, totals, stock, balances) | SQL ref | Story | Last verified |
|---|---|---|---|---|---|---|---|---|
| 1 | Sale to dashboard | MAC1 POS, submit Sales Invoice | Overview, Top Selling, Payments, Gross Profit | SalInvoice, SalInvoiceItem, SalInvoiceReceipt, SalInvoiceReceiptInvoice, SalInvoiceReceiptPayment, InvStoreTransaction | Stock decreases (store transaction), COGS from transaction cost | Index 1, 3, 8, 23, 26 | 214 | 2026-11-20 |
| 2 | Return to dashboard | MAC1 POS, Sales Return on an invoice | Overview (net sales), Payments (refunded), invoice list (returned) | SalReturn (InvoiceID to original), SalReturnReceipt, SalReturnReceiptPayment, InvStoreTransaction | Net sales, refunds and COGS reduced | Index 1, 3, 23, 27 | 214 | 2026-11-20 |
| 3 | Payment with a manual method | MAC1 POS, Payment screen, Tabby, Tamara, MISPay, stc Qitaf, Al Rajhi Mokafaa, Tasheel or (since 2026-12-10) Credit Card with a type from the Portal, with their detail fields | Cash tab (method row, Net Electronic), Overview (Value per payment method, Executive Summary) | SalInvoice, SalInvoiceReceipt, SalInvoiceReceiptInvoice, SalInvoiceReceiptPayment (PaymentInfoJson) | Electronic totals up; Cash Sales Balance and Expected Cash Balance unchanged; Daily Sales, Net Sales and Output VAT up by the invoice | US-2469 Q4, Q5, Q8, Q9 | 2469 | 2026-12-08 |
| 4 | Return of an invoice paid with a manual method | MAC1 POS, Operations, Return Invoice, Full Return | Cash tab (Cash Refunds), Overview (Refunds) | SalReturn, SalReturnReceiptReturn, SalReturnReceipt, SalReturnReceiptPayment (PaymentMethodID 1) | Refund always Cash: the refund method list shows Cash only, Mada and Tabby 'Not supported' | US-2469 Q10 | 2469 | 2026-12-08 |

## 5. Unconfirmed items

| # | Item | Classification (Partially Verified, Assumed, Unknown) | Evidence so far | What is needed to confirm | Story | Date |
|---|---|---|---|---|---|---|
| 1 | InvStockIn and InvStockOut.RefDocumentID point to the source document chosen by RefDocumentTypeID: Sales Invoice to SalInvoice, Work Order to SalWorkOrder, Purchase Invoice to ProInvoice | Partially Verified | Records only (R2: 38+199, 261, 9 of 9 resolve). No FK. Not checked against a UI screen | Open a Stock In/Out in the portal and compare its source document | 214 | 2026-11-20 |
| 2 | Stock In rows typed 'Sales Invoice' (38) appear to be stock returned by Sales Returns, referencing the original invoice | Assumed | Count equals SalReturn count (38); no direct proof | Match each Stock In to a return by date, items and quantity | 214 | 2026-11-20 |
| 3 | InvStoreTransaction rows typed 'Sales Return' carry DocumentID = SalInvoice ID, not SalReturn ID | Partially Verified | Records (R3: 75 of 75 in SalInvoice, 0 in SalReturn). Consequence: Stock chain check 1 labels returns as Sales Invoice | Confirm with a new return and its transaction rows | 214 | 2026-11-20 |
| 4 | 3 of 353 'Sales Invoice' store transactions do not resolve to any SalInvoice | Unknown | R3 | List the 3 rows and find their documents | 214 | 2026-11-20 |
| 5 | Opening Balance, Stock Adjustment and Purchase Return references: target tables | Partially Verified for Stock Adjustment, Unknown for the others | R2 and R3: none resolved to the tables tested. 22/11, build 1.2.498 (Index 82, 83): InvStockIn.RefDocumentID holds InvStockAdjustment.ID for both Stock In adjustments tested | Check the foreign key metadata and a Stock Out adjustment, find the tables of the other two types | 214 | 2026-11-22 |
| 6 | Inventory Value on the dashboard | Unknown | Sum qty x cost = 659,992.41 vs screen 78,689.00 (TC-029, 062 failed) | Formula from development | 214 | 2026-11-20 |
| 7 | Inventory classification (negative, out of stock, low, in stock) | Unknown | Q10 v2 does not match UI (TC-019) | Rule from development | 214 | 2026-11-20 |
| 8 | SalInvoiceItemCost.ItemCost is per base unit, so sales qty x cost understates COGS | Partially Verified | Q9 v2 differs from UI, Q9b (base qty) matches | Check a line sold in a pack unit | 214 | 2026-11-20 |
| 9 | InvItemService.ID = InvItem.ID (service subtype, 1 to 1) and InvItemBatchCost.ID = InvItemBatch.ID (1 to 1) | Partially Verified | FK metadata only | Check against Item screen and a purchase with batch | 214 | 2026-11-20 |
| 10 | Cash tab splits Cash vs Electronic by GenLkpPaymentMethod.PaymentMethodName = 'Cash' | Partially Verified | 08/12 (1.2.577): Cash Received equals the Cash lines and Net Electronic equals all other methods including the six manual ones (US-2469 Q4 vs Cash tab). Whether the split uses the name or ID 1 is not known | Development confirmation of the rule | 214, 2469 | 2026-12-08 |
| 11 | Local SyncUpload.UploadData is GZip JSON keyed by table name. Cart changes write the full Work Order, a note-only edit writes only WorkOrderNote and ID | Partially Verified | Live capture of 8 saves on WO-TO_11000185, build 1.2.498 (G-L6, G-S1). An older partial payload on WO-TO_11000184 (G-L5) | Packages, products, mileage, service date, payment and void saves | n/a | 2026-11-22 |
| 12 | SalWorkOrderInvoice(ID, WorkOrderID, InvoiceID) links a Work Order to the Sales Invoice created when it is paid | Partially Verified | Records and UI: Demo Company, WO TO_1000005 paid 39.50 on 24/11 gives one row WO D3C560E9 to invoice 865EC71B, totals matched the dashboard (US-214 H41, TC-009 run 80, build 1.2.498). FK metadata not checked yet | Check sys.foreign_keys for both columns and one more paid WO in the QA company | 214 | 2026-11-24 |
| 13 | Moved to section 3, row 13 on 2026-12-08 (FK metadata checked, RTN - TO_11000028 matched the Cash tab) | Verified | See section 3 | n/a | 214, 2469 | 2026-12-08 |
| 14 | Dashboard inventory figures (counts, Stock Value) include only stores linked to the branch in InvStoreBranch; stores with IsApplyToAllBranch are left out | Partially Verified | Query results matched the UI (General-Queries G-T10, G-T12); differs from the developer rule given to QA. Feature request drafted. Open business question on IsApplyToAllBranch | Answer from the business or development on which stores must count | 214 | 2026-11-24 |
| 15 | A store set to apply to all items (Mohammad store - Branch Store) has no InvStoreItem rows; the dashboard Inventory tab shows all its items. A store without it (Mohammad Store Branch - 2) shows only items set up in InvStoreItem, so items with movements but no setup (30 rows, 22 negative) are hidden | Partially Verified | User statement 25/11 and query L4b (US-214, 25/11, build 1.2.508). The setting column on InvStore not read yet |
| 16 | Expected Cash Balance on the POS Dashboard = cash of the current day plus the cash of all earlier working days not closed with Close Day (SalWorkingDay.IsClosed = 0). Opening a new day while the previous one is open is allowed by a setting. 26/11: opening 500, no sales, Expected Cash 16,737.80 with 16 unclosed days | Partially Verified | Tester statement 26/11 and queries L5, L5b (US-214). Exact formula not reproduced to the cent; the setting name not read yet |
| 17 | VIS compatible items match customer items by exact Item Code (InvItem.ItemNumber) | Partially Verified | 1.2.532: VIS items 1520865F0E and 8847 match one InvItem row each (US-1718 C2); format variants not tested (Q7) | Q7 answer and a VIS result compared with InvItem | 1718 | 2026-11-26 |
| 18 | VIN flow saves VIN and Make/Model/Year on AutVehicle | Unknown | Story text only | Q4 answer, query B1 before and after | 1718 | 2026-11-26 |
| 19 | Vehicle History lists the Submitted (DocumentStatusID 2) SalWorkOrder rows of the vehicle, newest first; New and Cancelled are excluded. Maintenance source still unknown | Partially Verified | 1.2.532: list equals C8 for 1111BBB (US-1718); N and Maintenance source open (Q5, Q6) | Compare tab with query B2 | 1718 | 2026-11-26 |
| 21 | Vehicle Advisory looks up the vehicle through AutVehicleMake.FitmentMakeRef and AutVehicleModel.FitmentModelRef (FitmentEngineRef and FitmentOilTypeRef columns also exist) | Partially Verified | US-1718 C1b and the section A run; the request itself not observed | Developer confirmation or traffic capture | 1718 | 2026-11-30 |
| 22 | Item cost for sales comes from the company-wide item batch (InvItemBatchCost), not from the cost at which the store received the item; Inventory Value on the dashboard moves by a different cost | Partially Verified | US-1718 C5 to C7: out movement and invoice cost 55.00, store received at 10.00, Stock Value fell 10.00 | Costing rule from development (see item 6) | 1718 | 2026-11-30 |
| 20 | VIS usage counter storage (table or service) | Unknown | Story BR-1.2; license out of scope per Development field | Q1 answer, query A1 | 1718 | 2026-11-26 |
| 23 | Close Day writes SalWorkingDay.IsClosed, CloseDate, CloseSystemUserID, CloseActualCashAmount (counted), CloseSystemCashAmount (net cash), CloseDepositCashAmount, CloseLeftCashAmount and WorkingDayNote (Z-Report note) | Assumed | FK metadata A3 and column names only; no closing done yet | Close a day and compare each column with the screens and Z-Report | 432 | 2026-12-07 |
| 24 | Cash calculator rows go to SalWorkingDayCashCounted (WorkingDayID, CurrencyDenominationID, DenominationCount, DenominationAmount) | Partially Verified | FKs from metadata (A3); company has no rows in GenCompanyCurrencyDenomination (A8) | Count cash by denomination and read the rows | 432 | 2026-12-07 |
| 25 | Opening the drawer writes SalCashDrawerLog (WorkingDayID, SystemUserID, ReasonNote) with one or more SalCashDrawerLogReason rows (reason IDs 1-8, A6) | Partially Verified | FKs from metadata (A3) | Open the drawer with each reason and read the rows | 432 | 2026-12-07 |
| 26 | Keep sets SalInvoice/SalWorkOrder.IsShiftedEOD = 1, ShiftedFromWorkingDayID = closed day, WorkingDayID = next day | Assumed | Development field and FKs FK_*_ShiftedFromWorkingDayID (A3) | Keep a pending WO and invoice and read them | 432 | 2026-12-07 |
| 27 | Setting value used by MAC1 = branch value (GenSettingValueBranch) over company value over GenLkpSetting.SettingValue default; levels in GenLkpSettingAllowedLevel | Assumed | Tables found (A7, A10) | Change a setting in the Portal and see which row changes and what MAC1 does | 432 | 2026-12-07 |
| 28 | For an open day CloseDate equals OpenDate (column NOT NULL), so CloseDate is not meaningful while IsClosed = 0 | Partially Verified | A9: all open days | Confirm after a close | 432 | 2026-12-07 |
| 29 | Duplicate open working day numbers on the same date: TO_11000030 (Alshellah, 2026-11-19) and TO_10000017 (hayajnehqa, 2026-11-17) each appear twice with IsClosed = 0 | Unknown | A9 | Ask whether two open days with one number are expected (reopen, two terminals) or a defect | 432 | 2026-12-07 |
| 30 | PaymentInfoJson keys per manual method: HolderName, HolderMobileNumber, HolderEmail, TabbyPaymentNo, TamaraOrderNo, MISPayTransactionNo, QitafMemberNumber, MokafaaMemberNumber, ReferenceNo, TransactionReferenceNo, ApprovalCode, RedeemedPoints, NationalIdIqama, ContractNumber, CashierNotes. RedeemedPoints is stored as text (field removed from the story on 2026-12-09, old lines keep it); Credit Card (since 2026-12-10): CreditCardTypeID, CardNumber (masked), TransactionNo; Arabic text is stored as unicode escapes (valid JSON) | Partially Verified | Records of 15 invoices matched the values typed (US-2469 Q7, Q9). A key list from development not seen; editing a saved payment not tested | Development field list for each method | 2469 | 2026-12-08 |
| 31 | Old Mada (2), Visa (3) and Master (4) payment lines were moved on 2026-12-10 to Credit Card (2) with the matching CreditCardTypeID; Mokafaa 10 and Tasheel 11 moved to 3 and 4 | Partially Verified | Q14: Mada 73, MasterCard 75, Visa 55, Test 2 lines, none without a type; Q15: lines of 2026-12-08 under 3 and 4 with unchanged JSON. Line by line match with the old method not possible (old IDs overwritten) | Development note on the migration, or a sample compared with exports made before 2026-12-10 | 2469 | 2026-12-10 |
| 32 | POS Dashboard (Overview Value per payment method, Cash tab Payment Methods) shows Credit Card as one method, not split by card type; the Cash Register note still reads 'Visa, Mada and other electronic payments are excluded from physical cash balance.' | Unknown | Seen on 1.2.584 (screenshots CC_ui_08, CC_ui_09) | Business answer: should the dashboard split Credit Card by type (Task 2522 covers reports only) and should the note say Credit Card | 214, 2469 | 2026-12-10 |

## 6. Diagrams
Simple data flow diagrams (Mermaid) for verified flows only, one per flow, numbered to match section 4.
### Flow 1 and 2
```mermaid
flowchart LR
  WD[SalWorkingDay] --> INV[SalInvoice]
  INV --> II[SalInvoiceItem] --> IT[InvItem]
  RI[SalInvoiceReceiptInvoice] --> INV
  RI --> RC[SalInvoiceReceipt] --> RP[SalInvoiceReceiptPayment] --> PM[GenLkpPaymentMethod]
  RET[SalReturn] -. InvoiceID, no FK .-> INV
  ST[InvStoreTransaction] --> IT
  ST --> STO[InvStore]
  SI[InvStoreItem] --> STO
```

### Flow 3 and 4
```mermaid
flowchart LR
  PS[MAC1 Payment screen] --> RP[SalInvoiceReceiptPayment PaymentInfoJson]
  RP --> PM[GenLkpPaymentMethod 2 Credit Card, 3, 4, 6 to 9]
  RP -. JSON CreditCardTypeID, no FK .-> CT[FinCreditCardType Portal Credit Card Type List]
  RP --> RC[SalInvoiceReceipt] --> RI[SalInvoiceReceiptInvoice] --> INV[SalInvoice]
  RET[SalReturn] -. InvoiceID, no FK .-> INV
  RRR[SalReturnReceiptReturn] --> RET
  RRR --> RR[SalReturnReceipt] --> RRP[SalReturnReceiptPayment Cash ID 1]
```

## 7. Change log

| Date | Story | Change |
|---|---|---|
| 2026-11-20 | n/a | Knowledge base created. |
| 2026-11-20 | 214 | Reviewed US-214 SQL file against FK metadata (KB1) and record checks (KB2 to KB5). 9 relationships and 2 flows Verified (FK or full record match plus a query matched to the UI); 10 items unconfirmed. |
| 2026-11-22 | n/a | Added unconfirmed item 11: local Sync payload format. |
| 2026-11-22 | n/a | Item 11 updated after the live capture: partial payload on a note-only edit. |
| 2026-11-24 | 214 | Run 80 closed. Added unconfirmed items 12 (SalWorkOrderInvoice), 13 (SalReturnReceiptReturn) and 14 (branch store rule). Kept in section 5 because FK metadata or a business answer is still missing. |
| 2026-11-26 | 1718 | Story started. Added unconfirmed items 17 to 20 (VIS item match, VIN flow storage, History source, usage counter). |
| 2026-11-30 | 1718 | Run 1 DB checks: items 17 and 19 raised to Partially Verified; added items 21 (fitment refs) and 22 (sale cost from item batch). |
| 2026-12-07 | 432 | Story started. Mapping added 7 entries to section 5 (Close Day columns, cash counted, drawer log, Keep, setting levels, open-day CloseDate, duplicate day numbers). |
| 2026-12-08 | 2469 | Runs 85 and 86 (build 1.2.577): re-verified rows 2, 6 and 7; added row 12 (manual payment methods, PaymentInfoJson) and row 13 (refund path, moved from section 5 item 13 after the FK check); added flows 3 and 4 with a diagram; item 10 raised to Partially Verified; added item 30 (PaymentInfoJson keys). |
| 2026-12-10 | 2469 | Scope change (story rev 14 and 15): Visa, Mada and Master replaced by Credit Card with card types from the Portal (FinCreditCardType). Build 1.2.584: row 2 and 12 updated for the new IDs; added row 14 (Credit Card type via PaymentInfoJson.CreditCardTypeID); flow 3 and the diagram updated; item 30 keys extended; added items 31 (data migration) and 32 (dashboard shows Credit Card as one method). |
