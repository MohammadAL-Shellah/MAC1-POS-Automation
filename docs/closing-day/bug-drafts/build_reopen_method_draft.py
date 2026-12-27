# Draft e-20261227-010 in the approved layout. Uses the helpers of build_bug_drafts_v2.py. Creates no work item.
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
KEY = 'e-20261227-010'
TITLE = 'MAC1 - Close Day - Counted Payment | A payment method already counted in the first closing is shown again after the day is reopened, although it has no new sales'
RED, YEL = (255, 40, 40), (255, 200, 0)
ft = lambda n, s: ImageFont.truetype('C:/Windows/Fonts/' + n, s)
def shot(raw, out, t1, t2, boxes):
    r = Image.open(S + 'raw/' + raw).convert('RGB'); H = 80
    im = Image.new('RGB', (r.width, r.height + H), (24, 40, 72)); im.paste(r, (0, H)); d = ImageDraw.Draw(im)
    d.text((15, 8), t1, font=ft('segoeuib.ttf', 21), fill='white'); d.text((15, 45), t2, font=ft('segoeui.ttf', 17), fill='white')
    for (x0, y0, x1, y1), c in boxes: d.rectangle((x0, y0 + H, x1, y1 + H), outline=c, width=3)
    im.save(S + out)
db = '27/12/2026 | QA database, ReadUser (read only) | US-432-Closing-Day.sql, query '
shot('day2712_D63_raw.png', 'reopen_tasheel_1_counted_first_close.png', 'First closing at 12:52: Tasheel 1,180.00 was already counted and saved', db + 'D63', [((12, 699, 1186, 717), RED)])
shot('day2712_D61_raw.png', 'reopen_tasheel_2_reopen.png', 'Red: first closing at 12:52. Yellow: the same day is opened again at 12:53', db + 'D61', [((44, 661, 803, 679), RED), ((44, 680, 803, 698), YEL)])
shot('day2712_D62_raw.png', 'reopen_tasheel_3_payments.png', 'All payments of the day: the only Tasheel sale is at 12:21, before the first closing. After reopening there is only a cash sale', db + 'D62', [((12, 623, 643, 641), RED), ((12, 642, 643, 660), YEL)])
shot('day2712_ui_counted_raw.png', 'reopen_tasheel_4_counted_payment.png', 'Second closing, Counted Payment: Tasheel 1,180.00 is shown again', '27/12/2026 13:27 | MAC1 1.2.615 | QA - Company, branch Alshellah | the day was not closed', [((33, 324, 1252, 398), RED)])
pics = [('reopen_tasheel_4_counted_payment.png', 'Counted Payment after opening the day again: Tasheel 1,180.00 is shown again'),
        ('reopen_tasheel_1_counted_first_close.png', 'Tasheel 1,180.00 was already counted and saved in the first closing (12:52)'),
        ('reopen_tasheel_2_reopen.png', 'The day was closed at 12:52 (red) and opened again at 12:53 (yellow)'),
        ('reopen_tasheel_3_payments.png', 'All payments of the day: the Tasheel sale is before the first closing (red). The only sale after opening again is cash (yellow)')]
body_ = (block('blue', '#eaf2fd', 'Summary', E('A sale of 1,180.00 was paid with Tasheel and counted when the day was closed. The same day was then opened again, and no new Tasheel sale was made. In the second closing, Counted Payment shows Tasheel 1,180.00 again.'))
 + block('gray', '#f3f5f8', 'Good to know', '<b>Counted Payment:</b> the step of Close Day where the cashier compares the system amount of each payment method with the counted amount.')
 + head('Preconditions') + li('ul', ['The setting that allows opening a closed day again is on (AllowOpenCloseWorkingDay = Yes).', 'The day of today is open.'])
 + head('Steps to Reproduce') + li('ol', ['Make a sale of 1,180.00 and pay it with Tasheel.', 'Open Close Day, count Tasheel 1,180.00 in Counted Payment and close the day.', 'Open the same day again: Menu, then Open Day.', 'Make a cash sale of 50.00. Do not make any sale with Tasheel.', 'Open Close Day again and go to Counted Payment.'])
 + block('green', '#e8f5ec', 'Expected Result', E('Tasheel is not shown again, because it has no new sales after the day was opened again. (Confirmed by the business on 27/12/2026.)'))
 + block('red', '#fdeceb', 'Actual Result', E('Tasheel is shown again with system amount 1,180.00, the same amount that was counted in the first closing.'))
 + head('What happened on 27/12')
 + grid([['Time', 'Action', 'Tasheel'], ['12:21', 'Sale INV - TO_11000392 paid with Tasheel', '1,180.00'], ['12:52', 'First closing', '1,180.00 counted'], ['12:53', 'The same day is opened again', 'No new sale'], ['13:00', 'Sale INV - TO_11000393 paid in cash, 50.00', 'No new sale'], ['13:27', 'Second closing, Counted Payment', '1,180.00 shown again']])
 + block('amber', '#fff6df', 'Impact', E('The cashier is asked to count an amount that was already counted, and can think it is a new payment.'))
 + block('blue', '#eaf2fd', 'Environment', '<br>'.join(f'<b>{a}:</b> {b}' for a, b in [('Version', 'MAC1 1.2.615'), ('Company', 'QA - Company'), ('Branch', 'Alshellah'), ('Terminal', 'TO_11'), ('Test date', '27/12/2026')]))
 + block('gray', '#f3f5f8', 'Test Cases', case(3311, 'TC-CD-113 — Payment method other than cash is counted once over two closes')))
details = block('gray', '#f3f5f8', 'Details for the developer', E('Working day TO_11000061: closed 12:52:17, opened again 12:53:44. SalWorkingDayPaymentCounted has one Tasheel row: SystemAmount 1180, ActualAmount 1180, ModifiedOn 12:52:18. The same behaviour was seen on 23/12/2026 on MAC1 1.2.610 with Hala 50.00 (TO_11000059). In that test the saved amount and the Z-Report had the 50.00 once, so the total of the day was not doubled.'))
J = D + 'US-432_reopen_method_draft.json'
urls = {i['name']: i['url'] for d in (json.load(open(J, encoding='utf-8')) if os.path.exists(J) else []) for i in d['images'] if i['url']}
if os.environ.get('UPLOAD') == '1':
    for n, _ in pics:
        if n not in urls:
            r = subprocess.run(['powershell', '-NoProfile', '-Command', f"(Invoke-RestMethod 'https://devops2.minerets.com/DefaultCollection/Shop/_apis/wit/attachments?fileName={n}&api-version=5.0' -Method Post -InFile '{S}{n}' -ContentType 'application/octet-stream' -UseDefaultCredentials).url"], capture_output=True, text=True)
            assert r.stdout.startswith('https://'), r.stderr[:300]; urls[n] = r.stdout.strip().split('?')[0]
F_ = {'System.Title': TITLE, 'System.AreaPath': 'Shop\\myShop', 'System.IterationPath': 'Shop', 'Microsoft.VSTS.Common.Severity': '3 - Medium', 'Custom.IssueType': 'Incorrect Functionality', 'Custom.QABugType': 'Other', 'Custom.ScreenName': 'Close Day', 'Microsoft.VSTS.Build.FoundIn': '1.2.615'}
json.dump([dict(key=KEY, group='new', suggestedParent=432, fields=F_, reproWithoutImages=body_, details=details, images=[dict(name=n, file=S + n, label=l, url=urls.get(n, '')) for n, l in pics])], open(J, 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
fl = ''.join(f'<div><small>{a}</small>{E(b)}</div>' for a, b in [('Severity', '3 - Medium'), ('Issue Type', 'Incorrect Functionality'), ('QA Bug Type', 'Other'), ('Screen', 'Close Day'), ('Found in', '1.2.615'), ('Parent story', '432')])
figs = ''.join(f'<figure style="margin-bottom:10px"><figcaption>{k}. {E(l)}</figcaption><img style="width:100%" src="{img(S + n)}"></figure>' for k, (n, l) in enumerate(pics, 1))
H = f'<!doctype html><html lang="en"><meta charset="utf-8"><title>{E(TITLE)}</title><style>{css}</style><body><section><div class="rv">Dashboard {KEY} | Draft, not saved on DevOps</div><h2>{E(TITLE)}</h2><div class="f">{fl}</div>{body_}<div class="ph">Pictures</div>{figs}{details}</section></body></html>'
N = 'US-432_Reopen_Method_Bug_Draft'; open(D + N + '.html', 'w', encoding='utf-8').write(H)
js = f"const{{chromium}}=require('playwright');(async()=>{{const b=await chromium.launch();const p=await b.newPage();await p.goto('file:///{D}{N}.html');await p.pdf({{path:'{D}{N}.pdf',format:'A4',printBackground:true,preferCSSPageSize:true}});await b.close()}})()"
print(subprocess.run(['node', '-e', js], cwd=ROOT, capture_output=True, text=True).stderr[:300] or 'pdf ok', len(urls), 'pictures uploaded')
