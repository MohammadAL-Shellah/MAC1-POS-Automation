# US-2469 myShop POS - Add a new payment method (Manual): Test Cases

Plan 1882 (MAC1 - POS), suite 2482. Written 2026-12-08 against MAC1 1.2.577. Expected result goes on the last step when uploaded. DB checks: QA-Database-Reference/Database-Queries/US-2469-Manual-Payment-Methods.sql.

## A. Payment methods list

### TC-PM-001 Payment screen lists the six new payment methods

Story section: Methods list. Category: Positive. DB check: No DB impact.

Preconditions:
- Working day open on terminal TO_11.
- Vehicle 1111AAA (BMW M5) and service Car Wash 100.00 available.

Steps:
1. Open MAC1, confirm company QA - Company and branch Alshellah on the header.
2. Menu > Workorder, search plate 1111AAA, select it, Skip the mileage, Continue, choose a bay and press Assign Bay.
3. Add Car Wash (100.00) and press Payment.
4. Look at the payment method cards and scroll the grid to its last row.

Expected: Tabby, Tamara, MISPay, stc Qitaf, Al Rajhi Mokafaa and Tasheel are shown as payment method cards together with Hala, Credit Card, Mada Pay, Master and Cash.

### TC-PM-002 Each new payment method card shows its icon

Story section: Methods list (with their icons). Category: Positive / UI. DB check: No DB impact. Known bug: 2483.

Preconditions:
- Working day open on terminal TO_11.
- Vehicle 1111AAA (BMW M5) and service Car Wash 100.00 available.

Steps:
1. Open MAC1, confirm company QA - Company and branch Alshellah on the header.
2. Menu > Workorder, search plate 1111AAA, select it, Skip the mileage, Continue, choose a bay and press Assign Bay.
3. Add Car Wash (100.00) and press Payment.
4. Look at the cards of the six new methods (scroll for the last row).

Expected: Each of the six new cards shows its own icon above its name.

### TC-PM-003 Every payment method card can be reached when the grid has more rows

Story section: Methods list. Category: Alternative / UI. DB check: No DB impact.

Preconditions:
- Working day open on terminal TO_11.
- Vehicle 1111AAA (BMW M5) and service Car Wash 100.00 available.

Steps:
1. Open MAC1, confirm company QA - Company and branch Alshellah on the header.
2. Menu > Workorder, search plate 1111AAA, select it, Skip the mileage, Continue, choose a bay and press Assign Bay.
3. Add Car Wash (100.00) and press Payment.
4. Scroll the payment methods grid down and up.
5. Select Al Rajhi Mokafaa on the last row.

Expected: The grid scrolls, all eleven cards can be reached, and Al Rajhi Mokafaa can be selected and shows its fields.

### TC-PM-004 The six new methods exist in the payment method lookup

Story section: Methods list. Category: Data. DB check: Q1.

Preconditions:
- SSMS access to the QA database.

Steps:
1. In SSMS open US-2469-Manual-Payment-Methods.sql on the QA - Company database and run Q1.

Expected: Rows ID 6 Tabby, 7 Tamara, 8 MISPay, 9 Qitaf (stc Qitaf), 10 Mokafaa (Al Rajhi Mokafaa) and 11 Tasheel exist; IDs 1 to 5 (Cash, Mada, Visa, Master, Hala) are unchanged.

## B. Fields per method

### TC-PM-005 Tabby shows its detail fields with the required marks

Story section: A. Tabby. Category: Positive / UI. DB check: No DB impact.

Preconditions:
- Working day open on terminal TO_11.
- Vehicle 1111AAA (BMW M5) and service Car Wash 100.00 available.

Steps:
1. Open MAC1, confirm company QA - Company and branch Alshellah on the header.
2. Menu > Workorder, search plate 1111AAA, select it, Skip the mileage, Continue, choose a bay and press Assign Bay.
3. Add Car Wash (100.00) and press Payment.
4. Select Tabby.

Expected: The fields shown are: Holder Name *, Holder Mobile Number *, Holder Email, Tabby Payment No., Reference No., Approval Code, Cashier Notes. Only Holder Name and Holder Mobile Number carry *. The amount defaults to the remaining amount.

### TC-PM-006 Tamara shows its detail fields with the required marks

Story section: B. Tamara. Category: Positive / UI. DB check: No DB impact.

Preconditions:
- Working day open on terminal TO_11.
- Vehicle 1111AAA (BMW M5) and service Car Wash 100.00 available.

Steps:
1. Open MAC1, confirm company QA - Company and branch Alshellah on the header.
2. Menu > Workorder, search plate 1111AAA, select it, Skip the mileage, Continue, choose a bay and press Assign Bay.
3. Add Car Wash (100.00) and press Payment.
4. Select Tamara.

Expected: The fields shown are: Holder Name *, Holder Mobile Number *, Holder Email, Tamara Order No., Reference No., Approval Code, Cashier Notes. Only Holder Name and Holder Mobile Number carry *. The amount defaults to the remaining amount.

### TC-PM-007 MISPay shows its detail fields with the required marks

Story section: C. MISPay. Category: Positive / UI. DB check: No DB impact.

Preconditions:
- Working day open on terminal TO_11.
- Vehicle 1111AAA (BMW M5) and service Car Wash 100.00 available.

Steps:
1. Open MAC1, confirm company QA - Company and branch Alshellah on the header.
2. Menu > Workorder, search plate 1111AAA, select it, Skip the mileage, Continue, choose a bay and press Assign Bay.
3. Add Car Wash (100.00) and press Payment.
4. Select MISPay.

Expected: The fields shown are: Holder Name *, Holder Mobile Number *, MISPay Transaction No., Approval Code, Reference No., Cashier Notes. There is no email field. The amount defaults to the remaining amount.

### TC-PM-008 stc Qitaf shows its detail fields with the required marks

Story section: D. stc Qitaf. Category: Positive / UI. DB check: No DB impact.

Preconditions:
- Working day open on terminal TO_11.
- Vehicle 1111AAA (BMW M5) and service Car Wash 100.00 available.

Steps:
1. Open MAC1, confirm company QA - Company and branch Alshellah on the header.
2. Menu > Workorder, search plate 1111AAA, select it, Skip the mileage, Continue, choose a bay and press Assign Bay.
3. Add Car Wash (100.00) and press Payment.
4. Select stc Qitaf.

Expected: The fields shown are: Holder Mobile Number *, Qitaf Member Number, Holder Name, Transaction Reference No., Approval Code, Redeemed Points, Cashier Notes. Only Holder Mobile Number carries *. The amount defaults to the remaining amount.

### TC-PM-009 Al Rajhi Mokafaa shows its detail fields with the required marks

Story section: E. Al Rajhi Mokafaa. Category: Positive / UI. DB check: No DB impact.

Preconditions:
- Working day open on terminal TO_11.
- Vehicle 1111AAA (BMW M5) and service Car Wash 100.00 available.

Steps:
1. Open MAC1, confirm company QA - Company and branch Alshellah on the header.
2. Menu > Workorder, search plate 1111AAA, select it, Skip the mileage, Continue, choose a bay and press Assign Bay.
3. Add Car Wash (100.00) and press Payment.
4. Select Al Rajhi Mokafaa.

Expected: The fields shown are: Holder Name, Holder Mobile Number *, Mokafaa Member Number, Transaction Reference No., Approval Code, Cashier Notes. Only Holder Mobile Number carries *. The amount defaults to the remaining amount.

### TC-PM-010 Tasheel shows its detail fields with the required marks

Story section: F. Tasheel. Category: Positive / UI. DB check: No DB impact.

Preconditions:
- Working day open on terminal TO_11.
- Vehicle 1111AAA (BMW M5) and service Car Wash 100.00 available.

Steps:
1. Open MAC1, confirm company QA - Company and branch Alshellah on the header.
2. Menu > Workorder, search plate 1111AAA, select it, Skip the mileage, Continue, choose a bay and press Assign Bay.
3. Add Car Wash (100.00) and press Payment.
4. Select Tasheel.

Expected: The fields shown are: Holder Name *, Holder Mobile Number *, National ID / Iqama, Contract Number, Approval Code, Cashier Notes. Only Holder Name and Holder Mobile Number carry *. The amount defaults to the remaining amount.

## C. Pay with each method

### TC-PM-011 Pay a Work Order in full with Tabby, all fields filled

Story section: A. Tabby. Category: Positive / Data. DB check: Q5, Q7 (Q3 full chain).

Preconditions:
- Working day open on terminal TO_11.
- Vehicle 1111AAA (BMW M5) and service Car Wash 100.00 available.

Steps:
1. Open MAC1, confirm company QA - Company and branch Alshellah on the header.
2. Menu > Workorder, search plate 1111AAA, select it, Skip the mileage, Continue, choose a bay and press Assign Bay.
3. Add Car Wash (100.00) and press Payment.
4. Select Tabby.
5. Fill Holder Name, Holder Mobile Number (05xxxxxxxx), Holder Email, Tabby Payment No., Reference No., Approval Code and Cashier Notes.
6. Keep the amount 100.00 and press Confirm Payment.
7. Close Share Options.

Expected: The payment line shows Tabby with the holder name and mobile and 100.00, Remaining is 0, the invoice is created and Share Options opens. In the database (Q5, Q7) the invoice has Paid = Total and Remaining 0, the receipt has one SalInvoiceReceiptPayment line with PaymentMethodID 6 and amount 100, and PaymentInfoJson holds HolderName, HolderMobileNumber, HolderEmail, TabbyPaymentNo, ReferenceNo, ApprovalCode and CashierNotes with the typed values.

### TC-PM-012 Pay a Work Order in full with Tamara, all fields filled

Story section: B. Tamara. Category: Positive / Data. DB check: Q5, Q7 (Q3 full chain).

Preconditions:
- Working day open on terminal TO_11.
- Vehicle 1111AAA (BMW M5) and service Car Wash 100.00 available.

Steps:
1. Open MAC1, confirm company QA - Company and branch Alshellah on the header.
2. Menu > Workorder, search plate 1111AAA, select it, Skip the mileage, Continue, choose a bay and press Assign Bay.
3. Add Car Wash (100.00) and press Payment.
4. Select Tamara.
5. Fill Holder Name, Holder Mobile Number (05xxxxxxxx), Holder Email, Tamara Order No., Reference No., Approval Code and Cashier Notes.
6. Keep the amount 100.00 and press Confirm Payment.
7. Close Share Options.

Expected: The payment line shows Tamara with the holder name and mobile and 100.00, Remaining is 0, the invoice is created and Share Options opens. In the database (Q5, Q7) the invoice has Paid = Total and Remaining 0, the receipt has one SalInvoiceReceiptPayment line with PaymentMethodID 7 and amount 100, and PaymentInfoJson holds HolderName, HolderMobileNumber, HolderEmail, ReferenceNo, ApprovalCode, CashierNotes and a key for Tamara Order No. with the typed values.

### TC-PM-013 Pay a Work Order in full with MISPay, all fields filled

Story section: C. MISPay. Category: Positive / Data. DB check: Q5, Q7 (Q3 full chain).

Preconditions:
- Working day open on terminal TO_11.
- Vehicle 1111AAA (BMW M5) and service Car Wash 100.00 available.

Steps:
1. Open MAC1, confirm company QA - Company and branch Alshellah on the header.
2. Menu > Workorder, search plate 1111AAA, select it, Skip the mileage, Continue, choose a bay and press Assign Bay.
3. Add Car Wash (100.00) and press Payment.
4. Select MISPay.
5. Fill Holder Name, Holder Mobile Number (05xxxxxxxx), MISPay Transaction No., Approval Code, Reference No. and Cashier Notes.
6. Keep the amount 100.00 and press Confirm Payment.
7. Close Share Options.

Expected: The payment line shows MISPay with the holder name and mobile and 100.00, Remaining is 0, the invoice is created and Share Options opens. In the database (Q5, Q7) the invoice has Paid = Total and Remaining 0, the receipt has one SalInvoiceReceiptPayment line with PaymentMethodID 8 and amount 100, and PaymentInfoJson holds HolderName, HolderMobileNumber, MISPayTransactionNo, ApprovalCode, ReferenceNo and CashierNotes with the typed values.

### TC-PM-014 Pay a Work Order in full with stc Qitaf, all fields filled

Story section: D. stc Qitaf. Category: Positive / Data. DB check: Q5, Q7 (Q3 full chain).

Preconditions:
- Working day open on terminal TO_11.
- Vehicle 1111AAA (BMW M5) and service Car Wash 100.00 available.

Steps:
1. Open MAC1, confirm company QA - Company and branch Alshellah on the header.
2. Menu > Workorder, search plate 1111AAA, select it, Skip the mileage, Continue, choose a bay and press Assign Bay.
3. Add Car Wash (100.00) and press Payment.
4. Select stc Qitaf.
5. Fill Holder Mobile Number (05xxxxxxxx), Qitaf Member Number, Holder Name, Transaction Reference No., Approval Code, Redeemed Points (whole number, e.g. 7000) and Cashier Notes.
6. Keep the amount 100.00 and press Confirm Payment.
7. Close Share Options.

Expected: The payment line shows stc Qitaf with the holder name and mobile and 100.00, Remaining is 0, the invoice is created and Share Options opens. In the database (Q5, Q7) the invoice has Paid = Total and Remaining 0, the receipt has one SalInvoiceReceiptPayment line with PaymentMethodID 9 and amount 100, and PaymentInfoJson holds HolderMobileNumber, QitafMemberNumber, HolderName, TransactionReferenceNo, ApprovalCode, RedeemedPoints and CashierNotes with the typed values.

### TC-PM-015 Pay a Work Order in full with Al Rajhi Mokafaa, all fields filled

Story section: E. Al Rajhi Mokafaa. Category: Positive / Data. DB check: Q5, Q7 (Q3 full chain).

Preconditions:
- Working day open on terminal TO_11.
- Vehicle 1111AAA (BMW M5) and service Car Wash 100.00 available.

Steps:
1. Open MAC1, confirm company QA - Company and branch Alshellah on the header.
2. Menu > Workorder, search plate 1111AAA, select it, Skip the mileage, Continue, choose a bay and press Assign Bay.
3. Add Car Wash (100.00) and press Payment.
4. Select Al Rajhi Mokafaa.
5. Fill Holder Name, Holder Mobile Number (05xxxxxxxx), Mokafaa Member Number, Transaction Reference No., Approval Code and Cashier Notes.
6. Keep the amount 100.00 and press Confirm Payment.
7. Close Share Options.

Expected: The payment line shows Al Rajhi Mokafaa with the holder name and mobile and 100.00, Remaining is 0, the invoice is created and Share Options opens. In the database (Q5, Q7) the invoice has Paid = Total and Remaining 0, the receipt has one SalInvoiceReceiptPayment line with PaymentMethodID 10 and amount 100, and PaymentInfoJson holds HolderName, HolderMobileNumber, MokafaaMemberNumber, TransactionReferenceNo, ApprovalCode and CashierNotes with the typed values.

### TC-PM-016 Pay a Work Order in full with Tasheel, all fields filled

Story section: F. Tasheel. Category: Positive / Data. DB check: Q5, Q7 (Q3 full chain).

Preconditions:
- Working day open on terminal TO_11.
- Vehicle 1111AAA (BMW M5) and service Car Wash 100.00 available.

Steps:
1. Open MAC1, confirm company QA - Company and branch Alshellah on the header.
2. Menu > Workorder, search plate 1111AAA, select it, Skip the mileage, Continue, choose a bay and press Assign Bay.
3. Add Car Wash (100.00) and press Payment.
4. Select Tasheel.
5. Fill Holder Name, Holder Mobile Number (05xxxxxxxx), National ID / Iqama, Contract Number, Approval Code and Cashier Notes.
6. Keep the amount 100.00 and press Confirm Payment.
7. Close Share Options.

Expected: The payment line shows Tasheel with the holder name and mobile and 100.00, Remaining is 0, the invoice is created and Share Options opens. In the database (Q5, Q7) the invoice has Paid = Total and Remaining 0, the receipt has one SalInvoiceReceiptPayment line with PaymentMethodID 11 and amount 100, and PaymentInfoJson holds HolderName, HolderMobileNumber, NationalIdIqama, ContractNumber, ApprovalCode and CashierNotes with the typed values.

### TC-PM-017 Pay with each new method using the required fields only

Story section: A to F. Category: Positive / Alternative. DB check: Q7.

Preconditions:
- Working day open on terminal TO_11.
- Vehicle 1111AAA (BMW M5) and service Car Wash 100.00 available.

Steps:
1. Open MAC1, confirm company QA - Company and branch Alshellah on the header.
2. Menu > Workorder, search plate 1111AAA, select it, Skip the mileage, Continue, choose a bay and press Assign Bay.
3. Add Car Wash (100.00) and press Payment.
4. Select Tamara, fill only Holder Name and Holder Mobile Number, press Confirm Payment.
5. With a new Work Order each time, repeat for Tabby, MISPay and Tasheel (Name and Mobile only), then stc Qitaf and Al Rajhi Mokafaa (Mobile only, Holder Name empty).

Expected: Every payment is accepted without the optional fields. In the database (Q7) PaymentInfoJson holds only the keys of the filled fields; empty optional fields are not saved.

## D. Validation

### TC-PM-018 Holder Name is required for Tabby, Tamara, MISPay and Tasheel

Story section: A, B, C, F. Category: Negative. DB check: Q5 (no new receipt line).

Preconditions:
- Working day open on terminal TO_11.
- Vehicle 1111AAA (BMW M5) and service Car Wash 100.00 available.

Steps:
1. Open MAC1, confirm company QA - Company and branch Alshellah on the header.
2. Menu > Workorder, search plate 1111AAA, select it, Skip the mileage, Continue, choose a bay and press Assign Bay.
3. Add Car Wash (100.00) and press Payment.
4. Select Tabby, fill Holder Mobile Number only and press Confirm Payment.
5. Close the message and repeat with Tamara, MISPay and Tasheel.

Expected: Each time the message 'Holder name is required' appears, no payment line is added and nothing is saved in the database.

### TC-PM-019 Holder Mobile Number is required for all six methods

Story section: A to F. Category: Negative. DB check: Q5 (no new receipt line).

Preconditions:
- Working day open on terminal TO_11.
- Vehicle 1111AAA (BMW M5) and service Car Wash 100.00 available.

Steps:
1. Open MAC1, confirm company QA - Company and branch Alshellah on the header.
2. Menu > Workorder, search plate 1111AAA, select it, Skip the mileage, Continue, choose a bay and press Assign Bay.
3. Add Car Wash (100.00) and press Payment.
4. Select Tabby, fill Holder Name only and press Confirm Payment.
5. Close the message and repeat with Tamara, MISPay, stc Qitaf, Al Rajhi Mokafaa and Tasheel (fill Holder Name where shown).

Expected: Each time the message 'Holder mobile number is required' appears, no payment line is added and nothing is saved in the database.

### TC-PM-020 Holder Mobile Number rejects letters and a too short number

Story section: A to F (Holder Mobile Number). Category: Negative / Boundary. DB check: Q5, Q7. Known bug: 2484. Open question: Q PM-1.

Preconditions:
- Working day open on terminal TO_11.
- Vehicle 1111AAA (BMW M5) and service Car Wash 100.00 available.

Steps:
1. Open MAC1, confirm company QA - Company and branch Alshellah on the header.
2. Menu > Workorder, search plate 1111AAA, select it, Skip the mileage, Continue, choose a bay and press Assign Bay.
3. Add Car Wash (100.00) and press Payment.
4. Select Tamara, Holder Name 'Test', Holder Mobile Number 'abcd', press Confirm Payment.
5. Change Holder Mobile Number to '5' and press Confirm Payment.

Expected: Both values are rejected with a validation message and no payment is saved. The exact mobile format and message are to be confirmed by the business.

### TC-PM-021 Redeemed Points accepts whole numbers only

Story section: D. stc Qitaf (Redeemed Points). Category: Negative / Boundary. DB check: Q7.

Preconditions:
- Working day open on terminal TO_11.
- Vehicle 1111AAA (BMW M5) and service Car Wash 100.00 available.

Steps:
1. Open MAC1, confirm company QA - Company and branch Alshellah on the header.
2. Menu > Workorder, search plate 1111AAA, select it, Skip the mileage, Continue, choose a bay and press Assign Bay.
3. Add Car Wash (100.00) and press Payment.
4. Select stc Qitaf, fill Holder Mobile Number, Redeemed Points 'abc', press Confirm Payment.
5. Change Redeemed Points to '10.5' and press Confirm Payment.
6. Change Redeemed Points to '7000' and press Confirm Payment.

Expected: 'abc' and '10.5' show 'Redeemed points must be a whole number' and nothing is saved; '7000' is accepted and saved as RedeemedPoints 7000 (Q7).

### TC-PM-022 Arabic text and special characters in the detail fields are saved as typed

Story section: A to F. Category: Positive / Boundary. DB check: Q7.

Preconditions:
- Working day open on terminal TO_11.
- Vehicle 1111AAA (BMW M5) and service Car Wash 100.00 available.

Steps:
1. Open MAC1, confirm company QA - Company and branch Alshellah on the header.
2. Menu > Workorder, search plate 1111AAA, select it, Skip the mileage, Continue, choose a bay and press Assign Bay.
3. Add Car Wash (100.00) and press Payment.
4. Select Tasheel, type the Holder Name in Arabic, fill Holder Mobile Number, Cashier Notes 'Test #1 / A-B & C'.
5. Press Confirm Payment.

Expected: The payment line shows the Arabic name; in the database (Q7) HolderName and CashierNotes read back exactly as typed.

## E. Split and remove

### TC-PM-023 Split one invoice between two new methods

Story section: C, E. Category: Positive / Alternative. DB check: Q5, Q7.

Preconditions:
- Working day open on terminal TO_11.
- Vehicle 1111AAA (BMW M5) and service Car Wash 100.00 available.

Steps:
1. Open MAC1, confirm company QA - Company and branch Alshellah on the header.
2. Menu > Workorder, search plate 1111AAA, select it, Skip the mileage, Continue, choose a bay and press Assign Bay.
3. Add Car Wash (100.00) and press Payment.
4. Select MISPay, fill Holder Name and Mobile, change the amount to 60.00, press Confirm Payment.
5. Select Al Rajhi Mokafaa, fill Holder Mobile Number, keep 40.00, press Confirm Payment.

Expected: After MISPay Remaining is 40.00 and the next method defaults to 40.00; after Al Rajhi Mokafaa Remaining is 0 and the invoice is created. In the database (Q5) one receipt holds two lines, ID 8 (60) and ID 10 (40), and the receipt total equals the sum of the lines (100); Q7 shows each line with its own details.

### TC-PM-024 Split one invoice between a new method and Cash

Story section: D. Category: Positive / Alternative. DB check: Q5, Q7.

Preconditions:
- Working day open on terminal TO_11.
- Vehicle 1111AAA (BMW M5) and service Car Wash 100.00 available.

Steps:
1. Open MAC1, confirm company QA - Company and branch Alshellah on the header.
2. Menu > Workorder, search plate 1111AAA, select it, Skip the mileage, Continue, choose a bay and press Assign Bay.
3. Add Car Wash (100.00) and press Payment.
4. Select stc Qitaf, fill Holder Mobile Number, change the amount to 70.00, press Confirm Payment.
5. Select Cash, keep 30.00, press Confirm Payment.

Expected: The invoice is created with Remaining 0. In the database (Q5) one receipt holds a stc Qitaf line (ID 9, 70) and a Cash line (ID 1, 30); the Cash line PaymentInfoJson is {}.

### TC-PM-025 Remove a new-method payment line before the invoice is completed

Story section: A. Category: Alternative / Cancel. DB check: Q5, Q7.

Preconditions:
- Working day open on terminal TO_11.
- Vehicle 1111AAA (BMW M5) and service Car Wash 100.00 available.

Steps:
1. Open MAC1, confirm company QA - Company and branch Alshellah on the header.
2. Menu > Workorder, search plate 1111AAA, select it, Skip the mileage, Continue, choose a bay and press Assign Bay.
3. Add Car Wash (100.00) and press Payment.
4. Select Tabby, fill Holder Name and Mobile, change the amount to 60.00, press Confirm Payment.
5. Press the delete icon on the Tabby payment line.
6. Select Cash, pay 100.00, press Confirm Payment.

Expected: The Tabby line is removed and Remaining goes back to 100.00. The invoice is saved with one Cash line only; the database has no Tabby line or Tabby details for this invoice (Q5, Q7).

## F. Integration

### TC-PM-026 POS Dashboard Cash tab lists the new methods with their amounts

Story section: Integration. Category: Integration. DB check: Q4.

Preconditions:
- Working day open on terminal TO_11.
- Vehicle 1111AAA (BMW M5) and service Car Wash 100.00 available.

Steps:
1. Open MAC1, confirm company QA - Company and branch Alshellah on the header.
2. Dashboard > Cash > Daily: note the Tamara row and Net Electronic Payments Received.
3. Menu > Workorder, search plate 1111AAA, select it, Skip the mileage, Continue, choose a bay and press Assign Bay.
4. Add Car Wash (100.00) and press Payment.
5. Pay 100.00 with Tamara (Name and Mobile) and close Share Options.
6. Back on Dashboard > Cash > Daily, read the same values.

Expected: Tamara Received and Net increase by 100.00, Net Electronic Payments Received increases by 100.00, and every row matches Q4 for the day.

### TC-PM-027 Payments with a new method are not counted as cash

Story section: Integration. Category: Integration. DB check: Q4.

Preconditions:
- Working day open on terminal TO_11.
- Vehicle 1111AAA (BMW M5) and service Car Wash 100.00 available.

Steps:
1. Open MAC1, confirm company QA - Company and branch Alshellah on the header.
2. Dashboard > Cash: note Cash Sales Balance and Expected Cash Balance.
3. Menu > Workorder, search plate 1111AAA, select it, Skip the mileage, Continue, choose a bay and press Assign Bay.
4. Add Car Wash (100.00) and press Payment.
5. Pay 100.00 with MISPay and close Share Options.
6. Read Cash Sales Balance and Expected Cash Balance again.

Expected: Cash Sales Balance and Expected Cash Balance do not change; only the MISPay row and the electronic totals increase (the screen states that electronic payments are excluded from the physical cash balance).

### TC-PM-028 Executive Summary after an invoice paid with a new method

Story section: Integration. Category: Integration. DB check: Invoice totals (Q5) and Executive Summary queries at execution.

Preconditions:
- Working day open on terminal TO_11.
- Vehicle 1111AAA (BMW M5) and service Car Wash 100.00 available.

Steps:
1. Open MAC1, confirm company QA - Company and branch Alshellah on the header.
2. Dashboard > Overview: capture the Executive Summary values.
3. Menu > Workorder, search plate 1111AAA, select it, Skip the mileage, Continue, choose a bay and press Assign Bay.
4. Add Car Wash (100.00) and press Payment.
5. Pay 100.00 with Tasheel and close Share Options.
6. Capture the Executive Summary values again.

Expected: Daily Sales (Incl. VAT) increases by 100.00, Daily Net Sales (Excl. VAT) by 86.96 and Output VAT by 13.04; Gross Profit and Gross Margin change by the invoice net minus its cost; the changes match the invoice in the database.

### TC-PM-029 Return of an invoice paid with a new method is refunded in Cash only

Story section: Integration (return). Category: Integration / Business rule. DB check: Return receipt query to be added to the SQL file at execution.

Preconditions:
- Working day open on terminal TO_11.
- An invoice paid 100.00 with Tabby exists (for example from TC-PM-011).

Steps:
1. Open MAC1, confirm company QA - Company and branch Alshellah on the header.
2. Open the invoice return for that invoice and return Car Wash.
3. Look at the refund methods and confirm the return.

Expected: Only Cash is offered as refund method (business rule confirmed 2026-11-13); the return is saved with a Cash refund line (SalReturnReceiptPayment, PaymentMethodID 1); on Dashboard > Cash the refund shows under Cash and Tabby Refunds stay 0.00.

### TC-PM-030 Payment with a new method made offline is uploaded with its details

Story section: Failure / Recovery. Category: Failure / Recovery. DB check: Q5, Q7 after sync.

Preconditions:
- Working day open on terminal TO_11.
- Vehicle 1111AAA (BMW M5) and service Car Wash 100.00 available.

Steps:
1. Open MAC1, confirm company QA - Company and branch Alshellah on the header.
2. Disconnect the network.
3. Menu > Workorder, search plate 1111AAA, select it, Skip the mileage, Continue, choose a bay and press Assign Bay.
4. Add Car Wash (100.00) and press Payment.
5. Pay 100.00 with MISPay, all fields filled, and close Share Options.
6. Reconnect the network, Menu > System & Devices > Sync.

Expected: The payment is accepted offline; after the sync the invoice exists in the QA database with one MISPay line (ID 8, 100) and the same PaymentInfoJson values (Q5, Q7), with no duplicate receipt.
