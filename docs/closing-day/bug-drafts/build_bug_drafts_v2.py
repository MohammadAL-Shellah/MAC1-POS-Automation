# Bug drafts in plain language with colours. Local only: reads the drafts and pictures from US-432_bug_drafts.json, writes nothing to DevOps.
# All colours are inline styles, so the same text can be placed in the Repro Steps field.
import base64, html, io, json, os, re, subprocess
from PIL import Image
OUT = 'C:/Users/m.alshellah/MAC1-POS-Automation/docs/closing-day/bug-drafts/'; ROOT = 'C:/Users/m.alshellah/MAC1-POS-Automation/'
E = html.escape
old = {x['key']: x for x in json.load(open(OUT + 'US-432_bug_drafts.json', encoding='utf-8'))}
# short: what is wrong. know: words the reader may not know. table: header row + rows (last two columns = what happened, what is right).
T = [
dict(key='e-20261223-015', title='MAC1 - Return Invoice | Money can be returned to a customer after the day is closed',
 short='After the cashier closes the working day, the system still allows a cash return. The return is saved, but it does not belong to any day.',
 know='Working day: the period between Open Day and Close Day. All sales and returns made in it are counted together when the day is closed.',
 steps=['Open a working day and sell something for 50.00 in cash.', 'Close the day. Do not open another day.', 'Open the Return Invoice screen and choose the same invoice.', 'Choose Full Return, method Cash, reason Customer Return, then Submit and Confirm Return.'],
 bad='The system shows "Return Completed" and 50.00 is returned in cash. The return is saved without a working day.',
 good='The system refuses the return because no working day is open. It already does this for a new Work Order, with the message "Working day not opened".',
 pics=['The day is closed, but the return can still be confirmed', 'The return of 50.00 is completed', 'At the same time a new Work Order is refused, which is correct', 'Database: the second row is this return, and its working day is empty (NULL)'],
 tech='Invoice INV - TO_11000383, return RTN - TO_11000040 on 23/12/2026 at 15:50:02. The day TO_11000059 was closed at 15:48:17. SalReturn.WorkingDayID is NULL. Rule: story 432, items 5.4 and 5.4.1.'),
dict(key='e-20261223-004', title='MAC1 - Close Day | Returns of one day are subtracted from another day that has the same date',
 short='Two working days were opened on the same date. When the first one is closed, the system subtracts the returns that were made in the second one. The cash amount is wrong.',
 know='Cash system amount: the cash that the system says should be in the drawer. The cashier compares it with the cash counted by hand.',
 steps=['Have two working days with the same date. The first has 150.00 opening cash and no sales or returns. The second has two cash returns: 100.00 and 24.90.', 'Open Menu > Close Day, sign in and choose the first day.', 'Look at the Completed number in the list of days.', 'Continue to Counted Payment and look at the cash system amount.'],
 table=[['For the first day', 'What the system shows', 'What is right'], ['Completed documents', '2', '0'], ['Cash system amount', '25.10', '150.00']],
 bad='The first day shows the two returns of the second day. The system calculates 150.00 - 124.90 = 25.10.',
 good='Only the sales and returns of the chosen day are counted, so the cash stays 150.00.',
 pics=['List of days: the first day shows Completed 2', 'Counted Payment: the cash is 25.10 and not 150.00', 'Database: both returns belong to the second day'],
 tech='Both days are of 19/11/2026 (opened at 11:11 and 11:27) and both have the number TO_11000030. Returns RTN - TO_11000017 and RTN - TO_11000018 belong to the 11:27 day.'),
dict(key='e-20261223-041', title='MAC1 - Close Day | A user who is not allowed to open the cash drawer can open it',
 short='The administrator blocked a user from opening the cash drawer. The same user can still open it from the Close Day screen.',
 know='Permission: a setting that allows or denies an action for a group of users. Deny means the user must not be able to do it.',
 steps=['In Administration > Permissions choose the role Branch Manager.', 'Set Open Cash Drawer to Deny on every POS screen that has it (Open Day, Workorder, Return Invoice).', 'Sign in with a user of this role and open Menu > Close Day.', 'On Counted Payment click Open Cash Drawer, choose a reason and click Open drawer.'],
 bad='The system accepts the action and shows no refusal. It is recorded under the name of the blocked user.',
 good='The system refuses, the drawer stays closed and nothing is recorded as an opening.',
 pics=['Database: the permission of this user is Deny (value 3)', 'The blocked user can open the drawer window', 'After Open drawer: no refusal message', 'Database: two drawer openings are recorded for this user'],
 tech='User Role, role Branch Manager. Two rows in SalCashDrawerLog on 23/12/2026 at 16:46:30 and 17:00:52. The Close Day screen has no Open Cash Drawer permission of its own to set. Rule: story 432, section 7 and Permissions.'),
dict(key='e-20261223-013', title='MAC1 - Close Day | A Work Order moved to the next day has no label that says it was moved',
 short='At closing, the cashier can keep an unfinished Work Order for the next day. It moves to the next day, but no screen says that it came from the day before.',
 know='Work Order: the service job of a customer car. Pending means it is not paid yet. Keep for next day is the button that moves it to the next working day.',
 steps=['Open a working day and leave some Work Orders unpaid (pending).', 'Open Menu > Close Day. On Holding Vouchers select them, click Keep for next day and then Yes.', 'Finish closing the day and open the next day.', 'Look for the same Work Orders in the Dashboard (WO info), the Workorder screen and Operations > Vouchers List.'],
 bad='The Work Orders are in the new day, but they look like new ones. There is no label on any of the three screens.',
 good='Each moved Work Order has a label that says it was shifted from the previous day.',
 pics=['Close Day: the five Work Orders are marked Kept', 'New day, Dashboard: no label', 'New day, Vouchers List: no label', 'Database after closing: the "shifted" mark is on (1)', 'Database after opening the new day: the mark is off again (0)'],
 tech='WO - TO_11000562 to 566, moved from 23/12 to 24/12/2026 (TO_11000060). IsShiftedEOD goes from 1 back to 0 at Open Day. Also seen: when a later day is already open at closing, the kept Work Order stays on the closed day until the next Open Day (WO - TO_11000371, kept on 20/12, moved on 24/12). Rule: story 432, item 1.3.7.1.'),
dict(key='e-20261224-001', title='MAC1 - Open Day | No message after login that yesterday is still open',
 short='The cashier forgot to close yesterday. When the cashier signs in today, the system says nothing about it.',
 know='The message "Previous Day Not Closed" tells the cashier that the last working day must be closed.',
 steps=['Leave the working day open and do not close it.', 'After midnight, log out and log in again.', 'Look at the first screen after the login.', 'Then click Menu > Open Day.'],
 bad='The Dashboard opens with no message. The message appears only after the user clicks Menu > Open Day.',
 good='The message "Previous Day Not Closed" appears directly after the login.',
 pics=['Directly after the login on the new date: no message', 'The message appears only after Menu > Open Day', 'Database: the day of 23/12 is still open'],
 tech='Day of 23/12/2026 (TO_11000059) left open, login on 24/12/2026 at 00:03. Rule: story 431, items 1 to 3.2.'),
dict(key='e-20261224-002', title='MAC1 - Open Day | A user who is not allowed to change the start cash can change it',
 short='The administrator blocked a user from changing the start cash of the day. The same user can still change it.',
 know='Start Cash Balance: the cash in the drawer at the beginning of the day.',
 steps=['In Administration > Permissions choose the role Branch Manager and the screen Open Day.', 'Set Edit Start Balance to Deny.', 'Sign in with a user of this role and open Menu > Open Day.', 'Press any number on the keypad of Start Cash Balance.'],
 table=[['Start Cash Balance', 'What the system shows', 'What is right'], ['Before pressing a number', '500.00', '500.00'], ['After pressing 1', '5,001.00', '500.00']],
 bad='The amount changes and no message appears.',
 good='The amount cannot be changed by this user.',
 pics=['The permission Edit Start Balance is Deny', 'Before: 500.00', 'After one key: 5,001.00'],
 tech='User Role, role Branch Manager, 24/12/2026. Open shift was not pressed, so it is not known if the system refuses when saving. Rule: story 431, item 4.3.2. Earlier bug: 1408, fixed in 1.2.488.'),
dict(key='e-20261224-003', title='MAC1 - Open Day | A user who may not close the day can continue without an access card',
 short='Yesterday is still open and the user has no permission to close it. The system should send this user to the administrator. Instead it shows the same choices as for an authorised user.',
 know='Access card: the card of an authorised person. It is used to approve an action that the user is not allowed to do alone.',
 steps=['In Administration > Permissions choose the role Branch Manager and the screen Close Day.', 'Set Close Working Day to Deny.', 'Leave the previous day open and set "Must close day before opening" to No.', 'Sign in with a user of this role and open Menu > Open Day.', 'Click Continue without closing.'],
 bad='The user continues to the start cash screen and no access card is asked. The message does not mention the administrator. When the setting is Yes, the text about the administrator is missing too.',
 good='The message is "Previous Day Not Closed. Contact your Administrator to close or continue." Continue asks for the access card.',
 pics=['Setting No: the same message as for an authorised user', 'After Continue: no access card is asked', 'Setting Yes: no text about the administrator', 'Close Day itself is refused for this user, which is correct', 'Database: the permission of this user is Deny'],
 tech='User Role, role Branch Manager, 24/12/2026. Setting MustCloseDayBeforeOpening tested with No and Yes. Rule: story 431, item 3.2.2. The last comment of Bug 1312 asks for a recheck with a user who is not an admin; this is that recheck.'),
dict(key='e-20261223-046', title='MAC1 - Close Day | The printed end of day report shows different cash than the screen',
 short='After closing the day, the screen and the printed report show different amounts for the same day. The print adds an invoice that belongs to an older day.',
 know='End of day report: the summary printed after closing. It should have the same numbers as the closing summary on the screen (Z-Report).',
 steps=['Today, pay an invoice that belongs to an older working day (here 5,320.00).', 'Close the working day of today.', 'Print the End Of Day report.', 'Compare the printed cash with the cash on the screen.'],
 table=[['Cash of the day', 'Printed report', 'Screen (right)'], ['Expected cash', '7,410.00', '2,090.00'], ['Counted cash', '2,090.00', '2,090.00'], ['Difference', '-5,320.00', '0.00']],
 bad='The print shows 5,320.00 missing from the drawer, although nothing is missing. This is exactly the amount of the older invoice.',
 good='The printed report shows the same amounts as the screen and counts only the invoices of this day.',
 pics=['Closing summary on the screen: no difference', 'Printed report: difference -5,320.00', 'Database: the 5,320.00 invoice belongs to the day of 21/12'],
 tech='Invoice INV - TO_11000380 of working day 21/12/2026, completed on 23/12/2026. Closed day TO_11000059. The printed Cash Sales 7,149.99 also includes 149.99 paid by other methods. Tested on Portal 2026.12.23.1.'),
dict(key='e-20261223-018', title='MAC1 - Close Day | After reopening a day, a cash difference that was already closed appears again',
 short='The day was closed with 3.00 missing. After the same day is opened again, the system still looks for the same 3.00 and reports it a second time.',
 know='Left in Drawer: the cash that stays in the drawer after closing. Expected Cash: the cash that the system says should be in the drawer.',
 steps=['Close the day with a cash difference: the system says 35.00 and you count 32.00.', 'Leave 20.00 in the drawer and finish closing.', 'Open the same day again. Do not sell or return anything.', 'Look at Expected Cash on the Dashboard.', 'Open Close Day again and count the 20.00.'],
 table=[['After opening the day again', 'What the system shows', 'What should show (to be confirmed)'], ['Expected cash', '23.00', '20.00'], ['Result after counting 20.00', 'Short 3.00', 'Match']],
 bad='The 3.00 is reported as missing for the second time. When there was extra cash instead of missing cash, the system amount even became -5.00.',
 good='The system starts from the 20.00 that was really left in the drawer. This rule is not written in the story and must be confirmed.',
 pics=['First closing: 3.00 missing, 20.00 left in the drawer', 'After opening again: Expected Cash is 23.00', 'Second closing: 3.00 missing again', 'The case with extra cash: the system amount is negative', 'Database: the record of each closing'],
 tech='Tested on 23/12/2026. Related: Bug 1852 (Resolved, 1.2.467) is also about the expected balance after a reopen.'),
dict(key='e-20261223-010', title='MAC1 - Workorder | Two packages are sold but the stock goes down for one only',
 short='The customer pays for two service packages. The system takes the parts of only one package out of the stock.',
 know='Service package: a group of services and parts sold together for one price. Stock: the quantity of each part in the store.',
 steps=['Create a Work Order and add Package 1.', 'Change the package quantity to 2.', 'Pay the invoice.', 'Check how many parts left the stock.'],
 table=[['Item', 'What the system did', 'What should happen (to be confirmed)'], ['Price', '1,180.00 (2 x 590.00)', '1,180.00 (2 x 590.00)'], ['Engine oil -f', '1', '2'], ['Air Filter 012', '4', '8'], ['Engine Oil 033', '4', '8'], ['Engine Cleaner 048', '6', '12']],
 bad='The price is for two packages, but the stock goes down for one. After such a sale the stock in the system is higher than two packages would leave.',
 good='The stock goes down for two packages. This rule is not written anywhere we found and must be confirmed.',
 pics=['Package 1 with quantity 2, price 1,180.00', 'Database: the parts of one package left the stock', 'Database: the part quantities saved in the Work Order'],
 tech='WO - TO_11000550, INV - TO_11000381, vehicle 5282GZT, 23/12/2026. The saved part quantities do not change when the package quantity goes from 1 to 2. Same result on INV - TO_11000380 with quantity 8.'),
]
# Preconditions, steps and impact of each draft (these steps replace the ones above). The impact says only what follows from the test result.
BM = 'A user with the role Branch Manager.'
X = {
'e-20261223-015': (['A working day is open.', 'An invoice of 50.00 was paid in cash on this day.'], ['Close the working day. Do not open another day.', 'Open the Return Invoice screen and choose the invoice.', 'Choose Full Return, method Cash and reason Customer Return.', 'Click Submit, then Confirm Return.'], 'The return is not linked to any working day, so it is not clear which closing it belongs to.'),
'e-20261223-004': (['Two working days with the same date are open.', 'The first day has 150.00 opening cash and no sales or returns.', 'The second day has two cash returns: 100.00 and 24.90.'], ['Open Menu > Close Day and sign in.', 'Look at the Completed number of the first day, then choose this day.', 'Continue to Counted Payment.', 'Look at the cash system amount.'], 'The cashier compares the counted cash with a wrong amount. A correct drawer looks like it has 124.90 too much.'),
'e-20261223-041': ([BM, 'In Administration > Permissions, Open Cash Drawer is set to Deny for this role on every POS screen that has it (Open Day, Workorder, Return Invoice).'], ['Sign in with this user.', 'Open Menu > Close Day, sign in and choose the day.', 'On Counted Payment click Open Cash Drawer.', 'Choose a reason and click Open drawer.'], 'The administrator cannot stop this user from opening the cash drawer.'),
'e-20261223-013': (['A working day is open.', 'Some Work Orders on this day are not paid (pending).'], ['Open Menu > Close Day, sign in and choose the day.', 'On Holding Vouchers select the Work Orders, click Keep for next day and then Yes.', 'Finish closing the day, then open the next day.', 'Look for the same Work Orders in the Dashboard (WO info), the Workorder screen and Operations > Vouchers List.'], 'The staff cannot tell which Work Orders are new and which are left from the day before.'),
'e-20261224-001': (['The working day of yesterday is still open.'], ['After midnight, log out and log in again.', 'Look at the first screen after the login.', 'Click Menu > Open Day.'], 'The cashier does not know that yesterday is still open until Open Day is clicked.'),
'e-20261224-002': ([BM, 'In Administration > Permissions, screen Open Day, Edit Start Balance is set to Deny for this role.'], ['Sign in with this user.', 'Open Menu > Open Day.', 'Press 1 on the keypad of Start Cash Balance.'], 'The start cash can be changed on the screen by a user who has no right to do it.'),
'e-20261224-003': ([BM, 'In Administration > Permissions, screen Close Day, Close Working Day is set to Deny for this role.', 'The previous day is still open.', 'The setting "Must close day before opening" is No.'], ['Sign in with this user.', 'Open Menu > Open Day and read the message.', 'Click Continue without closing.', 'Change the setting to Yes and open Menu > Open Day again.'], 'A user without the permission reaches the start cash screen without the approval of an authorised person.'),
'e-20261223-046': (['A working day is open today.', 'An invoice of 5,320.00 from an older working day is not paid yet.'], ['Pay the older invoice today.', 'Close the working day of today and look at the cash on the closing summary.', 'Print the End Of Day report.', 'Compare the printed cash with the cash on the screen.'], 'Anyone who reads only the printed report believes that 5,320.00 is missing from the drawer.'),
'e-20261223-018': (['A working day is open and the system expects 35.00 in cash.'], ['Open Close Day and count 32.00, so 3.00 is missing.', 'Leave 20.00 in the drawer and finish closing.', 'Open the same day again. Do not sell or return anything.', 'Look at Expected Cash on the Dashboard.', 'Open Close Day again and count 20.00.'], 'The same missing 3.00 is reported two times.'),
'e-20261223-010': (['Package 1 exists with a price of 590.00 and contains parts from the stock.'], ['Create a Work Order and add Package 1.', 'Change the package quantity to 2.', 'Pay the invoice.', 'Check how many parts left the stock.'], 'If the parts of both packages are used, the system shows more parts in stock than there really are.'),
}
T = [x for x in T if x['key'] != 'e-20261223-004']  # not a bug (user, 2026-12-27): two days on one date was an old, solved problem
for x in T: x['pre'], x['steps'], x['impact'] = X[x['key']]
C = dict(blue='#1550a8', red='#b3261e', green='#14703a', amber='#8a5a00', gray='#525c6a')
def block(color, bg, head, inner): return f'<div style="border-left:5px solid {C[color]};background:{bg};padding:7px 11px;margin:0 0 9px 0;"><div style="color:{C[color]};font-weight:bold;font-size:15px;">{head}</div><div style="color:#1b2330;">{inner}</div></div>'
EXP = {'Screen (right)': 'Expected (as on the screen)', 'What should show (to be confirmed)': 'Expected (to be confirmed)', 'What should happen (to be confirmed)': 'Expected (to be confirmed)'}
ACT = {'Printed report': 'Actual (printed report)'}
def table(t):
    th = ''.join(f'<th style="text-align:left;padding:4px 9px;color:#fff;background:{c};">{E(h)}</th>' for h, c in zip((t[0][0], EXP.get(t[0][2], 'Expected'), ACT.get(t[0][1], 'Actual')), (C['gray'], C['green'], C['red'])))
    tr = ''
    for a, b, g in t[1:]:
        tr += f'<tr><td style="padding:4px 9px;border-bottom:1px solid #d5dbe3;">{E(a)}</td><td style="padding:4px 9px;border-bottom:1px solid #d5dbe3;font-weight:bold;color:{C["green"]};">{E(g)}</td><td style="padding:4px 9px;border-bottom:1px solid #d5dbe3;font-weight:bold;color:{C["green"] if b == g else C["red"]};">{E(b)}</td></tr>'
    return f'<table style="border-collapse:collapse;margin:0 0 9px 0;min-width:70%;"><tr>{th}</tr>{tr}</table>'
TITLES = {re.search(r'TC-CD-\d+', t['title']).group(): (t['id'], t['title']) for t in json.load(open(OUT + 'tc_titles.json', encoding='utf-8'))}  # read from DevOps
def env(x):
    o = old[x['key']]['reproWithoutImages']; day = re.search(r'terminal TO_11, (\d\d/\d\d/\d{4})', o).group(1)
    return block('blue', '#eaf2fd', 'Environment', '<br>'.join(f'<b>{a}:</b> {b}' for a, b in [('Version', 'MAC1 1.2.610 (950)'), ('Company', 'QA - Company'), ('Branch', 'Alshellah'), ('Terminal', 'TO_11'), ('Test date', day)]))
def cases(x):
    ids = dict.fromkeys(re.findall(r'TC-CD-\d+', old[x['key']]['reproWithoutImages']))
    return block('gray', '#f3f5f8', 'Test Case' if len(ids) == 1 else 'Test Cases', '<br>'.join(f'<a style="color:#1550a8;font-weight:bold;" href="https://devops2.minerets.com/DefaultCollection/Shop/_workitems/edit/{TITLES[i][0]}">{TITLES[i][0]}</a> {E(TITLES[i][1])}' for i in ids))
def head(t): return f'<div style="color:#1550a8;font-weight:bold;font-size:15px;">{t}</div>'
def body(x):
    li = lambda tag, a: f'<{tag} style="margin:3px 0 9px 0;">' + ''.join(f'<li>{E(v)}</li>' for v in a) + f'</{tag}>'
    return (block('blue', '#eaf2fd', 'Summary', E(x['short'])) + block('gray', '#f3f5f8', 'Good to know', E(x['know'])) + head('Preconditions') + li('ul', x['pre']) + head('Steps to Reproduce') + li('ol', x['steps'])
      + block('green', '#e8f5ec', 'Expected Result', E(x['good'])) + block('red', '#fdeceb', 'Actual Result', E(x['bad'])) + (table(x['table']) if x.get('table') else '') + block('amber', '#fff6df', 'Impact', E(x['impact'])) + env(x) + cases(x))
def tech(x): return block('gray', '#f3f5f8', 'Details for the developer', E(x['tech']))
def img(p):
    im = Image.open(p).convert('RGB'); im.thumbnail((1920, 1200)); b = io.BytesIO(); im.save(b, 'JPEG', quality=82); return 'data:image/jpeg;base64,' + base64.b64encode(b.getvalue()).decode()
STATE = {'e-20261224-002': 'Better to reopen Bug 1408 (Closed) with this text than to open a new bug.', 'e-20261224-003': 'Better to use this text on Bug 1312 (Resolved, waits for the recheck) than to open a new bug.',
 'e-20261223-046': 'Wait. Bug 3086 is the same kind of problem and was fixed in a newer Portal version (2026.12.23.4). Test again there first.', 'e-20261223-018': 'Wait. The business must confirm the rule first.', 'e-20261223-010': 'Wait. The business must confirm the rule first. It belongs to Workorder, not to story 432.'}
WIDE = ' style="grid-column:1/-1"'
rows, secs = [], []
for n, x in enumerate(T, 1):
    o = old[x['key']]; assert len(o['images']) == len(x['pics']), x['key']
    ims = [dict(i, label=l) for i, l in zip(o['images'], x['pics'])]
    rows.append(dict(o, fields={**o['fields'], 'System.Title': x['title']}, reproWithoutImages=body(x), details=tech(x), images=ims))
    f = o['fields']; st = STATE.get(x['key']); fl = [('Severity', f['Microsoft.VSTS.Common.Severity']), ('Issue Type', f['Custom.IssueType']), ('QA Bug Type', f['Custom.QABugType']), ('Screen', f['Custom.ScreenName']), ('Found in', '1.2.610'), ('Parent story', o['suggestedParent'] or 'your choice')]
    secs.append(f'<section><div class="rv">Draft {n} of {len(T)} &nbsp;|&nbsp; Dashboard {x["key"]} &nbsp;|&nbsp; <b style="color:{C["amber"] if st else C["green"]}">{E(st or "Ready to open as a new bug.")}</b></div><h2>{E(x["title"])}</h2><div class="f">' + ''.join(f'<div><small>{a}</small>{b}</div>' for a, b in fl) + f'</div>{body(x)}<div class="ph">Pictures</div><div class="pics">' + ''.join(f'<figure{WIDE if "_db_" in i["file"] else ""}><figcaption>Picture {k}. {E(i["label"])}</figcaption><img src="{img(i["file"])}"></figure>' for k, i in enumerate(ims, 1)) + f'</div>{tech(x)}</section>')
json.dump(rows, open(OUT + 'US-432_bug_drafts_v2.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
css = '''@page{size:A4;margin:11mm}*{box-sizing:border-box}body{font:13px/1.45 "Segoe UI",Arial,sans-serif;color:#1b2330;margin:0;-webkit-print-color-adjust:exact}section+section{page-break-before:always}h2{font-size:20px;line-height:1.3;margin:5px 0 8px;color:#123a75}
.rv{font-size:11.5px;color:#525c6a;border-bottom:1px solid #d5dbe3;padding-bottom:4px}.f{display:flex;gap:6px;margin-bottom:10px;flex-wrap:wrap}.f div{background:#f1f4f8;border-radius:4px;padding:3px 8px}.f small{display:block;color:#525c6a}
.ph{color:#1550a8;font-weight:bold;font-size:15px;margin-bottom:4px;break-after:avoid}figure:not([style]) img{max-height:300px}.pics{display:grid;grid-template-columns:1fr 1fr;gap:9px;margin-bottom:10px}figure{margin:0;break-inside:avoid}figcaption{font-weight:600;font-size:12px;margin-bottom:3px}img{max-width:100%;max-height:395px;border:1px solid #cfd6df}div,table{break-inside:avoid}section,.pics{break-inside:auto}'''
H = f'<!doctype html><html lang="en"><meta charset="utf-8"><title>US-432 bug drafts, plain language</title><style>{css}</style><body>{"".join(secs)}</body></html>'
name = 'US-432_Bug_Drafts_Plain'
open(OUT + name + '.html', 'w', encoding='utf-8').write(H)
js = f"const{{chromium}}=require('playwright');(async()=>{{const b=await chromium.launch();const p=await b.newPage();await p.goto('file:///{OUT}{name}.html');await p.pdf({{path:'{OUT}{name}.pdf',format:'A4',printBackground:true,preferCSSPageSize:true}});await b.close()}})()"
r = subprocess.run(['node', '-e', js], cwd=ROOT, capture_output=True, text=True); print(len(rows), 'drafts', r.stderr[:300])
