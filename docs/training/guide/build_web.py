"""Makes the web version (web/index.html English, web/ar.html Arabic, web/img) from the pages of build_guide.py."""
import shutil, os
CSS = """<style>
:root{color-scheme:light}html{background:#dfe6ec;scroll-padding-top:60px}body{max-width:980px;margin:0 auto;padding:0 22px 40px;background:#fff;font-size:16px;line-height:1.6}
section{margin-bottom:46px}.cover{height:auto;min-height:560px;gap:34px;padding:44px 34px;border-radius:0 0 16px 16px;margin:0 -22px}.lang{position:sticky;top:0;z-index:5;display:flex;gap:20px;background:#0f3d5c;margin:0 -22px;padding:0 22px}.lang a{color:#fff;text-decoration:none;font-weight:600;padding:11px 0}
table,table.small{font-size:15px}.tocr i{display:none}figcaption,.leg,.flow div,.map div{font-size:14px}.tag,.path,.tocr em{font-size:13px}.strip span{font-size:12px}
@media(max-width:700px){.strip{display:none}.tri,.cv,.flow,.side{flex-direction:column}.flow s{display:none}.side figure,figure{width:100%!important}.map,.day,.leg{grid-template-columns:minmax(0,1fr)}.box{flex-direction:column;gap:2px}table{display:block;overflow-x:auto}.cover h1{font-size:30px}td{min-width:92px}}
@media print{.lang{display:none}}</style>"""
import re
os.makedirs('web/img', exist_ok=True)
used = set(re.findall(r'src="img/([^"]+)"', open('guide_en.html', encoding='utf-8').read()))
for f in os.listdir('web/img'):
    if f not in used: os.remove('web/img/' + f)
for f in used: shutil.copy('img/' + f, 'web/img/' + f)
for src, dst, a, b in (('guide_en.html', 'index.html', 'Contents', 'العربية'), ('guide_ar.html', 'ar.html', 'المحتويات', 'English')):
    t = open(src, encoding='utf-8').read(); other = 'ar.html' if dst == 'index.html' else 'index.html'
    i = t.index('</title>') + 8
    t = t[:i] + '<meta name="viewport" content="width=device-width,initial-scale=1"><meta name="claude:search" content="Trainee guide for MAC1, the Portal and the Master Portal, in English and Arabic. It explains every step from a new company to closing the day, with pictures, exercises, solutions for problems and one page for the daily work. Also called user manual or training handbook.">' + t[i:]
    t = t.replace('</head>', CSS + '</head>', 1); j = t.index('>', t.index('<body')) + 1
    t = t[:j] + f'<nav class="lang"><a href="#contents">{a}</a><a href="{other}" lang="{"ar" if b != "English" else "en"}">{b}</a></nav>' + t[j:]
    k = t.index('<h2', t.index('</section>')); t = t[:k] + '<h2 id="contents"' + t[k+3:]
    open('web/' + dst, 'w', encoding='utf-8').write(t)
print('web files', len(os.listdir('web/img')) + 2)
