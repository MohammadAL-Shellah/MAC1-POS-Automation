# US-2469 myShop POS - Add a new payment method (Manual): QA Report

| Item | Value |
|---|---|
| Story | 2469, myShop POS - Add a new payment method (Manual), developer Haitham Tarakhan; Resolved on 08/12, back to Active on 09/12 with new scope (rev 14 and 15, see section 4); Resolved again on 10/12 and Closed by the tester on 10/12/2026 15:18 |
| QA Task | 2479 (evidence line by line, rev 16 after run 88, Closed) |
| Test cases | Plan 1882 "MAC1 - POS", suite 2482: TC-PM-001 to TC-PM-030 (work items 2485 to 2514) and TC-PM-031 to 038 (2523 to 2530, added 10/12/2026) |
| Test Runs | 85 (08/12/2026 14:27 to 14:52, quick check mapped to the cases), 86 (08/12/2026 16:15 to 17:35), 87 (10/12/2026 11:15 to 11:30, scope change) and 88 (10/12/2026 17:03 to 17:47, the 9 cases left) |
| Build | MAC1 1.2.577 (build 917), Portal / API / DB 2026.12.08.3; scope change checked on MAC1 1.2.584, Portal / API / DB 2026.12.10.1 (10/12/2026); run 88 on MAC1 1.2.586 (build 926), Portal / API / DB 2026.12.10.6 |
| Environment | QA - Company, branch Alshellah, terminal TO_11, customer Mohammad Alshellah, vehicle 1111AAA (BMW M5), service Car Wash 100.00; run 88: customer Mohammad Al-Khatib, vehicle 5281DRB (KIA SPORTAGE 2023) |
| SQL file | QA-Database-Reference/Database-Queries/US-2469-Manual-Payment-Methods.sql, Q1 to Q19, all Verified |
| Screenshots | QA-Database-Reference/Screenshots/US-2469-Manual-Payment-Methods/ (run 85 at the top level, run 86 in run2/, run 87 in run3-credit-card-2026-12-10/, run 88 in run4-2026-12-10/, annotated copies in each annotated/) |
| Tester | Mohammad Al Shellah |
| Date | 08/12/2026 to 10/12/2026 (report written 09/12/2026, updated 10/12/2026 after run 88) |

## 1. Screen to database mapping

### 1.1 Screens and actions

| No | Screen | Action | Tables written or read | How the database changes |
|---|---|---|---|---|
| 1.1.1 | MAC1 Payment (Work Order payment) | Choose Tabby, Tamara, MISPay, stc Qitaf, Al Rajhi Mokafaa or Tasheel, fill the detail fields, Confirm Payment | SalInvoice, SalInvoiceReceipt, SalInvoiceReceiptInvoice, SalInvoiceReceiptPayment | One invoice and one receipt per Work Order; one SalInvoiceReceiptPayment line per method used, PaymentMethodID 6 to 11, PaymentAmount, PaymentInfoJson with the filled fields only |
| 1.1.2 | MAC1 Payment | Split between two methods (new + new, new + Cash) | SalInvoiceReceiptPayment | Two lines in the same receipt; receipt total = sum of lines = invoice total |
| 1.1.3 | MAC1 Payment | Delete a payment line before the invoice is completed | none | The deleted line is never written; the invoice keeps only the remaining lines |
| 1.1.4 | MAC1 Payment | Confirm with a required field empty or an invalid value (email, points) | none | Message shown, nothing written |
| 1.1.5 | MAC1 Full Return | Return an invoice paid with a new method | SalReturn, SalReturnReceiptReturn, SalReturnReceipt, SalReturnReceiptPayment | Refund line with PaymentMethodID 1 (Cash); the original new-method line is not touched |
| 1.1.6 | MAC1 POS Dashboard, Cash and Overview | Read | SalInvoiceReceiptPayment, SalReturnReceiptPayment, GenLkpPaymentMethod, SalInvoice | Read only |

### 1.2 Keys and links (from sys.foreign_keys, 08/12/2026)

| From | To | Constraint |
|---|---|---|
| SalInvoiceReceiptPayment.PaymentMethodID | GenLkpPaymentMethod.ID | FK_SalInvoiceReceiptPayment_GenLkpPaymentMethod |
| SalInvoiceReceiptPayment.InvoiceReceiptID | SalInvoiceReceipt.ID | FK_SalInvoiceReceiptPayment_SalInvoiceReceipt |
| SalInvoiceReceiptInvoice.InvoiceID / InvoiceReceiptID | SalInvoice.ID / SalInvoiceReceipt.ID | FK_SalInvoiceReceiptInvoice_SalInvoice, FK_SalInvoiceReceiptInvoice_SalInvoiceReceipt (linking table) |
| SalReturnReceiptReturn.ReturnID / ReturnReceiptID | SalReturn.ID / SalReturnReceipt.ID | FK_SalReturnReceiptReturn_SalReturn, FK_SalReturnReceiptReturn_SalReturnReceipt (linking table) |
| SalReturnReceiptPayment.PaymentMethodID / ReturnReceiptID | GenLkpPaymentMethod.ID / SalReturnReceipt.ID | FK_SalReturnReceiptPayment_GenLkpPaymentMethod, FK_SalReturnReceiptPayment_SalReturnReceipt |
| SalReturn.InvoiceID | SalInvoice.ID | No FK constraint (logical link, confirmed by records) |

### 1.3 Indirect changes and other screens

| No | Where | Effect of a payment with a new method | Checked |
|---|---|---|---|
| 1.3.1 | Cash tab, Payment Methods | The method row Received and Net go up; Net Electronic Payments Received goes up | TC-PM-026, Q4 |
| 1.3.2 | Cash tab, register | Cash Sales Balance and Expected Cash Balance do not change | TC-PM-027 |
| 1.3.3 | Overview, Executive Summary | Daily Sales, Net Sales, Gross Profit and Output VAT go up by the invoice; Inventory Value unchanged (service) | TC-PM-028 |
| 1.3.4 | Overview, Value per payment method | The method appears with its amount | screenshots of TC-PM-027 and 028 |
| 1.3.5 | Full Return | Refund method list: Cash only; Mada and Tabby shown as Not supported (08/12, before Mada became a Credit Card type) | TC-PM-029 |
| 1.3.6 | Stock | No stock movement (service item) | not applicable |
| 1.3.7 | Printed or shared invoice, Close Day counted payments, Portal reports | Not checked | questions PM-6, PM-7 |

UI and database matched for all 15 invoices (INV - TO_11000197 to 211) and the return RTN - TO_11000028.

## 2. Regression impact

| No | Area | Impact | Regression choice |
|---|---|---|---|
| 2.1 | Payment screen (all methods) | New cards and forms on the same screen as Cash, Credit Card (Mada, Visa and Master until 09/12, now its card types) and Hala | Smoke TC-PM-011, Core TC-PM-001, 012 to 016 |
| 2.2 | Split payments and receipt totals | New methods mix with the old ones in one receipt | Core TC-PM-023, 024 |
| 2.3 | POS Dashboard (Cash tab, Overview, Executive Summary) | New rows and electronic totals | Core TC-PM-026, 028 |
| 2.4 | Return Invoice | Refund of new-method invoices goes to Cash | Core TC-PM-029 |
| 2.5 | Validations | Required fields, email, Redeemed Points | Full TC-PM-019 on DevOps; 017, 018, 021, 022, 025 kept local |
| 2.6 | Close Day, Portal reports | Not known if they include the new methods | Excluded until PM-7 is answered |

Plan: docs/regression/Regression_Plan.md section 6.9; 13 cases added to Test Plan 2115 on 08/12/2026.

## 3. Final report

### 3.1 Coverage of the story lines

| Story line | Cases | Result |
|---|---|---|
| Add the six methods with their icons [Manual / No integration] | 001, 002, 003, 004 | Methods shown and stored (IDs 6 to 11); icons missing for 4 methods (Bug 2483) |
| The user can enter details per method | 017, 023, 024, 025 | Passed |
| A. Tabby fields | 005, 011, 018, 019 | Passed |
| B. Tamara fields | 006, 012, 018, 019, 020 | Passed except mobile format (Bug 2484) |
| B. Tamara order ID retrieval | none | Not applicable: manual method, no integration |
| C. MISPay fields | 007, 013, 018, 019 | Passed |
| D. stc Qitaf fields, Redeemed Points | 008, 014, 019, 021 | Passed |
| E. Al Rajhi Mokafaa fields | 009, 015, 019, 023 | Passed |
| F. Tasheel fields | 010, 016, 018, 019, 022 | Passed |
| Integration (Cash tab, cash drawer, Executive Summary, return, offline) | 026 to 030 | Passed except 030 (not run) |

### 3.2 Results

| Status | Cases |
|---|---|
| Passed | 27 |
| Failed | 2: TC-PM-002 (Bug 2483), TC-PM-020 (Bug 2484) |
| Blocked | 0 |
| Not Tested | 1: TC-PM-030 (offline, needs the network switched off by the tester) |
| Needs Clarification | Questions PM-1 to PM-7 (do not block the passed cases) |

### 3.3 UI results
All six methods open their own form with the fields of the story and the required marks; validation messages "Holder name is required", "Holder mobile number is required", "Please enter a valid email address." and "Redeemed points must be a whole number." appear and block the payment. The payment line shows the method, holder name and mobile. Deleting a payment line asks no confirmation.

### 3.4 Database results
Every payment line has the right PaymentMethodID and amount; PaymentInfoJson holds exactly the filled fields with the typed values (Arabic stored as unicode escapes, Redeemed Points as text); Paid = Total and Remaining = 0 for every invoice; the return is refunded with Cash (PaymentMethodID 1).

### 3.5 Related screens and tables
See section 1. Confirmed relationships are in QA-Database-Reference/Relationship-Knowledge-Base.md section 3 rows 2, 6, 7, 12, 13 and flows 3 and 4.

### 3.6 Evidence
QA Task 2479 (line by line), Test Runs 85 and 86 (screenshots on every result), Test Case attachments (reference images), SQL file Q1 to Q10, screenshot folder above.

### 3.7 Failed, blocked and unverified items

| No | Item | Status |
|---|---|---|
| 3.7.1 | Bug 2483: Tabby, Tamara, Tasheel and stc Qitaf show no icon | Failed, open |
| 3.7.2 | Bug 2484: Holder Mobile Number accepts letters and one digit | Failed, open; expected format waits for PM-1 |
| 3.7.3 | TC-PM-030 offline payment and sync | Not Tested |
| 3.7.4 | Printed or shared invoice content, Close Day, Portal reports | Not checked (PM-6, PM-7) |

### 3.8 Risks and open questions

| No | Item |
|---|---|
| 3.8.1 | PM-1 mobile format, PM-2 email format (the app already validates email), PM-3 Redeemed Points 0, negative and maximum, PM-4 maximum field length, PM-5 amount above the remaining, PM-6 details on the printed invoice, PM-7 Close Day and Portal reports |
| 3.8.2 | Outside this story, seen during the runs (bug drafts on the QA dashboard): closing Share Options after a payment with X or the back arrow e-mails the invoice; the dashboard stayed on Loading after that panel twice and MAC1 had to be restarted |
| 3.8.3 | Al Rajhi Mokafaa sits on a third row of the methods grid and needs scrolling (question 4.1 in the Task) |

### 3.9 Recommendation
**Final, 10/12/2026 after run 88: Needs Clarification (see section 5.6).** 37 of 38 cases passed, none failed. Earlier: **Re-test needed (scope changed, see section 4).** Bugs 2483 and 2484 were Closed on 09/12/2026. Recommendation of 08/12, kept for the record: **Failed (2 bugs open).** The core of the story works: all six methods are saved with their details, split, removal, dashboard figures and the Cash-only refund behave as expected. Close the story only after Bugs 2483 and 2484 are fixed and TC-PM-002 and TC-PM-020 pass on a new build; run TC-PM-030 when the network can be switched off.

## 4. Scope change of 09/12/2026 (story rev 14 and 15), checked 10/12/2026

### 4.1 What changed in the story

| No | Change | Source |
|---|---|---|
| 4.1.1 | "Replace Visa to be Credit card (Manual), this method will have Multi card type as visa, master, Mada." | Rev 14, Banan H. Al Rahamneh, 09/12 |
| 4.1.2 | "Add validation on multi digital payment (not allowed)" | Rev 14 |
| 4.1.3 | "Same digital payment multi time (not allowed / Same as cash)" | Rev 14 |
| 4.1.4 | stc Qitaf: the Redeemed Points field is removed | Rev 15 |
| 4.1.5 | Task 2522 (Mohammad Zaini, 10/12): "Update Reports to display Credit Card types in Payment Methods" | Child task of the story |

### 4.2 What was seen on MAC1 1.2.584 and the Portal (10/12/2026)

| No | Item | Result | Evidence |
|---|---|---|---|
| 4.2.1 | Portal form "Credit Card Type List": Finance > Credit Card Type (FinCreditCardType_ListView); fields Credit Card Type Name (required), Document Type, Document Status; Submitted types Visa, MasterCard, Mada; Test Cancelled | Verified | CC_portal_01 to 03, Q12 |
| 4.2.2 | Payment screen: nine cards (Hala, Al Rajhi Mokafaa, Credit Card, Tasheel, Cash, Tabby, MISPay, Tamara, stc Qitaf), all with icons; no Mada, Visa or Master card | Verified | CC_ui_02 |
| 4.2.3 | Credit Card form: Credit Number *, Type * (list), Transaction Number *; empty numbers show "Credit number is required" and "Transaction number is required" | Verified (empty Type message not checked) | CC_ui_03, CC_ui_05 |
| 4.2.4 | Type list shows only the Submitted Portal types (Visa, MasterCard, Mada), same order; the Cancelled type is not offered | Verified | CC_ui_04 |
| 4.2.5 | WO - TO_11000337 paid 100.00 with Credit Card, Visa, card 4111222233334444, TRX-CC-1001: line "Visa • **** **** **** 4444 • Txn: TRX-CC-1001", invoice INV - TO_11000224 | Verified (UI and DB) | CC_ui_06, CC_ui_07, Q13 |
| 4.2.6 | Database: PaymentMethodID 2 (Credit Card), PaymentInfoJson {CreditCardTypeID (Visa ID), CardNumber "**** **** **** 4444", TransactionNo}; the full card number is not stored; no FK from the JSON to FinCreditCardType | Verified | Q13, KB row 14 |
| 4.2.7 | Lookup now 1 Cash, 2 Credit Card, 3 Al Rajhi Mokafaa, 4 Tasheel, 5 Hala, 6 Tabby, 7 Tamara, 8 MISPay, 9 stc Qitaf (changed 10/12 10:12:34) | Verified | Q11 |
| 4.2.8 | Old lines migrated: Mada 73, MasterCard 75, Visa 55, Test 2 under method 2 with their type; Mokafaa and Tasheel lines of 08/12 now under 3 and 4 | Partially Verified (line by line match with the old method not possible) | Q14, Q15 |
| 4.2.9 | Executive Summary: Daily Sales +100.00, Net Sales and Gross Profit +86.96, Output VAT +13.04, Inventory Value and Expected Cash unchanged | Verified | CC_ui_01, CC_ui_08 |
| 4.2.10 | Dashboard Overview and Cash tab show Credit Card as one method (440.00), not split by type; the Cash Register note still says "Visa, Mada and other electronic payments are excluded from physical cash balance." | Seen, expected behaviour unknown (question PM-10) | CC_ui_08, CC_ui_09 |
| 4.2.11 | Validations 4.1.2 and 4.1.3 | Not tested yet (TC-PM-023, 037) | none |
| 4.2.12 | Test Run 87 (10/12/2026, 1.2.584): TC-PM-001 to 004, 031, 032, 034, 038 Passed (002 = retest of Bug 2483, closed); 033 Not run (empty Type message). Totals over runs 85 to 87: 38 cases, 28 Passed, 1 Failed (020, Bug 2484 closed, retest pending), 9 Not run. QA Task 2479 rev 13 | Recorded | Run 87, Task 2479 |

Screenshots: QA-Database-Reference/Screenshots/US-2469-Manual-Payment-Methods/run3-credit-card-2026-12-10/.

### 4.3 Documents updated on 10/12/2026

US-2469 test cases (TC-PM-001, 003, 004, 008, 014 to 016, 021, 023 changed; TC-PM-031 to 038 added, local only), SQL file Q11 to Q15, query index, Story-Index, Relationship Knowledge Base (rows 2, 12, 14, items 30 to 32), Regression plan 6.9, WO test cases (TC-WO-041 to 043, 047, 048), POS Dashboard test cases, Closing Day TC-CD-025, regression checklists, MAC1 QA assistant app map. Historical run records, exports and old screenshots were not changed.

### 4.4 Open

| No | Item |
|---|---|
| 4.4.1 | PM-8: exact behaviour when the same digital method is added twice ("same as Cash": message or merged line) |
| 4.4.2 | PM-9: should Close Day list Credit Card once or per card type |
| 4.4.3 | PM-10: should the dashboard split Credit Card by type, and should the Cash Register note say Credit Card |
| 4.4.4 | PM-11: which Credit Card fields are required and their format (the story does not list Credit Number and Transaction Number; the app requires both and keeps only the last 4 digits) |
| 4.4.5 | PM-3 (Redeemed Points limits) is obsolete: the field was removed in rev 15 |
| 4.4.6 | Done 10/12/2026 with the user's approval: 16 test cases updated on DevOps (TC-POS-023, 079, TC-WO-041, 042, 043, 047, 048, TC-CD-025, TC-PM-001, 004, 008, 014 to 016, 021, 023), TC-PM-031 to 038 uploaded (2523 to 2530), TC-PM-002 and 020 added to Core suite 2182, QA Task 2479 updated |

## 5. Run 88 and final state (10/12/2026 evening, MAC1 1.2.586)

### 5.1 Run 88 results (Test Run 88, 17:03 to 17:47, vehicle 5281DRB)

| Case | Result | What was checked | Evidence |
|---|---|---|---|
| TC-PM-008 | Passed | stc Qitaf fields: Holder Name, Holder Mobile Number * (country code), Qitaf Member Number, Transaction Reference No., Approval Code, Cashier Notes; no Redeemed Points | R4_ui_02 |
| TC-PM-014 | Passed | stc Qitaf 100.00 with all fields, INV - TO_11000230; method 9, Paid = Total; JSON values as typed | R4_ui_10, R4_ui_11, Q16, Q17 |
| TC-PM-020 | Passed | Retest of Bug 2484: "abcd" cannot be typed, "5" gets "Invalid phone number format", nothing saved | R4_ui_07 to 09, Q17 |
| TC-PM-021 | Passed | No Redeemed Points field; the new payment has no RedeemedPoints key. Old lines of 08/12 were not queried again | R4_ui_02, Q17 |
| TC-PM-023 | Passed | MISPay 60 then Al Rajhi Mokafaa: "Only one payment method besides Cash and Credit Card is allowed per invoice"; 40 paid in Cash, INV - TO_11000231 | R4_ui_13 to 16, Q16, Q18 |
| TC-PM-033 | Passed | No Type: "Card type is required"; empty numbers: "Credit number is required", "Transaction number is required"; nothing saved | R4_ui_03, 04, 06, Q16 |
| TC-PM-035 | Passed | MasterCard (INV - TO_11000234) and Mada (INV - TO_11000235) saved with their CreditCardTypeID; line "Credit Card - Mada"; dashboard Credit Card 1,135.00 | R4_ui_26 to 28, Q16 |
| TC-PM-036 | Passed | Portal type QA_CARD_20261210 added and Submitted, offered after Sync, used once (INV - TO_11000233), Cancelled, gone after Sync; the payment keeps its ID | R4_portal_02 to 05, R4_ui_20 to 25, Q12, Q14 |
| TC-PM-037 | Passed | Al Rajhi Mokafaa 60 then again 40: no message, merged into one line of 100.00 (INV - TO_11000232) | R4_ui_17 to 19, Q16, Q18 |

### 5.2 Totals over runs 85 to 88

| Status | Cases |
|---|---|
| Passed | 37 |
| Failed | 0 |
| Blocked | 0 |
| Not Tested | 1: TC-PM-030 (offline payment, needs the network switched off by the tester) |
| Needs Clarification | Questions PM-1, PM-2, PM-4 to PM-12 (no case blocked by them) |

### 5.3 Behaviour seen on 1.2.586 (Verified on screen and in the database)

| No | Item |
|---|---|
| 5.3.1 | The digital method rule counts Cash and Credit Card apart: one digital method may sit next to Cash and Credit Card; a second one is stopped as soon as it is selected. |
| 5.3.2 | The same digital method again is merged into the existing line (one SalInvoiceReceiptPayment row, amount added); the merged line keeps the fields of the first entry (Q17). |
| 5.3.3 | Holder Mobile Number has a country code picker filled from the customer and is saved with the code (962771367208). |
| 5.3.4 | The Type list shows the logo of each card type; a Portal type without a logo gets a plain card icon. The payment line reads "Credit Card - Mada". |
| 5.3.5 | Card order on the Payment screen: Cash, Credit Card, Hala, Al Rajhi Mokafaa, Tasheel, Tabby, MISPay, Tamara, stc Qitaf. |
| 5.3.6 | Cash Register note: "Credit Card, Hala and other electronic payments are excluded from physical cash balance." The Overview chart still shows one Credit Card value (PM-10). |
| 5.3.7 | Before any payment line exists the summary shows Total Paid = the amount being entered and Remaining 0 (same on 1.2.584); after a line is added the figures are the real ones. Not raised as a bug. |

### 5.4 Integration checks

| No | Check | Result |
|---|---|---|
| 5.4.1 | Executive Summary, 6 invoices of 100.00 | Daily Sales 4,369.99 to 4,969.99 (+600.00); Net Sales 3,839.14 to 4,360.90 (+521.76 = 6 x 86.96); Gross Profit +521.76; Gross Margin 91.40% to 92.43%; Output VAT and Net VAT Payable 530.85 to 609.09 (+78.24 = 6 x 13.04); Input VAT 0; Inventory Value 694,469.24 unchanged |
| 5.4.2 | Cash and payment chart | Expected Cash 17,121.64 to 17,161.64 (+40.00, Cash part of TC-PM-023); chart: Credit Card +300, MISPay +60, Cash +40, Al Rajhi Mokafaa +100, stc Qitaf +100; transactions 27 to 34 (7 lines) |
| 5.4.3 | Stock chain (Q19) | Car Wash is a service: no Stock Out lines and no InvStoreTransaction rows for WO - TO_11000344 to 351; each WO, also the Pending ones, has one Stock Out header with no lines (known question e-20261120-009) |

### 5.5 Bugs

| Bug | Status |
|---|---|
| 2483 icons | Closed 09/12, retest Passed in run 87 |
| 2484 mobile format | Closed 09/12, retest Passed in run 88 |
| 2516 label above a filled field | Closed 10/12; seen working in run 88 |
| 2517 letters in the text fields | Closed 10/12; seen working in run 88 |
| 2520 Close Day pictures | Closed 10/12; not retested in run 88 (TC-CD-025 added to the regression plan as its retest) |
| New bugs | None |

### 5.6 Recommendation and open items
**Needs Clarification.** The story works on 1.2.586 as written; nothing failed. Open before the story can be called fully verified:

| No | Item |
|---|---|
| 5.6.1 | Business answers: PM-1 mobile format, PM-2 email format, PM-4 field length, PM-5 amount above the remaining, PM-6 printed invoice details, PM-7 Close Day and Portal reports, PM-8 merge of the same method (behaviour seen: merge), PM-9 Close Day per card type, PM-10 dashboard per card type, PM-11 Credit Card fields, PM-12 Credit Card more than once on one invoice |
| 5.6.2 | TC-PM-030 (offline) Not Tested |
| 5.6.3 | Bug 2520 not retested; old stc Qitaf lines with RedeemedPoints not queried again (last seen 08/12) |
| 5.6.4 | Done 14/12/2026 with the user's approval: the reference images of TC-PM-008, 014, 021 and 023 (they showed the behaviour before the scope change) were replaced by the annotated run 88 images; old list in RefImages_backup_before_2026-12-14.json. Same day: TC-PM-017, 022 and TC-CD-025 (retests of Bugs 2516, 2517, 2520) added to Core suite 2182 (71 cases) |
| 5.6.5 | Data left on purpose: WO - TO_11000350 (5282GZT) and 351 (5281DRB) Pending at the user's request; Portal card type QA_CARD_20261210 Cancelled after the test |
