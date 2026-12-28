# Draft e-20261228-003 in the approved layout. Uses the helpers of build_bug_drafts_v2.py. Creates no work item.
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
KEY = 'e-20261228-003'
TITLE = 'MAC1 - Open Day / Close Day | Cash is saved in two records for the same working day in SalWorkingDayPaymentCounted'
RED, YEL = (255, 40, 40), (255, 200, 0)
ft = lambda n, s: ImageFont.truetype('C:/Windows/Fonts/' + n, s)
def shot(raw, out, t1, t2, boxes):
    r = Image.open(S + 'raw/' + raw).convert('RGB'); H = 80
    im = Image.new('RGB', (r.width, r.height + H), (24, 40, 72)); im.paste(r, (0, H)); d = ImageDraw.Draw(im)
    d.text((15, 8), t1, font=ft('segoeuib.ttf', 21), fill='white'); d.text((15, 45), t2, font=ft('segoeui.ttf', 17), fill='white')
    for (x0, y0, x1, y1), c in boxes: d.rectangle((x0, y0 + H, x1, y1 + H), outline=c, width=3)
    im.save(S + out)
db = 'QA database, ReadUser (read only) | US-432-Closing-Day.sql, query '
u = Image.open(S + 'raw/cash_two_records_user_2812_raw.png').convert('RGB'); im = Image.new('RGB', (max(u.width, 1039), u.height + 80), (24, 40, 72)); im.paste(u, (0, 80)); d = ImageDraw.Draw(im)
d.text((15, 8), 'After the last closing of 27/12: Cash (PaymentMethodID 1) has two records', font=ft('segoeuib.ttf', 21), fill='white')
d.text((15, 45), 'QA database | SalWorkingDayPaymentCounted, working day TO_11000061', font=ft('segoeui.ttf', 17), fill='white'); im.save(S + 'cash_two_records_1_last_close.png')
shot('day2712_D63_raw.png', 'cash_two_records_2_first_close.png', 'After the first closing of 27/12: the two Cash records of the same day', '27/12/2026 | ' + db + 'D63', [((12, 623, 1186, 660), RED)])
r = Image.open(S + 'raw/TC-CD-112_db_run2312e_D36_raw.png'); print('D36 raw', r.size)
shot('TC-CD-112_db_run2312e_D36_raw.png', 'cash_two_records_3_day2312.png', 'Working day of 23/12: also two Cash records', '23/12/2026 | MAC1 1.2.610 | ' + db + 'D36', [((12, 610, 1192, 648), RED)])
pics = [('cash_two_records_1_last_close.png', 'Two Cash records (PaymentMethodID 1) for the same working day, after the last closing of 27/12'),
        ('cash_two_records_2_first_close.png', 'The same day after the first closing: the two Cash records with the payment method name'),
        ('cash_two_records_3_day2312.png', 'Another working day (23/12) has the same problem')]
body_ = (block('blue', '#eaf2fd', 'Summary', E('Cash is saved in two records for the same working day. The first record is added when the day is opened, and the second record is added when the day is closed. Every other payment method has one record.'))
 + block('gray', '#f3f5f8', 'Good to know', '<b>SalWorkingDayPaymentCounted:</b> the table that keeps the system amount and the counted amount of each payment method for a working day.<br><b>PaymentMethodID 1:</b> Cash.<br><b>IsClosed:</b> 0 in the record added at Open Day, 1 in the record added at Close Day.')
 + head('Preconditions') + li('ul', ['The day before is closed.', 'The day of today is not opened yet.'])
 + head('Steps to Reproduce') + li('ol', ['Open the day with 100.00 start cash.', 'Look at the records of this working day in the table SalWorkingDayPaymentCounted.', 'Make a sale and close the day.', 'Look at the records of the same working day again.'])
 + block('green', '#e8f5ec', 'Expected Result', E('Cash has one record for the working day. The record is updated when the day is closed. No second record is added.'))
 + block('red', '#fdeceb', 'Actual Result', E('Cash has two records for the same working day. Close Day does not update the record of Open Day, it adds a second one.'))
 + head('Cash records of the day 27/12 (TO_11000061)')
 + grid([['Added at', 'IsClosed', 'SystemAmount', 'ActualAmount', 'ModifiedOn'], ['Open Day', '0', '600.00', '100.00', '27/12 11:32:08'], ['Close Day', '1', '1,300.00', '1,300.00', '27/12 16:51:24']])
 + block('amber', '#fff6df', 'Impact', E('The system amount of Cash is not in one place. A report or a query that reads the Cash of the day can take the wrong record or add the two amounts.'))
 + block('blue', '#eaf2fd', 'Environment', '<br>'.join(f'<b>{a}:</b> {b}' for a, b in [('Version', 'MAC1 1.2.615 (also seen on 1.2.610)'), ('Company', 'QA - Company'), ('Branch', 'Alshellah'), ('Terminal', 'TO_11'), ('Test date', '27/12/2026')]))
 + block('gray', '#f3f5f8', 'Test Cases', case(3310, 'TC-CD-112 — Reopen and close again without any movement, after an exact count')))
details = block('gray', '#f3f5f8', 'Details for the developer', E('WorkingDayID 918281FB-15E4-4FCD-9E8A-B4AE94517BB8. Record of Open Day: D61AC16E-98B9-4A4B-B4B7-4905122BD082. Record of Close Day: D70F941C-9EC6-4827-807C-01583BA30733. When the day is opened again and closed again, the record with IsClosed 1 is updated and no third record is added. Working day of 23/12 (TO_11000059): 500 / 500 with IsClosed 0, and 1,940 / 1,940 with IsClosed 1.'))
J = D + 'US-432_cash_two_records_draft.json'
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
N = 'US-432_Cash_Two_Records_Bug_Draft'; open(D + N + '.html', 'w', encoding='utf-8').write(H)
js = f"const{{chromium}}=require('playwright');(async()=>{{const b=await chromium.launch();const p=await b.newPage();await p.goto('file:///{D}{N}.html');await p.pdf({{path:'{D}{N}.pdf',format:'A4',printBackground:true,preferCSSPageSize:true}});await b.close()}})()"
print(subprocess.run(['node', '-e', js], cwd=ROOT, capture_output=True, text=True).stderr[:300] or 'pdf ok', len(urls), 'pictures uploaded')
