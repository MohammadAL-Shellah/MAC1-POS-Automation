from lib import *
import version
def ex(rows): table(['No.', 'What you do', 'Correct result', 'My result'], [[f'<b>{n}</b>', d, r, ''] for n, d, r in rows], [7, 47, 29, 17], 'exr')
def go():
    chapter(18, 'all', 'Practical exercises', 'do the daily work alone and prove it with the correct numbers.')
    p('Do the exercises in this order, in the training company. Write your number in the last column and compare it with the correct result. If it is different, find the reason before you continue.')
    box('care', 'The numbers are right when nobody else sells in the branch on that day, no earlier day is open, the drawer was empty and the default start amount is 500.00. If your opening cash is different, add the difference to every cash result.')
    h('Part 1. Prepare', 'portal')
    ex([(1, 'Open <b>General, Terminal</b> and find your device.', 'Submitted, with your branch'),
        (2, 'Create the product <b>TRAINING Filter</b> with unit, group, 15% tax, Max Discount 10 and a Business Category. Price in the price list: 40.00.', 'After Sync, MAC1 shows 46.00'),
        (3, 'Create the service <b>TRAINING Wash</b> in the same way. Price in the price list: 86.96.', 'MAC1 shows 100.00'),
        (4, 'Create the discount <b>TRAINING 10</b>: type Item, 10 Percentage, with a tax procedure, a reason and valid dates.', 'Submitted')])
    h('Part 2. Open the day and fill the store', 'mac')
    ex([(5, 'Press Sync, then <b>Open Day</b>.', 'Opening cash 500.00'),
        (6, 'Opening Balance: 10 TRAINING Filter with a cost of 20.', 'Quantity 10, value 200'),
        (7, 'Stock Adjustment, Stock Out: 1 filter is damaged.', 'Quantity 9')])
    h('Part 3. Sell and return', 'mac')
    ex([(8, 'Work Order with 1 filter and 1 wash. Pay in cash.', 'Total 146.00. Quantity 8. Expected Cash 646.00'),
        (9, 'Work Order with 2 filters. Pay 50.00 in cash and the rest by card.', 'Card 42.00. Quantity 6. Expected Cash 696.00'),
        (10, 'Work Order with 1 filter and the discount TRAINING 10. Pay by card.', 'Total 41.40. Quantity 5. Expected Cash stays 696.00'),
        (11, 'Work Order with 1 wash. Do not pay. Press <b>Void work order</b>.', 'Status Voided. No number changes'),
        (12, 'Read the Executive Summary on the dashboard.', 'Daily Sales 279.40, Net Sales 242.96, Output VAT 36.44, Gross Profit 162.96'),
        (13, 'Full Return of the invoice from exercise 8.', 'Refund 146.00 in cash. Quantity 6. Expected Cash 550.00')])
    h('Part 4. Close the day', 'mac')
    ex([(14, 'Close Day: count 550.00 and leave 50.00 in the drawer.', 'Match. Cash to Deposit 500.00'),
        (15, 'Open the day in the Portal, <b>Sales, Working Day</b>.', 'Is Closed is on'),
        (16, 'Open <b>Reports, Inventory, Inventory Item Movement</b> for the filter.', 'You can explain every movement: 10, 9, 8, 6, 5, 6')])
    box('tip', 'When you finish, ask your supervisor if the TRAINING records stay for the next trainee.')
    h('Sign-off', new=True)
    p('The trainee fills the first part. The supervisor signs when the trainee can do the work alone.')
    table(['Detail', 'Value'], [[x, ''] for x in ('Trainee', 'Supervisor', 'Company and branch', 'Start date', 'Person to ask when something does not work')], [42, 58], 'k sign')
    table(['The trainee can', 'Date', 'Trainee', 'Supervisor'], [[x, '', '', ''] for x in ('Explain the three applications and the document status', 'Create an item with unit, tax, category and price', 'Open the day with the correct cash', 'Explain the quantity of any item', 'Complete a Work Order with cash, card and mixed payment', 'Use a discount, a void and a return', 'Explain every number on the dashboard', 'Close the day and explain a variance', 'Find the cause of a problem with chapter 16', 'Report a problem with all details')], [49, 15, 18, 18], 'sign')
    table(['Notes of the supervisor'], [['<br><br><br><br>']], [100], 'sign')

    chapter(19, 'mac', 'One page for every day', 'do the daily work with this page only. Print it and keep it beside the device.')
    def card(t, *a): return f'<div><b>{t}</b><ul>' + ''.join(f'<li>{x}</li>' for x in a) + '</ul></div>'
    w('<div class="day">' + card('Morning', 'Sign in and check the company and the branch.', 'Press Sync. An online branch has no Sync button.', 'Is an earlier day open? Close it first.', 'Count the cash and press Open Day.')
      + card('Every car', 'Find the car by plate or VIN.', 'Enter the mileage and choose the bay.', 'Add services and parts. Check price and quantity.', 'Choose a discount, if it is allowed.', 'Payment: Remaining must be 0.', 'Print or send the invoice, and the sticker.')
      + card('Stock', 'Goods arrive: Purchase Invoice, then Submit.', 'Goods are damaged or missing: Stock Out.', 'Customer brings a product back: Return Invoice.', 'Look at Low Stock and Negative every day.')
      + card('Evening', 'Finish, keep or void every pending Work Order.', 'Count the money of every payment method.', 'Explain every variance with a note.', 'Decide what stays in the drawer. Deposit the rest.', 'Read and share the Z-Report.') + '</div>')
    table(['Formula', 'Calculation'], [['Start cash', 'Left in the drawer + default amount'], ['Expected Cash', 'Opening cash + cash sales - cash refunds'], ['Cash to Deposit', 'Total Counted Cash - Left in Drawer'], ['Current quantity', 'Quantity before + in - out'], ['Price with 15% tax', 'Price without tax x 1.15']], [32, 68], 'k small')
    table(['Stop and ask your supervisor when', 'Why'], [['The password was wrong two times', 'The third time locks the user'], ['The cash does not match after a second count', 'Never enter the system amount to hide a difference'], ['A setting or a permission must change', 'It changes the work of other people too'], ['An earlier day is still open', 'Its cash is added to today']], [46, 54], 'k small')
    table(['The problem is in', 'Ask'], [list(x) for x in version.CONTACTS], [32, 68], 'k small')
