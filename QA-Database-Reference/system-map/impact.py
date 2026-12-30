"""Read-only helper: what is connected to a table, an area or a story.
  python impact.py table SalReturn            tables it points to and tables that point to it
  python impact.py area payment               screens areas and tables affected
  python impact.py story 1010                 reads the story from Azure DevOps (read only)
  python impact.py text story.txt             the same from a text file
The story result is a list of points to check, not a list of defects. Data: CSV files of the date in README.md."""
import csv, json, os, re, subprocess, sys, html
H = os.path.dirname(os.path.abspath(__file__))
sys.stdout.reconfigure(encoding='utf-8')
rd = lambda n: list(csv.DictReader(open(os.path.join(H, n), encoding='utf-8')))
A = json.load(open(os.path.join(H, 'links.json'), encoding='utf-8'))['areas']

def table(name):
    rows = {r['table']: r['rows'] for r in rd('tables.csv')}
    hit = {t.lower(): t for t in rows}.get(name.lower())
    if not hit:
        near = [t for t in rows if name.lower() in t.lower()]
        sys.exit(f'No table {name}. Close names: ' + ', '.join(near[:20]))
    fk = rd('foreign_keys.csv')
    print(f'{hit}: {rows[hit]} rows on the extract date\n\nPoints to:')
    for r in fk:
        if r['table'] == hit: print(f"  {r['column']} -> {r['ref_table']}.{r['ref_column']}")
    print('\nUsed by (empty tables marked):')
    for r in fk:
        if r['ref_table'] == hit: print(f"  {r['table']}.{r['column']}" + ('' if int(rows.get(r['table'], 0)) else '  (empty)'))
    ll = [r for r in rd('logical_links.csv') if hit in (r['table'], r['target'])]
    if ll: print('\nLinks without a foreign key:')
    for r in ll: print(f"  {r['table']}.{r['column']} -> {r['target']}  {r['evidence']}")
    ar = [v['name'] for v in A.values() if hit in v['tables']]
    if ar: print('\nAreas: ' + ', '.join(ar))

def area(k):
    if k not in A: sys.exit('Areas: ' + ', '.join(A))
    a = A[k]; print(f"{a['name']}\nTables: {', '.join(a['tables'])}\nAffects:")
    for t, c, why in a['links']: print(f"  [{c}] {A[t]['name']}: {why}")
    print('Affected by: ' + ', '.join(v['name'] for v in A.values() if any(l[0] == k for l in v['links'])))

def story(txt):
    title = txt.strip().split('\n')[0]
    n = {k: len(re.findall(v['words'], txt, re.I)) for k, v in A.items()}
    head = {k for k, v in A.items() if re.search(v['words'], title, re.I)}
    main = head | {k for k in sorted(n, key=n.get, reverse=True)[:4] if n[k] >= 3}
    print(title + '\n\nMain areas: ' + ', '.join(f"{A[k]['name']} ({n[k]})" for k in main))
    miss = {}
    for k in main:
        for t, c, why in A[k]['links']:
            if not n[t]: miss.setdefault(t, []).append((c, A[k]['name'], why))
    print('\nConnected but NOT mentioned in the story:')
    for t, w in sorted(miss.items(), key=lambda x: -len(x[1])):
        print(f"  {A[t]['name']}")
        for c, m, why in w: print(f'     [{c}] from {m}: {why}')
    if not miss: print('  none')
    print('\nMentioned once or twice (read again): ' + (', '.join(A[k]['name'] for k in n if 0 < n[k] < 3 and k not in main) or 'none'))
    general = {'Permission': r'permission|privilege|role', 'Offline and Sync': r'offline|sync', 'Cancel or undo': r'cancel|void|undo|revers', 'Validation message': r'message|alert|valid', 'Print or report': r'print|report'}
    print('General points not mentioned: ' + (', '.join(g for g, r in general.items() if not re.search(r, txt, re.I)) or 'none'))
    print('\n[V] verified, [D] database only, [S] from another story')

def devops(i):
    ps = ("$ProgressPreference='SilentlyContinue';[Console]::OutputEncoding=[Text.Encoding]::UTF8;$c=[IO.File]::ReadAllText('%s')|ConvertFrom-Json;"
          "$f=(Invoke-RestMethod -UseDefaultCredentials -Uri ($c.devops.collection.TrimEnd('/')+'/_apis/wit/workitems/%d?api-version=5.0')).fields;"
          "$f.'System.Title';$f.'System.Description';$f.'Microsoft.VSTS.Common.AcceptanceCriteria';$f.'Custom.Development'") % (os.path.join(H, '..', '..', 'dashboard', 'config', 'team.json'), int(i))
    r = subprocess.run(['powershell', '-NoProfile', '-Command', ps], capture_output=True, timeout=50)
    t = r.stdout.decode('utf-8', 'replace')
    if not t.strip(): sys.exit('Story not read: ' + r.stderr.decode('utf-8', 'replace')[:300])
    return html.unescape(re.sub(r'<[^>]+>', ' ', t))

if len(sys.argv) < 3: sys.exit(__doc__)
m, v = sys.argv[1:3]
if m == 'table': table(v)
elif m == 'area': area(v)
elif m == 'story': story(devops(v))
elif m == 'text': story(open(v, encoding='utf-8').read())
else: sys.exit(__doc__)
