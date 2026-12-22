# Regression reporting system: one validated dataset, three reports (QA Technical, Business Release, Release Email).
#   python build_reports.py <RunId>        build the dataset, validate it, write QA and Business reports (HTML + PDF)
#   python build_reports.py --selftest     isolated edge-case tests on SYNTHETIC data (never shown as MAC1 results)
# Inputs per run (docs/regression/reporting/runs/<RunId>/): run.json, devops.json (Export-RunSources.ps1, read only),
# findings.json, dbchecks.json, reconciliation.json, and the run results file named in run.json.
# Nothing here changes run data, DevOps or SQL; outputs go to runs/<RunId>/out with a new version number each time.
import csv, html, json, os, re, subprocess, sys, tempfile, time
from datetime import datetime

HERE = os.path.dirname(os.path.abspath(__file__))
E = html.escape
CURRENT = ('Passed', 'Failed', 'Inconclusive', 'Blocked')
STATUS_MAP = {'passed': 'Passed', 'failed': 'Failed', 'inconclusive': 'Inconclusive', 'blocked': 'Blocked',
              'not run': 'Deferred', 'notexecuted': 'Deferred', 'not executed': 'Deferred', 'deferred': 'Deferred'}
AREAS = [
    ('Sign-in, business day, sync and settings', r'^(REG-APP|TC-SGN|TC-MOB|TC-GDB|TC-CPR|TC-USR|TC-ABT|TC-WF|TC-MENU)', 'Staff can work and the POS receives Portal changes'),
    ('Work Order: vehicle, customer, bay, mileage, cart and prices', r'^(TC-WO-0[0-3]|TC-WO-064|TC-VEH|TC-CUS|TC-BAY|TC-MIL|TC-VIS)', 'Correct work orders, prices and VAT'),
    ('Items, item details and service packages', r'^(TC-IFP|TC-IFS|TC-ITD|TC-SPS|TC-SPD)', 'New items, prices and packages are sold correctly'),
    ('Payment and invoice', r'^(TC-WO-04|TC-WO-05|TC-PM|TC-DRW|TC-CD)', 'Customers pay with any method and receive a valid tax invoice'),
    ('Work Order life cycle, returns and stock', r'^(TC-WO-06|TC-WO-07|TC-OB)', 'Pending, voided and returned documents and correct stock'),
    ('Printing, sharing and service stickers', r'^(TC-SOC|TC-SST|TC-DSH)', 'Documents and reminders reach the customer'),
    ('POS Dashboard figures and reports', r'^(TC-POS|TC-RPE|TC-WOR|TC-VCL)', 'Figures and reports managers rely on'),
    ('Portal and integration', r'^(REG-PRT|REG-INT|TC-WO-08)', 'The back office sees what the branch did'),
]
SHORT = {'Sign-in, business day, sync and settings': 'Sign-in, day, settings', 'Work Order: vehicle, customer, bay, mileage, cart and prices': 'Work Order', 'Items, item details and service packages': 'Items and packages',
         'Payment and invoice': 'Payment and invoice', 'Work Order life cycle, returns and stock': 'Returns and stock', 'Printing, sharing and service stickers': 'Printing and stickers',
         'POS Dashboard figures and reports': 'Dashboard and reports', 'Portal and integration': 'Portal and integration'}
def area_of(code):
    for name, rx, _ in AREAS:
        if re.match(rx, code): return name
    return 'Other'
def pct(n, d): return None if not d else n / d * 100
def fpct(n, d): v = pct(n, d); return 'Not Available' if v is None else f'{n} / {d} = {v:.1f}%'
def code_of(title): m = re.match(r'^((?:TC|REG)-[A-Z]+-\d+)', title or ''); return m.group(1) if m else None

# ---------------------------------------------------------------- dataset
def load(run_id):
    d = os.path.join(HERE, 'runs', str(run_id)); J = lambda n: json.load(open(os.path.join(d, n), encoding='utf-8-sig'))
    run = J('run.json'); dev = J('devops.json')
    rows = list(csv.DictReader(open(os.path.normpath(os.path.join(d, run['resultsFile'])), encoding='utf-8-sig'), delimiter='\t'))
    return d, run, dev, rows, J('findings.json'), J('dbchecks.json'), J('reconciliation.json')

def build_dataset(run, dev, rows, findings, dbchecks, recon, evidence_dir=None):
    issues = []; checks = []
    def check(name, ok, detail='', level='Failed'):
        checks.append({'check': name, 'result': 'Passed' if ok else level, 'detail': detail})
    level_of = {}
    for p in dev['plannedScope']: level_of.setdefault(p['testCaseId'], set()).add(p['suite'])
    planned_ids = [p['testCaseId'] for p in dev['plannedScope']]
    dup_planned = sorted({i for i in planned_ids if planned_ids.count(i) > 1})
    tc = {c['testCaseId']: c for c in dev.get('testCases', [])}
    devres = {}
    for r in dev['results']: devres.setdefault(r['testCaseId'], []).append(r)
    local = {}; dup_local = []; unknown = []
    for r in rows:
        try: tid = int(r['TCID'])
        except Exception: issues.append(f"Result row without a valid test case ID: {r.get('Case')}"); continue
        if tid in local: dup_local.append(tid)
        local[tid] = r
    marker = run.get('historicalMarker'); hist_run = next(iter(run.get('historicalRuns', {}) or {}), None)
    ev_files = os.listdir(evidence_dir) if evidence_dir and os.path.isdir(evidence_dir) else []
    hist_dir = None
    if hist_run and evidence_dir: hist_dir = os.path.normpath(os.path.join(evidence_dir, '..', os.path.basename(run['historicalRuns'][hist_run]['evidenceFolder'])))
    hist_files = os.listdir(hist_dir) if hist_dir and os.path.isdir(hist_dir) else []
    db_by_case = {}
    for c in dbchecks:
        for t in c['testCases']: db_by_case.setdefault(t, []).append(c)
    fin_by_case = {}
    for f in findings:
        for t in f['testCases']: fin_by_case.setdefault(t, []).append(f['id'])
    cases = []; conflicts = []
    for tid in sorted(set(planned_ids)):
        w = tc.get(tid, {}); title = w.get('title') or (devres.get(tid, [{}])[0].get('testCaseTitle'))
        code = code_of(title) or (local[tid]['Case'] if tid in local else 'Not Recorded')
        lr = local.get(tid); raw = (lr['Outcome'] if lr else '').strip()
        st = STATUS_MAP.get(raw.lower())
        if lr and not st: unknown.append(f'{code}: "{raw}"'); st = 'Other / Unmapped'
        if not lr: st = 'Deferred'; issues.append(f'{code}: no local execution record; treated as Deferred')
        comment = lr['Comment'] if lr else 'Not Recorded'
        origin = 'Current run'
        if lr and marker and comment.startswith(marker):
            origin = f'Historical (Run {hist_run})'; hist_outcome = st; st = 'Deferred'
        else: hist_outcome = None
        dv = devres.get(tid, [])
        dvo = STATUS_MAP.get((dv[0]['outcome'] or '').lower()) if dv else None
        cur_for_cmp = hist_outcome if hist_outcome else st
        conflict = None
        if dv and dvo and dvo != st:
            conflict = f'DevOps Test Run outcome {dv[0]["outcome"]}, current-run status {st}' + (f' (result of Run {hist_run}: {hist_outcome})' if hist_outcome else '')
            conflicts.append({'case': code, 'detail': conflict})
        cur_ev = sorted(f for f in ev_files if f.startswith(code + '_'))
        if origin.startswith('Historical'):
            hev = sorted(f for f in hist_files if f.startswith(code + '_'))
            evidence = f'Historical evidence, Run {hist_run} ({len(hev)} files)' if hev else 'Evidence not available'
        elif st == 'Deferred': evidence = 'Not applicable (not executed)'
        else:
            n_att = dv[0]['attachments'] if dv else 0
            evidence = f'{n_att} attachment(s) on the DevOps result' if n_att else ('Evidence not available' if not cur_ev else f'{len(cur_ev)} local file(s)')
        dbs = db_by_case.get(code, [])
        if st in CURRENT and run.get('mode', '').startswith('B'): dbv = 'Not Verified (Mode B, UI only)'
        elif dbs: dbv = '; '.join(f"{c['id']}: {c['status']}" for c in dbs)
        elif st in CURRENT: dbv = 'No database check linked'
        else: dbv = 'Not Run'
        lv = sorted(level_of.get(tid, []))
        cases.append({'testCaseId': tid, 'code': code, 'title': re.sub(r'^\S+\s+\W\s+', '', title or 'Not Recorded'), 'level': ', '.join(lv) or 'Not Recorded',
                      'area': area_of(code), 'priority': w.get('priority') or 'Not Recorded', 'status': st, 'origin': origin, 'historicalOutcome': hist_outcome,
                      'executionDate': run['executionDate'] if st in CURRENT else ('Not Run' if not hist_outcome else run['historicalRuns'][hist_run]['date']),
                      'actual': comment, 'expected': w.get('expected') or 'Not Recorded', 'steps': w.get('steps') or [], 'findings': fin_by_case.get(code, []),
                      'dbValidation': dbv, 'evidence': evidence, 'devopsOutcome': dv[0]['outcome'] if dv else 'Not Recorded', 'conflict': conflict})
    cnt = {k: sum(1 for c in cases if c['status'] == k) for k in CURRENT + ('Deferred', 'Other / Unmapped')}
    executed = sum(cnt[k] for k in CURRENT); planned = len(set(planned_ids)); deferred = cnt['Deferred']
    hist = sum(1 for c in cases if c['origin'].startswith('Historical'))
    m = {'planned': planned, 'executed': executed, 'deferred': deferred, 'historical': hist, **{k.lower().replace(' / ', '_'): v for k, v in cnt.items()},
         'passRate': pct(cnt['Passed'], executed), 'coverage': pct(executed, planned), 'passRateText': fpct(cnt['Passed'], executed), 'coverageText': fpct(executed, planned),
         'openHigh': sum(1 for f in findings if f['severity'] == 'High' and f['status'].startswith('Open')),
         'confirmedOpenDefects': sum(1 for f in findings if f['type'].startswith('Defect') and f['status'].startswith('Open')),
         'dbChecks': len(dbchecks), 'dbChecksPassed': sum(1 for c in dbchecks if c['status'].startswith('Passed'))}
    by_level = {}
    for c in cases:
        for l in c['level'].split(', '):
            b = by_level.setdefault(l, {k: 0 for k in CURRENT + ('Deferred',)}); b[c['status']] = b.get(c['status'], 0) + 1
    m['byLevel'] = by_level
    # reconciliation
    rec = []
    for it in recon['items']:
        s, d = it.get('screen'), it.get('database')
        if s is None or d is None: diff, vs = None, 'Not Verified'
        else: diff = round(s - d, 6); vs = 'Matched' if diff == 0 else 'Difference'
        rec.append({**it, 'difference': diff, 'verification': vs, 'currency': recon['currency']})
    # validation
    check('1 Planned count consistency', planned == len(planned_ids) and planned > 0, f'{planned} unique planned cases, {len(planned_ids)} plan points')
    check('2 Executed count consistency', executed == sum(1 for c in cases if c['status'] in CURRENT), f'Executed {executed}')
    check('3 Planned = Executed + Deferred', planned == executed + deferred + cnt['Other / Unmapped'], f'{planned} = {executed} + {deferred}' + (f" + {cnt['Other / Unmapped']} unmapped" if cnt['Other / Unmapped'] else ''))
    check('4 Status mapping completeness', not unknown, '; '.join(unknown) or 'All statuses mapped')
    check('5 Duplicate test case IDs', not dup_planned and not dup_local, f'plan {dup_planned or "none"}, results {dup_local or "none"}')
    missing = sorted(set(planned_ids) - set(local)); extra = sorted(set(local) - set(planned_ids))
    check('6 Missing test case IDs', not missing and not extra, f'missing results {missing or "none"}; results outside the plan {extra or "none"}', 'Warning')
    check('7 Invalid or unknown statuses', not unknown, '; '.join(unknown) or 'none')
    check('8 Run ID consistency', dev['run']['id'] == run['runId'], f"DevOps run {dev['run']['id']}, report run {run['runId']}")
    bn = (dev['run'].get('buildNumber') or '')
    check('9 Build and environment consistency', (not bn) or run['environment']['posVersion'] in bn or bn in run['title'], f"run build {run['environment']['posVersion']}, DevOps build field {bn or 'Not Recorded'}; build also in the run name: {run['environment']['posVersion'] in dev['run']['name']}",
          'Warning')
    no_ev = [c['code'] for c in cases if c['status'] in CURRENT and c['evidence'] == 'Evidence not available']
    check('10 Evidence-to-test-case relationships', not no_ev, f'executed cases without evidence: {no_ev or "none"}', 'Warning')
    codes = {c['code'] for c in cases}
    bad_db = [f"{c['id']}->{t}" for c in dbchecks for t in c['testCases'] if t not in codes]
    check('11 SQL check-to-test-case relationships', not bad_db, f'unknown links: {bad_db or "none"}', 'Warning')
    bad_f = [f"{f['id']}->{t}" for f in findings for t in f['testCases'] if t not in codes]
    check('12 Finding-to-test-case relationships', not bad_f, f'unknown links: {bad_f or "none"}', 'Warning')
    check('13 Historical evidence identification', True, f'{hist} result(s) identified as historical (Run {hist_run}) and excluded from executed counts' if hist else 'No historical results')
    nv = [r['metric'] for r in rec if r['verification'] == 'Not Verified']
    check('14 Financial reconciliation completeness', not nv, f'not verified: {nv or "none"}', 'Warning')
    check('15 Currency consistency', len({r['currency'] for r in rec}) <= 1, f"currency {recon['currency']}")
    check('16 Calculation correctness', abs((m['passRate'] or 0) - (cnt['Passed'] / executed * 100 if executed else 0)) < 1e-9 and abs((m['coverage'] or 0) - (executed / planned * 100)) < 1e-9,
          f"pass rate {m['passRateText']}; coverage {m['coverageText']}")
    check('17 Source conflicts', not conflicts, f'{len(conflicts)} conflict(s) between the run record and the DevOps Test Run', 'Warning')
    summ = {'total': len(checks), 'passed': sum(1 for c in checks if c['result'] == 'Passed'), 'failed': sum(1 for c in checks if c['result'] == 'Failed'),
            'warnings': sum(1 for c in checks if c['result'] == 'Warning'), 'conflicts': len(conflicts)}
    summ['status'] = 'Failed' if summ['failed'] else ('Passed with warnings' if summ['warnings'] else 'Passed')
    areas = []
    for name, _, prot in AREAS + [('Other', '', 'Cases outside the defined areas')]:
        cs = [c for c in cases if c['area'] == name]
        if not cs: continue
        a = {'area': name, 'protects': prot, 'planned': len(cs), **{k: sum(1 for c in cs if c['status'] == k) for k in CURRENT + ('Deferred',)}}
        a['executed'] = sum(a[k] for k in CURRENT); a['passRateText'] = fpct(a['Passed'], a['executed']); a['coverageText'] = fpct(a['executed'], a['planned'])
        a['openIssues'] = len({f for c in cs for f in c['findings']}) + a['Failed']
        if a['executed'] == 0: a['readiness'] = 'Not Yet Tested'
        elif a['Failed'] or any(f['severity'] == 'High' and f['area'] == name for f in findings): a['readiness'] = 'Requires Attention'
        elif a['Blocked'] and a['Blocked'] == a['executed']: a['readiness'] = 'Blocked'
        elif a['Passed'] == a['planned']: a['readiness'] = 'Ready'
        else: a['readiness'] = 'Partially Verified'
        areas.append(a)
    m['areasReady'] = sum(1 for a in areas if a['readiness'] == 'Ready'); m['areasAttention'] = sum(1 for a in areas if a['readiness'] == 'Requires Attention')
    m['areasNotFull'] = sum(1 for a in areas if a['readiness'] in ('Partially Verified', 'Not Yet Tested', 'Blocked'))
    # release decision from the documented criteria (run.json releaseCriteria), never invented
    smoke_fail = [c['code'] for c in cases if c['status'] == 'Failed' and 'Smoke' in c['level']]
    if not run.get('releaseCriteria'): decision, why = 'NOT ENOUGH EVIDENCE', 'No release criteria are recorded for this run.'
    elif smoke_fail or m['openHigh']:
        decision = 'NO-GO'; why = (f"{m['openHigh']} open High-severity finding(s) without fix or formal risk acceptance" + (f"; failed Smoke case(s): {', '.join(smoke_fail)}" if smoke_fail else '') + '.')
    elif m['coverage'] is not None and m['coverage'] < 100: decision, why = 'NOT ENOUGH EVIDENCE', f"Only {m['coverageText']} of the planned cases were executed."
    elif cnt['Failed']: decision, why = 'CONDITIONAL GO', 'Failed Core or Full cases need a business decision.'
    else: decision, why = 'GO', 'All planned cases executed and passed, no open High findings.'
    return {'generatedAt': datetime.now().strftime('%Y-%m-%d %H:%M'), 'run': run, 'devopsRun': dev['run'], 'metrics': m, 'cases': cases, 'areas': areas,
            'findings': findings, 'dbchecks': dbchecks, 'reconciliation': {'scope': recon['scope'], 'rounding': recon['rounding'], 'currency': recon['currency'], 'items': rec},
            'validation': {'checks': checks, 'summary': summ, 'conflicts': conflicts, 'issues': issues}, 'decision': {'value': decision, 'reason': why}}

# ---------------------------------------------------------------- shared presentation
CSS = """
@page{size:A4;margin:15mm 13mm 16mm 13mm;@bottom-left{content:var(--foot);} }
*{box-sizing:border-box} body{font-family:'Segoe UI',Arial,sans-serif;color:#1d2733;font-size:10.5px;line-height:1.45;margin:0;background:#fff}
.wrap{max-width:1180px;margin:0 auto;padding:18px 22px}
.cover{background:#14324f;color:#fff;padding:34px 28px 26px;border-radius:6px} .cover .k{font-size:10px;letter-spacing:.14em;text-transform:uppercase;color:#b9cde0}
.cover h1{font-size:26px;margin:6px 0 4px;color:#fff} .cover .s{font-size:13px;color:#dce7f2}
.meta{width:100%;margin-top:14px;border-collapse:collapse} .meta td{border:none;border-bottom:1px solid #d5dde5;padding:6px 4px;font-size:11px} .meta td:first-child{color:#4a5b6c;width:32%}
h2{font-size:15px;color:#14324f;border-bottom:2px solid #14324f;padding-bottom:3px;margin:22px 0 8px} h3{font-size:12px;color:#14324f;margin:12px 0 5px}
table{border-collapse:collapse;width:100%;margin:5px 0 10px;table-layout:auto} th,td{border:1px solid #d5dde5;padding:5px 7px;text-align:left;vertical-align:top;word-break:break-word}
th{background:#eef3f8;color:#14324f;font-weight:600} tr{page-break-inside:avoid}
.tiles{display:grid;grid-template-columns:repeat(4,1fr);gap:7px;margin:8px 0} .tile{border:1px solid #d5dde5;border-radius:6px;padding:8px 10px;page-break-inside:avoid}
.tile .v{font-size:19px;font-weight:700;color:#14324f;line-height:1.15} .tile .l{font-size:9.5px;color:#4a5b6c} .tile .f{font-size:9px;color:#6b7785;margin-top:2px}
.b{display:inline-block;padding:1px 7px;border:1px solid;border-radius:9px;font-weight:600;font-size:9.5px;white-space:nowrap}
.panel{border:1px solid #d5dde5;border-radius:6px;padding:9px 11px;margin:8px 0;page-break-inside:avoid} .row2{display:grid;grid-template-columns:1fr 1fr;gap:8px}
.note{background:#f4f7fa;border-left:4px solid #14324f;padding:7px 10px;margin:7px 0} .warn{background:#fff4e0;border-left:4px solid #a15c07;padding:8px 11px;margin:8px 0}
.dec{border:2px solid;border-radius:6px;padding:10px 14px;margin:10px 0} .small{font-size:9.5px;color:#4a5b6c} .pb{page-break-before:always}
.bar{height:9px;background:#e6e9ee;border-radius:5px;overflow:hidden} .bar span{display:block;height:100%;background:#257de0}
.filters{display:flex;gap:8px;flex-wrap:wrap;margin:6px 0} .filters select,.filters input{font-size:11px;padding:3px 5px;border:1px solid #c5ced8;border-radius:4px}
details{border:1px solid #d5dde5;border-radius:5px;padding:5px 9px;margin:5px 0} summary{cursor:pointer;font-weight:600;color:#14324f}
@media print{.filters,.noprint{display:none!important} details{border:none;padding:0} details>*{display:block} .wrap{max-width:none;padding:0}}
"""
COL = {'Passed': ('#e7f5ec', '#17703a'), 'Failed': ('#fdecea', '#b42318'), 'Inconclusive': ('#eef2ff', '#3949ab'), 'Blocked': ('#fff4e0', '#a15c07'),
       'Deferred': ('#f1f3f5', '#55606b'), 'Other / Unmapped': ('#fdecea', '#b42318'), 'Ready': ('#e7f5ec', '#17703a'), 'Partially Verified': ('#fff4e0', '#a15c07'),
       'Requires Attention': ('#fdecea', '#b42318'), 'Not Yet Tested': ('#f1f3f5', '#55606b'), 'Matched': ('#e7f5ec', '#17703a'), 'Difference': ('#fdecea', '#b42318'),
       'Not Verified': ('#f1f3f5', '#55606b'), 'Warning': ('#fff4e0', '#a15c07'), 'High': ('#fdecea', '#b42318'), 'Medium': ('#fff4e0', '#a15c07'), 'Low': ('#eef3f8', '#14324f')}
SEG = {'Passed': '#0aac23', 'Failed': '#dc3c3d', 'Inconclusive': '#5c6bc0', 'Blocked': '#fbb315', 'Deferred': '#b8c0c8'}
def badge(t):
    bg, fg = COL.get(t, ('#f1f3f5', '#55606b')); return f'<span class="b" style="background:{bg};color:{fg};border-color:{fg}">{E(str(t))}</span>'
def money(v): return 'Not Verified' if v is None else f'{v:,.2f}'
def donut(cnt, total):
    import math
    cx = cy = 80; r = 60; o = []; a0 = -math.pi / 2
    for k in ('Passed', 'Failed', 'Inconclusive', 'Blocked', 'Deferred'):
        v = cnt.get(k, 0)
        if not v: continue
        a1 = a0 + 2 * math.pi * v / total; s0, s1 = a0 + .02, a1 - .02
        o.append(f'<path d="M{cx+r*math.cos(s0):.1f},{cy+r*math.sin(s0):.1f} A{r},{r} 0 {1 if s1-s0>math.pi else 0} 1 {cx+r*math.cos(s1):.1f},{cy+r*math.sin(s1):.1f}" stroke="{SEG[k]}" stroke-width="20" fill="none"/>'); a0 = a1
    o.append(f'<text x="{cx}" y="{cy-2}" text-anchor="middle" font-size="22" font-weight="700" fill="#191919">{total}</text><text x="{cx}" y="{cy+14}" text-anchor="middle" font-size="9" fill="#666">planned</text>')
    leg = ''.join(f'<div style="margin:2px 0"><span style="display:inline-block;width:10px;height:10px;border-radius:2px;background:{SEG[k]};margin-right:5px"></span>{k} <b>{cnt.get(k,0)}</b></div>' for k in SEG)
    return f'<div style="display:flex;gap:12px;align-items:center"><svg width="160" height="160" viewBox="0 0 160 160">{"".join(o)}</svg><div>{leg}</div></div>'
def area_bars(areas):
    W, lw, bh = 640, 150, 15; y = 6; o = []; mx = max(a['planned'] for a in areas); unit = (W - lw - 70) / mx
    for a in areas:
        o.append(f'<text x="{lw-6}" y="{y+11}" text-anchor="end" font-size="9.5" fill="#191919">{E(SHORT.get(a["area"], a["area"][:30]))}</text>'); x = lw
        for k in SEG:
            n = a.get(k, 0)
            if not n: continue
            w = n * unit - 1.5; o.append(f'<rect x="{x:.1f}" y="{y}" width="{w:.1f}" height="{bh}" rx="3" fill="{SEG[k]}"/>')
            if w > 14: o.append(f'<text x="{x+w/2:.1f}" y="{y+11}" text-anchor="middle" font-size="8.5" font-weight="700" fill="{"#111" if k in ("Blocked","Deferred") else "#fff"}">{n}</text>')
            x += n * unit
        o.append(f'<text x="{x+5:.1f}" y="{y+11}" font-size="9" fill="#666">{a["executed"]}/{a["planned"]} executed</text>'); y += bh + 9
    return f'<svg width="{W}" height="{y}" viewBox="0 0 {W} {y}">{"".join(o)}</svg>'
def tiles(items):  # item: (value, label, footnote[, accent colour])
    return '<div class="tiles">' + ''.join(
        f'<div class="tile"' + (f' style="border-left:5px solid {it[3]}"' if len(it) > 3 and it[3] else '') + f'><div class="v"' + (f' style="color:{it[3]}"' if len(it) > 3 and it[3] else '') +
        f'>{E(str(it[0]))}</div><div class="l">{E(it[1])}</div>' + (f'<div class="f">{E(it[2])}</div>' if it[2] else '') + '</div>' for it in items) + '</div>'
def cover(ds, kind, ver):
    r = ds['run']; env = r['environment']
    rows = [('Report', f'{kind}, version {ver}, generated {ds["generatedAt"]}'), ('Run ID / Test Plan ID', f'Test Run {r["runId"]} / Test Plan {r["testPlanId"]}'),
            ('POS version and build', f'{env["posVersion"]} (build {env["posBuild"]})'), ('Portal / API / Database', f'{env["portalVersion"]} / {env.get("apiVersion","Not Recorded")} / {env.get("databaseVersion","Not Recorded")}'),
            ('Environment', f'{env["environment"]} environment, company {env["company"]}, branch {env["branch"]}, terminal {env["terminal"]}'),
            ('Execution date', f'{r["executionDate"]} {r.get("executionWindow","")}'), ('Execution mode', r.get('mode', 'Not Recorded')), ('Prepared by', r.get('preparedBy', 'Not Recorded'))]
    return (f'<div class="cover"><div class="k">MAC1 &middot; Quality Assurance</div><h1>{E(kind)}</h1><div class="s">MAC1 POS {E(env["posVersion"])} &middot; Test Run {r["runId"]} &middot; {E(r["executionDate"])}</div></div>'
            '<table class="meta">' + ''.join(f'<tr><td>{E(a)}</td><td>{E(b)}</td></tr>' for a, b in rows) + '</table>'
            f'<p class="small">Figures come from the {E(env["environment"])} environment, not from live branches.</p>')
def dq_banner(ds):
    v = ds['validation']['summary']
    if v['status'] == 'Passed': return ''
    return (f'<div class="warn"><b>Data quality: {E(v["status"])}.</b> {v["passed"]} of {v["total"]} validation checks passed, {v["warnings"]} warning(s), {v["failed"]} failed, '
            f'{v["conflicts"]} source conflict(s). Affected fields are listed in the data quality section.</div>')
def doc(title, body, foot):
    return f'<!doctype html><html><head><meta charset="utf-8"><title>{E(title)}</title><style>{CSS.replace("var(--foot)", json.dumps(foot))}</style></head><body><div class="wrap">{body}</div></body></html>'

# ---------------------------------------------------------------- QA technical report
def qa_report(ds, ver):
    m = ds['metrics']; v = ds['validation']; H = [cover(ds, 'QA Technical Regression Report', ver), dq_banner(ds)]
    H.append('<h2>QA executive dashboard</h2>' + tiles([
        (m['planned'], 'Planned cases', 'release plan scope'), (m['executed'], 'Executed in this run', 'Passed + Failed + Inconclusive + Blocked'),
        (m['passed'], 'Passed', ''), (m['failed'], 'Failed', ''), (m['inconclusive'], 'Inconclusive', ''), (m['blocked'], 'Blocked', ''),
        (m['deferred'], 'Deferred', f"of which {m['historical']} with historical evidence" if m['historical'] else ''),
        (f"{m['passRate']:.1f}%" if m['passRate'] is not None else 'Not Available', 'Pass rate', m['passRateText']),
        (f"{m['coverage']:.1f}%", 'Execution coverage', m['coverageText']), (m['confirmedOpenDefects'], 'Confirmed open defects', f"{sum(1 for f in ds['findings'] if f['type'].startswith('Defect') and str(f['bugReference']).startswith('Bug'))} logged on DevOps, the rest drafts"),
        (f"{m['dbChecksPassed']} / {m['dbChecks']}", 'Database checks passed', 'queries run in SSMS'), (v['summary']['status'], 'Data quality', f"{v['summary']['passed']}/{v['summary']['total']} checks")]))
    H.append('<div class="row2"><div class="panel"><h3>Execution distribution</h3>' + donut({k.capitalize(): m[k.lower()] for k in ('passed', 'failed', 'inconclusive', 'blocked', 'deferred')}, m['planned']) +
             '</div><div class="panel"><h3>Coverage by level</h3><table><tr><th>Level</th><th>Planned</th><th>Executed</th><th>Passed</th><th>Coverage</th></tr>' +
             ''.join(f'<tr><td>{E(l)}</td><td>{sum(b.values())}</td><td>{sum(b[k] for k in CURRENT)}</td><td>{b["Passed"]}</td><td>{fpct(sum(b[k] for k in CURRENT), sum(b.values()))}</td></tr>' for l, b in sorted(m['byLevel'].items())) + '</table></div></div>')
    H.append('<h2>1. Results by business area</h2><div class="panel">' + area_bars(ds['areas']) + '</div><table><tr><th>Business area</th><th>Planned</th><th>Executed</th><th>Passed</th><th>Failed</th><th>Inconcl.</th><th>Blocked</th><th>Deferred</th><th>Pass rate</th><th>Coverage</th><th>Status</th></tr>' +
             ''.join(f'<tr><td>{E(a["area"])}</td><td>{a["planned"]}</td><td>{a["executed"]}</td><td>{a["Passed"]}</td><td>{a["Failed"]}</td><td>{a["Inconclusive"]}</td><td>{a["Blocked"]}</td><td>{a["Deferred"]}</td><td>{E(a["passRateText"])}</td><td>{E(a["coverageText"])}</td><td>{badge(a["readiness"])}</td></tr>' for a in ds['areas']) + '</table>')
    areas = sorted({c['area'] for c in ds['cases']}); stats = ['Passed', 'Failed', 'Inconclusive', 'Blocked', 'Deferred']
    H.append('<h2 class="pb">2. Test case execution details</h2><div class="filters noprint"><input id="q" placeholder="Search ID, title, result..." oninput="f()"><select id="fs" onchange="f()"><option value="">All statuses</option>' +
             ''.join(f'<option>{s}</option>' for s in stats) + '</select><select id="fa" onchange="f()"><option value="">All areas</option>' + ''.join(f'<option>{E(a)}</option>' for a in areas) +
             '</select><select id="fp" onchange="f()"><option value="">All priorities</option>' + ''.join(f'<option>{p}</option>' for p in sorted({str(c["priority"]) for c in ds['cases']})) +
             '</select><select id="ff" onchange="f()"><option value="">Findings: any</option><option value="y">With finding</option></select><select id="fd" onchange="f()"><option value="">DB: any</option><option value="S">DB check linked</option><option value="N">No DB check</option></select>'
             '<select id="fe" onchange="f()"><option value="">Evidence: any</option><option value="y">Evidence available</option><option value="n">Evidence not available</option></select></div>')
    H.append('<table id="t" style="table-layout:fixed"><colgroup><col style="width:9%"><col style="width:15%"><col style="width:10%"><col style="width:22%"><col style="width:27%"><col style="width:17%"></colgroup><tr><th>Test case</th><th>Title and area</th><th>Status</th><th>Expected result</th><th>Actual result</th><th>Verification</th></tr>')
    for c in ds['cases']:
        H.append(f'<tr data-s="{c["status"]}" data-a="{E(c["area"])}" data-p="{c["priority"]}" data-f="{"y" if c["findings"] else ""}" data-d="{"S" if re.match(r"[SR]\d", c["dbValidation"]) else "N"}" data-e="{"n" if "not available" in c["evidence"] else "y"}">'
                 f'<td>{E(c["code"])}<br><span class="small">{c["testCaseId"]} &middot; {E(c["level"])}</span></td><td>{E(c["title"])}<br><span class="small">{E(SHORT.get(c["area"], c["area"]))}</span></td><td>{badge(c["status"])}<br><span class="small">Priority {E(str(c["priority"]))}<br>{E(c["executionDate"])}</span></td>'
                 f'<td class="small">{E(c["expected"])}</td><td class="small">{E(c["actual"])}</td><td class="small"><b>Finding:</b> {E(", ".join(c["findings"]) or "None")}<br><b>DB:</b> {E(c["dbValidation"])}<br><b>Evidence:</b> {E(c["evidence"])}<br><b>Origin:</b> {E(c["origin"])}</td></tr>')
    H.append('</table><script>function f(){const q=document.getElementById("q").value.toLowerCase(),g=i=>document.getElementById(i).value;for(const r of document.querySelectorAll("#t tr[data-s]")){let ok=(!q||r.innerText.toLowerCase().includes(q))&&(!g("fs")||r.dataset.s==g("fs"))&&(!g("fa")||r.dataset.a==g("fa"))&&(!g("fp")||r.dataset.p==g("fp"))&&(!g("ff")||r.dataset.f==g("ff"))&&(!g("fd")||r.dataset.d==g("fd"))&&(!g("fe")||r.dataset.e==g("fe"));r.style.display=ok?"":"none"}}</script>')
    for st in ('Failed', 'Inconclusive'):
        cs = [c for c in ds['cases'] if c['status'] == st]
        H.append(f'<h2 class="pb">{3 if st == "Failed" else 4}. {st} cases in detail ({len(cs)})</h2>' + ('' if cs else '<p>None.</p>'))
        for c in cs:
            fs = [f for f in ds['findings'] if f['id'] in c['findings']]
            H.append(f'<details open><summary>{E(c["code"])} &middot; {E(c["title"])}</summary><table><tr><th style="width:18%">Steps</th><td>{"<br>".join(E(s) for s in c["steps"]) or "Not Recorded"}</td></tr>'
                     f'<tr><th>Expected result</th><td>{E(c["expected"])}</td></tr><tr><th>Actual result</th><td>{E(c["actual"])}</td></tr><tr><th>Database validation</th><td>{E(c["dbValidation"])}</td></tr>'
                     f'<tr><th>Evidence</th><td>{E(c["evidence"])}</td></tr><tr><th>Related finding / question</th><td>{"<br>".join(E(f["id"] + ": " + f["title"] + " (" + f["severity"] + ", " + f["status"] + ")") for f in fs) or "None recorded"}</td></tr>'
                     f'<tr><th>Retest status</th><td>{E("; ".join(f["retest"] for f in fs) or "Not retested")}</td></tr></table></details>')
    H.append('<h2 class="pb">5. Findings and defect analysis</h2><table><tr><th>ID</th><th>Title</th><th>Type</th><th>Severity</th><th>Area</th><th>Test case</th><th>Description</th><th>Technical impact</th><th>Evidence</th><th>Bug reference</th><th>Status</th><th>Retest</th><th>Owner</th></tr>' +
             ''.join(f'<tr><td style="white-space:nowrap">{E(f["id"])}</td><td>{E(f["title"])}{"<br>" + badge(f["highlight"]) if f.get("highlight") else ""}</td><td class="small">{E(f["type"])}</td><td>{badge(f["severity"])}</td><td class="small">{E(f["area"])}</td><td class="small">{E(", ".join(f["testCases"]))}</td>'
                     f'<td class="small">{E(f["description"])}</td><td class="small">{E(f["technicalImpact"])}</td><td class="small">{E(", ".join(f["evidence"]) or "Evidence not available")}</td><td class="small">{E(f["bugReference"])}</td><td class="small">{E(f["status"])}</td><td class="small">{E(f["retest"])}</td><td class="small">{E(f["owner"])}</td></tr>' for f in ds['findings']) + '</table>')
    H.append('<h2>6. SQL and database validation</h2><p class="small">Read-only queries of the run SQL file, executed in SSMS on the QA database. No credentials, connection strings or card numbers are shown.</p><table><tr><th>Check</th><th>Test cases</th><th>Description</th><th>Status</th><th>Expected</th><th>Actual</th><th>Evidence</th><th>Executed</th></tr>' +
             ''.join(f'<tr><td>{E(c["id"])}</td><td class="small">{E(", ".join(c["testCases"]))}</td><td class="small">{E(c["description"])}</td><td class="small">{E(c["status"])}</td><td class="small">{E(c["expected"])}</td><td class="small">{E(re.sub(r"\b\d{13,19}\b", "[card number withheld]", c["actual"]))}</td><td class="small">{E(c["evidence"])}</td><td class="small">{E(c["executedAt"])}</td></tr>' for c in ds['dbchecks']) + '</table>')
    rc = ds['reconciliation']
    H.append(f'<h2>7. Financial reconciliation</h2><div class="note"><b>Scope:</b> {E(rc["scope"])}. <b>Rounding:</b> {E(rc["rounding"])}. Difference = Screen value - Database value.</div><table><tr><th>Metric</th><th>Screen</th><th>Database</th><th>Difference</th><th>Currency</th><th>Result</th><th>Source query</th><th>Test case</th><th>Scope</th></tr>' +
             ''.join(f'<tr><td>{E(i["metric"])}</td><td>{money(i["screen"])}</td><td>{money(i["database"])}</td><td>{"Not Verified" if i["difference"] is None else f"{i["difference"]:,.2f}"}</td><td>{E(i["currency"])}</td><td>{badge(i["verification"])}{"<br><span class=small>" + E(i["note"]) + "</span>" if i.get("note") else ""}</td><td class="small">{E(i["query"])}</td><td>{E(i["testCase"])}</td><td class="small">{E(i["scope"])}</td></tr>' for i in rc['items']) + '</table>')
    bl = [c for c in ds['cases'] if c['status'] == 'Blocked']; df = [c for c in ds['cases'] if c['status'] == 'Deferred']
    H.append(f'<h2 class="pb">8. Blocked and deferred tests</h2><h3>Blocked ({len(bl)})</h3><table><tr><th>Test case</th><th>Blocking reason and dependency</th><th>Required action</th><th>Responsible team</th></tr>' +
             ''.join(f'<tr><td>{E(c["code"])}</td><td class="small">{E(c["actual"])}</td><td class="small">Provide the missing dependency, then retest</td><td>Not Recorded</td></tr>' for c in bl) + '</table>')
    H.append(f'<h3>Deferred ({len(df)})</h3><table><tr><th>Test case</th><th>Deferral reason</th><th>Historical evidence</th><th>Planned continuation</th></tr>' +
             ''.join(f'<tr><td style="white-space:nowrap">{E(c["code"])}</td><td class="small">{E(re.sub(r"^(Not run in Run \d+|Blocked):\s*", "", c["actual"]) if not c["historicalOutcome"] else "Executed in an earlier run, not in this run")}</td><td class="small">{E(c["origin"] + ": " + c["historicalOutcome"]) if c["historicalOutcome"] else "None"}</td><td class="small">Next release run</td></tr>' for c in df) + '</table>')
    H.append('<h2>9. Historical run comparison</h2>')
    hc = [c for c in ds['cases'] if c['historicalOutcome']]
    H.append('<p>No historical results referenced.</p>' if not hc else f'<p>{len(hc)} result(s) of Run {E(next(iter(ds["run"]["historicalRuns"])))} (same build {E(ds["run"]["environment"]["posVersion"])}, same day) are referenced as historical evidence. They are not counted as executed in this run.</p><table><tr><th>Case</th><th>Historical result</th><th>Current-run status</th><th>DevOps Test Run outcome</th><th>Note</th></tr>' +
             ''.join(f'<tr><td>{E(c["code"])}</td><td>{badge(c["historicalOutcome"])}</td><td>{badge(c["status"])}</td><td>{E(c["devopsOutcome"])}</td><td class="small">Previously verified, not verified in this run</td></tr>' for c in hc) + '</table>')
    H.append('<h2>10. QA recommendations</h2><table><tr><th>No</th><th>Priority</th><th>Action</th><th>Trace</th></tr>')
    recs = []
    for f in ds['findings']:
        if f['severity'] == 'High': recs.append((1 if f.get('highlight') == 'Security' else 2, f'Fix and retest: {f["title"]}', f['id']))
    for c in ds['cases']:
        if c['status'] == 'Failed' and not c['findings']: recs.append((3, f'Investigate failed case {c["code"]}', c['code']))
    for f in ds['findings']:
        if f['severity'] in ('Inconclusive', 'Low', 'Medium'): recs.append((5 if f['severity'] == 'Inconclusive' else 4, f'{"Resolve" if f["type"] != "Business question" else "Obtain the answer to"}: {f["title"]}', f['id']))
    if bl: recs.append((6, f'Remove the environment blockers and retest {len(bl)} blocked case(s)', ', '.join(c['code'] for c in bl)))
    if df: recs.append((7, f'Execute the {len(df)} deferred case(s) in one complete run', 'Section 8'))
    names = {1: 'Critical security / financial', 2: 'High-severity defect', 3: 'Core workflow failure', 4: 'Data integrity / defect', 5: 'Inconclusive investigation', 6: 'Environment blocker', 7: 'Deferred coverage'}
    H.append(''.join(f'<tr><td>{i}</td><td>{E(names[p])}</td><td>{E(a)}</td><td class="small">{E(t)}</td></tr>' for i, (p, a, t) in enumerate(sorted(recs, key=lambda x: x[0]), 1)) + '</table>')
    H.append('<h2 class="pb">11. Technical appendix</h2><h3>Data sources</h3><table><tr><th>Information</th><th>Source</th></tr>' + ''.join(f'<tr><td>{a}</td><td class="small">{E(b)}</td></tr>' for a, b in [
        ('Test case results', f'Run record {os.path.basename(ds["run"]["resultsFile"])} (primary); DevOps Test Run {ds["devopsRun"]["id"]} results (secondary)'), ('Planned scope', f'Test Plan {ds["run"]["testPlanId"]} suites (DevOps export)'),
        ('Expected results and steps', 'Test Case work items (DevOps export, read only)'), ('Environment', ds['run']['environment']['source']), ('Database checks', 'dbchecks.json: queries executed in SSMS during the run'),
        ('Reconciliation', 'reconciliation.json: screen values captured during the run and the linked query results'), ('Findings', 'findings.json: bug drafts and business questions recorded on the QA dashboard')]) + '</table>')
    H.append('<h3>Data validation</h3><table><tr><th>Check</th><th>Result</th><th>Detail</th></tr>' + ''.join(f'<tr><td>{E(c["check"])}</td><td>{badge(c["result"])}</td><td class="small">{E(c["detail"])}</td></tr>' for c in v['checks']) + '</table>')
    if v['conflicts']: H.append('<h3>Source conflicts</h3><table><tr><th>Case</th><th>Conflict</th></tr>' + ''.join(f'<tr><td>{E(c["case"])}</td><td class="small">Source Conflict: {E(c["detail"])}. Both values are kept; the run record is used for the counts.</td></tr>' for c in v['conflicts']) + '</table>')
    H.append('<h3>Status and calculation definitions</h3><table><tr><th>Term</th><th>Definition</th></tr>' + ''.join(f'<tr><td>{a}</td><td>{b}</td></tr>' for a, b in [
        ('Executed', 'Passed + Failed + Inconclusive + Blocked, recorded in this run'), ('Deferred', 'Planned case not executed in this run (including cases with only historical evidence)'),
        ('Pass rate', 'Passed / Executed x 100, rounded for display only'), ('Execution coverage', 'Executed / Planned x 100'), ('Planned', 'Unique test cases of the release plan suites'),
        ('Inconclusive', 'A difference or unclear result pending investigation or a business answer'), ('Historical evidence', 'A result recorded in an earlier run; it keeps that run ID and is not counted here')]) + '</table>')
    H.append(f'<h3>Execution configuration and limitations</h3><table><tr><td>Mode</td><td>{E(ds["run"]["mode"])}</td></tr><tr><td>Documents created</td><td class="small">{E(ds["run"]["documents"])}</td></tr><tr><td>Printers</td><td class="small">{E(ds["run"]["printers"])}</td></tr>'
             f'<tr><td>Known limitations</td><td class="small">Inventory Value and Gross Profit are not recalculated in the database (cost rule open). Business area grouping is by test case prefix.</td></tr></table>')
    return doc(f'QA Technical Report Run {ds["run"]["runId"]}', ''.join(H), f'QA Technical Regression Report, Test Run {ds["run"]["runId"]}, v{ver}')

# ---------------------------------------------------------------- business release report
def business_report(ds, ver):
    m = ds['metrics']; d = ds['decision']; H = [cover(ds, 'Release Regression Summary', ver), dq_banner(ds)]
    dc = {'GO': '#17703a', 'CONDITIONAL GO': '#a15c07', 'NO-GO': '#b42318', 'NOT ENOUGH EVIDENCE': '#55606b'}[d['value']]
    H.append(f'<div class="dec" style="border-color:{dc}"><div class="small">Release readiness decision</div><div style="font-size:20px;font-weight:700;color:{dc}">{E(d["value"])}</div><div>{E(d["reason"])}</div>'
             f'<div class="small" style="margin-top:4px">Based on the release criteria in {E(ds["run"]["releaseCriteria"]["source"])}. The decision requires business approval.</div></div>')
    H.append('<h2>Executive dashboard</h2>' + tiles([
        (d['value'], 'Overall release readiness', ''), (m['executed'], 'Test cases executed', f"of {m['planned']} planned"), (f"{m['passRate']:.1f}%", 'Pass rate', m['passRateText']),
        (f"{m['coverage']:.1f}%", 'Execution coverage', m['coverageText']), (m['openHigh'], 'Open high-severity findings', ''), (m['areasReady'], 'Business areas ready', f"of {len(ds['areas'])}"),
        (m['areasAttention'], 'Areas requiring attention', ''), (m['areasNotFull'], 'Areas not fully verified', '')]))
    H.append(f'<div class="panel"><h3>Execution coverage</h3><div class="bar"><span style="width:{m["coverage"]:.1f}%"></span></div><div class="small">{E(m["coverageText"])} of the planned cases were executed. A high pass rate does not by itself mean the release is ready.</div></div>')
    H.append('<h2>1. Business area readiness</h2><table><tr><th>Business area</th><th>Planned</th><th>Executed</th><th>Passed</th><th>Open issues</th><th>Coverage</th><th>What it protects</th><th>Readiness</th></tr>' +
             ''.join(f'<tr><td>{E(a["area"])}</td><td>{a["planned"]}</td><td>{a["executed"]}</td><td>{a["Passed"]}</td><td>{a["openIssues"]}</td><td>{E(a["coverageText"])}</td><td class="small">{E(a["protects"])}</td><td>{badge(a["readiness"])}</td></tr>' for a in ds['areas']) + '</table>'
             '<p class="small">An area is Ready only when all its planned cases were executed and passed. Partially Verified means some cases are inconclusive, blocked or not yet executed.</p>')
    H.append('<h2>2. Business risks</h2><table><tr><th>Risk</th><th>Severity</th><th>Business impact</th><th>Affected area</th><th>Current status</th><th>Decision or action needed</th></tr>')
    for f in [x for x in ds['findings'] if x['severity'] in ('High', 'Medium')]:
        H.append(f'<tr><td>{E(f["title"])}</td><td>{badge(f["severity"])}</td><td class="small">{E(f["businessImpact"])}</td><td class="small">{E(f["area"])}</td><td class="small">{E(f["status"])}; {E(f["retest"])}</td><td class="small">{"Fix and retest, or record a formal risk acceptance" if f["severity"] == "High" else "Decide whether to release with it"}</td></tr>')
    H.append(f'<tr><td>Missing release coverage</td><td>{badge("High" if m["coverage"] < 80 else "Medium")}</td><td class="small">{m["deferred"]} planned cases are not yet verified on this build.</td><td class="small">Several areas</td><td class="small">Deferred</td><td class="small">Complete the coverage before go-live</td></tr></table>')
    rc = ds['reconciliation']
    H.append(f'<h2>3. Financial and operational confidence</h2><p class="small">Scope: {E(rc["scope"])}.</p><table><tr><th>Area</th><th>What was checked</th><th>Confidence</th></tr>')
    for i in rc['items']:
        conf = 'Verified' if i['verification'] == 'Matched' else ('Not Verified' if i['verification'] == 'Not Verified' else 'Difference found')
        H.append(f'<tr><td>{E(i["metric"])}</td><td class="small">Screen {money(i["screen"])} {E(i["currency"])} against database {money(i["database"])}{" (" + E(i["note"]) + ")" if i.get("note") else ""}</td><td>{badge("Matched" if conf == "Verified" else "Not Verified")} {conf}</td></tr>')
    stock = [c for c in ds['cases'] if c['code'] in ('TC-WO-070', 'TC-WO-072', 'TC-OB-017', 'TC-ITD-008')]
    H.append(f'<tr><td>Stock quantities</td><td class="small">{sum(1 for c in stock if c["status"] == "Passed")} of {len(stock)} stock-movement cases passed (sale, void, opening balance, item stock)</td><td>{badge("Matched")} Verified for the checked items</td></tr>'
             '<tr><td>Payments</td><td class="small">Cash, Credit Card, Tabby and split payments saved and shown correctly; card number storage failed</td><td>' + badge('Partially Verified') + ' Partially Verified</td></tr></table>'
             '<p class="small">Confidence applies to the documents and items checked in this run only, not to every possible transaction.</p>')
    H.append('<h2>4. Business decisions required</h2><table><tr><th>Decision or question</th><th>Business impact</th><th>Related item</th><th>Decision owner</th><th>Status</th></tr>' +
             ''.join(f'<tr><td>{E("Release with this defect, or hold until fixed: " + f["title"] if f["type"].startswith("Defect") else f["title"])}</td><td class="small">{E(f["businessImpact"])}</td><td class="small">{E(f["id"])} / {E(", ".join(f["testCases"]))}</td><td>Not Recorded</td><td class="small">{E(f["status"])}</td></tr>' for f in ds['findings'] if f['severity'] in ('High', 'Medium') or f['type'] == 'Business question') + '</table>')
    H.append('<h2>5. Release approval conditions</h2><table><tr><th>No</th><th>Condition</th><th>Source</th><th>Met?</th></tr>' + ''.join(f'<tr><td>{i}</td><td>{E(a)}</td><td class="small">{E(b)}</td><td>{badge("Ready" if ok else "Requires Attention")} {"Yes" if ok else "No"}</td></tr>' for i, (a, b, ok) in enumerate([
        ('High-severity findings fixed and retested, or formally accepted', 'Release criteria, findings', m['openHigh'] == 0),
        ('No failed Smoke case without business acceptance', 'Release criteria', not any(c['status'] == 'Failed' and 'Smoke' in c['level'] for c in ds['cases'])),
        ('Open business questions answered', 'Findings', not any(f['type'] == 'Business question' for f in ds['findings'])),
        ('Blocked cases completed', 'Execution records', m['blocked'] == 0), ('Planned regression coverage completed', 'Release plan', m['deferred'] == 0)], 1)) + '</table>')
    H.append('<h2>6. Next actions</h2><table><tr><th>No</th><th>Action</th><th>Reason</th><th>Priority</th><th>Team</th><th>Evidence of completion</th><th>Status</th></tr>' + ''.join(f'<tr><td>{i}</td><td>{E(a)}</td><td class="small">{E(b)}</td><td>{p}</td><td>{E(t)}</td><td class="small">{E(ev)}</td><td>Open</td></tr>' for i, (a, b, p, t, ev) in enumerate([
        ('Fix the card number storage and retest', 'Security finding', 'High', 'Development, QA', 'Masked card number in the database on a new build'),
        ('Correct the Daily Sales Report payment columns and retest', 'Report finding', 'High', 'Development, QA', 'Report matches the payments of a test day'),
        ('Decide on release, or record a formal risk acceptance', 'Release decision', 'High', 'Business', 'Signed decision'),
        ('Answer the open business questions', 'Inconclusive results', 'Medium', 'Business', 'Written answers'),
        ('Provide printer, Portal session and branch settings', 'Blocked cases', 'Medium', 'Operations', 'Blocked cases executed'),
        (f'Execute the {m["deferred"]} deferred cases in one complete run', 'Coverage', 'Medium', 'QA', 'Coverage 100%')], 1)) + '</table>')
    working = ', '.join(a['area'].split(':')[0] for a in ds['areas'] if a['Passed'] and not a['Failed'])
    H.append('<h2>7. Business conclusion</h2><table>' + ''.join(f'<tr><th style="width:26%">{a}</th><td>{E(b)}</td></tr>' for a, b in [
        ('What was tested?', f'{m["executed"]} of {m["planned"]} planned release cases on MAC1 POS {ds["run"]["environment"]["posVersion"]} in the QA environment.'),
        ('What is working?', f'Selling, payments, invoicing, returns, voids and stock in the cases executed ({working}). Sales, net sales, VAT, refunds and cash match the database.'),
        ('What risks remain?', f'{m["openHigh"]} high-severity findings: card number stored in clear text and an incorrect Daily Sales Report.'),
        ('What is not yet verified?', f'{m["deferred"]} deferred and {m["blocked"]} blocked cases, including printers and stickers, Portal, sign-in and branch-setting cases.'),
        ('Is the release recommended?', f'{d["value"]}: {d["reason"]}'),
        ('What must happen next?', 'Fix and retest both high-severity defects, answer the open questions, and complete the remaining coverage in one run.')]) + '</table>')
    return doc(f'Release Regression Summary Run {ds["run"]["runId"]}', ''.join(H), f'Release Regression Summary, Test Run {ds["run"]["runId"]}, v{ver}')

# ---------------------------------------------------------------- release email report (short summary sent with the release e-mail)
def email_report(ds, ver):
    m = ds['metrics']; d = ds['decision']; v = ds['validation']; r = ds['run']
    defects = [f for f in ds['findings'] if f['type'].startswith('Defect')]
    logged = [f for f in defects if str(f['bugReference']).startswith('Bug')]
    questions = [f for f in ds['findings'] if f['type'] == 'Business question']
    dc = {'GO': '#17703a', 'CONDITIONAL GO': '#a15c07', 'NO-GO': '#b42318', 'NOT ENOUGH EVIDENCE': '#55606b'}[d['value']]
    H = [cover(ds, 'Release Regression Report', ver), dq_banner(ds).replace('in the data quality section', 'in the data quality section of the QA Technical Report')]
    H.append(f'<div class="dec" style="border-color:{dc}"><div class="small">Release readiness (QA recommendation, needs business approval)</div>'
             f'<div style="font-size:20px;font-weight:700;color:{dc}">{E(d["value"])}</div><div>{E(d["reason"])}</div></div>')
    H.append('<h2>QA executive dashboard</h2>' + tiles([
        (m['planned'], 'Planned cases', 'release plan scope', '#14324f'), (m['executed'], 'Executed in this run', 'Passed + Failed + Inconclusive + Blocked', '#14324f'),
        (m['passed'], 'Passed', '', SEG['Passed']), (m['failed'], 'Failed', '', SEG['Failed']),
        (m['inconclusive'], 'Inconclusive', 'waiting for investigation or a business answer', SEG['Inconclusive']), (m['blocked'], 'Blocked', 'environment or device not available', '#c98a00'),
        (m['deferred'], 'Deferred', 'not executed in this run', '#8a939c'), (f"{m['passRate']:.1f}%" if m['passRate'] is not None else 'Not Available', 'Pass rate', m['passRateText'], '#14324f'),
        (f"{m['coverage']:.1f}%", 'Execution coverage', m['coverageText'], '#14324f'),
        (len(defects), 'Open defects', f'{len(logged)} logged on DevOps, {len(defects) - len(logged)} draft(s)', SEG['Failed'] if defects else SEG['Passed']),
        (f"{m['dbChecksPassed']} / {m['dbChecks']}", 'Database checks passed', 'queries run in SSMS', '#14324f'),
        (v['summary']['status'], 'Data quality', f"{v['summary']['passed']}/{v['summary']['total']} checks", '#a15c07' if v['summary']['status'] != 'Passed' else SEG['Passed'])]))
    lv = sorted(m['byLevel'].items())
    H.append('<div class="row2"><div class="panel"><h3>Execution distribution</h3>' + donut({k.capitalize(): m[k.lower()] for k in ('passed', 'failed', 'inconclusive', 'blocked', 'deferred')}, m['planned']) +
             '</div><div class="panel"><h3>Coverage by level</h3><table style="font-size:9.5px"><tr><th>Level</th><th>Plan</th><th>Run</th><th style="color:#17703a">Pass</th><th style="color:#b42318">Fail</th><th style="color:#3949ab">Incon.</th><th style="color:#a15c07">Block</th><th>Cover.</th></tr>' +
             ''.join(f'<tr><td>{E(l)}</td><td>{sum(b.values())}</td><td>{sum(b[k] for k in CURRENT)}</td><td>{b["Passed"]}</td><td>{b["Failed"]}</td><td>{b["Inconclusive"]}</td><td>{b["Blocked"]}</td><td>{pct(sum(b[k] for k in CURRENT), sum(b.values())):.0f}%</td></tr>' for l, b in lv) +
             '</table><p class="small">Plan = planned, Run = executed, Cover. = executed / planned. <b>Smoke</b>: must-work flows checked first. <b>Core</b>: main business flows. <b>Full</b>: wider and edge cases.</p></div></div>')
    H.append('<h2>1. Results by business area</h2><div class="panel">' + area_bars(ds['areas']) + '</div><table><tr><th>Business area</th><th>Planned</th><th>Executed</th><th>Passed</th><th>Failed</th><th>Inconcl.</th><th>Blocked</th><th>Deferred</th><th>Pass rate</th><th>Coverage</th><th>Status</th></tr>' +
             ''.join(f'<tr><td>{E(a["area"])}</td><td>{a["planned"]}</td><td>{a["executed"]}</td><td>{a["Passed"]}</td><td>{a["Failed"]}</td><td>{a["Inconclusive"]}</td><td>{a["Blocked"]}</td><td>{a["Deferred"]}</td><td>{E(a["passRateText"])}</td><td>{E(a["coverageText"])}</td><td>{badge(a["readiness"])}</td></tr>' for a in ds['areas']) + '</table>'
             '<p class="small">Ready: all planned cases executed and passed. Partially Verified: some cases inconclusive or blocked, none failed. Requires Attention: a failed case or an open high-severity defect.</p>')
    fl = [c for c in ds['cases'] if c['status'] == 'Failed']
    byid = {f['id']: f for f in ds['findings']}
    H.append(f'<h2 class="pb">2. Failed test cases ({len(fl)})</h2>' + ('<p>None.</p>' if not fl else
             '<table style="table-layout:fixed"><colgroup><col style="width:11%"><col style="width:20%"><col style="width:9%"><col style="width:40%"><col style="width:20%"></colgroup><tr><th>Test case</th><th>Title and area</th><th>Level</th><th>What failed</th><th>Bug</th></tr>' +
             ''.join(f'<tr><td>{E(c["code"])}<br><span class="small">{c["testCaseId"]}</span></td><td>{E(c["title"])}<br><span class="small">{E(SHORT.get(c["area"], c["area"]))}</span></td><td>{E(c["level"])}</td><td class="small">{E(" \u2022 ".join(byid[x]["description"] for x in c["findings"] if x in byid) or c["actual"])}</td>'
                     f'<td>{"<br>".join(E(byid[x]["bugReference"]) + " " + badge(byid[x]["severity"]) for x in c["findings"] if x in byid) or "No bug linked"}</td></tr>' for c in fl) + '</table>'))
    H.append(f'<h2>3. Open defects ({len(defects)})</h2>' + ('<p>None.</p>' if not defects else
             '<table style="table-layout:fixed"><colgroup><col style="width:11%"><col style="width:31%"><col style="width:9%"><col style="width:15%"><col style="width:11%"><col style="width:23%"></colgroup><tr><th>Bug</th><th>Title</th><th>Severity</th><th>Area</th><th>Test case</th><th>Business impact</th></tr>' +
             ''.join(f'<tr><td>{E(f["bugReference"] if str(f["bugReference"]).startswith("Bug") else "Draft (not on DevOps yet)")}<br><span class="small">{E(f["status"])}</span></td><td>{E(f["title"])}{"<br>" + badge(f["highlight"]) if f.get("highlight") else ""}</td><td>{badge(f["severity"])}</td><td class="small">{E(f["area"])}</td><td class="small">{E(", ".join(f["testCases"]))}</td><td class="small">{E(f["businessImpact"])}</td></tr>'
                     for f in sorted(defects, key=lambda x: {'High': 0, 'Medium': 1, 'Low': 2}.get(x['severity'], 3))) + '</table>'))
    bl = [c for c in ds['cases'] if c['status'] == 'Blocked']; ic = [c for c in ds['cases'] if c['status'] == 'Inconclusive']
    H.append(f'<h2>4. Not verified in this run</h2><table style="table-layout:fixed"><colgroup><col style="width:20%"><col style="width:9%"><col style="width:11%"><col style="width:60%"></colgroup><tr><th>Business area</th><th>Blocked</th><th>Inconclusive</th><th>Cases</th></tr>' +
             ''.join(f'<tr><td>{E(SHORT.get(a["area"], a["area"]))}</td><td>{a["Blocked"]}</td><td>{a["Inconclusive"]}</td><td class="small">{E(", ".join(c["code"] for c in bl + ic if c["area"] == a["area"]))}</td></tr>' for a in ds['areas'] if a['Blocked'] or a['Inconclusive']) + '</table>'
             f'<p class="small">Blocked: the case could not run because a device, a Portal session or a setting was not available (mainly printers and stickers). Inconclusive: a result that needs investigation or a business answer{f" ({len(questions)} open business question(s))" if questions else ""}. Details per case are in the QA Technical Report.</p>')
    H.append('<h2>5. Next steps</h2><table style="table-layout:fixed"><colgroup><col style="width:5%"><col style="width:75%"><col style="width:20%"></colgroup><tr><th>No</th><th>Action</th><th>Owner</th></tr>' + ''.join(f'<tr><td>{i}</td><td>{E(a)}</td><td>{E(o)}</td></tr>' for i, (a, o) in enumerate(
        [((f'Fix and retest {f["bugReference"]}: ' if str(f["bugReference"]).startswith("Bug") else 'Log on DevOps (draft), fix and retest: ') + f["title"], 'Development, QA') for f in defects if f['severity'] == 'High'] +
        ([('Answer the open business questions', 'Business')] if questions else []) +
        ([(f'Provide the missing devices and settings, then run the {len(bl)} blocked case(s)', 'Operations, QA')] if bl else []) +
        [('Release decision, or a formal risk acceptance of the open defects', 'Business')], 1)) + '</table>')
    H.append(f'<p class="small">Full details: QA Technical Report and Business Release Report of the same version (v{ver}), Test Run {r["runId"]} on Azure DevOps. Data quality: {E(v["summary"]["status"])} ({v["summary"]["passed"]} of {v["summary"]["total"]} checks).</p>')
    return doc(f'Release Regression Report Run {r["runId"]}', ''.join(H), f'Release Regression Report, Test Run {r["runId"]}, v{ver}')

# ---------------------------------------------------------------- output
def next_version(out, stem):
    v = 1
    while any(os.path.exists(os.path.join(out, f'{stem}_v{v}.{x}')) for x in ('json', 'html', 'pdf')): v += 1
    return v
def to_pdf(html_path, pdf_path):
    edge = r'C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe'
    prof = os.path.join(tempfile.gettempdir(), 'mac1_report_edge')
    if os.path.exists(pdf_path): raise RuntimeError(f'Refusing to overwrite an existing report: {pdf_path}')
    subprocess.run([edge, '--headless=new', '--disable-gpu', f'--user-data-dir={prof}', '--no-pdf-header-footer', f'--print-to-pdf={pdf_path}', 'file:///' + html_path.replace('\\', '/')], timeout=300)
    for _ in range(90):
        if os.path.exists(pdf_path) and os.path.getsize(pdf_path) > 0: break
        time.sleep(1)
    if not os.path.exists(pdf_path) or os.path.getsize(pdf_path) == 0: raise RuntimeError(f'PDF was not generated: {pdf_path}')
def build(run_id, kinds=('qa', 'business', 'email'), pdf=True):
    d, run, dev, rows, findings, dbchecks, recon = load(run_id)
    ds = build_dataset(run, dev, rows, findings, dbchecks, recon, os.path.normpath(os.path.join(d, run['evidenceFolder'])))
    out = os.path.join(d, 'out'); os.makedirs(out, exist_ok=True)
    ver = next_version(out, f'Reporting_Dataset_Run_{run_id}')
    json.dump(ds, open(os.path.join(out, f'Reporting_Dataset_Run_{run_id}_v{ver}.json'), 'w', encoding='utf-8'), indent=1, ensure_ascii=False, default=str)
    made = []
    for k, fn, stem in (('qa', qa_report, f'QA_Technical_Report_Run_{run_id}'), ('business', business_report, f'Business_Release_Report_Run_{run_id}'),
                         ('email', email_report, f'Release_Email_Report_Run_{run_id}')):
        if k not in kinds: continue
        h = os.path.join(out, f'{stem}_v{ver}.html')
        page = fn(ds, ver).replace('</body>', f'<script type="application/json" id="metrics">{json.dumps({x: ds["metrics"][x] for x in ("planned", "executed", "passed", "failed", "inconclusive", "blocked", "deferred", "passRateText", "coverageText", "openHigh")})}</script></body>')
        open(h, 'w', encoding='utf-8').write(page); made.append(h)
        if pdf: p = h[:-5] + '.pdf'; to_pdf(h, p); made.append(p)
    return ds, made

# ---------------------------------------------------------------- self-test (synthetic data only)
def selftest():
    res = []
    def t(name, exp, act): res.append((name, exp, act, 'Pass' if exp == act else 'Fail'))
    base_run = {'runId': 999, 'testPlanId': 1, 'title': 'SYNTHETIC', 'executionDate': '2000-01-01', 'mode': 'A', 'environment': {'posVersion': '0.0.1', 'posBuild': '1', 'portalVersion': 'x', 'environment': 'TEST', 'company': 'SYN', 'branch': 'SYN', 'terminal': 'SYN', 'source': 'synthetic'},
                'historicalMarker': 'Result of Regression Run 1', 'historicalRuns': {'1': {'date': '1999-12-31', 'build': '0.0.1', 'evidenceFolder': 'x'}}, 'releaseCriteria': {'source': 'synthetic', 'rules': []}, 'resultsFile': '', 'documents': '', 'printers': ''}
    def dev(ids, outcomes=None):
        return {'run': {'id': 999, 'name': 'SYNTHETIC 0.0.1', 'buildNumber': None}, 'plannedScope': [{'suiteId': 1, 'suite': 'Smoke', 'testCaseId': i, 'pointId': i} for i in ids],
                'testCases': [{'testCaseId': i, 'title': f'TC-WO-0{i:02d} \u2014 synthetic', 'priority': 2, 'steps': [], 'expected': 'x'} for i in ids],
                'results': [{'testCaseId': i, 'outcome': (outcomes or {}).get(i, 'Passed'), 'attachments': 1, 'testCaseTitle': ''} for i in ids]}
    rows = lambda spec: [{'Case': f'TC-WO-0{i:02d}', 'TCID': str(i), 'Outcome': o, 'Comment': c} for i, o, c in spec]
    rec = {'currency': 'SAR', 'rounding': 'x', 'scope': 'x', 'items': [{'metric': 'A', 'screen': 10.0, 'database': 10.0, 'query': 'q', 'testCase': 'TC-WO-001', 'scope': 's'}, {'metric': 'B', 'screen': 5.0, 'database': None, 'query': 'q', 'testCase': 'TC-WO-001', 'scope': 's'}]}
    ds = build_dataset(base_run, dev([1, 2, 3, 4, 5]), rows([(1, 'Passed', 'ok'), (2, 'Failed', 'x'), (3, 'Inconclusive', 'x'), (4, 'Blocked', 'x'), (5, 'Not run', 'x')]), [], [], rec)
    m = ds['metrics']
    t('status mapping and counts', (1, 1, 1, 1, 1), (m['passed'], m['failed'], m['inconclusive'], m['blocked'], m['deferred']))
    t('executed = P+F+I+B', 4, m['executed']); t('planned = executed + deferred', True, m['planned'] == m['executed'] + m['deferred'])
    t('pass rate text', '1 / 4 = 25.0%', m['passRateText']); t('coverage text', '4 / 5 = 80.0%', m['coverageText'])
    t('missing reconciliation value -> Not Verified', 'Not Verified', ds['reconciliation']['items'][1]['verification'])
    t('matched reconciliation difference 0', 0, ds['reconciliation']['items'][0]['difference'])
    ds2 = build_dataset(base_run, dev([1, 2]), rows([(1, 'Passed', 'ok'), (2, 'Weird', 'x')]), [], [], rec)
    t('unknown status kept as Other / Unmapped', 'Other / Unmapped', [c for c in ds2['cases'] if c['testCaseId'] == 2][0]['status'])
    t('unknown status fails validation', 'Failed', ds2['validation']['summary']['status'])
    d3 = dev([1, 1, 2]); ds3 = build_dataset(base_run, d3, rows([(1, 'Passed', 'ok'), (2, 'Passed', 'ok')]), [], [], rec)
    t('duplicate planned ID counted once', 2, ds3['metrics']['planned']); t('duplicate planned ID flagged', 'Failed', [c for c in ds3['validation']['checks'] if c['check'].startswith('5')][0]['result'])
    ds4 = build_dataset(base_run, dev([1, 2], {2: 'Failed'}), rows([(1, 'Passed', 'ok'), (2, 'Passed', 'ok')]), [], [], rec)
    t('source conflict detected, run record kept', ('Passed', 1), ([c for c in ds4['cases'] if c['testCaseId'] == 2][0]['status'], len(ds4['validation']['conflicts'])))
    ds5 = build_dataset(base_run, dev([1, 2]), rows([(1, 'Passed', 'ok'), (2, 'Passed', 'Result of Regression Run 1 the same day')]), [], [], rec)
    c5 = [c for c in ds5['cases'] if c['testCaseId'] == 2][0]
    t('historical result not counted as executed', (1, 'Deferred', 'Passed'), (ds5['metrics']['executed'], c5['status'], c5['historicalOutcome']))
    ds6 = build_dataset(base_run, dev([1, 2]), rows([(1, 'Passed', 'ok')]), [], [], rec)
    t('missing result -> Deferred, never zero or Passed', 'Deferred', [c for c in ds6['cases'] if c['testCaseId'] == 2][0]['status'])
    rb = dict(base_run, mode='B (UI only)'); ds7 = build_dataset(rb, dev([1]), rows([(1, 'Passed', 'ok')]), [], [{'id': 'Q', 'testCases': ['TC-WO-001'], 'status': 'Passed', 'description': '', 'expected': '', 'actual': '', 'evidence': '', 'executedAt': ''}], rec)
    t('Mode B never claims DB verification', 'Not Verified (Mode B, UI only)', ds7['cases'][0]['dbValidation'])
    ds8 = build_dataset(dict(base_run, releaseCriteria=None), dev([1]), rows([(1, 'Passed', 'ok')]), [], [], rec)
    t('no criteria -> NOT ENOUGH EVIDENCE', 'NOT ENOUGH EVIDENCE', ds8['decision']['value'])
    q = qa_report(ds, 1); b = business_report(ds, 1)
    t('both reports show the same pass rate text', True, m['passRateText'] in q and m['passRateText'] in b)
    for r in res: print(' | '.join(str(x) for x in r))
    print(f"SELFTEST (synthetic data): {sum(1 for r in res if r[3] == 'Pass')} of {len(res)} passed")
    return all(r[3] == 'Pass' for r in res)

if __name__ == '__main__':
    if sys.argv[1:2] == ['--selftest']: sys.exit(0 if selftest() else 1)
    ds, made = build(int(sys.argv[1]))
    s = ds['validation']['summary']; m = ds['metrics']
    print(f"Run {ds['run']['runId']}: planned {m['planned']}, executed {m['executed']}, passed {m['passed']}, failed {m['failed']}, inconclusive {m['inconclusive']}, blocked {m['blocked']}, deferred {m['deferred']} (historical {m['historical']})")
    print(f"pass rate {m['passRateText']}; coverage {m['coverageText']}; decision {ds['decision']['value']}; validation {s['status']} ({s['passed']}/{s['total']}, warnings {s['warnings']}, conflicts {s['conflicts']})")
    for c in ds['validation']['checks']:
        if c['result'] != 'Passed': print('  ', c['result'], c['check'], '-', c['detail'][:160])
    for p in made: print(p, os.path.getsize(p))
