# Regression Flow: one order from start to end

| Item | Value |
|---|---|
| Status | Two rounds in one Test Run approved by the QA lead on 23 December 2026. The cases inside the DevOps suites 2181, 2182 and 2183 have the same order (Reorder_Suites.ps1) |
| Content | The 165 cases of Test Plan 2115: Smoke 25, Core 103, Full 37. No case added, removed or moved to another level |
| Built by | build_flow.py (edit the order there, not in this file). Regression_Flow.tsv has the same run order for scripts |

## 1. How to run it

1. Create one Test Run for the release and record both rounds in it.
2. Round 1, Smoke: run the 25 cases of section 4 in order. Any failure stops the run and the build is reported as rejected; round 2 does not start.
3. Round 2: run the other cases of section 5, stage 1 to 18. Smoke cases are not repeated. For a Core release, skip the Full cases; if a skipped case makes data that a later case needs, prepare that data first.
4. Needs: Printer, Drawer, OTP, Phone (SMS or QR scan), Portal, User Role, Second user (another account), Next day, Network off. Setting means a setting is changed for the case and restored after it.

## 2. Stages

| Stage | Name | Round 1: Smoke | Round 2: Core | Round 2: Full | Total |
|---|---|---|---|---|---|
| 1 | Sign in and company | 1 | 3 | 0 | 4 |
| 2 | Open the day and bring data from the Portal | 4 | 2 | 0 | 6 |
| 3 | Printers and sticker settings | 0 | 2 | 4 | 6 |
| 4 | Vehicle, customer, mileage and bay | 2 | 10 | 6 | 18 |
| 5 | New items from the Work Order | 0 | 3 | 2 | 5 |
| 6 | Opening balance and stock | 0 | 6 | 3 | 9 |
| 7 | Cart, price and discount | 3 | 7 | 3 | 13 |
| 8 | Service packages | 0 | 5 | 2 | 7 |
| 9 | Vehicle Advisory (VIS) | 1 | 5 | 1 | 7 |
| 10 | Payment | 4 | 12 | 0 | 16 |
| 11 | Invoice, printing and sharing | 2 | 5 | 1 | 8 |
| 12 | Service reminder sticker | 2 | 7 | 2 | 11 |
| 13 | Void and return | 1 | 3 | 0 | 4 |
| 14 | Portal check of the run | 2 | 3 | 0 | 5 |
| 15 | POS Dashboard | 3 | 15 | 6 | 24 |
| 16 | Reports | 0 | 5 | 2 | 7 |
| 17 | Close the day, then the next day | 0 | 4 | 0 | 4 |
| 18 | Users, OTP and account security | 0 | 6 | 5 | 11 |
| | Total | 25 | 103 | 37 | 165 |

## 3. Prepare before round 1

1. Read the build from About and the Portal version.
2. Printer, cash drawer and OTP: use them if they are available. If not, follow the rule below.
3. The printer is assigned to Sales Invoice, one item has sticker reminders, and Auto print is on for Service Reminder Stickers (Share Option Configurations, Hard Copy). The Core cases that check these settings (TC-SOC-032, TC-SST-003) run only in round 2, but the Smoke print cases need them.
4. Second user: Role (.env), role Branch Manager. Claude sets the permission a case needs in Administration > Permissions, notes the original value and restores it right after the case. The role is shared by 5 users.
5. Claude prepares the data: the Purchase Invoice on the run day (step of TC-POS-035) and the inactive item (Air Filter 039, already there).

### Printer, drawer or OTP not available

Decision of the QA lead, 23 December 2026: these cases count as Passed in the next runs.

1. It applies only to cases with Printer, Drawer or OTP under Needs, and only to the part that needs the device.
2. Run everything that can be checked on the screen, in the PDF and in the database. A failure seen there is recorded as Failed.
3. Otherwise record Passed, and start the comment with: `[Accepted by QA lead, device part not checked]`, then say what was not checked.
4. The report shows the number of these cases on its own line and lists them, so nobody reads them as tested on a device.

## 4. Round 1: Smoke

| Step | Level | Case | DevOps ID | Test | Needs | Note |
|---|---|---|---|---|---|---|
| S1 | Smoke | REG-APP-001 | 2263 | Log in to the company |  |  |
| S2 | Smoke | REG-APP-002 | 2264 | Open the business day with an opening balance |  | Take the dashboard baseline right after it |
| S3 | Smoke | REG-PRT-001 | 2267 | Portal opens and the Item list loads | Portal |  |
| S4 | Smoke | REG-INT-001 | 2270 | New customer and vehicle reach the app | Portal |  |
| S5 | Smoke | REG-APP-003 | 2265 | Sync brings a Portal change to the app | Portal |  |
| S6 | Smoke | TC-WO-001 | 2198 | Open a new WO for an existing vehicle |  |  |
| S7 | Smoke | TC-MIL-002 | 2903 | Accept a mileage greater than the last and show the difference |  |  |
| S8 | Smoke | TC-WO-010 | 2206 | Add a service to the cart |  |  |
| S9 | Smoke | TC-WO-020 | 2215 | Price comes from the branch default price list |  | Same line as TC-WO-010 |
| S10 | Smoke | TC-WO-031 | 2221 | Totals for a service and a product |  | Service and product |
| S11 | Smoke | TC-VIS-014 | 2335 | Add a compatible customer item to the Work Order |  |  |
| S12 | Smoke | TC-WO-040 | 2225 | Pay the full amount in Cash |  | Pays the cart of TC-WO-031 |
| S13 | Smoke | TC-DRW-001 | 2863 | Open the drawer for a cash payment with the default mode | Drawer | Same payment as TC-WO-040 |
| S14 | Smoke | TC-WO-070 | 2248 | Selling a product reduces the stock |  | Stock query for the invoice of TC-WO-040 |
| S15 | Smoke | TC-PM-011 | 2495 | Pay a Work Order in full with Tabby, all fields filled |  |  |
| S16 | Smoke | TC-WO-053 | 2237 | Printed invoice lines and totals | Printer |  |
| S17 | Smoke | TC-SOC-036 | 2071 | Print a document with the configured printer, layout and print count | Printer |  |
| S18 | Smoke | TC-SST-013 | 1991 | Print a manual sticker with mileage and date reminder | Printer |  |
| S19 | Smoke | TC-SST-038 | 2016 | Print stickers automatically after the invoice is confirmed | Printer, Setting | Share Option Configurations, Service Reminder Stickers, Hard Copy: Auto print on. Pay a Work Order with a configured item |
| S20 | Smoke | TC-WO-065 | 2247 | Return an invoice made from a WO |  | Cash refund limit in QA is 50.00: return the invoice of a cheap service |
| S21 | Smoke | TC-WO-080 | 2254 | Paid WO and invoice appear in the portal | Portal | Work Order and invoice of TC-WO-040 |
| S22 | Smoke | REG-PRT-002 | 2268 | Invoice report layout and QR code | Portal, Phone | The phone scans the QR code |
| S23 | Smoke | TC-POS-005 | 1890 | Calculate Overview Daily Sales with discount and returns |  | Overview: sales |
| S24 | Smoke | TC-POS-022 | 1907 | Calculate expected cash for opening cash, cash sales, and cash refund |  | Overview: cash |
| S25 | Smoke | TC-POS-031 | 1926 | Calculate Gross Profit from net sales and COGS |  | Executive Summary |

## 5. Round 2: Core and Full

### Stage 1. Sign in and company

Enter the app as the cashier does and confirm the right company.

| Step | Level | Case | DevOps ID | Test | Needs | Note |
|---|---|---|---|---|---|---|
| 1.1 | Core | TC-SGN-020 | 2607 | Keep the user logged in after closing and reopening the app |  | Close and reopen MAC1; log out, then sign in again |
| 1.2 | Core | TC-GDB-012 | 2623 | Open the Company Dashboard from the company card and keep the last company |  |  |
| 1.3 | Core | TC-CPR-003 | 2872 | Show the company information | Portal |  |

### Stage 2. Open the day and bring data from the Portal

The day is open and the master data of the run is in the app.

| Step | Level | Case | DevOps ID | Test | Needs | Note |
|---|---|---|---|---|---|---|
| 2.1 | Core | TC-WO-082 | 2256 | New item from the portal reaches the WO catalog | Portal |  |
| 2.2 | Core | TC-ABT-012 | 2581 | Show the date and time of the last successful synchronization |  | Read directly after the Sync of TC-WO-082 |

### Stage 3. Printers and sticker settings

Everything needed for printing is set before the first sale.

| Step | Level | Case | DevOps ID | Test | Needs | Note |
|---|---|---|---|---|---|---|
| 3.1 | Full | TC-DSH-005 | 2945 | Block printing when no printer is assigned | Setting | Remove the printer assignment first; uses an invoice of round 1. TC-SOC-032 assigns it again |
| 3.2 | Full | TC-SOC-012 | 2047 | Printer Name must be unique within the terminal | Printer |  |
| 3.3 | Full | TC-SOC-030 | 2065 | Print Count rejects invalid values | Printer |  |
| 3.4 | Core | TC-SOC-032 | 2067 | Assign a default printer per document | Printer | Leaves the printer assigned for stages 11 and 12 |
| 3.5 | Full | TC-SST-007 | 1985 | Reject a zero or negative reminder period |  | Invalid values first |
| 3.6 | Core | TC-SST-003 | 1981 | Save an item with mileage and period reminders |  | Leaves the item configured for stage 12 |

### Stage 4. Vehicle, customer, mileage and bay

Start the Work Order: find or add the vehicle, enter the mileage, choose the bay.

| Step | Level | Case | DevOps ID | Test | Needs | Note |
|---|---|---|---|---|---|---|
| 4.1 | Full | TC-WO-003 | 2200 | Search a vehicle by VIN |  |  |
| 4.2 | Core | TC-VEH-008 | 2678 | Warn about an already registered plate and select the existing vehicle |  |  |
| 4.3 | Full | TC-VEH-004 | 2674 | Reject a VIN that is not 17 characters |  | New vehicle form: invalid values first |
| 4.4 | Full | TC-VEH-015 | 2685 | Accept only past, current and next year |  | Same form |
| 4.5 | Core | TC-WO-004 | 2201 | Add a new vehicle and start a WO for it |  | Same form, now saved with valid values |
| 4.6 | Full | TC-MOB-009 | 2643 | KSA: reject a number with an invalid network prefix |  | New customer form: invalid number first |
| 4.7 | Core | TC-MOB-006 | 2640 | KSA: store a number typed with 05 in the standard format |  | Same form |
| 4.8 | Core | TC-CUS-004 | 2741 | Require VAT number and address for a Saudi company customer (ZATCA) |  |  |
| 4.9 | Core | TC-CUS-014 | 2751 | Use a customer created on the Work Order and sync it |  | Completes its Work Order, then Sync |
| 4.10 | Core | TC-MIL-003 | 2904 | Reject a mileage lower than the last |  |  |
| 4.11 | Core | TC-MIL-008 | 2909 | Override a lower mileage with the permission |  | User with the override permission |
| 4.12 | Core | TC-MIL-011 | 2912 | Keep a mileage history and save the mileage type on the WO |  | Completes a Work Order |
| 4.13 | Core | TC-BAY-005 | 2758 | Mark a capacity-1 bay as occupied and block a second vehicle | Setting | Bay capacity 1 |
| 4.14 | Core | TC-BAY-006 | 2759 | Return the bay to Available when the service is completed | Setting | Completes the Work Order of TC-BAY-005 |
| 4.15 | Full | TC-BAY-007 | 2760 | Allow unlimited vehicles with capacity 0 | Setting | Bay capacity 0; restore the bay after it |
| 4.16 | Full | TC-WO-064 | 2246 | Two WOs open at the same time |  | Two open Work Orders |

### Stage 5. New items from the Work Order

The forms open from a Work Order (Quick Add Item), so one must be open.

| Step | Level | Case | DevOps ID | Test | Needs | Note |
|---|---|---|---|---|---|---|
| 5.1 | Full | TC-IFP-014 | 2732 | Reject a selling price of zero or less |  | Invalid price first |
| 5.2 | Core | TC-IFP-016 | 2734 | Create the Item, ItemKindProperties and ItemPriceList records on save |  | Create the run's product, price 50.00 or less, used in stages 6 and 13 |
| 5.3 | Full | TC-IFP-007 | 2725 | Accept an empty barcode and reject a duplicate barcode |  |  |
| 5.4 | Core | TC-IFP-017 | 2735 | Show the new active item in the WO list, filters and search |  | Finds the product of TC-IFP-016 |
| 5.5 | Core | TC-IFS-009 | 2815 | Put the price on the WO price list and continue the transaction |  |  |

### Stage 6. Opening balance and stock

Give the run's product a quantity before it is sold.

| Step | Level | Case | DevOps ID | Test | Needs | Note |
|---|---|---|---|---|---|---|
| 6.1 | Full | TC-OB-004 | 2839 | Block a date before the system start date |  |  |
| 6.2 | Core | TC-OB-017 | 2852 | Submit and create the stock transaction |  | For the product of TC-IFP-016; note Inventory Value before and after |
| 6.3 | Core | TC-OB-018 | 2853 | Block editing a submitted opening balance |  | The balance of TC-OB-017 |
| 6.4 | Full | TC-OB-019 | 2854 | Block an opening balance for an item already opened or with transactions |  | The product of TC-OB-017 is now already opened |
| 6.5 | Core | TC-OB-022 | 2857 | Import a valid Excel file |  |  |
| 6.6 | Full | TC-OB-023 | 2858 | Import a file with some invalid rows |  |  |
| 6.7 | Core | TC-WF-002 | 2897 | Use the built-in workflow New > Draft > Submit when EnableWorkflow = No | Setting | EnableWorkflow = No |
| 6.8 | Core | TC-WF-004 | 2899 | Keep mandatory validations and stock integrity with the built-in workflow | Setting | Same setting; restore it after the case |
| 6.9 | Core | TC-ITD-008 | 2774 | Show the real stock quantity and Out of Stock |  |  |

### Stage 7. Cart, price and discount

Build the cart and check every amount before payment.

| Step | Level | Case | DevOps ID | Test | Needs | Note |
|---|---|---|---|---|---|---|
| 7.1 | Core | TC-WO-012 | 2208 | Change the quantity of a line |  | Cart with one Car Wash line |
| 7.2 | Full | TC-WO-014 | 2210 | Search an item in the catalog |  |  |
| 7.3 | Full | TC-WO-013 | 2209 | Remove a line |  | Use a cart with a service and a product, as in TC-WO-031 |
| 7.4 | Core | TC-WO-021 | 2216 | Price comes from the customer price list |  | Vehicle with a customer price list |
| 7.5 | Core | TC-ITD-010 | 2776 | Change the price for this voucher only |  | Price for this voucher only |
| 7.6 | Core | TC-ITD-011 | 2777 | Change the price for all next vouchers |  | Price for all next vouchers; restore the price |
| 7.7 | Core | TC-ITD-021 | 2787 | Reset the price and keep the screen responsive after changing the unit in the cart |  |  |
| 7.8 | Full | TC-ITD-019 | 2785 | Prevent removing the default unit |  |  |
| 7.9 | Core | TC-WO-024 | 2219 | Discount above Max Discount is refused |  | Refused discount first |
| 7.10 | Core | TC-WO-033 | 2223 | Totals after a discount |  | Then the accepted discount |

### Stage 8. Service packages

Create a package, add it to the Work Order and reopen it.

| Step | Level | Case | DevOps ID | Test | Needs | Note |
|---|---|---|---|---|---|---|
| 8.1 | Core | TC-IFSP-012 | 2828 | Labor Only: price is the sum of the service prices and no items are needed |  |  |
| 8.2 | Full | TC-IFSP-007 | 2823 | Block adding the same service twice |  |  |
| 8.3 | Core | TC-IFSP-013 | 2829 | Labor & Item: require items for the service and include their value |  |  |
| 8.4 | Core | TC-IFSP-014 | 2830 | Apply Editable Qty Yes and No in the Work Order |  |  |
| 8.5 | Full | TC-SPS-015 | 2714 | Not allow an item without a defined price |  |  |
| 8.6 | Core | TC-SPS-014 | 2713 | Add the completed package to the WO with its tax |  |  |
| 8.7 | Core | TC-SPD-004 | 2805 | Keep the package details after saving and reopening the WO |  | The package of TC-SPS-014 |

### Stage 9. Vehicle Advisory (VIS)

One visit of vehicle 1111BBB from the advice to the history.

| Step | Level | Case | DevOps ID | Test | Needs | Note |
|---|---|---|---|---|---|---|
| 9.1 | Core | TC-VIS-030 | 2351 | Show only compatible items when the filter is enabled |  |  |
| 9.2 | Core | TC-VIS-037 | 2358 | Show the same compatibility in VIS results and the item list |  |  |
| 9.3 | Full | TC-VIS-038 | 2359 | Do not show the tag on items without confirmed compatibility |  |  |
| 9.4 | Core | TC-VIS-046 | 2367 | Show Added to Current WO in green for services in this Work Order |  | Add a compatible item as in TC-VIS-014 |
| 9.5 | Core | TC-VIS-021 | 2342 | Do not create or change customer items from VIS results |  | Take its item count query before TC-VIS-030 |
| 9.6 | Core | TC-VIS-050 | 2371 | Show the completed Work Order in Vehicle History on the next visit |  | Pay the Work Order first, then open the vehicle again |

### Stage 10. Payment

Cash, then card, then the digital methods.

| Step | Level | Case | DevOps ID | Test | Needs | Note |
|---|---|---|---|---|---|---|
| 10.1 | Core | TC-WO-071 | 2249 | Selling a service does not move stock |  | Stock query for the service line of the TC-WO-040 invoice |
| 10.2 | Core | TC-WO-043 | 2228 | Pay one invoice with Cash and Credit Card |  | Cash and Credit Card |
| 10.3 | Core | TC-DRW-003 | 2865 | Open the drawer only for cash with mode 'Open when payment method is cash' | Drawer, Setting | One cash and one card sale |
| 10.4 | Core | TC-DRW-004 | 2866 | Never open the drawer with mode 'Not opened' | Drawer, Setting | Restore the drawer mode after it |
| 10.5 | Core | TC-PM-002 | 2486 | Each new payment method card shows its icon |  |  |
| 10.6 | Core | TC-PM-020 | 2504 | Holder Mobile Number rejects letters and a too short number |  | Invalid mobile number first |
| 10.7 | Core | TC-PM-026 | 2510 | POS Dashboard Cash tab lists the new methods with their amounts |  | Note the Cash tab before paying |
| 10.8 | Core | TC-PM-017 | 2501 | Pay with each new method using the required fields only |  |  |
| 10.9 | Core | TC-PM-022 | 2506 | Arabic text and special characters in the detail fields are saved as typed |  |  |
| 10.10 | Core | TC-PM-028 | 2512 | Executive Summary after an invoice paid with a new method |  | Note the Executive Summary before paying |
| 10.11 | Core | TC-PM-023 | 2507 | Two different digital methods on one invoice are not allowed |  |  |
| 10.12 | Core | TC-PM-024 | 2508 | Split one invoice between a new method and Cash |  |  |

### Stage 11. Invoice, printing and sharing

Check, print and send a paid invoice.

| Step | Level | Case | DevOps ID | Test | Needs | Note |
|---|---|---|---|---|---|---|
| 11.1 | Core | TC-SOC-039 | 2074 | Documents are not printed automatically | Setting | Share Option Configurations, Sales Invoice, Hard Copy: Auto print off before paying; restore it after the case |
| 11.2 | Core | TC-VCL-009 | 2798 | Print a voucher with the template of its type | Printer |  |
| 11.3 | Full | TC-SOC-040 | 2075 | Share a document by Email |  | Customer with an email the tester can open |
| 11.4 | Core | TC-DSH-010 | 2950 | Save & Send the entered mobile to the customer | Phone | Sends a real SMS; test customer only |
| 11.5 | Core | TC-DSH-017 | 2957 | Keep the document status unchanged after sharing |  | After printing and sending |
| 11.6 | Core | TC-SOC-047 | 2082 | Message when the default printer is unavailable | Printer | Unplug the printer; plug it in again after it |

### Stage 12. Service reminder sticker

Uses the items configured in stage 3.

| Step | Level | Case | DevOps ID | Test | Needs | Note |
|---|---|---|---|---|---|---|
| 12.1 | Core | TC-SST-012 | 1990 | List only configured items from the Work Order cart | Printer |  |
| 12.2 | Core | TC-SST-032 | 2010 | Print a mileage-only sticker without inventing a date | Printer |  |
| 12.3 | Core | TC-SST-029 | 2007 | Calculate the next date for a period in days | Printer |  |
| 12.4 | Core | TC-SST-034 | 2012 | Request the current mileage when it is missing | Printer |  |
| 12.5 | Core | TC-SST-047 | 2025 | Use the product value over the service value in a package | Printer |  |
| 12.6 | Core | TC-SST-049 | 2027 | Apply the minimum interval in a package | Printer |  |
| 12.7 | Full | TC-SST-018 | 1996 | Show a message when the Work Order has no eligible items | Printer |  |
| 12.8 | Full | TC-SST-027 | 2005 | Block printing of an unconfigured item when manual entry is not allowed | Printer | Same Work Order as TC-SST-018 |
| 12.9 | Core | TC-SST-039 | 2017 | Do not print stickers automatically when Auto print is off in Share Options | Printer, Setting | Same setting: Auto print off. Restore it after the case |

### Stage 13. Void and return

Undo sales after the normal sales are done.

| Step | Level | Case | DevOps ID | Test | Needs | Note |
|---|---|---|---|---|---|---|
| 13.1 | Core | TC-WO-072 | 2250 | Voided WO does not move stock |  | Void a Work Order that has a product |
| 13.2 | Core | TC-WO-073 | 2251 | Returning a product puts it back in stock |  | Sell and return the run's product (50.00 or less), so the limit does not block it |
| 13.3 | Core | TC-PM-029 | 2513 | Return of an invoice paid with a new method is refunded in Cash only |  | Invoice of 50.00 or less paid with a digital method |

### Stage 14. Portal check of the run

The same documents, seen from the Portal.

| Step | Level | Case | DevOps ID | Test | Needs | Note |
|---|---|---|---|---|---|---|
| 14.1 | Core | TC-WO-081 | 2255 | Voided WO shows Cancelled in the portal | Portal | Work Order voided in TC-WO-072 |
| 14.2 | Core | TC-WO-084 | 2258 | Return made in the app appears in the portal | Portal | Return of TC-WO-065 |
| 14.3 | Core | REG-PRT-003 | 2269 | Return invoice report layout | Portal | Same return |

### Stage 15. POS Dashboard

All documents of the run exist now, so each figure is checked once against the database.

| Step | Level | Case | DevOps ID | Test | Needs | Note |
|---|---|---|---|---|---|---|
| 15.1 | Core | TC-POS-007 | 1892 | Exclude ineligible documents from Overview Daily Sales |  |  |
| 15.2 | Core | TC-POS-013 | 1898 | Count today's confirmed invoices and fully paid invoices |  |  |
| 15.3 | Full | TC-POS-009 | 1894 | Show New Sales when yesterday is zero and today is positive |  | Possible only when the day before the run had no sales |
| 15.4 | Core | TC-POS-017 | 1902 | Count today's Work Orders by current status |  | Overview: Work Orders |
| 15.5 | Core | TC-POS-071 | 1918 | Count Work Orders by creation date and current status |  |  |
| 15.6 | Core | TC-POS-074 | 1921 | Calculate Cash Sales Balance and Cash Refunds Balance, including split payments |  |  |
| 15.7 | Core | TC-POS-023 | 1908 | Exclude electronic sales and electronic refunds from physical cash |  |  |
| 15.8 | Core | TC-POS-027 | 1912 | Calculate payment-method distribution from actual confirmed collections |  |  |
| 15.9 | Core | TC-POS-034 | 1929 | Calculate Output VAT net of sales-return VAT |  |  |
| 15.10 | Core | TC-POS-035 | 1930 | Calculate Input VAT net of purchase-return VAT |  | Note Input VAT first, then submit a Purchase Invoice in MAC1 on the run day (Operations, Purchase Invoice: Air Filter 041, 100.00 + VAT 15.00, as in Run 84). Check with G-REG2 |
| 15.11 | Core | TC-POS-036 | 1931 | Calculate Net VAT Payable |  | Output VAT minus Input VAT |
| 15.12 | Full | TC-POS-029 | 1924 | Calculate current Inventory Value |  |  |
| 15.13 | Core | TC-POS-043 | 1939 | Calculate Sales Total Sales, Net Sales, and invoice count |  | Sales tab |
| 15.14 | Full | TC-POS-046 | 1942 | Calculate Refund Amount and Return Rate using return date |  |  |
| 15.15 | Full | TC-POS-079 | 1949 | Verify Items and Method values for multi-quantity, multi-line, and split-paid documents |  |  |
| 15.16 | Full | TC-POS-078 | 1948 | Include documents on the boundary dates of a custom range |  |  |
| 15.17 | Core | TC-POS-058 | 1961 | Calculate Total Payment Received and payment-method breakdown |  | Cash tab |
| 15.18 | Core | TC-POS-086 | 1966 | Apply Cash tab period controls and reject an invalid range |  |  |
| 15.19 | Core | TC-POS-019 | 1904 | Classify Overview inventory stock states |  | Inventory |
| 15.20 | Core | TC-POS-063 | 1968 | Classify Inventory stock at minimum, zero, negative, and normal levels |  | Inventory tab |
| 15.21 | Full | TC-POS-087 | 1972 | Exclude inactive items from Inventory counts, value, and grid |  | Search Air Filter 039 (Cancelled, 50 in stock on 23/12/2026). Check with G-REG1 |

### Stage 16. Reports

The reports must agree with the dashboard figures of stage 15.

| Step | Level | Case | DevOps ID | Test | Needs | Note |
|---|---|---|---|---|---|---|
| 16.1 | Core | TC-RPE-003 | 2919 | Daily Sales report: summary and details |  |  |
| 16.2 | Core | TC-RPE-002 | 2918 | Invoice report: filters, columns and split payments |  |  |
| 16.3 | Core | TC-WOR-003 | 2937 | Match the WO Detail report count and totals with the database |  |  |
| 16.4 | Core | TC-WOR-005 | 2939 | Match the WO report lines and totals with the WO |  |  |
| 16.5 | Core | TC-RPE-006 | 2922 | Inventory Balance report: opening and closing for the period |  |  |
| 16.6 | Full | TC-RPE-015 | 2931 | Totals cover the whole filtered result and show a no-results message |  |  |
| 16.7 | Full | TC-RPE-013 | 2929 | Reject Date From after Date To |  |  |

### Stage 17. Close the day, then the next day

Leave one Work Order pending before Close Day. The next day is opened on the next date.

| Step | Level | Case | DevOps ID | Test | Needs | Note |
|---|---|---|---|---|---|---|
| 17.1 | Core | TC-CD-025 | 2423 | All payment types in system order |  | Close the run's day; keep the pending Work Order |
| 17.2 | Core | TC-RPE-011 | 2927 | End of Day report: closed by and payment totals |  | End of Day report of the closed day |
| 17.3 | Core | TC-WO-063 | 2245 | Pending WO is completed on the next day | Next day | Open the new day, then complete the pending Work Order |
| 17.4 | Core | TC-POS-075 | 1922 | Reduce Expected Cash Balance by a confirmed cash deposit | Next day | Deposit cash of the day closed in TC-CD-025 |

### Stage 18. Users, OTP and account security

Last on purpose: these cases change users or can lock an account. Never use the run user for wrong passwords.

| Step | Level | Case | DevOps ID | Test | Needs | Note |
|---|---|---|---|---|---|---|
| 18.1 | Core | TC-SST-051 | 2029 | Allow sticker printing only with the Print Service Sticker permission | User Role, Setting | Deny the sticker permission for Branch Manager, test, restore at once |
| 18.2 | Full | TC-MIL-010 | 2911 | Not offer override to a user without the permission | User Role, Setting | Workorder allowed, mileage override on Deny for Branch Manager, test, restore at once |
| 18.3 | Core | TC-USR-012 | 2663 | Accept, reject or ignore a join request from the notification | Second user |  |
| 18.4 | Core | TC-USR-008 | 2659 | Block a user and stop their access | User Role | Unblock Role at the end |
| 18.5 | Core | TC-CUS-009 | 2746 | Change the mobile number after a valid OTP | OTP |  |
| 18.6 | Core | TC-SGN-001 | 2588 | Log in with a registered mobile number and OTP | OTP |  |
| 18.7 | Full | TC-SGN-016 | 2603 | Reject an OTP after its expiry time | OTP |  |
| 18.8 | Core | TC-SGN-019 | 2606 | Change the password and log in with the new one | Second user | Test user only, not the shared QA user |
| 18.9 | Full | TC-GDB-017 | 2628 | Require the admin PIN before Remove Company |  | Cancel at the end; the company must stay |
| 18.10 | Full | TC-ABT-013 | 2582 | Open the About screen while the application is offline | Network off | Run at the PC, not over remote desktop |
| 18.11 | Full | TC-SGN-009 | 2596 | Show the forgot-password warning after 3 failed password attempts | Second user | Use usernot, never m98 or Role. Locks the account, so it is the very last case |
