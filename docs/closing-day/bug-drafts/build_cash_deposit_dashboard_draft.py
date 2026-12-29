# Draft e-20261229-001 in the approved layout. Uses the helpers of build_bug_drafts_v2.py. Creates no work item.
# Pictures go to the DevOps attachment store only when UPLOAD=1 (needed before the unsaved form is opened).
import json, subprocess, os
from PIL import Image, ImageDraw, ImageFont
D = 'C:/Users/m.alshellah/MAC1-POS-Automation/docs/closing-day/bug-drafts/'
src = open(D + 'build_bug_drafts_v2.py', encoding='utf-8').read()
exec(src.split('\nSTATE = ')[0])
css = src.split("css = '''")[1].split("'''")[0]
ret = open(D + 'build_return_day_draft.py', encoding='utf-8').read().splitlines()
exec('\n'.join(l for l in ret if l.startswith(('li = ', 'case = '))))
exec('def grid' + '\n'.join(ret).split('def grid')[1].split('\ncase = ')[0])
S = ROOT + 'QA-Database-Reference/Screenshots/US-432-Closing-Day/'
KEY = 'e-20261229-001'
TITLE = 'MAC1 - Dashboard | Cash to Deposit becomes 0.00 after the day is closed, but the Z-Report of the same day shows 100.00'
RED, YEL = (255, 40, 40), (255, 200, 0)
ft = lambda n, s: ImageFont.truetype('C:/Windows/Fonts/' + n, s)
def shot(raw, out, t1, t2, boxes, crop=None):
    r = Image.open(S + 'raw/' + raw).convert('RGB'); H = 80
    if crop: r = r.crop(crop)
    ox, oy = (crop[0], crop[1]) if crop else (0, 0)
    im = Image.new('RGB', (r.width, r.height + H), (24, 40, 72)); im.paste(r, (0, H)); d = ImageDraw.Draw(im)
    d.text((15, 8), t1, font=ft('segoeuib.ttf', 21), fill='white'); d.text((15, 45), t2, font=ft('segoeui.ttf', 17), fill='white')
    for (x0, y0, x1, y1), c in boxes: d.rectangle((x0 - ox, y0 - oy + H, x1 - ox, y1 - oy + H), outline=c, width=3)
    im.save(S + out)
sub = '29/12/2026 | MAC1 1.2.621 | Demo Company, Alshellah | Working day TO_1000010 | '
R = [((40, 487, 1905, 578), RED)]
shot('demo2912_2_cash_open_raw.png', 'cash_deposit_1_day_open.png', 'Day open: Cash to Deposit 100.00, Expected Cash Balance -50.00', sub + 'Dashboard, Cash tab', R)
shot('demo2912_7_zreport_raw.png', 'cash_deposit_2_zreport.png', 'Z-Report after Close Day: Left in Drawer 0.00, Cash to Deposit 100.00', sub + 'Close Day, step 4', [((34, 852, 1622, 915), YEL)])
shot('demo2912_9_cash_closed_raw.png', 'cash_deposit_3_day_closed.png', 'After Close Day: Cash to Deposit 0.00, Expected Cash Balance 50.00', sub + 'Dashboard, Cash tab', R)
pics = [('cash_deposit_1_day_open.png', 'Before the last close, the day is open: Cash to Deposit is 100.00 and Expected Cash Balance is -50.00'),
        ('cash_deposit_2_zreport.png', 'The Z-Report of the last close: Cash to Deposit is 100.00 and Left in Drawer is 0.00'),
        ('cash_deposit_3_day_closed.png', 'The Dashboard after the last close: Cash to Deposit is 0.00 and Expected Cash Balance is 50.00')]
body_ = (block('blue', '#eaf2fd', 'Summary', E('After the working day is closed, the Cash tab of the Dashboard shows Cash to Deposit 0.00. The Z-Report of the same day shows 100.00. Because the deposit is no longer taken off, Expected Cash Balance changes from -50.00 to 50.00, although no sale or refund was made.'))
 + block('gray', '#f3f5f8', 'Good to know', '<b>Cash to Deposit:</b> the cash that is taken out of the drawer to the bank or safe when the day is closed.<br><b>Expected Cash Balance:</b> the cash that the system expects in the drawer.<br><b>Z-Report:</b> the summary of the day that is shown at the end of Close Day.<br><b>Reopen:</b> to open again a day that was closed on the same date.')
 + head('Preconditions') + li('ul', ['A user who can open and close the day.', 'No other working day is open.', 'A cash refund of 100.00 is allowed when the drawer has less cash.'])
 + head('Steps to Reproduce') + li('ol', ['Open the day with a start cash balance of 100.00.', 'Close the day: count 100.00, keep 0.00 in the drawer, and deposit 100.00.', 'Open the same day again.', 'Make a cash sale of 50.00.', 'Return an invoice of 100.00 and refund it in cash.', 'Open Dashboard > Cash and write down Cash to Deposit and Expected Cash Balance.', 'Close the day again: count 0.00 and keep 0.00 in the drawer.', 'Look at Cash to Deposit on the Z-Report, then click Finish.', 'Open Dashboard > Cash again and compare.'])
 + block('green', '#e8f5ec', 'Expected Result', E('Cash to Deposit is the same on the Dashboard and on the Z-Report of the same day: 100.00. The value of Expected Cash Balance after the close is to be confirmed by the business.'))
 + block('red', '#fdeceb', 'Actual Result', E('After the close, the Dashboard shows Cash to Deposit 0.00 and the Z-Report shows 100.00. Expected Cash Balance changes from -50.00 to 50.00.'))
 + head('Expected and Actual')
 + grid([['Dashboard, Cash tab', 'Day open', 'After close: Expected', 'After close: Actual'], ['Opening Cash Balance', '100.00', '100.00', '100.00'], ['Cash Sales Balance', '50.00', '50.00', '50.00'], ['Cash Refunds Balance', '100.00', '100.00', '100.00'], ['Cash to Deposit', '100.00', '100.00 (as on the Z-Report)', '0.00'], ['Expected Cash Balance', '-50.00', 'To be confirmed', '50.00']])
 + block('amber', '#fff6df', 'Impact', E('Two screens show different deposit amounts for the same day. After the close, the Dashboard shows 50.00 as expected cash, while the Z-Report shows that 0.00 was left in the drawer.'))
 + block('blue', '#eaf2fd', 'Environment', '<br>'.join(f'<b>{a}:</b> {b}' for a, b in [('Version', 'MAC1 1.2.621'), ('Company', 'Demo Company'), ('Branch', 'Alshellah'), ('Terminal', 'TO_1'), ('Test date', '29/12/2026'), ('Reproduced', '1 of 1')]))
 + block('gray', '#f3f5f8', 'Test Cases', case(3316, 'TC-CD-118 \u2014 Expected Cash Balance after the last open day is closed')))
details = block('gray', '#f3f5f8', 'Details for the developer', E('Working day TO_1000010, closed at 2:19 PM. Checked on the screen only; the database of Demo Company was not checked. While the day is open the numbers follow 100.00 + 50.00 - 100.00 - 100.00 = -50.00. After the close they follow 100.00 + 50.00 - 100.00 - 0.00 = 50.00. The last close itself had a deposit of 0.00; the 100.00 is from the first close of the same day. Possible cause, not confirmed: the Dashboard takes only the deposit of the last close, or leaves out the deposit when the day is closed.'))
J = D + 'US-432_cash_deposit_dashboard_draft.json'
urls = {i['name']: i['url'] for d in (json.load(open(J, encoding='utf-8')) if os.path.exists(J) else []) for i in d['images'] if i['url']}
if os.environ.get('UPLOAD') == '1':
    for n, _ in pics:
        if n not in urls:
            r = subprocess.run(['powershell', '-NoProfile', '-Command', f"(Invoke-RestMethod 'https://devops2.minerets.com/DefaultCollection/Shop/_apis/wit/attachments?fileName={n}&api-version=5.0' -Method Post -InFile '{S}{n}' -ContentType 'application/octet-stream' -UseDefaultCredentials).url"], capture_output=True, text=True)
            assert r.stdout.startswith('https://'), r.stderr[:300]; urls[n] = r.stdout.strip().split('?')[0]
F_ = {'System.Title': TITLE, 'System.AreaPath': 'Shop\\myShop', 'System.IterationPath': 'Shop', 'Microsoft.VSTS.Common.Severity': '3 - Medium', 'Custom.IssueType': 'Incorrect Functionality', 'Custom.QABugType': 'Other', 'Custom.ScreenName': 'Dashboard', 'Microsoft.VSTS.Build.FoundIn': '1.2.621'}
json.dump([dict(key=KEY, group='new', suggestedParent=None, fields=F_, reproWithoutImages=body_, details=details, images=[dict(name=n, file=S + n, label=l, url=urls.get(n, '')) for n, l in pics])], open(J, 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
fl = ''.join(f'<div><small>{a}</small>{E(b)}</div>' for a, b in [('Severity', '3 - Medium'), ('Issue Type', 'Incorrect Functionality'), ('QA Bug Type', 'Other'), ('Screen', 'Dashboard'), ('Found in', '1.2.621'), ('Parent story', 'Your choice')])
figs = ''.join(f'<figure style="margin-bottom:10px"><figcaption>{k}. {E(l)}</figcaption><img style="width:100%" src="{img(S + n)}"></figure>' for k, (n, l) in enumerate(pics, 1))
H = f'<!doctype html><html lang="en"><meta charset="utf-8"><title>{E(TITLE)}</title><style>{css}</style><body><section><div class="rv">Dashboard {KEY} | Draft, not saved on DevOps</div><h2>{E(TITLE)}</h2><div class="f">{fl}</div>{body_}<div class="ph">Pictures</div>{figs}{details}</section></body></html>'
N = 'US-432_Cash_Deposit_Dashboard_Bug_Draft'; open(D + N + '.html', 'w', encoding='utf-8').write(H)
js = f"const{{chromium}}=require('playwright');(async()=>{{const b=await chromium.launch();const p=await b.newPage();await p.goto('file:///{D}{N}.html');await p.pdf({{path:'{D}{N}.pdf',format:'A4',printBackground:true,preferCSSPageSize:true}});await b.close()}})()"
print(subprocess.run(['node', '-e', js], cwd=ROOT, capture_output=True, text=True).stderr[:300] or 'pdf ok', len(urls), 'pictures uploaded')
