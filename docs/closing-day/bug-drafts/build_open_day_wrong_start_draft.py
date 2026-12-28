# Draft e-20261228-005 in the approved layout. Uses the helpers of build_bug_drafts_v2.py. Creates no work item.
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
KEY = 'e-20261228-005'
TITLE = 'MAC1 - Open Day | A wrong Start Cash Balance cannot be corrected, because the Open Day screen is not shown when the same day is reopened'
RED, YEL = (255, 40, 40), (255, 200, 0)
ft = lambda n, s: ImageFont.truetype('C:/Windows/Fonts/' + n, s)
def shot(raw, out, t1, t2, boxes):
    r = Image.open(S + 'raw/' + raw).convert('RGB'); H = 80
    im = Image.new('RGB', (r.width, r.height + H), (24, 40, 72)); im.paste(r, (0, H)); d = ImageDraw.Draw(im)
    d.text((15, 8), t1, font=ft('segoeuib.ttf', 21), fill='white'); d.text((15, 45), t2, font=ft('segoeui.ttf', 17), fill='white')
    for (x0, y0, x1, y1), c in boxes: d.rectangle((x0, y0 + H, x1, y1 + H), outline=c, width=3)
    im.save(S + out)
Image.open(S + 'raw/open_day_wrong_start_2812_raw.png').crop((14, 320, 1310, 830)).save(S + 'raw/open_day_wrong_start_2812_crop_raw.png')
shot('open_day_wrong_start_2812_crop_raw.png', 'open_day_wrong_start_1_db.png', 'Open Day of 28/12 (08:46): the system suggested 500.00 and 0.00 was saved', '28/12/2026 | QA database | SalWorkingDayPaymentCounted, record with IsClosed 0', [((6, 481, 943, 500), RED)])
shot('TC-CD-056_ui_run2312d_1_message_raw.png', 'open_day_wrong_start_2_message.png', 'Reopen of a closed day: only this message is shown', '23/12/2026 | MAC1 1.2.610 | QA - Company, branch Alshellah', [((748, 426, 1188, 656), RED)])
shot('TC-CD-106_ui_run2312d_1_reopened_raw.png', 'open_day_wrong_start_3_reopened.png', 'After Ok: the Dashboard is shown. The Open Day screen is not shown and Opening Cash Balance cannot be changed', '23/12/2026 | MAC1 1.2.610 | QA - Company, branch Alshellah', [((1351, 350, 1908, 386), RED)])
pics = [('open_day_wrong_start_1_db.png', 'Working day of 28/12: the suggested value was 500.00 and the saved value is 0.00'),
        ('open_day_wrong_start_2_message.png', 'Opening a closed day again shows only this message (picture of 23/12)'),
        ('open_day_wrong_start_3_reopened.png', 'After Ok the day is open, without the Open Day screen (picture of 23/12)')]
body_ = (block('blue', '#eaf2fd', 'Summary', E('If the user enters a wrong Start Cash Balance when opening the day, the value cannot be corrected. Closing the day and opening it again does not help, because the Open Day screen is not shown for the same day.'))
 + block('gray', '#f3f5f8', 'Good to know', '<b>Start Cash Balance:</b> the cash in the drawer when the day starts. The user enters it on the Open Day screen.<br><b>Default Start Cash Balance Amount:</b> the setting that gives the value suggested on the Open Day screen.')
 + head('Preconditions') + li('ul', ['Default Start Cash Balance Amount is 500.', 'The setting that allows opening a closed day again is on (AllowOpenCloseWorkingDay = Yes).', 'The day of today is not opened yet.'])
 + head('Steps to Reproduce') + li('ol', ['Go to Menu, then Open Day. The suggested Start Cash Balance is 500.00.', 'Enter 0 by mistake and open the day.', 'Close the day.', 'Go to Menu, then Open Day again, to correct the value.', 'Click Ok on the message "The working day was closed, are you sure you want to reopen it?".'])
 + block('green', '#e8f5ec', 'Expected Result', E('The Open Day screen is shown when the same day is opened again, so the user can correct the Start Cash Balance.'))
 + block('red', '#fdeceb', 'Actual Result', E('The day is opened directly. The Open Day screen is not shown, and the wrong Start Cash Balance (0.00) stays saved.'))
 + block('amber', '#fff6df', 'Impact', E('One typing mistake makes the cash of the day wrong. Example: there is 500.00 in the drawer, but 0 was entered. After cash sales of 150.00 the system expects 150.00, and the cashier counts 650.00. Close Day shows a difference of 500.00 that is not real.'))
 + block('blue', '#eaf2fd', 'Environment', '<br>'.join(f'<b>{a}:</b> {b}' for a, b in [('Version', 'MAC1 1.2.617 (same on 1.2.610)'), ('Company', 'QA - Company'), ('Branch', 'Alshellah'), ('Test date', '28/12/2026')]))
 + block('gray', '#f3f5f8', 'Test Cases', case(3304, 'TC-CD-106 — Reopen does not ask for the opening values again')))
details = block('gray', '#f3f5f8', 'Details for the developer', E('Story 432, section 6.1.4 says: "open the day without entering the opening values again". This bug asks to change that rule, so the story needs an update. WorkingDayID 1918F807-1FD1-479D-A87E-C30625AF5B70. SalWorkingDayPaymentCounted, Cash, IsClosed 0: SystemAmount 500, ActualAmount 0, 28/12/2026 08:46:26.'))
J = D + 'US-432_open_day_wrong_start_draft.json'
urls = {i['name']: i['url'] for d in (json.load(open(J, encoding='utf-8')) if os.path.exists(J) else []) for i in d['images'] if i['url']}
if os.environ.get('UPLOAD') == '1':
    for n, _ in pics:
        if n not in urls:
            r = subprocess.run(['powershell', '-NoProfile', '-Command', f"(Invoke-RestMethod 'https://devops2.minerets.com/DefaultCollection/Shop/_apis/wit/attachments?fileName={n}&api-version=5.0' -Method Post -InFile '{S}{n}' -ContentType 'application/octet-stream' -UseDefaultCredentials).url"], capture_output=True, text=True)
            assert r.stdout.startswith('https://'), r.stderr[:300]; urls[n] = r.stdout.strip().split('?')[0]
F_ = {'System.Title': TITLE, 'System.AreaPath': 'Shop\\myShop', 'System.IterationPath': 'Shop', 'Microsoft.VSTS.Common.Severity': '3 - Medium', 'Custom.IssueType': 'Business Issue', 'Custom.QABugType': 'Other', 'Custom.ScreenName': 'Open Day', 'Microsoft.VSTS.Build.FoundIn': '1.2.617'}
json.dump([dict(key=KEY, group='new', suggestedParent=432, fields=F_, reproWithoutImages=body_, details=details, images=[dict(name=n, file=S + n, label=l, url=urls.get(n, '')) for n, l in pics])], open(J, 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
fl = ''.join(f'<div><small>{a}</small>{E(b)}</div>' for a, b in [('Severity', '3 - Medium'), ('Issue Type', 'Business Issue'), ('QA Bug Type', 'Other'), ('Screen', 'Open Day'), ('Found in', '1.2.617'), ('Parent story', '432')])
figs = ''.join(f'<figure style="margin-bottom:10px"><figcaption>{k}. {E(l)}</figcaption><img style="width:100%" src="{img(S + n)}"></figure>' for k, (n, l) in enumerate(pics, 1))
H = f'<!doctype html><html lang="en"><meta charset="utf-8"><title>{E(TITLE)}</title><style>{css}</style><body><section><div class="rv">Dashboard {KEY} | Draft, not saved on DevOps</div><h2>{E(TITLE)}</h2><div class="f">{fl}</div>{body_}<div class="ph">Pictures</div>{figs}{details}</section></body></html>'
N = 'US-432_Open_Day_Wrong_Start_Bug_Draft'; open(D + N + '.html', 'w', encoding='utf-8').write(H)
js = f"const{{chromium}}=require('playwright');(async()=>{{const b=await chromium.launch();const p=await b.newPage();await p.goto('file:///{D}{N}.html');await p.pdf({{path:'{D}{N}.pdf',format:'A4',printBackground:true,preferCSSPageSize:true}});await b.close()}})()"
print(subprocess.run(['node', '-e', js], cwd=ROOT, capture_output=True, text=True).stderr[:300] or 'pdf ok', len(urls), 'pictures uploaded')
