# Annotated pictures of the retest of Bug 3345 (TC-ITD-008, 28/12/2026). The raw originals stay in raw/retest-3345.
import os, time
from PIL import Image, ImageDraw, ImageFont
SH = 'C:/Users/m.alshellah/MAC1-POS-Automation/QA-Database-Reference/Screenshots/US-497-WO-Item-Details/'
big, small = ImageFont.truetype('segoeuib.ttf', 25), ImageFont.truetype('segoeui.ttf', 19)
Q = [(1045, 512, 1155, 568), (1716, 512, 1840, 568)]; D = [(590, 345, 1136, 417)]
P = [
 ('ui', '01_overview_before', [(1354, 545, 1902, 832)], 'Before: Executive Summary, no open Work Order'),
 ('ui', '02_dash_tire_before', Q, 'Before: Dashboard shows Tire - Item 1, In Stock'),
 ('ui', '03_dash_sticker_before', Q, 'Before: Dashboard shows Sticker Item 42 in the main store (and 77 in the second)'),
 ('ui', '05_details_tire_before', D, 'Before: Item Details shows 1 for Tire - Item, no error message'),
 ('ui', '07_details_sticker_before', D, 'Before: Item Details shows 119 for Sticker Item, no error message'),
 ('ui', '08_wo_both_added', [(66, 73, 236, 102), (1384, 195, 1912, 413), (149, 372, 247, 402)], 'WO TO_11000569 is open and holds 1 piece of each item'),
 ('ui', '09_details_tire_open_wo', D, 'Open Work Order: Tire - Item is Out of Stock, no error message'),
 ('ui', '11_details_sticker_open_wo', D, 'Open Work Order: Sticker Item shows 118 (119 - 1), no error message'),
 ('ui', '12_dash_tire_open_wo', Q, 'Open Work Order: Dashboard shows Tire - Item 0, Out of Stock'),
 ('ui', '13_dash_sticker_open_wo', Q, 'Open Work Order: Dashboard shows Sticker Item 41 (42 - 1)'),
 ('ui', '14_overview_open_wo', [(1354, 545, 1902, 832)], 'Open Work Order: only Inventory Value changed (691,529.76 to 691,406.95)'),
 ('ui', '17_dash_tire_cancelled', Q, 'After the Work Order is cancelled: Tire - Item is 1, In Stock again'),
 ('ui', '18_dash_sticker_cancelled', Q, 'After the Work Order is cancelled: Sticker Item is 42 again'),
 ('ui', '21_payment_710', [(200, 66, 420, 98), (16, 374, 576, 470)], 'WO TO_11000570 with 1 piece of each item, paid 710.00 cash'),
 ('ui', '23_dash_sticker_completed', Q, 'Invoice completed: Sticker Item is 41, taken off once'),
 ('ui', '24_dash_tire_completed', Q, 'Invoice completed: Tire - Item stays 0, Out of Stock'),
 ('ui', '25_overview_after', [(1354, 545, 1902, 832)], 'Invoice completed: sales +710.00, net +617.39, VAT +92.61, profit +562.39'),
 ('ui', '26_details_tire_after_sale', D, 'After the sale: Item Details shows Tire - Item Out of Stock'),
 ('ui', '27_details_sticker_after_sale', D, 'After the sale: Item Details shows 118 for Sticker Item'),
 ('ui', '29_details_sticker_from_cart_qty2', D, 'WO TO_11000571, opened from the cart with quantity 2: 116 (118 - 2)'),
 ('ui', '30_dash_sticker_qty2_open', Q, 'WO TO_11000571 open with quantity 2: Dashboard shows 39 (41 - 2)'),
 ('db', '31_db_B1', [(42, 604, 556, 698)], 'Database: movements minus open Work Orders = 39, 77, 0, 0, same as the Dashboard'),
 ('db', '32_db_B2', [(42, 604, 710, 718)], 'Database: 569 has no movement, 570 has -1 of each item, 571 has no movement yet')]
for kind, f, boxes, cap in P:
    raw = f'{SH}raw/retest-3345/{f}.png'; im = Image.open(raw).convert('RGB'); d = ImageDraw.Draw(im)
    for b in boxes: d.rectangle(b, outline='#e3202b', width=5)
    c = Image.new('RGB', (im.width, im.height + 84), '#1a2a4a'); c.paste(im, (0, 84)); d = ImageDraw.Draw(c)
    d.text((14, 8), f'TC-ITD-008 | {cap}', font=big, fill='white')
    d.text((14, 46), f'Retest of Bug 3345 | 28/12/2026 {time.strftime("%H:%M", time.localtime(os.path.getmtime(raw)))} | MAC1 1.2.618, Portal 2026.12.27.4 | QA - Company, branch Alshellah | original: raw/retest-3345/{f}.png', font=small, fill='white')
    c.save(f'{SH}TC-ITD-008_{kind}_run1228_{f.replace("_db", "")}.png')
print(len(P))
