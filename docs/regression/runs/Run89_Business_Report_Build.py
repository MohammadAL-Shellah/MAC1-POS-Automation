# Business report of Release Regression Run 89 (Smoke, MAC1 build 1.2.606): a formal, readable report for the
# business that explains what was tested, how it was tested, what was found and what is decided next.
# Output: docs/regression/runs/Run89_Business_Report.pdf (printed with Edge headless).
import base64, csv, html, os, subprocess, tempfile, time

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..', '..'))
RUNS = os.path.join(ROOT, 'docs', 'regression', 'runs')
SHOTS = os.path.join(ROOT, 'QA-Database-Reference', 'Screenshots', 'Regression-Run89-1.2.606')
OUT_HTML = os.path.join(RUNS, 'Run89_Business_Report.html')
OUT_PDF = os.path.join(RUNS, 'Run89_Business_Report.pdf')
e = html.escape
res = {r['Case']: r for r in csv.DictReader(open(os.path.join(RUNS, 'Run89_results.tsv'), encoding='utf-8'), delimiter='\t')}

def img(name):
    with open(os.path.join(SHOTS, name), 'rb') as f:
        return 'data:image/png;base64,' + base64.b64encode(f.read()).decode()

# Plain-language description of every case: (code, what the business gets, what we checked, result note)
AREAS = [
  ('Sign-in, business day and data sync', [
    ('REG-APP-001', 'Staff can sign in and reach the company', 'Signed in with a QA user and opened QA - Company, branch Alshellah.', 'Works as expected.'),
    ('REG-APP-002', 'A cashier can open the business day with an opening cash balance', 'The day had already been opened at 09:27 with 500.00, before the test started.', 'Could not be repeated: a new day needs the current day closed, and closing needs the administrator PIN.'),
    ('REG-APP-003', 'Changes made in the Portal reach the POS', 'Created a customer and vehicle in the Portal, ran Sync in the POS.', 'Sync completed and the new vehicle appeared in the POS.'),
  ]),
  ('Work Order: vehicle, services, parts and prices', [
    ('TC-WO-001', 'A work order can be opened for a known vehicle', 'Opened a work order for vehicle 5281DRB, recorded the mileage, assigned a bay.', 'Works as expected.'),
    ('TC-WO-010', 'A service can be added to the work order', 'Added Car Wash.', 'Added once, quantity 1.'),
    ('TC-WO-020', 'Prices come from the branch price list', 'Compared the prices shown with the branch price list.', 'Car Wash 100.00 and Tire 500.00, as set.'),
    ('TC-WO-031', 'Totals and VAT are calculated correctly', 'Service plus part: checked total, amount before VAT and VAT 15%.', '600.00 = 521.74 + 78.26 VAT, same in the database.'),
    ('TC-VIS-014', 'Recommended parts for the vehicle can be added from Vehicle Advisory', 'Opened Vehicle Advisory for 1111BBB and added the compatible battery.', 'Added once at 97.75.'),
  ]),
  ('Payment and invoice', [
    ('TC-WO-040', 'The customer can pay in cash', 'Paid the full 600.00 in cash.', 'Paid in full, nothing left to pay.'),
    ('TC-PM-011', 'The customer can pay with Tabby and the details are kept', 'Paid 50.00 with Tabby and filled all Tabby fields.', 'Payment and all seven details saved correctly.'),
    ('TC-WO-050', 'Every paid work order produces a tax invoice with its own number', 'Checked the invoice number and its link to the work order.', 'Invoice INV - TO_11000359 created and linked.'),
    ('TC-WO-053', 'The printed invoice shows correct lines and totals', 'Printed the invoice (to PDF, the receipt printer was not connected) and read every line.', 'Correct lines and totals. One display question on the Price column (see section 6).'),
    ('TC-WO-054', 'The invoice carries a valid ZATCA QR code', 'Read the QR code and decoded its content.', 'Seller, VAT number, date, total 600.00 and VAT 78.26 are correct.'),
    ('TC-SOC-036', 'Documents print on the printer set up for them', 'Printed the invoice with the configured receipt printer.', 'The receipt printer was not connected; the PDF fallback worked.'),
  ]),
  ('Service reminder stickers', [
    ('TC-SST-013', 'A service reminder sticker can be printed for the customer', 'Vehicle at 120,000 km with an oil change; printed the sticker.', 'Next service 125,000 km and 21/06/2027 are correct, but the sticker shows no current mileage and no service name.'),
    ('TC-SST-038', 'The sticker prints by itself after the invoice', 'Paid a work order with an oil change and watched for the sticker.', 'Not printed; the sticker printer was not connected, so this cannot be judged.'),
  ]),
  ('Returns and stock', [
    ('TC-WO-065', 'An invoice can be returned and the money refunded', 'Sold a 25.00 service in cash and returned the full invoice.', 'Credit note RTN - TO_11000036, 25.00 refunded in cash.'),
    ('TC-WO-070', 'Selling a part reduces the stock', 'Sold one tire and checked the stock of its store.', 'Stock went from 2 to 1, stock value down by its cost 55.00.'),
  ]),
  ('POS Dashboard figures', [
    ('TC-POS-005', 'Daily sales show sales minus returns', 'Compared the Daily Sales card with the day\'s documents.', '650.00 = 675.00 sales - 25.00 return.'),
    ('TC-POS-022', 'The cash drawer figure is right', 'Checked opening cash, cash sales and cash refunds.', '500.00 opening, 625.00 cash sales, 25.00 refunds; expected cash up by 600.00.'),
    ('TC-POS-031', 'Gross profit is sales less cost of goods', 'Compared gross profit with net sales and the tire cost.', '510.22 = 565.22 - 55.00.'),
  ]),
  ('Portal and integration', [
    ('TC-WO-080', 'Paid work orders and invoices appear in the Portal', 'Searched the work order and invoice in the Portal.', 'Both found as Submitted with the same amounts.'),
    ('REG-PRT-001', 'The Portal opens and its lists load', 'Signed in and opened the item list.', 'No errors, the list loads.'),
    ('REG-PRT-002', 'The invoice report in the Portal matches the POS invoice', 'Opened the invoice report from the Portal.', 'Same layout, lines and totals as the POS print.'),
    ('REG-INT-001', 'A customer and vehicle created in the Portal can be served in the POS', 'Created QA_REG89 Customer with vehicle 8989RGB, synced, opened a work order.', 'The vehicle was found and shows its customer.'),
  ]),
]
COL = {'Passed': ('#e7f5ec', '#17703a'), 'Failed': ('#fdecea', '#b42318'), 'Blocked': ('#fff4e0', '#a15c07')}
def badge(o):
    bg, fg = COL[o]; return f'<span class="b" style="background:{bg};color:{fg};border-color:{fg}">{e(o)}</span>'
all_cases = [c for _, cs in AREAS for c in cs]
cnt = {k: sum(1 for c in all_cases if res[c[0]]['Outcome'] == k) for k in COL}


GOOD, WARN, CRIT = '#0aac23', '#fbb315', '#dc3c3d'      # status palette (always with icon + label)
SCREEN, DBC = '#257de0', '#f47230'                      # categorical slots 1 and 2 (validated, labels on every bar)
INK, INK2, GRID = '#191919', '#666666', '#e6e9ee'
STAT = {'Passed': (GOOD, '\u2714'), 'Failed': (CRIT, '\u2716'), 'Blocked': (WARN, '!')}

def donut(vals):
    # vals: list of (label, n, color); 2px surface gap between segments
    import math
    tot = sum(v for _, v, _ in vals); cx, cy, r, w = 90, 90, 70, 22; a0 = -math.pi / 2; out = []
    for lab, v, col in vals:
        a1 = a0 + 2 * math.pi * v / tot; gap = 0.02
        s0, s1 = a0 + gap, a1 - gap
        large = 1 if (s1 - s0) > math.pi else 0
        x0, y0 = cx + r * math.cos(s0), cy + r * math.sin(s0); x1, y1 = cx + r * math.cos(s1), cy + r * math.sin(s1)
        out.append(f'<path d="M{x0:.1f},{y0:.1f} A{r},{r} 0 {large} 1 {x1:.1f},{y1:.1f}" stroke="{col}" stroke-width="{w}" fill="none"/>')
        a0 = a1
    pct = round(100 * vals[0][1] / tot)
    out.append(f'<text x="{cx}" y="{cy-2}" text-anchor="middle" font-size="26" font-weight="700" fill="{INK}">{pct}%</text>')
    out.append(f'<text x="{cx}" y="{cy+16}" text-anchor="middle" font-size="10" fill="{INK2}">passed</text>')
    leg = ''.join(f'<div class="lg"><span class="sw" style="background:{c}"></span>{STAT[l][1]} {e(l)} <b>{v}</b></div>' for l, v, c in vals)
    return f'<div style="display:flex;align-items:center;gap:14px"><svg width="180" height="180" viewBox="0 0 180 180">{"".join(out)}</svg><div>{leg}</div></div>'

SHORT = {AREAS[0][0]: 'Sign-in, day, sync', AREAS[1][0]: 'Work Order', AREAS[2][0]: 'Payment, invoice', AREAS[3][0]: 'Reminder stickers', AREAS[4][0]: 'Returns, stock', AREAS[5][0]: 'Dashboard figures', AREAS[6][0]: 'Portal, integration'}
def area_bars():
    # one horizontal stacked bar per business area, value labels inside, 2px gap between segments
    W, lw, bh, gap = 640, 150, 18, 12; rows = []; y = 8
    mx = max(len(cs) for _, cs in AREAS)
    unit = (W - lw - 40) / mx
    for a, cs in AREAS:
        o = [res[c[0]]['Outcome'] for c in cs]; x = lw
        rows.append(f'<text x="{lw-8}" y="{y+13}" text-anchor="end" font-size="10.5" fill="{INK}">{e(SHORT[a])}</text>')
        for k in ('Passed', 'Failed', 'Blocked'):
            n = o.count(k)
            if not n: continue
            wpx = n * unit - 2
            rows.append(f'<rect x="{x:.1f}" y="{y}" width="{wpx:.1f}" height="{bh}" rx="4" fill="{STAT[k][0]}"/>')
            fg = '#0b0b0b' if k == 'Blocked' else '#ffffff'
            rows.append(f'<text x="{x + wpx/2:.1f}" y="{y+13}" text-anchor="middle" font-size="10" font-weight="700" fill="{fg}">{STAT[k][1]} {n}</text>')
            x += n * unit
        rows.append(f'<text x="{x+6:.1f}" y="{y+13}" font-size="10" fill="{INK2}">{len(cs)} cases</text>')
        y += bh + gap
    return f'<svg width="{W}" height="{y}" viewBox="0 0 {W} {y}">{"".join(rows)}</svg>'

def money_bars():
    # screen value vs database value per Executive Summary measure (one axis, same unit SAR)
    m = [('Daily sales', 650.00, 650.00), ('Net sales', 565.22, 565.22), ('Gross profit', 510.22, 510.22), ('Output VAT', 84.78, 84.78), ('Cash received', 625.00, 625.00)]
    W, H0, top, base = 640, 210, 20, 170; n = len(m); gw = (W - 60) / n; bw = 26; mx = 700
    o = [f'<line x1="40" y1="{base}" x2="{W-10}" y2="{base}" stroke="{INK2}" stroke-width="1"/>']
    for v in (0, 200, 400, 600):
        yy = base - (base - top) * v / mx
        o.append(f'<line x1="40" y1="{yy:.1f}" x2="{W-10}" y2="{yy:.1f}" stroke="{GRID}" stroke-width="1"/><text x="34" y="{yy+3:.1f}" text-anchor="end" font-size="9" fill="{INK2}">{v}</text>')
    for i, (lab, sv, dv) in enumerate(m):
        gx = 50 + i * gw + gw / 2
        for j, (val, col) in enumerate(((sv, SCREEN), (dv, DBC))):
            h = (base - top) * val / mx; x = gx - bw - 1 + j * (bw + 2)
            o.append(f'<path d="M{x:.1f},{base} V{base-h+4:.1f} Q{x:.1f},{base-h:.1f} {x+4:.1f},{base-h:.1f} H{x+bw-4:.1f} Q{x+bw:.1f},{base-h:.1f} {x+bw:.1f},{base-h+4:.1f} V{base}Z" fill="{col}"/>')
            o.append(f'<text x="{x+bw/2:.1f}" y="{base-h-4:.1f}" text-anchor="middle" font-size="8.5" fill="{INK}">{val:,.2f}</text>')
        o.append(f'<text x="{gx:.1f}" y="{base+14}" text-anchor="middle" font-size="10" fill="{INK}">{e(lab)}</text>')
        o.append(f'<text x="{gx:.1f}" y="{base+27}" text-anchor="middle" font-size="9.5" font-weight="700" fill="#17703a">\u2714 match</text>')
    leg = f'<div class="lg" style="display:inline-flex;margin-right:14px"><span class="sw" style="background:{SCREEN}"></span>POS dashboard (screen)</div><div class="lg" style="display:inline-flex"><span class="sw" style="background:{DBC}"></span>Database (recalculated)</div>'
    return f'<div>{leg}</div><svg width="{W}" height="{H0}" viewBox="0 0 {W} {H0}">{"".join(o)}</svg>'

css = """
@page{size:A4;margin:16mm 15mm 18mm 15mm;
  @bottom-left{content:"MAC1 POS 1.2.606, Release Test Report, Run 89";font-size:8.5px;color:#7a8794;font-family:'Segoe UI',Arial}
  @bottom-right{content:"Page " counter(page) " of " counter(pages);font-size:8.5px;color:#7a8794;font-family:'Segoe UI',Arial}}
@page:first{margin:0; @bottom-left{content:none} @bottom-right{content:none}}
body{font-family:'Segoe UI',Arial,sans-serif;color:#1d2733;font-size:11px;line-height:1.45;margin:0}
.cover{height:297mm;page-break-after:always;display:flex;flex-direction:column}
.cover .band{background:#14324f;color:#fff;padding:60mm 18mm 18mm}
.cover .k{font-size:11px;letter-spacing:.14em;text-transform:uppercase;color:#b9cde0}
.cover h1{font-size:34px;margin:8px 0 6px;color:#fff} .cover .s{font-size:16px;color:#dce7f2}
.cover .body{padding:14mm 18mm;flex:1} .cover table{width:100%} .cover td{border:none;border-bottom:1px solid #d5dde5;padding:8px 4px;font-size:12px}
.cover .verdict{margin-top:14mm;border:2px solid #a15c07;border-radius:8px;padding:12px 16px;background:#fff8ec}
.cover .verdict b{font-size:16px;color:#7a4504}
.cover .foot{padding:0 18mm 12mm;color:#7a8794;font-size:9.5px}
h2{font-size:16px;color:#14324f;border-bottom:2px solid #14324f;padding-bottom:4px;margin:20px 0 10px}
h3{font-size:12.5px;color:#14324f;margin:14px 0 6px}
p{margin:4px 0 8px} table{border-collapse:collapse;width:100%;margin:6px 0 12px}
th,td{border:1px solid #d5dde5;padding:6px 8px;text-align:left;vertical-align:top} th{background:#eef3f8;color:#14324f}
.b{display:inline-block;padding:1px 8px;border:1px solid;border-radius:10px;font-weight:600;font-size:10px;white-space:nowrap}
.tiles{display:grid;grid-template-columns:repeat(4,1fr);gap:8px;margin:8px 0 12px}
.tile{border:1px solid #d5dde5;border-radius:8px;padding:9px 10px} .tile .v{font-size:22px;font-weight:700;color:#14324f;line-height:1.1}
.tile .l{font-size:9.5px;color:#4a5b6c;margin-top:2px}
.panel{border:1px solid #d5dde5;border-radius:8px;padding:10px 12px;margin:8px 0;page-break-inside:avoid}
.panel h4{margin:0 0 6px;font-size:11.5px;color:#14324f} .row2{display:grid;grid-template-columns:1fr 1.25fr;gap:8px}
.lg{display:flex;align-items:center;gap:6px;font-size:10.5px;margin:4px 0} .sw{display:inline-block;width:11px;height:11px;border-radius:3px}
.rd td{padding:5px 8px} .ic{font-weight:700;font-size:12px}
.note{background:#f4f7fa;border-left:4px solid #14324f;padding:8px 10px;margin:8px 0}
.dec{background:#fff4e0;border-left:4px solid #a15c07;padding:10px 12px;margin:8px 0}
.fig{page-break-inside:avoid;margin:10px 0 16px} .fig img{max-width:100%;max-height:150mm;border:1px solid #d5dde5;display:block;margin:auto}
.cap{font-size:10px;color:#4a5b6c;margin-top:4px} .pb{page-break-before:always} tr{page-break-inside:avoid}
.small{font-size:10px;color:#4a5b6c}
"""
H = [f'<!doctype html><html><head><meta charset="utf-8"><title>Release Test Report</title><style>{css}</style></head><body>']

# Cover
H.append('<div class="cover"><div class="band"><div class="k">Quality Assurance &middot; Release Test Report</div><h1>MAC1 POS Release 1.2.606</h1>'
         '<div class="s">Smoke regression test before release &middot; 21 December 2026</div></div><div class="body"><table>'
         '<tr><td style="width:34%;color:#4a5b6c">Application</td><td>MAC1 POS 1.2.606 (build 946), Portal 2026.12.21.2</td></tr>'
         '<tr><td style="color:#4a5b6c">Environment</td><td>QA environment, company QA - Company, branch Alshellah</td></tr>'
         '<tr><td style="color:#4a5b6c">Test level</td><td>Smoke, the release gate: 25 test cases</td></tr>'
         '<tr><td style="color:#4a5b6c">Test record</td><td>Azure DevOps Test Plan 2115, Test Run 89</td></tr>'
         '<tr><td style="color:#4a5b6c">Prepared by</td><td>Mohammad Alshellah, Quality Assurance</td></tr>'
         f'<tr><td style="color:#4a5b6c">Result</td><td><b>{cnt["Passed"]} passed &middot; {cnt["Failed"]} failed &middot; {cnt["Blocked"]} blocked</b></td></tr>'
         '</table><div class="verdict"><b>QA recommendation: conditional release</b><br>All selling, payment, invoice, return, stock and reporting flows passed and match the database. '
         'One defect in the service reminder sticker needs a business decision (section 8).</div></div>'
         '<div class="foot">Internal document. Figures come from the QA environment, not from live branches.</div></div>')

# Dashboard
o_all = [res[c[0]]['Outcome'] for c in all_cases]
H.append('<h2>Release dashboard</h2>')
tiles = [('25', 'test cases run'), (f'{round(100*cnt["Passed"]/25)}%', 'pass rate (21 of 25)'), ('1', 'defect found (Medium)'), ('3', 'blocked by devices or access'),
         ('7 of 7', 'business areas covered'), ('6', 'database checks, all matched'), ('0.00', 'money difference screen vs DB (SAR)'), ('81', 'evidence screenshots kept')]
H.append('<div class="tiles">' + ''.join(f'<div class="tile"><div class="v">{v}</div><div class="l">{e(l)}</div></div>' for v, l in tiles) + '</div>')
H.append('<div class="row2"><div class="panel"><h4>Results of the 25 test cases</h4>' + donut([('Passed', cnt['Passed'], GOOD), ('Failed', cnt['Failed'], CRIT), ('Blocked', cnt['Blocked'], WARN)]) + '</div>')
H.append('<div class="panel"><h4>Release readiness by business area</h4><table class="rd"><tr><th>Area</th><th style="width:30%">Status</th></tr>')
for a, cs in AREAS:
    o = [res[c[0]]['Outcome'] for c in cs]
    if 'Failed' in o: st, col, txt = '\u2716', CRIT, 'Defect'
    elif 'Blocked' in o: st, col, txt = '!', '#a15c07', 'Partly verified'
    else: st, col, txt = '\u2714', '#17703a', 'Ready'
    H.append(f'<tr><td>{e(SHORT[a])}</td><td style="white-space:nowrap"><span class="ic" style="color:{col}">{st}</span> {txt}</td></tr>')
H.append('</table></div></div>')
H.append('<div class="panel"><h4>Test results by business area (number of cases)</h4>' + area_bars() +
         f'<div class="lg" style="display:inline-flex;margin-right:12px"><span class="sw" style="background:{GOOD}"></span>\u2714 Passed</div>'
         f'<div class="lg" style="display:inline-flex;margin-right:12px"><span class="sw" style="background:{CRIT}"></span>\u2716 Failed</div>'
         f'<div class="lg" style="display:inline-flex"><span class="sw" style="background:{WARN}"></span>! Blocked</div></div>')
H.append('<div class="panel"><h4>Dashboard figures: screen compared with the database, SAR, documents of this test</h4>' + money_bars() +
         '<div class="small">Each pair is the value shown on the POS dashboard and the same value recalculated from the database after the test documents (3 invoices and 1 return). Every pair is equal.</div></div>')
H.append('<div class="row2"><div class="panel"><h4>Findings</h4><table class="rd"><tr><th>Finding</th><th style="width:24%">Severity</th></tr>'
         f'<tr><td>Reminder sticker: no current mileage, no service name</td><td style="white-space:nowrap"><span class="ic" style="color:{CRIT}">\u2716</span> Medium</td></tr>'
         '<tr><td>Invoice unit price shown without decimals</td><td style="white-space:nowrap"><span class="ic" style="color:#a15c07">?</span> Question</td></tr>'
         '<tr><td>Money, VAT, stock and profit figures</td><td style="white-space:nowrap"><span class="ic" style="color:#17703a">\u2714</span> No issue</td></tr></table></div>'
         '<div class="panel"><h4>To finish the blocked checks</h4><table class="rd"><tr><th>Needed</th><th>Unblocks</th><th style="width:22%">Owner</th></tr>'
         '<tr><td>Connect receipt and sticker printer POS-80C</td><td>Printing on the set printer; automatic sticker</td><td>Operations</td></tr>'
         '<tr><td>Administrator PIN to close the day</td><td>Opening a new business day</td><td>Admin</td></tr></table></div></div>')
H.append('<div class="panel"><h4>How each test case was verified</h4><table class="rd"><tr><th>Check</th><th style="width:16%">Cases</th><th>Meaning</th></tr>'
         '<tr><td>Screen against the expected result</td><td>25 of 25</td><td>Every case was done in the real POS or Portal and compared with its written expected result.</td></tr>'
         '<tr><td>Database against the screen</td><td>12 of 25</td><td>Every case that creates or changes money, stock or a work order line (read-only queries R24 to R29); Portal cases were checked in the Portal screens.</td></tr>'
         '<tr><td>Printed output read and decoded</td><td>4 of 25</td><td>Invoice lines, ZATCA QR content, Portal invoice report, sticker.</td></tr>'
         '<tr><td>Dashboard recalculated by hand</td><td>after each document</td><td>Sales, net, VAT, gross profit, inventory value and cash, before and after.</td></tr></table></div>')

# 1 Executive summary
H.append('<h2 class="pb">1. Executive summary</h2>')
H.append('<p>The main business flows of the release work correctly: opening a work order, pricing, VAT, cash and Tabby payment, the tax invoice with its ZATCA QR code, returns and refunds, stock movement, the dashboard figures and the link between the Portal and the POS. Every amount shown on screen was checked against the database and matched to the last halala.</p>')
H.append('<p>One problem was found: the <b>service reminder sticker</b> prints the next service mileage and date correctly but leaves out the current mileage and the service name. Three checks could not be completed because the receipt and sticker printer was not connected and closing the day needs the administrator PIN.</p>')
H.append('<table><tr><th style="width:26%">Question</th><th>Answer</th></tr>'
         '<tr><td>Can branches sell and invoice?</td><td><span class="ic" style="color:#17703a">\u2714</span> Yes. Work orders, prices, VAT, cash and Tabby payments and tax invoices with QR all passed.</td></tr>'
         '<tr><td>Are the money figures right?</td><td><span class="ic" style="color:#17703a">\u2714</span> Yes. Dashboard, cash drawer and database agree with no difference.</td></tr>'
         '<tr><td>Is stock correct?</td><td><span class="ic" style="color:#17703a">\u2714</span> Yes. Stock and stock value move by the exact quantity and cost.</td></tr>'
         '<tr><td>Does the back office see the data?</td><td><span class="ic" style="color:#17703a">\u2714</span> Yes. Portal and POS exchange customers, vehicles, work orders and invoices.</td></tr>'
         '<tr><td>Anything wrong?</td><td><span class="ic" style="color:#b42318">\u2716</span> The service reminder sticker is missing two fields (Medium).</td></tr>'
         '<tr><td>Anything not proven?</td><td><span class="ic" style="color:#a15c07">!</span> Printing on the receipt printer, the automatic sticker and opening a new day.</td></tr></table>')
H.append('<div class="dec"><b>Decision needed from the business:</b> release now and fix the sticker in the next build, or hold the release until the sticker is fixed. QA\'s rule for the release gate is that any failed Smoke case stops the release unless the business accepts it.</div>')

# 2 Scope
H.append('<h2>2. Scope of the test</h2><p>The Smoke level is the release gate: the shortest set of tests that proves the business can trade with the new build. It covers the flows a branch uses every day.</p>')
H.append('<table><tr><th style="width:32%">Business area</th><th>Cases</th><th>What it protects</th></tr>')
prot = ['Staff can work and the POS receives Portal changes', 'Correct work order, prices and VAT', 'Customer pays and receives a valid tax invoice',
        'Customer reminder for the next service', 'Refunds and correct stock', 'Figures managers rely on', 'Back office sees what the branch did']
for (a, cs), p in zip(AREAS, prot):
    H.append(f'<tr><td>{e(a)}</td><td>{len(cs)}</td><td>{e(p)}</td></tr>')
H.append('</table><p class="small">Not in this run: the longer Core and Full levels (76 more cases, run on request for major releases), real paper print quality, phone scanning of the QR code, and other terminals or users.</p>')

# 3 Approach
H.append('<h2 class="pb">3. How the test was done</h2>')
H.append('<h3>3.1 Test method</h3><table><tr><th style="width:4%">No</th><th style="width:26%">Step</th><th>What QA did</th></tr>')
for i, (s, d) in enumerate([
    ('Prepare', 'Read the build number from the About screen, synced the QA records with Azure DevOps, created Test Run 89 from the release test plan, and took a baseline picture of the dashboard.'),
    ('Execute in business order', 'Ran the cases in the order a branch works: sign in, open the day, work order, payment, invoice, sticker, return, stock, dashboard, Portal.'),
    ('Real application', 'Every case was done by hand in the real POS application and Portal, the same screens a cashier uses. No simulated data.'),
    ('Check the screen', 'Compared what the screen shows with the expected result written in the test case.'),
    ('Check the database', 'For every money or stock movement, ran a read-only database query and compared the stored values with the screen (work order, invoice, payment, return, stock, day totals).'),
    ('Check the money', 'After each sale and return, recalculated the dashboard figures by hand: sales, net, VAT, gross profit, inventory value and cash.'),
    ('Keep evidence', 'Saved real screenshots of the screen and of the database result for every case, with the case number, date, build and environment on each picture.'),
    ('Report findings', 'Any difference becomes a bug draft for the QA lead to review; questions about intended behaviour go to the business.'),
], 1):
    H.append(f'<tr><td>{i}</td><td><b>{e(s)}</b></td><td>{e(d)}</td></tr>')
H.append('</table>')
H.append('<h3>3.2 How a result is decided</h3><table><tr><th style="width:18%">Result</th><th>Meaning</th></tr>'
         f'<tr><td>{badge("Passed")}</td><td>The screen, the expected result and the database all agree, and the evidence is saved.</td></tr>'
         f'<tr><td>{badge("Failed")}</td><td>A confirmed difference between what happened and what the requirement expects.</td></tr>'
         f'<tr><td>{badge("Blocked")}</td><td>The test could not be finished because something outside the application was missing (device, permission, data).</td></tr></table>')
H.append('<h3>3.3 Test environment and data</h3><table>'
         '<tr><th style="width:30%">Item</th><th>Value</th></tr>'
         '<tr><td>Application</td><td>MAC1 POS 1.2.606 build 946 (released 20 Dec 2026); Portal, API and database 2026.12.21.2</td></tr>'
         '<tr><td>Company and branch</td><td>QA - Company, branch Alshellah, terminal TO_11</td></tr>'
         '<tr><td>Business day</td><td>TO_11000057, opened 09:27 with 500.00 cash</td></tr>'
         '<tr><td>Test vehicles</td><td>5281DRB (KIA Sportage, QA vehicle), 1111BBB (vehicle advisory), 8989RGB (created for the test)</td></tr>'
         '<tr><td>Documents created</td><td>Work orders TO_11000508 to 510 (paid), invoices INV - TO_11000359 to 361, credit note RTN - TO_11000036; work orders 511, 512 and 514 were opened for checks and then voided</td></tr>'
         '<tr><td>Printers</td><td>Receipt and sticker printer POS-80C not connected during the test; Microsoft Print to PDF used instead</td></tr>'
         '</table>')

# 4 Results by area
H.append('<h2 class="pb">4. Results by business area</h2>')
H.append('<table><tr><th>Business area</th><th>Cases</th><th>Passed</th><th>Failed</th><th>Blocked</th></tr>')
for a, cs in AREAS:
    o = [res[c[0]]['Outcome'] for c in cs]
    H.append(f'<tr><td>{e(a)}</td><td>{len(cs)}</td><td>{o.count("Passed")}</td><td>{o.count("Failed")}</td><td>{o.count("Blocked")}</td></tr>')
H.append(f'<tr><th>Total</th><th>25</th><th>{cnt["Passed"]}</th><th>{cnt["Failed"]}</th><th>{cnt["Blocked"]}</th></tr></table>')
for a, cs in AREAS:
    H.append(f'<h3>{e(a)}</h3><table><tr><th style="width:12%">Case</th><th style="width:26%">Business need</th><th style="width:29%">What was checked</th><th>Outcome</th><th style="width:9%">Result</th></tr>')
    for code, need, chk, note in cs:
        H.append(f'<tr><td style="white-space:nowrap">{e(code)}</td><td>{e(need)}</td><td>{e(chk)}</td><td>{e(note)}</td><td>{badge(res[code]["Outcome"])}</td></tr>')
    H.append('</table>')

# 5 Money check
H.append('<h2 class="pb">5. Financial figures check</h2><p>After each document the dashboard Executive Summary was read before and after, and the change was compared with the document and with the database.</p>')
H.append('<table><tr><th>Document</th><th>Sales incl. VAT</th><th>Net sales</th><th>VAT</th><th>Gross profit</th><th>Inventory value</th><th>Check</th></tr>')
for d in [('Invoice 359: Car Wash and Tire, cash', '+600.00', '+521.74', '+78.26', '+466.74', '-55.00'),
          ('Invoice 360: Oil Change, Tabby', '+50.00', '+43.48', '+6.52', '+43.48', '0.00'),
          ('Invoice 361: Brake Check, cash', '+25.00', '+21.74', '+3.26', '+21.74', '0.00'),
          ('Credit note 36: refund of invoice 361', '-25.00', '-21.74', '-3.26', '-21.74', '0.00')]:
    H.append('<tr>' + ''.join(f'<td>{e(x)}</td>' for x in d) + '<td>' + badge('Passed') + '</td></tr>')
H.append('</table><div class="note">Cash drawer: opening 500.00, cash sales 625.00, cash refunds 25.00, all matching. Tabby is not counted as cash, as expected. The inventory value now drops by the exact cost of the part sold; in the previous release test (Run 84, build 1.2.554) it did not, so this is an improvement.</div>')
H.append('<p class="small">Other users made sales on the same branch during the test. The database totals for the whole day (all users) were compared too and match the dashboard exactly: sales 1,050.62, net 926.62, VAT 124.00, gross profit 871.62.</p>')

# 6 Findings
H.append('<h2>6. Findings</h2><table><tr><th style="width:4%">No</th><th style="width:30%">Finding</th><th>Business impact</th><th style="width:14%">Severity</th><th style="width:16%">Status</th></tr>')
H.append('<tr><td>1</td><td>The service reminder sticker shows no current mileage and no service name (case TC-SST-013)</td><td>The customer sees when the next service is due, but not which service and from what reading. Lower value of the reminder; no money or stock effect.</td><td>Medium</td><td>Bug draft for the QA lead; first check whether the sticker template in the Portal includes these fields</td></tr>')
H.append('<tr><td>2</td><td>On the printed invoice the Price column is rounded to whole riyals (87 and 435 instead of 86.96 and 434.78)</td><td>Totals and VAT are correct. Only the unit price display is rounded; may confuse a customer reading the line.</td><td>Low</td><td>Question to the business: is this intended?</td></tr>')
H.append('</table>')

# 7 Blocked
H.append('<h2>7. Checks not completed</h2><table><tr><th style="width:13%">Case</th><th>Reason</th><th style="width:34%">Needed to finish</th></tr>'
         '<tr><td>REG-APP-002</td><td>The business day was already open before the test, so opening a new day could not be repeated.</td><td>Administrator PIN to close the day, then open it again.</td></tr>'
         '<tr><td>TC-SOC-036</td><td>The receipt printer was not connected, so printing on the configured printer could not be proven.</td><td>Connect POS-80C and print one invoice.</td></tr>'
         '<tr><td>TC-SST-038</td><td>The sticker printer was not connected, so the automatic sticker after payment could not be judged.</td><td>Connect POS-80C and pay one work order with an oil change.</td></tr></table>')

# 8 Recommendation
H.append('<h2>8. Recommendation and next steps</h2>')
H.append('<p><b>QA recommendation: conditional release.</b> The build is safe for selling, payment, invoicing, returns, stock and reporting. The only failure is in the content of the service reminder sticker.</p>')
H.append('<table><tr><th style="width:4%">No</th><th>Action</th><th style="width:20%">Owner</th></tr>'
         '<tr><td>1</td><td>Decide: release with the sticker issue (fix in the next build), or hold the release.</td><td>Business</td></tr>'
         '<tr><td>2</td><td>Answer the question on the rounded unit price on the invoice.</td><td>Business</td></tr>'
         '<tr><td>3</td><td>Review and log the sticker bug; check the sticker template in the Portal.</td><td>QA lead, Development</td></tr>'
         '<tr><td>4</td><td>Connect the printer and provide the administrator PIN; QA repeats the three blocked checks.</td><td>Operations, QA</td></tr></table>')

# Appendix: key evidence
H.append('<h2 class="pb">Appendix A. Key evidence</h2><p class="small">Real screenshots taken during the test. The full set (one or more per case, with the database results) is attached to each test result in Azure DevOps Test Run 89.</p>')
for f, c in [
    ('TC-WO-031_ui_1_totals_service_product.png', 'Figure 1. Work order TO_11000508: Car Wash 100.00 and Tire 500.00 from the branch price list; total 600.00, before VAT 521.74, VAT 78.26.'),
    ('TC-WO-053_ui_pdf_page1.png', 'Figure 2. Printed tax invoice INV - TO_11000359 with lines, totals, cash payment and the ZATCA QR code.'),
    ('TC-PM-011_ui_2_tabby_fields_filled.png', 'Figure 3. Tabby payment of 50.00 with all customer and reference details.'),
    ('TC-SST-013_ui_5_sticker_screen.png', 'Figure 4. Sticker screen: next mileage 125,000 km (120,000 + 5,000) and next date 21 Jun 2027 are correct; the preview has no current mileage value.'),
    ('TC-SST-013_ui_sticker_pdf_page1.png', 'Figure 5. The printed sticker (finding 1): "Current mileage" has no value and the service name is missing.'),
    ('TC-WO-065_ui_5_return_completed.png', 'Figure 6. Full return of invoice INV - TO_11000361: credit note RTN - TO_11000036, 25.00 refunded in cash.'),
    ('TC-WO-070_ui_2_tire_stock_after.png', 'Figure 7. Stock after the sale: Tire in Mohammad Store Branch - 2 down from 2 to 1.'),
    ('TC-POS-005_ui_1_overview_after_return.png', 'Figure 8. Dashboard after the test documents: sales 650.00, net 565.22, gross profit 510.22, VAT 84.78.'),
    ('TC-POS-022_ui_1_cash_tab.png', 'Figure 9. Cash drawer: opening 500.00, cash sales 625.00, refunds 25.00.'),
    ('TC-POS-005_db_R29_day_totals.png', 'Figure 10. Database check of the day totals, payment methods and cost of goods (read-only query R29).'),
    ('TC-WO-080_ui_3_portal_invoice_detail.png', 'Figure 11. The same invoice in the Portal: Submitted, 521.74 + 78.26 = 600.00.'),
]:
    H.append(f'<div class="fig"><img src="{img(f)}"><div class="cap">{e(c)}</div></div>')

# Appendix: glossary
H.append('<h2>Appendix B. Terms used</h2><table><tr><th style="width:22%">Term</th><th>Meaning</th></tr>')
for t, m in [('Smoke test', 'The short release gate: the essential daily flows that must work before a release.'),
             ('Regression test', 'Re-testing existing features on a new build to make sure nothing that worked before is broken.'),
             ('Test case', 'One check with fixed steps and an expected result, kept in Azure DevOps (numbers such as TC-WO-001).'),
             ('Test run', 'One execution of a set of test cases on one build; this report is Test Run 89.'),
             ('Bug draft', 'A suspected defect prepared by QA with evidence, reviewed before it is logged for development.'),
             ('Work order (WO)', 'The job card of a vehicle in the workshop; paying it creates the tax invoice.'),
             ('Credit note', 'The document of a return; it reverses the invoice and refunds the customer.'),
             ('Executive Summary', 'The dashboard card with sales, net sales, gross profit, VAT and inventory value.')]:
    H.append(f'<tr><td>{e(t)}</td><td>{e(m)}</td></tr>')
H.append('</table></body></html>')

open(OUT_HTML, 'w', encoding='utf-8').write(''.join(H))
edge = r'C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe'
prof = os.path.join(tempfile.gettempdir(), 'run89_edge_profile')
if os.path.exists(OUT_PDF): os.remove(OUT_PDF)
subprocess.run([edge, '--headless=new', '--disable-gpu', f'--user-data-dir={prof}', '--no-pdf-header-footer', f'--print-to-pdf={OUT_PDF}', 'file:///' + OUT_HTML.replace('\\', '/')], timeout=300)
for _ in range(120):
    if os.path.exists(OUT_PDF) and os.path.getsize(OUT_PDF) > 0: break
    time.sleep(1)
time.sleep(2)
os.remove(OUT_HTML)
print('pdf', os.path.getsize(OUT_PDF))
