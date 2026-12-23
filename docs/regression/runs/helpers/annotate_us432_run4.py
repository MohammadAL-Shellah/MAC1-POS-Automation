# US-432 run 4 (2026-12-23, close and reopen of 23/12): caption band above the untouched capture + box on the checked field. Originals go to raw/.
import shutil,os,json
from PIL import Image,ImageDraw,ImageFont
SP=os.path.join(os.environ['TEMP'],'mac1-shots'); D='C:/Users/m.alshellah/MAC1-POS-Automation/QA-Database-Reference/Screenshots/US-432-Closing-Day'
ids=json.load(open('C:/Users/m.alshellah/MAC1-POS-Automation/docs/closing-day/US-432_Test_Cases_DevOps_IDs.json',encoding='utf-8-sig'))
F=lambda s,b='':ImageFont.truetype(f'C:/Windows/Fonts/segoeui{b}.ttf',s)
UI='23/12/2026 | Build 1.2.610 (950) | QA - Company, branch Alshellah | user m98'; DB='23/12/2026 | Build 1.2.610 (950) | QA database, ReadUser (read only) | US-432-Closing-Day.sql'
CASH=(24,250,1260,320); FOOT=(20,980,300,1022); LIST=(28,296,1910,360)
EXP=(1350,396,1908,430); REG=(1350,325,1908,430); MSG=(748,426,1188,656); WARN=(748,458,1188,622)
R=lambda a,b=None,x=884:(10,611+19*(a-1),x,630+19*((b or a)-1))
A=[
('050','ui','1_wo','r1_wo_closed','23/12 closed, Workorder clicked. Check: Working day not opened, the Work Order is blocked',UI,[WARN]),
('050','ui','2_return','r2_retclosed_confirm','23/12 closed at 15:48:17, Full Return of INV - TO_11000383. Check: Return Completed, it must be refused (draft e-20261223-015)',UI,[(752,333,1184,746)]),
('050','db','D38','D38_c7','D38: RTN - TO_11000040 (15:50:02, day closed) has no working day; RTN - TO_11000041 on the open day has TO_11000059',DB,[R(2,x=793)]),
('056','ui','1_message','r1_openday','Open Day clicked while 23/12 is closed. Check: the message of 6.1.4 (buttons Ok and Cancel)',UI,[MSG]),
('056','ui','2_reopened','r2_reopen_a','after Ok. Check: The working day has been reopened, Expected Cash 100.00 = Left in Drawer',UI,[(8,896,1928,960),EXP]),
('056','db','D35','D35_c1r','D35: IsClosed is 0 again and the reopen has its own log row (15:42:06, M98)',DB,[R(1),R(4)]),
('056','db','D39','D39','D39: columns of SalWorkingDayLog. Check: nothing marks the close before as canceled or removed (6.3)',DB,[R(1,13,382)]),
('057','ui','1_message','r1_openday','the reopen message before Cancel was clicked',UI,[MSG]),
('057','ui','2_after_cancel','r1_reopen_cancel','after Cancel. Check: no change, Expected Cash still 1,680.00',UI,[REG]),
('057','ui','3_after_x','r6_x','a later close: message dismissed with X. Check: the day stays closed, Expected Cash still 1,930.00',UI,[REG]),
('057','db','D35','D35_c1r','D35: Cancel was at 15:38. Check: no row between the close at 15:35:34 and the reopen at 15:42:06',DB,[R(3,4)]),
('060','ui','1_counted','r2c_2_counted','second close. Check: system 360.00 = 100.00 left + 210.00 + 50.00 paid after the reopen',UI,[CASH]),
('060','ui','2_zreport','r2c_5_zreport','Z-Report of the second close. Check: whole day, 3 invoices, sold 1,440.00, deposit 1,885.00',UI,[(24,260,1310,374),(1330,350,1630,376)]),
('060','db','D35','D35_c2','D35: both closes are in the log with user and time, the day has the total 1,940.00',DB,[R(1),R(3),R(5)]),
('060','db','D37','D37_c2','D37: the two new invoices belong to working day TO_11000059',DB,[R(2,3,645)]),
('069','ui','1_reopened','r2_reopen_a','the day after the reopen',UI,[(8,896,1928,960)]),
('069','db','D35','D35_c2','D35: open, close, reopen, second close in order. Check: no mark on the first close (question e-20261222-077)',DB,[R(2,5)]),
('069','db','D39','D39','D39: SalWorkingDayLog has no column for canceled or removed',DB,[R(1,13,382)]),
('086','ui','1_reopened','r2_reopen_b','after the reopen. Check: no start balance screen, opening date and 500.00 unchanged',UI,[REG]),
('086','ui','2_paid','r2_dash_549','after paying WO - TO_11000549. Check: 2 invoices, Expected Cash 310.00',UI,[(358,242,678,426),EXP]),
('086','db','D35','D35_c2','D35: one working day only for 23/12',DB,[R(1)]),
('086','db','D37','D37_c2','D37: INV - TO_11000382 belongs to the reopened day TO_11000059',DB,[R(2,x=645)]),
('087','ui','1_blocked','r1_wo_closed','no open day, Workorder clicked. Check: the message, the case expects another text',UI,[WARN]),
('087','db','D34','D34_c7','D34: the next number 551 was created only after the reopen, nothing saved while closed',DB,[R(3,x=1160)]),
('088','ui','1_blocked','r1_wo_closed','no open day, Workorder is the only way to pay the kept WO. Check: the message, the case expects another text',UI,[WARN]),
('088','ui','2_details','r1_wo549_closed','kept WO - TO_11000549 from the Vouchers List. Check: details only, no Payment button',UI,[(28,137,1908,210)]),
('088','db','D37','D37_c2','D37: its invoice is from 15:44:11, after the reopen at 15:42:06',DB,[R(2,x=645)]),
('089','ui','1_closed_confirm','r2_retclosed_submit','no open day, 23/12 closed. Check: the return can be confirmed',UI,[(752,303,1184,778)]),
('089','ui','2_closed_saved','r2_retclosed_confirm','no open day. Check: Return Completed, it must be refused (draft e-20261223-015)',UI,[(752,333,1184,746)]),
('089','ui','3_open_saved','r7_ret40_done','day open again: return of INV - TO_11000385, 40.00 cash',UI,[(752,333,1184,746)]),
('089','ui','4_open_dash','r7_dash_ret','after it. Check: Expected Cash from 23.00 to -17.00',UI,[EXP]),
('089','db','D38','D38_c7','D38: row 1 on the open day has TO_11000059, row 2 on the closed day has no working day',DB,[R(1,2,793)]),
('106','ui','1_reopened','r2_reopen_b','after the reopen. Check: no start balance screen, opening date and 500.00 unchanged, Expected Cash 100.00',UI,[REG]),
('106','db','D35','D35_c1r','D35: the day keeps opening 500, one new log row for the reopen with 100 = Left in Drawer',DB,[R(1),R(4)]),
('107','ui','1_zreport6','r6c_5_zreport','Z-Report of the sixth close of the same day',UI,[(1300,136,1630,202)]),
('107','db','D35','D35_c7','D35: one working day; open, 6 closes and 6 reopens, every one with user and time',DB,[(10,611,884,886)]),
('108','ui','1_zreport6','r6c_5_zreport','Z-Report after 6 closes. Check: sold 1,530, returned 50, cash 1,930 / 1,927, Hala 50, deposit 1,907',UI,[(24,260,1310,374),(24,512,1310,876),(1330,260,1630,406)]),
('108','db','D35','D35_c6','D35: deposits 1580 + 305 + 10 + 0 + 12 + 0 = 1907, the same as the day',DB,[(686,611,765,858)]),
('108','db','D36','D36_c6','D36: one closing row per method, Cash 1930 / 1927 and Hala 50 once',DB,[R(1,x=1192),R(6,x=1192)]),
('109','ui','1_left','r1_3_deposit','first close, counted 1,680.00 = system, 100.00 left in the drawer',UI,[(32,290,1252,368)]),
('109','ui','2_dash','r2_dash_551','after 260.00 cash sales on the reopened day. Check: Expected Cash 360.00',UI,[EXP]),
('109','ui','3_counted','r2c_2_counted','second close. Check: system 360.00 = 100.00 + 260.00 (5.00 over typed on purpose)',UI,[CASH]),
('109','db','D35','D35_c2','D35: reopen with 100, second close with system 360. The opening on that close row is 500 (question e-20261223-017)',DB,[R(4,5)]),
('110','ui','1_over','r2c_3_deposit','close with 5.00 over, 60.00 left in the drawer',UI,[(32,290,1252,368)]),
('110','ui','2_repeated','r3d_2_counted','next close: 60.00 left - 50.00 refund = 10.00 in the drawer. Check: system says 5.00 and Over 5.00 again',UI,[CASH]),
('110','ui','3_negative','r4_open','reopened with nothing left and no movement. Check: Expected Cash -5.00 (draft e-20261223-018)',UI,[EXP]),
('110','ui','4_again','r4_3_deposit','0.00 counted in the empty drawer. Check: over by 5.00 a third time',UI,[(32,210,1252,450)]),
('110','db','D35','D35_c4','D35: reopen rows 60 and 0, but system 5 and -5 on the closes after them',DB,[R(6,9)]),
('111','ui','1_short','r5c_3_deposit','close with 3.00 short, 20.00 left in the drawer',UI,[(32,290,1252,368)]),
('111','ui','2_reopened','r6_open','reopened, no movement. Check: Expected Cash 23.00, the drawer has 20.00 (draft e-20261223-018)',UI,[EXP]),
('111','ui','3_repeated','r6_2_counted','20.00 counted. Check: Short 3.00 again',UI,[CASH]),
('111','db','D35','D35_c6','D35: reopen with 20, next close with system 23, counted 20',DB,[R(12,13)]),
('113','ui','1_close5','r5c_2_count','close 5, one Hala sale of 50.00',UI,[(24,326,1260,398)]),
('113','ui','2_close6','r6_2_count','close 6, no new Hala sale. Check: 50.00 is shown again (question e-20261223-019)',UI,[(24,326,1260,398)]),
('113','ui','3_zreport6','r6c_5_zreport','Z-Report of close 6. Check: Hala 50.00, not doubled',UI,[(24,660,1310,692)]),
('113','db','D36','D36_c6','D36: Hala 50 once after two closes',DB,[R(6,x=1192)]),
('114','ui','1_opens','r2_wo_next','reopened day, plate 5281DRB. Check: WO - TO_11000549 opens with its item, 210.00',UI,[(28,54,240,98),(1382,192,1914,296)]),
('114','ui','2_paid','r2_dash_549','after the payment. Check: 0 Pending, 2 invoices, Expected Cash 310.00',UI,[(358,242,1006,426),EXP]),
('114','db','D34','D34_c7','D34: WO - TO_11000549 is Submitted on TO_11000059',DB,[R(1,x=1160)]),
('114','db','D37','D37_c2','D37: INV - TO_11000382, 210 cash, on TO_11000059',DB,[R(2,x=645)]),
('115','ui','1_before','r7_open','reopened day before the refund. Expected Cash 23.00',UI,[EXP]),
('115','ui','2_return','r7_ret40_done','RTN - TO_11000041, 40.00 cash',UI,[(752,333,1184,746)]),
('115','ui','3_after','r7_dash_ret','after the refund. Check: 23.00 - 40.00 = -17.00, no warning (question e-20261223-020)',UI,[EXP]),
('115','db','D38','D38_c7','D38: the return belongs to the reopened day TO_11000059',DB,[R(1,x=793)]),
('116','ui','1_copied','r4_2_copy_negative','system cash -5.00 copied. Next accepts it',UI,[CASH,FOOT]),
('116','ui','2_refused','r4_x2','Close Day clicked. Check: Cash to deposit cannot be negative.',UI,[(8,896,1648,960)]),
('116','db','D35','D35_c4','D35: no close with a negative counted amount, the close was done later with 0',DB,[R(9)]),
('117','ui','1_message','r1_close_closed','all days closed, Close Day clicked. Check: No opened days, no sign-in',UI,[WARN]),
('117','db','D35','D35_c1','D35: the day is closed, no new row',DB,[R(1,3)]),
('118','ui','1_left','r1_3_deposit','the last open day is closed with 100.00 left in the drawer',UI,[(32,290,1252,368)]),
('118','ui','2_dash','r1_dash_refreshed','after the close and a refresh. Check: Expected Cash 1,680.00 (question e-20261223-016)',UI,[EXP]),
('118','ui','3_reopened','r2_reopen_b','after the reopen it is 100.00',UI,[EXP]),
('118','db','D35','D35_c1','D35: the close saved deposit 1580 and left 100',DB,[R(1)]),
]
n=0
for case,kind,suf,src,text,l2,boxes in A:
    cid='TC-CD-'+case; p=f'{SP}/{src}.png'
    im=Image.open(p).convert('RGB'); w,h=im.size
    o=Image.new('RGB',(w,h+76),(24,40,72)); o.paste(im,(0,76)); d=ImageDraw.Draw(o)
    t1=f'{cid}: {text}'; s=20
    while F(s,'b').getlength(t1)>w-30: s-=1
    d.text((15,8),t1,font=F(s,'b'),fill='white'); d.text((15,42),l2,font=F(17),fill='white')
    for a,b,c,e in boxes: d.rectangle([a,b+76,c,e+76],outline=(255,0,0),width=4)
    name=f'{cid}_{kind}_'+('run2312d_' if kind=='ui' else 'run2312d_')+suf
    o.save(f'{D}/{name}.png'); shutil.copy(p,f'{D}/raw/{name}_raw.png'); n+=1
print(n,'images')
# contact sheets to check every box by eye
import glob
fs=sorted(glob.glob(f'{D}/TC-CD-*_run2312d_*.png'))
for k in range(0,len(fs),16):
    sh=Image.new('RGB',(1960,1160),'white')
    for i,f in enumerate(fs[k:k+16]):
        t=Image.open(f); t.thumbnail((486,286)); sh.paste(t,((i%4)*490,(i//4)*290))
    sh.save(f'{SP}/sheetd_{k//16}.png')
