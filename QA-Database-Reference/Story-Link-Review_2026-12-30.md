# Open stories with missing connections (review of 2026-12-30)

Based on the text of the stories and the database, not on a test. These are points to ask about, not bugs. The Acceptance Criteria field is empty in all the stories below.

| No | Story | Not mentioned or not matching | Why it matters | Question to ask |
|---|---|---|---|---|
| 1 | 1010 Payment Correction | Working day, dashboard, sales reports, cash drawer, offline | A correction from Card to Cash changes the counted cash, the Z-Report and Expected Cash. The database has no table for a payment adjustment | On which working day is the correction counted when the day of the invoice is already closed? |
| 2 | 1009 Cash Deposit | Bank account, cash collector and collection records do not exist on SalBankDeposit. Offline is not mentioned | 106 of 122 closed days with a deposit have no bank deposit | Is the deposit built from closed working days, as today, or from collections? What happens when a day is reopened after its deposit? |
| 3 | 1011 and 1872 Sales Return | Dashboard and service packages. The refund flags of the payment methods already exist on the branch, while MAC1 refunds Cash only | A return changes net sales, Expected Cash, stock of package parts and the cost | Which flags must MAC1 follow? How are the parts of a returned package put back into stock? |
| 4 | 744 Several Work Orders per vehicle | Stock, working day, dashboard, bay, permission. The setting AllowMultipleWOsForVehicle does not exist yet | Every open order holds pieces and must be handled in Close Day | Do two open orders of one vehicle both hold stock and both use the bay? |
| 5 | 527 Payment Screen | Working day, reports, permission, offline. The setting PaymentInPOSMode does not exist yet | Direct confirmation skips the payment screen, where the drawer, print and method fields are handled | Which method details are saved when the payment is confirmed directly? |
| 6 | 528 Promotion | Working day, dashboard, e-invoice, tax, service package, setting | Free items leave stock and may need VAT and a zero price line for ZATCA | How is a free item shown on the invoice and in the VAT? |
| 7 | 493 Discount | Stock is not affected, but dashboard, reports, permission and package are not mentioned | Apply Discount is already a permission in the database | Who may apply a discount, and is it shared over the parts of a package? |
| 8 | 3051 New discount on an open order | Sync, only this case is described | The same may happen with a new price, item or promotion | Which Portal changes must reach an order that is already open? |
| 9 | 2262 Technicians | Working day, stock, offline, print, package, setting. No technician table exists. The Work Order has one user, shown as Tech on the dashboard | The dashboard column would show the cashier, not the technician | What does the Tech column show after this story? |
| 10 | 2553 Money Variance Exception | Almost everything: the story has two lines | GenException has no link to a working day | Which limit creates the exception, and for which user? |
| 11 | 1330 Delete Tracker | The table SyncDelete has only the table name, the record ID and the date | The story asks for branch, user, source and status | Will the table be extended? |
| 12 | 263 Lock period | Working day, pending orders, payment correction, bank deposit, permission | A reopened day or a late return may fall in a locked period | Which date decides: the document date or the working day? |
| 13 | 182 Weighted average cost | Dashboard, returns through credit notes, offline, permission | Gross Profit and Inventory Value on the dashboard depend on the cost, and their rule is still an open question | Which cost does a return use: the cost of the sale or the current average? |
| 14 | 2546, 2547, 2548 Exceptions | The stories have a title only | They cannot be tested | When will the description be written? |

## Findings in the QA data

| No | Finding | State |
|---|---|---|
| 1 | 3 returns after 2026-11-14 have no working day | Known, draft e-20261223-015 |
| 2 | A purchase return leaves a second Stock Out header | Known, draft e-20261122-018 |
| 3 | PR - TO_10000008 and PR - TO_10000009 (2026-12-30, hayajnehqa) are Submitted without stock movement, and PR - TO_10000010 is normal. The three match the three options of PurchaseInvoiceStockUpdateMode, so a colleague was probably testing the setting (Assumed) | Ask the colleague |
| 4 | No e-invoice was created since 2026-10-26, although the company setting is Phase Two | Unknown |
| 5 | Two Cancelled Work Orders of 2026-11-14 have an invoice (WO - TO_11000099 and 100) | Old build, unknown today |
