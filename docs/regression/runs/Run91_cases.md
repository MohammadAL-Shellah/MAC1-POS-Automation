### [Smoke] 1890 TC-POS-005 — Calculate Overview Daily Sales with discount and returns
<DIV><P>Open Overview.</P></DIV> <DIV><P>Read Daily Sales and Refund Amount.</P></DIV> <DIV><P>Daily Sales is 1,200 JOD using confirmed sales less discounts and returns; Refund Amount reflects the confirmed returns total (200 JOD). Apply the story&apos;s tax-inclusion rule to the prepared invoice values.</P></DIV>

### [Smoke] 1907 TC-POS-022 — Calculate expected cash for opening cash, cash sales, and cash refund
<DIV><P>Open Overview.</P></DIV> <DIV><P>Read Expected Cash Balance.</P></DIV> <DIV><P>Expected cash is 350 JOD (100 + 300 - 50). The electronic original payment does not change the drawer; the cash refund decreases it.</P></DIV>

### [Smoke] 1926 TC-POS-031 — Calculate Gross Profit from net sales and COGS
<DIV><P>Open Executive Summary.</P></DIV> <DIV><P>Read Daily Net Sales and Gross Profit.</P></DIV> <DIV><P>Net Sales is 9,200 JOD (10,000 - 500 - 300); Gross Profit is 4,200 JOD (9,200 - 5,000). COGS uses net quantity sold × applicable unit cost.</P></DIV>

### [Smoke] 1991 TC-SST-013 — Print a manual sticker with mileage and date reminder
<DIV><P>Create a new Work Order for the vehicle with current mileage 120,000 KM.</P></DIV> <DIV><P>Add "Oil Change Service" to the cart.</P></DIV> <DIV><P>Open the Work Order menu and select Service Reminder Sticker.</P></DIV> <DIV><P>"Oil Change Service" is listed as an eligible item.</P></DIV> <DIV><P>Select the active sticker template and the "Oil Change Service" line.</P></DIV> <DIV><P>Review the calculated values.</P></DIV> <DIV><P>Current Mileage = 120,000 KM. Next Mileage = 125,000 KM. Next Date = service completion date + 6 months.</P></DIV> <DIV><P>Confirm printing and check the printed sticker.</P></DIV> <DIV><P>One sticker prints with no error. It shows Service Name, Current Mileage, Next Mileage, and Next Date with the values from step 5.</P></DIV>

### [Smoke] 2016 TC-SST-038 — Print stickers automatically after the invoice is confirmed
<DIV><P>Create a Work Order with current mileage 120,000 KM and add "Oil Change Service".</P></DIV> <DIV><P>Complete the invoice and print it.</P></DIV> <DIV><P>The invoice is confirmed.</P></DIV> <DIV><P>Check the output that prints after the invoice.</P></DIV> <DIV><P>The sticker prints automatically with Next Mileage 125,000 KM and Next Date + 6 months.</P></DIV>

### [Smoke] 2071 TC-SOC-036 — Print a document with the configured printer, layout and print count
<DIV><P>Open the confirmed Sales Invoice and click the share option button.</P></DIV> <DIV><P>Only the configured share options for Sales Invoice are shown.</P></DIV> <DIV><P>Choose Hard Copy.</P></DIV> <DIV><P>The invoice is printed to "QA PDF Printer" using layout A.</P></DIV> <DIV><P>Check the output.</P></DIV> <DIV><P>Two copies are printed.</P></DIV>

### [Smoke] 2198 TC-WO-001 — Open a new WO for an existing vehicle
<DIV><P>Check the result</P></DIV> <DIV><P>New WO number (WO - TO_xxxxxxxx), vehicle and bay shown in the header, empty cart</P></DIV>

### [Smoke] 2206 TC-WO-010 — Add a service to the cart
<DIV><P>Click Car Wash</P></DIV> <DIV><P>Line Car Wash, qty 1, 100.00, card shows Added 1, Total 100.00</P></DIV>

### [Smoke] 2215 TC-WO-020 — Price comes from the branch default price list
<DIV><P>Add Car Wash</P></DIV> <DIV><P>Price 100.00 as on the branch Default price list</P></DIV>

### [Smoke] 2221 TC-WO-031 — Totals for a service and a product
<DIV><P>Read the totals</P></DIV> <DIV><P>Sub-total 521.74, Tax 78.26, Total 600.00</P></DIV>

### [Smoke] 2225 TC-WO-040 — Pay the full amount in Cash
<DIV><P>Check the result</P></DIV> <DIV><P>Invoice created. Overview: Daily Sales +600.00, Cash +600.00, Expected Cash +600.00</P></DIV>

### [Smoke] 2237 TC-WO-053 — Printed invoice lines and totals
<DIV><P>Check the paper</P></DIV> <DIV><P>Every line, qty, price, discount, sub-total, VAT 15 percent, total, method, paid and change equal the app</P></DIV>

### [Smoke] 2247 TC-WO-065 — Return an invoice made from a WO
<DIV><P>Operations, Return Invoice, Full Return</P></DIV> <DIV><P>Find the invoice, Cash, reason Customer Return</P></DIV> <DIV><P>Submit, Confirm Return</P></DIV> <DIV><P>Credit note RTN number, amount equal to the invoice, Refunds +25.00, Cash -25.00</P></DIV>

### [Smoke] 2248 TC-WO-070 — Selling a product reduces the stock
<DIV><P>Sell 1 Tire (TC-WO-040)</P></DIV> <DIV><P>Run the stock chain query</P></DIV> <DIV><P>Stock Out linked to the invoice, 1 item line, store transaction -1 at cost 55.00; Inventory tab qty -1</P></DIV>

### [Smoke] 2254 TC-WO-080 — Paid WO and invoice appear in the portal
<DIV><P>Portal, Work Order list and Sales Invoice list</P></DIV> <DIV><P>Both appear without Sync, with the same lines, totals and payment</P></DIV>

### [Smoke] 2263 REG-APP-001 — Log in to the company
<DIV><P>Open MacOne and log in with a valid QA user</P></DIV> <DIV><P>The company cards are shown</P></DIV> <DIV><P>Click the company card</P></DIV> <DIV><P>The app opens the company profile. No click is ignored (bug 1863)</P></DIV>

### [Smoke] 2264 REG-APP-002 — Open the business day with an opening balance
<DIV><P>Open Day and enter an opening cash balance</P></DIV> <DIV><P>The day opens</P></DIV> <DIV><P>Open the Opening Balance Summary</P></DIV> <DIV><P>The summary shows the entered balance with its details list and the delete icon (bug 1787)</P></DIV>

### [Smoke] 2265 REG-APP-003 — Sync brings a Portal change to the app
<DIV><P>In the Portal, change a value the app shows (for example an item price on the branch price list)</P></DIV> <DIV><P>Saved in the Portal</P></DIV> <DIV><P>In the app, run Sync</P></DIV> <DIV><P>Sync ends with no error</P></DIV> <DIV><P>Open the screen that shows the value</P></DIV> <DIV><P>The new value is shown</P></DIV>

### [Smoke] 2267 REG-PRT-001 — Portal opens and the Item list loads
<DIV><P>Open the QA Portal and log in</P></DIV> <DIV><P>No Application Error (bug 1864)</P></DIV> <DIV><P>Open the Item list</P></DIV> <DIV><P>Items load</P></DIV>

### [Smoke] 2268 REG-PRT-002 — Invoice report layout and QR code
<DIV><P>Open the invoice made in the run in the Portal and print its report</P></DIV> <DIV><P>All text is shown, including terms and conditions (bug 1976)</P></DIV> <DIV><P>Scan the QR code</P></DIV> <DIV><P>It shows the invoice details (bug 1857)</P></DIV>

### [Smoke] 2270 REG-INT-001 — New customer and vehicle reach the app
<DIV><P>In the Portal, create a customer with a vehicle</P></DIV> <DIV><P>Saved</P></DIV> <DIV><P>In the app, run Sync and search the plate</P></DIV> <DIV><P>The vehicle is found with its customer</P></DIV>

### [Smoke] 2335 TC-VIS-014 — Add a compatible customer item to the Work Order
<DIV><P>Open MAC1 and confirm the company QA - Company and the branch on the header.</P></DIV> <DIV><P>Click the Menu icon (top left), then click Workorder under Quick Access.</P></DIV> <DIV><P>On Vehicles List, Plate Number tab, type 1111BBB with the keypad (use ABC.. for the letters) and click Search.</P></DIV> <DIV><P>In Search Results click 1111BBB NISSAN NAVARA - 2019.</P></DIV> <DIV><P>On the Enter mileage panel click Skip, then click Continue.</P></DIV> <DIV><P>On the Bay screen select Bay - 01 and click Assign Bay.</P></DIV> <DIV><P>Click the three dots menu next to the WO number (top left).</P></DIV> <DIV><P>On the Cart Actions tab click Vehicle Advisory.</P></DIV> <DIV><P>Click Add + on Battery 70Ah (1520865F0E).</P></DIV> <DIV><P>Click the back arrow to return to the Work Order.</P></DIV> <DIV><P>Review the cart, then run the WO lines query.</P></DIV> <DIV><P>Battery 70Ah is added to the cart once with qty 1 and price 97.75 per Each; Total, Sub-total and Tax update. The Work Order line exists in the database after the cart is saved.</P></DIV>

### [Smoke] 2495 TC-PM-011 — Pay a Work Order in full with Tabby, all fields filled
<DIV><P>Open MAC1, confirm company QA - Company and branch Alshellah on the header.</P></DIV> <DIV><P>Menu &gt; Workorder, search plate 1111AAA, select it, Skip the mileage, Continue, choose a bay and press Assign Bay.</P></DIV> <DIV><P>Add Car Wash (100.00) and press Payment.</P></DIV> <DIV><P>Select Tabby.</P></DIV> <DIV><P>Fill Holder Name, Holder Mobile Number (05xxxxxxxx), Holder Email, Tabby Payment No., Reference No., Approval Code and Cashier Notes.</P></DIV> <DIV><P>Keep the amount 100.00 and press Confirm Payment.</P></DIV> <DIV><P>Close Share Options.</P></DIV> <DIV><P>The payment line shows Tabby with the holder name and mobile and 100.00, Remaining is 0, the invoice is created and Share Options opens. In the database (Q5, Q7) the invoice has Paid = Total and Remaining 0, the receipt has one SalInvoiceReceiptPayment line with PaymentMethodID 6 and amount 100, and PaymentInfoJson holds HolderName, HolderMobileNumber, HolderEmail, TabbyPaymentNo, ReferenceNo, ApprovalCode and CashierNotes with the typed values.</P></DIV>

### [Smoke] 2863 TC-DRW-001 — Open the drawer for a cash payment with the default mode
<DIV><P>Create a sale and pay by cash</P></DIV> <DIV><P>Confirm</P></DIV> <DIV><P>The drawer opens on confirmation.</P></DIV>

### [Smoke] 2903 TC-MIL-002 — Accept a mileage greater than the last and show the difference
<DIV><P>Enter 51,250</P></DIV> <DIV><P>Click OK</P></DIV> <DIV><P>Difference shows 1,250 KM and the WO continues.</P></DIV>

### [Core] 1892 TC-POS-007 — Exclude ineligible documents from Overview Daily Sales
<DIV><P>Record the expected total from confirmed eligible documents only.</P></DIV> <DIV><P>Open Overview and read Daily Sales and Refund Amount.</P></DIV> <DIV><P>Draft, cancelled, and deleted documents do not affect sales or refund figures.</P></DIV>

### [Core] 1898 TC-POS-013 — Count today's confirmed invoices and fully paid invoices
<DIV><P>Open Overview.</P></DIV> <DIV><P>Read Total Invoices and Fully Paid.</P></DIV> <DIV><P>Total counts confirmed eligible invoices only; Fully Paid counts invoices with Outstanding Amount = 0. Draft, cancelled, and deleted invoices are excluded. Partially paid/unpaid KPI behavior is out of scope where marked not supported.</P></DIV>

### [Core] 1902 TC-POS-017 — Count today's Work Orders by current status
<DIV><P>Open Overview.</P></DIV> <DIV><P>Read Total Work Orders, Pending, Completed, and Voided.</P></DIV> <DIV><P>Counts match work orders created during the current business day, classified by current status; total equals the sum of status counts.</P></DIV>

### [Core] 1904 TC-POS-019 — Classify Overview inventory stock states
<DIV><P>Open Overview.</P></DIV> <DIV><P>Read Total Inventory Items, Low Stock, Out of Stock, and Negative Stock.</P></DIV> <DIV><P>Items are classified into the correct stock buckets for the selected branch/store; total and category counts match the fixture data.</P></DIV>

### [Core] 1908 TC-POS-023 — Exclude electronic sales and electronic refunds from physical cash
<DIV><P>Record expected cash before these transactions.</P></DIV> <DIV><P>Open or refresh Overview.</P></DIV> <DIV><P>Credit Card sales (any card type: Visa, Mada, MasterCard) and electronic refunds do not change Expected Cash Balance; the note that electronic payments are excluded from physical cash is present.</P></DIV>

### [Core] 1912 TC-POS-027 — Calculate payment-method distribution from actual confirmed collections
<DIV><P>Open Overview.</P></DIV> <DIV><P>Compare each chart segment with actual confirmed payment records, including the refund deduction.</P></DIV> <DIV><P>Split payments are allocated to their actual methods; confirmed refund values are deducted; chart totals and segments match eligible collection records.</P></DIV>

### [Core] 1918 TC-POS-071 — Count Work Orders by creation date and current status
<DIV><P>Open Overview.</P></DIV> <DIV><P>Read Total, Pending, Completed, and Voided.</P></DIV> <DIV><P>Open the Completed list.</P></DIV> <DIV><P>WO-X is not counted because it was not created today. WO-Y counts as Pending and WO-Z as Voided, which is its current status. Total = Pending + Completed + Voided.</P></DIV>

### [Core] 1921 TC-POS-074 — Calculate Cash Sales Balance and Cash Refunds Balance, including split payments
<DIV><P>Open the Current Cash Register block.</P></DIV> <DIV><P>Read Cash Sales Balance, Cash Refunds Balance, and Expected Cash Balance.</P></DIV> <DIV><P>Cash Sales Balance = 400 JOD (only the cash portion of the split invoice counts). Cash Refunds Balance = 50 JOD. Expected Cash = Opening + 400 - 50.</P></DIV>

### [Core] 1922 TC-POS-075 — Reduce Expected Cash Balance by a confirmed cash deposit
<DIV><P>Record Expected Cash Balance (350).</P></DIV> <DIV><P>Create and confirm the 100 JOD deposit from Cash Deposit.</P></DIV> <DIV><P>Refresh Overview and the Cash tab.</P></DIV> <DIV><P>Expected Cash = 100 + 300 - 50 - 100 = 250 JOD on both Overview and the Cash tab. The unconfirmed deposit has no effect. Cash in, transfers, expenses, and adjustments are not supported, so they appear in no figure.</P></DIV>

### [Core] 1929 TC-POS-034 — Calculate Output VAT net of sales-return VAT
<DIV><P>Open Executive Summary.</P></DIV> <DIV><P>Read Output VAT.</P></DIV> <DIV><P>Output VAT is 1,400 JOD.</P></DIV>

### [Core] 1930 TC-POS-035 — Calculate Input VAT net of purchase-return VAT
<DIV><P>Open Executive Summary.</P></DIV> <DIV><P>Read Input VAT.</P></DIV> <DIV><P>Input VAT is 650 JOD.</P></DIV>

### [Core] 1931 TC-POS-036 — Calculate Net VAT Payable
<DIV><P>Open Executive Summary.</P></DIV> <DIV><P>Read Net VAT Payable.</P></DIV> <DIV><P>Net VAT Payable is 750 JOD (Output VAT - Input VAT).</P></DIV>

### [Core] 1939 TC-POS-043 — Calculate Sales Total Sales, Net Sales, and invoice count
<DIV><P>Open Sales for the selected period.</P></DIV> <DIV><P>Read Total Sales Amount, Total Net Sales Amount, and Invoices Number.</P></DIV> <DIV><P>Net Sales is 4,500 JOD; invoice count is 50. Total Sales Amount follows the include-tax rule; Total Net Sales Amount excludes tax.</P></DIV>

### [Core] 1961 TC-POS-058 — Calculate Total Payment Received and payment-method breakdown
<DIV><P>Open Cash.</P></DIV> <DIV><P>Read Total Payment Received, Cash Received, Electronic Payments Received, and method breakdown.</P></DIV> <DIV><P>Total received is 1,100 JOD; Cash Received is 500 JOD; Electronic Payments Received is 600 JOD; each applicable method matches actual confirmed receipts.</P></DIV>

### [Core] 1966 TC-POS-086 — Apply Cash tab period controls and reject an invalid range
<DIV><P>Open Cash and check the default period.</P></DIV> <DIV><P>Select MTD, QTD, and YTD.</P></DIV> <DIV><P>Set From later than To and click Apply.</P></DIV> <DIV><P>&#8226; The default is Daily (the current business date).<br/>&#8226; Each preset fills its correct From/To and refreshes the payment totals.<br/>&#8226; The invalid range is rejected with clear validation.<br/>&#8226; The Current Cash Register block keeps showing the active session.</P></DIV>

### [Core] 1968 TC-POS-063 — Classify Inventory stock at minimum, zero, negative, and normal levels
<DIV><P>Open Inventory for the selected store.</P></DIV> <DIV><P>Inspect each item&apos;s status and category totals.</P></DIV> <DIV><P>Positive stock ≤ minimum (3 and 5) is Low Stock; 0 is Out of Stock; below 0 is Negative Stock; stock above minimum (15) is Normal. The Low Stock rule is 0 &lt; stock ≤ minimum.</P></DIV>

### [Core] 1981 TC-SST-003 — Save an item with mileage and period reminders
<DIV><P>Open "Oil Change Service" in Edit Item on the POS.</P></DIV> <DIV><P>Enter Next Reminder Mileage = 5,000 KM, Next Reminder Period = 6, Period Unit = Months, and save.</P></DIV> <DIV><P>The item is saved with no validation error.</P></DIV> <DIV><P>Close and reopen the item.</P></DIV> <DIV><P>The saved values are shown: 5,000 KM and 6 Months.</P></DIV>

### [Core] 1990 TC-SST-012 — List only configured items from the Work Order cart
<DIV><P>Create a Work Order for a QA vehicle with current mileage 120,000 KM.</P></DIV> <DIV><P>Add "Oil Change Service", "Engine Oil", and the unconfigured service to the cart.</P></DIV> <DIV><P>Open the Work Order menu and select Service Reminder Sticker.</P></DIV> <DIV><P>"Oil Change Service" and "Engine Oil" are listed as eligible items. The unconfigured service is not selected for printing.</P></DIV>

### [Core] 2007 TC-SST-029 — Calculate the next date for a period in days
<DIV><P>Create a Work Order with "AC Check", complete the service, and open Service Reminder Sticker.</P></DIV> <DIV><P>Review the Next Date.</P></DIV> <DIV><P>Next Date = 15/12/2026 (completion date + 30 days).</P></DIV>

### [Core] 2010 TC-SST-032 — Print a mileage-only sticker without inventing a date
<DIV><P>Create a Work Order with current mileage 60,000 KM, add "Tire Rotation", and open Service Reminder Sticker.</P></DIV> <DIV><P>Review the values and print.</P></DIV> <DIV><P>Next Mileage = 70,000 KM. Next Date is empty or shows an approved equivalent such as "Not configured". No calculated date is shown.</P></DIV>

### [Core] 2012 TC-SST-034 — Request the current mileage when it is missing
<DIV><P>Select a QA vehicle that has no open WO. In the "Enter mileage" panel press Skip, then open the Work Order.</P></DIV> <DIV><P>Add "Oil Change Service" and open Service Reminder Stickers.</P></DIV> <DIV><P>The system asks for the current mileage and gives a place to enter it before it prints the mileage reminder.</P></DIV> <DIV><P>Enter current mileage 90,000 KM and continue.</P></DIV> <DIV><P>Next Mileage = 95,000 KM.</P></DIV>

### [Core] 2017 TC-SST-039 — Do not print automatically for items with Auto Print set to No
<DIV><P>Create a Work Order with "Tire Rotation" and complete the invoice.</P></DIV> <DIV><P>Observe the flow after the invoice print.</P></DIV> <DIV><P>No sticker prompt appears and no sticker prints automatically.</P></DIV>

### [Core] 2025 TC-SST-047 — Use the product value over the service value in a package
<DIV><P>Create a Work Order with current mileage 100,000 KM and add "Oil Package".</P></DIV> <DIV><P>Open Service Reminder Sticker and review the values.</P></DIV> <DIV><P>Next Mileage uses the product value: 105,000 KM.</P></DIV>

### [Core] 2027 TC-SST-049 — Apply the minimum interval in a package
<DIV><P>Create a Work Order with current mileage 100,000 KM and add "Full Oil Package".</P></DIV> <DIV><P>Open Service Reminder Sticker and review the values.</P></DIV> <DIV><P>The package is split into one sticker per service. Each service uses the shortest interval: 5,000 KM and 6 months, so Next Mileage = 105,000 KM and Next Date = completion date + 6 months.</P></DIV>

### [Core] 2029 TC-SST-051 — Allow sticker printing only with the Print Service Sticker permission
<DIV><P>Sign in with the restricted user and open a Work Order with a configured item.</P></DIV> <DIV><P>Try to open Service Reminder Sticker.</P></DIV> <DIV><P>The action is unavailable or blocked. No sticker prints.</P></DIV>

### [Core] 2067 TC-SOC-032 — Assign a default printer per document
<DIV><P>Assign Sales Invoice to the receipt printer and Cash Deposit to the A4 printer, then save.</P></DIV> <DIV><P>The configuration is saved.</P></DIV> <DIV><P>Review the printer list.</P></DIV> <DIV><P>Default Documents shows Sales Invoice for the receipt printer and Cash Deposit for the A4 printer.</P></DIV>

### [Core] 2074 TC-SOC-039 — Documents are not printed automatically
<DIV><P>Create a Sales Invoice on the POS and confirm the payment.</P></DIV> <DIV><P>The invoice is not printed automatically. It prints only when the user chooses a share option.</P></DIV>

### [Core] 2082 TC-SOC-047 — Message when the default printer is unavailable
<DIV><P>Unplug the printer.</P></DIV> <DIV><P>Open a confirmed Sales Invoice and choose Hard Copy.</P></DIV> <DIV><P>The message "Counter 1 Receipt Printer is currently unavailable." is shown with Retry, Select Another Printer and Cancel.</P></DIV>

### [Core] 2201 TC-WO-004 — Add a new vehicle and start a WO for it
<DIV><P>Workorder</P></DIV> <DIV><P>New Vehicle</P></DIV> <DIV><P>Fill plate, make, model, year, VIN, customer</P></DIV> <DIV><P>Save</P></DIV> <DIV><P>Continue</P></DIV> <DIV><P>Vehicle saved, the WO opens for it</P></DIV>

### [Core] 2208 TC-WO-012 — Change the quantity of a line
<DIV><P>Press + on the line</P></DIV> <DIV><P>Press -</P></DIV> <DIV><P>Qty 2 then 1, Total 200.00 then 100.00</P></DIV>

### [Core] 2216 TC-WO-021 — Price comes from the customer price list
<DIV><P>Start a WO for 4114BDR</P></DIV> <DIV><P>Add QA_INT Service 1114</P></DIV> <DIV><P>Price taken from Main Price List, not from the branch list</P></DIV>

### [Core] 2219 TC-WO-024 — Discount above Max Discount is refused
<DIV><P>Apply a discount above the max</P></DIV> <DIV><P>A clear message, discount not applied</P></DIV>

### [Core] 2223 TC-WO-033 — Totals after a discount
<DIV><P>Read the totals</P></DIV> <DIV><P>VAT is calculated after the discount: Sub-total 78.26, Tax 11.74, Total 90.00</P></DIV>

### [Core] 2228 TC-WO-043 — Pay one invoice with Cash and Credit Card
<DIV><P>Payment, Cash 40, Confirm Payment</P></DIV> <DIV><P>Credit Card, Type Mada, Credit Number and Transaction Number, 60, Confirm Payment</P></DIV> <DIV><P>First confirm adds a Cash 40.00 line and Remaining 60.00. Second creates the invoice. Method shows "Cash + Credit Card". Cash +40, Credit Card +60</P></DIV>

### [Core] 2245 TC-WO-063 — Pending WO is completed on the next day
<DIV><P>Open the WO</P></DIV> <DIV><P>Pay</P></DIV> <DIV><P>Invoice dated on the new day, counted in the new day sales</P></DIV>

### [Core] 2249 TC-WO-071 — Selling a service does not move stock
<DIV><P>Sell Car Wash</P></DIV> <DIV><P>Run the stock chain query</P></DIV> <DIV><P>No store transaction for Car Wash</P></DIV>

### [Core] 2250 TC-WO-072 — Voided WO does not move stock
<DIV><P>Run the stock chain query</P></DIV> <DIV><P>No store transaction for the voided WO; Tire qty unchanged</P></DIV>

### [Core] 2251 TC-WO-073 — Returning a product puts it back in stock
<DIV><P>Run the stock chain query</P></DIV> <DIV><P>Stock In and store transaction +1 at the same cost</P></DIV>

### [Core] 2255 TC-WO-081 — Voided WO shows Cancelled in the portal
<DIV><P>Portal, Work Order list</P></DIV> <DIV><P>WO status Cancelled</P></DIV>

### [Core] 2256 TC-WO-082 — New item from the portal reaches the WO catalog
<DIV><P>Search the item</P></DIV> <DIV><P>Item shown in the catalog with its price</P></DIV>

### [Core] 2258 TC-WO-084 — Return made in the app appears in the portal
<DIV><P>Portal, Sales Return list</P></DIV> <DIV><P>Return listed with the same amount and reason</P></DIV>

### [Core] 2269 REG-PRT-003 — Return invoice report layout
<DIV><P>Open the return made in REG-APP-010 in the Portal and print its report</P></DIV> <DIV><P>The layout is correct and does not spread over several pages (bug 1865)</P></DIV>

### [Core] 2342 TC-VIS-021 — Do not create or change customer items from VIS results
<DIV><P>Run the InvItem count query and save the result.</P></DIV> <DIV><P>Open MAC1 and confirm the company QA - Company and the branch on the header.</P></DIV> <DIV><P>Click the Menu icon (top left), then click Workorder under Quick Access.</P></DIV> <DIV><P>On Vehicles List, Plate Number tab, type 1111BBB with the keypad (use ABC.. for the letters) and click Search.</P></DIV> <DIV><P>In Search Results click 1111BBB NISSAN NAVARA - 2019.</P></DIV> <DIV><P>On the Enter mileage panel click Skip, then click Continue.</P></DIV> <DIV><P>On the Bay screen select Bay - 01 and click Assign Bay.</P></DIV> <DIV><P>Click the three dots menu next to the WO number (top left).</P></DIV> <DIV><P>On the Cart Actions tab click Vehicle Advisory.</P></DIV> <DIV><P>Click Add + on Battery 70Ah, then click the back arrow.</P></DIV> <DIV><P>Run the InvItem count query again.</P></DIV> <DIV><P>No item is created and no item data changes (same count and values before and after).</P></DIV>

### [Core] 2351 TC-VIS-030 — Show only compatible items when the filter is enabled
<DIV><P>Open MAC1 and confirm the company QA - Company and the branch on the header.</P></DIV> <DIV><P>Click the Menu icon (top left), then click Workorder under Quick Access.</P></DIV> <DIV><P>On Vehicles List, Plate Number tab, type 1111BBB with the keypad (use ABC.. for the letters) and click Search.</P></DIV> <DIV><P>In Search Results click 1111BBB NISSAN NAVARA - 2019.</P></DIV> <DIV><P>On the Enter mileage panel click Skip, then click Continue.</P></DIV> <DIV><P>On the Bay screen select Bay - 01 and click Assign Bay.</P></DIV> <DIV><P>Click Filter Items (right of the item groups).</P></DIV> <DIV><P>Switch on Compatible with the vehicle.</P></DIV> <DIV><P>Click Apply.</P></DIV> <DIV><P>Review the item list.</P></DIV> <DIV><P>Run the item match query.</P></DIV> <DIV><P>Only compatible customer items are listed (for 1111BBB: Battery 70Ah, 1520865F0E), each with the Compatible tag; the list equals the matched codes in the database.</P></DIV>

### [Core] 2358 TC-VIS-037 — Show the same compatibility in VIS results and the item list
<DIV><P>Open MAC1 and confirm the company QA - Company and the branch on the header.</P></DIV> <DIV><P>Click the Menu icon (top left), then click Workorder under Quick Access.</P></DIV> <DIV><P>On Vehicles List, Plate Number tab, type 1111BBB with the keypad (use ABC.. for the letters) and click Search.</P></DIV> <DIV><P>In Search Results click 1111BBB NISSAN NAVARA - 2019.</P></DIV> <DIV><P>On the Enter mileage panel click Skip, then click Continue.</P></DIV> <DIV><P>On the Bay screen select Bay - 01 and click Assign Bay.</P></DIV> <DIV><P>Click the three dots menu next to the WO number (top left).</P></DIV> <DIV><P>On the Cart Actions tab click Vehicle Advisory.</P></DIV> <DIV><P>Note the compatible items.</P></DIV> <DIV><P>Click the back arrow.</P></DIV> <DIV><P>Click Filter Items (right of the item groups).</P></DIV> <DIV><P>Switch on Compatible with the vehicle.</P></DIV> <DIV><P>Click Apply.</P></DIV> <DIV><P>Compare the list with the noted items.</P></DIV> <DIV><P>The items in the compatible list of VIS and the items tagged Compatible in the item list are the same.</P></DIV>

### [Core] 2367 TC-VIS-046 — Show Added to Current WO in green for services in this Work Order
<DIV><P>Open MAC1 and confirm the company QA - Company and the branch on the header.</P></DIV> <DIV><P>Click the Menu icon (top left), then click Workorder under Quick Access.</P></DIV> <DIV><P>On Vehicles List, Plate Number tab, type 1111BBB with the keypad (use ABC.. for the letters) and click Search.</P></DIV> <DIV><P>In Search Results click 1111BBB NISSAN NAVARA - 2019.</P></DIV> <DIV><P>On the Enter mileage panel click Skip, then click Continue.</P></DIV> <DIV><P>On the Bay screen select Bay - 01 and click Assign Bay.</P></DIV> <DIV><P>Add the service RService to the cart from the item list.</P></DIV> <DIV><P>Click the three dots menu next to the WO number (top left).</P></DIV> <DIV><P>On the Cart Actions tab click Vehicle Advisory.</P></DIV> <DIV><P>Click the Maintenance tab.</P></DIV> <DIV><P>RService shows the status Added to Current WO in green.</P></DIV>

### [Core] 2371 TC-VIS-050 — Show the completed Work Order in Vehicle History on the next visit
<DIV><P>Open MAC1 and confirm the company QA - Company and the branch on the header.</P></DIV> <DIV><P>Click the Menu icon (top left), then click Workorder under Quick Access.</P></DIV> <DIV><P>On Vehicles List, Plate Number tab, type 1111BBB with the keypad (use ABC.. for the letters) and click Search.</P></DIV> <DIV><P>In Search Results click 1111BBB NISSAN NAVARA - 2019.</P></DIV> <DIV><P>On the Enter mileage panel click Skip, then click Continue.</P></DIV> <DIV><P>On the Bay screen select Bay - 01 and click Assign Bay.</P></DIV> <DIV><P>Click the three dots menu next to the WO number (top left).</P></DIV> <DIV><P>On the Cart Actions tab click Vehicle Advisory.</P></DIV> <DIV><P>Click the Vehicle History tab.</P></DIV> <DIV><P>Run query B2.</P></DIV> <DIV><P>The Work Order paid in TC-VIS-049 is the newest visit with its date, total and items.</P></DIV>

### [Core] 2423 TC-CD-025 — All payment types in system order
<DIV><P>Open MAC1, confirm company QA - Company and branch Alshellah on the header.</P></DIV> <DIV><P>Click the Menu icon (top left), then Close Day under Quick Access; on Enter Pin Code type the PIN (.env) and click Close Day.</P></DIV> <DIV><P>On Close a Working Day click the oldest day in the list (arrow on the right).</P></DIV> <DIV><P>Click Next to step 2 Counted Payment.</P></DIV> <DIV><P>All payment types appear in the system sequence (on 1.2.566: Cash, Mada Pay, Visa, Mastercard, Hala; since 2026-12-10 the lookup is Cash, Credit Card, Al Rajhi Mokafaa, Tasheel, Hala, Tabby, Tamara, MISPay, stc Qitaf; whether Close Day lists Credit Card once or per card type is open, question PM-9) with No. of Vouchers, Calculated, Counted value and Variance.</P></DIV>

### [Core] 2486 TC-PM-002 — Each new payment method card shows its icon
<DIV><P>Open MAC1, confirm company QA - Company and branch Alshellah on the header.</P></DIV> <DIV><P>Menu &gt; Workorder, search plate 1111AAA, select it, Skip the mileage, Continue, choose a bay and press Assign Bay.</P></DIV> <DIV><P>Add Car Wash (100.00) and press Payment.</P></DIV> <DIV><P>Look at the cards of the six new methods (scroll for the last row).</P></DIV> <DIV><P>Each of the six new cards shows its own icon above its name.</P></DIV>

### [Core] 2501 TC-PM-017 — Pay with each new method using the required fields only
<DIV><P>Open MAC1, confirm company QA - Company and branch Alshellah on the header.</P></DIV> <DIV><P>Menu &gt; Workorder, search plate 1111AAA, select it, Skip the mileage, Continue, choose a bay and press Assign Bay.</P></DIV> <DIV><P>Add Car Wash (100.00) and press Payment.</P></DIV> <DIV><P>Select Tamara, fill only Holder Name and Holder Mobile Number, press Confirm Payment.</P></DIV> <DIV><P>With a new Work Order each time, repeat for Tabby, MISPay and Tasheel (Name and Mobile only), then stc Qitaf and Al Rajhi Mokafaa (Mobile only, Holder Name empty).</P></DIV> <DIV><P>Every payment is accepted without the optional fields. In the database (Q7) PaymentInfoJson holds only the keys of the filled fields; empty optional fields are not saved.</P></DIV>

### [Core] 2504 TC-PM-020 — Holder Mobile Number rejects letters and a too short number
<DIV><P>Open MAC1, confirm company QA - Company and branch Alshellah on the header.</P></DIV> <DIV><P>Menu &gt; Workorder, search plate 1111AAA, select it, Skip the mileage, Continue, choose a bay and press Assign Bay.</P></DIV> <DIV><P>Add Car Wash (100.00) and press Payment.</P></DIV> <DIV><P>Select Tamara, Holder Name &apos;Test&apos;, Holder Mobile Number &apos;abcd&apos;, press Confirm Payment.</P></DIV> <DIV><P>Change Holder Mobile Number to &apos;5&apos; and press Confirm Payment.</P></DIV> <DIV><P>Both values are rejected with a validation message and no payment is saved. The exact mobile format and message are to be confirmed by the business.</P></DIV>

### [Core] 2506 TC-PM-022 — Arabic text and special characters in the detail fields are saved as typed
<DIV><P>Open MAC1, confirm company QA - Company and branch Alshellah on the header.</P></DIV> <DIV><P>Menu &gt; Workorder, search plate 1111AAA, select it, Skip the mileage, Continue, choose a bay and press Assign Bay.</P></DIV> <DIV><P>Add Car Wash (100.00) and press Payment.</P></DIV> <DIV><P>Select Tasheel, type the Holder Name in Arabic, fill Holder Mobile Number, Cashier Notes &apos;Test #1 / A-B &amp; C&apos;.</P></DIV> <DIV><P>Press Confirm Payment.</P></DIV> <DIV><P>The payment line shows the Arabic name; in the database (Q7) HolderName and CashierNotes read back exactly as typed.</P></DIV>

### [Core] 2507 TC-PM-023 — Two different digital methods on one invoice are not allowed
<DIV><P>Open MAC1, confirm company QA - Company and branch Alshellah on the header.</P></DIV> <DIV><P>Menu &gt; Workorder, search plate 1111AAA, select it, Skip the mileage, Continue, choose a bay and press Assign Bay.</P></DIV> <DIV><P>Add Car Wash (100.00) and press Payment.</P></DIV> <DIV><P>Select MISPay, fill Holder Name and Mobile, change the amount to 60.00, press Confirm Payment.</P></DIV> <DIV><P>Select Al Rajhi Mokafaa, fill Holder Mobile Number, keep 40.00, press Confirm Payment.</P></DIV> <DIV><P>The MISPay line is added and Remaining is 40.00. The second digital method (Al Rajhi Mokafaa) is not accepted: a message blocks it, no second line is added and the invoice is not created; the remaining 40.00 can be paid with Cash. The database has no invoice with two digital lines from this case (Q5). Message text to be recorded at execution.</P></DIV>

### [Core] 2508 TC-PM-024 — Split one invoice between a new method and Cash
<DIV><P>Open MAC1, confirm company QA - Company and branch Alshellah on the header.</P></DIV> <DIV><P>Menu &gt; Workorder, search plate 1111AAA, select it, Skip the mileage, Continue, choose a bay and press Assign Bay.</P></DIV> <DIV><P>Add Car Wash (100.00) and press Payment.</P></DIV> <DIV><P>Select stc Qitaf, fill Holder Mobile Number, change the amount to 70.00, press Confirm Payment.</P></DIV> <DIV><P>Select Cash, keep 30.00, press Confirm Payment.</P></DIV> <DIV><P>The invoice is created with Remaining 0. In the database (Q5) one receipt holds a stc Qitaf line (ID 9, 70) and a Cash line (ID 1, 30); the Cash line PaymentInfoJson is {}.</P></DIV>

### [Core] 2510 TC-PM-026 — POS Dashboard Cash tab lists the new methods with their amounts
<DIV><P>Open MAC1, confirm company QA - Company and branch Alshellah on the header.</P></DIV> <DIV><P>Dashboard &gt; Cash &gt; Daily: note the Tamara row and Net Electronic Payments Received.</P></DIV> <DIV><P>Menu &gt; Workorder, search plate 1111AAA, select it, Skip the mileage, Continue, choose a bay and press Assign Bay.</P></DIV> <DIV><P>Add Car Wash (100.00) and press Payment.</P></DIV> <DIV><P>Pay 100.00 with Tamara (Name and Mobile) and close Share Options.</P></DIV> <DIV><P>Back on Dashboard &gt; Cash &gt; Daily, read the same values.</P></DIV> <DIV><P>Tamara Received and Net increase by 100.00, Net Electronic Payments Received increases by 100.00, and every row matches Q4 for the day.</P></DIV>

### [Core] 2512 TC-PM-028 — Executive Summary after an invoice paid with a new method
<DIV><P>Open MAC1, confirm company QA - Company and branch Alshellah on the header.</P></DIV> <DIV><P>Dashboard &gt; Overview: capture the Executive Summary values.</P></DIV> <DIV><P>Menu &gt; Workorder, search plate 1111AAA, select it, Skip the mileage, Continue, choose a bay and press Assign Bay.</P></DIV> <DIV><P>Add Car Wash (100.00) and press Payment.</P></DIV> <DIV><P>Pay 100.00 with Tasheel and close Share Options.</P></DIV> <DIV><P>Capture the Executive Summary values again.</P></DIV> <DIV><P>Daily Sales (Incl. VAT) increases by 100.00, Daily Net Sales (Excl. VAT) by 86.96 and Output VAT by 13.04; Gross Profit and Gross Margin change by the invoice net minus its cost; the changes match the invoice in the database.</P></DIV>

### [Core] 2513 TC-PM-029 — Return of an invoice paid with a new method is refunded in Cash only
<DIV><P>Open MAC1, confirm company QA - Company and branch Alshellah on the header.</P></DIV> <DIV><P>Open the invoice return for that invoice and return Car Wash.</P></DIV> <DIV><P>Look at the refund methods and confirm the return.</P></DIV> <DIV><P>Only Cash is offered as refund method (business rule confirmed 2026-11-13); the return is saved with a Cash refund line (SalReturnReceiptPayment, PaymentMethodID 1); on Dashboard &gt; Cash the refund shows under Cash and Tabby Refunds stay 0.00.</P></DIV>

### [Core] 2581 TC-ABT-012 — Show the date and time of the last successful synchronization
<DIV><P>Open System &amp; Devices &gt; About</P></DIV> <DIV><P>Check Last Successful Synchronization Date and Time</P></DIV> <DIV><P>The date and time match the last successful synchronization. On a terminal without synchronization (online mode) the field is not shown or is marked as not applicable.</P></DIV>

### [Core] 2588 TC-SGN-001 — Log in with a registered mobile number and OTP
<DIV><P>Select the country/region (flag and code)</P></DIV> <DIV><P>Enter the registered mobile number and continue</P></DIV> <DIV><P>Enter the 6-digit OTP received on the mobile and click Verify</P></DIV> <DIV><P>An OTP is sent, the Verification screen shows &apos;Please enter the OTP that has been sent to your mobile&apos; with the number masked (e.g. 079****777), and after a valid OTP the user is logged in.</P></DIV>

### [Core] 2606 TC-SGN-019 — Change the password and log in with the new one
<DIV><P>Enter a valid new password in both fields</P></DIV> <DIV><P>Click Change password</P></DIV> <DIV><P>Log in with the email and the new password</P></DIV> <DIV><P>The message &apos;Your password has been changed successfully, keep it safety.&apos; is shown and login works with the new password.</P></DIV>

### [Core] 2607 TC-SGN-020 — Keep the user logged in after closing and reopening the app
<DIV><P>Close MAC1</P></DIV> <DIV><P>Open MAC1 again</P></DIV> <DIV><P>Log out, close and reopen MAC1</P></DIV> <DIV><P>After reopening the user is still logged in; after Log out the Sign in screen is shown.</P></DIV>

### [Core] 2623 TC-GDB-012 — Open the Company Dashboard from the company card and keep the last company
<DIV><P>Click company A&apos;s card</P></DIV> <DIV><P>Exit the company and reopen MAC1</P></DIV> <DIV><P>Clicking the card opens the Company Dashboard; with several companies the last logged-in company is kept.</P></DIV>

### [Core] 2640 TC-MOB-006 — KSA: store a number typed with 05 in the standard format
<DIV><P>Enter 0510000000</P></DIV> <DIV><P>Save</P></DIV> <DIV><P>Check the stored number in the database</P></DIV> <DIV><P>The number is stored as 966510000000 (leading 0 removed).</P></DIV>

### [Core] 2659 TC-USR-008 — Block a user and stop their access
<DIV><P>Choose Block and confirm with Yes, Block</P></DIV> <DIV><P>Check the list and the toast</P></DIV> <DIV><P>On the other POS try to open the company</P></DIV> <DIV><P>The toast &apos;User blocked successfully&apos; appears, the user moves to Blocked, receives a push notification, and can no longer access the company.</P></DIV>

### [Core] 2663 TC-USR-012 — Accept, reject or ignore a join request from the notification
<DIV><P>Check the admin notification text</P></DIV> <DIV><P>Click Ignore on one request</P></DIV> <DIV><P>Click Reject on another</P></DIV> <DIV><P>Click Accept on another</P></DIV> <DIV><P>The notification reads &apos;User {Name} (Mobile: {Mobile Number}) Role: {Role} has requested to join your company&apos;. Ignore hides the message (action still possible from the list), Reject updates the user to rejected, Accept adds the user to the company.</P></DIV>

### [Core] 2678 TC-VEH-008 — Warn about an already registered plate and select the existing vehicle
<DIV><P>Enter the registered plate</P></DIV> <DIV><P>Check the message</P></DIV> <DIV><P>Choose Select this vehicle</P></DIV> <DIV><P>The message &apos;The Vehicle for the entered plate number already registered.&apos; is shown with Select this vehicle and Cancel; selecting continues with the existing vehicle.</P></DIV>

### [Core] 2713 TC-SPS-014 — Add the completed package to the WO with its tax
<DIV><P>Complete all services and confirm</P></DIV> <DIV><P>Check the WO lines, VAT and totals</P></DIV> <DIV><P>Save the WO and check the database</P></DIV> <DIV><P>The package is added with its services and items, and the tax procedure defined for the service package is applied.</P></DIV>

### [Core] 2734 TC-IFP-016 — Create the Item, ItemKindProperties and ItemPriceList records on save
<DIV><P>Save a new product</P></DIV> <DIV><P>Check the three tables in the database</P></DIV> <DIV><P>Records exist in Item, ItemKindProperties and ItemPriceList, and the item is assigned to the WO&apos;s price list with the entered price.</P></DIV>

### [Core] 2735 TC-IFP-017 — Show the new active item in the WO list, filters and search
<DIV><P>Search the item in the WO item list</P></DIV> <DIV><P>Filter by its group</P></DIV> <DIV><P>Add it to the WO</P></DIV> <DIV><P>The item appears in the list, filter and search and is added with its price.</P></DIV>

### [Core] 2741 TC-CUS-004 — Require VAT number and address for a Saudi company customer (ZATCA)
<DIV><P>Leave VAT number and address empty and save</P></DIV> <DIV><P>Fill the VAT number and the full address and save</P></DIV> <DIV><P>Saving is blocked without the VAT number and address; with them the customer is saved.</P></DIV>

### [Core] 2746 TC-CUS-009 — Change the mobile number after a valid OTP
<DIV><P>Change the mobile number and save</P></DIV> <DIV><P>Enter the OTP received on the new number</P></DIV> <DIV><P>The OTP screen is shown (no SMS service error) and after a valid OTP the new mobile number is saved.</P></DIV>

### [Core] 2751 TC-CUS-014 — Use a customer created on the Work Order and sync it
<DIV><P>Create a customer from the Work Order</P></DIV> <DIV><P>Complete the WO</P></DIV> <DIV><P>Run Sync and check the customer on the server</P></DIV> <DIV><P>The new customer is on the WO, appears in the customer list and is synced to the server.</P></DIV>

### [Core] 2758 TC-BAY-005 — Mark a capacity-1 bay as occupied and block a second vehicle
<DIV><P>Create a WO and assign the bay</P></DIV> <DIV><P>Check Is Occupied in the database</P></DIV> <DIV><P>Create a second WO and try to assign the same bay</P></DIV> <DIV><P>After the first WO the bay has Is Occupied = 1; the second vehicle cannot be assigned to it.</P></DIV>

### [Core] 2759 TC-BAY-006 — Return the bay to Available when the service is completed
<DIV><P>Complete the WO</P></DIV> <DIV><P>Check the bay status in the next WO and in the database</P></DIV> <DIV><P>The bay is Available again (Is Occupied = 0).</P></DIV>

### [Core] 2774 TC-ITD-008 — Show the real stock quantity and Out of Stock
<DIV><P>Open Item Details of A</P></DIV> <DIV><P>Compare with InvStoreTransaction</P></DIV> <DIV><P>Open Item Details of B</P></DIV> <DIV><P>A shows the quantity calculated from stock transactions; B shows &apos;Out of Stock&apos;.</P></DIV>

### [Core] 2776 TC-ITD-010 — Change the price for this voucher only
<DIV><P>Change the price with the toggle set to this voucher only</P></DIV> <DIV><P>Save</P></DIV> <DIV><P>Check the price list and a new WO</P></DIV> <DIV><P>The current WO line uses the new price; the price list and the next WO keep the old price.</P></DIV>

### [Core] 2777 TC-ITD-011 — Change the price for all next vouchers
<DIV><P>Change the price with the toggle set to all next vouchers</P></DIV> <DIV><P>Save</P></DIV> <DIV><P>Check the price list and a new WO</P></DIV> <DIV><P>The current/base price list is updated and the next WO uses the new price.</P></DIV>

### [Core] 2787 TC-ITD-021 — Reset the price and keep the screen responsive after changing the unit in the cart
<DIV><P>Change the unit of the line</P></DIV> <DIV><P>Check the price</P></DIV> <DIV><P>Click other items in the cart</P></DIV> <DIV><P>The price changes to the new unit&apos;s price and the items stay clickable.</P></DIV>

### [Core] 2798 TC-VCL-009 — Print a voucher with the template of its type
<DIV><P>Print the WO from the list</P></DIV> <DIV><P>Print the invoice from the list</P></DIV> <DIV><P>Export one of them to PDF</P></DIV> <DIV><P>The WO prints with the WO template and the invoice with the invoice template; PDF export works.</P></DIV>

### [Core] 2805 TC-SPD-004 — Keep the package details after saving and reopening the WO
<DIV><P>Save the WO</P></DIV> <DIV><P>Reopen it and open the package details</P></DIV> <DIV><P>Check the WO lines in the database</P></DIV> <DIV><P>The same services, items and quantities are shown and stored.</P></DIV>

### [Core] 2815 TC-IFS-009 — Put the price on the WO price list and continue the transaction
<DIV><P>Save a new service with price 50</P></DIV> <DIV><P>Add it to the same WO</P></DIV> <DIV><P>Check ItemPriceList in the database</P></DIV> <DIV><P>The service is added to the current WO at 50 and the price is stored on the WO&apos;s current price list.</P></DIV>

### [Core] 2828 TC-IFSP-012 — Labor Only: price is the sum of the service prices and no items are needed
<DIV><P>Create a Labor Only package with both services and no items</P></DIV> <DIV><P>Save and add it to a WO</P></DIV> <DIV><P>The package saves without items and its price is 50 (sum of the services).</P></DIV>

### [Core] 2829 TC-IFSP-013 — Labor & Item: require items for the service and include their value
<DIV><P>Add a service without any item and save</P></DIV> <DIV><P>Add the item requirement and save</P></DIV> <DIV><P>Add the package to a WO</P></DIV> <DIV><P>Without an item the package is not created; with items it saves and the WO price includes the item values.</P></DIV>

### [Core] 2830 TC-IFSP-014 — Apply Editable Qty Yes and No in the Work Order
<DIV><P>Add the package to a WO</P></DIV> <DIV><P>Try to change both quantities</P></DIV> <DIV><P>The Yes item quantity can be changed; the No item quantity cannot be changed in the normal package flow.</P></DIV>

### [Core] 2852 TC-OB-017 — Submit and create the stock transaction
<DIV><P>Submit</P></DIV> <DIV><P>Check InvStoreTransaction and InvStockIn</P></DIV> <DIV><P>Check CURRENT Qty on the POS Dashboard Inventory tab and the Executive Summary Inventory Value</P></DIV> <DIV><P>New rows exist in InvStoreTransaction and InvStockIn, store quantity = previous + 100, and the dashboard quantity, status and inventory value change accordingly.</P></DIV>

### [Core] 2853 TC-OB-018 — Block editing a submitted opening balance
<DIV><P>Open it and try to edit</P></DIV> <DIV><P>Direct editing is not allowed (corrections are done with a Stock Adjustment).</P></DIV>

### [Core] 2857 TC-OB-022 — Import a valid Excel file
<DIV><P>Upload the file</P></DIV> <DIV><P>Check the grid</P></DIV> <DIV><P>All items are imported with unit, status, qty and cost; the summary shows them as successful.</P></DIV>

### [Core] 2865 TC-DRW-003 — Open the drawer only for cash with mode 'Open when payment method is cash'
<DIV><P>Confirm a sale paid by cash</P></DIV> <DIV><P>Confirm a sale paid by card</P></DIV> <DIV><P>The drawer opens for the cash sale and does not open for the card sale.</P></DIV>

### [Core] 2866 TC-DRW-004 — Never open the drawer with mode 'Not opened'
<DIV><P>Confirm a sale paid by cash</P></DIV> <DIV><P>The drawer does not open.</P></DIV>

### [Core] 2872 TC-CPR-003 — Show the company information
<DIV><P>Open the Information tab</P></DIV> <DIV><P>Compare each value with the Portal</P></DIV> <DIV><P>Company name and logo, business type, address (country, city, district, postal code, street, building, additional address), contacts (mobile, email, website) and VAT number match the Portal.</P></DIV>

### [Core] 2897 TC-WF-002 — Use the built-in workflow New > Draft > Submit when EnableWorkflow = No
<DIV><P>Create a document (e.g. Opening Balance), save it as draft</P></DIV> <DIV><P>Submit it</P></DIV> <DIV><P>Check its status history</P></DIV> <DIV><P>The document goes New &gt; Draft &gt; Submit with the built-in workflow.</P></DIV>

### [Core] 2899 TC-WF-004 — Keep mandatory validations and stock integrity with the built-in workflow
<DIV><P>Try to submit a document that fails a mandatory validation (e.g. no items)</P></DIV> <DIV><P>Submit a valid stock document and check the stock tables</P></DIV> <DIV><P>The invalid submit is blocked; the valid one creates its stock transactions correctly.</P></DIV>

### [Core] 2904 TC-MIL-003 — Reject a mileage lower than the last
<DIV><P>Enter 49,500</P></DIV> <DIV><P>Click OK</P></DIV> <DIV><P>The message shows the entered mileage must be greater than the last recorded mileage of 50,000 KM and OK stays blocked.</P></DIV>

### [Core] 2909 TC-MIL-008 — Override a lower mileage with the permission
<DIV><P>Enter 49,500</P></DIV> <DIV><P>Choose Override &amp; Continue and enter the current and a valid previous value</P></DIV> <DIV><P>Check the confirmation message and confirm</P></DIV> <DIV><P>The message &apos;The entered mileage (49,500 KM) is less than the last recorded mileage (50,000 KM). Do you want to continue?&apos; with Cancel and Override &amp; Continue is shown; after confirm the mileage is saved, the difference is -500 KM and marked as overridden.</P></DIV>

### [Core] 2912 TC-MIL-011 — Keep a mileage history and save the mileage type on the WO
<DIV><P>Complete a WO with a new valid mileage</P></DIV> <DIV><P>Check the vehicle current mileage, the mileage history and the WO in the database</P></DIV> <DIV><P>The vehicle current mileage is the new value, the old reading stays in the history with source, WO, user and override flag, and the WO stores the mileage and its type.</P></DIV>

### [Core] 2918 TC-RPE-002 — Invoice report: filters, columns and split payments
<DIV><P>Filter by date, invoice number, payment method and plate number in turn</P></DIV> <DIV><P>Check the columns and the split-paid invoice</P></DIV> <DIV><P>Each filter works; columns are Invoice Number, Date, Customer, Plate, Subtotal, Discount, Tax, Total, Paid, Outstanding, Payment Method, Status and Created By; the split invoice shows a payment breakdown; data and pages are numbered.</P></DIV>

### [Core] 2919 TC-RPE-003 — Daily Sales report: summary and details
<DIV><P>Filter by date, plate, voucher number and payment method</P></DIV> <DIV><P>Compare the summary with the database</P></DIV> <DIV><P>Summary shows Gross Sales, Discounts, Returns, Net Sales, Tax and Net Receipts (Net Sales and Net Receipts separate); details show Date, Invoice Number, Voucher Number, Customer, Plate, Payment Method, Amount, Tax and Status.</P></DIV>

### [Core] 2922 TC-RPE-006 — Inventory Balance report: opening and closing for the period
<DIV><P>Run the report for a past date range</P></DIV> <DIV><P>Compare Opening, Stock In, Stock Out and Closing with InvStoreTransaction</P></DIV> <DIV><P>Opening is the balance at the start of the period and Closing at its end (not today&apos;s stock); Item Cost and Inventory Value are correct; headers repeat on all pages.</P></DIV>

### [Core] 2927 TC-RPE-011 — End of Day report: closed by and payment totals
<DIV><P>Filter by date, closed by user and payment method</P></DIV> <DIV><P>Compare with the closing day data</P></DIV> <DIV><P>Columns include Date, Terminal, Branch, Opening Balance, Cash Sales, Cash In/Out, Refunds, Expected and Actual Cash, Difference, other payment totals, Closed By and Closing Date/Time; the closed-by filter returns that user&apos;s days.</P></DIV>

### [Core] 2937 TC-WOR-003 — Match the WO Detail report count and totals with the database
<DIV><P>Run the report for the range</P></DIV> <DIV><P>Compare the count and the totals with SalWorkOrder data</P></DIV> <DIV><P>The number of WOs and each WO&apos;s totals and tax match the database.</P></DIV>

### [Core] 2939 TC-WOR-005 — Match the WO report lines and totals with the WO
<DIV><P>Run the WO report for that WO&apos;s date</P></DIV> <DIV><P>Compare item lines and totals with the WO and the database</P></DIV> <DIV><P>Line totals, discount, tax and grand total match.</P></DIV>

### [Core] 2950 TC-DSH-010 — Save & Send the entered mobile to the customer
<DIV><P>Enter a valid mobile and click Save &amp; Send</P></DIV> <DIV><P>Check the customer record</P></DIV> <DIV><P>The SMS is sent and the customer&apos;s mobile is updated with the number.</P></DIV>

### [Core] 2957 TC-DSH-017 — Keep the document status unchanged after sharing
<DIV><P>Print and send the invoice</P></DIV> <DIV><P>Check its status and totals in the database</P></DIV> <DIV><P>The financial and operational status of the invoice is unchanged.</P></DIV>

### [Full] 1894 TC-POS-009 — Show New Sales when yesterday is zero and today is positive
<DIV><P>Open Overview.</P></DIV> <DIV><P>Read the sales growth indicator.</P></DIV> <DIV><P>The indicator displays “New Sales”, not an error, infinity, or a division-by-zero result.</P></DIV>

### [Full] 1924 TC-POS-029 — Calculate current Inventory Value
<DIV><P>Open the Executive Summary.</P></DIV> <DIV><P>Read Inventory Value.</P></DIV> <DIV><P>Inventory Value is 2,250 JOD, calculated as current stock quantity multiplied by inventory unit cost and summed across eligible items.</P></DIV>

### [Full] 1942 TC-POS-046 — Calculate Refund Amount and Return Rate using return date
<DIV><P>Apply a period containing the return document date.</P></DIV> <DIV><P>Read Refunds Amount and Return Rate.</P></DIV> <DIV><P>Apply a period containing only the original invoice date.</P></DIV> <DIV><P>Refunds Amount is 200 JOD and Return Rate is 4.0% for the first period; only confirmed returns are included, based on return document date. Draft/cancelled/rejected returns are excluded.</P></DIV>

### [Full] 1948 TC-POS-078 — Include documents on the boundary dates of a custom range
<DIV><P>Apply From = To = a single day and inspect the records.</P></DIV> <DIV><P>Apply a multi-day range whose ends match the boundary documents.</P></DIV> <DIV><P>Both ends of the range are inclusive. Documents on the From and To dates are included and documents outside are excluded. KPIs and tab counts match the listed records.</P></DIV>

### [Full] 1949 TC-POS-079 — Verify Items and Method values for multi-quantity, multi-line, and split-paid documents
<DIV><P>Open Sales → All for the range.</P></DIV> <DIV><P>Inspect the Items, Method, Amount, and Status columns for each row.</P></DIV> <DIV><P>&#8226; <b>Items:</b> shows the number of distinct lines (INV-1 = 1, INV-2 = 3), not the total quantity.<br/>&#8226; <b>Method:</b> INV-3 lists both methods (Cash + Credit Card). The return row shows its refund method.<br/>&#8226; <b>Amount:</b> the return row shows the return document number and the return amount, visibly distinguished as a refund.</P></DIV>

### [Full] 1972 TC-POS-087 — Exclude inactive items from Inventory counts, value, and grid
<DIV><P>Record the Inventory counts and Stock Value.</P></DIV> <DIV><P>Deactivate the test item, or use an existing inactive item.</P></DIV> <DIV><P>Re-open Inventory and search for the item.</P></DIV> <DIV><P>The inactive item is excluded from the All and category counts, from Stock Value, and from the grid and search results. The Overview inventory KPI changes the same way.</P></DIV>

### [Full] 1985 TC-SST-007 — Reject a zero or negative reminder period
<DIV><P>Enter Next Reminder Period = 0, Period Unit = Months, and save.</P></DIV> <DIV><P>A validation message states the period must be positive. The item is not saved.</P></DIV> <DIV><P>Enter Next Reminder Period = -3 and save.</P></DIV> <DIV><P>A validation message states the period must be positive. The item is not saved.</P></DIV>

### [Full] 1996 TC-SST-018 — Show a message when the Work Order has no eligible items
<DIV><P>Create a Work Order for a QA vehicle and add only the unconfigured item.</P></DIV> <DIV><P>Open the Work Order menu and select Service Reminder Sticker.</P></DIV> <DIV><P>A clear message states that the Work Order has no items configured for a service sticker. Nothing prints.</P></DIV>

### [Full] 2005 TC-SST-027 — Block printing of an unconfigured item when manual entry is not allowed
<DIV><P>Open Service Reminder Sticker for the Work Order and select the unconfigured item.</P></DIV> <DIV><P>Try to print the sticker.</P></DIV> <DIV><P>The message "Please configure the service sticker data for this item or service and set the required details to continue." is shown. Printing does not proceed.</P></DIV>

### [Full] 2047 TC-SOC-012 — Printer Name must be unique within the terminal
<DIV><P>Open Add Printer and select another detected printer.</P></DIV> <DIV><P>Enter MAC One Printer Name "QA PDF Printer" and save.</P></DIV> <DIV><P>The message "This printer name already exists. Please enter a different name." is shown and the printer is not saved.</P></DIV> <DIV><P>Enter "qa pdf printer" (different letter case) and save.</P></DIV> <DIV><P>The duplicate message is shown and the printer is not saved.</P></DIV>

### [Full] 2065 TC-SOC-030 — Print Count rejects invalid values
<DIV><P>Enter Print Count 0 and save.</P></DIV> <DIV><P>The value is not accepted, or a clear validation message is shown.</P></DIV> <DIV><P>Enter Print Count -1 and save.</P></DIV> <DIV><P>The value is not accepted, or a clear validation message is shown.</P></DIV> <DIV><P>Enter Print Count 1.5 and then letters.</P></DIV> <DIV><P>Decimals and letters are not accepted.</P></DIV>

### [Full] 2075 TC-SOC-040 — Share a document by Email
<DIV><P>Open a confirmed Sales Invoice, click the share option button and choose Email.</P></DIV> <DIV><P>The email is sent to the customer email.</P></DIV> <DIV><P>Open the received email.</P></DIV> <DIV><P>The invoice is attached as PDF using layout B.</P></DIV>

### [Full] 2200 TC-WO-003 — Search a vehicle by VIN
<DIV><P>Workorder, VIN Number tab</P></DIV> <DIV><P>Type the BMW VIN 12222223334H66888</P></DIV> <DIV><P>Search</P></DIV> <DIV><P>Only the BMW M5 is listed</P></DIV>

### [Full] 2209 TC-WO-013 — Remove a line
<DIV><P>Remove the Car Wash line</P></DIV> <DIV><P>Only Tire left, Total 500.00</P></DIV>

### [Full] 2210 TC-WO-014 — Search an item in the catalog
<DIV><P>Type "Brake" in the item search</P></DIV> <DIV><P>QA_SST Brake Check is shown, other items hidden</P></DIV>

### [Full] 2246 TC-WO-064 — Two WOs open at the same time
<DIV><P>Start a WO for vehicle A</P></DIV> <DIV><P>New, start a WO for vehicle B</P></DIV> <DIV><P>Switch back to A</P></DIV> <DIV><P>Each WO keeps its own cart and bay; counter shows 2</P></DIV>

### [Full] 2359 TC-VIS-038 — Do not show the tag on items without confirmed compatibility
<DIV><P>Open MAC1 and confirm the company QA - Company and the branch on the header.</P></DIV> <DIV><P>Click the Menu icon (top left), then click Workorder under Quick Access.</P></DIV> <DIV><P>On Vehicles List, Plate Number tab, type 1111BBB with the keypad (use ABC.. for the letters) and click Search.</P></DIV> <DIV><P>In Search Results click 1111BBB NISSAN NAVARA - 2019.</P></DIV> <DIV><P>On the Enter mileage panel click Skip, then click Continue.</P></DIV> <DIV><P>On the Bay screen select Bay - 01 and click Assign Bay.</P></DIV> <DIV><P>Review cards of items not returned by VIS (for example Car Wash, Tire - Item).</P></DIV> <DIV><P>No Compatible tag is shown on these cards.</P></DIV>

### [Full] 2582 TC-ABT-013 — Open the About screen while the application is offline
<DIV><P>Close the About screen</P></DIV> <DIV><P>Disconnect the network of the PC</P></DIV> <DIV><P>Open System &amp; Devices &gt; About</P></DIV> <DIV><P>Reconnect the network</P></DIV> <DIV><P>The screen opens without crashing and shows the last successfully retrieved information with its last-updated timestamp where available.</P></DIV>

### [Full] 2596 TC-SGN-009 — Show the forgot-password warning after 3 failed password attempts
<DIV><P>Enter a wrong password twice and check the screen</P></DIV> <DIV><P>Enter a wrong password a third time</P></DIV> <DIV><P>After 2 failed attempts no warning appears. After the 3rd the message &apos;It seems you forgot your password. You can reset it or request an OTP to enter in the password field.&apos; appears with Forgot your password and Login by OTP buttons.</P></DIV>

### [Full] 2603 TC-SGN-016 — Reject an OTP after its expiry time
<DIV><P>Request an OTP</P></DIV> <DIV><P>Wait longer than the expiry time</P></DIV> <DIV><P>Enter the received OTP and verify</P></DIV> <DIV><P>The expired OTP is not accepted.</P></DIV>

### [Full] 2628 TC-GDB-017 — Require the admin PIN before Remove Company
<DIV><P>Choose Remove Company</P></DIV> <DIV><P>Enter a wrong PIN</P></DIV> <DIV><P>Cancel</P></DIV> <DIV><P>A PIN is requested; with a wrong PIN or cancel the company is not removed.</P></DIV>

### [Full] 2643 TC-MOB-009 — KSA: reject a number with an invalid network prefix
<DIV><P>Enter a 9-digit number that does not start with a listed network prefix (e.g. 520000000)</P></DIV> <DIV><P>Continue or save</P></DIV> <DIV><P>The message &apos;Invalid phone number format&apos; is shown and the number is not accepted.</P></DIV>

### [Full] 2674 TC-VEH-004 — Reject a VIN that is not 17 characters
<DIV><P>Enter a 16-character VIN</P></DIV> <DIV><P>Enter an 18-character VIN</P></DIV> <DIV><P>Enter a 17-character VIN</P></DIV> <DIV><P>16 and 18 characters show &apos;Incorrect VIN number, please reenter again&apos;; 17 characters are accepted.</P></DIV>

### [Full] 2685 TC-VEH-015 — Accept only past, current and next year
<DIV><P>Enter the current year + 1</P></DIV> <DIV><P>Enter the current year + 2</P></DIV> <DIV><P>Check the hint of the field</P></DIV> <DIV><P>Current + 1 is accepted, current + 2 is rejected, and the hint explains the limit.</P></DIV>

### [Full] 2714 TC-SPS-015 — Not allow an item without a defined price
<DIV><P>Try to select and sell the item in the package</P></DIV> <DIV><P>The item without price cannot be sold.</P></DIV>

### [Full] 2725 TC-IFP-007 — Accept an empty barcode and reject a duplicate barcode
<DIV><P>Save an item without a barcode</P></DIV> <DIV><P>Save another item with barcode 1234567890</P></DIV> <DIV><P>The item without barcode is saved; the duplicate barcode is rejected.</P></DIV>

### [Full] 2732 TC-IFP-014 — Reject a selling price of zero or less
<DIV><P>Enter selling price 0 and save</P></DIV> <DIV><P>Enter -1 and save</P></DIV> <DIV><P>Enter 0.01 and save</P></DIV> <DIV><P>0 and -1 are rejected; 0.01 is accepted.</P></DIV>

### [Full] 2760 TC-BAY-007 — Allow unlimited vehicles with capacity 0
<DIV><P>Save a bay with Max Vehicles Capacity = 0</P></DIV> <DIV><P>Assign it to three pending WOs</P></DIV> <DIV><P>Capacity 0 is accepted and the bay can take any number of vehicles.</P></DIV>

### [Full] 2785 TC-ITD-019 — Prevent removing the default unit
<DIV><P>Try to remove the default unit</P></DIV> <DIV><P>Removal is prevented.</P></DIV>

### [Full] 2823 TC-IFSP-007 — Block adding the same service twice
<DIV><P>Add Oil Change again</P></DIV> <DIV><P>The same service is not added a second time.</P></DIV>

### [Full] 2839 TC-OB-004 — Block a date before the system start date
<DIV><P>Set the date one day before the system start date and save</P></DIV> <DIV><P>Set it to the start date and save</P></DIV> <DIV><P>The earlier date is rejected; the start date is accepted.</P></DIV>

### [Full] 2854 TC-OB-019 — Block an opening balance for an item already opened or with transactions
<DIV><P>Add A to a new opening balance</P></DIV> <DIV><P>Add B to a new opening balance</P></DIV> <DIV><P>Both are prevented.</P></DIV>

### [Full] 2858 TC-OB-023 — Import a file with some invalid rows
<DIV><P>Upload the file</P></DIV> <DIV><P>Check the summary</P></DIV> <DIV><P>Download the error file</P></DIV> <DIV><P>Valid rows are imported, invalid rows are not; the summary shows success and failed counts and the error file lists the failed items with their errors.</P></DIV>

### [Full] 2911 TC-MIL-010 — Not offer override to a user without the permission
<DIV><P>Enter a lower mileage</P></DIV> <DIV><P>No override option is shown and the WO is blocked.</P></DIV>

### [Full] 2929 TC-RPE-013 — Reject Date From after Date To
<DIV><P>Set Date From after Date To and search</P></DIV> <DIV><P>A validation message is shown and the report does not run.</P></DIV>

### [Full] 2931 TC-RPE-015 — Totals cover the whole filtered result and show a no-results message
<DIV><P>Check the totals on page 1 and the last page</P></DIV> <DIV><P>Search with filters that match nothing</P></DIV> <DIV><P>Totals reflect the complete filtered result, not only the page; no matches shows a no-results message.</P></DIV>

### [Full] 2945 TC-DSH-005 — Block printing when no printer is assigned
<DIV><P>Choose Hard Copy</P></DIV> <DIV><P>Printing is blocked and a message says a printer must be configured, guiding to the sharing configuration.</P></DIV>

