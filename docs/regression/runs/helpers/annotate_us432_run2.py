# US-432 run 2 (2026-12-23): caption band above the untouched capture + box on the checked field. Originals go to raw/.
import shutil,os,json
from PIL import Image,ImageDraw,ImageFont
SP=os.path.join(os.environ['TEMP'],'mac1-shots'); D='C:/Users/m.alshellah/MAC1-POS-Automation/QA-Database-Reference/Screenshots/US-432-Closing-Day'
ids=json.load(open('C:/Users/m.alshellah/MAC1-POS-Automation/docs/closing-day/US-432_Test_Cases_DevOps_IDs.json',encoding='utf-8-sig'))
F=lambda s,b='':ImageFont.truetype(f'C:/Windows/Fonts/segoeui{b}.ttf',s)
UI='23/12/2026 | Build 1.2.610 (950) | QA - Company, branch Alshellah | user m98'; DB='23/12/2026 | Build 1.2.610 (950) | QA database, ReadUser (read only) | US-432-Closing-Day.sql'
CASH=(24,250,1260,320); FOOT=(20,980,300,1022); LIST=(28,296,1910,360)
A=[
('008','ui','1_list','c008_list','oldest day first, tag Close Day, others locked. Check: first 19/11 day shows Completed 2',UI,[LIST,(28,490,1910,554)]),
('008','db','D14','D14','D14: the day opened 19/11 11:11 has only 3 cancelled WOs, so Completed must be 0',DB,[(10,782,440,800)]),
('008','db','D20','D20','D20: the 2 returns belong to the other 19/11 day, opened 11:27',DB,[(10,611,778,650)]),
('009','ui','1_list','c008_list','28 days open, all of branch Alshellah. Check: badge and days against D13',UI,[(1784,144,1912,174)]),
('009','ui','2_rest','c009_list_rest','the last 9 days of the list (after 19 days were closed), 14/12 to 23/12, all of Alshellah',UI,[(28,296,1910,900)]),
('009','db','D13','d13','D13: 28 open days of branch Alshellah',DB,[(10,611,780,972)]),
('010','ui','1_lock','c010_lock','click on 17/11 while 16/11 is open. Check: the message, the day does not open',UI,[(748,448,1188,632)]),
('011','ui','1_back','c011_back_list','Back on Holding Vouchers. Check: the full list is shown again, 28 days open',UI,[(28,130,1912,192)]),
('011','ui','2_arrow','c011_backarrow','back arrow on Cash Deposit. Check: MAC1 shows the Dashboard, no company screen',UI,[(28,80,650,130)]),
('011','db','C7','C7','C7: the day is still open after leaving (IsClosed 0, close amounts 0)',DB,[(10,611,1324,630)]),
('013','ui','1_empty','c013_hold','day without pending vouchers. Check: There is no pending voucher, with Back and Next',UI,[(720,588,936,616),(1268,974,1632,1028)]),
('025','ui','1_methods','c029_zero_open','all 9 methods in the system order, Credit Card as one line',UI,[(28,250,1260,930)]),
('025','db','D22','D22_c','D22: order of the payment methods in the system (method 9 is named stc Qitaf)',DB,[(10,611,426,782)]),
('026','ui','1_denoms','d1711_2a_denoms','quantities typed for 17/11. Check: subtotals and Total counted 825.00',UI,[(30,146,440,220)]),
('026','ui','2_confirmed','d1711_2_counted','after Confirm the total 825.00 is in Counted of Cash',UI,[CASH]),
('026','db','D18','D18_c','D18: CashCountedRows is 0 for 17/11 although denominations were used (question e-20261222-078)',DB,[(10,630,1210,650)]),
('027','ui','1_typed','c033_short','900 typed directly. Check: accepted without denominations, variance calculated',UI,[CASH]),
('028','ui','1_negative','c028_neg','-5 typed. Check: the minus is not accepted, 5 stays',UI,[CASH]),
('028','ui','2_decimals','c028_3dec','910.129 typed. Check: cut to 910.12',UI,[CASH]),
('028','ui','3_large','c028_large','99999999999 typed. Check: accepted, shown as cash over',UI,[CASH,FOOT]),
('029','ui','1_zero','c029_zero_typed','25 typed for Tabby with System amount 0.00. Check: accepted, +25.00 (bug 1194 expects it blocked)',UI,[(24,635,1260,705)]),
('030','ui','1_shown','c036_copy','HideNetCash = No. Check: System amount, copy icon and Variance are shown',UI,[(780,214,1260,390)]),
('032','ui','1_1611','c036_copy','16/11: Cash 910.00 (100 opening + 810 receipts), Hala 30.00. Matches the database',UI,[(24,250,1260,396)]),
('032','ui','2_1911','d1911a_2_counted','19/11 day opened 11:11: Cash 25.10, but the day has 150.00 opening and no documents',UI,[CASH]),
('032','db','D21','D21_c','D21: 171 rows checked, one difference: 19/11 11:11 Cash 25.10 against 150.00',DB,[(10,611,490,650)]),
('033','ui','1_deficit','c033_short','counted 900 of 910. Check: -10.00 in red, cash short 10.00',UI,[CASH,FOOT]),
('034','ui','1_over','c034_over','counted 920 of 910. Check: +10.00 in green, cash over 10.00',UI,[CASH,FOOT]),
('035','ui','1_match','c035_match','counted 910 of 910. Check: Match, no warning in the footer',UI,[CASH]),
('036','ui','1_copy','c036_copy','after the copy icon. Check: Counted 910.00 and Match',UI,[CASH]),
('038','ui','1_default','c038_deposit','default values. Check: Left in Drawer 0, Cash to Deposit 910.00 = Total Counted Cash',UI,[(28,208,1256,452)]),
('039','ui','1_left50','c045_deposit50','Left in Drawer 50. Check: Cash to Deposit 860.00',UI,[(28,288,1256,452)]),
('039','db','D18','D18','D18: deposit 860 and left 50 saved for 16/11',DB,[(10,611,1188,630)]),
('040','ui','1_cleared','c040_cleared','Left in Drawer cleared after 50. Check: Cash to Deposit is 910.00 again',UI,[(28,288,1256,452)]),
('040','db','D18','D18_c','D18: 27/11, Left 600 cleared before closing, saved deposit 514 and left 0',DB,[(10,782,1210,801)]),
('041','ui','1_over','c041_refused','14/12: Left 600 of 500.00 counted, Close Day clicked. Check: refused, Cash to deposit cannot be negative.',UI,[(28,288,1256,452),(8,896,1648,960)]),
('041','ui','2_equal','d2511_3_deposit','Left equal to the total (248.05). Check: Cash to Deposit 0.00 is accepted (question e-20261207-007)',UI,[(28,288,1256,452)]),
('042','ui','1_noleft','d2111_3_deposit','21/11 with Left in Drawer 0, then Close Day',UI,[(28,288,1256,452)]),
('042','ui','2_zreport','d2111_5_zreport','the Summary Z-Report opens after Close Day',UI,[(28,140,1632,200)]),
('043','ui','1_1611','c043_z5','16/11: all fields shown and equal to the database',UI,[(28,232,1310,436),(1330,232,1632,468)]),
('043','ui','2_1911','d1911a_5_zreport','19/11 11:11: Total Returned Amount 124.90 and 2 transactions, the day has no returns',UI,[(28,292,1310,316),(28,382,1310,406)]),
('043','db','D20','D20','D20: both returns (100.00 + 24.90) belong to the day opened 11:27',DB,[(10,611,778,650)]),
('045','ui','1_note','c045_note_filled','note typed on the Z-Report of 16/11',UI,[(694,396,1244,684)]),
('045','db','D18','D18','D18: IsClosed 1, 910 / 910 / 860 / 50 and the note are saved',DB,[(10,611,1188,630)]),
('045','db','D19','D19','D19: counted value saved per payment method (Cash 910, Hala 30)',DB,[(10,611,1142,782)]),
('047','ui','1_dash','d0712_6_dashboard','Expected Cash Balance 13,373.59',UI,[(1350,396,1908,470)]),
('047','db','B5','B5_b','B5: DayCash of the open days, without the reopened days 13, 14 and 15/12, adds up to 13,373.59',DB,[(564,592,648,838)]),
('048','ui','1_before','n1','before closing 16/11: 23,896.00',UI,[(1350,396,1908,470)]),
('048','ui','2_after','c048_dash_after','after closing 16/11 (deposit 860, left 50): 22,986.00, 910.00 less (question)',UI,[(1350,396,1908,470)]),
('049','ui','1_1711','d1711_6_dashboard','after 17/11 (system 825.25): 22,160.75',UI,[(1350,396,1908,470)]),
('049','ui','2_1811','d1811_6_dashboard','after 18/11 (system 300, deposit 260, left 50): 21,860.75, 300.00 less (question)',UI,[(1350,396,1908,470)]),
('053','ui','1_left','c011_backarrow','left from Cash Deposit with the back arrow. Check: Dashboard is shown',UI,[(28,80,650,130)]),
('053','db','C7','C7','C7: IsClosed 0, amounts 0, no counted or log rows (5 drawer rows come from TC-CD-062)',DB,[(10,611,1324,630)]),
('061','ui','1_panel','c061_panel','five reasons, none selected',UI,[(30,146,440,432)]),
('061','ui','2_message','c061_noreason','Open drawer without a reason. Check: Please select a reason.',UI,[(8,896,1648,960)]),
('062','ui','1_reason','c062_r1_filled','first reason with a note',UI,[(30,146,440,550)]),
('062','db','D17','D17','D17: five log rows with the right reason and note',DB,[(10,611,1152,706)]),
('062','db','D15','D15','D15: user M98 and day TO_11000027 on each row',DB,[(10,611,1278,706)]),
('067','ui','1_zreport','c043_z5','Z-Report of 16/11 after Close Day',UI,[(1330,232,1632,408)]),
('067','db','C6','C6','C6: close row for 16/11 with IsClosed 1, user, time and the same amounts',DB,[(10,611,1228,630)]),
('072','ui','1_decimals','d1711_2_counted','two decimals on every Counted and Variance (2967.03, 249.00, -0.25)',UI,[(780,250,1260,472)]),
('072','db','D21','D21_c','D21: the amounts equal the database (171 rows, the only difference is 19/11, another bug)',DB,[(10,611,490,650)]),
('083','ui','1_left30','d2611_3_deposit','26/11 closed with Left in Drawer 30 while 23/12 is open',UI,[(28,288,1256,452)]),
('083','db','D18','D18_b','D18: opening balance of today (TO_11000059) is still 500',DB,[(10,915,1210,934)]),
('105','ui','1_search','c105_search','search Role User. Check: only 17/11 is listed',UI,[(28,196,1776,360)]),
('105','ui','2_filter','c105_filtered','filter 01/12 to 22/12. Check: only days in the range, oldest first',UI,[(28,296,1910,1010)]),
('105','ui','3_reset','c105_reset','Reset. Check: all days are back',UI,[]),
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
    name=f'{cid}_{kind}_'+('run2312b_' if kind=='ui' else 'run2312b_')+suf
    o.save(f'{D}/{name}.png'); shutil.copy(p,f'{D}/raw/{name}_raw.png'); n+=1
print(n,'images')
# contact sheets to check every box by eye
import glob
fs=sorted(glob.glob(f'{D}/TC-CD-*_run2312b_*.png'))
for k in range(0,len(fs),16):
    sh=Image.new('RGB',(1960,1160),'white')
    for i,f in enumerate(fs[k:k+16]):
        t=Image.open(f); t.thumbnail((486,286)); sh.paste(t,((i%4)*490,(i//4)*290))
    sh.save(f'{SP}/sheet_{k//16}.png')
