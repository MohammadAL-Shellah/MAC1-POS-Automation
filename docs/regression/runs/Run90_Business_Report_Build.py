# Business report of Release Regression Run 90 (Smoke + Core + Full, MAC1 build 1.2.606), in the agreed layout of
# the Run 89 report (Run89_Business_Report_Build.py): cover, release dashboard, executive summary, scope, method,
# results by business area, financial check, findings, checks not completed, recommendation, evidence, terms.
# Output: docs/regression/runs/Run90_Business_Report.pdf (printed with Edge headless).
import base64, csv, html, json, os, re, subprocess, tempfile, time, math

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..', '..'))
RUNS = os.path.join(ROOT, 'docs', 'regression', 'runs')
SHOTS = os.path.join(ROOT, 'QA-Database-Reference', 'Screenshots', 'Regression-Run90-1.2.606')
SHOTS89 = os.path.join(ROOT, 'QA-Database-Reference', 'Screenshots', 'Regression-Run89-1.2.606')
OUT_HTML = os.path.join(RUNS, 'Run90_Business_Report.html')
OUT_PDF = os.path.join(RUNS, 'Run90_Business_Report.pdf')
e = html.escape
allrows = list(csv.DictReader(open(os.path.join(RUNS, 'Run90_results.tsv'), encoding='utf-8'), delimiter='\t'))
rows = [r for r in allrows if r['Outcome'] != 'Not run']
PLAN_TOTAL = len(allrows); DEFERRED = PLAN_TOTAL - len(rows)
titles = {c['code']: re.sub(r'^\S+\s+\W\s+', '', c['title']) for c in json.load(open(os.path.join(ROOT, 'tools', 'regression-runner', 'app', 'data', 'cases.json'), encoding='utf-8'))['cases']}
levels = {c['code']: c['level'] for c in json.load(open(os.path.join(ROOT, 'tools', 'regression-runner', 'app', 'data', 'cases.json'), encoding='utf-8'))['cases']}

src = open(os.path.join(RUNS, 'Run89_Business_Report_Build.py'), encoding='utf-8').read()
css = src[src.index('css = """') + 9:src.index('"""', src.index('css = """') + 9)].replace('Run 89', 'Run 90')

def img(name):
    p = os.path.join(SHOTS, name) if os.path.exists(os.path.join(SHOTS, name)) else os.path.join(SHOTS89, name)
    return 'data:image/png;base64,' + base64.b64encode(open(p, 'rb').read()).decode()

ORDER = ['Passed', 'Failed', 'Inconclusive', 'Blocked']
LBL = {'Passed': 'Passed', 'Failed': 'Failed', 'Inconclusive': 'Inconclusive', 'Blocked': 'Blocked', 'Not run': 'Deferred'}
COL = {'Passed': ('#e7f5ec', '#17703a'), 'Failed': ('#fdecea', '#b42318'), 'Inconclusive': ('#eef2ff', '#3949ab'), 'Blocked': ('#fff4e0', '#a15c07'), 'Not run': ('#f1f3f5', '#55606b')}
GOOD, WARN, CRIT, LOOK, NONE = '#0aac23', '#fbb315', '#dc3c3d', '#5c6bc0', '#b8c0c8'
SCREEN, DBC = '#257de0', '#f47230'
INK, INK2, GRID = '#191919', '#666666', '#e6e9ee'
STAT = {'Passed': (GOOD, '\u2714'), 'Failed': (CRIT, '\u2716'), 'Inconclusive': (LOOK, '?'), 'Blocked': (WARN, '!'), 'Not run': (NONE, '\u2013')}
def badge(o):
    bg, fg = COL[o]; return f'<span class="b" style="background:{bg};color:{fg};border-color:{fg}">{e(LBL[o])}</span>'

AREAS = [
    ('Sign-in, business day, sync and settings', 'Sign-in, day, settings', r'^(REG-APP|TC-SGN|TC-MOB|TC-GDB|TC-CPR|TC-USR|TC-ABT|TC-WF|TC-MENU)', 'Staff can work and the POS receives Portal changes'),
    ('Work Order: vehicle, customer, bay, mileage, cart and prices', 'Work Order', r'^(TC-WO-0[0-3]|TC-WO-064|TC-VEH|TC-CUS|TC-BAY|TC-MIL|TC-VIS)', 'Correct work order, prices and VAT'),
    ('Items, item details and service packages', 'Items, packages', r'^(TC-IFP|TC-IFS|TC-ITD|TC-SPS|TC-SPD)', 'New items, prices and packages sold correctly'),
    ('Payment and invoice', 'Payment, invoice', r'^(TC-WO-04|TC-WO-05|TC-PM|TC-DRW|TC-CD)', 'Customer pays with any method and receives a valid tax invoice'),
    ('Work Order life cycle, returns and stock', 'Returns, stock', r'^(TC-WO-06|TC-WO-07|TC-OB)', 'Pending, voided and returned documents and correct stock'),
    ('Printing, sharing and service stickers', 'Printing, stickers', r'^(TC-SOC|TC-SST|TC-DSH)', 'Documents reach the customer; service reminders'),
    ('POS Dashboard figures and reports', 'Dashboard, reports', r'^(TC-POS|TC-RPE|TC-WOR|TC-VCL)', 'Figures and reports managers rely on'),
    ('Portal and integration', 'Portal, integration', r'^(REG-PRT|REG-INT|TC-WO-08)', 'Back office sees what the branch did'),
]
def area_of(code):
    for i, a in enumerate(AREAS):
        if re.match(a[2], code): return i
    return 0
by_area = [[] for _ in AREAS]
for r in rows: by_area[area_of(r['Case'])].append(r)
cnt = {k: sum(1 for r in rows if r['Outcome'] == k) for k in ORDER}; cnt['Not run'] = 0
total = len(rows); done = total - cnt['Not run']
lvl = {k: sum(1 for r in rows if levels.get(r['Case']) == k) for k in ('Smoke', 'Core', 'Full')}
lvlp = {k: sum(1 for r in allrows if levels.get(r['Case']) == k) for k in ('Smoke', 'Core', 'Full')}

def donut(vals):
    tot = sum(v for _, v, _ in vals); cx, cy, r, w = 90, 90, 70, 22; a0 = -math.pi / 2; out = []
    for lab, v, col in vals:
        if not v: continue
        a1 = a0 + 2 * math.pi * v / tot; s0, s1 = a0 + 0.02, a1 - 0.02; large = 1 if (s1 - s0) > math.pi else 0
        out.append(f'<path d="M{cx + r*math.cos(s0):.1f},{cy + r*math.sin(s0):.1f} A{r},{r} 0 {large} 1 {cx + r*math.cos(s1):.1f},{cy + r*math.sin(s1):.1f}" stroke="{col}" stroke-width="{w}" fill="none"/>')
        a0 = a1
    pct = round(100 * vals[0][1] / max(1, done))
    out.append(f'<text x="{cx}" y="{cy-2}" text-anchor="middle" font-size="26" font-weight="700" fill="{INK}">{pct}%</text>')
    out.append(f'<text x="{cx}" y="{cy+16}" text-anchor="middle" font-size="9.5" fill="{INK2}">pass rate</text>')
    leg = ''.join(f'<div class="lg"><span class="sw" style="background:{c}"></span>{STAT[l][1]} {e(LBL[l])} <b>{v}</b></div>' for l, v, c in vals)
    return f'<div style="display:flex;align-items:center;gap:14px"><svg width="180" height="180" viewBox="0 0 180 180">{"".join(out)}</svg><div>{leg}</div></div>'

def area_bars():
    W, lw, bh, gap = 640, 150, 18, 12; o = []; y = 8
    unit = (W - lw - 60) / max(len(x) for x in by_area)
    for (a, short, _, _), rs in zip(AREAS, by_area):
        x = lw; o.append(f'<text x="{lw-8}" y="{y+13}" text-anchor="end" font-size="10.5" fill="{INK}">{e(short)}</text>')
        for k in ORDER:
            n = sum(1 for r in rs if r['Outcome'] == k)
            if not n: continue
            wpx = n * unit - 2
            o.append(f'<rect x="{x:.1f}" y="{y}" width="{wpx:.1f}" height="{bh}" rx="4" fill="{STAT[k][0]}"/>')
            if wpx > 16:
                fg = '#0b0b0b' if k in ('Blocked', 'Not run') else '#ffffff'
                o.append(f'<text x="{x + wpx/2:.1f}" y="{y+13}" text-anchor="middle" font-size="9.5" font-weight="700" fill="{fg}">{STAT[k][1]} {n}</text>')
            x += n * unit
        o.append(f'<text x="{x+6:.1f}" y="{y+13}" font-size="10" fill="{INK2}">{len(rs)} cases</text>'); y += bh + gap
    return f'<svg width="{W}" height="{y}" viewBox="0 0 {W} {y}">{"".join(o)}</svg>'

def money_bars():
    m = [('Daily sales', 2051.03, 2051.03), ('Net sales', 1822.63, 1822.63), ('Output VAT', 228.40, 228.40), ('Refunds', 65.00, 65.00), ('Run 90 net cash', 702.66, 702.66)]
    W, H0, top, base = 640, 210, 20, 170; gw = (W - 60) / len(m); bw = 26; mx = 2300
    o = [f'<line x1="40" y1="{base}" x2="{W-10}" y2="{base}" stroke="{INK2}" stroke-width="1"/>']
    for v in (0, 500, 1000, 1500, 2000):
        yy = base - (base - top) * v / mx
        o.append(f'<line x1="40" y1="{yy:.1f}" x2="{W-10}" y2="{yy:.1f}" stroke="{GRID}"/><text x="34" y="{yy+3:.1f}" text-anchor="end" font-size="9" fill="{INK2}">{v}</text>')
    for i, (lab, sv, dv) in enumerate(m):
        gx = 50 + i * gw + gw / 2
        for j, (val, col) in enumerate(((sv, SCREEN), (dv, DBC))):
            h = (base - top) * val / mx; x = gx - bw - 1 + j * (bw + 2)
            o.append(f'<rect x="{x:.1f}" y="{base-h:.1f}" width="{bw}" height="{h:.1f}" rx="3" fill="{col}"/><text x="{x+bw/2:.1f}" y="{base-h-4:.1f}" text-anchor="middle" font-size="8" fill="{INK}">{val:,.2f}</text>')
        o.append(f'<text x="{gx:.1f}" y="{base+14}" text-anchor="middle" font-size="9.5" fill="{INK}">{e(lab)}</text><text x="{gx:.1f}" y="{base+27}" text-anchor="middle" font-size="9.5" font-weight="700" fill="#17703a">\u2714 match</text>')
    leg = f'<div class="lg" style="display:inline-flex;margin-right:14px"><span class="sw" style="background:{SCREEN}"></span>POS dashboard (screen)</div><div class="lg" style="display:inline-flex"><span class="sw" style="background:{DBC}"></span>Database (recalculated)</div>'
    return f'<div>{leg}</div><svg width="{W}" height="{H0}" viewBox="0 0 {W} {H0}">{"".join(o)}</svg>'

def split(c):
    c = re.sub(r'^Result of Regression Run 89[^:]*:\s*', 'Run 89 (same day, same build): ', c)
    m = re.match(r'(.{20,170}?[.:;])\s+(.*)', c)
    chk, note = (m.group(1), m.group(2)) if m else (c, '')
    if len(note) > 260: note = note[:257].rsplit(' ', 1)[0] + ' ...'
    return chk, note

H = [f'<!doctype html><html><head><meta charset="utf-8"><title>Release Test Report Run 90</title><style>{css}</style></head><body>']
H.append('<div class="cover"><div class="band"><div class="k">Quality Assurance &middot; Release Test Report</div><h1>MAC1 POS Release 1.2.606</h1>'
         '<div class="s">Release Regression Test Report &middot; Test Run 90 &middot; 21 December 2026</div></div><div class="body"><table>'
         '<tr><td style="width:34%;color:#4a5b6c">Document</td><td>QA-RTR-2026-090, version 1.0, issued 21 December 2026</td></tr>'
         '<tr><td style="color:#4a5b6c">Application</td><td>MAC1 POS 1.2.606 (build 946), Portal 2026.12.21.2</td></tr>'
         '<tr><td style="color:#4a5b6c">Environment</td><td>QA environment, company QA - Company, branch Alshellah</td></tr>'
         f'<tr><td style="color:#4a5b6c">Scope of this report</td><td>{len(rows)} executed test cases of the release plan (Smoke {lvl["Smoke"]}, Core {lvl["Core"]}, Full {lvl["Full"]}); {DEFERRED} cases are deferred to the continuation run</td></tr>'
         '<tr><td style="color:#4a5b6c">Test record</td><td>Azure DevOps Test Plan 2115, Test Run 90</td></tr>'
         '<tr><td style="color:#4a5b6c">Prepared by</td><td>Mohammad Alshellah, Quality Assurance</td></tr>'
         f'<tr><td style="color:#4a5b6c">Result</td><td><b>{cnt["Passed"]} passed &middot; {cnt["Failed"]} failed &middot; {cnt["Inconclusive"]} inconclusive &middot; {cnt["Blocked"]} blocked</b></td></tr>'
         '</table><div class="verdict"><b>QA recommendation: release not approved (No-Go)</b><br>The core sales, payment, invoicing, return and stock processes meet their requirements and reconcile with the database. '
         'Two high-severity defects must be resolved or formally accepted before release (section 8).</div></div>'
         '<div class="foot">Confidential, internal use. All figures originate from the QA environment and do not represent live branch data.</div></div>')
H.append('<h2>Document control</h2><table><tr><th style="width:30%">Item</th><th>Value</th></tr>'
         '<tr><td>Document number</td><td>QA-RTR-2026-090</td></tr><tr><td>Version</td><td>1.0</td></tr><tr><td>Status</td><td>Issued for decision</td></tr>'
         '<tr><td>Issue date</td><td>21 December 2026</td></tr><tr><td>Related records</td><td>Azure DevOps Test Plan 2115, Test Run 90; Test Run 89 (Smoke, same build and day); Release Regression Plan, Draft 12</td></tr>'
         f'<tr><td>Coverage</td><td>{len(rows)} of {PLAN_TOTAL} planned cases executed ({round(100*len(rows)/PLAN_TOTAL)}%); the remaining {DEFERRED} cases are scheduled for a continuation run on the same build</td></tr></table>'
         '<table><tr><th style="width:30%">Role</th><th>Name</th><th style="width:22%">Signature</th><th style="width:16%">Date</th></tr>'
         '<tr><td>Prepared by (QA)</td><td>Mohammad Alshellah</td><td></td><td>21/12/2026</td></tr>'
         '<tr><td>Reviewed by (QA Lead)</td><td></td><td></td><td></td></tr>'
         '<tr><td>Approved by (Product Owner)</td><td></td><td></td><td></td></tr></table>')
H.append('<h2>Release dashboard</h2>')
tiles = [(str(total), 'cases executed'), (str(PLAN_TOTAL), 'cases in the release plan'), (f'{round(100*cnt["Passed"]/done)}%', f'pass rate of cases done ({cnt["Passed"]} of {done})'), ('2', 'new defects (High)'),
         (f'{cnt["Inconclusive"]}', 'inconclusive (pending answer)'), ('10', 'database checks S1 to S10, all run'), ('0.00', 'money difference screen vs DB (SAR)'), (str(cnt['Blocked']), 'blocked by environment')]
H.append('<div class="tiles">' + ''.join(f'<div class="tile"><div class="v">{v}</div><div class="l">{e(l)}</div></div>' for v, l in tiles) + '</div>')
H.append(f'<div class="row2"><div class="panel"><h4>Results of the {total} executed test cases</h4>' + donut([(k, cnt[k], STAT[k][0]) for k in ORDER]) + '</div>')
H.append('<div class="panel"><h4>Release readiness by business area</h4><table class="rd"><tr><th>Area</th><th style="width:34%">Status</th></tr>')
for (a, short, _, _), rs in zip(AREAS, by_area):
    o = [r['Outcome'] for r in rs]
    if 'Failed' in o: st, col, txt = '\u2716', CRIT, 'Defect'
    elif o.count('Not run') + o.count('Blocked') == len(o): st, col, txt = '\u2013', '#55606b', 'Not tested'
    elif any(x in o for x in ('Inconclusive', 'Blocked', 'Not run')): st, col, txt = '!', '#a15c07', 'Partly verified'
    else: st, col, txt = '\u2714', '#17703a', 'Ready'
    H.append(f'<tr><td>{e(short)}</td><td style="white-space:nowrap"><span class="ic" style="color:{col}">{st}</span> {txt}</td></tr>')
H.append('</table></div></div>')
H.append('<div class="panel"><h4>Test results by business area (number of cases)</h4>' + area_bars() + ''.join(
    f'<div class="lg" style="display:inline-flex;margin-right:12px"><span class="sw" style="background:{STAT[k][0]}"></span>{STAT[k][1]} {LBL[k]}</div>' for k in ORDER) + '</div>')
H.append('<div class="panel"><h4>Dashboard figures: screen compared with the database, SAR, whole day after the Run 90 documents</h4>' + money_bars() +
         '<div class="small">Each pair is the value shown on the POS dashboard and the same value recalculated from the database (queries S5 and S6). Every pair is equal. Run 90 net cash = cash of invoices 364 to 367 (500.30 + 102.36 + 40.00 + 100.00) minus the 40.00 cash refund. Checked after invoice 367; WO 520 (50.00 cash, invoice 368) came later.</div></div>')
H.append('<div class="row2"><div class="panel"><h4>Findings</h4><table class="rd"><tr><th>Finding</th><th style="width:26%">Severity</th></tr>'
         f'<tr><td>Full card number saved in the database (not masked)</td><td style="white-space:nowrap"><span class="ic" style="color:{CRIT}">\u2716</span> High</td></tr>'
         f'<tr><td>Daily Sales Report: payment columns empty or 0.00</td><td style="white-space:nowrap"><span class="ic" style="color:{CRIT}">\u2716</span> High</td></tr>'
         f'<tr><td>Reminder sticker: no current mileage, no service name (Run 89)</td><td style="white-space:nowrap"><span class="ic" style="color:{CRIT}">\u2716</span> Medium</td></tr>'
         '<tr><td>Totals rounded differently from the lines (0.01)</td><td style="white-space:nowrap"><span class="ic" style="color:#a15c07">?</span> Question</td></tr>'
         '<tr><td>Money, VAT, cash and stock quantities</td><td style="white-space:nowrap"><span class="ic" style="color:#17703a">\u2714</span> No issue</td></tr></table></div>'
         '<div class="panel"><h4>Prerequisites for the open cases</h4><table class="rd"><tr><th>Needed</th><th>Unblocks</th><th style="width:22%">Owner</th></tr>'
         '<tr><td>Connect printer POS-80C</td><td>Printers, stickers (TC-SOC, TC-SST)</td><td>Operations</td></tr>'
         '<tr><td>Portal session for QA</td><td>Portal and integration cases</td><td>QA</td></tr>'
         '<tr><td>OTP mobile, second user, sign-out</td><td>Sign-in, users, mobile rules</td><td>Admin</td></tr>'
         '<tr><td>Branch settings (mileage Mandatory, bay capacity 1/0, drawer)</td><td>Mileage, bays, drawer</td><td>Admin</td></tr>'
         f'<tr><td>Continuation run</td><td>{DEFERRED} deferred cases</td><td>QA</td></tr></table></div></div>')
H.append('<div class="panel"><h4>How each test case was verified</h4><table class="rd"><tr><th>Check</th><th style="width:16%">Cases</th><th>Meaning</th></tr>'
         f'<tr><td>Screen against the expected result</td><td>{done} of {total}</td><td>Every case done was run in the real POS by hand and compared with its written expected result.</td></tr>'
         '<tr><td>Database against the screen</td><td>every money, stock or master-data case</td><td>Read-only queries S1 to S10 in US-214-POS-Dashboard.sql, run in SSMS: work orders, invoices, payments and their details, returns, stock rows, items, company.</td></tr>'
         '<tr><td>Printed output read</td><td>5 invoices</td><td>Invoices printed to PDF and read line by line (lines, VAT, totals, QR).</td></tr>'
         '<tr><td>Dashboard recalculated by hand</td><td>after each document</td><td>Sales, net, VAT, gross profit, inventory value and cash, before and after.</td></tr></table></div>')

H.append('<h2 class="pb">1. Executive summary</h2>')
H.append('<p>The daily business flows of the release work: opening work orders (also a pending one from an earlier day), pricing, VAT, payment by Cash, Credit Card, Tabby and split payments, the tax invoice, void, return and refund, stock movement, new items and opening balances, the Vehicle Advisory, and the dashboard figures. The money figures on the dashboard matched the database to the last halala.</p>')
H.append(f'<p>Two new high-severity defects were identified: the <b>full credit card number is stored in the database</b> (it was stored masked on build 1.2.584), and the <b>Daily Sales Report</b> shows no payment method and zero payment amounts. {cnt["Blocked"]} cases were blocked by the environment (section 7). A further ' + str(DEFERRED) + ' planned cases are outside the scope of this report and are scheduled for the continuation run.</p>')
H.append('<table><tr><th style="width:26%">Question</th><th>Answer</th></tr>'
         '<tr><td>Can branches sell and invoice?</td><td><span class="ic" style="color:#17703a">\u2714</span> Yes. Work orders, prices, VAT, Cash, Credit Card, Tabby and split payments and tax invoices passed.</td></tr>'
         '<tr><td>Are the money figures right?</td><td><span class="ic" style="color:#17703a">\u2714</span> Yes for sales, net, VAT, refunds and cash. Gross profit depends on an open cost question.</td></tr>'
         '<tr><td>Is stock correct?</td><td><span class="ic" style="color:#17703a">\u2714</span> Quantities yes. Some products leave stock at cost 0.00 (open question on cost).</td></tr>'
         '<tr><td>Is customer data protected?</td><td><span class="ic" style="color:#b42318">\u2716</span> No. The full card number is stored (High).</td></tr>'
         '<tr><td>Are the reports right?</td><td><span class="ic" style="color:#b42318">\u2716</span> Inventory Balance and Work Order reports yes; Daily Sales Report no (High).</td></tr>'
         '<tr><td>What remains open?</td><td><span class="ic" style="color:#a15c07">!</span> Blocked cases (section 7) and the deferred cases of the continuation run: printers and stickers, Portal, sign-in and OTP, Close Day and Open Day, branch settings.</td></tr></table>')
H.append('<div class="dec"><b>Decision required:</b> the Product Owner is asked to withhold release approval until the card number is masked and the Daily Sales Report is corrected, or to record a formal risk acceptance for both defects. Under the release policy, a failed release case blocks the release unless the risk is formally accepted.</div>')

H.append('<h2>2. Scope of the test</h2><p>The full regression covers every case of the release plan: the Smoke gate, the Core business rules and the Full edge cases.</p>')
H.append('<table><tr><th style="width:32%">Business area</th><th>Cases</th><th>What it protects</th></tr>')
for (a, _, _, prot), rs in zip(AREAS, by_area):
    H.append(f'<tr><td>{e(a)}</td><td>{len(rs)}</td><td>{e(prot)}</td></tr>')
H.append(f'<tr><th>Total</th><th>{total}</th><th>Smoke {lvl["Smoke"]}, Core {lvl["Core"]}, Full {lvl["Full"]}</th></tr></table>')

H.append('<h2 class="pb">3. How the test was done</h2><h3>3.1 Test method</h3><table><tr><th style="width:4%">No</th><th style="width:26%">Step</th><th>What QA did</th></tr>')
for i, (s, d) in enumerate([
    ('Prepare', 'Read the build number from the About screen, synced the QA records with Azure DevOps, created Test Run 90 with all 165 cases, and took the dashboard figures before the first document.'),
    ('Execute in business order', 'Work order, cart and prices, payment, invoice, Vehicle Advisory, void, return, stock, items and opening balance, dashboard, reports.'),
    ('Real application', 'Every case was done by hand in the real POS application, the same screens a cashier uses. Different items in every work order. No simulated data.'),
    ('Check the screen', 'Compared what the screen shows with the expected result written in the test case.'),
    ('Check the database', 'For every money, stock or master-data change, ran a read-only query in SSMS and compared the stored values with the screen.'),
    ('Check the money', 'After each document, read the dashboard Executive Summary and Cash tab before and after and recalculated the change.'),
    ('Keep evidence', 'Real screenshots of the screen and the database result, with a caption band (case, date, build, environment) on each picture, attached to every result in Test Run 90.'),
    ('Report findings', 'Any difference becomes a bug draft for the QA lead; unclear behaviour is linked to a business question.'),
], 1):
    H.append(f'<tr><td>{i}</td><td><b>{e(s)}</b></td><td>{e(d)}</td></tr>')
H.append('</table><h3>3.2 How a result is decided</h3><table><tr><th style="width:18%">Result</th><th>Meaning</th></tr>' + ''.join(f'<tr><td>{badge(k)}</td><td>{m}</td></tr>' for k, m in [
    ('Passed', 'The screen, the expected result and the database all agree, and the evidence is saved.'),
    ('Failed', 'A confirmed difference between what happened and what the requirement expects.'),
    ('Inconclusive', 'A difference or unclear result that waits for a business answer or investigation.'),
    ('Blocked', 'The test could not be finished because something outside the application was missing (device, permission, setting).'),
    ('Not run', 'Not done in this run; the reason is given in section 7.')]) + '</table>')
H.append('<h3>3.3 Test environment and data</h3><table><tr><th style="width:30%">Item</th><th>Value</th></tr>'
         '<tr><td>Application</td><td>MAC1 POS 1.2.606 build 946 (released 20 Dec 2026); Portal, API and database 2026.12.21.2</td></tr>'
         '<tr><td>Company and branch</td><td>QA - Company, branch Alshellah, terminal TO_11 (M-ALSHELLAH)</td></tr>'
         '<tr><td>Business day</td><td>TO_11000057, opened 09:27 with 500.00 cash</td></tr>'
         '<tr><td>Test vehicles</td><td>5281DRB (KIA Sportage), 5282GZT (Chevrolet Tahoe), 1111BBB (Nissan Navara, vehicle advisory)</td></tr>'
         '<tr><td>Documents created</td><td>Work orders TO_11000515, 516, 517, 520 and pending 429 (paid); invoices INV - TO_11000364 to 368; credit note RTN - TO_11000037; WOs 518, 521, 522, 523 voided after their checks; items TO_11000015 and 016; opening balance OP - TO_11000023</td></tr>'
         '<tr><td>Printers</td><td>Receipt and sticker printer POS-80C not connected; Microsoft Print to PDF used instead</td></tr></table>')

H.append('<h2 class="pb">4. Results by business area</h2><table><tr><th>Business area</th><th>Cases</th>' + ''.join(f'<th>{LBL[k]}</th>' for k in ORDER) + '</tr>')
for (a, _, _, _), rs in zip(AREAS, by_area):
    H.append(f'<tr><td>{e(a)}</td><td>{len(rs)}</td>' + ''.join(f'<td>{sum(1 for r in rs if r["Outcome"] == k)}</td>' for k in ORDER) + '</tr>')
H.append(f'<tr><th>Total</th><th>{total}</th>' + ''.join(f'<th>{cnt[k]}</th>' for k in ORDER) + '</tr></table>')
H.append('<p class="small">The tables below list every executed case with its verification and outcome.</p>')
for (a, _, _, _), rs in zip(AREAS, by_area):
    dn = [r for r in rs if r['Outcome'] != 'Not run']
    if not dn: continue
    H.append(f'<h3>{e(a)}</h3><table><tr><th style="width:12%">Case</th><th style="width:24%">Business need</th><th style="width:28%">What was checked</th><th>Outcome</th><th style="width:10%">Result</th></tr>')
    for r in dn:
        chk, note = split(r['Comment'])
        H.append(f'<tr><td style="white-space:nowrap">{e(r["Case"])}</td><td>{e(titles.get(r["Case"], ""))}</td><td>{e(chk)}</td><td>{e(note)}</td><td>{badge(r["Outcome"])}</td></tr>')
    H.append('</table>')

H.append('<h2 class="pb">5. Financial figures check</h2><p>After each document the dashboard Executive Summary was read before and after, and the change was compared with the document and with the database.</p>')
H.append('<table><tr><th>Document</th><th>Sales incl. VAT</th><th>Net sales</th><th>VAT</th><th>Gross profit</th><th>Inventory value</th><th>Check</th></tr>')
for d, ok in [(('Invoice 364: RService, AC Check, Sticker Item, Item Price -01, cash', '+500.30', '+448.09', '+52.21', '+448.09', '-162.00'), 'Inconclusive'),
              (('Invoice 365: WO 429 from 18/12, Tabby 200.00 + cash 102.36', '+302.36', '+262.92', '+39.44', '+232.92', '-30.00'), 'Passed'),
              (('Invoice 366: QA_SST AC Check, cash', '+40.00', '+34.78', '+5.22', '+34.78', '0.00'), 'Passed'),
              (('Credit note 37: refund of invoice 366', '-40.00', '-34.78', '-5.22', '-34.78', '0.00'), 'Passed'),
              (('Invoice 367: RService + Battery 70Ah, cash 100.00 + Visa 97.75', '+197.75', '+185.00', '+12.75', '+130.00', '-10.00'), 'Inconclusive')]:
    H.append('<tr>' + ''.join(f'<td>{e(x)}</td>' for x in d) + f'<td>{badge(ok)}</td></tr>')
H.append('</table><div class="note">Sales, net sales, VAT, refunds and cash match the documents and the database for every document. Gross profit moves by the net minus the stored item cost: on invoice 364 the stock left at cost 0.00 while the inventory value dropped by 162.00, and on invoice 367 gross profit used 55.00 while the inventory value dropped by 10.00. Which cost is right is the open business question e-20261130-055.</div>')
H.append('<p class="small">Other users also sold on the branch today. The whole-day totals (all users) match the dashboard: sales 2,051.03, net 1,822.63, VAT 228.40, refunds 65.00 (queries S5 and S6).</p>')

H.append('<h2>6. Findings</h2><table><tr><th style="width:4%">No</th><th style="width:30%">Finding</th><th>Business impact</th><th style="width:12%">Severity</th><th style="width:18%">Status</th></tr>' + ''.join(f'<tr><td>{i}</td><td>{a}</td><td>{b}</td><td>{c}</td><td>{d}</td></tr>' for i, (a, b, c, d) in enumerate([
    ('The full credit card number is saved in the payment details (TC-WO-043, invoice 367); on build 1.2.584 it was saved masked', 'Card data is stored in clear text: security and compliance risk. Regression from an earlier build.', 'High', 'Bug draft e-20261221-011 for the QA lead'),
    ('Daily Sales Report: Payment Method empty, Payment Amount and Net Receipt 0.00, COGS equals Net Sales, Returns shows a count (TC-RPE-003)', 'The report cannot be used to reconcile payments or cost.', 'High', 'Bug draft e-20261221-012 for the QA lead'),
    ('The service reminder sticker shows no current mileage and no service name (TC-SST-013, Run 89)', 'Lower value of the reminder; no money or stock effect.', 'Medium', 'Bug draft e-20261221-007'),
    ('Totals round differently from the lines (lines 700.00, total 699.99; line VAT 52.22, total VAT 52.21)', '0.01 differences on invoices.', 'Low', 'Question e-20261122-005'),
    ('Package added to the work order with quantity 8 instead of 1; an item priced 0.00 accepted in a package', 'Wrong package totals.', 'Inconclusive', 'Known area (TC-WO-017)'),
    ('No message for a wrong VIN or a plate already registered on Add New Vehicle (Create does nothing)', 'Cashier does not know why the vehicle is not saved.', 'Inconclusive', 'To confirm with the expected messages'),
], 1)) + '</table>')

H.append('<h3>Severity definitions</h3><table><tr><th style="width:18%">Severity</th><th>Definition</th></tr><tr><td>High</td><td>Security, financial or legal impact, or a core report unusable; blocks the release unless formally accepted.</td></tr><tr><td>Medium</td><td>A business function is incomplete but a workaround exists; no money or stock effect.</td></tr><tr><td>Low</td><td>Presentation or rounding difference with no business impact.</td></tr><tr><td>Inconclusive</td><td>Result pending a business answer or further investigation.</td></tr></table>')
H.append('<h2>7. Blocked test cases</h2><p>Test cases that started but could not be completed because a device, permission or setting was not available.</p><table><tr><th style="width:34%">Reason</th><th style="width:8%">Cases</th><th>Cases</th></tr>')
groups = {}
for r in rows:
    if r['Outcome'] == 'Blocked':
        k = re.sub(r'^(Not run in Run 90|Blocked):\s*', '', r['Comment'])
        k = k if not k.startswith('Result of') else k
        groups.setdefault(k[:220], []).append(r['Case'])
for k, v in sorted(groups.items(), key=lambda x: -len(x[1])):
    H.append(f'<tr><td>{e(k)}</td><td>{len(v)}</td><td class="small">{e(", ".join(v))}</td></tr>')
H.append('</table>')

H.append('<h2>8. Recommendation and next steps</h2><p><b>QA recommendation: release not approved (No-Go).</b> Sales, payment, invoicing, returns and stock meet their requirements. Release approval is withheld because card data is stored in clear text and the Daily Sales Report is incorrect. QA will recommend release once both defects are fixed and re-tested, or once the Product Owner formally accepts the risk.</p>')
H.append('<table><tr><th style="width:4%">No</th><th>Action</th><th style="width:20%">Owner</th></tr>' + ''.join(f'<tr><td>{i}</td><td>{a}</td><td>{b}</td></tr>' for i, (a, b) in enumerate([
    ('Decide: hold the release, or release with findings 1 and 2 accepted in writing.', 'Business'),
    ('Review and log bug drafts e-20261221-011 and e-20261221-012; fix the card masking first.', 'QA lead, Development'),
    ('Answer the open questions on rounding (e-20261122-005) and on item cost (e-20261130-055).', 'Business'),
    ('Provide the printer POS-80C, a Portal session and the branch settings; QA executes the blocked cases of section 7.', 'Operations, Admin, QA'),
    (f'Execute the {DEFERRED} deferred cases in a continuation run on build 1.2.606 and issue version 1.1 of this report.', 'QA'),
], 1)) + '</table>')

# No screenshots in the formal report (user decision 2026-12-21): evidence stays on the results of Test Run 90.
H.append('<h2 class="pb">Appendix A. Terms used</h2><table><tr><th style="width:22%">Term</th><th>Meaning</th></tr>' + ''.join(f'<tr><td>{e(t)}</td><td>{e(m)}</td></tr>' for t, m in [
    ('Smoke, Core, Full', 'Levels of the release plan: the daily flows that must work, every business rule, then edge cases.'),
    ('Regression test', 'Re-testing existing features on a new build to make sure nothing that worked before is broken.'),
    ('Test case', 'One check with fixed steps and an expected result, kept in Azure DevOps (numbers such as TC-WO-001).'),
    ('Test run', 'One execution of a set of test cases on one build; this report is Test Run 90.'),
    ('Inconclusive', 'A difference or unclear result pending a business answer or investigation; neither passed nor failed.'),
    ('Deferred', 'A planned case not executed in this run and scheduled for the continuation run.'),
    ('Bug draft', 'A suspected defect prepared by QA with evidence, reviewed before it is logged for development.'),
    ('Work order (WO)', 'The job card of a vehicle in the workshop; paying it creates the tax invoice.'),
    ('Credit note', 'The document of a return; it reverses the invoice and refunds the customer.'),
    ('Executive Summary', 'The dashboard card with sales, net sales, gross profit, VAT and inventory value.')]) + '</table></body></html>')

open(OUT_HTML, 'w', encoding='utf-8').write(''.join(H))
edge = r'C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe'
prof = os.path.join(tempfile.gettempdir(), 'run90_edge_profile')
if os.path.exists(OUT_PDF): os.remove(OUT_PDF)
subprocess.run([edge, '--headless=new', '--disable-gpu', f'--user-data-dir={prof}', '--no-pdf-header-footer', f'--print-to-pdf={OUT_PDF}', 'file:///' + OUT_HTML.replace('\\', '/')], timeout=300)
for _ in range(120):
    if os.path.exists(OUT_PDF) and os.path.getsize(OUT_PDF) > 0: break
    time.sleep(1)
time.sleep(2)
os.remove(OUT_HTML)
print(OUT_PDF, os.path.getsize(OUT_PDF))
