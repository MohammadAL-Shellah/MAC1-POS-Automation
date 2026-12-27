"""Bug 3324: mark both flag columns on copies of the raw SSMS captures (raw files are not changed)."""
import os
from PIL import Image, ImageDraw, ImageFont
B='C:/Users/m.alshellah/MAC1-POS-Automation/QA-Database-Reference/Screenshots/US-432-Closing-Day/'
f=lambda n,s: ImageFont.truetype('C:/Windows/Fonts/'+n,s)
RED,YEL=(255,40,40),(255,200,0)
for src,out,t,a,b in [
 ('closed','bug3324_1_after_close','After closing the day (before Open Day)','IsShiftedEOD = 1','ShiftedFromWorkingDayID = closed day TO_11000059'),
 ('opened','bug3324_2_after_open','After Open Day','IsShiftedEOD = 0 (changed)','ShiftedFromWorkingDayID = TO_11000059 (kept)')]:
    r=Image.open(B+f'raw/TC-CD-022_db_run2412a_D56_{src}_raw.png').convert('RGB'); H=112
    im=Image.new('RGB',(r.width,r.height+H),(24,40,72)); im.paste(r,(0,H)); d=ImageDraw.Draw(im)
    d.text((15,8),'TC-CD-022: '+t+', WO - TO_11000562 to 566',font=f('segoeuib.ttf',21),fill='white')
    d.rectangle((15,46,33,64),outline=RED,width=4); d.text((42,41),'Flag 1: '+a,font=f('segoeuib.ttf',18),fill='white')
    d.rectangle((560,46,578,64),outline=YEL,width=4); d.text((587,41),'Flag 2: '+b+' (column ShiftedFrom)',font=f('segoeuib.ttf',18),fill='white')
    d.text((15,76),'24/12/2026 | Build 1.2.610 (950) | QA database, ReadUser (read only) | US-432-Closing-Day.sql, query D56',font=f('segoeui.ttf',17),fill='white')
    y0,y1=H+592,H+705
    d.rectangle((523,y0,602,y1),outline=RED,width=3); d.rectangle((604,y0,688,y1),outline=YEL,width=3)
    p=B+f'TC-CD-022_db_{out}.png'; assert not os.path.exists(p),p
    im.save(p); print(p,im.size,r.size)
