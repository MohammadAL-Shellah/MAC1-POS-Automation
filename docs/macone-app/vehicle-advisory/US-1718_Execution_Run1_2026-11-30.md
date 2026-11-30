# US-1718 Vehicle Advisory (VIS): Execution run 1

| Item | Value |
|---|---|
| Date | 2026-11-30 |
| Build | MAC1 1.2.532 (System & Devices > About), DB and API 2026.11.30.1 |
| Company and branch | QA - Company, Alshellah |
| Vehicle | 1111BBB NISSAN NAVARA 2019, VIN VSKVD3C4XKA111192 |
| Documents created | WO TO_11000248 (paid 97.75 Cash, Battery 70Ah x1), WO TO_11000249 (empty, saved as draft) |
| Scope | The 22 cases without Needs Clarification |
| DevOps Test Run | Run 83 on plan 1882, suite 2321: 16 Passed, 2 Inconclusive (015, 049); 4 not run left without a result. Screenshots attached to every result and, as reference images, to the 18 Test Cases |
| Screenshots | QA-Database-Reference/Screenshots/US-1718-Vehicle-Advisory-VIS/ (annotated), raw/ (originals) |
| DB checks | Section C of US-1718-Vehicle-Advisory-VIS.sql, run from the file in SSMS (qadb.minerets.com,55009, ReadUser, QA - Company database) on 2026-11-30; all Verified |

## 1. Results

| Case | DevOps | Result | Evidence and notes |
|---|---|---|---|
| TC-VIS-001 | 2322 | Passed | Vehicle Advisory in the Cart Actions menu. No DB impact |
| TC-VIS-003 | 2324 | Passed | VIS opened directly, no VIN prompt; header 1111BBB NISSAN NAVARA - 2019. C1 and C1b: VIN VSKVD3C4XKA111192, NISSAN, NAVARA, 2019 |
| TC-VIS-012 | 2333 | Passed | Add + beside Battery 70Ah (1520865F0E) and engine oil - f (8847). C2: both codes exist exactly once in InvItem |
| TC-VIS-014 | 2335 | Passed | Added once, qty 1, 97.75; Total 97.75 = 85.00 + Tax 12.75. Button changes to Remove. C4: one SalWorkOrderItem row, Battery 70Ah, qty 1 |
| TC-VIS-015 | 2336 | Needs Investigation | VIS shows Remove after Add, so a second Add is impossible; the item list adds qty +1 (qty 2, 195.50). Remove in VIS deletes the whole line even at qty 2, with no confirmation. Business question e-20261130-054 |
| TC-VIS-016 | 2337 | Not Run | Needs a customer item with a similar name and different code (Portal preparation) |
| TC-VIS-018 | 2339 | Not Run | Needs an ineligible compatible item (inactive, other branch or no price) prepared in the Portal |
| TC-VIS-021 | 2342 | Passed | C3: 507 items before and 507 after a VIS session on TO_11000249; C2 rows unchanged |
| TC-VIS-023 | 2344 | Passed | Cart empty and Total 0.00 before and after closing VIS. C4: no extra line saved (TO_11000248 has only the Battery line, TO_11000249 none) |
| TC-VIS-027 | 2348 | Not Run | Disconnecting the network may cut the remote session; needs the tester's go-ahead |
| TC-VIS-028 | 2349 | Passed | Four quick clicks open one screen; one Back returns to the WO with an empty cart |
| TC-VIS-029 | 2350 | Passed | Filter Items panel with Compatible with the vehicle (off), Reset and Apply |
| TC-VIS-030 | 2351 | Passed | Filter on: only Battery 70Ah, tagged Compatible. C2: code 1520865F0E matches the VIS item |
| TC-VIS-031 | 2352 | Passed | Compatible + In Stock gives Battery 70Ah; switching Compatible off keeps In Stock (out-of-stock QA_SST Engine Oil not listed) |
| TC-VIS-032 | 2353 | Passed | Compatible + Price 90-100 + In Stock + Product + search Batt gives Battery 70Ah; Price 100-200 gives No items found |
| TC-VIS-036 | 2357 | Passed | Compatible tag on Battery 70Ah in the filtered and the full list |
| TC-VIS-037 | 2358 | Passed | VIS compatible list and filtered item list both contain only Battery 70Ah |
| TC-VIS-038 | 2359 | Passed | No tag on Battery 45Ah, 60Ah, 90Ah, Car Wash, Tire - Item |
| TC-VIS-042 | 2363 | Not Run | Needs a vehicle with no previous Work Orders |
| TC-VIS-046 | 2367 | Passed | RService in cart shows Added to Current WO in green |
| TC-VIS-049 | 2370 | Needs Investigation | Paid 97.75 Cash. Qty 50 to 49. Invoice INV - TO_11000173 linked (C5). Sales, Net and VAT match. The sale is costed 55.00 (C5 line cost, C6 out movement, C7 single batch cost), so Gross Profit 30.00 is right. Stock Value fell only 10.00: the Branch Store stock came in at 10.00 (C6). The Inventory Value formula is the open story 214 item (knowledge base section 5 item 6), not a VIS behaviour. Question e-20261130-055 |
| TC-VIS-050 | 2371 | Passed | New WO TO_11000249: Vehicle History shows TO_11000248 on top, 30 Nov 2026, 97.75, Battery 70Ah, m.alshellah. C8: the list equals the Submitted WOs (status 2) newest first |

Totals after the DB checks (C1 to C8 and C1b run from the story file in SSMS, 2026-11-30): 16 Passed, 0 Failed, 2 Needs Investigation (TC-VIS-015, 049), 4 Not Run (016, 018, 027, 042).

## 2. Observations (not yet defects)

| # | Observation | Where recorded |
|---|---|---|
| 1 | Maintenance: Car Wash Next date 28 Apr 2273 | Q6 (e-20261126-011), TC-VIS-048 |
| 2 | Maintenance: RService Next date 29 Nov 2028 to 30 Nov 2028 and Next mileage 2,000 km to "-" once it is in the current cart | Q6 |
| 3 | Vehicle History: Kind shows General for products and services alike | Q5 (e-20261126-010) |
| 4 | Cost mismatch: Gross Profit cost 55.00 against stock value drop 10.00 | e-20261130-055 |

## 3. Tester errors during the run (no product impact)

1. TC-VIS-031 first attempt: the filter switch was clicked before the panel had opened; the run was discarded and repeated.
2. TC-VIS-049 first attempt: clicks during a loading redraw added Car Wash and Tire - Item and saved the WO as draft; the cart was cleared and the case repeated from a clean cart.

## 4. Database findings

| # | Finding | Source |
|---|---|---|
| 1 | Vehicle Advisory identifies the vehicle through AutVehicleMake.FitmentMakeRef (125) and AutVehicleModel.FitmentModelRef (2513) | C1b |
| 2 | Vehicle History lists only Submitted Work Orders (status 2); New (1) and Cancelled (3) are left out | C8 against the UI |
| 3 | Battery 70Ah has one default batch for the whole company with cost 55.00, while the Branch Store received its 50 units at 10.00; the sale is costed 55.00 | C5, C6, C7 |
| 4 | A whole-file run happened once by mistake while setting up the selection: every statement in the file is SELECT, so nothing changed | SSMS Messages |
| 5 | While reopening WO TO_11000249, a popup "The vehicle you have chosen already has an open work order" (not visible to UI Automation) caught a click and Car Wash was added; the cart was cleared and the case repeated | Tester note |
