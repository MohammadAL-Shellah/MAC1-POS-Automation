"""Layout helpers of the trainee guide v2 (colours, cards, pictures with numbered markers)."""
import html
APP = {'master': ('Master Portal', '#6b46c1', '#f3eefc'), 'portal': ('Portal', '#d9640b', '#fff3e8'),
       'mac': ('MAC1', '#1463d6', '#eaf2fe'), 'all': ('All applications', '#0f3d5c', '#eaf1f5')}
out = []; toc = []; cur = ['all']; fign = [0]
def w(s): out.append(s)
def chapter(n, app, title, goal, step=None):
    cur[0] = app; name, c, l = APP[app]; toc.append((n, title, app))
    strip = ''
    if step:
        names = ['Company', 'Terminal', 'Base setup', 'Inventory', 'Prices', 'MAC1 ready', 'Open Day', 'Stock', 'Sale', 'Return', 'Dashboard', 'Close Day']
        strip = '<div class="strip">' + ''.join(f'<span class="{"on" if i+1==step else "done" if i+1<step else ""}">{x}</span>' for i, x in enumerate(names)) + '</div>'
    w(f'</section><section class="ch {"tight" if str(n) in ("1","2","12","14","16","18","19","A") else ""}" style="--c:{c};--l:{l}"><div class="band" id="c{n}"><div class="num">{n}</div><div><div class="app">{name}</div><h1>{title}</h1></div></div>{strip}<div class="goal"><b>After this chapter you can:</b> {goal}</div>')
def h(t, app=None, new=False):
    if new: w('<div style="break-before:page"></div>')
    if app and app != cur[0]:
        n, c, l = APP[app]; w(f'<h2 style="--c:{c};--l:{l}">{t}<em>{n}</em></h2>')
    else: w(f'<h2>{t}</h2>')
def h3(t): w(f'<h3>{t}</h3>')
def p(t): w(f'<p>{t}</p>')
def ul(*a): w('<ul>' + ''.join(f'<li>{x}</li>' for x in a) + '</ul>')
def steps(*a): w('<ol class="steps">' + ''.join(f'<li>{x}</li>' for x in a) + '</ol>')
def table(head, rows, widths=None, cls=''):
    cg = '<colgroup>' + ''.join(f'<col style="width:{x}%">' for x in widths) + '</colgroup>' if widths else ''
    w(f'<table class="{cls} {"nb" if len(rows) < 10 else ""}">{cg}<thead><tr>' + ''.join(f'<th>{x}</th>' for x in head) + '</tr></thead><tbody>' + ''.join('<tr>' + ''.join(f'<td>{x}</td>' for x in r) + '</tr>' for r in rows) + '</tbody></table>')
def box(kind, t):
    lab = {'tip': 'Tip', 'care': 'Be careful', 'miss': 'Common mistake', 'ex': 'Example', 'why': 'Why it matters', 'try': 'Try it yourself'}[kind]
    w(f'<div class="box {kind}"><b>{lab}</b><div>{t}</div></div>')
TAG = {'seen': 'Checked on the screen', 'design': 'By design', 'plan': 'Planned'}
def tag(k): return f'<span class="tag {k}">{TAG[k]}</span>'
def screen(title, path, purpose, k='seen', app=None):
    n, c, l = APP[app or cur[0]]
    w(f'<div class="screen" style="--c:{c};--l:{l}"><div class="st"><b>{title}</b>{tag(k)}</div><div class="path"><i>{n}</i>{" <u>&rsaquo;</u> ".join(path)}</div><div class="pu">{purpose}</div></div>')
SCALE = {'4': .84, '5': .88, '8': .86, '9': .9, '11': .88, '12': .74, '13': .93}
def fig(name, cap, width=100, marks=()):
    width = round(width * SCALE.get(str(toc[-1][0]), 1))
    fign[0] += 1
    m = ''.join(f'<span class="mk" style="left:{x}%;top:{y}%">{i+1}</span>' for i, (x, y, t) in enumerate(marks))
    leg = '<ol class="leg">' + ''.join(f'<li>{t}</li>' for _, _, t in marks) + '</ol>' if marks else ''
    w(f'<figure style="width:{width}%"><div class="im"><img src="img/{name}.jpg">{m}</div><figcaption><b>Picture {fign[0]}.</b> <span>{cap}</span></figcaption>{leg}</figure>')
def side(name, cap, body, width=46):
    fign[0] += 1
    w(f'<div class="side"><figure style="width:{width}%"><div class="im"><img src="img/{name}.jpg"></div><figcaption><b>Picture {fign[0]}.</b> <span>{cap}</span></figcaption></figure><div class="sb">{body}</div></div>')
def flow(items, app=None):
    w('<div class="flow">' + '<s>&rsaquo;</s>'.join(f'<div style="--c:{APP[a][1]};--l:{APP[a][2]}"><b>{t}</b><span>{d}</span></div>' for a, t, d in items) + '</div>')
def check(*a): w('<div class="check"><b>Check before you continue</b>' + ''.join(f'<div><i></i>{x}</div>' for x in a) + '</div>')
CSS = """
@page{size:A4;margin:15mm 13mm 16mm}
*{box-sizing:border-box}body{font:10.1pt/1.45 'Segoe UI',Arial,sans-serif;color:#22303c;margin:0;-webkit-print-color-adjust:exact}
section{break-before:page}section:first-of-type{break-before:auto}
.band{display:flex;align-items:center;gap:16px;background:var(--c);color:#fff;border-radius:12px;padding:15px 20px}
.band .num{font-size:30pt;font-weight:700;line-height:1;min-width:52px;text-align:center;border-right:2px solid #ffffff66;padding-right:16px}
.band .app{font-size:9.5pt;letter-spacing:.4px;opacity:.9}.band h1{margin:0;font-size:20pt;line-height:1.2}
.strip{display:flex;gap:3px;margin:9px 0}.strip span{flex:1;font-size:7.1pt;text-align:center;padding:4px 1px;border-radius:4px;background:#eef1f4;color:#7b8794}.strip .done{background:#d7efdf;color:#1c6b3c}.strip .on{background:var(--c);color:#fff;font-weight:700}
.goal{background:var(--l);border-radius:8px;padding:9px 14px;margin:9px 0 12px}.goal b{color:var(--c)}
h2{color:var(--c);font-size:14.5pt;margin:20px 0 6px;padding-bottom:3px;border-bottom:2px solid var(--l);break-after:avoid;display:flex;justify-content:space-between;align-items:center}h2 em{font:600 8.5pt 'Segoe UI';background:var(--c);color:#fff;border-radius:20px;padding:2px 11px}
h3{font-size:11.6pt;margin:14px 0 4px;break-after:avoid;color:#22303c}p{margin:5px 0 8px}ul{margin:5px 0 9px;padding-left:20px}li{margin:2.5px 0}
.steps{list-style:none;padding:0;margin:8px 0 10px;counter-reset:s}.steps li{counter-increment:s;position:relative;padding:3px 0 3px 34px;margin:3px 0;break-inside:avoid}.steps li:before{content:counter(s);position:absolute;left:0;top:3px;width:23px;height:23px;border-radius:50%;background:var(--c);color:#fff;font-weight:700;font-size:9.5pt;display:flex;align-items:center;justify-content:center}
table.nb{break-inside:avoid}.chk{break-inside:avoid}table{border-collapse:separate;border-spacing:0;width:100%;margin:8px 0 12px;font-size:9.7pt;border:1px solid #dbe2e8;border-radius:8px;overflow:hidden}th{background:var(--c);color:#fff;text-align:left;padding:6px 9px;font-weight:600}td{padding:5.5px 9px;border-top:1px solid #e6ebef;vertical-align:top}tbody tr:nth-child(even) td{background:#f8fafb}tr{break-inside:avoid}thead{display:table-header-group}
table.k td:first-child{font-weight:600}table.small{font-size:8.9pt}table.small td{padding:3px 8px}table.small th{padding:4px 8px}
.box{display:flex;gap:12px;border-radius:8px;padding:9px 13px;margin:9px 0;break-inside:avoid;border-left:5px solid}.box>b{min-width:84px;font-size:9.7pt}.box.tip{background:#e9f8ef;border-color:#1f9d55}.box.tip>b{color:#177a42}.box.care{background:#fff6dd;border-color:#dfa100}.box.care>b{color:#8f6700}.box.miss{background:#fdecec;border-color:#d64545}.box.miss>b{color:#b32d2d}.box.ex{background:#e8f6fa;border-color:#1190ad}.box.ex>b{color:#0b6e85}.box.why{background:#f1eefb;border-color:#7a5bd0}.box.why>b{color:#5a3fb0}.box.try{background:#eef3f7;border-color:#0f3d5c}.box.try>b{color:#0f3d5c}
.tag{font-size:7.9pt;font-weight:600;border-radius:20px;padding:2px 10px;white-space:nowrap}.tag.seen{background:#d9f2e3;color:#17693a}.tag.design{background:#dfe9f6;color:#28527f}.tag.plan{background:#ffe9b8;color:#805a00}
.screen{border:1px solid #dbe2e8;border-top:4px solid var(--c);border-radius:8px;padding:9px 13px;margin:13px 0 7px;break-inside:avoid;break-after:avoid;background:#fff}.st{display:flex;justify-content:space-between;align-items:center}.st b{font-size:12.6pt;color:var(--c)}.path{font-size:9.2pt;color:#5d6b78;margin:2px 0 3px}.path i{font-style:normal;background:var(--l);color:var(--c);font-weight:600;border-radius:4px;padding:1px 8px;margin-right:7px}.path u{text-decoration:none;color:var(--c);font-weight:700}
figure{margin:7px auto 9px;break-inside:avoid}.im{position:relative;border:1px solid #cfd8df;border-radius:7px;overflow:hidden;line-height:0}.im img{width:100%}figcaption{font-size:8.8pt;color:#5d6b78;margin-top:4px}
.mk{position:absolute;transform:translate(-50%,-50%);width:21px;height:21px;border-radius:50%;background:#d6246e;color:#fff;font:700 9.2pt/21px 'Segoe UI';text-align:center;box-shadow:0 0 0 2px #fff}
.leg{list-style:none;counter-reset:l;padding:0;margin:5px 0 0;display:grid;grid-template-columns:1fr 1fr;gap:3px 18px;font-size:9.3pt}.leg li{counter-increment:l;position:relative;padding-left:24px;margin:0}.leg li:before{content:counter(l);position:absolute;left:0;top:1px;width:17px;height:17px;border-radius:50%;background:#d6246e;color:#fff;font:700 8pt/17px 'Segoe UI';text-align:center}
.side{display:flex;gap:16px;align-items:flex-start;break-inside:avoid;margin:8px 0}.side figure{margin:4px 0;flex:none}.sb{flex:1}.sb p:first-child{margin-top:0}
.flow{display:flex;align-items:stretch;gap:4px;margin:11px 0;break-inside:avoid}.flow div{flex:1;background:var(--l);border-top:4px solid var(--c);border-radius:7px;padding:7px 8px;font-size:8.7pt;line-height:1.35}.flow b{display:block;color:var(--c);font-size:9.6pt;margin-bottom:2px}.flow s{text-decoration:none;color:#9aa7b2;font-size:15pt;align-self:center}
.check{border:2px dashed #1f9d55;background:#f4fcf7;border-radius:9px;padding:9px 15px;margin:14px 0;break-inside:avoid}.check>b{color:#177a42;display:block;margin-bottom:3px}.check div{display:flex;gap:9px;margin:3px 0}.check i{width:13px;height:13px;border:1.6px solid #1f9d55;border-radius:3px;flex:none;margin-top:4px}
.tight table{margin:5px 0 7px}.tight p{margin:3px 0 5px}.tight h2{margin:12px 0 4px}.tight .box{margin:6px 0;padding:6px 13px}.tight table.small td{padding:2.2px 8px}
.cover{height:262mm;display:flex;flex-direction:column;justify-content:space-between;background:linear-gradient(150deg,#0f3d5c,#1463d6 60%,#3b82e8);color:#fff;border-radius:16px;padding:20mm 15mm}.cover h1{font-size:35pt;line-height:1.12;margin:0 0 9px}.cover p{font-size:13.5pt;max-width:145mm}.logo{display:inline-block;background:#fff;border-radius:12px;padding:13px 20px;margin-bottom:15mm;line-height:0}.logo img{width:74mm;max-width:100%}.cv{display:flex;gap:11px}.cv div{flex:1;background:#fff;color:#22303c;border-radius:11px;padding:13px;border-top:7px solid var(--c);font-size:10pt}.cv b{color:var(--c);font-size:14pt;display:block}
.tocr{display:flex;align-items:center;gap:11px;padding:5.2px 9px;border-radius:7px;margin:3px 0;background:#f7f9fa;color:inherit;text-decoration:none}.tocr b{background:var(--c);color:#fff;border-radius:6px;min-width:31px;text-align:center;padding:2px 0}.tocr span{flex:1}.tocr em{font-style:normal;font-size:8.6pt;color:var(--c);font-weight:600}.tocr i{font-style:normal;font-weight:700;min-width:26px;text-align:right}
.map{display:grid;grid-template-columns:repeat(3,1fr);gap:9px;margin:12px 0}.map div{background:var(--l);border-left:6px solid var(--c);border-radius:8px;padding:9px 11px;font-size:9.2pt;line-height:1.38;break-inside:avoid}.map b{color:var(--c);display:block;font-size:11pt}
.tri{display:flex;gap:9px}.tri div{flex:1;background:var(--l);border-top:6px solid var(--c);border-radius:9px;padding:11px 13px;font-size:9.8pt}.tri b{color:var(--c);font-size:13pt;display:block}
.exr td:last-child{background:#fffdf3!important;border-inline-start:1px solid #e6ebef}.sign td{height:27px}.sign td+td{border-inline-start:1px solid #e6ebef}
.day{display:grid;grid-template-columns:1fr 1fr;gap:10px;margin:10px 0}.day>div{border:1px solid #dbe2e8;border-top:6px solid var(--c);border-radius:9px;padding:9px 13px;break-inside:avoid}.day>div>b{color:var(--c);font-size:13pt}.day ul{list-style:none;padding:0;margin:4px 0 0}.day li{padding-inline-start:22px;position:relative;margin:4px 0}.day li:before{content:'';position:absolute;inset-inline-start:0;top:3px;width:11px;height:11px;border:1.6px solid var(--c);border-radius:3px}
code{background:#eef1f4;border-radius:4px;padding:0 5px;font:9.4pt Consolas}
"""
