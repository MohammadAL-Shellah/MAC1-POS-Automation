import version
from lib import *
def go():
    chapter(1, 'all', 'The three applications', 'say what each application does, and use the main words of the system.')
    w(f'''<div class="tri"><div style="--c:{APP['master'][1]};--l:{APP['master'][2]}"><b>Master Portal</b>Website of Minerets. It creates the client company, prepares its environment and publishes new versions. A trainee needs only this part of it.</div>
    <div style="--c:{APP['portal'][1]};--l:{APP['portal'][2]}"><b>Portal</b>Website of one company. Here you define branches, stores, items, prices, taxes, customers and users.</div>
    <div style="--c:{APP['mac'][1]};--l:{APP['mac'][2]}"><b>MAC1</b>Windows application (the POS). The branch uses it every day to open the day, serve cars, take money, move stock and close the day.</div></div>''')
    box('ex', 'Think of a new shop. The Master Portal gives you the building. The Portal is the office where you decide what you sell and at what price. MAC1 is the cash desk.')
    box('care', 'Every company has its own database. An item or customer of one company never appears in another one. Always check the company name before you start.')
    h('Links to open in QA')
    table(['Application', 'Link'], [[n, f'<a href="{u}" style="color:#1463d6;overflow-wrap:anywhere">{u}</a>'] for n, u in version.LINKS], [26, 74], 'k small')
    p('MAC1 has no link. It is installed on the device. Your supervisor gives you your user name and password.')
    h('Document status, the most important idea')
    table(['Status', 'Meaning', 'Name for a Work Order in MAC1'], [
        ['<b style="color:#1463d6">New</b>', 'Saved as a draft. Other screens cannot use it yet', 'Pending'],
        ['<b style="color:#177a42">Submitted</b>', 'Active. Other screens and MAC1 can use it', 'Completed'],
        ['<b style="color:#b32d2d">Cancelled</b>', 'Stopped. It cannot be used in new documents', 'Voided']], [20, 50, 30])
    box('miss', 'You press Save and wait for the record to appear in MAC1. Save only makes a draft. Press <b>Submit</b> as well.')
    w('<div style="break-before:page"></div>')
    h('Words you will meet every day')
    table(['Word', 'Meaning'], [
        ['Environment', 'The website, web service and database that are prepared for one company'],
        ['Terminal', 'One device (computer, tablet or phone) where MAC1 is installed'],
        ['Branch', 'One location of the company, for example one service station'],
        ['Store', 'The place where stock is kept. One store of the branch is the default'],
        ['Bay', 'The place where the car stands during the service'],
        ['Item', 'Anything you sell: product, service or package'],
        ['Business Category', 'The kind of activity, for example Oil Change Services. Items need one'],
        ['Price list, Tax procedure', 'The prices of the items, and the rule that calculates the tax, for example 15% VAT'],
        ['Work Order (WO)', 'The record of one car visit: car, bay, items and services'],
        ['Invoice', 'The final sales document. It is created when the Work Order is paid'],
        ['Working day', 'The time between Open Day and Close Day. Every sale belongs to one working day'],
        ['Z-Report', 'The summary of money and sales at the end of the day'],
        ['Sync', 'The button in MAC1 that brings the changes made in the Portal']], [24, 76], 'k')

    chapter(2, 'master', 'Create the company and its environment', 'explain how a new company is created, how its environment is prepared, and how a new version is published.', 1)
    p('Everything starts here. Without a company and an environment there is no Portal to open and nothing for MAC1 to connect to. Only authorised people work in the Master Portal, so read this chapter to understand the start of the journey.')
    flow([('master', '1 Company', 'Name, country, VAT number'), ('master', '2 Product', 'MAC One on a cloud server'), ('master', '3 Environment', 'Portal, web service, database'), ('master', '4 Version', 'Publish the new version'), ('mac', '5 Terminal', 'Install MAC1 and sign in')])
    screen('Company', ['Company', 'Company', 'New'], 'Creates the client company. The company must exist before it can have a Portal or a terminal.')
    steps('Open <b>Company, Company</b> and check that the name is not already in the list.', 'Press <b>New</b> and fill the form. Fields with a star are required.', 'Press <b>Save</b>, then use <b>Change Status</b> to make the company active.', 'Open the tab <b>Company Users</b> and add the first user, the administrator of the company.')
    fig('m_company', 'The Company form in the Master Portal, with the QA company Demo Company.', 82, [
        (29.2, 29.1, 'Company Name'), (29.2, 45.5, 'Country'), (29.2, 50.9, 'Business Type, for example Automotive'), (29.2, 56.4, 'VAT Number'),
        (67, 61.9, 'User: the owner of the company'), (28.2, 74.4, 'Document Status: Submitted means active'), (6.6, 2.9, 'Change Status'), (40, 80.9, 'Company Products: the environment')])
    box('tip', 'A Saudi VAT number has 15 digits and starts and ends with 3. The invoice needs it, so copy it carefully from the certificate.')
    screen('Company Product (the environment)', ['Company', 'Company', 'tab Company Products', 'New'], 'Gives the company the product MAC One and holds the addresses of its environment.')
    table(['Field', 'What to enter'], [
        ['Product', 'MAC One'], ['Company Product Name', 'The name of the environment'], ['Cloud', 'The server where it will be created'],
        ['Version Environment', 'The level of the versions it receives, for example Quality for testing'],
        ['Is Test Environment', 'Marks an environment that is only for tests'],
        ['Is Backup Enabled', 'Turns on backups. The schedule and storage are chosen beside it'],
        ['Portal Url, Web Api Url', 'The addresses of the new Portal and its web service. When the environment is ready, open the Portal Url']], [30, 70], 'k')
    fig('m_product', 'The environment of Demo Company. The buttons Update Environment, Backup Database and Restore Database are at the top.', 84)
    box('care', 'Update, Backup and Restore work on the whole company at once. Never press them for a company that is working.')
    h('Publish a new version', new=True)
    p('A new version has two parts: the MAC1 application and the Portal. This is the order used in the QA environment.')
    steps('<b>MAC1:</b> open <b>Version, SmartAppVersion</b>, select the newest MAC One version, press <b>Publish Quality</b>, then <b>Publish Release</b>.',
          '<b>Portal:</b> open <b>Version, ProductVersion</b> and select the four parts of the newest version: Admin Portal, Database, WebApi and Desktop. Press <b>Publish Quality</b>, then <b>Publish Release</b>.',
          'No message appears. Open the version and look at <b>Version Updates</b>. Wait until the row of your current version is Completed with 100. It took about 10 minutes in QA.',
          'In MAC1 open <b>Administration, Company Profile, Product Environment</b> and press <b>Update environment</b>. The Portal stops for about one minute.',
          'In <b>Product Versioning Management</b> press <b>Update</b>, then go back to the dashboard. MAC1 installs the version and restarts.',
          'Check the version in <b>System &amp; Devices, About</b> and at the bottom of the Portal menu.')
    box('care', '<b>Publish Production</b> sends the version to real customers. Never press it in training.')
    check('The company is Submitted and has a first user', 'The company product MAC One exists', 'The Portal Url opens a login page')

    chapter(3, 'mac', 'The terminal and its approval', 'connect a new device to the company and approve it.', 2)
    p('A <b>terminal</b> is the device that runs MAC1. The system must know every device before it can sell, so a new device is registered first and then approved.')
    flow([('mac', '1 Install', 'MAC1 on the device'), ('mac', '2 Sign in', 'The device is registered'), ('mac', '3 Join', 'The user joins the company'), ('portal', '4 Approve', 'Submit the terminal'), ('mac', '5 Start', 'The company opens')])
    side('x_login', 'The login screen of MAC1.', '<p><b>1. Sign in or sign up.</b> An existing user signs in with the mobile number, or presses <b>Login with username/Email</b>.</p><p>A new person presses <b>Sign Up</b> and enters the full name, user name, mobile number and password, accepts the terms, and types the 6 digit code from the SMS.</p><p>At the first sign in, the device is registered as a terminal.</p><p>The version of MAC1 is at the bottom right.</p>', 40)
    box('care', 'Three wrong passwords lock the user in MAC1 <b>and</b> in the Portal. Stop after the second try and ask the administrator.')
    p('<b>2. Open or join the company.</b> After the login you see <b>My companies</b>. If the company is not there, join it with a QR code:')
    steps('The administrator opens <b>Administration, Generate QR Code</b> in MAC1 and shares the code.', 'The new user scans it and accepts the terms.', 'With automatic confirmation the user enters at once. Without it, the request waits in the Portal in <b>Default, User Request</b> until the administrator accepts it.')
    fig('x_companies', 'My companies after the login. Press the company card to enter.', 72)
    screen('Approve the terminal', ['General', 'Terminal'], 'Makes the device active for one branch. Without the approval MAC1 cannot open the company.', 'design', 'portal')
    p('If the terminal is waiting, MAC1 shows: <b>Terminal is not approved yet. Please contact the administrator.</b>')
    steps('Open the Portal of the company, then <b>General, Terminal</b>.', 'Find the terminal with the status <b>New</b>. Recognise it by its Device Name.', 'Open it and check the <b>Branch</b>. This decides which branch the device sells for.', 'Press <b>Submit</b>. The status becomes Submitted.', 'Go back to MAC1 and open the company again. The data of the company is loaded.')
    fig('p_terminal', 'An approved terminal in the Portal.', 80, [(30, 21, 'Device identity, filled by MAC1'), (30, 45.5, 'Branch of the terminal'), (70, 35.9, 'Device Name'), (19, 54, 'Terminal Users'), (30, 88.5, 'Connection: Online or Offline'), (92.6, 9.4, 'Cancel stops the terminal. New terminals show Submit here')])
    table(['Setting <b>Auto Approve Terminal Creation</b>', 'What happens to a new device'], [['Yes', 'It is approved at once'], ['No', 'It stays New until the administrator presses Submit']], [50, 50])
    box('miss', 'You look for the approval in the Master Portal. Its list also contains the devices, but in QA even working devices show New there. The approval is done only in the <b>Portal</b> of that company.')
    check('The terminal is Submitted and has the correct branch', 'The company opens in MAC1 without the approval message')

    chapter(4, 'portal', 'Base setup in the Portal', 'work with any Portal form, and prepare tax, branch, bays, users and settings.', 3)
    h('How every Portal screen works')
    p('The menu on the left is divided into modules. Every screen opens a list, and every row opens a form with tabs. Type in <b>Filter</b> above the menu to find a screen quickly.')
    table(['Button', 'What it does'], [['New', 'Opens an empty form'], ['Save', 'Saves the record as a draft (New)'], ['Submit', 'Makes the record active'], ['Save and New', 'Saves and opens another empty form'], ['Cancel', 'Changes the status to <b>Cancelled</b>'], ['Arrows, Refresh', 'Go to the next record, or load the data again']], [24, 76], 'k')
    box('miss', 'You press <b>Cancel</b> to leave a form. This cancels the record itself. To leave without saving, use the back arrow at the top left.')
    box('tip', 'If a record is not saved, read the message at the bottom of the page. Often a required row is missing, for example the Unit of an item or the Billing Address of a customer.')
    h('The right order of the setup')
    p('Some forms need others first. If you follow this order, every list you need is already filled.')
    table(['Order', 'Screen', 'Because'], [['1', 'Sales, Tax and Tax Procedure', 'Items need a tax procedure'], ['2', 'General, Branch (name, address, bays)', 'Stores, users and terminals belong to a branch'], ['3', 'Inventory (chapter 5)', 'Prices need items'], ['4', 'Sales, Price List (chapter 6)', 'The branch needs a default price list'], ['5', 'Branch again: Store, price list, payment methods', 'Now all the lists exist'], ['6', 'Users, roles and settings', 'People can start to work']], [10, 45, 45])
    screen('Tax and Tax Procedure', ['Sales', 'Tax Procedure'], 'The tax holds the percentage. The procedure groups one or more taxes, and it is the procedure that you choose on an item.')
    steps('In <b>Sales, Tax</b> create the tax: Tax Name, Tax Type and its details. Save and Submit.', 'In <b>Sales, Tax Procedure</b> create for example 15% Tax Procedure.', 'Open <b>Associated Taxes</b> and add the tax. Save and Submit.')
    fig('p_tax', 'A tax procedure. The taxes are inside Associated Taxes.', 74)
    screen('Branch', ['General', 'Branch'], 'The most important form for MAC1. Most things the cashier sees depend on it.')
    table(['Tab', 'What you set', 'Effect in MAC1'], [
        ['Definition', 'Branch name, Is Local Database, Is Local Web Api', 'The branch works with Sync or online (chapter 7)'],
        ['Contact, Address', 'Phone and address', 'Address details of the branch'],
        ['Financial', 'Default price list and payment methods', 'Prices, and the buttons of the Payment screen'],
        ['Bays', 'Bays with type and capacity', 'The Bay screen of the Work Order'],
        ['Store', 'Stores of the branch, one marked Is Default', 'The store from which MAC1 sells'],
        ['Document Type Warehouses', 'A store for a type of document', 'Not studied for this guide'],
        ['Working Hours', 'Opening hours', 'Not studied for this guide']], [26, 38, 36], 'k')
    fig('p_branch', 'The tab Store of a branch. The third store is the default.', 82)
    h3('Add a bay')
    p('Open the tab <b>Bays</b> of the branch, press New, and enter the name, the type and the <b>Maximum Vehicle Capacity</b>, which is the number of cars that fit at the same time. Submit it.')
    fig('p_bay', 'A bay for one car. It is a draft, so the button Submit is available.', 70)
    screen('System Users and System Role', ['Default', 'System Users'], 'A user is a person who can sign in. A role is a group of permissions. A user gets one or more roles and the branches where they can work.')
    steps('Open the role in <b>Default, System Role</b> and set its permissions.', 'Open the user in <b>Default, System Users</b>. Add the role in the tab <b>Roles</b>.', 'Add the branches in the tab <b>Branch Access</b>.')
    fig('p_role', 'A role in the Portal. Permission Policy decides what happens with everything that is not set.', 78)
    table(['Permission value', 'Meaning'], [['Allow', 'The user can do it'], ['Allow by Access Card', 'It needs the access card of an authorised person'], ['Deny', 'The user cannot do it'], ['None', 'Not set. The policy of the role decides']], [30, 70], 'k')
    box('miss', 'You leave a permission empty and expect it to be blocked. With the policy <b>Allow all by default</b>, empty means allowed. To block an action, set it to <b>Deny</b>.')
    screen('Setting', ['General', 'Setting'], 'Rules that change how the company or a branch works. Appendix B lists all of them.')
    p('A setting can have a value for the whole company and a different value for one branch. The branch value is used first, then the company value, then the default of the system.')
    fig('p_setting', 'The list of settings in the Portal.', 74)
    h('Other screens of the module General')
    table(['Screen', 'Use'], [['Company, Company Contact', 'Data of your own company'], ['Document Number', 'The pattern of document numbers, for example TO_11000556, per terminal'], ['Print Document', 'Documents that can be printed'], ['E-Invoice Certificate', 'The certificate for the electronic invoices of ZATCA, the Saudi tax authority'], ['Payment Term', 'Terms of payment for customers and suppliers'], ['Term And Condition', 'Texts that a user or customer accepts'], ['Working Hour, Schedule', 'Working hours and time plans'], ['Workflow, Workflow Instance', 'Approval steps for documents'], ['Franchise, ExceptionTemplate', 'Not studied for this guide']], [34, 66], 'k')
    check('The tax procedure is Submitted', 'The branch is Submitted and has at least one bay', 'Your user has a role and access to the branch')
