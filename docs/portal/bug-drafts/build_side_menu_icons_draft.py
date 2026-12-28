# Draft e-20261228-021 in the approved layout. Uses the helpers of the US-432 builder. Creates no work item and uploads nothing.
import json, subprocess
from PIL import Image, ImageDraw, ImageFont
ROOT_ = 'C:/Users/m.alshellah/MAC1-POS-Automation/'
U = ROOT_ + 'docs/closing-day/bug-drafts/'; B = ROOT_ + 'docs/portal/bug-drafts/'
src = open(U + 'build_bug_drafts_v2.py', encoding='utf-8').read()
exec(src.split('\nSTATE = ')[0])
css = src.split("css = '''")[1].split("'''")[0]
ret = open(U + 'build_return_day_draft.py', encoding='utf-8').read()
exec('\n'.join(l for l in ret.splitlines() if l.startswith('li = ')))
exec('def grid' + ret.split('def grid')[1].split('\ncase = ')[0])
KEY = 'e-20261228-021'
TITLE = 'MyShop - Portal | Most forms in the side menu use the same icon instead of an icon that fits each form'
ft = lambda n, s: ImageFont.truetype('C:/Windows/Fonts/' + n, s)
def shot(raw, out, t1, boxes):
    r = Image.open(B + 'raw/' + raw).convert('RGB'); H = 70
    im = Image.new('RGB', (r.width, r.height + H), (24, 40, 72)); im.paste(r, (0, H)); d = ImageDraw.Draw(im)
    d.text((15, 8), t1, font=ft('segoeuib.ttf', 20), fill='white')
    d.text((15, 40), '28/12/2026 | Portal 2026.12.27.4 | QA - Company | Red: the same list icon' + (', green: own icon' if any(not b[0] for b in boxes) else ''), font=ft('segoeui.ttf', 16), fill='white')
    for same, x0, y0, x1, y1 in boxes: d.rectangle((x0 - 4, y0 + H - 4, x1 + 4, y1 + H + 4), outline=(255, 40, 40) if same else (20, 150, 60), width=2)
    im.save(B + out)
bx = json.load(open(B + 'raw/side_menu_icons_boxes.json'))
shot('side_menu_icons_1_user.png', 'side_menu_icons_1.png', 'Finance and General: the forms have the same icon', [])
shot('side_menu_icons_2_automotive.png', 'side_menu_icons_2.png', 'Automotive, Default and Finance: only a few forms have their own icon', bx['2_automotive'])
shot('side_menu_icons_3_sales.png', 'side_menu_icons_3.png', 'Sales: all forms have the same icon', bx['3_sales'])
pics = [('side_menu_icons_1.png', 'Finance and General: the forms have the same icon. ExceptionTemplate shows a question mark'),
        ('side_menu_icons_2.png', 'Automotive, Default and Finance: My Details, System Users and User Request have their own icon, the other forms do not'),
        ('side_menu_icons_3.png', 'Sales: Customer, Invoice, Return, Tax and the other forms all have the same icon')]
GROUPS = [('Automotive', 6, 'Bay Type, Vehicle, Vehicle Engine, Vehicle Group, Vehicle Make, Vehicle Model'),
 ('Default', 1, 'System Role'),
 ('Finance', 11, 'Account Type Category, Bank, Bank Account, Bank Branch, Chart Of Account, Cost Center, Credit Card Type, General Journal, Journal Entry Notice, Voucher Major Type, Voucher Minor Type'),
 ('General', 16, 'Branch, Company, Company Contact, Document Number, E- Invoice Certificate, Franchise, Business Category, Print Document, Setting, Payment Term, Schedule, Term And Condition, Terminal, Workflow, Workflow Instance, Working Hour'),
 ('Hr', 4, 'Department, Employee, Employee Group, Job Position'),
 ('Inventory', 12, 'Attribute, Item, Item Brand, Item Group, Item Service After Service, Item Status, Opening Balance, Service Item Group, Stock Adjustment, Stock Request, Store, Unit'),
 ('InventoryLookup', 1, 'Stock Adjustment Type'),
 ('Procurement', 4, 'Invoice, Order, Supplier, Supplier Group'),
 ('Sales', 23, 'Competitor, Customer, Customer Contract, Customer Group, Customer Journey, Customer Visit, Discount, Electronic Invoice, Invoice, Order, Order Customer, Price List, Promotion, Return, Route, Service Provider, Service Provider Branch, Service Provider Contract, Tax, Tax Procedure, Tax Procedure Rule, Working Day, Work Order'),
 ('Security', 1, 'System User Group')]
for g, n, f in GROUPS: assert n == len(f.split(', ')), (g, n, len(f.split(', ')))
assert sum(n for _, n, _ in GROUPS) == 79
body_ = (block('blue', '#eaf2fd', 'Summary', E('In the side menu of the Portal, 79 of the 90 forms have the same list icon. The icon does not show what the form is about. Each form needs an icon that fits it.'))
 + block('gray', '#f3f5f8', 'Good to know', '<b>Side menu:</b> the list on the left side of the Portal. The user opens every form from it.<br><b>Form:</b> one line of the menu, for example Bank, Branch or Customer.')
 + head('Preconditions') + li('ul', ['The user can sign in to the Portal and see all groups of the side menu.'])
 + head('Steps to Reproduce') + li('ol', ['Sign in to the Portal.', 'Open the groups of the side menu, for example Finance, General and Sales.', 'Look at the icon beside each form name.'])
 + block('green', '#e8f5ec', 'Expected Result', E('Each form has an icon that fits its meaning, for example a bank building for Bank, a car for Vehicle and a person for Customer. The icons have the same style and size. The pictures named here are only examples.'))
 + block('red', '#fdeceb', 'Actual Result', E('79 of the 90 forms have the same list icon. ExceptionTemplate shows a question mark. Only 10 forms have their own icon.'))
 + head('Forms that need an icon') + grid([['Group', 'Count', 'Forms']] + [[g, str(n), f] for g, n, f in GROUPS] + [['General', '1', 'ExceptionTemplate (question mark)']])
 + block('amber', '#fff6df', 'Impact', E('The icons do not help the user to find a form. The user must read the names one by one.'))
 + block('blue', '#eaf2fd', 'Environment', '<br>'.join(f'<b>{a}:</b> {b}' for a, b in [('Version', 'Portal 2026.12.27.4'), ('Company', 'QA - Company'), ('Browser', 'Google Chrome'), ('Test date', '28/12/2026')])))
details = block('gray', '#f3f5f8', 'Details for the developer', E('The 79 forms load the image "list" (IImageService/list). ExceptionTemplate (GenExceptionTemplate_ListView) loads BO_Unknown. Forms with their own icon: My Details, System Users, User Request, KPI Definition, Scorecard, Analysis, Audit Event, Dashboards, Reports, State Machine. The groups Default and State Machine have no icon.'))
F_ = {'System.Title': TITLE, 'System.AreaPath': 'Shop\\myShop', 'System.IterationPath': 'Shop', 'Microsoft.VSTS.Common.Severity': '4 - Low', 'Custom.IssueType': 'Cosmetic', 'Custom.QABugType': 'Other', 'Custom.ScreenName': 'General', 'Microsoft.VSTS.Build.FoundIn': '2026.12.27.4'}
json.dump([dict(key=KEY, group='new', suggestedParent=None, fields=F_, reproWithoutImages=body_, details=details, images=[dict(name=n, file=B + n, label=l, url='') for n, l in pics])], open(B + 'side_menu_icons_draft.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
fl = ''.join(f'<div><small>{a}</small>{E(b)}</div>' for a, b in [('Severity', '4 - Low'), ('Issue Type', 'Cosmetic'), ('QA Bug Type', 'Other'), ('Screen', 'General'), ('Found in', '2026.12.27.4'), ('Parent story', 'None (general bug)')])
figs = ''.join(f'<figure style="margin-bottom:10px"><figcaption>{k}. {E(l)}</figcaption><img style="width:100%" src="{img(B + n)}"></figure>' for k, (n, l) in enumerate(pics, 1))
H = f'<!doctype html><html lang="en"><meta charset="utf-8"><title>{E(TITLE)}</title><style>{css}</style><body><section><div class="rv">Dashboard {KEY} | Draft, not saved on DevOps</div><h2>{E(TITLE)}</h2><div class="f">{fl}</div>{body_}<div class="ph">Pictures</div>{figs}{details}</section></body></html>'
N = 'Portal_Side_Menu_Icons_Bug_Draft'; open(B + N + '.html', 'w', encoding='utf-8').write(H)
js = f"const{{chromium}}=require('playwright');(async()=>{{const b=await chromium.launch();const p=await b.newPage();await p.goto('file:///{B}{N}.html');await p.pdf({{path:'{B}{N}.pdf',format:'A4',printBackground:true,preferCSSPageSize:true}});await b.close()}})()"
print(subprocess.run(['node', '-e', js], cwd=ROOT_, capture_output=True, text=True).stderr[:300] or 'pdf ok')
