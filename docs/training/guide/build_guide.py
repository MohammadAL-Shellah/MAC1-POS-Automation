"""Builds the trainee guide: HTML, then PDF (A4). Usage: python build_guide.py [en|ar]. See README.md"""
import subprocess, os, sys, pymupdf
import version, lib, part1, part2, part3, part4
from lib import *
for m in (part1, part2, part3, part4): m.go()
body = ''.join(out); body = body.replace('</section>', '', 1) + '</section>'
def cst(a): return f'--c:{APP[a][1]};--l:{APP[a][2]}'
def page(pages):
    cover = f'''<section><div class="cover"><div><div class="logo"><img src="img/logo.png" alt="Minerets Tech"></div><p style="margin:0 0 12px">Trainee guide</p><h1>From a new company<br>to closing the day</h1><p>Master Portal, Portal and MAC1 explained step by step, in the order you will use them.</p></div>
    <div class="cv"><div style="{cst('master')}"><b>Master Portal</b>Prepare the company, its environment and the version</div><div style="{cst('portal')}"><b>Portal</b>Define branches, inventory, prices and users</div><div style="{cst('mac')}"><b>MAC1</b>Open the day, sell, move stock and close the day</div></div>
    <div style="display:flex;justify-content:space-between;align-items:flex-end;border-top:1px solid #ffffff66;padding-top:14px"><div><div style="font-size:10pt;opacity:.85">Prepared by</div><div style="font-size:17pt;font-weight:700;line-height:1.3">Mohammad Alshellah</div><div style="font-size:11.5pt">Software Quality Engineer</div></div><div style="font-size:10pt;text-align:right"><span>Version {version.VERSION}</span><br><span>{version.DATE}</span></div></div></div></section>'''
    rows = ''.join(f'<a class="tocr" href="#c{n}" style="{cst(a)}"><b>{n}</b><span>{t}</span><em>{APP[a][0]}</em><i>{pages.get(str(n), "")}</i></a>' for n, t, a in toc)
    j = [('master','1 Company','Create the company and its environment. Chapter 2'),('mac','2 Terminal','Install MAC1 and join the company. Chapter 3'),('portal','3 Approval','Approve the terminal. Chapter 3'),('portal','4 Base setup','Tax, branch, bays, users. Chapter 4'),('portal','5 Inventory','Units, groups, stores, items. Chapter 5'),('portal','6 Prices','Price lists, customers, suppliers. Chapter 6'),('mac','7 Ready','Sync and settings. Chapter 7'),('mac','8 Open Day','Start with the correct cash. Chapter 8'),('mac','9 Stock','Opening balance, purchase, adjustment. Chapter 9'),('mac','10 Sale','Work Order, payment, invoice. Chapter 10'),('mac','11 Return and numbers','Refunds, dashboard, reports. Chapters 11 and 12'),('mac','12 Close Day','Count, deposit, Z-Report. Chapter 13')]
    intro = f'''<section style="{cst('all')}"><h2 style="margin-top:0;font-size:19pt">Contents</h2>{rows}</section><section style="{cst('all')}"><h2 style="margin-top:0;font-size:19pt">Your journey</h2><p>The guide follows the real order of the work. Each step needs the one before it, so do not jump forward the first time.</p><div class="map">{''.join(f'<div style="{cst(a)}"><b>{t}</b>{d}</div>' for a,t,d in j)}</div>
    <h2>How to read this guide</h2><p>The colour always tells you where you are: <b style="color:{APP['master'][1]}">purple for the Master Portal</b>, <b style="color:{APP['portal'][1]}">orange for the Portal</b> and <b style="color:{APP['mac'][1]}">blue for MAC1</b>. The bar at the top of a chapter shows how far you are.</p>
    <div class="box tip"><b>Tip</b><div>Makes the work easier</div></div><div class="box care"><b>Be careful</b><div>Read this before you press the button</div></div><div class="box miss"><b>Common mistake</b><div>What new users often do wrong, and how to correct it</div></div><div class="box ex"><b>Example</b><div>A case with real numbers</div></div>
    <p>Beside the name of a screen you see how sure the information is: {tag('seen')} {tag('design')} {tag('plan')}. Appendix C explains them.</p><p>Numbers in pink circles on a picture are explained in the list under it. Chapter 18 has exercises with a sign-off page, and chapter 19 is one page to print for the daily work.</p></section>'''
    return f'<!DOCTYPE html><html lang="en"><head><meta charset="utf-8"><meta name="author" content="Mohammad Alshellah"><title>Trainee guide: Master Portal, Portal and MAC1</title><style>{CSS}</style></head><body>{cover}{intro}{body}</body></html>'
LANG = sys.argv[1] if len(sys.argv) > 1 else 'en'
HTML, PDF = f'guide_{LANG}.html', f'../MAC1_Portal_MasterPortal_Trainee_Guide_v{version.VERSION}{"_Arabic" if LANG == "ar" else ""}.pdf'
def render(pages):
    open(HTML, 'w', encoding='utf-8').write(page(pages)); subprocess.run(['node', 'render.cjs', HTML, PDF, LANG], check=True)
def find():
    d = pymupdf.open(PDF); r = {}
    links = [l for l in d[1].get_links() if l['kind'] in (pymupdf.LINK_GOTO, pymupdf.LINK_NAMED)]
    for (n, t, a), l in zip(toc, sorted(links, key=lambda x: x['from'].y0)): r[str(n)] = l['page'] + 1
    return r, len(d)
render({}); pg, n = find(); render(pg); pg2, n2 = find()
assert pg == pg2 and len(pg) == len(toc), (pg, pg2)
print('pages', n2, pg, 'size MB', round(os.path.getsize(PDF)/1e6, 1), 'pictures', fign[0])
