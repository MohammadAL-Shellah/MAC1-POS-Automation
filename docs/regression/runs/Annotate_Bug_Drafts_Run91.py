# Annotated screenshots for the Run 91 bug drafts e-20261221-012 (Daily Sales Report) and e-20261222-005 (End of Day).
# Caption band added above the image (outside the captured area) and red boxes around the values to check; originals kept.
import os
from PIL import Image, ImageDraw, ImageFont
D = r'c:\Users\m.alshellah\MAC1-POS-Automation\QA-Database-Reference\Screenshots\Regression-Run91-1.2.606'
OUT = os.path.join(D, 'bug-drafts')
F1 = ImageFont.truetype('segoeuib.ttf', 22); F2 = ImageFont.truetype('segoeui.ttf', 16); FL = ImageFont.truetype('segoeuib.ttf', 17)
RED = (220, 38, 38)
def make(src, case, what, boxes, out):
    im = Image.open(os.path.join(D, src)).convert('RGB'); band = 78
    c = Image.new('RGB', (im.width, im.height + band), (32, 41, 56)); c.paste(im, (0, band)); g = ImageDraw.Draw(c)
    g.text((14, 8), f'{case}  |  {what}', font=F1, fill='white')
    g.text((14, 44), f'Regression Run 91  |  22/12/2026  |  MAC1 1.2.606 (build 946), Portal 2026.12.21.2  |  QA - Company, branch Alshellah  |  original: {src}', font=F2, fill=(210, 214, 220))
    for b in boxes:
        x1, y1, x2, y2, lab = b[:5]; pos = b[5] if len(b) > 5 else 'a'
        y1 += band; y2 += band
        g.rectangle([x1, y1, x2, y2], outline=RED, width=4)
        if lab:
            tw = g.textlength(lab, font=FL)
            if pos == 'r': tx, ty = x2 + 8, (y1 + y2) // 2 - 12
            elif pos == 'b': tx, ty = x1, y2 + 4
            elif pos == 'bl': tx, ty = x2 - tw - 12, y2 + 4
            elif pos == 'blo': tx, ty = x2 - tw - 12, y2 + 44
            else: tx, ty = x1, y1 - 26
            tx = max(4, min(tx, c.width - tw - 16))
            g.rectangle([tx, ty, tx + tw + 12, ty + 24], fill=RED); g.text((tx + 6, ty + 1), lab, font=FL, fill='white')
    c.save(os.path.join(OUT, out)); print(out, c.size)

# Daily Sales Report
make('TC-RPE-003_ui_3_daily_sales_22-12_full.png', 'TC-RPE-003', 'Daily Sales Report 22/12/2026: payment columns empty, COGS = Net Sales, Returns is a count',
     [(1447, 299, 1653, 591, '1. Payment Method empty and Payment Amount 0.00 on every row', 'blo'),
      (1387, 299, 1448, 591, ''), (1286, 299, 1387, 591, '2. COGS = Net Sales WO VAT on every row (also for services)', 'a'),
      (565, 585, 684, 632, '3. Returns = 2 (a count, not 90.00)', 'b'), (922, 585, 1043, 632, '4. Net Receipt 0.00', 'b')],
     'BUG1_1_daily_sales_report_22-12.png')
make('TC-RPE-003_db_R61_real_payments_cogs.png', 'TC-RPE-003', 'Database R61: what the report should show per document (methods, amount paid, real cost)',
     [(318, 601, 558, 866, 'Real payment methods and amounts', 'r'), (559, 601, 662, 866, 'Real COGS: only products (55 + 30 + 55 = 140.00)', 'r')],
     'BUG1_2_db_real_payments_cogs.png')
# End of Day report
make('TC-RPE-011_ui_3_from_13-11_closed_day.png', 'TC-RPE-011', 'End of Day report, day 13/11/2026 (closed): Expected 521.50 and Difference -115.00 are wrong',
     [(633, 651, 1145, 711, 'Expected 521.50 / Actual 406.50 / Difference -115.00'), (690, 494, 840, 520, 'Open At 07:58:01 (real 7:58 PM)', 'b')],
     'BUG2_1_end_of_day_13-11_closed_day.png')
make('TC-CD-025_ui_6_z_report.png', 'TC-RPE-011', 'Z report when the day 13/11 was closed: opened 7:58 PM, closed 22/12 1:26 AM by m.alshellah',
     [(470, 207, 1186, 303, 'Opened 7:58 PM / Closed 12/22/2026 1:26 AM')], 'BUG2_2_z_report_13-11.png')
make('TC-RPE-011_db_R53_working_days.png', 'TC-RPE-011', 'Database R53: day 13/11 system cash = counted cash = 406.50 (difference 0); day 22/11 not closed',
     [(52, 637, 656, 657, 'Counted 406.50', 'r'), (52, 713, 656, 733, 'System (expected) 406.50', 'r'), (52, 656, 656, 676, 'Day 22/11: CloseDate = OpenDate', 'r'), (52, 808, 656, 828, 'Day 22/11: IsClosed false', 'r')],
     'BUG2_3_db_working_days.png')
make('TC-RPE-011_ui_2_default_range.png', 'TC-RPE-011', 'End of Day report, day 22/11/2026 (NOT closed) is shown as closed',
     [(860, 455, 1290, 521, 'Closing At = Open At, Status Submitted, Closed By m.alshellah'), (633, 651, 1145, 711, 'Actual 0.00, Difference -845.00')],
     'BUG2_4_end_of_day_22-11_open_day.png')
make('TC-RPE-011_db_R62_day_13-11_cash.png', 'TC-RPE-011', 'Database R62: day 13/11 received Cash 400.00 + Credit Card 442.50 = 842.50 (3 invoices); the report shows Cash In 515.00',
     [(52, 618, 350, 638, 'Cash received 400.00', 'r'), (52, 637, 350, 657, 'Credit Card 442.50 (not cash)', 'r'), (52, 809, 214, 829, '3 invoices = 842.50', 'r')],
     'BUG2_5_db_day_13-11_cash.png')
make('TC-RPE-011_db_R63_drawer.png', 'TC-RPE-011', 'Database R63: no Cash In / Cash Out movement on day 13/11, only the close record of 22/12 01:26',
     [(52, 796, 371, 891, 'Only one drawer row: the close (no Cash In 515.00)', 'r')], 'BUG2_6_db_no_cash_in.png')
