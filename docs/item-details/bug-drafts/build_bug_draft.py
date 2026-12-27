# Bug draft e-20261227-005 in the agreed layout (docs/qa-templates/BUG-TEMPLATE.md). Local only: writes nothing to DevOps.
import ast, base64, html, io, os, subprocess
from PIL import Image, ImageDraw, ImageFont
ROOT = 'C:/Users/m.alshellah/MAC1-POS-Automation/'; OUT = ROOT + 'docs/item-details/bug-drafts/'; SH = ROOT + 'QA-Database-Reference/Screenshots/US-497-WO-Item-Details/'
KEY = 'e-20261227-005'; E = html.escape
# colours, blocks, table and css are taken from the reference builder, so the layout stays the same
src = open(ROOT + 'docs/closing-day/bug-drafts/build_bug_drafts_v2.py', encoding='utf-8').read(); ns = dict(E=E, io=io, base64=base64, Image=Image)
for n in ast.parse(src).body:
    if (isinstance(n, ast.FunctionDef) and n.name in ('block', 'table', 'head', 'img')) or (isinstance(n, ast.Assign) and getattr(n.targets[0], 'id', '') in ('C', 'EXP', 'ACT', 'css')): exec(ast.get_source_segment(src, n), ns)
block, table, head, img, C, css = (ns[k] for k in ('block', 'table', 'head', 'img', 'C', 'css'))
big, small = ImageFont.truetype('segoeuib.ttf', 25), ImageFont.truetype('segoeui.ttf', 19)
P = [  # raw file, time, boxes, caption
 ('ui_dashboard_sticker', '11:57', [(1045, 510, 1155, 635)], 'Dashboard, Inventory: Sticker Item has 42 and 77 pieces, status In Stock'),
 ('ui_dashboard_tire', '11:57', [(1045, 510, 1155, 570), (1728, 512, 1828, 568)], 'Dashboard, Inventory: Tire - Item shows 1, In Stock. This piece is in an open Work Order'),
 ('ui_wo_tire_card', '', [(66, 73, 236, 102), (1384, 195, 1912, 295), (149, 372, 247, 402)], 'Open Work Order TO_11000371 holds the only piece. The item list says Out of Stock'),
 ('ui_wo_sticker_menu', '', [(20, 155, 425, 203)], 'Work Order: the three dots of the item, then More details'),
 ('ui_wo_sticker_error', '', [(748, 447, 1188, 633), (590, 345, 1136, 417)], 'Sticker Item: an error message opens, and Quantity says Out of Stock'),
 ('ui_wo_sticker_details', '', [(590, 345, 1136, 417)], 'Sticker Item after closing the message: Out of Stock, but 118 pieces are available'),
 ('ui_wo_tire_details', '', [(590, 345, 1136, 417)], 'Tire - Item after closing the message: Out of Stock is correct, but the message is not'),
 ('db_A4', '11:57', [(42, 623, 562, 661)], 'Database: the open Work Order TO_11000371 holds 1 piece of each item'),
 ('db_A1', '11:56', [(445, 604, 511, 698)], 'Database: the stock movements give the same numbers as the Dashboard (42, 77, 1 and 0)')]
import time
ims = []
for f, t, boxes, cap in P:
    raw = f'{SH}raw/TC-ITD-008_{f}.png'; im = Image.open(raw).convert('RGB'); d = ImageDraw.Draw(im)
    for b in boxes: d.rectangle(b, outline='#e3202b', width=5)
    t = time.strftime('%H:%M', time.localtime(os.path.getmtime(raw)))
    c = Image.new('RGB', (im.width, im.height + 84), '#1a2a4a'); c.paste(im, (0, 84)); d = ImageDraw.Draw(c)
    d.text((14, 8), f'TC-ITD-008 | {cap}', font=big, fill='white')
    d.text((14, 46), f'27/12/2026 {t} | MAC1 1.2.615, Portal 2026.12.27.3 | QA - Company, branch Alshellah | original: raw/TC-ITD-008_{f}.png', font=small, fill='white')
    p = f'{SH}TC-ITD-008_{f}.png'; c.save(p); ims.append((p, cap))
# enlarged part of the same SSMS picture, so the numbers can be read in the PDF
z = Image.open(SH + 'raw/TC-ITD-008_db_A1.png').convert('RGB').crop((6, 602, 706, 700)); z = z.resize((z.width * 2, z.height * 2), Image.LANCZOS); d = ImageDraw.Draw(z); d.rectangle((878, 4, 1010, 192), outline='#e3202b', width=5)
c = Image.new('RGB', (z.width, z.height + 50), '#1a2a4a'); c.paste(z, (0, 50)); ImageDraw.Draw(c).text((14, 10), 'TC-ITD-008 | Result of picture 9, enlarged | 27/12/2026 | original: raw/TC-ITD-008_db_A1.png', font=small, fill='white')
c.save(SH + 'TC-ITD-008_db_A1_zoom.png'); ims.append((SH + 'TC-ITD-008_db_A1_zoom.png', 'The result of picture 9, enlarged. CurrentQty is the quantity in each store'))
li = lambda tag, a: f'<{tag} style="margin:3px 0 9px 0;">' + ''.join(f'<li>{E(v)}</li>' for v in a) + f'</{tag}>'
title = 'MAC1 - Workorder - Item Details and Dashboard | Wrong item quantity: Out of Stock with an error message, and pieces in an open Work Order are still counted'
body = (block('blue', '#eaf2fd', 'Summary', E('Two screens show a wrong quantity. Item Details in the Work Order opens a technical error message and says "Out of Stock" for an item that is available. The Dashboard still shows a piece as In Stock although it is already in an open Work Order.'))
 + block('gray', '#f3f5f8', 'Good to know', E('Open Work Order: a Work Order that is not completed and not cancelled. Out of Stock: no piece of the item is available. Item Details: the page that shows the price, the quantity and other information of one item.'))
 + head('Preconditions') + li('ul', ['The branch has two stores with stock.', 'Sticker Item has 42 pieces in the first store and 77 in the second.', 'Tire - Item has 1 piece in the first store and 0 in the second.', 'One open Work Order holds 1 piece of each item.'])
 + head('Steps to Reproduce') + li('ol', ['Open the Dashboard, tab Inventory, search for Sticker Item and note the quantity.', 'Open a Work Order and search for Sticker Item.', 'Click the three dots on the item, then More details.', 'Read the message, close it and look at Quantity.', 'Do the same with Tire - Item, and compare it with the Dashboard.'])
 + block('green', '#e8f5ec', 'Expected Result', li('ul', ['A piece in an open Work Order is not available. The Dashboard and Item Details both take it off.', 'Tire - Item: the Dashboard shows 0 and Out of Stock until the invoice is completed.', 'If the Work Order is cancelled, the piece comes back: the Dashboard shows 1 and In Stock.', 'Item Details shows the available quantity, and no error message appears.']))
 + block('red', '#fdeceb', 'Actual Result', li('ul', ['Dashboard: Tire - Item shows 1 and In Stock, although its only piece is in an open Work Order.', 'Item Details: the message "@DocumentTypeID is not a parameter for procedure InvItemStockGet." opens for both items.', 'After the message is closed, Quantity says "Out of Stock" for both items. This is wrong for Sticker Item.']))
 + table([('Item and screen', 'Actual', 'Expected'), ('Tire - Item, Dashboard', '1, In Stock', '0, Out of Stock'), ('Tire - Item, Item Details', 'Error message, Out of Stock', 'Out of Stock, no message'), ('Sticker Item, Dashboard (both stores)', '119 (42 + 77)', '118 (119 - 1)'), ('Sticker Item, Item Details', 'Error message, Out of Stock', '118, no message')])
 + '<p style="margin:0 0 9px 0;"><b>How often:</b> Item Details, every time. Sticker Item 3 of 3, Tire - Item 4 of 4. It also happens when the page is opened from an item in the cart.</p>'
 + block('amber', '#fff6df', 'Impact', E('The staff cannot see the real quantity while they work on a Work Order. They can tell the customer that an item is not available although it is in the store. From the Dashboard, they can promise the same piece to two customers.'))
 + block('blue', '#eaf2fd', 'Environment', '<br>'.join(f'<b>{a}:</b> {b}' for a, b in [('Version', 'MAC1 1.2.615, Portal 2026.12.27.3 (both the latest)'), ('Company', 'QA - Company'), ('Branch', 'Alshellah'), ('Terminal', 'TO_11'), ('Test date', '27/12/2026')]))
 + block('gray', '#f3f5f8', 'Test Case', '<a style="color:#1550a8;font-weight:bold;" href="https://devops2.minerets.com/DefaultCollection/Shop/_workitems/edit/2774">2774</a> TC-ITD-008 — Show the real stock quantity and Out of Stock'))
dev = ['The error text says that the app sends @DocumentTypeID to the procedure InvItemStockGet, and the procedure in the company database does not accept it. The definition of the procedure was not checked: the test login has no right to read it.',
 'The error message is new: in MAC1 1.2.606 with Portal 2026.12.21.2, on 22/12/2026, Item Details showed 121 for Sticker Item without a message. That was the total of the stock movements, so it seems that the piece in the open Work Order was not taken off there either.',
 'The product environment update to 2026.12.27.3 has the status Completed (27/12/2026 10:59).',
 'Items: Sticker Item TO_11000008, Tire - Item TO_1000001. Work Orders used: WO - TO_11000371 and WO - TO_11000566. Quantity = sum of InvStoreTransaction.BaseItemQuantity for the stores in InvStoreBranch of the branch.',
 'Please check after the fix: for Work Orders, the Branch form (Document Type Warehouses) names "Mohammad store - Warehouse Store". This store has no stock movements and is not in the store list of the branch. If the new parameter reads this setting, the quantity can still be wrong.',
 'The Work Order item list already shows "Out of Stock" on Tire - Item while its only piece is in the open Work Order WO - TO_11000371. The Dashboard does not.',
 'The Dashboard value equals the sum of the stock movements. The open Work Order WO - TO_11000371 has no stock movement, so its pieces are still counted.',
 'Cancelling the Work Order was not tested. Please check it after the fix: 0 while the Work Order is open, 1 after it is cancelled, and 0 after the invoice is completed.',
 'Rule: story 497, section 4, Stock Quantity: "Real-time total recalculation from Stock transaction. If No available Qty the system will display Out of Stock".',
 'Rule for open Work Orders: confirmed by QA on 27/12/2026. Stories 497 and 214 speak of "available" quantity, but do not say how pieces in an open Work Order are counted.']
tech = block('gray', '#f3f5f8', 'Details for the developer', li('ul', dev))
fl = [('Severity', '2 - High'), ('Issue Type', 'Incorrect Functionality'), ('QA Bug Type', 'Other'), ('Screen', 'Item Details'), ('Found in', '1.2.615'), ('Parent story', '497 (suggested)')]
sec = (f'<section><div class="rv">Draft, not saved on DevOps &nbsp;|&nbsp; Dashboard {KEY} &nbsp;|&nbsp; <b style="color:{C["green"]}">Ready to open as a new bug. No duplicate found.</b></div><h2>{E(title)}</h2><div class="f">' + ''.join(f'<div><small>{a}</small>{b}</div>' for a, b in fl)
 + f'</div>{body}<div class="ph">Pictures</div><div class="pics">' + ''.join(f'<figure style="grid-column:1/-1"><figcaption>Picture {k}. {E(c)}</figcaption><img src="{img(p)}"></figure>' for k, (p, c) in enumerate(ims, 1)) + f'</div>{tech}</section>')
name = 'US-497_Bug_Draft_Out_of_Stock'
open(OUT + name + '.html', 'w', encoding='utf-8').write(f'<!doctype html><html lang="en"><meta charset="utf-8"><title>{E(title)}</title><style>{css}</style><body>{sec}</body></html>')
js = f"const{{chromium}}=require('playwright');(async()=>{{const b=await chromium.launch();const p=await b.newPage();await p.goto('file:///{OUT}{name}.html');await p.pdf({{path:'{OUT}{name}.pdf',format:'A4',printBackground:true,preferCSSPageSize:true}});await b.close()}})()"
print(subprocess.run(['node', '-e', js], cwd=ROOT, capture_output=True, text=True).stderr[:300] or 'pdf built')
# data for the unsaved DevOps form (open_unsaved_form.mjs). The pictures are named here; upload_pictures.ps1 uploads them and writes picture_urls.json. Pictures inside the text (data URI) made the form too big to save.
import json
json.dump(dict(key=KEY, title=title, body=body, tech=tech, pics=[dict(label=c, file=os.path.basename(p)) for p, c in ims]), open(OUT + 'US-497_bug_draft_form.json', 'w', encoding='utf-8'), ensure_ascii=False)
