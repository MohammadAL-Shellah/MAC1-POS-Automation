# Test Data Management

Read before creating or reusing test data.

## 1. Rules

1. Use my own QA customers and vehicles: 5281DRB and 5282GZT. 1111AAA belongs to the user. An exception holds only for the story for which the user gave it.
2. Before using a vehicle check that it has no open Work Order of another person: selecting it reopens that Work Order.
3. New records get a name that shows their origin and can be found again. Follow the names already used in that area, for example "QA_INT ..." with the story or date. No random text where a customer or a print would show it.
4. Use realistic values: real makes and models, prices and VAT that test the calculation, and amounts that can be recognised in totals.
5. Do not use fixed old data when the case depends on the current day, stock or price.
6. Prepare what a case needs myself (customer, vehicle, item, purchase invoice). Ask the user only for what I cannot make.
7. Never delete, void or change records that other testers or other cases use. Never pay or void Work Orders that the user asked to keep.
8. Check the owner, company and branch of a record before reusing it.
9. No automatic cleanup. List what could be cleaned; the user decides.
10. Data that can be used only once (a closed day, a one-time date) is listed before it is used, with the cases that need it.

## 2. Test data list of a story

Keep it in the execution state file or in the QA analysis of the story, one place only.

| Record (type, number) | Created, modified or reused | Case | Company and branch | Shared with | State now | Cleanup needed | Risk |
|---|---|---|---|---|---|---|---|

Update it in the same step as the transaction. The reports take "data changed in QA" from this list.

## 3. Shared records to watch

Branch settings, role permissions (the role of the QA user Role has several users), price lists, the business day, payment methods, items with stock used by regression cases, printers and share options. A change here affects all testers: keep it short, restore it, and avoid it while another run is going on.
