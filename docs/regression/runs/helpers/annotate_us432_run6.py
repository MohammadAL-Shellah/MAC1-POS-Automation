# US-432 run 7 (2026-12-24, next working day, Open Day). Caption band above the untouched capture + box on the checked field.
# Boxes of UI captures are given in preview sheet pixels (3 x 3 grid of 640 x 350) and converted; database rows by row number.
import shutil,os,json,glob
from PIL import Image,ImageDraw,ImageFont
SP=os.path.join(os.environ['TEMP'],'mac1-shots'); D='C:/Users/m.alshellah/MAC1-POS-Automation/QA-Database-Reference/Screenshots/US-432-Closing-Day'
PO='C:/Users/m.alshellah/AppData/Local/Temp/claude/69ad5ad35d59726c/3acab800-0261-4011-88d7-77aa2774e4f8/scratchpad'
F=lambda s,b='':ImageFont.truetype(f'C:/Windows/Fonts/segoeui{b}.ttf',s)
UI='24/12/2026 | Build 1.2.610 (950) | QA - Company, branch Alshellah | user m98'; RO=UI.replace('user m98','user Role (Branch Manager)')
DB='24/12/2026 | Build 1.2.610 (950) | QA database, ReadUser (read only) | US-432-Closing-Day.sql'
PT='24/12/2026 | Portal 2026.12.23.1 | QA - Company, branch Alshellah'; PR='24/12/2026 | Build 1.2.610 (950) | printed with Microsoft Print to PDF | branch Alshellah'
def U(a,b,c,e):
    k,r=a//648,b//380; return (int((a-2-k*648)*3.025),int((b-22-r*380)*2.994),int((c-2-k*648)*3.025),int((e-22-r*380)*2.994))
def P(a,b,c,e):
    k,r=a//648,b//380; f=1580/614; return (int((a-2-k*648)*f),int((b-22-r*380)*f),int((c-2-k*648)*f),int((e-22-r*380)*f))
R=lambda a,b=None,x=884:(10,611+19*(a-1),x,630+19*((b or a)-1))
REG=(1350,325,1908,430); EXP=(1350,396,1908,430)
LIFT=(980,230,1592,330); STA=(980,348,1592,447); MSG=(745,385,1192,694); WOC=(690,244,1004,422); CR=(1350,325,1908,430)
A=[
('051','ui','1_login','n6_login','23/12 still open, log out and log in on 24/12. Check: no message about the previous day (draft e-20261224-001)',UI,[(1350,244,1908,430),(174,88,512,124)]),
('051','ui','2_openday','n3_openday','the message comes only after Menu > Open Day',UI,[MSG]),
('051','db','C5','C5_nd_noday','C5: 23/12 (TO_11000059) is still open and there is no row for 24/12',DB,[R(1,x=1352)]),
('079','ui','1_message','n3_openday','Must Close = No, 23/12 open, Open Day clicked. Check: the text is not the one of the story (question e-20261224-004)',UI,[MSG]),
('079','ui','2_signin','n23_popup','Close Day clicked in the message. Check: the sign-in panel opens',UI,[(10,74,446,390)]),
('079','ui','3_list','n24_list','after Sign In. Check: Opened Working Days with 23/12',UI,[(28,304,1906,364)]),
('079','ui','4_after','n33_fin1','after Finish. Check: MAC1 is on the Dashboard, Open Day does not start by itself (question e-20261224-004)',UI,[(1350,244,1908,430)]),
('079','ui','5_opened','n50_open','Open Day clicked by the user. Check: 24/12 is open as TO_11000060',UI,[(1350,244,1908,430)]),
('079','db','C5','C5_nd_open','C5: 23/12 has IsClosed 1, 24/12 is open',DB,[R(1,2,1352)]),
('080','ui','1_message','n3_openday','the message offers Continue without closing',UI,[(780,558,1158,608)]),
('080','ui','2_continue','n4_continue','after Continue without closing. Check: the start balance screen opens, no access card is asked. Cancelled here, 24/12 can be opened only once',UI,[LIFT,STA]),
('081','ui','1_setting','n8_must_set','Operational Setting: Must Close Day Before Opening = On',UI,[(28,420,1906,470)]),
('081','ui','2_message','n9_mustopen','Open Day with 23/12 open. Check: only Close Day and Cancel, no way to continue',UI,[(708,414,1228,668)]),
('081','db','C3','C3_nd_must1','C3: MustCloseDayBeforeOpening = 1 for Alshellah',DB,[R(15,x=764)]),
('081','db','C5','C5_nd_noday','C5: no working day for 24/12 after the refused try',DB,[R(1,x=1352)]),
('082','ui','1_message','n14_role_msg','Must Close = No, user without Close Working Day. Check: same message and Close Day button as an authorised user (draft e-20261224-003)',RO,[MSG]),
('082','ui','2_refused','n16b_3','Close Day tried by this user. Check: Sorry, you do not have permission to close the working day',RO,[(10,895,1926,970)]),
('082','ui','3_continue','n17_role_continue','Continue without closing. Check: the screen opens and no access card is asked',RO,[LIFT,STA]),
('082','ui','4_must','n20_role_must','same user with Must Close = Yes. Check: no text about the Administrator, no Continue with access card',RO,[(708,414,1228,668)]),
('082','db','D42','D42_nd_deny','D42: CloseWorkingDay has type 3 (Deny) for Branch Manager during the test',DB,[R(2,x=602)]),
('078','ui','1_permission','n13_edit_deny','POS Permissions during the test: Edit Start Balance = Deny for Branch Manager',UI,[(1118,340,1902,384)]),
('078','ui','2_before','n17_role_continue','start balance screen of user Role, 500.00',RO,[STA]),
('078','ui','3_changed','n18_role_edit','key 1 pressed. Check: the value changes to 5,001.00 and nothing is refused (draft e-20261224-002). Not saved',RO,[STA]),
('078','db','D42','D42_nd_deny','D42: EditStartBalance has type 3 (Deny) for Branch Manager during the test',DB,[R(1,x=602)]),
('078','db','D42_restored','D42_nd_restored','D42 after the test: the two Deny rows are gone, permissions are as before',DB,[R(1,2,602)]),
('022','ui','1_selected','n25_hold','23/12, five pending Work Orders selected together',UI,[(30,208,1626,672)]),
('022','ui','2_question','n26_q','Keep for next day. Check: Carry to Next Day question',UI,[(690,400,1246,692)]),
('022','ui','3_kept','n27_kept','after Yes. Check: all five have the label Kept, nothing is saved until the close',UI,[(30,208,1626,672)]),
('022','ui','4_nextday','n51_woinfo','24/12 open. Check: the five are on the new day, but without a shifted label (draft e-20261223-013)',UI,[(30,540,1906,862)]),
('022','db','D56_closed','D56_nd_before','D56 after the close: IsShiftedEOD 1 and ShiftedFrom TO_11000059 for the five',DB,[R(1,5,860)]),
('022','db','D56_opened','D56_nd_open','D56 after Open Day: the five belong to TO_11000060',DB,[R(1,5,860)]),
('074','ui','1_left50','n30_deposit','close of 23/12: Left in Drawer 50.00, deposit 50.00 of 100.00',UI,[(840,215,1260,440)]),
('074','ui','2_openday','n34_open','Open Day. Check: Lift in drawer 50.00 and Start Cash Balance 550.00 (50 + 500)',UI,[LIFT,STA]),
('074','ui','3_readonly','n35_liftro','Lift clicked and key 2 pressed. Check: Lift stays 50.00, only the start balance changes. Cancelled',UI,[LIFT,STA]),
('074','db','C5','C5_nd_open','C5: 23/12 CloseLeftCashAmount 50, 24/12 OpenBalanceCashAmount 550',DB,[R(1,2,1352)]),
('052','ui','1_zreport','n32_z','Z-Report of 23/12. Check: Left in Drawer 50.00',UI,[(1330,320,1626,346)]),
('052','ui','2_openday','n48_550','Open Day of 24/12. Check: 50.00 left + 500.00 default = 550.00',UI,[LIFT,STA]),
('052','ui','3_dashboard','n50_open','after Open shift. Check: Opening Cash Balance 550.00, Expected Cash Balance 550.00',UI,[CR]),
('052','db','C5','C5_nd_open','C5: OpenBalanceCashAmount 550 on TO_11000060',DB,[R(1,x=1352)]),
('068','ui','1_confirm','n48_550','Open Day, 550.00 confirmed with Open shift',UI,[STA]),
('068','db','C6','C6_nd_open','C6: new row at 00:19:56 with IsClosed 0, user M98 and opening balance 550',DB,[R(1,x=1228)]),
('075','ui','1_zero','n4_continue','last closed day (22/12) had 0.00 left. Check: Lift 0.00 and Start 500.00. Viewed only, not confirmed',UI,[LIFT,STA]),
('075','db','C5','C5_nd_noday','C5: TO_11000058 of 22/12 is the last closed day, CloseLeftCashAmount 0',DB,[R(2,x=1352)]),
('076','ui','1_setting','n42_lift0_set','Operational Setting: Display Lift Cash Balance = Off',UI,[(28,490,1906,540)]),
('076','ui','2_openday','n43_nolift','Open Day. Check: Lift in drawer is hidden, Start is 550.00, so the 50.00 is still added (question e-20261222-080). Viewed only',UI,[(980,285,1592,392)]),
('076','db','C3','C3_nd_lift0','C3: DisplayLiftCashBalance = 0 for Alshellah',DB,[R(7,x=764)]),
('077','ui','1_zero','n45_start0','Display Start Balance Value = Off. Check: Start Cash Balance is 0.00',UI,[STA]),
('077','ui','2_typed','n46_250','250 typed. Check: the value is taken. Viewed only, not confirmed',UI,[STA]),
('077','db','C3','C3_nd_start0','C3: DisplayStartBalanceValue = 0 for Alshellah',DB,[R(8,x=764)]),
('077','db','C3_restored','C3_nd_final','C3 after the test: Lift 1, Start 1, MustClose 0',DB,[R(7,8,764),R(15,x=764)]),
('084','ui','1_cancel','n36_cancel','Cancel on the start balance screen, 23/12 already closed. Check: Dashboard, no working day',UI,[(1350,244,1908,430)]),
('084','ui','2_workorder','n38_wo2','Workorder. Check: Operation not allowed. Please open the day before proceeding',UI,[(748,448,1190,634)]),
('084','ui','3_closeday','n39_cd','Close Day. Check: No opened days',UI,[(748,460,1190,622)]),
('084','ui','4_reports','n41_report','Reports. Check: the screen opens',UI,[(40,56,190,104)]),
('084','db','C5','C5_nd_closed','C5: no working day for 24/12 after the cancel',DB,[R(1,x=1352)]),
('084','db','C6','C6_nd_closed','C6: no row for the cancel, the last row is the close of 23/12 (question e-20261224-006)',DB,[R(1,x=1228)]),
('084','db','D57','D57_nd','D57: tables with log data. No table for user events such as this cancel was found',DB,[R(1,15,484)]),
('085','ui','1_dashboard','n50_open','right after Open Day. Check: 8 Pending on the new day',UI,[WOC]),
('085','ui','2_woinfo','n51_woinfo','WO info of 24/12. Check: the kept Work Orders are listed as Pending, without a shifted label (draft e-20261223-013)',UI,[(30,540,1906,1022)]),
('085','ui','3_vouchers','n53_vouchers','Vouchers List. Check: status New, no shifted label',UI,[(30,244,1906,548)]),
('085','db','D56','D56_nd_open','D56: WorkingDay TO_11000060, ShiftedFrom TO_11000059',DB,[R(1,7,860)]),
('024','ui','1_workorder','n55_wo','kept WO - TO_11000556 opened on 24/12. Check: it can be used, but nothing marks it as shifted (draft e-20261223-013)',UI,[(70,56,320,96),(1534,54,1912,98)]),
('024','ui','2_payment','n57_pay','cash payment of 50.00 on 24/12',UI,[(608,898,1378,958)]),
('024','ui','3_before','n50_open','Dashboard before the payment: sales 0.00, cash 550.00, 8 Pending',UI,[(30,244,348,422),WOC,CR,(1350,500,1908,840)]),
('024','ui','4_after','n58_dash','after the payment. Check: sales 50.00, net 43.48, VAT 6.52, cash 600.00, 7 Pending, 1 Completed',UI,[(30,244,348,422),WOC,CR,(1350,500,1908,840)]),
('024','db','D56','D56_nd_paid','D56: WO 556 Submitted, INV - TO_11000391 is on TO_11000060',DB,[R(7,x=1003)]),
('024','db','D58','D58_nd','D58: invoice total 50.00, Cash 50.00, no stock row (service)',DB,[R(1,x=810)]),
]
if __name__=='__main__':
    for f in glob.glob(f'{D}/TC-CD-*_run2412a_*.png'): os.remove(f)
    n=0
    for case,kind,suf,src,text,l2,boxes in A:
        cid='TC-CD-'+case; p=f'{PO}/{src[1:]}.png' if src[0]=='@' else f'{SP}/{src}.png'
        im=Image.open(p).convert('RGB'); w,h=im.size
        o=Image.new('RGB',(w,h+76),(24,40,72)); o.paste(im,(0,76)); d=ImageDraw.Draw(o)
        t1=f'{cid}: {text}'; s=20
        while F(s,'b').getlength(t1)>w-30: s-=1
        d.text((15,8),t1,font=F(s,'b'),fill='white'); d.text((15,42),l2,font=F(17 if w>1300 else 15),fill='white')
        for a,b,c,e in boxes: d.rectangle([a,b+76,c,e+76],outline=(255,0,0),width=4)
        name=f'{cid}_{kind}_run2412a_{suf}'
        o.save(f'{D}/{name}.png'); shutil.copy(p,f'{D}/raw/{name}_raw.png'); n+=1
    print(n,'images')
    fs=[f'{D}/TC-CD-{a[0]}_{a[1]}_run2412a_{a[2]}.png' for a in A]
    for k in range(0,len(fs),12):
        sh=Image.new('RGB',(1960,1180),'white')
        for i,f in enumerate(fs[k:k+12]):
            t=Image.open(f); t.thumbnail((650,290)); sh.paste(t,((i%3)*653,(i//3)*295))
        sh.save(f'{SP}/sheetf_{k//12}.png')
