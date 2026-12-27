# Builds the US-432 bug drafts: US-432_bug_drafts.json (for the unsaved forms) and a review file (HTML and PDF).
# Local only. It reads nothing from DevOps and writes nothing to DevOps.
import base64, html, io, json, os, subprocess
from PIL import Image, ImageDraw, ImageFont

ROOT = 'C:/Users/m.alshellah/MAC1-POS-Automation/'
SHOTS = ROOT + 'QA-Database-Reference/Screenshots/US-432-Closing-Day/'
OUT = ROOT + 'docs/closing-day/bug-drafts/'
E = html.escape
ENV = 'MAC1 1.2.610 (950), QA - Company, branch Alshellah, terminal TO_11, {}. Database checks: US-432-Closing-Day.sql.'

# Corrected caption of the D41 picture (16:46:30, not 16:46:36). Only the caption band above the capture is redrawn.
FIXED = OUT + 'TC-CD-063_db_D41_caption_corrected.png'
im = Image.open(SHOTS + 'TC-CD-063_db_run2312e_D41.png').convert('RGB')
d = ImageDraw.Draw(im)
d.rectangle((0, 0, im.width, 40), fill=im.getpixel((im.width - 5, 5)))
d.text((15, 9), 'TC-CD-063: D41: user Role opened the drawer at 17:00:52 and 16:46:30 while the permission was Deny', font=ImageFont.truetype('segoeuib.ttf', 20), fill='white')
im.save(FIXED)

S = lambda n: SHOTS + n + '.png'
CLOSE = 'Menu > Close Day, sign in, choose the day.'
D = [
 dict(key='e-20261223-015', group='new', parent=432, sev='2 - High', qa='Other', screen='Return Invoice', date='23/12/2026', tc='TC-CD-050, TC-CD-089',
  title='MAC1 - Return Invoice | A cash return is completed while the working day is closed and is saved without a working day',
  steps=['Open a working day and pay an invoice in cash (INV - TO_11000383, 50.00).', 'Close the day (23/12 closed at 15:48:17, TO_11000059). No other day is open.', 'Open Return Invoice > Full Return and select the invoice.', 'Return method Cash, reason Customer Return, Submit, Confirm Return.'],
  actual='"Return Completed" is shown: RTN - TO_11000040, 50.00 cash, 15:50:02. In SalReturn its WorkingDayID is NULL, while the returns made on open days have a working day. At the same moment a new Work Order is blocked with "Working day not opened".',
  expected='The return is refused until a working day is open (story 432, 5.4 and 5.4.1: no transaction after closing until the next working day).',
  note='Question e-20261222-083 asks the business for the full list of blocked operations. The return with no working day is wrong in both cases.',
  pics=[(S('TC-CD-089_ui_run2312d_1_closed_confirm'), 'Day closed: the return can be confirmed'), (S('TC-CD-089_ui_run2312d_2_closed_saved'), 'Return Completed, RTN - TO_11000040'), (S('TC-CD-050_ui_run2312d_1_wo'), 'Same time: a Work Order is blocked'), (S('TC-CD-089_db_run2312d_D38'), 'SSMS D38: row 2 has no working day')]),
 dict(key='e-20261223-004', group='new', parent=432, sev='2 - High', qa='Happy Scenario', screen='Close Day', date='23/12/2026', tc='TC-CD-008, TC-CD-032, TC-CD-043',
  title='MAC1 - Close Day | Returns of another working day with the same date are deducted from the day being closed',
  steps=['Have two working days with the same date. In QA: 19/11/2026 opened at 11:11 and at 11:27, both numbered TO_11000030.', 'The 11:11 day has opening cash 150.00 and no invoices or returns. The 11:27 day has two cash returns: RTN - TO_11000017 (100.00) and RTN - TO_11000018 (24.90).', CLOSE + ' Here: the day opened at 11:11.', 'Read Completed in the days list and the Cash system amount on Counted Payment.'],
  actual='Completed shows 2 and the Cash system amount is 25.10. The returns of the 11:27 day (124.90) were deducted.',
  expected='Completed shows 0 and the Cash system amount is 150.00. Only documents of the selected working day count.',
  note='It needs two working days on one date. Question e-20261207-014 asks if two days may share one number.',
  pics=[(S('TC-CD-008_ui_run2312b_1_list'), 'Days list: the first 19/11 day shows Completed 2'), (S('TC-CD-032_ui_run2312b_2_1911'), 'Counted Payment: Cash 25.10'), (S('TC-CD-008_db_run2312b_D20'), 'SSMS D20: both returns belong to the day opened at 11:27')]),
 dict(key='e-20261223-041', group='new', parent=432, sev='2 - High', qa='Happy Scenario', screen='Close Day', date='23/12/2026', tc='TC-CD-063, TC-CD-102',
  title='MAC1 - Close Day - Counted Payment | A user without the Open Cash Drawer permission can open the cash drawer',
  steps=['Administration > Permissions, role Branch Manager: set Open Cash Drawer to Deny on Open Day, Workorder and Return Invoice (all POS screens that list it).', 'Sign in with a user of this role (user Role).', CLOSE, 'On Counted Payment click Open Cash Drawer, choose a reason and click Open drawer.'],
  actual='The reason panel opens and the action is accepted without a message. Two rows of user Role are saved in SalCashDrawerLog (16:46:30 and 17:00:52). The Close Day screen has no Open Cash Drawer permission to set.',
  expected='The user cannot open the drawer and no log row is saved (story 432, section 7 and Permissions).',
  note='',
  pics=[(S('TC-CD-063_db_run2312e_D42'), 'SSMS D42: OpenCashDrawer = 3 (Deny)'), (S('TC-CD-063_ui_run2312e_1_panel'), 'The panel opens for this user'), (S('TC-CD-063_ui_run2312e_2_result'), 'After Open drawer: no refusal'), (FIXED, 'SSMS D41: two log rows of user Role')]),
 dict(key='e-20261223-013', group='new', parent=432, sev='3 - Medium', qa='Happy Scenario', screen='Close Day', date='24/12/2026', tc='TC-CD-021, TC-CD-022, TC-CD-024, TC-CD-085, TC-CD-092',
  title='MAC1 - Close Day | A voucher kept for the next day has no shifted label on the next working day',
  steps=['Have pending Work Orders on an open day (WO - TO_11000562 to 566 on 23/12).', CLOSE + ' On Holding Vouchers select them, Keep for next day, Yes.', 'Finish Close Day, then open the next day (24/12, TO_11000060).', 'Look at the Work Orders in the Dashboard WO info, the Workorder screen and Operations > Vouchers List.'],
  actual='The Work Orders move to the new day, but no screen shows that they were shifted. IsShiftedEOD goes back to 0 at Open Day.',
  expected='The voucher shows a label that it was shifted from the previous day (story 432, 1.3.7.1).',
  note='Also seen: if a later day is already open at the close, the kept voucher stays on the closed day until the next Open Day. WO - TO_11000371, kept from 20/12, moved only on 24/12.',
  pics=[(S('TC-CD-022_ui_run2412a_3_kept'), 'Close Day: the five are marked Kept'), (S('TC-CD-085_ui_run2412a_2_woinfo'), 'New day, WO info: no label'), (S('TC-CD-085_ui_run2412a_3_vouchers'), 'New day, Vouchers List: no label'), (S('TC-CD-022_db_run2412a_D56_closed'), 'SSMS D56 after the close: IsShiftedEOD 1'), (S('TC-CD-022_db_run2412a_D56_opened'), 'SSMS D56 after Open Day: new day, IsShiftedEOD 0')]),
 dict(key='e-20261224-001', group='new', parent=431, sev='3 - Medium', qa='Happy Scenario', screen='Open Day', date='24/12/2026', tc='TC-CD-051',
  title='MAC1 - Open Day | No message after login on a new day while the previous day is still open',
  steps=['Leave the working day of 23/12 open (TO_11000059).', 'After midnight log out and log in again (24/12, 00:03).', 'Look at the Dashboard, then click Menu > Open Day.'],
  actual='The Dashboard opens without any message. "Previous Day Not Closed" comes only after Menu > Open Day.',
  expected='The message about the open previous day is shown right after the login (story 431, items 1 to 3.2).',
  note='',
  pics=[(S('TC-CD-051_ui_run2412a_1_login'), 'After the login on 24/12: no message'), (S('TC-CD-051_ui_run2412a_2_openday'), 'The message comes only after Open Day'), (S('TC-CD-051_db_run2412a_C5'), 'SSMS C5: 23/12 is still open')]),
 dict(key='e-20261224-002', group='reopen', bug=1408, state='Closed, Fixed in 1.2.488', parent=431, sev='3 - Medium', qa='Happy Scenario', screen='Open Day', date='24/12/2026', tc='TC-CD-078',
  title='MAC1 - Open Day | A user without the Edit Start Balance permission can change Start Cash Balance',
  steps=['Administration > Permissions, role Branch Manager, Open Day: set Edit Start Balance to Deny.', 'Sign in with a user of this role (user Role) and open Menu > Open Day.', 'Press a key on the keypad of Start Cash Balance.'],
  actual='The value changes from 500.00 to 5,001.00 and nothing is refused.',
  expected='The user cannot change the start balance (story 431, 4.3.2).',
  note='Open shift was not pressed, so a check at save time was not tested.',
  pics=[(S('TC-CD-078_ui_run2412a_1_permission'), 'Edit Start Balance = Deny'), (S('TC-CD-078_ui_run2412a_2_before'), 'Before: 500.00'), (S('TC-CD-078_ui_run2412a_3_changed'), 'After one key: 5,001.00')]),
 dict(key='e-20261224-003', group='reopen', bug=1312, state='Resolved, still waiting for the retest', parent=431, sev='3 - Medium', qa='Happy Scenario', screen='Open Day', date='24/12/2026', tc='TC-CD-082',
  title='MAC1 - Open Day | Previous day not closed: a user without Close Working Day gets the options of an authorised user and no access card is asked',
  steps=['Administration > Permissions, role Branch Manager, Close Day: set Close Working Day to Deny.', 'Leave the previous day open. MustCloseDayBeforeOpening = No.', 'Sign in with a user of this role (user Role) and open Menu > Open Day.', 'Click Continue without closing.', 'Repeat with MustCloseDayBeforeOpening = Yes.'],
  actual='No: "Previous Day Not Closed, Are you sure to continue?" with Close Day, Continue without closing and Cancel. Continue opens the start balance screen and asks for no access card. Yes: "Previous Day Not Closed. Close it before opening a new day." with Close Day and Cancel only. Close Day itself is refused for this user, which is right.',
  expected='"Previous Day Not Closed. Contact your Administrator to close or continue." with Continue (asks for the access card) and Cancel (story 431, 3.2.2).',
  note='The last comment of Bug 1312 already asks for a recheck with a user who is not an admin. This is that recheck.',
  pics=[(S('TC-CD-082_ui_run2412a_1_message'), 'Must Close = No: same message as an authorised user'), (S('TC-CD-082_ui_run2412a_3_continue'), 'Continue: no access card'), (S('TC-CD-082_ui_run2412a_4_must'), 'Must Close = Yes: no text about the Administrator'), (S('TC-CD-082_ui_run2412a_2_refused'), 'Close Day is refused (correct)'), (S('TC-CD-082_db_run2412a_D42'), 'SSMS D42: the permission is Deny')]),
 dict(key='e-20261223-046', group='hold', parent=432, sev='2 - High', qa='Happy Scenario', screen='Close Day', date='23/12/2026', tc='TC-CD-046, TC-CD-096',
  why='Retest first. Bug 3086 (Resolved) is the same kind of error and is fixed in 2026.12.23.4. The report environment of our test says Portal 2026.12.23.1, which is older. If it still fails on the new version, reopen 3086.',
  title='MAC1 - Close Day | The printed End Of Day report does not match the Z-Report on the screen (adds invoices of another working day)',
  steps=['Pay an invoice of an older working day today. Here INV - TO_11000380 (5,320.00) of working day 21/12, completed on 23/12.', 'Close the day of today (23/12, TO_11000059).', 'Print the End Of Day report and compare it with the Z-Report on the screen.'],
  actual='Printed: Expected Cash 7,410.00, Actual Cash 2,090.00, Difference -5,320.00. Its Cash Sales 7,149.99 also includes 149.99 of other payment methods.',
  expected='The same values as on the screen: cash 2,090.00, difference 0.00. Only invoices of this working day count.',
  note='',
  pics=[(S('TC-CD-046_ui_run2312e_1_zreport'), 'Z-Report on the screen'), (S('TC-CD-046_ui_run2312e_3_printed'), 'Printed report'), (S('TC-CD-046_db_run2312e_D50'), 'SSMS D50: 5,320.00 belongs to 21/12')]),
 dict(key='e-20261223-018', group='hold', parent=432, sev='3 - Medium', qa='Other', screen='Close Day', date='23/12/2026', tc='TC-CD-110, TC-CD-111',
  why='Confirm the rule first. The story does not say which cash the system expects after a reopen. Bug 1852 (Resolved, 1.2.467) is about the expected balance after a reopen too.',
  title='MAC1 - Close Day | After reopening a day that was closed with a cash difference, the same difference is shown again',
  steps=['Close the day with a cash difference. Here system 35.00, counted 32.00 (short 3.00), Left in Drawer 20.00.', 'Reopen the day (Menu > Open Day). Make no transaction.', 'Read Expected Cash Balance on the Dashboard.', 'Open Close Day and count the 20.00 that is in the drawer.'],
  actual='Expected Cash is 23.00 and counting 20.00 shows short 3.00 again. With cash over it is the same: after an empty drawer the system cash was -5.00.',
  expected='Expected Cash is 20.00, the cash left in the drawer, and counting it gives Match (rule to be confirmed).',
  note='',
  pics=[(S('TC-CD-111_ui_run2312d_1_short'), 'First close: short 3.00, left 20.00'), (S('TC-CD-111_ui_run2312d_2_reopened'), 'Reopened: Expected Cash 23.00'), (S('TC-CD-111_ui_run2312d_3_repeated'), 'Short 3.00 again'), (S('TC-CD-110_ui_run2312d_3_negative'), 'Cash over: negative system cash'), (S('TC-CD-111_db_run2312d_D35'), 'SSMS D35: log of the closes')]),
 dict(key='e-20261223-010', group='hold', parent=None, sev='2 - High', qa='Other', screen='Workorder', date='23/12/2026', tc='TC-CD-018, TC-CD-094',
  why='Confirm the rule first. No written rule was found for package quantity and the stock of its parts. It belongs to Workorder, not to story 432, so the parent is yours to choose.',
  title='MAC1 - Workorder | A service package with quantity above 1 is charged for all packages, but stock goes out for one package only',
  steps=['Create a Work Order and add Package 1 (WO - TO_11000550, vehicle 5282GZT).', 'Set the package quantity to 2 and pay (INV - TO_11000381, 1,180.00 = 2 x 590.00).', 'Check the stock movements of the parts.'],
  actual='Stock out is engine oil -f 1, Air Filter 012 4, Engine Oil 033 4, Engine Cleaner 048 6, the parts of one package. The saved part quantities do not change when the package quantity goes from 1 to 2. The same on INV - TO_11000380 with quantity 8.',
  expected='Stock goes out for two packages (rule to be confirmed).',
  note='',
  pics=[(S('TC-CD-094_ui_run2312c_1_cart'), 'Package 1, quantity 2, 1,180.00'), (S('TC-CD-094_db_run2312c_D31'), 'SSMS D31: stock out of one package'), (S('TC-CD-094_db_run2312c_D33'), 'SSMS D33: part quantities')]),
]
NOBUG = [
 ('e-20261223-005', 'A counted value is accepted for a payment method with zero system amount', 'Bug 1194 was closed as Will not Fix. Comment of 06/09/2026: "Based on business no issue".'),
 ('e-20261223-011', 'Complete is missing when several holding vouchers are selected', 'Bug 1283: "This is the expected behavior after removing the Multiple Selection setting", confirmed on 09/09/2026: "Confirmed multiple selection will not include complete button".'),
 ('e-20261223-047', 'Returning a service adds quantity to the stock', 'Same as draft e-20261120-007, which you closed as not needed on 25/11/2026.'),
]

D = [x for x in D if x['key'] != 'e-20261223-004']  # not a bug (user, 2026-12-27)
urls = {x['name']: x['url'] for x in json.load(open(OUT + 'tc_image_urls.json', encoding='utf-8-sig'))}
rows = []
for x in D:
    assert all(os.path.exists(p) for p, _ in x['pics']), x['key']
    images = [dict(file=p, name=os.path.basename(p), label=l, url=urls.get(os.path.basename(p))) for p, l in x['pics']]
    body = (f'<div><b>Test case:</b> {E(x["tc"])}</div><div><br></div><div><b>Steps:</b></div><ol>' + ''.join(f'<li>{E(s)}</li>' for s in x['steps']) + '</ol>'
        f'<div><b>Actual result:</b> {E(x["actual"])}</div><div><br></div><div><b>Expected result:</b> {E(x["expected"])}</div><div><br></div>'
        + (f'<div><b>Note:</b> {E(x["note"])}</div><div><br></div>' if x['note'] else '') + f'<div><b>Environment:</b> {E(ENV.format(x["date"]))}</div><div><br></div>')
    x['body'] = body
    rows.append(dict(key=x['key'], group=x['group'], reopenBug=x.get('bug'), hold=x.get('why'), suggestedParent=x['parent'], fields={
        'System.Title': x['title'], 'System.AreaPath': 'Shop\\myShop', 'System.IterationPath': 'Shop', 'Microsoft.VSTS.Common.Severity': x['sev'], 'Custom.IssueType': 'Incorrect Functionality',
        'Custom.QABugType': x['qa'], 'Custom.ScreenName': x['screen'], 'Microsoft.VSTS.Build.FoundIn': '1.2.610'}, reproWithoutImages=body, images=images))
json.dump(rows, open(OUT + 'US-432_bug_drafts.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=1)

def pic(p):
    im = Image.open(p).convert('RGB'); im.thumbnail((1250, 900)); b = io.BytesIO(); im.save(b, 'JPEG', quality=80)
    return 'data:image/jpeg;base64,' + base64.b64encode(b.getvalue()).decode()
G = {'new': ('Ready, new bug', '#14833b', '#fff'), 'reopen': ('Ready, better to reopen', '#1550a8', '#fff'), 'hold': ('Prepared, wait', '#f7b928', '#1b2330')}
chip = lambda g: f'<span class="chip" style="background:{G[g][1]};color:{G[g][2]}">{G[g][0]}</span>'
def card(n, x):
    extra = f'<div class="box blue"><b>Existing Bug {x["bug"]}</b> ({x["state"]}) is the same problem. Reopen it with the text below, or open a new bug.</div>' if x['group'] == 'reopen' else f'<div class="box amber"><b>Do not open yet.</b> {E(x["why"])}</div>' if x['group'] == 'hold' else ''
    f = [('Severity', x['sev']), ('Issue Type', 'Incorrect Functionality'), ('QA Bug Type', x['qa']), ('Screen', x['screen']), ('Found in', '1.2.610'), ('Parent', x['parent'] or 'your choice'), ('Bug Type', 'empty')]
    return f'<section><div class="hd">{chip(x["group"])} <span class="ref">{x["key"]}</span><h2>{n}. {E(x["title"])}</h2></div>{extra}<div class="f">' + ''.join(f'<div><small>{a}</small>{b}</div>' for a, b in f) + f'</div><div class="body">{x["body"]}</div><div class="pics">' + ''.join(f'<figure><figcaption>{E(l)}</figcaption><img src="{pic(p)}"></figure>' for p, l in x['pics']) + '</div></section>'
css = '''@page{size:A4;margin:11mm}*{box-sizing:border-box}body{font:9.8pt/1.45 "Segoe UI",Arial,sans-serif;color:#1b2330;margin:0;-webkit-print-color-adjust:exact}section{page-break-before:always}
h1{font-size:20pt;margin:0}h2{font-size:13pt;margin:2mm 0 3mm;line-height:1.3}.top{background:#1550a8;color:#fff;padding:7mm;border-radius:2mm;margin-bottom:5mm}.top p{margin:1mm 0 0}h3{color:#123a75;margin:5mm 0 2mm}
table{border-collapse:collapse;width:100%}th{background:#123a75;color:#fff;text-align:left;padding:1.5mm 2mm}td{border-bottom:1px solid #dde3ea;padding:1.6mm 2mm;vertical-align:top}.chip{border-radius:1mm;padding:.4mm 2mm;font-weight:600;font-size:8.6pt;white-space:nowrap}
.ref{color:#525c6a}.box{border-radius:2mm;padding:2.5mm 3mm;margin-bottom:3mm}.blue{background:#dcebff}.amber{background:#fff3d1}.f{display:flex;flex-wrap:wrap;gap:2mm;margin-bottom:3mm}.f div{background:#f1f4f8;border-radius:1.5mm;padding:1.4mm 2.5mm}.f small{display:block;color:#525c6a}
.body ol{margin:1mm 0 2mm;padding-left:6mm}.pics{display:grid;grid-template-columns:1fr 1fr;gap:3mm}figure{margin:0;break-inside:avoid}figcaption{font-weight:600;font-size:8.8pt;margin-bottom:1mm}figure img{width:100%;border:1px solid #cfd6df}'''
H = f'<!doctype html><html lang="en"><meta charset="utf-8"><title>US-432 bug drafts</title><style>{css}</style><body><div class="top"><h1>US-432 bug drafts for review</h1><p>MAC1 1.2.610. Nothing is saved on DevOps. Number and dashboard ID identify each draft.</p></div><table><tr><th>#</th><th>State</th><th>Draft</th><th>Title</th></tr>' + ''.join(f'<tr><td>{i+1}</td><td>{chip(x["group"])}</td><td class="ref" style="white-space:nowrap">{x["key"][6:]}</td><td>{E(x["title"])}</td></tr>' for i, x in enumerate(D)) + '</table><h3>Not prepared: an earlier decision says these are not bugs</h3><table><tr><th>Draft</th><th>Title</th><th>Decision found</th></tr>' + ''.join(f'<tr><td class="ref" style="white-space:nowrap">{a[6:]}</td><td>{E(b)}</td><td>{E(c)}</td></tr>' for a, b, c in NOBUG) + '</table>' + ''.join(card(i + 1, x) for i, x in enumerate(D)) + '</body></html>'
open(OUT + 'US-432_Bug_Drafts_Review.html', 'w', encoding='utf-8').write(H)
js = "const{chromium}=require('playwright');(async()=>{const b=await chromium.launch();const p=await b.newPage();await p.goto('file:///" + OUT + "US-432_Bug_Drafts_Review.html');await p.pdf({path:'" + OUT + "US-432_Bug_Drafts_Review.pdf',format:'A4',printBackground:true,preferCSSPageSize:true});await b.close()})()"
r = subprocess.run(['node', '-e', js], cwd=ROOT, capture_output=True, text=True)
print(len(rows), 'drafts;', sum(1 for x in rows for i in x['images'] if not i['url']), 'pictures without a DevOps address', r.stderr[:300])
