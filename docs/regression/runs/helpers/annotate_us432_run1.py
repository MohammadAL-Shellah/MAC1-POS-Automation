# Caption band above the untouched capture + box on the checked field. Raw originals go to raw/.
import sys,shutil,os
from PIL import Image,ImageDraw,ImageFont
SP=os.path.dirname(os.path.abspath(__file__)); D='C:/Users/m.alshellah/MAC1-POS-Automation/QA-Database-Reference/Screenshots/US-432-Closing-Day'
F=lambda s,b='':ImageFont.truetype(f'C:/Windows/Fonts/segoeui{b}.ttf',s)
UI='23/12/2026 | Build 1.2.610 (950) | QA - Company, branch Alshellah | user '; DB='23/12/2026 | Build 1.2.610 (950) | QA database, ReadUser (read only) | US-432-Closing-Day.sql'
A={
'TC-CD-003_ui_run2312_1_signin_filled':('s4_filled','TC-CD-003 (2401): user name and password entered. Check: password is masked, Sign In available',UI+'m98',[(24,250,430,390)]),
'TC-CD-003_ui_run2312_2_open_days_list':('s5_list','TC-CD-003 (2401): after Sign In. Check: Close a Working Day opens on Opened Working Days, 28 days open',UI+'m98',[(20,130,530,192),(1780,142,1914,176)]),
'TC-CD-003_db_D3_after':('ssms_d3_after','TC-CD-003 (2401), D3 after sign-in: still 28 open days, same as the list on screen and as before the case',DB,[(42,592,112,970)]),
'TC-CD-002_ui_run2312_1_role_denied':('g7_saved_a','TC-CD-002 (2400): test setup. Check: Branch Manager (role of user Role) has Deny on Screen access and Close Working Day',UI+'m98',[(1810,246,1896,282),(1810,328,1896,364)]),
'TC-CD-002_ui_run2312_2_menu_no_close_day':('h1_menu','TC-CD-002 (2400): menu of the denied user. Check: Quick Access shows Open Day and Workorder, no Close Day and no message',UI+'Role',[(18,204,434,312)]),
'TC-CD-002_ui_run2312_3_search_no_result':('h3_search','TC-CD-002 (2400): the denied user searches the menu for Close. Check: No results found',UI+'Role',[(18,146,434,238)]),
'TC-CD-002_ui_run2312_4_panel_refused':('h5_after_2','TC-CD-002 (2400): Role signs in on the Close Day panel. Check: "Sorry, you do not have permission to close the working day.", the list does not open',UI+'m98, Role entered in the panel',[(24,250,430,390),(56,906,470,950)]),
'TC-CD-002_db_D11_during_deny':('ssms_d11_during','TC-CD-002 (2400), D11 during the test: CloseWorkingDay and View of Branch Manager have type 3 (Deny)',DB,[(10,610,696,650)]),
'TC-CD-002_db_D11_after_restore':('ssms_d11_after','TC-CD-002 (2400), D11 after the test: View is back to type 1 (Allow) and there is no CloseWorkingDay row, as on the screen before',DB,[(10,610,696,631)]),
}
for n in (sys.argv[1:] or A):
    src,t1,t2,boxes=A[n]; p=f'{SP}/{src}.png'
    im=Image.open(p).convert('RGB'); w,h=im.size
    o=Image.new('RGB',(w,h+76),(24,40,72)); o.paste(im,(0,76)); d=ImageDraw.Draw(o)
    s=20
    while F(s,'b').getlength(t1)>w-30: s-=1
    d.text((15,8),t1,font=F(s,'b'),fill='white'); d.text((15,42),t2,font=F(17),fill='white')
    for a,b,c,e in boxes: d.rectangle([a,b+76,c,e+76],outline=(255,0,0),width=4)
    o.save(f'{D}/{n}.png'); shutil.copy(p,f'{D}/raw/{n}_raw.png'); print(n)
