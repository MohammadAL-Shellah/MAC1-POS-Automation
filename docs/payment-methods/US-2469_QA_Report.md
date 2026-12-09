# US-2469 myShop POS - Add a new payment method (Manual): QA Report

| Item | Value |
|---|---|
| Story | 2469, myShop POS - Add a new payment method (Manual), state Resolved, developer Haitham Tarakhan |
| QA Task | 2479 (evidence line by line, rev 10) |
| Test cases | Plan 1882 "MAC1 - POS", suite 2482: TC-PM-001 to TC-PM-030 (work items 2485 to 2514) |
| Test Runs | 85 (08/12/2026 14:27 to 14:52, quick check mapped to the cases) and 86 (08/12/2026 16:15 to 17:35) |
| Build | MAC1 1.2.577 (build 917), Portal / API / DB 2026.12.08.3 |
| Environment | QA - Company, branch Alshellah, terminal TO_11, customer Mohammad Alshellah, vehicle 1111AAA (BMW M5), service Car Wash 100.00 |
| SQL file | QA-Database-Reference/Database-Queries/US-2469-Manual-Payment-Methods.sql, Q1 to Q10, all Verified |
| Screenshots | QA-Database-Reference/Screenshots/US-2469-Manual-Payment-Methods/ (run 85 at the top level, run 86 in run2/, annotated copies in annotated/) |
| Tester | Mohammad Al Shellah |
| Date | 08/12/2026 (report written 09/12/2026) |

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
| 1.3.5 | Full Return | Refund method list: Cash only; Mada and Tabby shown as Not supported | TC-PM-029 |
| 1.3.6 | Stock | No stock movement (service item) | not applicable |
| 1.3.7 | Printed or shared invoice, Close Day counted payments, Portal reports | Not checked | questions PM-6, PM-7 |

UI and database matched for all 15 invoices (INV - TO_11000197 to 211) and the return RTN - TO_11000028.

## 2. Regression impact

| No | Area | Impact | Regression choice |
|---|---|---|---|
| 2.1 | Payment screen (all methods) | New cards and forms on the same screen as Cash, Mada, Visa, Master, Hala | Smoke TC-PM-011, Core TC-PM-001, 012 to 016 |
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
**Failed (2 bugs open).** The core of the story works: all six methods are saved with their details, split, removal, dashboard figures and the Cash-only refund behave as expected. Close the story only after Bugs 2483 and 2484 are fixed and TC-PM-002 and TC-PM-020 pass on a new build; run TC-PM-030 when the network can be switched off.
