# US-2469 myShop POS - Add a new payment method (Manual): Test Cases

Plan 1882 (MAC1 - POS), suite 2482. Written 2026-12-08 against MAC1 1.2.577. Expected result goes on the last step when uploaded. DB checks: QA-Database-Reference/Database-Queries/US-2469-Manual-Payment-Methods.sql.

Updated 2026-12-10 for the scope change of story rev 14 and 15 (2026-12-09), checked on MAC1 1.2.584 and Portal 2026.12.10.1: Visa, Mada and Master replaced by one Credit Card method whose Type list comes from the Portal form "Credit Card Type List" (Finance > Credit Card Type, table FinCreditCardType); stc Qitaf Redeemed Points removed; two digital methods, or the same digital method twice, on one invoice not allowed. Changed: TC-PM-001, 003, 004, 008, 014, 015, 016, 021, 023. Added: TC-PM-031 to 038 (DevOps 2523 to 2530, suite 2482, uploaded 2026-12-10 with approval; the changed cases were updated on DevOps the same day). Payment method IDs now: 1 Cash, 2 Credit Card, 3 Al Rajhi Mokafaa, 4 Tasheel, 5 Hala, 6 Tabby, 7 Tamara, 8 MISPay, 9 stc Qitaf. Previous version: US-2469_Payment_Methods_Test_Cases_before_2026-12-10.md.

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

Expected: Tabby, Tamara, MISPay, stc Qitaf, Al Rajhi Mokafaa and Tasheel are shown as payment method cards together with Hala, Credit Card and Cash (nine cards). Mada, Visa and Master are no longer separate cards: they are card types inside Credit Card (story rev 14, 2026-12-09).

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

Expected: All nine cards can be reached (on 1.2.584 they fit in two rows without scrolling), and Al Rajhi Mokafaa can be selected and shows its fields.

### TC-PM-004 The payment method lookup holds the new methods and one Credit Card method

Story section: Methods list. Category: Data. DB check: Q11.

Preconditions:
- SSMS access to the QA database.

Steps:
1. In SSMS open US-2469-Manual-Payment-Methods.sql on the QA - Company database and run Q11.

Expected: Nine rows: 1 Cash, 2 CreditCard (Credit Card), 3 Mokafaa (Al Rajhi Mokafaa), 4 Tasheel, 5 Hala, 6 Tabby, 7 Tamara, 8 MISPay, 9 Qitaf (stc Qitaf). No Mada, Visa or Master rows (they are card types in FinCreditCardType).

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

Expected: The fields shown are: Holder Mobile Number *, Qitaf Member Number, Holder Name, Transaction Reference No., Approval Code, Cashier Notes. Only Holder Mobile Number carries *. There is no Redeemed Points field (removed from the story, rev 15, 2026-12-09). The amount defaults to the remaining amount.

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
5. Fill Holder Mobile Number (05xxxxxxxx), Qitaf Member Number, Holder Name, Transaction Reference No., Approval Code and Cashier Notes.
6. Keep the amount 100.00 and press Confirm Payment.
7. Close Share Options.

Expected: The payment line shows stc Qitaf with the holder name and mobile and 100.00, Remaining is 0, the invoice is created and Share Options opens. In the database (Q5, Q7) the invoice has Paid = Total and Remaining 0, the receipt has one SalInvoiceReceiptPayment line with PaymentMethodID 9 and amount 100, and PaymentInfoJson holds HolderMobileNumber, QitafMemberNumber, HolderName, TransactionReferenceNo, ApprovalCode and CashierNotes with the typed values.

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

Expected: The payment line shows Al Rajhi Mokafaa with the holder name and mobile and 100.00, Remaining is 0, the invoice is created and Share Options opens. In the database (Q5, Q7) the invoice has Paid = Total and Remaining 0, the receipt has one SalInvoiceReceiptPayment line with PaymentMethodID 3 and amount 100, and PaymentInfoJson holds HolderName, HolderMobileNumber, MokafaaMemberNumber, TransactionReferenceNo, ApprovalCode and CashierNotes with the typed values.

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

Expected: The payment line shows Tasheel with the holder name and mobile and 100.00, Remaining is 0, the invoice is created and Share Options opens. In the database (Q5, Q7) the invoice has Paid = Total and Remaining 0, the receipt has one SalInvoiceReceiptPayment line with PaymentMethodID 4 and amount 100, and PaymentInfoJson holds HolderName, HolderMobileNumber, NationalIdIqama, ContractNumber, ApprovalCode and CashierNotes with the typed values.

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

### TC-PM-021 stc Qitaf has no Redeemed Points field

Story section: D. stc Qitaf (rev 15: Redeemed Points removed). Category: Negative / Boundary. DB check: No DB impact.

Preconditions:
- Working day open on terminal TO_11.
- Vehicle 1111AAA (BMW M5) and service Car Wash 100.00 available.

Steps:
1. Open MAC1, confirm company QA - Company and branch Alshellah on the header.
2. Menu > Workorder, search plate 1111AAA, select it, Skip the mileage, Continue, choose a bay and press Assign Bay.
3. Add Car Wash (100.00) and press Payment.
4. Select stc Qitaf and look at its fields.

Expected: There is no Redeemed Points field; the form shows only the stc Qitaf fields of the story. Payments made before the change keep their saved RedeemedPoints value in PaymentInfoJson (for example INV - TO_11000200, Q7).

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

### TC-PM-023 Two different digital methods on one invoice are not allowed

Story section: Validation (rev 14): multi digital payment not allowed. Category: Negative / Business rule. DB check: Q5.

Preconditions:
- Working day open on terminal TO_11.
- Vehicle 1111AAA (BMW M5) and service Car Wash 100.00 available.

Steps:
1. Open MAC1, confirm company QA - Company and branch Alshellah on the header.
2. Menu > Workorder, search plate 1111AAA, select it, Skip the mileage, Continue, choose a bay and press Assign Bay.
3. Add Car Wash (100.00) and press Payment.
4. Select MISPay, fill Holder Name and Mobile, change the amount to 60.00, press Confirm Payment.
5. Select Al Rajhi Mokafaa, fill Holder Mobile Number, keep 40.00, press Confirm Payment.

Expected: The MISPay line is added and Remaining is 40.00. The second digital method (Al Rajhi Mokafaa) is not accepted: a message blocks it, no second line is added and the invoice is not created; the remaining 40.00 can be paid with Cash. The database has no invoice with two digital lines from this case (Q5). Message text to be recorded at execution.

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

## G. Credit Card and card types (scope change 2026-12-10)

### TC-PM-031 Credit Card shows its fields with the required marks

Story section: Credit Card (rev 14): replace Visa with Credit Card (Manual). Category: Positive / UI. DB check: No DB impact.

Preconditions:
- Working day open on terminal TO_11.
- Vehicle 1111AAA (BMW M5) and service Car Wash 100.00 available.

Steps:
1. Open MAC1, confirm company QA - Company and branch Alshellah on the header.
2. Menu > Workorder, search plate 1111AAA, select it, Skip the mileage, Continue, choose a bay and press Assign Bay.
3. Add Car Wash (100.00) and press Payment.
4. Select Credit Card.

Expected: The form shows Credit Number *, Type * (a list) and Transaction Number *. The amount defaults to the remaining amount.

### TC-PM-032 Credit Card Type list shows the Submitted types of the Portal

Story section: Credit Card (rev 14): multi card type Visa, Master, Mada. Category: Integration (Portal to MAC1). DB check: Q12.

Preconditions:
- Working day open on terminal TO_11.
- Vehicle 1111AAA (BMW M5) and service Car Wash 100.00 available.
- Portal Finance > Credit Card Type ("Credit Card Type List"): Visa, MasterCard and Mada Submitted, Test Cancelled.

Steps:
1. Portal: open Finance > Credit Card Type and note the types and their Document Status.
2. Open MAC1, confirm company QA - Company and branch Alshellah on the header.
3. Menu > Workorder, search plate 1111AAA, select it, Skip the mileage, Continue, choose a bay and press Assign Bay.
4. Add Car Wash (100.00) and press Payment.
5. Select Credit Card and open the Type list.

Expected: The Type list shows exactly the Submitted types of the Portal (Visa, MasterCard, Mada) in the same order; the Cancelled type (Test) is not offered. Q12 returns the same types and statuses.

### TC-PM-033 Credit Card cannot be confirmed with a required field empty

Story section: Credit Card (rev 14). Category: Negative. DB check: Q5.

Preconditions:
- Working day open on terminal TO_11.
- Vehicle 1111AAA (BMW M5) and service Car Wash 100.00 available.

Steps:
1. Open MAC1, confirm company QA - Company and branch Alshellah on the header.
2. Menu > Workorder, search plate 1111AAA, select it, Skip the mileage, Continue, choose a bay and press Assign Bay.
3. Add Car Wash (100.00) and press Payment.
4. Select Credit Card, choose Type Visa, leave Credit Number and Transaction Number empty, press Confirm Payment.
5. Fill both numbers, clear the Type and press Confirm Payment.

Expected: Empty numbers show "Credit number is required" and "Transaction number is required"; an empty Type shows its required message; no payment line is added and nothing is saved (Q5).

### TC-PM-034 Pay a Work Order in full with Credit Card, type Visa

Story section: Credit Card (rev 14). Category: Positive. DB check: Q13 (Q5, Q7).

Preconditions:
- Working day open on terminal TO_11.
- Vehicle 1111AAA (BMW M5) and service Car Wash 100.00 available.

Steps:
1. Open MAC1, confirm company QA - Company and branch Alshellah on the header.
2. Menu > Workorder, search plate 1111AAA, select it, Skip the mileage, Continue, choose a bay and press Assign Bay.
3. Add Car Wash (100.00) and press Payment.
4. Select Credit Card, Type Visa, Credit Number 4111222233334444, Transaction Number TRX-CC-1001.
5. Keep the amount 100.00 and press Confirm Payment.
6. Close Share Options.

Expected: The payment line shows "Visa • **** **** **** 4444 • Txn: TRX-CC-1001" and 100.00, Remaining is 0 and the invoice is created. In the database (Q13) the receipt has one line with PaymentMethodID 2 (Credit Card), amount 100, and PaymentInfoJson with CreditCardTypeID = the Visa ID of FinCreditCardType, CardNumber stored masked (last 4 digits only) and TransactionNo TRX-CC-1001; Paid = Total, Remaining 0. Executive Summary changes by the invoice and Expected Cash does not change.

### TC-PM-035 Each card type is saved with its own type ID

Story section: Credit Card (rev 14). Category: Positive / Alternative. DB check: Q13, Q14.

Preconditions:
- Working day open on terminal TO_11.
- Vehicle 1111AAA (BMW M5) and service Car Wash 100.00 available.

Steps:
1. Open MAC1, confirm company QA - Company and branch Alshellah on the header.
2. Menu > Workorder, search plate 1111AAA, select it, Skip the mileage, Continue, choose a bay and press Assign Bay.
3. Add Car Wash (100.00) and press Payment.
4. Pay 100.00 with Credit Card, Type MasterCard, both numbers filled.
5. Repeat on a new Work Order with Type Mada.

Expected: Each invoice has one Credit Card line (PaymentMethodID 2) whose CreditCardTypeID is the MasterCard or Mada ID of FinCreditCardType; the dashboard shows both under Credit Card.

### TC-PM-036 A card type added or cancelled on the Portal reaches MAC1 after sync

Story section: Credit Card (rev 14): types from the Portal definition. Category: Integration / State. DB check: Q12.

Preconditions:
- Working day open on terminal TO_11.
- Vehicle 1111AAA (BMW M5) and service Car Wash 100.00 available.
- Approval to add or cancel a card type on the Portal (shared company data).

Steps:
1. Portal: Credit Card Type, New, name QA_CARD_<date>, Save and Submit.
2. Open MAC1, confirm company QA - Company and branch Alshellah on the header.
3. Menu > System & Devices > Sync.
4. Menu > Workorder, search plate 1111AAA, select it, Skip the mileage, Continue, choose a bay and press Assign Bay.
5. Add Car Wash (100.00) and press Payment.
6. Select Credit Card and open the Type list.
7. Portal: Cancel QA_CARD_<date>; MAC1: Sync and open the Type list again.

Expected: After the first sync the new type is in the list; after it is Cancelled and synced it is no longer offered. Payments already saved with it keep its ID (Q14).

### TC-PM-037 The same digital method twice on one invoice is not allowed

Story section: Validation (rev 14): same digital payment multi time not allowed (same as Cash). Category: Negative / Business rule. DB check: Q5.

Preconditions:
- Working day open on terminal TO_11.
- Vehicle 1111AAA (BMW M5) and service Car Wash 100.00 available.

Steps:
1. Open MAC1, confirm company QA - Company and branch Alshellah on the header.
2. Menu > Workorder, search plate 1111AAA, select it, Skip the mileage, Continue, choose a bay and press Assign Bay.
3. Add Car Wash (100.00) and press Payment.
4. Select Al Rajhi Mokafaa, fill Holder Mobile Number, change the amount to 60.00, press Confirm Payment.
5. Select Al Rajhi Mokafaa again, keep 40.00, press Confirm Payment.

Expected: The second Al Rajhi Mokafaa line is not accepted (same rule as Cash): a message blocks it or the amount is merged into the existing line as Cash does; the invoice never holds two Al Rajhi Mokafaa lines (Q5). The exact behaviour waits for question PM-8.

### TC-PM-038 Old Mada, Visa and Master payments are kept as Credit Card with the matching type

Story section: Credit Card (rev 14): data migration. Category: Data integrity. DB check: Q14, Q15.

Preconditions:
- Working day open on terminal TO_11.
- Vehicle 1111AAA (BMW M5) and service Car Wash 100.00 available.

Steps:
1. In SSMS run Q14 and Q15 from US-2469-Manual-Payment-Methods.sql.
2. Open MAC1, confirm company QA - Company and branch Alshellah on the header.
3. Dashboard > Sales: open an invoice paid with Mada before 2026-12-10 and look at its method.

Expected: Every PaymentMethodID 2 line has a CreditCardTypeID (no line without a type); old lines carry only the type (no CardNumber or TransactionNo); Al Rajhi Mokafaa and Tasheel lines of 2026-12-08 now have IDs 3 and 4 with unchanged details; old invoices show Credit Card as their method.
