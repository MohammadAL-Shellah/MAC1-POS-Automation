# Local preview PDF of the planned change of Bug 3444 (icons beside each form). Reads the saved copy of rev 4. Uploads and changes nothing.
import json, re, base64, subprocess, html
B = 'C:/Users/m.alshellah/MAC1-POS-Automation/docs/portal/bug-drafts/'
F = json.load(open(B + 'Bug3444_before_edit_rev4.json', encoding='utf-8'))['fields']
old = F['Microsoft.VSTS.TCM.ReproSteps']; L = json.load(open(B + 'suggested_icons.json', encoding='utf-8'))
c = 'border:1px solid #b9c2cf;padding:5px 9px;'
t = '<div style="color:#1550a8;font-weight:bold;font-size:15px;">Forms that need an icon, with the suggested icon</div><div>The suggested icons are from Google Material Icons, Outlined style. They are suggestions, the final choice can be different.</div><table style="border-collapse:collapse;margin:3px 0 9px 0;"><tr style="background:#1550a8;color:#ffffff;">' + ''.join(f'<th style="{c}">{h}</th>' for h in ('Group', 'Form', 'Suggested icon', 'Icon name')) + '</tr>'
for g in dict.fromkeys(r[0] for r in L):
    f = [r for r in L if r[0] == g]
    for k, (_, n, i) in enumerate(f):
        t += '<tr>' + (f'<td rowspan="{len(f)}" style="{c}"><b>{g}</b> ({len(f)})</td>' if k == 0 else '') + f'<td style="{c}">{n}</td><td style="{c}"><img src="ICON:{i}" alt="{i}"></td><td style="{c}">{i}</td></tr>'
t += '</table>'
new, n = re.subn(r'<div[^>]*>Forms that need an icon\s*</div>\s*<table.*?</table>', lambda m: t, old, flags=re.S); assert n == 1
s = 'The pictures named here are only examples.'; assert s in new
new = new.replace(s, 'The table below suggests an icon for each form.')
open(B + 'Bug3444_planned_repro.html', 'w', encoding='utf-8').write(new)
b64 = lambda p: 'data:image/png;base64,' + base64.b64encode(open(p, 'rb').read()).decode()
view = re.sub(r'ICON:(\w+)', lambda m: b64(f'{B}icons/{m[1]}.png'), new)
for i in json.load(open(B + 'side_menu_icons_draft.json', encoding='utf-8'))[0]['images']:
    assert i['url'] in view, i['name']; view = view.replace(i['url'], b64(i['file']))
H = f'''<!doctype html><meta charset="utf-8"><style>@page{{size:A4;margin:12mm}}body{{font:13px "Segoe UI";color:#1b2330;-webkit-print-color-adjust:exact}}h2{{color:#163a75;font-size:19px}}ol img{{max-width:100%}}td img{{display:block;margin:auto}}tr,ol li{{break-inside:avoid}}</style><small>Preview of the planned change of Bug 3444. Not on DevOps yet.</small><h2>{html.escape(F['System.Title'])}</h2>{view}'''
N = B + 'Bug3444_Suggested_Icons_Preview'; open(N + '.html', 'w', encoding='utf-8').write(H)
js = f"const{{chromium}}=require('playwright');(async()=>{{const b=await chromium.launch();const p=await b.newPage();await p.goto('file:///{N}.html');await p.pdf({{path:'{N}.pdf',printBackground:true,preferCSSPageSize:true}});await b.close()}})()"
print(subprocess.run(['node', '-e', js], cwd=B, capture_output=True, text=True).stderr[:400] or 'pdf ok', new.count('ICON:'))
