# All Queries Index

Database: `MacOne_255b989cce714d828b70d1f9e4367412` on `qadb.minerets.com,55009` (QA, ReadUser). Status: W = written, E = executed, V = result verified against the UI.

## US-214 POS Dashboard ([file](Database-Queries/US-214-POS-Dashboard.sql))

| # | Query purpose | Tables | Operation | Verifies | Status | Added |
|---|---|---|---|---|---|---|
| 1 | Daily Sales, Net, VAT, Invoices today | SalInvoice, SalReturn | SELECT | TC-005, 013, 034, 043, 077 | W E V (TC-005, Run 73 and 74) | 2026-11-20 |
| 2 | Yesterday sales | SalInvoice | SELECT | TC-008, 039, 078 | W E | 2026-11-20 |
| 3 | Payment methods received and refunded today | SalInvoiceReceiptPayment, SalInvoiceReceipt, SalReturnReceiptPayment, SalReturnReceipt, GenLkpPaymentMethod | SELECT | TC-022, 027, 074 | W E V (Run 74) | 2026-11-20 |
| 4 | Working day and opening cash | SalWorkingDay, SalInvoice | SELECT | TC-021, 022, 061 | W E V (Run 74) | 2026-11-20 |
| 5 | Sales MTD | SalInvoice, SalReturn | SELECT | TC-038, 042, 045 | W E | 2026-11-20 |
| 6 | Cash tab MTD, cash vs electronic | SalInvoiceReceiptPayment, SalReturnReceiptPayment, GenLkpPaymentMethod | SELECT | TC-058, 059 | W E | 2026-11-20 |
| 7 | Work Orders by status, today and MTD | SalWorkOrder, GenLkpDocumentStatus | SELECT | TC-017, 018, 052, 053, 054 | W E | 2026-11-20 |
| 8 | Top Selling today | SalInvoiceItem, SalInvoice, InvItem | SELECT | TC-025, 026, 073 | W E V (Run 74) | 2026-11-20 |
| 9 | COGS today per invoice | SalInvoiceItemCost, SalInvoice | SELECT | TC-031 | W E | 2026-11-20 |
| 10 | Negative and positive inventory counts | InvStoreTransaction, InvItem, InvItemBranch, GenLkpDocumentStatus | SELECT | TC-019, 020, 064, 072 | W E | 2026-11-20 |
| 11 | Tire item stock vs min and max | InvStoreTransaction, InvItem, InvStore, InvStoreItem | SELECT | TC-063, 065, 066 | W E | 2026-11-20 |
| 12 | Inventory Value (qty x cost) | InvStoreTransaction, InvItem, InvStore, InvItemBranch | SELECT | TC-029, 062 | W E | 2026-11-20 |
| 13 | Today's stock movements | InvStoreTransaction, InvItem, InvStore | SELECT | TC-029, 035 | W E | 2026-11-20 |
| 14 | Air Filter 041 balance before and after purchase | InvStoreTransaction, InvItem, InvStore | SELECT | TC-029 | W E | 2026-11-20 |
| 15 | Air Filter 041 units and price | InvItem, InvItemUnit, SalPriceListItem | SELECT | TC-029 | W E | 2026-11-20 |
| 16 | Stock chain 1: Stock In/Out to source document | InvStockIn, InvStockOut, InvStockInItem, InvStockOutItem, InvStoreTransaction, SalInvoice, SalReturn, SalWorkOrder, ProInvoice, InvStore | SELECT | Stock links after each transaction | W E | 2026-11-20 |
| 17 | Stock chain 2: day's store transactions with item type | InvStoreTransaction, GenLkpDocumentType, InvItem, InvLkpItemType, InvStore | SELECT | Services do not move stock | W E | 2026-11-20 |
| 18 | Stock chain 3: service items holding stock | InvStoreTransaction, InvItem, InvItemService, InvStore | SELECT | Should return no rows | W E | 2026-11-20 |
| 19 | Stock chain 4: batch cost from purchases | InvItemBatchCost, InvItemBatch, InvItem | SELECT | Batch cost written | W E | 2026-11-20 |
| 20 | Q2 v2: net sales per day, last 4 days (growth) | SalInvoice, SalReturn | SELECT | TC-008, 039, 078 | W E V (Run 74) | 2026-11-20 |
| 21 | Q7 v2: WOs today by status with amount | SalWorkOrder, GenLkpDocumentStatus | SELECT | TC-017, 018, 052-054 | W E V (Run 74) | 2026-11-20 |
| 22 | Q9 v2: COGS per sold line x sales qty | SalInvoiceItemCost, SalInvoiceItem, SalReturnItemCost, SalReturnItem, InvItem | SELECT | TC-031 (understates: sales unit, not base unit) | W E | 2026-11-20 |
| 23 | Q9b: COGS from store transactions (base qty x cost) | InvStoreTransaction, GenLkpDocumentType, InvItem | SELECT | TC-031, 032: 792.00 matches dashboard | W E V (Run 74) | 2026-11-20 |
| 24 | Q10 v2: stock classification incl. store items without movement | InvStoreTransaction, InvStoreItem, InvItem, InvItemBranch, GenLkpDocumentStatus | SELECT | TC-019, 020, 064, 072 (does not match UI, see TC-019) | W E | 2026-11-20 |
| 25 | Helper: columns of cost and store item tables | INFORMATION_SCHEMA.COLUMNS | SELECT | Schema check | W E | 2026-11-20 |
| 26 | Q11: today's invoices with paid and returned amounts | SalInvoice, SalInvoiceReceiptPayment, SalInvoiceReceiptInvoice, SalReturn | SELECT | TC-011, 014, 015, 016, 048, 049 | W E V (Run 74) | 2026-11-20 |
| 27 | Q12: today's returns with original invoice | SalReturn, SalInvoice | SELECT | TC-012, 016, 046, 048 | W E V (Run 74) | 2026-11-20 |
| 28 | Q13: Inventory Value per store (qty x cost) | InvStoreTransaction, InvItem, InvStore, InvItemBranch, GenLkpDocumentStatus | SELECT | TC-029, 062: 659,992.41 vs screen 78,689.00 (MISMATCH) | W E V | 2026-11-20 |
| 29 | Q14: WOs today, distinct customers, per status | SalWorkOrder, GenLkpDocumentStatus | SELECT | TC-053, 054, 055 | W E V (Run 74) | 2026-11-20 |
| 30 | Q15: inventory grid values for sample items | InvStoreTransaction, InvItem, InvStore, InvStoreItem | SELECT | TC-063, 065 | W E V (Run 74) | 2026-11-20 |
| 31 | KB1: foreign keys of all US-214 tables | sys.foreign_keys, sys.foreign_key_columns, sys.columns | SELECT | Relationship KB (metadata) | W E V | 2026-11-20 |
| 32 | KB2 (R1): SalReturn.InvoiceID resolves to SalInvoice | SalReturn, SalInvoice | SELECT | 38 of 38 resolve, no FK | W E V | 2026-11-20 |
| 33 | KB3 (R2): Stock In/Out RefDocumentID by ref type | InvStockIn, InvStockOut, GenLkpDocumentType, SalInvoice, SalReturn, SalWorkOrder, ProInvoice | SELECT | Ref targets per document type | W E | 2026-11-20 |
| 34 | KB4 (R3): InvStoreTransaction.DocumentID by document type | InvStoreTransaction, GenLkpDocumentType, SalInvoice, SalReturn, ProInvoice, InvStockIn, InvStockOut | SELECT | Sales Return rows point to SalInvoice ID | W E | 2026-11-20 |
| 35 | KB5 (R4): invoice receipts linked to invoices | SalInvoiceReceipt, SalInvoiceReceiptInvoice | SELECT | 346 of 346 linked | W E V | 2026-11-20 |
| 36 | Section F Q4: confirmed invoices and returns per day 16/11 to 21/11 with first and last time (all branches) | SalInvoice, SalReturn | SELECT | TC-078 boundary documents | W E | 2026-11-21 |
| 37 | Section F Q5: branch Alshellah documents 17/11 to 20/11 with exact time | SalInvoice, SalReturn | SELECT | TC-041, 078: INV-121 22:48:48, INV-122 08:51:57, INV-129 15:38:22 | W E V (Run 75) | 2026-11-21 |
| 38 | Section F Q6: branch totals of the custom range 18/11 to 19/11 | SalInvoice, SalReturn | SELECT | TC-041, 078: 7 invoices, 2 refunds, 1,507.59 = Sales tab | W E V (Run 75) | 2026-11-21 |
| 39 | Section E Q1: opening cash 21/11, close 20/11 and linked cash deposit | SalWorkingDay, SalBankDepositWorkingDay, SalBankDeposit | SELECT | TC-075 | W E | 2026-11-21 |
| 40 | Section E Q2: WO-182 carried to the next day and its invoice INV-137 | SalWorkOrder, SalWorkingDay, SalInvoice | SELECT | TC-071, 067 | W E | 2026-11-21 |
| 41 | Section E Q3: net sales 20/11 vs 21/11 for growth | SalInvoice, SalReturn | SELECT | TC-067: -95.6% as on the Overview | W E V | 2026-11-21 |
| 42 | G1: company name column | INFORMATION_SCHEMA.COLUMNS | SELECT | Supporting check | W E | 2026-11-21 |
| 43 | G2: find Demo Company database | sys.databases, GenCompany, SalInvoice, SalReturn | SELECT | TC-010, 033 | W E (not found among readable databases) | 2026-11-21 |
| 44 | G3: Demo Company zero sales | GenCompany, SalInvoice, SalReturn | SELECT | TC-010, 033 | W E V (Run 77, 22/11 13:35; earlier Msg 916 and 229) | 2026-11-21 |
| 45 | G4: ReadUser SELECT permission in Demo Company | 11 dashboard tables (HAS_PERMS_BY_NAME) | SELECT | TC-010, 033 | W E V (1 on all 11 at 13:34; 0 at 13:12 and 13:29) | 2026-11-22 |
| 46 | G5: Demo Company setup readiness | sys.tables, sys.partitions | SELECT | TC-009, 082 | W E (no items, stores, payment methods, numbering) | 2026-11-22 |
| 47 | G6: refunds-only days | SalReturn, SalInvoice | SELECT | TC-082 | W E (0 rows) | 2026-11-22 |
| 48 | G7: sales yesterday and today per branch | GenBranch, SalInvoice, SalReturn, GenBranchPaymentMethod, GenTerminal | SELECT | TC-009 | W E (branch 35B06942 qualifies) | 2026-11-22 |
| 49 | G8: candidate branch, terminal, invoices | GenBranch, GenTerminal, SalInvoice | SELECT | TC-009 | W E (50.00 today, no UI yet) | 2026-11-22 |
| 50 | G9: credit limit columns | INFORMATION_SCHEMA.COLUMNS | SELECT | TC-006 | W E | 2026-11-22 |
| 51 | G10: credit customers | SalCustomer, SalCustomerContract | SELECT | TC-006 | W E (one customer, limit 3.00; credit customers not supported at present, per QA lead 22/11) | 2026-11-22 |
| 52 | G11: identity and zero data of the company open in MAC1 | GenCompany, GenBranch, GenTerminal, InvItem, SalInvoice, SalReturn, SalWorkOrder, SalWorkingDay, payments | SELECT | TC-009, 045, 047, 073, 083, 085 | W E V (IDs match MAC1, all transactions 0, Run 78) | 2026-11-22 |
| 53 | G12: New Sales, payment and stock chain of one sale | SalInvoice, SalReturn, SalInvoiceReceiptPayment, InvStockOut(Item), InvStoreTransaction | SELECT | TC-009, 032 | W E V (Run 79, all match) | 2026-11-22 |
| 54 | H1: sales and returns per period (Run 80) | SalInvoice, SalReturn | SELECT | TC-005, 008, 013, 034, 037, 038, 039, 042, 043, 045, 077 | W E V (Run 80) | 2026-11-22 |
| 55 | H2: Work Orders, payments and open day (Run 80) | SalWorkOrder, SalInvoiceReceiptPayment, SalReturnReceiptPayment, SalWorkingDay | SELECT | TC-017, 021, 023, 053, 054, 058, 061, 071 | W E V (Run 80) | 2026-11-22 |
| 56 | H3: invoices against receipts per month (Run 80) | SalInvoice, SalInvoiceReceiptPayment, SalReturnReceiptPayment | SELECT | TC-059, 086 | W E V (Run 80) | 2026-11-22 |
| 57 | H4: WO of a range, empty day, top selling, COGS (Run 80) | SalWorkOrder, SalInvoice, SalReturn, SalInvoiceItem, InvStoreTransaction | SELECT | TC-026, 031, 032, 045, 047, 055, 083 | W E V (Run 80) | 2026-11-22 |
| 58 | H5: metadata of working day, financial year, adjustment, item (Run 80) | INFORMATION_SCHEMA.COLUMNS, sys.foreign_key_columns | SELECT | TC-021, 029, 038, 087 | W E (Run 80) | 2026-11-22 |
| 59 | H6: day number and opener, fiscal start, inactive item columns (Run 80) | sys.tables, sys.columns, sys.foreign_key_columns | SELECT | TC-021, 038, 087 | W E (Run 80) | 2026-11-22 |
| 60 | H7: name columns of system user and fiscal month (Run 80) | INFORMATION_SCHEMA.COLUMNS | SELECT | TC-021, 038 | W E (Run 80) | 2026-11-22 |
| 61 | H8: open day and opener, financial year start, empty-day receipts (Run 80) | SalWorkingDay, SecSystemUser, GenCompany, GenLkpCompanyFiscalMonth, SalInvoiceReceipt, SalReturnReceipt | SELECT | TC-021, 038, 085 | W E V (Run 80) | 2026-11-22 |
| 62 | H9: opener full name, raw fiscal month (Run 80) | SalWorkingDay, SecSystemUser, GenCompany | SELECT | TC-021, 038 | W E V (Run 80) | 2026-11-22 |
| 63 | H10: inventory snapshot before test transactions (Run 80) | InvStoreTransaction, InvStoreItem, InvItem, InvItemBranch, GenLkpDocumentStatus | SELECT | TC-019, 020, 029, 062, 063, 064, 072 | W E (Run 80) | 2026-11-22 |
| 64 | H11: INV-140 totals, lines, payments and stock chain (Run 80) | SalInvoice, SalInvoiceItem, SalInvoiceReceiptInvoice, SalInvoiceReceiptPayment, InvStockOut, InvStockOutItem, InvStoreTransaction | SELECT | TC-005, 025, 027, 031, 068, 074, 079 | W E V (Run 80) | 2026-11-22 |
| 65 | H12: INV-141 totals, line, payment and stock chain (Run 80) | SalInvoice, SalInvoiceItem, SalInvoiceReceiptInvoice, SalInvoiceReceiptPayment, InvStockOut, InvStockOutItem, InvStoreTransaction | SELECT | TC-022, 023, 046, 074, 076 | W E V (Run 80) | 2026-11-22 |
| 66 | H13: day totals after RTN-20, money per method, return stock chain, COGS (Run 80) | SalInvoice, SalReturn, SalInvoiceReceiptPayment, SalReturnReceiptPayment, InvStockIn, InvStockInItem, InvStoreTransaction | SELECT | TC-005, 012, 016, 022, 027, 031, 034, 046, 068, 069, 074, 076, 077 | W E V (Run 80) | 2026-11-22 |
| 67 | H14: documents of the day with lines, qty, methods, stock (Run 80) | SalInvoice, SalReturn, SalInvoiceItem, SalInvoiceReceiptInvoice, SalInvoiceReceiptPayment, InvStoreTransaction | SELECT | TC-068, 079 | W E V (Run 80) | 2026-11-22 |
| 68 | H15: Work Orders of the day for the export comparison (Run 80) | SalWorkOrder, GenLkpDocumentStatus | SELECT | TC-051, 057, 081 | W E V (Run 80) | 2026-11-22 |
| 69 | H16: searched items and quantity per store (Run 80) | InvStoreTransaction, InvItem, InvStore | SELECT | TC-066 | W E V (Run 80) | 2026-11-22 |
| 70 | H17: foreign keys of Work Order for customer, vehicle, bay, technician (Run 80) | sys.foreign_key_columns, sys.tables, sys.columns | SELECT | TC-056 | W E (Run 80) | 2026-11-22 |
| 71 | H18: WO info row values and VIN (Run 80) | SalWorkOrder, SalCustomer, AutVehicle, AutBay, SecSystemUser, GenLkpDocumentStatus | SELECT | TC-056 | W E V (Run 80) | 2026-11-22 |
| 72 | H19: Inventory grid values, min and max (Run 80) | InvItem, InvStore, InvStoreItem, InvStoreTransaction | SELECT | TC-065 | W E V (Run 80) | 2026-11-22 |
| 73 | H20: WO-193 completed, invoice, counts, stock (Run 80) | SalWorkOrder, SalInvoice, SalInvoiceReceiptInvoice, SalInvoiceReceiptPayment, InvStoreTransaction | SELECT | TC-084 | W E V (Run 80) | 2026-11-22 |
| 74 | H21: purchase invoice and return columns (Run 80) | INFORMATION_SCHEMA.COLUMNS | SELECT | TC-035, 036 | W E (Run 80) | 2026-11-22 |
| 75 | H22: Input VAT, Net VAT Payable, purchase stock chain (Run 80) | ProInvoice, ProReturn, SalInvoice, SalReturn, InvStockIn, InvStockInItem, InvStoreTransaction | SELECT | TC-035, 036 | W E V (Run 80) | 2026-11-22 |
| 76 | H23: packing size of the purchased item (Run 80) | InvItem, InvItemUnit | SELECT | TC-035 | W E V (Run 80) | 2026-11-22 |
| 77 | H24: purchase return, Input VAT after it, stock out (Run 80) | ProReturn, ProInvoice, InvStockOut, InvStockOutItem, InvStoreTransaction | SELECT | TC-035 | W E V (Run 80) | 2026-11-22 |
| 78 | H25: Stock Out headers of the purchase return (Run 80) | InvStockOut, InvStockOutItem | SELECT | TC-035 | W E V (Run 80) | 2026-11-22 |
| 79 | H26: branch payment methods, inactive item, other branches, users (Run 80) | GenBranchPaymentMethod, GenLkpPaymentMethod, InvItem, InvStoreTransaction, SalInvoice, SalReturn, SalWorkOrder, SecSystemUser | SELECT | TC-003, 004, 028, 087 | W E V (Run 80) | 2026-11-22 |
| 80 | H27: cancelled payment not saved, payments per method (Run 80) | SalInvoice, SalInvoiceReceiptPayment, SalReturnReceiptPayment, GenLkpPaymentMethod, InvStoreTransaction | SELECT | TC-028 | W E V (Run 80) | 2026-11-22 |
| 81 | H28: existing adjustment numbers before Submit (Run 80) | InvStockAdjustment | SELECT | TC-063 | W E (Run 80) | 2026-11-22 |
| 82 | H29: baseline of old TO_11000005 and Tire balance (Run 80) | InvStoreTransaction, InvStockIn, InvStockOut, InvItem | SELECT | TC-063 | W E (Run 80) | 2026-11-22 |
| 83 | H30: T9 chain, duplicate adjustment number (Run 80) | InvStockAdjustment, InvStockIn, InvStockInItem, InvStoreTransaction, InvItem | SELECT | TC-063, 030 | W E V (Run 80) | 2026-11-22 |
| 84 | H31: 23/11 before any sale, yesterday sales, working days, WO-189 (Run 80) | SalInvoice, SalReturn, SalWorkOrder, SalWorkingDay, GenLkpDocumentStatus | SELECT | TC-067, 033, 073, 071 | W E V (Run 80) | 2026-11-23 |
| 85 | H32: RTN-21 refund-only day, cash, stock chain (Run 80) | SalReturn, SalReturnReceipt(Payment), SalInvoice, SalWorkingDay, InvStockIn(Item), InvStoreTransaction | SELECT | TC-082, 075, 069 | W E V (Run 80) | 2026-11-23 |
| 86 | H33: invoices and returns 22-23/11 by document date, discounts, refund methods (Run 80) | SalInvoice, SalReturn, SalInvoiceReceiptPayment, SalInvoiceReceiptInvoice, SalReturnReceipt(Payment), GenLkpPaymentMethod | SELECT | TC-046, 069, 079 | W E, failed (replaced by H34) | 2026-11-23 |
| 87 | H34: H33 corrected (refund receipt ID cast) (Run 80) | SalInvoice, SalReturn, SalInvoiceReceiptPayment, SalInvoiceReceiptInvoice, SalReturnReceipt(Payment), GenLkpPaymentMethod | SELECT | TC-046, 069, 079 | W E V (Run 80) | 2026-11-23 |
| 88 | H35: Work Orders of 23/11 and WO-189 dates after completion (Run 80) | SalWorkOrder, GenLkpDocumentStatus, SalWorkingDay, SalInvoice | SELECT | TC-071 | W E, failed (replaced by H36) | 2026-11-23 |
| 89 | H36: Work Orders of 23/11 and WO-189 dates after completion (Run 80) | SalWorkOrder, GenLkpDocumentStatus, SalWorkingDay | SELECT | TC-071 | W E V (Run 80) | 2026-11-23 |
| 90 | H37: November documents in the first or last hour of a day (Run 80) | SalInvoice, SalReturn | SELECT | TC-078 | W E (Run 80) | 2026-11-23 |
| 91 | H38: Sales range counts 14/11 and 14-20/11 with boundary documents (Run 80) | SalInvoice, SalReturn | SELECT | TC-078 | W E V (Run 80) | 2026-11-23 |
| 92 | H39: Close Day 23/11 and cash deposit TO_11000005 (Run 80) | SalWorkingDay, SalBankDepositWorkingDay, SalBankDeposit, GenLkpDocumentStatus | SELECT | TC-075 | W E V (Run 80) | 2026-11-23 |
| 93 | H40: Demo Company documents and totals of 23-24/11 (Run 80) | SalInvoice, SalReturn, SalWorkOrder | SELECT | TC-010 | W E V (Run 80, Demo) | 2026-11-24 |
| 94 | H41: Demo Company new sale of 24/11 with WO, receipt and stock chain (Run 80) | SalInvoice, SalWorkOrderInvoice, SalWorkOrder, SalInvoiceReceiptPayment, InvStockOut, InvStoreTransaction | SELECT | TC-009 | W E V (Run 80, Demo) | 2026-11-24 |
| 95 | H42: Inventory counts per category and per branch store, Bug 2286 retest (build 1.2.504) | InvStoreBranch, InvItem, InvItemBranch, InvStoreTransaction, InvStoreItem, InvStore | SELECT | TC-019 | W E V (retest) | 2026-11-24 |
| 96 | J1-J12: Executive Summary, each table behind each line on its own (branch, working day, invoices, returns, document types, store movements, branch stores, stores, items, purchase invoices, purchase return lookup) | GenBranch, SalWorkingDay, SalInvoice, SalReturn, GenLkpDocumentType, InvStoreTransaction, InvStoreBranch, InvStore, InvItem, ProInvoice, sys.tables | SELECT | TC-029 to 036, 077 | W | 2026-11-24 |
| 97 | K1-K7: Executive Summary, one query per calculation (sales, net sales and Output VAT per document and totals, COGS line by line, Gross Profit and Margin, Input VAT columns, Inventory Value candidate) | SalInvoice, SalReturn, InvStoreTransaction, InvItem, InvStore, GenLkpDocumentType, InvStoreBranch, INFORMATION_SCHEMA | SELECT | TC-029 to 036, 077 | W | 2026-11-24 |
| 98 | L1: Post-QA Quick Validation, invoices, returns and Work Orders of 25/11 (build 1.2.508) | SalInvoice, SalReturn, SalWorkOrder, GenLkpDocumentStatus | SELECT | Post-QA happy path | W E V | 2026-11-25 |
| 99 | L2: Post-QA Quick Validation, inventory categories per branch store (H42 rules) after Bug 2286 closed | InvStoreBranch, InvItem, InvItemBranch, InvStoreTransaction, InvStoreItem, InvStore | SELECT | Post-QA happy path | W E V (mismatch) | 2026-11-25 |
| 100 | L3: Bug 2294 retest, WO-TO_11000197 date and its invoice after completion | SalWorkOrder, GenLkpDocumentStatus, SalWorkOrderInvoice, SalInvoice | SELECT | Bug 2294 | W E V | 2026-11-25 |
| 101 | L4, L4b: per branch store, item rows with stock movements split by store setup (InvStoreItem) and quantity sign (L4 failed Msg 144, L4b corrected) | InvStoreTransaction, InvStoreBranch, InvStoreItem, InvStore | SELECT | Post-QA Inventory | W E V (L4b) | 2026-11-25 |
| 102 | L5, L5b: Expected Cash Balance 16,737.80 on day TO_11000037 (opening 500, no sales): branch cash totals and cash in and out per working day | SalWorkingDay, SalInvoiceReceipt, SalInvoiceReceiptPayment, SalReturnReceipt, SalReturnReceiptPayment, GenLkpPaymentMethod, SalBankDepositWorkingDay | SELECT | Expected Cash check | W E | 2026-11-26 |

## US-497 WO Item Details ([file](Database-Queries/US-497-WO-Item-Details.sql))

| # | Query purpose | Tables | Operation | Verifies | Status | Added |
|---|---|---|---|---|---|---|
| A1 | Quantity of Tire - Item and Sticker Item per store of the branch | InvStoreTransaction, InvItem, InvStore, InvStoreBranch | SELECT | TC-ITD-008, draft e-20261227-005 | W E V | 2026-12-27 |
| A2 | In and out per store and document type | InvStoreTransaction, InvItem, InvStore, InvStoreBranch, GenLkpDocumentType | SELECT | TC-ITD-008 | W E V | 2026-12-27 |
| A3 | Store set for Work Orders (Document Type Warehouses) | GenBranchDocumentTypeDefaultWarehouse, GenLkpDocumentType, InvStore | SELECT | TC-ITD-008 | W E | 2026-12-27 |
| A4 | Open Work Orders that hold the two items | SalWorkOrderItem, SalWorkOrder, InvItem, GenLkpDocumentStatus | SELECT | TC-ITD-008 | W E | 2026-12-27 |
| A5 | Parameters of InvItemStockGet | sys.objects, sys.parameters | SELECT | TC-ITD-008 | W (no right with ReadUser) | 2026-12-27 |
| B1 | Movements, pieces in open Work Orders and available quantity per store | InvStoreTransaction, InvItem, InvStore, InvStoreBranch, SalWorkOrderItem, SalWorkOrder | SELECT | Bug 3345 retest, TC-ITD-008 | W E V | 2026-12-28 |
| B2 | Status, invoice and stock movements of WO 569, 570 and 571 | SalWorkOrder, SalWorkOrderItem, SalWorkOrderInvoice, SalInvoice, InvStoreTransaction, InvItem, GenLkpDocumentStatus | SELECT | Bug 3345 retest, TC-ITD-008 | W E V | 2026-12-28 |

## US-1718 Vehicle Advisory (VIS) in Work Order ([file](Database-Queries/US-1718-Vehicle-Advisory-VIS.sql))

| # | Query purpose | Tables | Operation | Verifies | Status | Added |
|---|---|---|---|---|---|---|
| A1 | Find VIS, fitment, compatibility, OEM, usage, interval objects | INFORMATION_SCHEMA.TABLES, COLUMNS | SELECT | Mapping | W | 2026-11-26 |
| A2 | Vehicle table columns (VIN, Make, Model, Year) | INFORMATION_SCHEMA.COLUMNS (Aut%) | SELECT | Mapping | W | 2026-11-26 |
| A3 | FKs of vehicle and Work Order tables | sys.foreign_keys, sys.foreign_key_columns | SELECT | Mapping | W | 2026-11-26 |
| A4 | Item and service columns for matching and intervals | INFORMATION_SCHEMA.COLUMNS (InvItem, InvItemService, InvLkpItemType) | SELECT | Mapping | W | 2026-11-26 |
| B1 | My QA vehicles 5281DRB, 5282GZT | AutVehicle | SELECT | Test data | W | 2026-11-26 |
| B2 | Work Order history of my QA vehicles | SalWorkOrder, AutVehicle | SELECT | History tab baseline | W | 2026-11-26 |
| C1 | VIS vehicle 1111BBB | AutVehicle | SELECT | TC-VIS-003 | W E V | 2026-11-30 |
| C2 | VIS items by code (1520865F0E, 8847) | InvItem | SELECT | TC-VIS-012, 021, 030 | W E V | 2026-11-30 |
| C3 | Item count before and after VIS | InvItem | SELECT | TC-VIS-021 | W E V | 2026-11-30 |
| C4 | Work Orders of 1111BBB today with lines | SalWorkOrder, SalWorkOrderItem, AutVehicle | SELECT | TC-VIS-014, 023, 049 | W E V | 2026-11-30 |
| C5 | Invoice of TO_11000248 with lines and cost | SalWorkOrderInvoice, SalInvoice, SalInvoiceItem, SalInvoiceItemCost | SELECT | TC-VIS-049 | W E V | 2026-11-30 |
| C6 | Store movements and running qty of Battery 70Ah | InvStoreTransaction, InvItem | SELECT | TC-VIS-049 | W E V | 2026-11-30 |
| C7 | Batch cost of Battery 70Ah | InvItemBatch, InvItemBatchCost | SELECT | TC-VIS-049 | W E V | 2026-11-30 |
| C1b | Make and Model names of 1111BBB | AutVehicle, AutVehicleMake, AutVehicleModel | SELECT | TC-VIS-003 | W E V | 2026-11-30 |
| C8 | Work Orders of 1111BBB newest first | SalWorkOrder, AutVehicle | SELECT | TC-VIS-050 | W E V | 2026-11-30 |

## US-432 Closing Day ([file](Database-Queries/US-432-Closing-Day.sql))

| # | Query purpose | Tables | Operation | Verifies | Status | Added |
|---|---|---|---|---|---|---|
| A1 | Columns of working day, cash counted, drawer log, deposit and denomination tables | INFORMATION_SCHEMA | SELECT | Mapping | W E | 2026-12-07 |
| A2 | Columns with Shifted or WorkingDay (Keep feature) | INFORMATION_SCHEMA | SELECT | Mapping | W E | 2026-12-07 |
| A3 | FKs around SalWorkingDay and SalCashDrawerLog | sys.foreign_keys | SELECT | Mapping | W E | 2026-12-07 |
| A4 | EOD settings and options | GenLkpSetting, GenLkpSettingOption | SELECT | Settings | W E | 2026-12-07 |
| A5 | Story permissions | SecLkpSystemPermission | SELECT | Permissions | W E | 2026-12-07 |
| A6 | Cash drawer reasons | SalLkpCashDrawerReason | SELECT | Section 7 | W E | 2026-12-07 |
| A7 | Tables holding setting values per level | INFORMATION_SCHEMA | SELECT | Settings | W E | 2026-12-07 |
| A8 | Company currency denominations | GenCompanyCurrencyDenomination, GenLkpCurrencyDenomination | SELECT | Cash calculator | W E (0 rows) | 2026-12-07 |
| A9 | Open working days per branch with document counts | SalWorkingDay, GenBranch, SalInvoice, SalWorkOrder, SalReturn | SELECT | Open days list | W E | 2026-12-07 |
| A10 | EOD setting values at company and branch level | GenSettingValueCompany, GenSettingValueBranch, GenLkpSetting, GenBranch | SELECT | Settings | W E | 2026-12-07 |
| B1 | Oldest open day state after leaving the screen | SalWorkingDay, SalWorkingDayCashCounted, SalCashDrawerLog, GenBranch | SELECT | TC-CD-051 | W E V | 2026-12-07 |
| B2 | Payments per method of a working day | SalInvoiceReceiptPayment, SalInvoiceReceipt, SalInvoiceReceiptInvoice, SalInvoice, SalWorkingDay, GenLkpPaymentMethod | SELECT | TC-CD-026, 033 | W E (Cash 528 vs screen 628) | 2026-12-07 |
| B3 | Opening user of open days 17 to 19 Nov | SalWorkingDay, SecSystemUser, GenBranch | SELECT | TC-CD-009 | W E V | 2026-12-07 |
| B4 | Opening amounts of a working day | SalWorkingDay | SELECT | TC-CD-033 | W E | 2026-12-07 |
| B5 | Cash per open day with running total vs Expected Cash Balance | SalWorkingDay, SalInvoiceReceiptPayment, SalInvoiceReceiptInvoice, SalInvoice, SalReturnReceiptPayment, SalReturnReceiptReturn, SalReturn, SalBankDepositWorkingDay, GenLkpPaymentMethod, GenBranch | SELECT | TC-CD-032, 047 to 049 | W E (16,171.16 vs 18,625.05) | 2026-12-07 |
| C1 | Columns of SalWorkingDayLog and SalWorkingDayPaymentCounted (432 AC rev 127) | INFORMATION_SCHEMA | SELECT | Story review | W E (log table exists, payment counted table missing) | 2026-12-22 |
| C2 | FKs of the new tables | sys.foreign_keys | SELECT | Story review | W E V (metadata) | 2026-12-22 |
| C3 | Open Day and Close Day settings with company and Alshellah values | GenLkpSetting, GenLkpSettingOption, GenSettingValueCompany, GenSettingValueBranch, GenBranch | SELECT | TC-CD-074 to 084, 101, 103 | W E | 2026-12-22 |
| C4 | Permissions of 431 and 432 | SecLkpSystemPermission | SELECT | TC-CD-078, 102 | W E | 2026-12-22 |
| C5 | Alshellah working days with open, close and left amounts and row counts | SalWorkingDay, SalWorkingDayCashCounted, SalCashDrawerLog, GenBranch | SELECT | TC-CD-067 to 086, 093 | W E | 2026-12-22 |
| C6 | Open and close history in SalWorkingDayLog | SalWorkingDayLog, SalWorkingDay, GenBranch, SecSystemUser | SELECT | TC-CD-067 to 069, 086 | W E | 2026-12-22 |
| C7 | Day 2026-11-16 unchanged after the 1.2.610 walkthrough | SalWorkingDay, SalWorkingDayCashCounted, SalCashDrawerLog, SalWorkingDayLog, GenBranch | SELECT | TC-CD-053, 061 | W E V | 2026-12-22 |
| D1 | FKs from the security tables to user and permission | sys.foreign_keys | SELECT | TC-CD-001 mapping | W E | 2026-12-23 |
| D2 | Columns of user, user branch and role permission tables | INFORMATION_SCHEMA | SELECT | TC-CD-001 mapping | W E | 2026-12-23 |
| D3 | Open working days of Alshellah, oldest first, with log row count | SalWorkingDay, SalWorkingDayLog, GenBranch | SELECT | TC-CD-001, 003 | W E (28 open days before TC-CD-003) | 2026-12-23 |
| D4 | Tables with a role column | INFORMATION_SCHEMA | SELECT | TC-CD-001, 002 mapping | W E | 2026-12-23 |
| D5 | Roles that hold CloseWorkingDay | SecLkpSystemPermission, SecSystemRolePagePermission | SELECT | TC-CD-001, 002 | W E | 2026-12-23 |
| D6 | CloseWorkingDay of the QA user and usernot | SecSystemUser, FrmPermissionPolicyRolePermissionPolicyUser, SecSystemRolePagePermission, SecLkpSystemPermission | SELECT | TC-CD-001, 002 | W E V | 2026-12-23 |
| D7 | Users without a CloseWorkingDay row | SecSystemUser, FrmPermissionPolicyRolePermissionPolicyUser, SecSystemRolePagePermission, SecLkpSystemPermission | SELECT | TC-CD-002 | W E | 2026-12-23 |
| D8 | Columns of the role, permission and role permission tables | INFORMATION_SCHEMA | SELECT | TC-CD-002 mapping | W E | 2026-12-23 |
| D9 | Day, Close and View permission rows of Role and M98 | SecSystemUser, FrmPermissionPolicyRolePermissionPolicyUser, SecSystemRolePagePermission, SecLkpSystemPermission | SELECT | TC-CD-002 | W E | 2026-12-23 |
| D10 | Roles of Role, usernot and M98 with IsAdministrative and PermissionPolicy | SecSystemUser, FrmPermissionPolicyRolePermissionPolicyUser, FrmPermissionPolicyRoleBase | SELECT | TC-CD-002 | W E | 2026-12-23 |
| D11 | Close Day permission rows of Branch Manager during Deny and after the restore | FrmPermissionPolicyRoleBase, SecSystemRolePagePermission, SecLkpSystemPermission | SELECT | TC-CD-002 | W E V | 2026-12-23 |
| D12 | User, status and shift columns of SalWorkOrder and SalInvoice | INFORMATION_SCHEMA.COLUMNS | SELECT | Preparation | W E | 2026-12-23 |
| D13 | Pending and completed documents per open day | SalWorkingDay, SalWorkOrder, SalInvoice, SalReturn, GenBranch | SELECT | TC-CD-008, 009, 012, 013 | W E V | 2026-12-23 |
| D14 | Documents of the first open days by type and status | SalWorkingDay, SalWorkOrder, SalInvoice, SalReturn, GenLkpDocumentStatus | SELECT | TC-CD-008 | W E V | 2026-12-23 |
| D15 | Drawer log of 2026-11-16 | SalCashDrawerLog, SalWorkingDay, SecSystemUser | SELECT | TC-CD-062 | W E V | 2026-12-23 |
| D16 | Tables with a WorkingDayID column | system metadata | SELECT | Preparation | W E | 2026-12-23 |
| D17 | Drawer reasons and notes of 2026-11-16 | SalCashDrawerLog, SalCashDrawerLogReason, SalLkpCashDrawerReason | SELECT | TC-CD-062 | W E V | 2026-12-23 |
| D18 | Saved close values of the days closed on 2026-12-23 | SalWorkingDay, SalWorkingDayLog, SalWorkingDayPaymentCounted, SalWorkingDayCashCounted | SELECT | TC-CD-026, 039, 040, 045, 083 | W E V | 2026-12-23 |
| D19 | Counted value per payment method | SalWorkingDayPaymentCounted, SalWorkingDay | SELECT | TC-CD-045 | W E V | 2026-12-23 |
| D20 | Cash refunds around 2026-11-19 with their working day | SalReturn, SalReturnReceiptReturn, SalReturnReceiptPayment, SalWorkingDay | SELECT | TC-CD-008, 032, 043 | W E V | 2026-12-23 |
| D21 | System amount per method against receipts and refunds | SalWorkingDayPaymentCounted, SalInvoiceReceiptPayment, SalReturnReceiptPayment | SELECT | TC-CD-032, 072 | W E V (1 difference, draft e-20261223-004) | 2026-12-23 |
| D22 | Payment methods in system order | GenLkpPaymentMethod | SELECT | TC-CD-025 | W E V | 2026-12-23 |
| D23 | Close values 23/11 to 23/12 against the End of Day report | SalWorkingDay, GenBranch | SELECT | TC-CD-096 | W E V (mismatch, Bug 3086) | 2026-12-23 |
| D24 | Receipts and refunds of 2026-12-01 and 02 | SalInvoice, SalReturn, receipts and payments, SalWorkingDay | SELECT | TC-CD-096 | W E | 2026-12-23 |
| D25 | Paid invoices dated on another day than their working day | SalInvoice, SalInvoiceReceiptPayment, SalWorkingDay | SELECT | TC-CD-096 | W E V | 2026-12-23 |
| D26 | Cash deposits with their working days | SalBankDeposit, SalBankDepositWorkingDay, SalWorkingDay | SELECT | TC-CD-091 | W E V | 2026-12-23 |
| D27 | Pending Work Orders on open days | SalWorkOrder, SalWorkOrderItem, SecSystemUser, AutVehicle, SalWorkingDay | SELECT | TC-CD-012, 014 to 024 | W E V | 2026-12-23 |
| D28 | Status, day and shift of the voucher Work Orders | SalWorkOrder, SalWorkingDay, SalWorkOrderInvoice, SalInvoice, GenLkpDocumentStatus | SELECT | TC-CD-014 to 022, 070, 071, 085, 092 | W E V | 2026-12-23 |
| D29 | Work Order items with current quantity | SalWorkOrder, SalWorkOrderItem, InvItem, InvStore, InvStoreTransaction | SELECT | TC-CD-014, 018, 094 | W E V | 2026-12-23 |
| D30 | Invoice of the completed Work Order | SalInvoice, SalWorkingDay, SalInvoiceReceiptInvoice, SalInvoiceReceiptPayment | SELECT | TC-CD-018, 094, 097 | W E V | 2026-12-23 |
| D31 | Stock movements of the branch store on 2026-12-23 | InvStoreTransaction, InvItem, InvStore, SalInvoice | SELECT | TC-CD-014, 018, 094 | W E V | 2026-12-23 |
| D32 | Saved package parts of two Work Orders | SalWorkOrderServicePackageItem, SalWorkOrder, InvItem | SELECT | TC-CD-018, 094 | W E V | 2026-12-23 |
| D33 | Package quantity against part quantities | SalWorkOrderServicePackageItem, SalWorkOrderServicePackageServiceItem, SalWorkOrderItem | SELECT | TC-CD-018, 094 | W E V | 2026-12-23 |
| D34 | New Work Orders of 2026-12-23 with items and package parts | SalWorkOrder, SalWorkOrderItem, AutVehicle, SalWorkOrderServicePackageItem, SalWorkOrderServicePackageServiceItem | SELECT | TC-CD-012, 018, 022, 094 | W E V | 2026-12-23 |
| D35 | Working day of 2026-12-23 and every log row of it | SalWorkingDay, SalWorkingDayLog, SecSystemUser | SELECT | TC-CD-056, 057, 060, 069, 086, 106 to 118 | W E V | 2026-12-23 |
| D36 | Counted rows per payment method of 2026-12-23 | SalWorkingDayPaymentCounted, GenLkpPaymentMethod | SELECT | TC-CD-060, 069, 108, 113 | W E V | 2026-12-23 |
| D37 | Payments and refunds on the working day 2026-12-23 | SalInvoice, SalInvoiceReceiptInvoice, SalInvoiceReceiptPayment, SalReturn, SalReturnReceiptPayment | SELECT | TC-CD-060, 086, 088, 108, 114 | W E V | 2026-12-23 |
| D38 | Returns with the working day they were saved on | SalReturn, SalWorkingDay, SalReturnReceiptReturn, SalReturnReceiptPayment | SELECT | TC-CD-050, 089, 115 | W E V | 2026-12-23 |
| D39 | Columns of the working day tables, and any Numpad column | INFORMATION_SCHEMA.COLUMNS | SELECT | TC-CD-056, 069, 120, 121 | W E V | 2026-12-23 |
| D40 | Kept Work Orders: status, working day and shifted columns | SalWorkOrder, SalWorkingDay, AutVehicle | SELECT | TC-CD-022, 085, 100 | W E V | 2026-12-23 |
| D41 | Drawer log rows of 2026-12-23 with user and reason | SalCashDrawerLog, SalCashDrawerLogReason, SalLkpCashDrawerReason | SELECT | TC-CD-063, 102 | W E V | 2026-12-23 |
| D42 | Saved permissions of the role Branch Manager | PermissionPolicyRoleBase, SecSystemRolePagePermission, SecLkpSystemPermission | SELECT | TC-CD-017, 037, 063, 078, 102 | W E V | 2026-12-23 |
| D43 | Columns that link a page to a permission | INFORMATION_SCHEMA.COLUMNS | SELECT | TC-CD-063 | W E V | 2026-12-23 |
| D44 | Note of the drawer log row written by a reopen | SalCashDrawerLog | SELECT | TC-CD-056, 069 | W E V | 2026-12-23 |
| D45 | Pages on which Open Cash Drawer can be set | SecLkpSystemPagePermission, SecLkpSystemPermission | SELECT | TC-CD-063 | W E V | 2026-12-23 |
| D46 | PIN columns (metadata) | INFORMATION_SCHEMA.COLUMNS | SELECT | TC-CD-023, 059 | W E V | 2026-12-23 |
| D47 | A typed access card code belongs to a user (code not kept in the file) | SecSystemUser | SELECT | TC-CD-023, 059 | W E V | 2026-12-23 |
| D48 | Last 10 working day log rows, newest first | SalWorkingDayLog | SELECT | TC-CD-031, 044, 058, 059 | W E V | 2026-12-23 |
| D49 | Columns of the vehicle table | INFORMATION_SCHEMA.COLUMNS | SELECT | Preparation | W E V | 2026-12-23 |
| D50 | Payments dated 2026-12-23 grouped by working day | SalInvoice, SalWorkingDay, SalInvoiceReceiptPayment | SELECT | TC-CD-046, 097 | W E V | 2026-12-23 |
| D51 | Last Work Orders with vehicle, status, total and invoice | SalWorkOrder, SalWorkOrderInvoice, AutVehicle | SELECT | TC-CD-095 | W E V | 2026-12-23 |
| D52 | Stock in and out per item on 2026-12-23 | InvStoreTransaction, InvItem, InvItemService, InvStore | SELECT | Stock chain check | W E V | 2026-12-23 |
| D53 | Stock rows of service items | InvStoreTransaction, InvItemService | SELECT | Stock chain check | W E V | 2026-12-23 |
| D54 | Last working days with document counts and close values | SalWorkingDay, SalInvoice, SalReturn, SalWorkOrder | SELECT | TC-CD-055 | W E V | 2026-12-23 |
| D55 | QA vehicles with the number of open Work Orders | AutVehicle, SalCustomer, SalWorkOrder | SELECT | Preparation | W E V | 2026-12-23 |
| D56 | Kept Work Orders before and after the next Open Day, with invoice and its working day | SalWorkOrder, SalWorkingDay, SalWorkOrderInvoice, SalInvoice, AutVehicle | SELECT | TC-CD-022, 024, 085 | W E V | 2026-12-24 |
| D57 | Tables with log or event data | sys.tables, sys.partitions | SELECT | TC-CD-084 | W E V | 2026-12-24 |
| D58 | Invoice of the kept Work Order on the new day and stock rows | SalInvoice, SalWorkingDay, SalInvoiceReceiptPayment, InvStoreTransaction | SELECT | TC-CD-024 | W E V | 2026-12-24 |

## US-2469 Manual payment methods ([file](Database-Queries/US-2469-Manual-Payment-Methods.sql))

| # | Query purpose | Tables | Operation | Verifies | Status | Added |
|---|---|---|---|---|---|---|
| Q1 | Payment method lookup, new IDs 6 to 11 (state of 2026-12-08; IDs changed on 2026-12-10, see Q11) | GenLkpPaymentMethod | SELECT | Task 2479 line 1 (methods list) | W E V | 2026-12-08 |
| Q2 | Columns of the payment line table (PaymentInfoJson) | INFORMATION_SCHEMA.COLUMNS | SELECT | Mapping | W E V | 2026-12-08 |
| Q3 | Invoice, receipt and payment lines with method and saved JSON for INV - TO_11000197 to 201 | SalInvoice, SalInvoiceReceiptInvoice, SalInvoiceReceipt, SalInvoiceReceiptPayment, GenLkpPaymentMethod | SELECT | Task 2479 lines A to F (Tabby, Tamara, MISPay, stc Qitaf, Al Rajhi Mokafaa, Tasheel, split payments) | W E V | 2026-12-08 |
| Q4 | Received amount per payment method for the day and branch | SalInvoiceReceiptPayment, SalInvoiceReceipt, GenLkpPaymentMethod | SELECT | Task 2479 line G (POS Dashboard Cash tab, Payment Methods) | W E V | 2026-12-08 |
| Q5 | Compact Q3: totals chain per invoice and payment line (no JSON), for SSMS screenshot | SalInvoice, SalInvoiceReceiptInvoice, SalInvoiceReceipt, SalInvoiceReceiptPayment, GenLkpPaymentMethod | SELECT | Task 2479 lines A to F | W E V | 2026-12-08 |
| Q6 | Saved PaymentInfoJson per payment line of the test invoices | SalInvoice, SalInvoiceReceiptInvoice, SalInvoiceReceiptPayment, GenLkpPaymentMethod | SELECT | Task 2479 line 1 (storage format) | W E V | 2026-12-08 |
| Q7 | PaymentInfoJson split into one row per field (OPENJSON) | SalInvoice, SalInvoiceReceiptInvoice, SalInvoiceReceiptPayment, GenLkpPaymentMethod | SELECT | Task 2479 lines A to F (fields saved per method) | W E V | 2026-12-08 |
| Q8 | Run 86 chain: invoices of 2026-12-08 from 16:00, totals and payment lines | SalInvoice, SalInvoiceReceiptInvoice, SalInvoiceReceipt, SalInvoiceReceiptPayment, GenLkpPaymentMethod | SELECT | TC-PM-012 to 029 (Run 86) | W E V | 2026-12-08 |
| Q9 | Run 86 PaymentInfoJson fields (OPENJSON) | SalInvoice, SalInvoiceReceiptInvoice, SalInvoiceReceiptPayment, GenLkpPaymentMethod | SELECT | TC-PM-012 to 025 (Run 86) | W E V | 2026-12-08 |
| Q10 | Returns of 2026-12-08 with refund method and original method | SalReturn, SalInvoice, SalReturnReceiptReturn, SalReturnReceipt, SalReturnReceiptPayment, GenLkpPaymentMethod | SELECT | TC-PM-029 | W E V | 2026-12-08 |
| Q11 | Payment method lookup after the scope change: 1 Cash, 2 Credit Card, 3 Al Rajhi Mokafaa, 4 Tasheel, 5 Hala, 6 to 9 | GenLkpPaymentMethod | SELECT | TC-PM-004 | W E V | 2026-12-10 |
| Q12 | Card types from the Portal form Credit Card Type List, with status | FinCreditCardType, GenLkpDocumentStatus | SELECT | TC-PM-032, 036 | W E V | 2026-12-10 |
| Q13 | Invoice paid with Credit Card: chain, card type name from PaymentInfoJson.CreditCardTypeID, CardNumber, TransactionNo | SalInvoice, SalInvoiceReceiptInvoice, SalInvoiceReceipt, SalInvoiceReceiptPayment, GenLkpPaymentMethod, FinCreditCardType | SELECT | TC-PM-034, 035 | W E V | 2026-12-10 |
| Q14 | Migration check: Credit Card lines per card type, with new fields and date range | SalInvoiceReceiptPayment, SalInvoiceReceiptInvoice, SalInvoice, FinCreditCardType | SELECT | TC-PM-038 | W E V | 2026-12-10 |
| Q15 | Migration check: Mokafaa and Tasheel lines of 2026-12-08 under IDs 3 and 4 | SalInvoice, SalInvoiceReceiptInvoice, SalInvoiceReceiptPayment, GenLkpPaymentMethod | SELECT | TC-PM-015, 016, 038 | W E V | 2026-12-10 |
| Q16 | Run 88 chain: invoices of 2026-12-10 from 17:00 with method, amount and card type | SalInvoice, SalInvoiceReceiptInvoice, SalInvoiceReceipt, SalInvoiceReceiptPayment, GenLkpPaymentMethod, FinCreditCardType | SELECT | TC-PM-014, 023, 033, 035, 036, 037 (Run 88) | W E V | 2026-12-10 |
| Q17 | Run 88 PaymentInfoJson fields (OPENJSON) | SalInvoice, SalInvoiceReceiptInvoice, SalInvoiceReceiptPayment, GenLkpPaymentMethod | SELECT | TC-PM-014, 020, 021 (Run 88) | W E V | 2026-12-10 |
| Q18 | Per invoice of the day: payment lines, digital methods and most lines of one method | SalInvoice, SalInvoiceReceiptInvoice, SalInvoiceReceiptPayment, GenLkpPaymentMethod | SELECT | TC-PM-023, 037 (Run 88) | W E V | 2026-12-10 |
| Q19 | Stock chain of the run 88 work orders: status, service item, Stock Out lines, store transactions | SalWorkOrder, SalWorkOrderItem, GenLkpDocumentStatus, InvItemService, InvStockOut, InvStockOutItem, InvStoreTransaction | SELECT | Stock check, Run 88 | W E V | 2026-12-10 |

## US-990 Manual Stock Adjustment ([file](Database-Queries/US-990-Manual-Stock-Adjustment.sql))

| # | Query purpose | Tables | Operation | Verifies | Status | Added |
|---|---|---|---|---|---|---|
| A1 | Columns of the stock adjustment tables (7 per row) | INFORMATION_SCHEMA.COLUMNS (%StockAdjustment%) | SELECT | Mapping | W E | 2026-12-22 |
| A2 | Foreign keys of the stock adjustment tables | sys.foreign_keys, sys.foreign_key_columns | SELECT | Mapping | W E | 2026-12-22 |
| A3 | Adjustment types with reasons; document statuses | InvLkpStockAdjustmentType, InvStockAdjustmentTypeReason, GenLkpDocumentStatus | SELECT | Mapping | W E | 2026-12-22 |
| A4 | Settings 44, 45, 46, 52 with options; stock adjustment permissions | GenLkpSetting, GenLkpSettingOption, SecLkpSystemPermission | SELECT | Mapping | W E | 2026-12-22 |
| A5 | Latest adjustment requests and the adjustments made from them | InvStockAdjustmentRequest(Item), InvStockAdjustmentRequestStockAdjustment, InvStockAdjustment(Item), GenLkpDocumentStatus | SELECT | Mapping | W E | 2026-12-22 |
| A6 | Store ledger rows of the latest adjustments | InvStockAdjustment(Item), InvLkpStockAdjustmentType, InvStoreTransaction, InvStockIn, InvStockOut | SELECT | Mapping | W E | 2026-12-22 |

## General: MAC1 local Sync storage, SQLite copy ([file](Database-Queries/General-Queries.sql))

| # | Query purpose | Tables | Operation | Verifies | Status | Added |
|---|---|---|---|---|---|---|
| G-L1 | Sync and Work Order schema | sqlite_master | SELECT | WO one JSON check | W E | 2026-11-22 |
| G-L2 | Upload rows by status and format | SyncUpload, SyncLkpUploadStatus | SELECT | WO one JSON check | W E | 2026-11-22 |
| G-L3 | Local Work Order count | SalWorkOrder | SELECT | WO one JSON check | W E | 2026-11-22 |
| G-L4 | Waiting upload and delete rows | SyncUpload, SyncDelete | SELECT | WO one JSON check | W E | 2026-11-22 |
| G-L5 | Local rows of WO-TO_11000184 vs recovered JSON | SalWorkOrder and child tables | SELECT | WO one JSON check | W E | 2026-11-22 |
| G-L6 | Live capture of upload rows | SyncUpload | SELECT | WO one JSON check | W E | 2026-11-22 |
| G-S1 | Server state of WO-TO_11000185 after upload | SalWorkOrder and child tables, InvStockOut, InvStoreTransaction | SELECT | WO one JSON check | W E V | 2026-11-22 |
| G-L7 | Car Wash item type | InvItem, InvItemService | SELECT | WO one JSON check | W E | 2026-11-22 |
| G-Q1 | Stock Out headers with no lines and their source document | InvStockOut, InvStockOutItem, SalWorkOrder, SalInvoice, GenLkpDocumentStatus | SELECT | Question e-20261120-009 | W E, second part failed (replaced by G-Q1b) | 2026-11-23 |
| G-Q1b | Count of Stock Outs with and without lines (G-Q1 second part corrected) | InvStockOut, InvStockOutItem | SELECT | Question e-20261120-009 | W | 2026-11-23 |
| G-Q2 | Inventory counts per item x store, per category | InvStoreTransaction, InvStoreItem, InvItem | SELECT | Answer to e-20261115-154 / e-20261120-075 (TC-019, 020, 062, 063, 064, 072, 087) | W | 2026-11-23 |
| G-T1 | Stock Out headers from 22/11 (SELECT *) | InvStockOut | SELECT | e-20261120-009 | W | 2026-11-23 |
| G-T2 | Stock Out lines of G-T1 (SELECT *) | InvStockOutItem | SELECT | e-20261120-009 | W | 2026-11-23 |
| G-T3 | Work Orders from 22/11 (SELECT *) | SalWorkOrder | SELECT | e-20261120-009 | W | 2026-11-23 |
| G-T4 | Store setup rows of the branch stores (SELECT *) | InvStoreItem | SELECT | item x store counts | W | 2026-11-23 |
| G-T5 | Quantity per item x store | InvStoreTransaction | SELECT | item x store counts | W | 2026-11-23 |
| G-T6 | Item x store counts split by item status, item kind and category | InvStoreTransaction, InvStoreItem, InvItem, InvItemService | SELECT | item x store counts vs Inventory tab | W | 2026-11-23 |
| G-T7 | Columns of stock in and stock out tables | INFORMATION_SCHEMA.COLUMNS | SELECT | item x store counts from stock documents | W | 2026-11-23 |
| G-T8 | Item x store counts from Stock In and Stock Out documents | InvStockIn, InvStockInItem, InvStockOut, InvStockOutItem, InvItemUnit, InvItem, InvItemService, InvStoreItem | SELECT | item x store counts vs Inventory tab | W | 2026-11-23 |
| G-T9 | Stock In source types, and stock items sold with no Stock In at all | InvStockIn, InvStockInItem, InvStockOut, InvStockOutItem, InvItemUnit, InvItem, InvItemService, InvStore | SELECT | items without opening balance or adjustment | W | 2026-11-23 |
| G-T10 | Inventory counts with the developer rules (distinct items, item type 1 and 3, branch items and stores, Min > 0) | InvItem, InvItemBranch, InvStore, InvStoreBranch, InvStoreTransaction, InvStoreItem | SELECT | TC-019, 020, 062, 063, 064, 072, 087 vs Inventory tab | W | 2026-11-23 |
| G-T11 | Negative and Out of Stock items by name, store and quantity (developer rules) | InvItem, InvItemBranch, InvStore, InvStoreBranch, InvStoreTransaction, InvStoreItem | SELECT | Negative 29 vs 22, Out of Stock 11 vs 12 | W | 2026-11-23 |
| G-T12 | Inventory counts with the developer rules, branch stores only | InvItem, InvItemBranch, InvStoreBranch, InvStoreTransaction, InvStoreItem | SELECT | whether all-branch stores cause the Negative / Out of Stock difference | W | 2026-11-23 |
| G-RR1 | Regression Runner: Work Order: header, lines, invoice and stock links | SalWorkOrderInvoice, InvStoreTransaction, SalWorkOrder, AutVehicle, SalCustomer, GenLkpDocumentStatus, InvItemService, SalWorkOrderItem, InvItem | SELECT | TC-WO-00*, TC-WO-01*, TC-WO-02*, TC-WO-03*, TC-WO-06*, TC-WO-072 | W E | 2026-12-17 |
| G-RR2 | Regression Runner: Invoice and payments of a Work Order | SalInvoice, SalWorkOrderInvoice, SalWorkOrder, SalInvoiceReceiptInvoice, SalInvoiceReceipt, SalInvoiceReceiptPayment, GenLkpPaymentMethod, FinCreditCardType | SELECT | TC-WO-02*, TC-WO-03*, TC-WO-04*, TC-WO-05*, TC-WO-063, TC-PM-* | W E | 2026-12-17 |
| G-RR3 | Regression Runner: Stock movements of an invoice | InvStoreTransaction, SalInvoice, InvItem, InvStore, InvStoreItem | SELECT | TC-WO-07*, TC-WO-065, TC-POS-031, TC-POS-029 | W E | 2026-12-17 |
| G-RR4 | Regression Runner: Return: header, original invoice and refund | SalReturn, SalInvoice, SalReturnReceiptReturn, SalReturnReceipt, SalReturnReceiptPayment, GenLkpPaymentMethod, InvStoreTransaction, InvItem, InvStore | SELECT | TC-WO-065, TC-WO-073, TC-WO-084, TC-PM-029, REG-APP-01*, REG-PRT-003 | W E | 2026-12-17 |
| G-RR5 | Regression Runner: Day figures: sales, VAT, Work Orders and payments | SalInvoice, SalReturn, SalWorkingDay, SalWorkOrder, GenLkpDocumentStatus, SalReturnReceiptPayment, SalReturnReceipt, SalInvoiceReceiptPayment, SalInvoiceReceipt, GenLkpPaymentMethod, ProInvoice, ProReturn | SELECT | TC-POS-*, TC-PM-026, TC-PM-027, TC-PM-028, TC-CD-*, REG-APP-002 | W E | 2026-12-17 |
| G-RR6 | Regression Runner: Each invoice and return of the day (Executive Summary change) | InvStoreTransaction, SalInvoice, SalWorkOrderInvoice, SalWorkOrder, SalReturn | SELECT | TC-POS-005, TC-POS-031, TC-POS-034, TC-POS-036, TC-POS-043, TC-POS-058 | W (first version E) | 2026-12-17 |
| G-RR7 | Regression Runner: Quantity of one item per store | InvStoreItem, InvStoreTransaction, InvItem, InvStore | SELECT | TC-WO-070, TC-WO-071, TC-WO-072, TC-WO-073, TC-POS-029, TC-POS-063 | W E | 2026-12-17 |
| G-RR8 | Regression Runner: Stock status counts in the branch stores | InvStoreTransaction, STRING, InvItem, InvStoreItem, InvStore | SELECT | TC-POS-019, TC-POS-063, TC-POS-087, TC-POS-029 | W E | 2026-12-17 |
| G-RR9 | Regression Runner: Customer and vehicle | SalCustomer, AutVehicle | SELECT | REG-INT-001, REG-APP-003, TC-WO-004, TC-WO-021, TC-VIS-050 | W E | 2026-12-17 |
| G-RR10 | Regression Runner: Item: status, prices and service reminder setup | InvItemService, InvItem, SalPriceListItem, InvItemUnit | SELECT | TC-WO-020, TC-WO-021, TC-WO-082, REG-INT-002, TC-SST-* | W E | 2026-12-17 |
| G-RR11 | Regression Runner: Payment methods and Credit Card types | GenLkpPaymentMethod, FinCreditCardType, GenLkpDocumentStatus | SELECT | TC-PM-*, TC-WO-041, TC-WO-043, TC-CD-025 | W E | 2026-12-17 |
| G-RR12 | Regression Runner: Stores of the company (for Settings) | InvStore | SELECT | Settings lookup | W E | 2026-12-17 |
| G-RR13 | Regression Runner: Branches of the company (for Settings) | GenBranch | SELECT | Settings lookup | W E | 2026-12-17 |
| G-RR14 | Regression Runner: Returns of an invoice (automatic run, TC-WO-065) | SalReturn, SalInvoice | SELECT | Find the RTN of a returned invoice | W E | 2026-12-17 |
| G-REG1 | Regression preparation: Cancelled items with stock (TC-POS-087) | InvItem, InvStoreTransaction, InvStore, GenLkpDocumentStatus | SELECT | Find an inactive item that has stock | W E | 2026-12-23 |
| G-REG2 | Regression preparation: latest purchase invoices and their VAT (TC-POS-035) | ProInvoice | SELECT | Confirm a purchase invoice dated on the day of the run | W E | 2026-12-23 |
| G-RR15 | Regression Runner: InvStoreBranch keys and the stores of a branch (team readiness Phase 1) | InvStoreBranch, InvStore, sys.columns, sys.indexes, sys.foreign_keys | SELECT | Confirm how stores link to a branch | W E V | 2026-12-19 |

## Table lookup

| Table | Stories |
|---|---|
| SalInvoice, SalReturn, SalInvoiceItem, SalInvoiceItemCost, SalReturnItem, SalReturnItemCost, SalInvoiceReceiptInvoice | 214 |
| SalInvoiceReceipt(Payment), SalReturnReceipt(Payment), GenLkpPaymentMethod | 214 |
| SalWorkingDay, SalWorkOrder, GenLkpDocumentStatus | 214 |
| InvStoreTransaction, InvItem, InvStore, InvStoreItem, InvItemBranch, InvItemUnit | 214 |
| InvStockIn, InvStockOut, InvStockInItem, InvStockOutItem, InvItemBatch, InvItemBatchCost, InvItemService | 214 |
| ProInvoice, SalPriceListItem, GenLkpDocumentType, InvLkpItemType | 214 |
| SalBankDeposit, SalBankDepositWorkingDay, SalWorkingDay (close, deposit, open), SalWorkOrder (WorkingDayID, ShiftedFromWorkingDayID) | 214 |
| SyncUpload, SyncDelete, SalWorkOrder (local SQLite) | General |
| AutVehicle, AutVehicleMake, AutVehicleModel, SalWorkOrder, SalWorkOrderItem, SalWorkOrderInvoice, InvItem, InvItemService, InvItemBatch(Cost), InvStoreTransaction (VIS) | 1718 |
| Regression Run 84 (02/12/2026, build 1.2.554): R3-R18 in US-214 Section R (WO lines, invoice/receipt via SalWorkOrderInvoice, return, stock InvStoreTransaction, InvItemService interval, Overview/VAT totals incl. ProInvoice/ProReturn, stock status), R19-R20 in US-1718 (item count, vehicle history) | 214, 1718, Regression |
| SalWorkingDay, SalWorkingDayLog, SalWorkingDayCashCounted, SalCashDrawerLog(Reason), SalLkpCashDrawerReason, SalBankDeposit(WorkingDay), GenLkpSetting(Option), GenSettingValueCompany/Branch, SecLkpSystemPermission, GenLkpCurrencyDenomination | 432 |
| SalInvoice, SalInvoiceReceiptInvoice, SalInvoiceReceipt, SalInvoiceReceiptPayment (PaymentMethodID, PaymentAmount, PaymentInfoJson), GenLkpPaymentMethod (IDs 6 to 11) | 2469 |
| Regression Run 89 Smoke (21/12/2026, build 1.2.606): R24-R29 in US-214 Section R (WO status and invoice link, WO lines, payments with Tabby PaymentInfoJson, stock rows and Tire balance per store, return and refund, day totals and COGS) | 214, Regression |
| Regression Run 91 Full from the start (22/12/2026, build 1.2.606): R30-R52 in US-214 Section R (cash of the 27 open days, WOs 524-541, payments with PaymentInfoJson incl. Tabby and Tamara, store rows, return, day totals and COGS, new items and barcodes InvItemUnitBarcode, customers made in MAC1 and on the WO, bays AutBay, WO Detail count, Inventory Balance running total, inactive items, item count around VIS, per-day totals for the date range, stock states) | 214, Regression |
| Regression Run 91 continued (22/12/2026 08:54-09:50, build 1.2.606): R53-R60 in US-214 Section R (End of Day report vs SalWorkingDay close amounts, settings for start date and EnableWorkflow GenLkpSettingOption / GenSettingValueBranch, MAC1 service packages and price rows, Portal item, opening balance stock row under EnableWorkflow = No) | 214, Regression |
| Bug draft evidence Run 91 (22/12/2026): R61 in US-214 Section R (Daily Sales Report vs real payment methods, paid amount and store-row COGS per invoice and return of 22/12) | 214, Regression |
| Bug draft evidence Run 91 (22/12/2026): R62 and R63 in US-214 Section R (End of Day: cash received per method on working day TO_11000024 of 13/11, and cash drawer movements of that day) | 214, Regression |

## General: review of the whole database ([file](Database-Queries/General-Queries.sql))

| # | Query purpose | Tables | Operation | Verifies | Status | Added |
|---|---|---|---|---|---|---|
| G-MAP1 | All foreign keys | sys.foreign_keys | SELECT | System map | W E (sqlcmd) | 2026-12-30 |
| G-MAP2 | Source documents of Stock In, by type | InvStockIn, InvStockAdjustment, InvOpeningBalance, ProInvoice, SalInvoice | SELECT | KB items 1 to 5 | W E (sqlcmd) | 2026-12-30 |
| G-MAP3 | Stock In of returns against the return time | InvStockIn, SalReturn | SELECT | KB item 2 | W E (sqlcmd) | 2026-12-30 |
| G-MAP4 | Stock Out header per Work Order status | SalWorkOrder, InvStockOut | SELECT | KB item 46 | W E (sqlcmd) | 2026-12-30 |
| G-MAP5 | Credit note and working day of each return | SalReturn, SalReturnInvoice, SalCreditNote | SELECT | KB items 41, 47 | W E (sqlcmd) | 2026-12-30 |
| G-MAP6 | Close Day deposits not in a bank deposit | SalWorkingDay, SalBankDepositWorkingDay | SELECT | KB item 48 | W E (sqlcmd) | 2026-12-30 |
| G-MAP7 | Refund flag per payment method | GenBranchPaymentMethod, GenLkpPaymentMethod | SELECT | KB item 50 | W E (sqlcmd) | 2026-12-30 |
| G-MAP8 | Price list source of each Work Order | SalWorkOrder, SalCustomer, GenBranch | SELECT | KB item 51 | W E (sqlcmd) | 2026-12-30 |
| G-MAP9 | Visit count per vehicle | SalWorkOrderVehicleLastVisit, SalWorkOrder | SELECT | KB item 52 | W E (sqlcmd) | 2026-12-30 |
| G-MAP10 | Electronic invoices per status | SalElectronicInvoice | SELECT | KB item 53 | W E (sqlcmd) | 2026-12-30 |
| G-MAP11 | Purchase invoices and their stock movements | ProInvoice, InvStockIn, InvStoreTransaction | SELECT | KB items 56, 57 | W E (sqlcmd) | 2026-12-30 |
