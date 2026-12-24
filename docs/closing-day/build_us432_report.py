# Builds the US-432 Closing Day test report (HTML and A4 PDF). Results are read live from the Test Runs on DevOps (last outcome per case).
import json,subprocess,html,base64,io
from collections import OrderedDict,Counter
from PIL import Image
from us432_report_data import *
R='C:/Users/m.alshellah/MAC1-POS-Automation/'; OUT=R+'docs/closing-day/US-432_Closing_Day_Test_Report'
E=html.escape
d=json.load(open(R+'docs/closing-day/US-432_Test_Cases.json',encoding='utf-8-sig')); C=d if isinstance(d,list) else d.get('cases') or d.get('testCases')
ids=json.load(open(R+'docs/closing-day/US-432_Test_Cases_DevOps_IDs.json',encoding='utf-8-sig'))
wi={str(v['id'] if isinstance(v,dict) else v):k for k,v in ids.items() if k.startswith('TC-')}
ps="""$ErrorActionPreference='Stop';$o=@();foreach($r in %s){foreach($v in (Invoke-RestMethod "https://devops2.minerets.com/DefaultCollection/Shop/_apis/test/Runs/$r/results?`$top=300&api-version=5.0" -UseDefaultCredentials).value){$o+=[pscustomobject]@{r=$r;c="$($v.testCase.id)";o=$v.outcome}}};$o|ConvertTo-Json -Compress"""%','.join(map(str,RUNS))
res=json.loads(subprocess.run(['powershell','-NoProfile','-Command',ps],capture_output=True,text=True,check=True).stdout)
last={}
for x in res:
    if x['o'] and x['c'] in wi: last[wi[x['c']]]=(x['o'],x['r'])
last.update(LOCAL)
ORDER=['Passed','Failed','Inconclusive','Blocked','Not run']; LBL={'Inconclusive':'Needs decision'}
COL={'Passed':'#14833b','Failed':'#c8323a','Inconclusive':'#f7b928','Blocked':'#66707e','Not run':'#d9dce1'}
TINT={'Passed':'#e3f4e8','Failed':'#fde8e8','Inconclusive':'#fff3d1','Blocked':'#eaedf1','Not run':'#f3f4f6'}
ICO={'Passed':'✓','Failed':'✕','Inconclusive':'?','Blocked':'■','Not run':'–'}
INK={'Passed':'#fff','Failed':'#fff','Inconclusive':'#1b2330','Blocked':'#fff','Not run':'#1b2330'}
# Topic tags: tint and text colour. Green, red and amber stay reserved for results.
TAG={'Cash':('#dcebff','#0b4a9e'),'Permission':('#efe3fd','#5d2a9d'),'Voucher':('#d6f3f1','#0b5f5b'),'Stock':('#fbe5d3','#8a4210'),'Report':('#fbe0ef','#93205f'),'Open Day':('#d9f0fb','#0a5878'),'Reopen':('#e4e6fc','#3a3f9f')}
TAG_ELSE=('#e8ebf0','#3e4856')
DEFECT_TAG=['Cash','Report','Cash','Cash','Voucher','Permission','Permission','Permission','Message','Stock','Voucher','Cash','Stock']
QUESTION_TAG=['Open Day','Open Day','Open Day','Cash','Open Day','Voucher','Reopen','Report','Reopen','Cash','Cash','Cash','Permission','Permission','Cash']
QUESTION2_TAG=['Open Day','Reopen','Reopen','Reopen','Cash','Design','Cash','Design','Scope','Cash','Reopen','Scope','Permission','Scope','Data']
st=lambda k:last.get(k,('Not run',0))[0]
cnt=Counter(st(c['id']) for c in C); N=len(C); print(N,dict(cnt))
pct=lambda n:f'{100*n/N:.0f}%'
def chip(s): return f'<span class="chip" style="background:{COL[s]};color:{INK[s]}">{ICO[s]} {LBL.get(s,s)}</span>'
def tag(t): a,b=TAG.get(t,TAG_ELSE); return f'<span class="chip" style="background:{a};color:{b}">{t}</span>'
def bar(k): return '<div class="bar">'+''.join(f'<i style="flex:{k[s]};background:{COL[s]};color:{INK[s]}">{k[s]}</i>' for s in ORDER if k[s])+'</div>'
leg='<div class="leg">'+''.join(f'<span><b style="background:{COL[s]}"></b>{ICO[s]} {LBL.get(s,s)}</span>' for s in ORDER if cnt[s])+'</div>'
def table(h,rows,cls='',al=()):
    r=lambda i:'r' if i in al else ''
    return f'<table class="{cls}"><tr>'+''.join(f'<th class="{r(i)}">{x}</th>' for i,x in enumerate(h))+'</tr>'+''.join('<tr>'+''.join(f'<td class="{r(i)}">{x}</td>' for i,x in enumerate(q))+'</tr>' for q in rows)+'</table>'
def img(f,crop=None,w=1100):
    im=Image.open(R+'QA-Database-Reference/Screenshots/US-432-Closing-Day/'+f).convert('RGB')
    if crop: im=im.crop(crop)
    if im.width>w: im=im.resize((w,int(im.height*w/im.width)))
    b=io.BytesIO(); im.save(b,'JPEG',quality=84); return 'data:image/jpeg;base64,'+base64.b64encode(b.getvalue()).decode()
def fig(f,crop,cap): return f'<figure><img src="{img(f,crop)}"><figcaption>{cap}</figcaption></figure>'
chips=lambda rows:[list(r[:-1])+[chip(r[-1])] for r in rows]
ul=lambda t,rows:f'<{t}>'+''.join(f'<li>{x}</li>' for x in rows)+f'</{t}>'
hl=lambda s,x:f'<span class="hl" style="background:{TINT[s]};color:{"#8f1d24" if s=="Failed" else "#0d5c29"}">{x}</span>'
yes=lambda rows:[list(r[:-1])+[hl('Passed','✓ Yes') if r[-1]=='Yes' else r[-1]] for r in rows]
no=lambda n,c:f'<span class="no" style="background:{c}">{n}</span>'
def page(theme,title,key,body): P.append(f'<div class="band {theme}"><h1>{title}</h1><p>{key}</p></div>{body}')
def donut():
    import math
    r,c,off,o=60,2*math.pi*60,0,''
    for s in ORDER:
        if cnt[s]:
            l=c*cnt[s]/N; o+=f'<circle cx="80" cy="80" r="{r}" fill="none" stroke="{COL[s]}" stroke-width="28" stroke-dasharray="{l-2:.2f} {c-l+2:.2f}" stroke-dashoffset="{-off:.2f}" transform="rotate(-90 80 80)"/>'; off+=l
    return f'<svg viewBox="0 0 160 160" class="donut">{o}<text x="80" y="82" text-anchor="middle" class="dn">{N}</text><text x="80" y="98" text-anchor="middle" class="dl">test cases</text></svg>'
gr=OrderedDict()
for c in C: gr.setdefault(c['group'],Counter())[st(c['id'])]+=1
WHY={'Passed':'screen and database match','Failed':'13 defects, see section 4','Inconclusive':INC_WHY,'Blocked':BLOCK_WHY,'Not run':NOTRUN_WHY}
P=[]
P.append(f'<div class="hero"><div><h1>Closing Day<br>Test Report</h1><p>User Story 432, myShop POS (MAC1), build 1.2.610</p></div><div class="ver"><small>Recommendation</small><b>{VERDICT}</b></div></div>'
 +f'<div class="top">{donut()}<div class="kpis">'+''.join(f'<div class="kpi" style="background:{TINT[s]}"><span class="ic" style="background:{COL[s]};color:{INK[s]}">{ICO[s]}</span><div><b>{cnt[s]}</b> <strong>{LBL.get(s,s)}</strong> <span class="pc">{pct(cnt[s])}</span><em>{WHY[s]}</em></div></div>' for s in ORDER if cnt[s])+'</div></div>'
 +'<p class="s">122 cases are on DevOps, 1 is local (TC-CD-123).</p><h2>What this means</h2><div class="mean">'
 +''.join(f'<div style="background:{TINT[s]}"><span class="ic" style="background:{COL[s]};color:{INK[s]}">{ICO[s]}</span><p>{x}</p></div>' for s,x in zip(['Passed','Failed','Passed','Failed','Inconclusive'],SUMMARY,strict=True))
 +'</div><h2>Tested on</h2>'+table(['Item','Value'],ENV,'kv'))
page('blue','1. Results by area',f'{cnt["Passed"]} of {N} cases passed, {cnt["Failed"]} failed',leg+'<div class="grp">'+''.join(f'<div>{E(g[3:].replace(" (log, actions, decimals, payment methods)","").replace(" (story Payment Details)",""))}</div><div class="r">{sum(k.values())}</div>{bar(k)}' for g,k in gr.items())+'</div>'
 +'<h2>Test Runs on DevOps</h2><div class="flow runs">'+''.join(f'<div style="background:#dcebff"><b>{r[0]}</b><small>{r[1]}, {r[2]} cases</small></div>' for r in RUNROWS)+'</div>'
 +'<h2>Every case at a glance</h2><p class="s">The number is the TC-CD case. The last result counts.</p><div class="cells">'+''.join(f'<span style="background:{COL[st(c["id"])]};color:{INK[st(c["id"])]}">{c["id"][-3:]} {ICO[st(c["id"])]}</span>' for c in sorted(C,key=lambda c:c['id']))+'</div>'
 +'<h2>Other screens after Close Day</h2>'+table(['Place','What was checked','Result'],chips([['<b>'+x[0]+'</b>']+x[1:] for x in OTHER]),'t slim'))
page('blue','2. Settings',f'{sum(x[-1]=="Passed" for x in SETTINGS)} of {len(SETTINGS)} settings work as expected','<p class="s">Database default = value used when the company and the branch have none. Every value was restored after the test and checked in the database.</p>'
 +table(['Setting','Story default','Database default','Alshellah','What we saw on MAC1','Result'],chips([['<b>'+x[0]+'</b>']+x[1:] for x in SETTINGS]),'t')+'<h2>When a changed setting starts to work</h2>'+table(['Changed in','MAC1 follows','Checked'],LEVELS,'t')+f'<div class="note">{SETNOTE}</div>')
flow=[('Opening balance','500.00','#dcebff'),('+ Cash sales','1,780.00','#dcebff'),('- Refunds','90.00','#dcebff'),('= Cash of the day','2,190.00','#bcd6fb'),('Deposited','2,140.00',TINT['Passed']),('Left in drawer','50.00',TINT['Passed'])]
diff=lambda v:v if v=='0.00' else f'<span class="hl" style="background:{TINT["Failed"] if v[0]=="-" else "#dcebff"}">{v}</span>'
def chart():
    W,z,k=700,52,7.2; step=W/len(CLOSES); o=f'<line x1="0" x2="{W}" y1="{z}" y2="{z}" stroke="#8a94a3"/>'
    for i,x in enumerate(CLOSES):
        v=float(x[5].replace('+','')); cx=i*step+step/2; h=abs(v)*k; c='#c8323a' if x[0] in REPEATED else '#1550a8'
        if v: o+=f'<rect x="{cx-13}" y="{z-h if v>0 else z}" width="26" height="{h}" rx="2" fill="{c}"/><text x="{cx}" y="{z-h-4 if v>0 else z+h+12}" text-anchor="middle" class="cv">{x[5]}</text>'
        else: o+=f'<text x="{cx}" y="{z-4}" text-anchor="middle" class="cz">0.00</text>'
        o+=f'<text x="{cx}" y="116" text-anchor="middle" class="cz">#{x[0]}</text>'
    return '<h2>Over or short at each close</h2><div class="leg"><span><b style="background:#1550a8"></b>New difference</span><span><b style="background:#c8323a"></b>The earlier difference again (defect 4)</span></div>'+f'<svg viewBox="0 0 {W} 120" class="chart">{o}</svg><p class="s">{CHARTNOTE}</p>'
page('blue','3. One day closed 13 times (23/12)','The day total is right. The expected cash after a close with a difference is not.','<div class="flow">'+''.join(f'<div style="background:{c}"><small>{a}</small><b>{b}</b></div>' for a,b,c in flow)+'</div><p class="s">After a reopen, a close counts only the cash since the last close. Left = cash that stays in the drawer. Shaded rows are the closes with the problem below.</p>'
 +table(['#','Time','Before the close','System','Counted','Over / short','Left','Deposit'],[x[:5]+[diff(x[5])]+x[6:] for x in CLOSES],'t closes',al=(3,4,5,6,7))+f'<div class="note bad">{CLOSENOTE}</div>'+chart()+'<h2>Does the day add up?</h2>'+table(['Check','Calculation','System shows','Match'],yes(RECON),'t'))
stage='<h2 class="first">Where in the day the defects are</h2><div class="flow stages">'+''.join(f'<div style="background:{TINT["Failed"] if d else TINT["Passed"]}"><small>{n}</small><b>{len(d)}</b><small>{"No. "+", ".join(map(str,d)) if d else "no defect"}</small></div>' for n,d in STAGES)+'</div>'
assert sorted(x for _,d in STAGES for x in d)==list(range(1,len(DEFECTS2)+1))
page('red','4. Defects found',f'{len(DEFECTS2)} drafts, none is saved on DevOps yet',stage+'<p class="s">The order is a suggestion for fixing. Ref = entry on the QA dashboard, without "e-2026".</p>'
 +table(['#','Area','Defect','Expected','Actual','Cases','Ref'],[[no(i+1,COL['Failed']),tag(t),'<b>'+a[0]+'</b>']+a[1:]+[b] for i,(a,b,t) in enumerate(zip(DEFECTS2,DEFECT_REF,DEFECT_TAG,strict=True))],'t ref def'))
cmp=[x[:4]+[hl('Failed','✕ '+x[4]) if '<b>' in x[4] else hl('Passed','✓ '+x[4])] for x in COMPARE]
figt=lambda f,crop,cap: f'<figure><figcaption>{cap}</figcaption><img src="{img(f,crop)}"></figure>'
dn=lambda n,t:no(n,COL['Failed'])+' '+t
page('red','5. Defects in pictures','Real MAC1 screens and database rows. The number is the defect number of section 4.',f'<p class="s">{dn(2,"<b>Printed report against the screen.</b> "+COMPARE_WHEN)}</p>'+table(['Value','Calculated by hand','Z-Report on screen','Database','Printed report'],cmp,'t slim',al=(1,2,3,4))
 +'<div class="two">'+fig("TC-CD-046_ui_run2312e_1_zreport.png",(1000,330,1640,489),'On the screen: cash 2,090.00, difference 0.00')+fig("TC-CD-046_ui_run2312e_3_printed.png",(40,520,1240,745),'Printed: expected 7,410.00, difference -5,320.00')+'</div>'
 +'<div class="two mid"><figure class="pop"><img src="'+img("TC-CD-089_ui_run2312d_2_closed_saved.png",(757,510,1180,712))+'"></figure><p>'+dn(1,'<b>Refund while the day is closed.</b> The day was closed at 15:48. At 15:50 MAC1 still completed a cash refund of 50.00. It is saved without a working day.')+'</p></div>'
 +figt("TC-CD-111_ui_run2312d_3_repeated.png",(24,284,1262,398),dn(4,'<b>The earlier difference comes back.</b> 20.00 was left in the drawer and 20.00 is counted, but the system expects 23.00.'))
 +figt("TC-CD-063_db_run2312e_D41.png",(10,668,1006,726),dn(6,'<b>Drawer opened without permission.</b> Two log rows of user Role while Open Cash Drawer was Deny.'))
 +figt("TC-CD-019_ui_run2312c_1_two_selected.png",(28,284,1628,542),dn(11,'<b>Complete is missing.</b> Two vouchers are selected, only Keep for next day and Void are offered.'))+'<h2>Earlier bugs of this story</h2>'+table(['Bug','State on DevOps','Seen on 1.2.610'],[x[:2]+[hl('Passed','✓ '+x[2])] for x in OLDBUGS],'t slim'))
qno=lambda n:f'<span class="no" style="background:{COL["Inconclusive"]};color:#1b2330">{n}</span>'
cr=lambda c,r:(f'{c}<br>' if c else '')+f'<span class="rf">{r}</span>'
page('amber','6. Decisions needed from the business',f'{len(QUESTIONS)} answers that decide the result of open cases','<p class="s">Write the answer in the last column. Small gray numbers = entry on the QA dashboard, without "e-2026".</p>'+table(['#','Area','Question','What MAC1 does now','Cases','Answer'],[[qno(i+1),tag(t),'<b>'+a[0]+'</b>',a[1],cr(a[2],b.replace(', ','<br>')),''] for i,(a,b,t) in enumerate(zip(QUESTIONS,QUESTION_REF,QUESTION_TAG,strict=True))],'t ans'))
page('amber','7. More questions for the business',f'{len(QUESTIONS2)} answers that confirm the scope, the design and the saved values',table(['#','Area','Question','What we saw','Ref','Answer'],[[qno(i+1+len(QUESTIONS)),tag(t),'<b>'+a[0]+'</b>',a[1],cr('',a[2]),''] for i,(a,t) in enumerate(zip(QUESTIONS2,QUESTION2_TAG,strict=True))],'t ans wide'))
ytable=lambda h,rows,*a,**k:table(h,yes(rows) if h[-1]=='Match' else rows,*a,**k)
page('blue','8. Open Day after Close Day (24/12)','The money moved to the new day correctly. Labels, messages and permissions have defects.',NEXTDAY(ytable,chips,fig).replace('<table class="">','<table class="t">'))
page('gray','9. Before the release, risks and evidence','What is left, and who does it','<p class="s">Owner, Must and Done are empty on purpose. Must = has to be finished before the release.</p>'+table(['#','What is left','Needs','Owner','Must','Done'],[[i+1,'<b>'+a+'</b>',b,'','<i class="box"></i>','<i class="box"></i>'] for i,(a,b) in enumerate(GATE)],'t gate')
 +'<p class="s">Also open: case 012 was checked without a pending invoice and a contract number, because there was no such test data.</p>'
 +f'<div class="cards one"><div style="background:{TINT["Failed"]}"><h2>Risks</h2>{ul("ul",RISKS)}</div></div>'
 +'<h2>What the test changed in QA</h2>'+ul('ul',DATA)+'<h2>Where the evidence is</h2>'+table(['Item','Place'],EVID,'kv t'))
css='''@page{size:A4;margin:0}*{box-sizing:border-box}body{margin:0;font:9.6pt/1.42 "Segoe UI",Arial,sans-serif;color:#1b2330;-webkit-print-color-adjust:exact}
section{width:210mm;height:297mm;padding:0 12mm 14mm;position:relative;page-break-after:always;overflow:hidden;background:#fff}section:last-child{page-break-after:auto}
@media screen{body{background:#cfd6df}section{margin:6mm auto}}
h1,h2,p{margin:0}h2{font-size:12pt;margin:4.5mm 0 1.8mm;color:#123a75}p{margin-bottom:2mm}.s{color:#525c6a;font-size:9pt}
.band{margin:0 -12mm 5mm;padding:6mm 12mm 5mm;color:#fff}.band h1{font-size:18pt;line-height:1.2}.band p{margin:.8mm 0 0;font-size:11pt}
.blue{background:#1550a8}.red{background:#b3262e}.amber{background:#f7b928;color:#1b2330}.gray{background:#46505e}
.hero{display:flex;justify-content:space-between;align-items:center;background:#1550a8;color:#fff;margin:0 -12mm 6mm;padding:11mm 12mm 10mm}.hero h1{font-size:27pt;line-height:1.12}.hero p{margin:2mm 0 0;font-size:11pt}
.ver{background:#c8323a;color:#fff;border-radius:2.5mm;padding:4mm 6mm;text-align:center}.ver small{display:block;font-size:9pt}.ver b{font-size:14pt}
.top{display:flex;gap:5mm;align-items:center;margin-bottom:2mm}.donut{width:50mm;flex:none}.dn{font:700 32px "Segoe UI";fill:#1b2330}.dl{font:11px "Segoe UI";fill:#525c6a}
.kpis{flex:1;display:grid;grid-template-columns:1fr 1fr;gap:3mm}.kpi{display:flex;gap:3mm;align-items:center;border-radius:2mm;padding:4mm 3mm}.kpi b{font-size:21pt;line-height:1}.kpi strong{font-size:10.5pt}.kpi .pc{white-space:nowrap;color:#525c6a}.kpi em{display:block;font-style:normal;font-size:8.6pt;color:#3e4856;line-height:1.3;margin-top:1mm}
.ic{flex:none;width:7mm;height:7mm;border-radius:50%;text-align:center;line-height:7mm;font-weight:700;font-size:10pt}
.mean>div{display:flex;gap:3mm;align-items:center;border-radius:2mm;padding:2.2mm 3mm;margin-bottom:1.6mm}.mean p{margin:0;font-size:10pt}
.bar{display:flex;gap:2px;height:5.4mm}.bar i{font-style:normal;font-weight:600;text-align:center;font-size:8.5pt;line-height:5.4mm;border-radius:1mm;min-width:4.5mm}
.leg{display:flex;gap:5mm;margin-bottom:2.5mm;font-size:9pt}.leg b{display:inline-block;width:3mm;height:3mm;border-radius:.8mm;margin-right:1.4mm}
.grp{display:grid;grid-template-columns:72mm 8mm 1fr;gap:.9mm 3mm;align-items:center}
.flow{display:flex;gap:2mm;margin-bottom:3mm}.flow>div{flex:1;border-radius:2mm;padding:2mm 2.5mm;text-align:center}.flow small{display:block;font-size:8.6pt}.flow b{font-size:13pt;line-height:1.25}
table{border-collapse:collapse;width:100%;margin-bottom:2mm}th{text-align:left;background:#123a75;color:#fff;font-weight:600;padding:1.4mm 2mm;font-size:8.8pt}td{border-bottom:1px solid #dde3ea;padding:1.3mm 2mm;vertical-align:top}tr:nth-child(odd) td{background:#f5f8fc}
.t td{font-size:8.9pt;line-height:1.34}.r{text-align:right;font-variant-numeric:tabular-nums;white-space:nowrap}.kv td:first-child{width:42mm;font-weight:600}
.closes tr:nth-child(4) td,.closes tr:nth-child(5) td,.closes tr:nth-child(7) td,.closes tr:nth-child(12) td{background:#fff3d1}
.ref td:last-child{white-space:nowrap;color:#525c6a;font-size:8pt}.chip,.hl{display:inline-block;border-radius:1mm;padding:0 1.6mm;white-space:nowrap}.chip{font-size:8pt;font-weight:600}.hl{font-weight:600}
.no{display:inline-block;min-width:5.4mm;height:5.4mm;line-height:5.4mm;border-radius:50%;text-align:center;color:#fff;font-weight:700;font-size:8pt}
.cells{display:grid;grid-template-columns:repeat(16,1fr);gap:1mm}.cells span{font-size:8pt;font-weight:600;text-align:center;border-radius:.8mm;padding:.6mm 0}
ul,ol{margin:0 0 2mm;padding-left:5mm}li{margin-bottom:1.1mm}.note{background:#fff3d1;padding:2.4mm 3mm;border-radius:2mm;margin-top:2mm}.note.bad{background:#fde8e8}
.two{display:flex;gap:4mm;margin:2mm 0;align-items:flex-start}figure{margin:0;flex:1}figure img{width:100%;border:1px solid #cfd6df;border-radius:1mm;display:block}figcaption{font-size:8.5pt;color:#525c6a;margin-top:1mm}
.cards{align-items:stretch;margin-top:4mm}.cards>div{flex:1;border-radius:2mm;padding:3mm 4mm 1mm}.cards h2{margin-top:0}
.first{margin-top:0}.runs b{font-size:11pt}.runs small{font-size:8pt;white-space:nowrap}.runs>div{padding:1.4mm 1mm}.stages{gap:1.2mm}.stages>div{padding:1.6mm 1mm}.stages small{font-size:8pt;line-height:1.25}.stages b{display:block}
.slim td{padding-top:.9mm;padding-bottom:.9mm}.def td{padding-left:1.4mm;padding-right:1.4mm;font-size:8.6pt}.def td:nth-child(3){width:50mm}.def td:nth-child(6){width:16mm}
.chart{width:100%;display:block}.cv{font:600 11px "Segoe UI";fill:#1b2330}.cz{font:10.5px "Segoe UI";fill:#525c6a}
.mid{align-items:center}.mid p{flex:1;font-size:9pt}.pop{flex:none;width:70mm}section>figure{margin-top:2.5mm}
.rf{color:#66707e;font-size:7.6pt;white-space:nowrap}.ans td:last-child{width:44mm;background:#fff!important;border:1px solid #c9b26a}.ans th:last-child{width:44mm}
section>figure figcaption{margin:0 0 1mm}.wide td:last-child,.wide th:last-child{width:36mm}.gate td:nth-child(4){width:34mm;background:#fff!important;border:1px solid #cfd6df}.gate td:nth-child(5),.gate td:nth-child(6){width:13mm;text-align:center}.box{display:inline-block;width:3.6mm;height:3.6mm;border:1.4px solid #46505e;border-radius:.6mm;background:#fff}
footer{position:absolute;left:12mm;right:12mm;bottom:6mm;font-size:8pt;color:#525c6a;display:flex;justify-content:space-between;border-top:1px solid #dde3ea;padding-top:1.5mm}'''
H=f'<!doctype html><html lang="en"><meta charset="utf-8"><title>US-432 Closing Day Test Report</title><style>{css}</style><body>'+''.join(f'<section>{p}<footer><span>US-432 Closing Day, MAC1 1.2.610, QA - Company, branch Alshellah</span><span>Page {i+1} of {len(P)}</span></footer></section>' for i,p in enumerate(P))+'</body></html>'
open(OUT+'.html','w',encoding='utf-8').write(H)
js="const{chromium}=require('playwright');(async()=>{const b=await chromium.launch();const p=await b.newPage();await p.goto('file:///"+OUT+".html');console.log(JSON.stringify(await p.$$eval('section',s=>s.map((e,i)=>{const f=e.querySelector('footer').getBoundingClientRect().top;let m=0;e.querySelectorAll(':scope > *:not(footer)').forEach(x=>m=Math.max(m,x.getBoundingClientRect().bottom));return [i+1,Math.round(f-m)]}))));await p.pdf({path:'"+OUT+".pdf',format:'A4',printBackground:true,preferCSSPageSize:true});await b.close()})()"
r=subprocess.run(['node','-e',js],cwd=R,capture_output=True,text=True); print('space left per page (px):',r.stdout,r.stderr[:500])
