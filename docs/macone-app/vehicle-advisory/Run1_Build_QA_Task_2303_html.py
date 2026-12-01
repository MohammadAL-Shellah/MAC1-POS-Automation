# Builds the QA Task 2303 description: under every requirement line of the original text,
# the test cases that cover it, their run 1 result, and the UI and SSMS screenshots.
# Input: original description backup, attachment list (name, url). Output: html file.
import json, os, re, sys, html as H
D = os.path.dirname(os.path.abspath(__file__))
orig = open(os.path.join(D, 'QA_Task_2303_description_backup_2026-12-01.html'), encoding='utf-8-sig').read()
att = json.load(open(sys.argv[1], encoding='utf-8-sig'))
ids = json.load(open(os.path.join(D, 'VIS_Test_Cases_DevOps_IDs.json'), encoding='utf-8-sig'))
out = sys.argv[2]
BASE = 'https://devops2.minerets.com/DefaultCollection/Shop'
BUILD = '1.2.532'

titles = {}
for m in re.finditer(r'^### (TC-VIS-\d+): (.+)$', open(os.path.join(D, 'US-1718_Vehicle_Advisory_Test_Cases.md'), encoding='utf-8').read(), re.M):
    titles[m.group(1)[-3:]] = m.group(2).strip()

RUN = {
 '001': ('Passed', 'Vehicle Advisory is listed on the Cart Actions tab of WO TO_11000248 (1111BBB).'),
 '003': ('Passed', 'VIS opened without a VIN prompt; header 1111BBB NISSAN NAVARA - 2019. DB C1 and C1b match (VIN, make, model, year).'),
 '012': ('Passed', 'Add + beside Battery 70Ah (1520865F0E) and engine oil - f (8847). DB C2: both codes exist once in InvItem.'),
 '014': ('Passed', 'Battery 70Ah added once, qty 1, Total 97.75 = 85.00 + 12.75 tax; the button turns to Remove. DB C4: one WO line.'),
 '015': ('Inconclusive', 'After Add only Remove is offered; Remove deletes the whole line even at qty 2, without confirmation. Waiting for the business answer.'),
 '021': ('Passed', 'DB C3: 507 items before and 507 after a VIS session; no item created or changed.'),
 '023': ('Passed', 'Closing VIS without Add leaves the cart empty and Total 0.00. DB C4: no WO line saved.'),
 '028': ('Passed', 'Four quick clicks open one VIS screen; one Back returns to the WO.'),
 '029': ('Passed', 'Filter panel shows "Compatible with the vehicle" next to the existing filters.'),
 '030': ('Passed', 'Filter on: only Battery 70Ah, tagged Compatible. DB C2: code 1520865F0E matches.'),
 '031': ('Passed', 'Filter off: the normal list returns and In Stock still applies.'),
 '032': ('Passed', 'Compatible + price + availability + type + search work together; no match shows No items found.'),
 '036': ('Passed', 'Compatible tag on Battery 70Ah in the filtered and the full list.'),
 '037': ('Passed', 'VIS list and filtered item list both contain only Battery 70Ah.'),
 '038': ('Passed', 'No Compatible tag on Battery 45Ah, 60Ah, 90Ah, Car Wash and Tire - Item.'),
 '046': ('Passed', 'Service in the cart shows "Added to Current WO" in green.'),
 '049': ('Inconclusive', 'Paid 97.75 Cash, invoice INV - TO_11000173, qty 50 to 49, sales and VAT match (C4 to C7). Stock Value fell 10.00 while sale cost is 55.00 (story 214 formula). Waiting for the business answer.'),
 '050': ('Passed', 'Next WO TO_11000249: Vehicle History shows TO_11000248 on top. DB C8: Submitted WOs newest first.'),
 '016': ('Not Run', 'Needs Portal data preparation.'),
 '018': ('Not Run', 'Needs an item that breaks WO rules (data preparation).'),
 '027': ('Not Run', 'Needs approval to disconnect the network.'),
 '042': ('Not Run', 'Needs a vehicle with no history.'),
}
WAIT = ('Not executed', 'Waiting for a business answer (open questions on the dashboard) before it can run.')
COL = {'Passed': '#107c10', 'Inconclusive': '#ca5010', 'Not Run': '#605e5c', 'Not executed': '#605e5c', 'Out of scope': '#605e5c'}
OOS = 'OOS'

# line index (order of non-empty li/p/tr/h in the original) -> cases
MAP = {
 3: ['002','003'], 4: ['003','005'], 5: ['003','011','022'], 6: ['006','007','008','009'], 7: ['029','030'], 8: ['036'],
 10: ['003'], 11: ['005'], 12: ['001','034'], 13: ['004'], 14: ['039'], 15: ['011'], 16: ['050'], 17: ['041','050'],
 18: ['001','028'], 19: OOS, 20: ['011'], 21: ['011','013'], 22: ['011'], 23: ['012','016','017'], 24: ['012'],
 25: ['012','013'], 26: ['013'], 27: ['013'], 28: ['014','015','023'], 29: ['012'], 30: ['019'], 31: ['024','025','027'], 32: ['022'],
 33: OOS, 34: OOS, 35: OOS, 36: OOS, 37: OOS, 38: OOS, 39: OOS,
 40: ['051'], 41: ['051'], 42: ['051'], 43: ['051'], 44: ['051'], 45: ['051'], 46: ['051'], 47: ['051'], 48: ['051'], 49: ['051'], 50: ['051','028'], 51: ['051'], 52: OOS,
 53: ['041','050'], 54: ['041','050'], 55: ['050'], 56: ['050'], 57: ['041','050'], 58: ['050'],
 59: ['043'], 60: ['043'], 61: ['043'], 62: ['043','044'], 63: ['043','044'], 64: ['043','046'],
 66: ['044','047'], 67: ['045'], 68: ['046'], 69: ['029'], 71: ['034'], 72: ['034','030'], 73: OOS, 74: ['033'],
 76: ['030'], 77: ['031'], 78: ['032'], 79: ['032'], 80: ['040'], 81: ['026'], 82: ['035'], 83: ['037'], 84: ['038'], 85: ['039'],
 86: ['018'], 87: ['013'], 88: ['012','016'], 89: ['016'], 90: ['014','013'], 91: ['018','049'], 92: ['021'],
 95: ['049'], 96: ['003'], 97: ['001'], 98: ['003'], 99: ['011'], 100: ['013'], 101: ['012'], 102: ['014','049'],
 104: ['029'], 105: ['030'], 106: ['030'], 107: ['030'], 108: ['036'], 109: ['014'],
 112: ['004'], 113: ['005'], 114: OOS, 115: OOS, 116: ['019'], 117: ['024'], 118: ['020','035'],
 121: ['003','010'], 122: OOS, 123: ['011'], 124: ['013','020'], 125: ['012','014','015'], 126: ['030'], 127: ['031'],
 128: ['036','037','038'], 129: ['039','040'], 130: ['024','025','026','027'], 131: ['051'], 132: ['018'], 133: ['032'],
}

pics = {}
for a in att:
    m = re.match(r'TC-VIS-(\d{3})_', a['name'])
    if m: pics.setdefault(m.group(1), []).append(a)
for v in pics.values(): v.sort(key=lambda a: (('_db_' in a['name']), a['name']))

seen = set()
def block(cases):
    s = "<div style='margin:4px 0 10px 0;padding:6px 8px;border-left:4px solid #0078d4;background:#f3f9fd;'>"
    if cases == OOS:
        return s + "<b style='color:#605e5c;'>QA: Out of scope</b> (license is not supported now, per the Development field). No test case.</div>"
    rows = []
    for n in cases:
        res, note = RUN.get(n, WAIT)
        tid = ids['TC-VIS-' + n]
        link = f"<a href='{BASE}/_workitems/edit/{tid}'>TC-VIS-{n} ({tid})</a> {H.escape(titles.get(n, ''))}"
        r = f"<b>QA:</b> {link}: <b style='color:{COL[res]};'>{res}</b>"
        if n in seen and n in RUN:
            r += " (details and screenshots above)"
        else:
            if n in RUN and res != 'Not Run': r += f", build {BUILD}, run 83"
            r += f". {H.escape(note)}"
            imgs = pics.get(n, []) if n in RUN else []
            for a in imgs:
                kind = 'Database (SSMS)' if '_db_' in a['name'] else 'System (UI)'
                r += f"<br><i>{kind}: {H.escape(a['name'])}</i><br><a href='{a['url']}'><img src='{a['url']}' style='max-width:560px;border:1px solid #ccc;'></a>"
            seen.add(n)
        rows.append(r)
    return s + '<br>'.join(rows) + '</div>'

# collect positions (same enumeration as the analysis)
items = []
for i, m in enumerate(re.finditer(r'<(li|p|tr|h\d)\b[^>]*>(.*?)</\1>', orig, re.S)):
    t = H.unescape(re.sub(r'<[^>]+>', '', m.group(2))).strip()
    if t: items.append((i, m))
ins = []
for i, m in items:
    if i not in MAP: continue
    b = block(MAP[i])
    if m.group(1) == 'tr':
        ins.append((m.end(), f"<tr><td colspan='5'>{b}</td></tr>"))
    elif m.group(1) == 'li':
        ins.append((m.end() - len('</li>'), b))
    else:
        ins.append((m.end(), b))
# render blocks in document order first (so "details above" is right), then insert from the end
s = orig
for pos, b in sorted(ins, key=lambda x: -x[0]):
    s = s[:pos] + b + s[pos:]

ran = [n for n in RUN if RUN[n][0] != 'Not Run']
head = ("<div id='QA-EVIDENCE-RUN1' style='border:2px solid #0078d4;padding:10px;margin-bottom:12px;'>"
 "<b>QA evidence, run 1 (2026-11-30)</b><br>"
 f"Plan 1882, suite 2321, Test Run 83. Build {BUILD}, company QA - Company, vehicle 1111BBB (NISSAN NAVARA 2019).<br>"
 "Executed 18 cases: 16 Passed, 0 Failed, 2 Inconclusive (TC-VIS-015, 049). Not run: 016, 018, 027, 042. The other cases wait for business answers.<br>"
 "Under every line below: the covering test case, its result, and the System (UI) and Database (SSMS) screenshots where they exist.<br>"
 "License lines are out of scope (Development field). SQL: QA-Database-Reference/Database-Queries/US-1718-Vehicle-Advisory-VIS.sql (C1 to C8, C1b, all Verified).<br>"
 "Tip: entry is WO, three dots, Cart Actions, Vehicle Advisory. A popup 'vehicle already has an open work order' may appear first; press Continue.</div>")
open(out, 'w', encoding='utf-8').write(head + s)
missing = [n for n in ran if n not in seen]
print('blocks', len(ins), 'cases shown', len(seen), 'missing', missing)
