# Release Regression Run 84

| Item | Value |
|---|---|
| Date | 02/12/2026, 16:25 to 21:50 (Asia/Amman) |
| Build | MAC1 1.2.554 (About), Portal / API / DB 2026.12.02.7 |
| Environment | QA - Company, branch Alshellah, terminal TO_11 (M-ALSHELLAH), day TO_11000043 |
| Level | Full: Smoke 24 + Core 55 + Full 22 = 101 cases (Plan 2115) |
| DevOps | Test Run 84: outcomes, comments and annotated screenshots uploaded |
| Evidence | QA-Database-Reference/Screenshots/Regression-Run84-1.2.554 (originals + annotated/), queries R3-R18 in US-214 Section R, R19-R20 in US-1718 |
| Detail per case | Run84_results.tsv |

## 1. Results

| Level | Cases | Passed | Failed | Blocked | Inconclusive | Not run | Paper check pending |
|---|---|---|---|---|---|---|---|
| Smoke | 24 | 21 | 0 | 1 | 0 | 0 | 2 |
| Core | 55 | 42 | 3 | 7 | 2 | 0 | 1 |
| Full | 22 | 13 | 0 | 0 | 3 | 5 | 1 |
| Total | 101 | 76 | 3 | 8 | 5 | 5 | 4 |

## 2. Failed cases

| No | Case | Finding | Bug |
|---|---|---|---|
| 2.1 | TC-POS-019 | Inventory card and tab show Negative 0; DB has 25 negative item/store rows (e.g. Back Break -30 in Branch - 2), the Branch - 2 rows are missing | Existing draft e-20261125-004 (its DevOps link 2300 is a different bug) |
| 2.2 | TC-POS-063 | Same cause: negative rows not classified | Same as 2.1 |
| 2.3 | TC-SST-034 (Core) | WO without mileage: sticker screen only says "Enter the current mileage" and gives no place to enter it | New draft e-20261202-018 |

## 3. New findings (bug drafts, not on DevOps)

| No | Draft | Title | Severity |
|---|---|---|---|
| 3.1 | e-20261202-013 | Overview stays on Loading after Share Done on a paid WO; app restart needed (seen once) | 2 - High |
| 3.2 | e-20261202-014 | After payment, closing Share Options with X leaves the paid WO as an open cart that accepts a second payment on screen (no second invoice in DB) | 2 - High |
| 3.3 | e-20261202-017 | Customer price list lost after deleting another WO tab: catalog and new lines use the branch price | 2 - High |
| 3.4 | e-20261202-012 | Paying the shown total leaves 0.002 / 0.000001 due; extra Confirm clicks needed (seen twice) | 3 - Medium |
| 3.5 | e-20261202-016 | Add a new vehicle: Create does nothing and shows no message when Engine is empty | 3 - Medium |
| 3.6 | e-20261202-018 | Sticker: no place to enter missing mileage (TC-SST-034) | 3 - Medium |
| 3.7 | Question e-20261202-015 | Discount display: cart shows Discount 8.70 (net) and Sub-total 86.96; cases expect 10.00 and 78.26 | Business question |

## 4. Blocked, inconclusive and not run

| No | Case | Status | Reason |
|---|---|---|---|
| 4.1 | REG-APP-002, TC-WO-063, TC-POS-075 | Blocked | Close Day needs an Admin PIN; day TO_11000043 left open, WO TO_11000273 pending |
| 4.2 | TC-SST-051 | Blocked | User 'usernot' has no Workorder access at all; needs a user with WO access but without the sticker permission |
| 4.3 | TC-SST-047, 049 | Blocked | QA_SST Oil Package not in the WO catalog; Full Oil Package does not exist |
| 4.4 | TC-SOC-047 | Blocked | Sales Invoice share setup cannot be saved ("SMS can have only one layout"), so the default printer could not be switched to an unavailable one |
| 4.5 | REG-PRT-003 | Blocked | No report action for Sales Return in Portal 2026.12.2.7 |
| 4.6 | TC-WO-022, 033 | Inconclusive | Discount display (question 3.7); calculation and VAT are correct in the DB |
| 4.7 | TC-POS-029, 046, TC-SST-027 | Inconclusive | Inventory Value formula (e-20261130-055), Return Rate 49.7% not reproducible, manual sticker entry allowed by the current setting |
| 4.8 | TC-SST-013, 037, 038, 041 | Paper check | Stickers printed on POS-80C; the user checks the paper and whether stickers print automatically after the invoice |
| 4.9 | TC-POS-009, 078, 087, TC-SST-022, TC-SOC-040 | Not run | Need a zero-sales day, multi-day data, an inactive item, a printer change on a shared document, a customer email inbox |

## 5. Executive Summary and stock checks

| Transaction | Daily Sales | Output VAT | Gross Profit | Stock | Inventory Value |
|---|---|---|---|---|---|
| INV - TO_11000178 600.00 Cash | +600.00 | +78.26 | +466.74 (cost 55.00) | Tire -1 at 55.00 | -34.43 (expected -55.00) |
| RTN - TO_11000026 600.00 Cash | -600.00 | -78.26 | back to 181.74 | Tire +1 at 55.00 | +45.65 |
| PR - TO_11000005 100.00 + 15.00 | none | Input VAT +15.00, Net VAT 49.86 | none | Air Filter 041 +2 base units at 50.00 | +95.64 (expected +100.00) |

All other figures (Daily Sales, Net Sales, Output/Input VAT, payment methods, Expected Cash deltas, WO counts) matched the database to the halala.

## 6. Data left in QA

| Item | State |
|---|---|
| Customer QA_REG84 Customer, vehicles 8484RGB (Portal) and 8585RGB (app) | Created for REG-INT-001 and TC-WO-004 |
| Printers QA PDF Printer (OneNote) and QA FAKE X (removed from Windows, Disconnected) | Registered in MAC1 |
| Cash Deposit Hard Copy | Layout Cash Deposit, printer Microsoft Print to PDF |
| QA_SST Oil Change Service | Reminder now 5,000 km / 6 months (as in the cases); its name was overwritten to "-5000" during a negative test and restored in the Portal at 18:34 |
| Day TO_11000043 | Still open (Close Day needs the Admin PIN); WO TO_11000273 pending |

## 7. Recommendation

Go with conditions. Smoke passed except the Open Day case (blocked by the Admin PIN) and the paper checks; the main sale, payment, invoice, return, stock, Portal and Sync flows work and match the database. Before release, decide on the three High drafts (3.1 to 3.3) and confirm the paper checks. Inventory Negative rows (2.1) and the rounding remainder (3.4) are known or low risk but should be planned.
