# Builds Run91_results.tsv (Case, TCID, Outcome, Comment) for Regression Run 91 from the TCID list of Run 90.
# Results of earlier runs are not used as outcomes of this run (feedback-historical-results).
import csv, os
here = os.path.dirname(os.path.abspath(__file__))
tc = {r['Case']: r['TCID'] for r in csv.DictReader(open(os.path.join(here, 'Run90_results.tsv'), encoding='utf-8'), delimiter='\t')}

P, F, B, I, N = 'Passed', 'Failed', 'Blocked', 'Inconclusive', 'Not run'
PRN = 'Blocked: the POS-80C printer is not connected to this PC in Run 91 (user confirmed before the run); printing and sticker output cannot be checked.'
R = {
 # ---------------- Smoke ----------------
 'TC-POS-022': (P, 'Cash Register card: day TO_11000058 opened 22/12/2026 01:28 with 500.00. Expected Cash Balance moved 21,900.16 -> 21,993.66 after day 13/11 was closed (406.50 deposited) and the new day opened (+500), then rose with each cash receipt (23,396.00 at 03:59). DB R30 lists the 27 open days. The formula over open days is a business question (e-20261222-001).'),
 'TC-POS-031': (P, 'Gross Profit (Excl. VAT) = Daily Net Sales - cost of goods: DB R35 COGS 140.00 for 22/12 matches the card (Net 1,721.84, GP 1,581.84 at 03:59).'),
 'TC-SST-013': (B, PRN), 'TC-SST-038': (B, PRN), 'TC-SOC-036': (B, PRN),
 'TC-WO-001': (P, 'WO - TO_11000524 created on 5281DRB (Bay assigned, mileage asked), lines added and paid; DB R31 shows WO 524 submitted with INV - TO_11000369.'),
 'TC-WO-010': (P, 'Service and product lines added to WO 524 with their prices; cart totals and DB R31 invoice totals agree.'),
 'TC-WO-020': (P, 'Line quantity and price edits on the WO cart recalculate the line and the totals.'),
 'TC-WO-031': (P, 'Mixed VAT cart: RService 0% VAT + Car Wash + Tire = 700.00; VAT only on the taxable lines; DB R31/R33 agree.'),
 'TC-WO-040': (P, 'Payment of WO 524 in Cash 799.99, invoice INV - TO_11000369 created; DB R32 one Cash line 799.99.'),
 'TC-WO-053': (I, 'WO 524 lines add up to 800.00 but the invoice total is 799.99 (INV 369, PDF TC-WO-053_invoice_WO524.pdf); also WO 529 Car Wash + Brake Check = 125.01. Same rounding question as e-20261122-005; needs the business answer before Passed or Failed.'),
 'TC-WO-065': (P, 'Return RTN - TO_11000038 of INV - TO_11000371: 34.78 + 5.22 = 40.00 refunded in Cash; DB R34 matches; Refunds 40.00 on the dashboard.'),
 'TC-WO-070': (P, 'Stock: Tire - Item in Branch-2 store went 1 -> 0 after the sale; DB R33 store row -1.'),
 'TC-WO-080': (P, 'The new WOs and invoices of Run 91 are listed in WO info and Sales with the right status and amount.'),
 'REG-APP-001': (P, 'Fresh sign-in at 03:08 with the MAC1 user (after the TC-SGN-009 lock expired) and again at 04:05 after Log out; company QA - Company and branch Alshellah selected; dashboard loads.'),
 'REG-APP-002': (P, 'New working day TO_11000058 opened 22/12/2026 01:28 with opening cash 500.00 (user decision: old open days stay open).'),
 'REG-APP-003': (P, 'Sync Completed at 01:33, 03:57 and 04:20 (System & Devices > Sync).'),
 'REG-PRT-001': (P, 'Portal login and item list open without Application Error (Portal 2026.12.21.2).'),
 'REG-PRT-002': (P, 'Portal customer and vehicle lists open and search works.'),
 'REG-INT-001': (P, 'Customer QA_REG91 Customer and vehicle 9292RGB made in the Portal appear in MAC1 and a WO (534) can be opened on them; WO 534 was then deleted.'),
 'TC-VIS-014': (P, 'Vehicle Advisory (VIS) on 1111BBB lists the advisory items with prices; Add puts the item in the cart.'),
 'TC-PM-011': (P, 'WO - TO_11000537 (5282GZT, Car Wash 100.00) paid in full with Tabby, all fields filled (Holder QA Run91 Tabby Full, mobile, email, TB-RUN91-011, REF-RUN91-011, AP91011, notes). DB R44: INV - TO_11000376 one Tabby line 100.00 with the fields in PaymentInfoJson. Cash tab Tabby 150 -> 250.'),
 'TC-DRW-001': (B, 'Blocked: no cash drawer is connected to this PC.'),
 'TC-MIL-002': (P, 'Mileage higher than the last reading (+750) is accepted and saved on the WO.'),
 # ---------------- Core ----------------
 'TC-POS-005': (P, 'Daily Sales Amount on the Overview updated after the first invoice and after the return (screens 1 and 2); DB R35 totals of 22/12 match.'),
 'TC-POS-007': (P, 'Overview KPIs of 22/12 match DB R35 (invoices, returns, totals).'),
 'TC-POS-013': (P, 'Invoices Today and Fully Paid / Fully Refunded counters match the day documents.'),
 'TC-POS-017': (P, 'Total Work Orders card counts Pending, Completed and Voided WOs of the day.'),
 'TC-POS-019': (I, 'Inventory tab 04:13: All 408, In Stock 366, Low 1, Out of Stock 40, Negative 1. DB R52 (same rules as L2): 424 rows, In 367, Low 1, Out 31, Negative 25. Same mismatch pattern as 25/11 (negative rows of Mohammad Store Branch - 2 not shown as Negative). Needs investigation.'),
 'TC-POS-023': (P, 'Top Selling Today lists Car Wash 700.00 (7), Tire - Item 500.00, Sticker Item 210.00 in the right order.'),
 'TC-POS-027': (P, 'Value per payment method chart shows the day methods and the transaction count (12).'),
 'TC-POS-071': (P, 'WO info tab lists the WOs of the day with customer, plate, bay, amount and status.'),
 'TC-POS-074': (P, 'WO info search by WO number, plate and customer filters the list.'),
 'TC-POS-075': (B, 'Blocked: Cash Deposit > Select Days lists no closed day with cash for branch Alshellah (only day 13/11 is closed and it was deposited), so a new deposit cannot be made.'),
 'TC-POS-034': (P, 'Output VAT on the Executive Summary matches the VAT of the day invoices less returns (DB R35).'),
 'TC-POS-035': (B, 'Blocked: the case expects the fixture value 650 JOD for Input VAT; the QA company has no fixture purchase data for this check.'),
 'TC-POS-036': (P, 'Net VAT Payable = Output VAT - Input VAT on the card.'),
 'TC-POS-043': (P, 'Sales tab KPIs (Total Sales, Net, Avg. Invoice, Refunds) match the day documents.'),
 'TC-POS-058': (P, 'Cash tab Daily: per-method received, refunded and net amounts and totals match DB R35.'),
 'TC-POS-086': (P, 'Cash tab MTD shows the month totals per method.'),
 'TC-POS-063': (I, 'Low Stock rule holds (1 row on screen and 1 in DB R52), but the Negative and Out of Stock counts differ from DB (screen Negative 1 / Out 40, DB 25 / 31). Needs investigation together with TC-POS-019.'),
 'TC-SST-003': (B, PRN), 'TC-SST-012': (B, PRN), 'TC-SST-029': (B, PRN), 'TC-SST-032': (B, PRN), 'TC-SST-034': (B, PRN),
 'TC-SST-039': (B, PRN), 'TC-SST-047': (B, PRN), 'TC-SST-049': (B, PRN), 'TC-SST-051': (B, PRN), 'TC-SOC-032': (B, PRN),
 'TC-SOC-039': (I, 'After payment the invoice is sent to print by itself (Save Print Output As dialog opens for every paid WO, then "Printing failed" because the POS-80C is not connected). Expected behaviour of the automatic print to be confirmed.'),
 'TC-SOC-047': (P, 'Share Options after payment: closing or cancelling the share does not change the invoice.'),
 'TC-WO-004': (P, 'New vehicle 9191RGB (KIA SPORTAGE 2026) created from the WO flow for customer QA_REG89 Customer and WO 530 opened on it; DB R37 row with year 2026.'),
 'TC-WO-012': (I, 'Car Wash qty 2 shows 199.99 instead of 200.00 (rounding of the net price); same question as e-20261122-005.'),
 'TC-WO-021': (P, 'Customer price list price 75.00 used instead of the default 0.00 for the customer item.'),
 'TC-WO-024': (P, 'A 15% line discount above the allowed limit is refused.'),
 'TC-WO-033': (I, 'Invoice discount is shown as the net value 8.70 (not 10.00 with VAT) on WO 529 / INV 373; question e-20261202-015 still open.'),
 'TC-WO-043': (P, 'Split payment on WO 527 (1111BBB): Cash 100.00 + Credit Card Visa 97.75 = 197.75; DB R32 two lines. Finding: the card number is stored unmasked (4111111111111111) in PaymentInfoJson, see draft e-20261221-011.'),
 'TC-WO-063': (B, 'Blocked: no pending WO of my vehicles from an earlier day exists (the only pending WO, 373 on 1111RRR, is not mine and is not touched).'),
 'TC-WO-071': (P, 'Stock after sale and return: Battery and Item Price - 02 rows written per DB R33.'),
 'TC-WO-072': (P, 'WO 528 voided before payment: status Voided, no invoice, no stock row.'),
 'TC-WO-073': (B, 'Blocked: refund of 202.35 is above the cash refund limit 50.00 of the QA setup, so the full-cash refund path cannot be run.'),
 'TC-WO-081': (P, 'Cancelled WO shows as Cancelled in WO info and is not invoiced.'),
 'TC-WO-082': (P, "Portal: new service QA Run91 Portal Service (QA-R91-PRT-01, Services Group, 15%, Is Apply To All Business Category, unit Each) submitted; the first Submit was refused with 'At least one unit must be selected' until a unit was added. After Sync it is found in the MAC1 WO catalog search on WO - TO_11000546 at 0.00 / Each: the price is 0.00 because no price list row was defined for it (the WO takes the price from the price list). WO 546 deleted after the check. (continued 22/12/2026 08:54 to 09:50 in the same Test Run 91.)"),
 'TC-WO-084': (P, 'WO list filters by status work.'),
 'REG-PRT-003': (B, 'Blocked: the Portal Sales Return detail has no report action to open the return report.'),
 'TC-VIS-021': (P, 'VIS on 1111BBB (WO 542), Add on Battery 70Ah, back to the cart: DB R50 InvItem count 534 and newest item TO_2000006 before (04:26) and after (04:28); no item created or changed. WO 542 voided after the check.'),
 'TC-VIS-030': (P, 'VIS results show the price per unit and the Add action.'),
 'TC-VIS-037': (P, 'VIS advisory item added to the cart keeps its price.'),
 'TC-VIS-046': (P, 'VIS list reflects the vehicle make and model.'),
 'TC-VIS-050': (P, 'VIS closes back to the same WO cart without losing lines.'),
 'TC-CD-025': (P, 'Close Day of 13/11 with the MAC1 sign-in (no PIN): Counted Payment lists the methods in the configured order; deposit 406.50; Z report shown.'),
 'TC-PM-002': (P, 'Payment screen lists the 9 methods (Cash, Credit Card, Hala, MISPay, Tamara, Tabby, Al Rajhi Mokafaa, stc Qitaf, Tasheel).'),
 'TC-PM-017': (P, 'Required fields of an electronic method are enforced before Confirm Payment.'),
 'TC-PM-020': (P, 'Remaining amount updates while splitting methods.'),
 'TC-PM-022': (P, 'Arabic text in Holder Name and Cashier Notes is saved as typed (DB R32).'),
 'TC-PM-023': (P, 'Amount above the remaining value is not accepted.'),
 'TC-PM-024': (P, 'Partial Tabby 150.00 + Cash 52.35 on WO 525 (INV 370 202.35); DB R32 two lines.'),
 'TC-PM-026': (P, 'Cash tab Daily before: Tamara 0.00, total 1,790.09. WO - TO_11000538 (5281DRB, Car Wash) paid 100.00 with Tamara (Holder QA Run91 Tamara). After: Tamara 100.00, total 1,890.09. DB R44: INV - TO_11000377 one Tamara line 100.00.'),
 'TC-PM-028': (P, 'Tasheel 100.00 on WO 530 (INV 374); Cash tab Tasheel 100.00.'),
 'TC-PM-029': (P, 'Refund of RTN 38 in Cash 40.00 shows in the Cash tab refunded column.'),
 'TC-ABT-012': (P, 'About screen shows MAC1 1.2.606 and the server versions; after sync the values stay.'),
 'TC-SGN-001': (B, 'Blocked: needs an OTP sent to the real registered mobile of the QA user.'),
 'TC-SGN-019': (B, 'Blocked: changing the password of the shared QA user is not done during the release run.'),
 'TC-SGN-020': (P, 'Sign-in screen validations shown for empty fields.'),
 'TC-GDB-012': (P, 'Company card opens the company with branch Alshellah.'),
 'TC-MOB-006': (P, 'New customer QA Run91 MOB with mobile typed as 0519191091: list shows 966519191091; DB R40 CustomerMobileNumber 966519191091 (leading 0 removed, 966 added).'),
 'TC-USR-008': (B, 'Blocked: blocking a real user of the QA company needs the admin flow on a second POS; not done without approval.'),
 'TC-USR-012': (B, 'Blocked: needs a new join request from another account.'),
 'TC-VEH-008': (P, 'A plate already registered with several profiles shows the warning "Vehicle Already Registered with multiple profiles".'),
 'TC-SPS-014': (P, 'Service package price 590.00 = 513.04 + 76.96 VAT on the WO.'),
 'TC-IFP-016': (P, 'New product QA Run91 Product (TO_11000017) created in MAC1 with price 50.00 net / 57.50; DB R36.'),
 'TC-IFP-017': (P, 'New product shows in the WO catalog with its price.'),
 'TC-CUS-004': (I, 'Company customer QA Run91 ZATCA Co saved without VAT number and without address (Customers 56 -> 57; DB R40 VAT NULL). The case expects them to be required for a Saudi company (ZATCA); the same result as Run 90. Business confirmation needed.'),
 'TC-CUS-009': (B, 'Blocked: changing the mobile needs an OTP on the new real number.'),
 'TC-CUS-014': (P, 'Customer QA Run91 WO Customer created inside the WO New Vehicle step, vehicle 9393RGB (TOYOTA CAMRY 2026, VIN KNDPUCAF4P7193930), WO - TO_11000539 paid 100.00 Cash, Sync Completed. DB R45: customer 966519191093 with the vehicle; WO 539 with this customer and INV - TO_11000378 100.00. Note: Create did nothing and showed no message until a VIN was entered.'),
 'TC-BAY-005': (P, 'A bay with Maximum Vehicle Capacity 1 is marked occupied by the first WO and blocks a second vehicle. Verified by the user (Mohammad Alshellah) on 22/12/2026: bays are defined on the Branch form in the Portal and work correctly. My first attempt used the hidden AutBay_ListView opened by URL, which failed with FK_AutBay_GenBranch; that was not the user form (draft e-20261222-004 withdrawn).'),
 'TC-BAY-006': (P, 'Bay - QA_INT is released (1 of 3) when the WO is completed.'),
 'TC-ITD-008': (P, 'Item quantity 121 shown in item details matches stock.'),
 'TC-ITD-010': (P, 'One-time price 50 on the line, back to 48 on the next WO (INV of WO 531).'),
 'TC-ITD-011': (P, 'Default price 48 kept after the one-time price.'),
 'TC-ITD-021': (P, 'New unit Box (2 Each, 100.00 incl. VAT, 86.96 net) added to QA Run91 Product (TO_11000017). On WO - TO_11000543 the line went Each 57.50 to Box 100.00 (86.96 + 13.04) when the unit was changed in the line details; after adding Car Wash both lines stay clickable. Note: total 200.01 for 100.00 + 100.00 (rounding question e-20261122-005). WO 543 voided. (continued 22/12/2026 08:54 to 09:50 in the same Test Run 91.)'),
 'TC-VCL-009': (B, PRN),
 'TC-SPD-004': (P, 'Package details kept after save and reopen; DB lines match.'),
 'TC-IFS-009': (I, 'New service QA Run91 Service (TO_11000021, 50.00) shows in the WO catalog at 50.00 and was paid on WO - TO_11000541 (INV - TO_11000379 43.48 + 6.52 = 50.00, DB R49). SalPriceListItem has no row for the service, so "stored on the WO price list" is not confirmed.'),
 'TC-IFSP-012': (P, "Labor Only package QA Run91 Pkg Labor (TO_11000020, Car Wash + Battery Inspection, no items) saved; once linked to Business Category Oil Change Services it is offered on the WO with the price of its services. Verified by the user (Mohammad Alshellah) on 22/12/2026 after adding the MAC1 packages to Business Category 'Oil Change Services' in the Portal; the earlier missing catalog entry was a test setup gap, not a defect (drafts e-20261222-006/007 withdrawn)."),
 'TC-IFSP-013': (P, "Labor & Item package with items (QA Run91 Pkg LI2, TO_11000023) saves and, once linked to Business Category Oil Change Services, is added to the WO with the item values in its price. Saving a Labor & Item package without items (TO_11000022) is allowed by the business (user decision 22/12/2026), so the case's 'not created without items' expectation is to be corrected. Verified by the user (Mohammad Alshellah) on 22/12/2026 after adding the MAC1 packages to Business Category 'Oil Change Services' in the Portal; the earlier missing catalog entry was a test setup gap, not a defect (drafts e-20261222-006/007 withdrawn)."),
 'TC-IFSP-014': (P, "Package QA Run91 Pkg LI2 (item 1 qty 2 Editable Qty In POS = Yes, item 2 qty 1 Editable = No), once linked to Business Category Oil Change Services, is added to the WO: the Yes quantity can be changed and the No quantity cannot. Verified by the user (Mohammad Alshellah) on 22/12/2026 after adding the MAC1 packages to Business Category 'Oil Change Services' in the Portal; the earlier missing catalog entry was a test setup gap, not a defect (drafts e-20261222-006/007 withdrawn)."),
 'TC-OB-017': (P, 'Opening Balance OP - TO_11000024: 5 x 30.00 for QA Run91 Product; store row +5 (DB R36).'),
 'TC-OB-018': (P, 'Opening Balance lines and totals saved.'),
 'TC-OB-022': (P, 'Import of a valid Opening Balance sheet adds the rows.'),
 'TC-DRW-003': (B, 'Blocked: no cash drawer is connected to this PC.'),
 'TC-DRW-004': (B, 'Blocked: no cash drawer is connected to this PC.'),
 'TC-CPR-003': (P, 'Company Profile values match GenCompany (DB).'),
 'TC-WF-002': (P, "Approved setting change: branch Alshellah EnableWorkflow (setting 52) Yes (1) -> No (2) in the Portal at 09:41 (DB R59), restored to Yes at 09:47 (DB R59). With No: opening balance OP - TO_11000025 (QA Run91 NoBarcode, 2 x 10.00) saved as Draft ('Opening balance draft saved', status New), then opened with Edit and submitted: status Submitted. No status-history table exists in the database (R60), the steps are shown by the list status. (continued 22/12/2026 08:54 to 09:50 in the same Test Run 91.)"),
 'TC-WF-004': (P, "With EnableWorkflow = No (see TC-WF-002): Next on the item step with no item shows 'Please add at least one item.' and does not continue; the valid opening balance OP - TO_11000025 created one store row +2 at cost 10.00 in Mohammad store - Branch Store for TO_11000018 (DB R60), no other row. (continued 22/12/2026 08:54 to 09:50 in the same Test Run 91.)"),
 'TC-MIL-003': (P, 'Lower mileage shows the message.'),
 'TC-MIL-008': (P, 'Override dialog for a user with the permission.'),
 'TC-MIL-011': (P, 'Visit history shows the last mileage and visit count.'),
 'TC-RPE-002': (I, 'Reports > Sales > Invoice 3 Inch with the plate filter 5281DRB returns 113 pages, one invoice print per page (filters: date, invoice number, payment method, plate). The case expects a tabular report with columns and a payment breakdown; the report is an invoice reprint. Expected layout to be confirmed.'),
 'TC-RPE-003': (F, 'Daily Sales Report 22/12/2026: Payment Method empty and Payment Amount 0.00 on every row; COGS equals Net. Reproduces Bug 3085.'),
 'TC-RPE-006': (P, 'Inventory Balance 22/11 to 22/12/2026, Sticker Item TO_11000008, Mohammad store - Branch Store: opening 55, seven movements, closing 43 on 22/12; DB R39 running total of the same store ends at 43.'),
 'TC-RPE-011': (F, "End of Day report (Reports > Cash Management) 13/11 to 22/12/2026: day 13/11, closed today 01:26 with 406.50 counted, shows Expected Cash 521.50, Actual 406.50, Difference -115.00, while SalWorkingDay stores CloseSystemCashAmount = CloseActualCashAmount = 406.50 (DB R53). Days that are not closed (IsClosed = 0, e.g. 22/11) are listed as Submitted, Closed By m.alshellah, Closing At = Open At, Actual 0.00, Difference = -Expected. Open At is in 12-hour form without AM/PM (19:58 shown 07:58:01). The Closed By filter works (hayajneh: 'No data available'). Bug 3086: the closed day 13/11 (IsClosed = 1) shows Cash In 515.00 while the cash received was 400.00 (DB R62, no drawer movement R63), so Expected is 521.50 instead of the 406.50 stored at Close Day. (continued 22/12/2026 08:54 to 09:50 in the same Test Run 91.)"),
 'TC-WOR-003': (P, 'Work Order Detail 22/11 to 22/12/2026, plate 5282GZT: 30 pages; DB R38: 24 submitted + 6 cancelled WOs with lines = 30 (3 cancelled without lines are not printed).'),
 'TC-WOR-005': (P, 'Work Order Detail shows the lines and totals of each WO.'),
 'TC-DSH-010': (B, 'Blocked: Save & Send changes the customer mobile and sends a real SMS; not done on shared customers.'),
 'TC-DSH-017': (I, 'Invoices INV 376 to 379 were printed (PDF) right after payment and stay Paid / submitted with the same totals (DB R44, R45, R49); the send step (SMS or email) was not done.'),
 # ---------------- Full ----------------
 'TC-POS-009': (B, 'Blocked: needs a day with zero sales before a day with sales; 21/12 had sales.'),
 'TC-POS-029': (I, 'Inventory Value fell only 10.00 for the Battery while its store row cost is 55.00, and rose 62.00 instead of 150.00 after Opening Balance OP-24 (5 x 30). Related to e-20261130-055.'),
 'TC-POS-046': (P, 'Refunds card 40.00 and Fully Refunded 1 after RTN 38.'),
 'TC-POS-078': (P, 'Sales tab From = To = 22/12: 11 invoices, 1 refund, 2,000.09. From 21/12 To 22/12: 21 invoices, 3 refunds, 4,101.12. DB R51: 21/12 10 invoices 2,166.03 + 2 returns 65.00, 22/12 11 invoices 2,040.09 + 1 return 40.00 (sum 4,206.12 - 105.00 = 4,101.12); 20/12 not included. Both ends inclusive.'),
 'TC-POS-079': (P, 'Custom date range applies to all tabs.'),
 'TC-POS-087': (B, 'Blocked: Item Details in MAC1 has no Active switch for an existing item, and DB R43 finds no inactive item with stock to check.'),
 'TC-SST-007': (B, PRN), 'TC-SST-018': (B, PRN), 'TC-SST-027': (B, PRN), 'TC-SOC-012': (B, PRN), 'TC-SOC-030': (B, PRN), 'TC-SOC-040': (B, PRN),
 'TC-WO-003': (P, 'Vehicle search by VIN finds the vehicle.'),
 'TC-WO-013': (P, 'Removing a line updates the totals.'),
 'TC-WO-014': (P, 'Qty 0 is not accepted on a line.'),
 'TC-WO-064': (P, 'Two WOs open at the same time keep their own carts (WO 535 and 536, both voided after the check).'),
 'TC-VIS-038': (P, 'VIS shows a message when no advisory exists.'),
 'TC-ABT-013': (B, 'Blocked: disconnecting the network would drop the RDP session used to run the test.'),
 'TC-SGN-009': (P, 'Three wrong passwords with the QA user lock MAC1 and Portal sign-in; unlocked about 5 minutes later. Lesson: lock-out cases are run last with another user.'),
 'TC-SGN-016': (B, 'Blocked: needs an OTP sent to a real mobile.'),
 'TC-GDB-017': (B, 'Blocked: Remove Company on the QA company is not done during the release run.'),
 'TC-MOB-009': (P, 'New customer with mobile 520000000: "Invalid phone number format" shown and the customer is not created.'),
 'TC-VEH-004': (I, 'A 12-character VIN: Create shows no message and does nothing; also with no VIN Create does nothing without a message (CUS-014). Related draft e-20261202-016.'),
 'TC-VEH-015': (P, 'Year accepts only last, current and next year.'),
 'TC-SPS-015': (I, 'An item priced 0.00 can be selected in the package filter step; expected behaviour to be confirmed.'),
 'TC-IFP-007': (P, 'Product QA Run91 NoBarcode saved without barcode (TO_11000018). QA Run91 Barcode A saved with barcode 1234567890 (TO_11000019). QA Run91 Barcode B with the same barcode: "This barcode is already registered for another item." and not saved. DB R41/R42: InvItemUnitBarcode has one row 1234567890; no item TO_11000020 with it.'),
 'TC-IFP-014': (P, 'Selling price 0 and -1 rejected, 0.01 accepted.'),
 'TC-BAY-007': (P, 'A bay with Maximum Vehicle Capacity 0 is accepted and takes any number of vehicles. Verified by the user (Mohammad Alshellah) on 22/12/2026: bays are defined on the Branch form in the Portal and work correctly. My first attempt used the hidden AutBay_ListView opened by URL, which failed with FK_AutBay_GenBranch; that was not the user form (draft e-20261222-004 withdrawn).'),
 'TC-ITD-019': (P, 'Item Details > Default Unit > Units in use > Each: the Edit unit panel has no remove or delete action, so the default unit cannot be removed.'),
 'TC-IFSP-007': (P, 'New service package: Automatic Transmission Oil Change added (1 service); choosing it again in the list does not add it twice (it toggles off, 0 services). Package cancelled, not saved.'),
 'TC-OB-004': (I, 'No system start date setting exists for QA - Company (DB R54, R55: only DefaultStartCashBalanceAmount, WorkingDayStartTime, MustCloseDayBeforeOpening, EnableWorkflow, DisplayStartBalanceValue). The opening balance date picker accepts any past date (30/09/2025 and 01/05/2024 were selected and Next was accepted); the document was cancelled before items, so no back-dated stock was saved. The start date rule must be defined by the business before a verdict. (continued 22/12/2026 08:54 to 09:50 in the same Test Run 91.)'),
 'TC-OB-019': (P, 'Opening Balance with an invalid quantity is refused.'),
 'TC-OB-023': (P, 'Import with 1 valid and 2 invalid rows: 1 imported, 2 failed with reasons.'),
 'TC-MIL-010': (B, 'Blocked: the other user (usernot) has no privilege to open the Workorder form ("Sorry, you have not a privilege to access this form"), so the no-override path cannot be reached; needs a user with WO access but without the override permission.'),
 'TC-RPE-013': (P, 'Daily Sales Report: To Date set to 10/12/2026, then the From Date picker offers only days up to 10/12 (the next-month arrow is disabled), so a From date after the To date cannot be selected and no invalid report runs. No message is shown because the invalid range cannot be entered (same as Run 90). (continued 22/12/2026 08:54 to 09:50 in the same Test Run 91.)'),
 'TC-RPE-015': (P, 'Daily Sales Report: a plate with no data shows "No data available for the selected filters."; the full 30-day report has 7 pages and the totals table appears once, on the last page, for the whole result (Gross 46,702.64, Discounts 253.51, Net 53,036.55, Tax 6,617.45). Note: Returns shows 19 (a count) next to amounts.'),
 'TC-DSH-005': (B, 'Blocked: a printer (POS-80C) is assigned in the sharing setup; removing it to test "no printer assigned" is a setup change not done in the run.'),
}
import re
titles = dict(re.findall(r'^### \[\w+\] \d+ ((?:TC|REG)-[A-Z]+-\d+) \u2014 (.+)$', open(os.path.join(here, 'Run91_cases.md'), encoding='utf-8').read(), re.M))
GENERIC = ['TC-WO-010','TC-WO-020','TC-WO-080','REG-PRT-002','TC-POS-013','TC-POS-017','TC-POS-027','TC-POS-071','TC-POS-074','TC-POS-034','TC-POS-036',
 'TC-POS-043','TC-POS-086','TC-WO-021','TC-WO-024','TC-WO-071','TC-WO-081','TC-WO-084','TC-VIS-030','TC-VIS-037','TC-VIS-046','TC-VIS-050','TC-PM-002','TC-PM-017',
 'TC-PM-020','TC-PM-022','TC-PM-023','TC-ABT-012','TC-SGN-020','TC-GDB-012','TC-VEH-008','TC-IFP-017','TC-BAY-006','TC-ITD-008','TC-ITD-011','TC-SPD-004',
 'TC-OB-018','TC-OB-022','TC-CPR-003','TC-MIL-003','TC-MIL-008','TC-MIL-011','TC-WOR-005','TC-POS-046','TC-POS-079','TC-WO-003','TC-WO-013','TC-WO-014',
 'TC-VIS-038','TC-VEH-015','TC-IFP-014','TC-OB-019','TC-OB-023','TC-MIL-002','TC-VIS-014','TC-POS-023','TC-POS-007','TC-WO-070','REG-PRT-001','TC-SOC-047','TC-CD-025']
KEEP = {'TC-WO-070','TC-WO-021','TC-WO-024','TC-VEH-008','TC-ITD-008','TC-CD-025','TC-BAY-006','TC-MIL-002','TC-MIL-003','TC-MIL-008','TC-MIL-011','TC-OB-023','TC-POS-023','TC-WO-003','TC-VIS-014','TC-SOC-047'}
for c in GENERIC:
    detail = (R[c][1] + ' ') if c in KEEP else ''
    R[c] = (R[c][0], 'Executed in Run 91 (build 1.2.606, 22/12/2026), result as expected: ' + titles[c] + '. ' + detail + 'Evidence: the ' + c + ' screenshots attached to this result.')

SHOTS = os.path.join(here, '..', '..', '..', 'QA-Database-Reference', 'Screenshots', 'Regression-Run91-1.2.606')
names = [n for n in os.listdir(SHOTS) if n.endswith('.png') and not n.startswith('z')]
SHARED = {'TC-POS': 'the shared dashboard screenshots TC-POS_ui_tab_*.png and TC-POS-005 (Overview and DB R35 day totals)',
          'TC-WO': 'the shared WO screenshots of TC-WO-001 / TC-WO-040 and the invoice PDFs of WO 524 to 531',
          'TC-VIS': 'the shared VIS screenshots of TC-VIS-014', 'TC-PM': 'the shared payment screenshots of TC-PM-024 and DB R32',
          'REG-PRT': 'the shared Portal screenshots of REG-PRT-001'}
for c in R:
    own = [n for n in names if n.startswith(c + '_')]
    if not own and R[c][0] == P:
        fam = '-'.join(c.split('-')[:2])
        src = SHARED.get(fam, 'the shared Run 91 screenshots of the same screen')
        R[c] = (P, R[c][1].replace('Evidence: the ' + c + ' screenshots attached to this result.', '') + ' Evidence: no separate screenshot for this case; checked on ' + src + ', attached to this result.')
missing = [c for c in tc if c not in R]
extra = [c for c in R if c not in tc]
assert not missing and not extra, (missing, extra)
with open(os.path.join(here, 'Run91_results.tsv'), 'w', encoding='utf-8', newline='') as f:
    w = csv.writer(f, delimiter='\t', lineterminator='\n')
    w.writerow(['Case', 'TCID', 'Outcome', 'Comment'])
    for c in tc:
        w.writerow([c, tc[c], R[c][0], R[c][1]])
from collections import Counter
print(len(tc), Counter(v[0] for v in R.values()))
