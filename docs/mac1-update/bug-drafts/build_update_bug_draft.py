# Local bug draft (PDF for review). Writes nothing to DevOps.
import base64, io, subprocess
from PIL import Image, ImageDraw, ImageFont
R='C:/Users/m.alshellah/MAC1-POS-Automation/'; O=R+'docs/mac1-update/bug-drafts/'; P=R+'QA-Database-Reference/Screenshots/MAC1-Update-1.2.623/'
NAME='MAC1_Update_1.2.623_Bug_Draft'; TITLE='MAC1 - Company Profile | The app cannot be updated from version 1.2.621 to 1.2.623'
def pic(raw,out,cap,boxes):
    im=Image.open(P+raw).convert('RGB'); d=ImageDraw.Draw(im)
    for b in boxes: d.rectangle(b,outline='#c8323a',width=5)
    f=Image.new('RGB',(im.width,im.height+64),'#1a2a4a'); f.paste(im,(0,64)); d=ImageDraw.Draw(f)
    d.text((14,6),cap,font=ImageFont.truetype('segoeuib.ttf',24),fill='white')
    d.text((14,37),'Draft e-20261229-010 | 29/12/2026 | QA - Company, branch Alshellah | Build 1.2.621',font=ImageFont.truetype('segoeui.ttf',17),fill='white')
    f.save(P+out); s=f.resize((1300,round(f.height*1300/f.width))); b=io.BytesIO(); s.save(b,'JPEG',quality=88)
    return f'<figure><figcaption>{cap}</figcaption><img src="data:image/jpeg;base64,{base64.b64encode(b.getvalue()).decode()}"></figure>'
pics=pic('update_question_raw.png','update_question.png','1. The update is downloaded and MAC1 asks to apply it',[(748,414,1188,667),(34,178,340,224)])+pic('update_error_raw.png','update_error.png','2. After Ok, the update does not start and the version stays 1.2.621',[(748,448,1188,633),(34,178,340,224)])
def box(h,t,c,bg): return f'<div style="border-left:5px solid {c};background:{bg};padding:7px 11px;margin:0 0 9px"><b style="color:{c};font-size:15px">{h}</b><div>{t}</div></div>'
def sec(h,items,tag='ul'): return f'<b style="color:#1550a8;font-size:15px">{h}</b><{tag} style="margin:3px 0 9px">'+''.join(f'<li>{i}</li>' for i in items)+f'</{tag}>'
def table(rows): return '<table>'+''.join('<tr>'+''.join(f'<{"th" if n==0 else "td"}>{c}</{"th" if n==0 else "td"}>' for c in r)+'</tr>' for n,r in enumerate(rows))+'</table>'
H=f'<h1>{TITLE}</h1>'+table([['QA Bug Type','Issue Type','Severity','Screen','Found In'],['Happy Scenario','Incorrect Functionality','2 - High','Company Profile','1.2.621']])
H+=box('Summary','The new version is downloaded, but MAC1 cannot install it. After the user confirms, an error message appears and the app stays on the old version.','#1550a8','#eaf2fd')
H+=box('Good to know','<b>Updater:</b> a small program that comes with MAC1. It replaces the old app files with the new ones while MAC1 is closed.','#525c6a','#f3f5f8')
H+=sec('Preconditions',['MAC1 version 1.2.621 is installed on Windows.','Version 1.2.623 is available for the company.','The user can open Company Profile.'])
H+=sec('Steps to Reproduce',['Open Menu &gt; Administration &gt; Company Profile.','Open the tab Product Versioning Management. It shows Current version 1.2.621 and Latest available version 1.2.623.','Click Update.','Wait for the message "The new update has been downloaded. Do you want to close the application and apply the update now?"','Click Ok.'],'ol')
H+=box('Expected Result','MAC1 closes, installs version 1.2.623 and opens again with the new version, as the message in step 4 says.','#14703a','#e8f5ec')
H+=box('Actual Result','The message "The update could not be started. Please try again." appears. MAC1 stays open and the version is still 1.2.621. Trying again gives the same message. Reproduced 2 of 2.','#b3261e','#fdeceb')
H+=box('Impact','This computer cannot get the new version from inside MAC1. The message does not give the reason, so the user cannot solve the problem. It is not known yet if other computers have the same problem.','#8a5a00','#fff5e0')
H+=sec('Environment',['MAC1 version: 1.2.621, update to 1.2.623','Product Environment: 2026.12.29.2, status Completed','Company and branch: QA - Company, Alshellah','Computer: Windows 11 Pro, with Acronis Cyber Protect','Test date: 29/12/2026'])
H+=sec('Test Case',['No test case. Found while updating the app.'])
H+=f'<h2 style="break-before:page">Pictures</h2><div class="pics">{pics}</div>'
H+='<h2>Details for the developer</h2>'+table([['Time (29/12/2026)','What was seen'],
['10:19 to 10:20','The update from 1.2.620 to 1.2.621 worked on the same computer.'],
['15:20:42','WindowsUpdate.zip was saved (372,626,401 bytes). It opens and lists 4190 entries. The files inside were not all checked.'],
['15:20:49 to 15:40:10','17 log lines: [ERROR] ui.error-message | UpdateFailed. The log has no exception text or reason.'],
['15:40:10.508','Minerets.Shop.Updater.exe was created in %TEMP%\\MineretsShopUpdater.'],
['15:40:10.711','UpdateFailed was written to the log.'],
['15:40:10.994','The updater copy was deleted from the folder.']])
H+=sec('More facts',['No running updater process was seen, and updater-error.log has no new line since 24/12/2026.','MAC1 log: %LOCALAPPDATA%\\Minerets\\MineretsMacOne\\Data\\app-20261229.log','Minerets.Shop.Updater.exe has no digital signature.','A copy of the updater in another folder, not started, was not deleted in 10 seconds.'])
H+=box('Possible cause, not confirmed','MAC1 may fail to start the updater and then delete the copy, or Acronis may block it. The Acronis records could not be read without administrator rights.','#525c6a','#f3f5f8')
H+=sec('Please check',['Which error happens when MAC1 starts the updater copy, and which program deletes it.','What changed in the updater or in the way it is started in 1.2.621.','Write the real error to the log together with UpdateFailed.'])
css='@page{size:A4;margin:12mm}body{font:13px/1.45 Segoe UI,Arial;color:#1b2330}h1{font-size:19px;margin:0 0 9px}h2{font-size:16px;color:#1550a8;margin:12px 0 5px}table{border-collapse:collapse;margin:3px 0 10px;width:100%}th{background:#1550a8;color:#fff;text-align:left}th,td{border:1px solid #b9c2cf;padding:5px 9px}figure{margin:6px 0 10px}figcaption{font-weight:600}img{width:100%;border:1px solid #cfd6df}div,table,figure{break-inside:avoid}.pics{break-inside:auto}h2{break-after:avoid}'
open(O+NAME+'.html','w',encoding='utf-8').write(f'<!doctype html><html lang="en"><meta charset="utf-8"><title>{TITLE}</title><style>{css}</style><body>{H}</body></html>')
js=f"const{{chromium}}=require('playwright');(async()=>{{const b=await chromium.launch();const p=await b.newPage();await p.goto('file:///{O}{NAME}.html');await p.pdf({{path:'{O}{NAME}.pdf',format:'A4',printBackground:true,preferCSSPageSize:true}});await b.close()}})()"
r=subprocess.run(['node','-e',js],cwd=R,capture_output=True,text=True); print(r.returncode,r.stderr[:300])
