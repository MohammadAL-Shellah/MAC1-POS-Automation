# Draft e-20261223-010 in the approved layout. Uses the helpers of build_bug_drafts_v2.py. Creates no work item.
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
KEY = 'e-20261223-010'
TITLE = 'MAC1 - Workorder | Two service packages are sold, but only the parts of one package go out of stock'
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
db = '23/12/2026 | MAC1 1.2.610 | QA database, ReadUser (read only) | US-432-Closing-Day.sql, query '
shot('TC-CD-094_ui_run2312c_1_cart_raw.png', 'package_qty_1_cart.png', 'Package 1 with quantity 2: the customer is charged for two packages (1,180.00)', '23/12/2026 | MAC1 1.2.610 | QA - Company, Alshellah | WO - TO_11000550', [((1383, 194, 1913, 295), RED), ((1605, 838, 1925, 870), RED)])
shot('TC-CD-094_db_run2312c_D33_raw.png', 'package_qty_2_parts.png', 'The part quantities are the same for 1 package and for 2 packages', db + 'D33', [((12, 611, 832, 705), YEL), ((12, 801, 832, 895), RED)], (0, 100, 1340, 975))
shot('TC-CD-094_db_run2312c_D31_raw.png', 'package_qty_3_stock.png', 'Stock movements of the invoice: only the parts of one package went out', db + 'D31', [((12, 706, 974, 781), RED)], (0, 100, 1340, 975))
pics = [('package_qty_1_cart.png', 'The Work Order: Package 1 with quantity 2, total 1,180.00 (2 x 590.00)'),
        ('package_qty_2_parts.png', 'Parts saved with the Work Order: a Work Order with 1 package (yellow) and the Work Order with 2 packages (red) have the same part quantities (columns PartQty and PartBaseQty)'),
        ('package_qty_3_stock.png', 'Stock movements after the invoice (red): the quantities are the parts of one package')]
body_ = (block('blue', '#eaf2fd', 'Summary', E('When a service package is sold with a quantity above 1, the customer pays for all the packages, but only the parts of one package go out of stock.'))
 + block('gray', '#f3f5f8', 'Good to know', '<b>Service package:</b> a set of services and parts (oil, filter, cleaner) that is sold with one price.<br><b>Package quantity:</b> how many times the package is sold on the Work Order.<br><b>Holding Vouchers:</b> the step of Close Day that lists the Work Orders that are not finished.')
 + head('Preconditions') + li('ul', ['A service package that contains parts (Package 1, price 590.00).', 'The parts are in stock in the branch store.', 'A working day is open.'])
 + head('Steps to Reproduce') + li('ol', ['Write down the stock quantity of every part of the package.', 'Open a new Work Order and add Package 1.', 'Change the quantity of the package from 1 to 2. The total is 1,180.00.', 'Leave the Work Order without payment.', 'Open Close Day, complete the Work Order from Holding Vouchers and pay it.', 'Look at the stock movements of the parts.'])
 + block('green', '#e8f5ec', 'Expected Result', E('The parts of all the sold packages go out of stock. When two packages are sold, the parts of two packages go out of stock (quantity of each part in one package x package quantity). Confirmed by the business on 28/12/2026.'))
 + block('red', '#fdeceb', 'Actual Result', E('The customer pays for two packages, but only the parts of one package go out of stock. The part quantities do not change when the package quantity is changed.'))
 + head('Quantity that went out of stock for 2 packages')
 + grid([['Part', 'One package', 'Expected for 2 packages', 'Actual'], ['engine oil -f', '1', '2', '1'], ['Air Filter 012', '4', '8', '4'], ['Engine Oil 033', '4', '8', '4'], ['Engine Cleaner 048', '6', '12', '6']])
 + block('amber', '#fff6df', 'Impact', E('The stock quantity in the system is higher than the real quantity if the parts of both packages are used. The cost of the sale is then too low.'))
 + block('blue', '#eaf2fd', 'Environment', '<br>'.join(f'<b>{a}:</b> {b}' for a, b in [('Version', 'MAC1 1.2.610'), ('Company', 'QA - Company'), ('Branch', 'Alshellah'), ('Terminal', 'TO_11'), ('Test date', '23/12/2026'), ('Reproduced', '2 of 2 Work Orders')]))
 + block('gray', '#f3f5f8', 'Test Cases', case(3171, 'TC-CD-094 \u2014 Stock after Void and Complete in Holding Vouchers')))
details = block('gray', '#f3f5f8', 'Details for the developer', E('WO - TO_11000550, invoice INV - TO_11000381, Package 1 (SP - 00001). SalWorkOrderItem.ItemQuantity is 2, but ItemQuantity and BaseItemQuantity in SalWorkOrderServicePackageItem and SalWorkOrderServicePackageServiceItem stay at the values of one package. InvStoreTransaction has the same values. Air Filter 012 is in the package two times (2 + 2). Second example: WO - TO_11000377, invoice INV - TO_11000380, package quantity 8, charged 4,720.00. The parts did not follow the quantity there either. In addition, Air Filter 012 (2) has no stock movement and Air Filter 064 moved 2 while its base quantity is 4. Both Work Orders were completed from Holding Vouchers. Payment from the Workorder screen was not compared.'))
J = D + 'US-432_service_package_draft.json'
urls = {i['name']: i['url'] for d in (json.load(open(J, encoding='utf-8')) if os.path.exists(J) else []) for i in d['images'] if i['url']}
if os.environ.get('UPLOAD') == '1':
    for n, _ in pics:
        if n not in urls:
            r = subprocess.run(['powershell', '-NoProfile', '-Command', f"(Invoke-RestMethod 'https://devops2.minerets.com/DefaultCollection/Shop/_apis/wit/attachments?fileName={n}&api-version=5.0' -Method Post -InFile '{S}{n}' -ContentType 'application/octet-stream' -UseDefaultCredentials).url"], capture_output=True, text=True)
            assert r.stdout.startswith('https://'), r.stderr[:300]; urls[n] = r.stdout.strip().split('?')[0]
F_ = {'System.Title': TITLE, 'System.AreaPath': 'Shop\\myShop', 'System.IterationPath': 'Shop', 'Microsoft.VSTS.Common.Severity': '2 - High', 'Custom.IssueType': 'Incorrect Functionality', 'Custom.QABugType': 'Other', 'Custom.ScreenName': 'Workorder', 'Microsoft.VSTS.Build.FoundIn': '1.2.610'}
json.dump([dict(key=KEY, group='new', suggestedParent=None, fields=F_, reproWithoutImages=body_, details=details, images=[dict(name=n, file=S + n, label=l, url=urls.get(n, '')) for n, l in pics])], open(J, 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
fl = ''.join(f'<div><small>{a}</small>{E(b)}</div>' for a, b in [('Severity', '2 - High'), ('Issue Type', 'Incorrect Functionality'), ('QA Bug Type', 'Other'), ('Screen', 'Workorder'), ('Found in', '1.2.610'), ('Parent story', 'Your choice')])
figs = ''.join(f'<figure style="margin-bottom:10px"><figcaption>{k}. {E(l)}</figcaption><img style="width:100%" src="{img(S + n)}"></figure>' for k, (n, l) in enumerate(pics, 1))
H = f'<!doctype html><html lang="en"><meta charset="utf-8"><title>{E(TITLE)}</title><style>{css}</style><body><section><div class="rv">Dashboard {KEY} | Saved on DevOps as Bug 3362</div><h2>{E(TITLE)}</h2><div class="f">{fl}</div>{body_}<div class="ph">Pictures</div>{figs}{details}</section></body></html>'
N = 'US-432_Service_Package_Bug_Draft'; open(D + N + '.html', 'w', encoding='utf-8').write(H)
js = f"const{{chromium}}=require('playwright');(async()=>{{const b=await chromium.launch();const p=await b.newPage();await p.goto('file:///{D}{N}.html');await p.pdf({{path:'{D}{N}.pdf',format:'A4',printBackground:true,preferCSSPageSize:true}});await b.close()}})()"
print(subprocess.run(['node', '-e', js], cwd=ROOT, capture_output=True, text=True).stderr[:300] or 'pdf ok', len(urls), 'pictures uploaded')
