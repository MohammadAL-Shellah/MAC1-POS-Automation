# US-1718 Vehicle Advisory (VIS) in Work Order: QA Report after Run 1

| Item | Value |
|---|---|
| Date | 1 December 2026 |
| Build | MAC1 1.2.532 (System & Devices, About) |
| Environment | QA - Company; SQL Server qadb.minerets.com,55009, database MacOne_255b989c... |
| Test vehicle | 1111BBB, NISSAN NAVARA 2019 |
| Azure DevOps | Plan 1882, suite 2321, cases 2322 to 2372, Test Run 83, QA Task 2303 |
| Overall status | **Partially Verified**. Not ready to close: 33 cases are not executed, 15 business questions are open |

## 1. Story

| Item | Value |
|---|---|
| ID | 1718 |
| Title | myShop POS - Vehicle Advisory (VIS) in Work Order |
| Scope | VIS screen in the WO (compatible items, Vehicle History, Maintenance), Compatible with the vehicle filter, compatibility tag |
| Out of scope | License validation, license messages and the usage limit (Development field: license not supported now) |

## 2. Acceptance Criteria coverage

| AC | Scenario | Cases | Status |
|---|---|---|---|
| AC-01 | Vehicle selected, VIS opens | 003, 010 | Partially Verified (003 Passed; 010 waits) |
| AC-02 | No valid license | | Not Applicable (out of scope) |
| AC-03 | Compatible products retrieved | 011 | Not Tested (waits for Q2, Q8) |
| AC-04 | External products cannot be added | 013, 020 | Not Tested (waits for Q2, Q7) |
| AC-05 | Customer products can be added | 012, 014, 015 | Partially Verified (012, 014 Passed; 015 Needs Investigation) |
| AC-06 | Filter enabled | 030 | Passed |
| AC-07 | Filter disabled | 031 | Passed |
| AC-08 | Compatibility indicator | 036, 037, 038 | Passed |
| AC-09 | Missing in the story | | Needs Clarification (Q11) |
| AC-10 | Vehicle changes | 039, 040 | Not Tested |
| AC-11 | Fitment request fails | 024 to 027 | Not Tested (Q13; 027 needs approval) |
| AC-12 | Usage recorded | 051 | Needs Clarification (Q1) |
| AC-13 | WO eligibility rules still apply | 018 | Not Tested (data preparation) |
| AC-14 | Filter combined with other filters | 032 | Passed |

## 3. UI results (Run 83)

| Result | Count | Cases |
|---|---|---|
| Passed | 16 | 001, 003, 012, 014, 021, 023, 028, 029, 030, 031, 032, 036, 037, 038, 046, 050 |
| Failed | 0 | |
| Needs Investigation (Inconclusive) | 2 | 015, 049 |
| Not Run | 4 | 016, 018, 027, 042 |
| Not executed, waiting for business answers | 29 | see the regression plan, section 8.17 |

## 4. Database results

| Query | Check | Result |
|---|---|---|
| C1, C1b | Vehicle row, make and model with fitment references | Verified: VIN VSKVD3C4XKA111192, NISSAN (FitmentMakeRef 125), NAVARA (FitmentModelRef 2513) |
| C2 | VIS item codes exist in InvItem | Verified: 1520865F0E and 8847, one row each |
| C3 | Item count before and after VIS | Verified: 507 and 507 |
| C4 | WO lines | Verified: one line after Add, none after closing without Add |
| C5 to C7 | Invoice, cost, store transaction, batch | Verified: invoice INV - TO_11000173, cost 55.00, quantity 50 to 49 |
| C8 | Vehicle History source | Verified: Submitted WOs of the vehicle, newest first |

## 5. Related screens and tables

| Screen | Tables |
|---|---|
| WO, Cart Actions, Vehicle Advisory | SalWorkOrder, AutVehicle, AutVehicleMake, AutVehicleModel |
| VIS Compatible Items, Add | InvItem, SalWorkOrderItem |
| Vehicle History | SalWorkOrder (status 2), SecSystemUser |
| Payment and invoice | SalWorkOrderInvoice, SalInvoice, SalInvoiceItem, SalInvoiceItemCost |
| Stock and POS Dashboard | InvStoreTransaction, InvItemBatch, InvItemBatchCost |

## 6. Confirmed relationships

Knowledge base section 5 items 17, 19, 21 and 22 are Partially Verified (item code match, Vehicle History source, fitment references, sale cost from the item batch). None is fully Verified yet.

## 7. Regression

Added to the regression plan, section 6.8: Smoke 3, Core 11, Full 2, Excluded 35. Added to the DevOps suites of Test Plan 2115 on 1 December 2026 with approval. Areas to recheck on each release: WO item selection and filters, WO totals, and the stock chain after payment.

## 8. Evidence

| Item | Location |
|---|---|
| Screenshots | QA-Database-Reference/Screenshots/US-1718-Vehicle-Advisory-VIS (annotated, raw originals in raw/) |
| SQL file | QA-Database-Reference/Database-Queries/US-1718-Vehicle-Advisory-VIS.sql |
| Run results | US-1718_Execution_Run1_2026-11-30.md, Test Run 83 |
| QA Task | 2303, results and screenshots under each requirement line |

## 9. Failed, blocked and unverified items

| No | Item | Reason |
|---|---|---|
| 1 | TC-VIS-015 | After Add only Remove is offered, and Remove deletes the whole line even at qty 2 without confirmation. Expected behaviour unclear |
| 2 | TC-VIS-049 | Stock Value fell 10.00 while the sale cost is 55.00 (Inventory Value formula, story 214) |
| 3 | TC-VIS-016, 018, 042 | Test data not prepared |
| 4 | TC-VIS-027 | Approval to disconnect the network |
| 5 | 29 cases | Business answers |

## 10. Risks and open questions

1. Open questions: Q1 to Q13 (e-20261126-006 to 018), plus e-20261130-054 and 055.
2. The fitment service could not be made to fail in QA, so error handling is untested (Q13).
3. Item matching by code is checked only for exact codes (Q7).
4. Item cost and Inventory Value use different costs. This can affect Gross Profit and Stock Value reporting.

## 11. Recommendation

Do not close the story yet. Get the business answers, prepare the missing data, run the 33 remaining cases, and decide 015 and 049.
