# System Map of MAC1 and the Portal

Read before a new story, together with `Relationship-Knowledge-Base.md`. Built on 2026-12-30 from the QA company database, the Portal menu and forms, the MAC1 menu and the stories on DevOps.

## 1. How to use it for a new story

1. Run `python QA-Database-Reference/system-map/impact.py story <ID>`. It lists the connected areas that the story does not mention.
2. Check each line against the story by reading it. The tool searches for words, so a line is a point to check, not a defect.
3. For each table of the story run `impact.py table <TableName>`.
4. What stays open becomes a business question.

| Mark | Meaning |
|---|---|
| V | Verified in the knowledge base (screen and database) |
| D | Seen in the database only |
| S | Written in a story, not checked in the application |

## 2. Size of the system

| Part | Content |
|---|---|
| Database | 715 tables, 1,681 foreign keys, no views, procedures or triggers. The rules are in the application, so the database alone never explains a behaviour |
| Largest areas | General 205 tables, Sales 189, Inventory 134, HR 52, Purchase 35 |
| Portal | 90 menu screens |
| MAC1 | 37 system pages, 28 permissions, 54 settings |
| Not used in QA today (no records) | HR, chart of accounts and journals, cost centers, item brand, attribute, franchise, schedule, exception template, sales order, competitor, KPI definition |

## 3. MAC1 menu

| Group | Screens |
|---|---|
| Operations | Open Day, Close Day, Workorder, Purchase Invoice, Return Purchase Invoice, Return Invoice, Vouchers List |
| Cash & Stock | Opening Balance, Cash Deposit, Stock Adjustment, My items |
| Customers & Vehicles | Customers, Add New Vehicle |
| Reports | Report |
| Administration | Users, Permissions, Company Profile, Operational Setting, Generate QR code, Share Option Configurations |
| System & Devices | App Setting, About, Log out, Exit Company, Exit App. Sync appears only when the branch works offline |

## 4. What one operation changes

| Operation | Writes | Also check |
|---|---|---|
| Create a Work Order | SalWorkOrder and lines, an empty Stock Out header | Shown stock goes down, Pending counter, bay, working day |
| Pay a Work Order | SalInvoice, SalWorkOrderInvoice, receipt and payment lines, Stock Out, InvStoreTransaction, last visit and last item of the vehicle | Dashboard, drawer, print and share, Close Day, e-invoice |
| Cancel a Work Order | Status Cancelled on the order and its Stock Out header | Pieces come back to the shown stock |
| Sales Return | SalReturn, SalReturnInvoice, SalCreditNote, return receipt and payment (Cash), Stock In that points to the original invoice | Refunds, Expected Cash, Close Day, credit note for ZATCA |
| Purchase Invoice | ProInvoice, Stock In, InvStoreTransaction, item batch and its cost | Input VAT, Inventory Value, cost of the next sale |
| Purchase Return | ProReturn, Stock Out, InvStoreTransaction | Input VAT, stock |
| Stock Adjustment | InvStockAdjustment, Stock In or Out, InvStoreTransaction, a workflow instance | Inventory tab, Inventory Value |
| Opening Balance | InvOpeningBalance, Stock In, InvStoreTransaction | First cost of the item |
| Close Day | SalWorkingDay, its log, counted payments, drawer log | Pending orders, opening cash of the next day |
| Cash Deposit | SalBankDeposit, one line per closed day | Close Day deposit, Expected Cash |

## 5. Links that are easy to miss

These have no foreign key, so a table diagram does not show them. Full list: `system-map/logical_links.csv`.

| Link | Consequence for testing |
|---|---|
| Stock In and Stock Out point to different documents by type | Filter by RefDocumentTypeID, never by the ID alone |
| Stock rows of a Sales Return hold the ID of the original invoice | A search by the return ID finds nothing |
| SalReturn to SalInvoice | The database does not stop a wrong invoice ID |
| Credit card type inside the JSON of the payment | A type that is renamed or cancelled on the Portal affects old payments |
| Workflow instance to its document | Only Stock Adjustment has a workflow today |
| E-invoice to its document | Invoices only so far, no credit notes |
| Refund and drawer flags per payment method on the branch and the company | A payment or return story depends on this Portal setup |
| Price list: customer first, then branch | Test both kinds of customer |
| Portal change to an offline branch | Reaches MAC1 only after Sync |

## 6. Settings by area

| Area | Settings |
|---|---|
| Working day | AllowOpenCloseWorkingDay, MustCloseDayBeforeOpening, DefaultStartCashBalanceAmount, DisplayStartBalanceValue, DisplayLiftCashBalance, HideNetCash, HideNumpadFromClosingDay, AllowKeepPendingVouchersInEOD, WorkingDayMode, WorkingDayStartTime, WorkingDayEndTime, EODStaffReminder, EODReminderTime, EODReminderByDay, EODClosingType, EODDiscrepancyAmount, AllowEODDiscrepancy, AllowNormalClosingIfDiscrepancy, AutoCloseDay |
| Work Order | MandatoryScanPlateNumber, MileageEntryMode, TrackVehicleInBay, ShowPendingWorkOrdersSection, ItemDisplayMode, DisplayServicePackageDetails, DisplayLastVehicleVisits, DefaultWorkOrderView |
| Stock and cost | AllowNegativeInventory, TrackStoreQuantity, StockAdjustmentApprovalMode, RequireAttachmentByReason, PurchaseInvoiceStockUpdateMode, CostMethod, CostPeriod |
| Payment and drawer | OpenCashDrawerMode, RoundMoney, DisplayRoundMoney |
| E-invoice | ZatcaAppliedPhase, ElectronicInvoiceGenerateMode, InvoiceQrCodeTemplate |
| Workflow and support | EnableWorkflow, RemoteSessionMaxDurationInMinutes, RemoteSessionIdleTimeoutInMinutes, CameraProduct |

The branch value wins over the company value, and the company value over the default (V).

## 7. Files

| File in `system-map/` | Content |
|---|---|
| `impact.py` | The lookup tool, read only |
| `links.json` | Areas, their words, tables and connections. Add new connections here |
| `foreign_keys.csv`, `tables.csv`, `columns.csv` | Structure of the database on 2026-12-30 |
| `logical_links.csv` | Links without a foreign key, with their evidence |
| `sync_direction.csv` | Upload or download direction of each table |
| `portal_screens.json` | Columns, tabs and fields seen on each Portal screen |

## 8. Limits

1. The MAC1 menu was read, but its screens were not opened one by one in this review. For them use the trainee guide and the reports of each story.
2. Two Portal screens did not load in 30 seconds: E-Invoice Certificate and Route. Forms without records were not opened.
3. The fields per Portal form are not complete, because hidden tabs and permissions change what is shown.
4. The queries were run with sqlcmd. A link counts as Verified only after it is also seen on the screen.
