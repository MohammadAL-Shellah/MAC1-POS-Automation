# Annotated screenshots for bug drafts e-20261221-011 (card number not masked) and e-20261221-007 (sticker content).
# Caption band above the image (outside the captured area) and red boxes on the values to check; originals are kept.
import os
from PIL import Image, ImageDraw, ImageFont
R = r'c:\Users\m.alshellah\MAC1-POS-Automation\QA-Database-Reference\Screenshots'
OUT = os.path.join(R, 'Regression-Run91-1.2.606', 'bug-drafts')
RED = (220, 38, 38); GREEN = (22, 130, 60)
def font(bold, size): return ImageFont.truetype('segoeuib.ttf' if bold else 'segoeui.ttf', size)
def make(src, title, info, boxes, out):
    im = Image.open(os.path.join(R, src)).convert('RGB'); k = max(0.8, im.width / 1700); band = int(78 * k)
    c = Image.new('RGB', (im.width, im.height + band), (32, 41, 56)); c.paste(im, (0, band)); g = ImageDraw.Draw(c)
    g.text((14, int(8 * k)), title, font=font(1, int(22 * k)), fill='white')
    g.text((14, int(44 * k)), f'{info}  |  original: {os.path.basename(src)}', font=font(0, int(15 * k)), fill=(210, 214, 220))
    fl = font(1, int(17 * k)); h = int(25 * k)
    for x1, y1, x2, y2, lab, pos, col in boxes:
        y1 += band; y2 += band
        if pos != 't': g.rectangle([x1, y1, x2, y2], outline=col, width=4)  # 't' = label only
        if not lab: continue
        tw = g.textlength(lab, font=fl)
        tx, ty = {'t': (x1, y1), 'a': (x1, y1 - h - 3), 'b': (x1, y2 + 4), 'r': (x2 + 8, (y1 + y2 - h) // 2), 'l': (x1 - tw - 20, (y1 + y2 - h) // 2)}[pos]
        tx = max(4, min(tx, c.width - tw - 16))
        g.rectangle([tx, ty, tx + tw + 12, ty + h], fill=col); g.text((tx + 6, ty), lab, font=fl, fill='white')
    c.save(os.path.join(OUT, out)); print(out, c.size)

R91 = 'Regression Run 91  |  22/12/2026  |  MAC1 1.2.606  |  QA - Company, Alshellah'
R89 = 'Regression Run 89  |  21/12/2026  |  MAC1 1.2.606  |  QA - Company, Alshellah'
make('Regression-Run91-1.2.606/TC-WO-043_ui_2_card_filled.png', 'TC-WO-043  |  Payment by Credit Card (test card number) on WO - TO_11000527', R91,
     [(436, 320, 900, 373, 'Test card number typed by the cashier', 'a', RED)], 'BUG3_1_payment_card_number.png')
make('Regression-Run91-1.2.606/TC-PM-024_db_R32_payments.png', 'TC-WO-043  |  Database R32: the full card number is saved (not masked), INV - TO_11000372', R91,
     [(842, 526, 953, 545, '', 'b', RED), (842, 380, 953, 400, 'WRONG: row 6 has all 16 digits', 't', RED), (52, 526, 226, 545, '', 'b', RED)], 'BUG3_2_db_full_card_number.png')
make('US-2469-Manual-Payment-Methods/run3-credit-card-2026-12-10/CC_db_Q13.png', 'TC-PM-034  |  Database Q13 on the EARLIER build 1.2.584: only the last 4 digits were saved', 'Story 2469 run  |  10/12/2026  |  MAC1 1.2.584  |  QA - Company, Alshellah',
     [(1542, 631, 1638, 650, 'CORRECT: **** **** **** 4444', 'b', GREEN)], 'BUG3_3_db_masked_on_1.2.584.png')
make('Regression-Run89-1.2.606/TC-SST-013_ui_5_sticker_screen.png', 'TC-SST-013  |  Sticker screen: service and mileage are known, but the preview does not show them (WO - TO_11000512)', R89,
     [(250, 172, 480, 208, 'Service name is known', 'r', GREEN), (216, 288, 336, 306, 'Current mileage 120,000 is known', 'b', GREEN),
      (1462, 310, 1872, 346, '1. Service name missing', 'l', RED), (1462, 350, 1872, 392, '2. Current mileage has no value', 'l', RED)], 'BUG4_1_sticker_screen_preview.png')
make('Regression-Run89-1.2.606/TC-SST-013_ui_sticker_pdf_page1.png', 'TC-SST-013  |  Printed sticker (Microsoft Print to PDF): two values are missing', R89,
     [(10, 150, 1620, 290, '', 'b', RED), (700, 206, 1600, 234, '1. Service name missing (expected: QA_SST Oil Change Service)', 't', RED), (12, 322, 1620, 470, '', 'b', RED), (700, 380, 1600, 410, '2. Current mileage has no value (expected: 120,000)', 't', RED)], 'BUG4_2_printed_sticker.png')
make('Regression-Run84-1.2.554/TC-SST-013_ui_1_sticker_values.png', 'TC-SST-013  |  EARLIER build, template "Service Reminder Sticker": service name and mileage are shown (WO - TO_11000268)', 'Regression Run 84  |  02/12/2026  |  MAC1 1.2.554  |  QA - Company, Alshellah',
     [(1462, 322, 1722, 350, 'CORRECT: service name shown', 'l', GREEN), (1462, 354, 1872, 380, 'CORRECT: current mileage 120,000 km', 'l', GREEN)], 'BUG4_3_correct_sticker_1.2.554.png')
