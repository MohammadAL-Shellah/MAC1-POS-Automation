# US-432 run 3 (2026-12-23): caption band above the untouched capture + box on the checked field. Originals go to raw/.
import shutil,os,json
from PIL import Image,ImageDraw,ImageFont
SP=os.path.join(os.environ['TEMP'],'mac1-shots'); D='C:/Users/m.alshellah/MAC1-POS-Automation/QA-Database-Reference/Screenshots/US-432-Closing-Day'
ids=json.load(open('C:/Users/m.alshellah/MAC1-POS-Automation/docs/closing-day/US-432_Test_Cases_DevOps_IDs.json',encoding='utf-8-sig'))
F=lambda s,b='':ImageFont.truetype(f'C:/Windows/Fonts/segoeui{b}.ttf',s)
UI='23/12/2026 | Build 1.2.610 (950) | QA - Company, branch Alshellah | user m98'; DB='23/12/2026 | Build 1.2.610 (950) | QA database, ReadUser (read only) | US-432-Closing-Day.sql'
CASH=(24,250,1260,320); FOOT=(20,980,300,1022); LIST=(28,296,1910,360)
A=[
('012','ui','1_today','c012_today','Holding Vouchers of 23/12. Check: number, type, customer, plate, items, value, date and user of each row',UI,[(28,266,1626,406)]),
('012','db','D34','D34_wo550','D34: same plates and totals, 210.00 and 1,180.00 (WO 550 was completed after the screenshot, so it is Submitted here)',DB,[(10,611,1127,649)]),
('014','ui','1_question','c014_question','WO - TO_11000373 selected, Void clicked. Check: the question text',UI,[(690,416,1246,682)]),
('014','ui','2_after','c014_after','after Yes. Check: label Voided, the voucher stays on the list until the day is closed',UI,[(28,266,1626,336)]),
('014','db','D28','D28_6_void','D28: WO 373 is Cancelled at 15:12:03, when 22/12 was closed',DB,[(10,630,855,649)]),
('014','db','D31','D31_6_void','D31: stock movements of 23/12. Check: only INV - TO_11000380, nothing for the voided WO',DB,[(10,611,968,706)]),
('015','ui','1_question','c015_void_question','Void clicked for WO - TO_11000371. Check: the question with No and Yes',UI,[(690,416,1246,682)]),
('015','ui','2_after_no','c015_after_no','after No. Check: the voucher is still there without a label',UI,[(28,326,1626,396)]),
('015','db','D28','D28_1_afterback','D28: WO 371 is still New, IsShiftedEOD empty',DB,[(10,611,855,630)]),
('016','ui','1_question','c016_question','both vouchers of 22/12 selected, Void clicked. Check: the question text',UI,[(690,416,1246,682)]),
('016','ui','2_after','c016_after','after Yes. Check: both have the label Voided, footer 0 keep, 2 void',UI,[(28,310,1626,450),(20,980,300,1022)]),
('016','db','D28','D28_6_void','D28: WO 373 and WO 547 are Cancelled at 15:12:03, when 22/12 was closed',DB,[(10,630,855,649),(10,668,855,687)]),
('018','ui','1_question','c018_question','WO - TO_11000377 of 21/12 selected, Complete clicked. Check: the question text',UI,[(690,416,1246,682)]),
('018','ui','2_payment','c018_wo_screen','after Yes the Work Order opens for payment, total 5,320.00',UI,[(1604,830,1926,950)]),
('018','ui','3_list','c018_8_list','after payment. Check: 21/12 has no holding voucher any more, Completed 13',UI,[(28,296,1910,360)]),
('018','db','D30','D30_paid','D30: INV - TO_11000380 is Submitted on working day 2026-12-21, 5,320.00 Cash',DB,[(10,611,1040,630)]),
('019','ui','1_two_selected','c019_two_selected','two vouchers selected. Check: only Keep for next day and Void, no Complete button (bug 1283)',UI,[(28,208,1626,270)]),
('019','ui','2_single_menu','c019_row_menu','menu of one voucher. Check: here Complete is offered',UI,[(28,196,300,248)]),
('021','ui','1_question','c021_question','WO - TO_11000371 of 20/12 selected, Keep clicked. Check: the question text',UI,[(690,416,1246,682)]),
('021','ui','2_after','c021_after','after Yes. Check: label Kept, nothing is saved until the day is closed',UI,[(28,310,1626,400)]),
('021','ui','3_next_day','c092_s11000371','after closing 20/12, Vouchers List. Check: WO 371 is New without any label for the kept voucher',UI,[(28,304,1910,364)]),
('021','db','D28','D28_7_opened','D28: IsShiftedEOD 1 and ShiftedFrom are saved, but WorkingDay is still TO_11000056 (20/12, closed), 21/12 was open',DB,[(10,611,855,630)]),
('070','ui','1_keep','c022_after','Keep chosen for two vouchers. Check: Nothing is saved until you close the day',UI,[(28,208,1626,254),(8,896,1648,960)]),
('070','db','D28_complete','D28_4_paid','D28: WO 377 was Submitted at payment (15:03:58), before 21/12 was closed at 3:09 PM (question e-20261223-012)',DB,[(10,649,855,668)]),
('070','db','D28_void_before','D28_5_void1_beforeclose','D28: Void chosen for WO 373 but the day not closed yet. Check: still New',DB,[(10,630,855,649)]),
('070','db','D28_void_after','D28_6_void','D28: after Close Day of 22/12. Check: WO 373 and 547 Cancelled',DB,[(10,630,855,649),(10,668,855,687)]),
('071','ui','1_warning','c071_back2','Back clicked after Keep. Check: the warning that the action is only applied when the day is closed',UI,[(744,398,1192,674)]),
('071','ui','2_reopened','c071_reopened','day opened again after Yes. Check: no action left, 1 voucher still needs an action',UI,[(28,266,1626,336),(20,980,300,1022)]),
('071','db','D28','D28_1_afterback','D28: WO 371 keeps its status, working day and empty IsShiftedEOD',DB,[(10,611,855,630)]),
('091','ui','1_amount300','c091_14_300','300 typed for 18/11, which has 260.00 to deposit',UI,[(790,270,1146,780)]),
('091','ui','2_back_to_260','c091_15_after','after Confirm. Check: the value goes back to 260.00, no message',UI,[(970,364,1910,436)]),
('091','ui','3_submitted','c091_16_submitted','Check: deposit TO_11000009, slip QA091-2312, 260.00, Submitted',UI,[(28,276,1910,344)]),
('091','ui','4_dashboard','c091_17_dash','after the deposit. Check: Expected Cash Balance is 14,283.00, same as before',UI,[(1350,396,1908,430)]),
('091','db','D26','D26','D26: the deposit is linked to TO_11000029 (18/11) with 260, equal to its Cash to Deposit',DB,[(10,611,530,630)]),
('092','ui','1_completed','c092_s11000377','Vouchers List. Check: WO 377 (completed) is Submitted, 5,320.00',UI,[(28,304,1910,364)]),
('092','ui','2_voided','c092_s11000373','Vouchers List. Check: WO 373 (voided) is Cancelled, 900.00',UI,[(28,304,1910,364)]),
('092','ui','3_kept','c092_s11000371','Vouchers List. Check: WO 371 (kept) is New without a shifted label (draft e-20261223-013)',UI,[(28,304,1910,364)]),
('092','db','D28','D28_7_opened','D28: status of the kept, voided and completed Work Orders',DB,[(10,611,855,687)]),
('094','ui','1_cart','wo2_qty2','WO - TO_11000550 on 5282GZT. Check: Package 1 with quantity 2, 1,180.00',UI,[(1382,192,1914,296)]),
('094','ui','2_before','c094_before_dash','Dashboard before Complete. Inventory Value 692,509.76, sales 0.00',UI,[(1350,496,1908,838)]),
('094','ui','3_after','c094_after_dash','Dashboard after Complete. Check: Net 1,026.09, Gross Profit -105.91, VAT 153.91',UI,[(1350,396,1908,430),(1350,496,1908,838)]),
('094','db','D31','D31_wo550','D31: INV - TO_11000381 moves 1, 4, 4 and 6 out once = the parts of ONE package, 2 were sold (draft e-20261223-010)',DB,[(10,706,974,782)]),
('094','db','D33','D33_2','D33: part quantities of WO 550 (2 packages) and WO 377 (8 packages) are those of one package',DB,[(10,706,833,896)]),
('096','ui','1_3011','c096_p08','30/11. Check: Expected Cash 197.75, the database has 697.75',UI,[(504,446,1422,520),(632,651,1144,710)]),
('096','ui','2_0112','c096_p09','01/12. Check: Expected Cash 600.00, the database has 100.00',UI,[(504,446,1422,520),(632,651,1144,710)]),
('096','ui','3_open_day','c096_p26','23/12 was open. Check: shown as Submitted with a Closing At and Closed By',UI,[(504,446,1422,520)]),
('096','db','D23','D23','D23: system cash 697.75 on 30/11 and 100.00 on 01/12',DB,[(10,744,976,782)]),
('096','db','D25','D25','D25: INV - TO_11000174 is dated 01/12 but belongs to working day 30/11, the report counts it by date',DB,[(10,611,772,630)]),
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
    name=f'{cid}_{kind}_'+('run2312c_' if kind=='ui' else 'run2312c_')+suf
    o.save(f'{D}/{name}.png'); shutil.copy(p,f'{D}/raw/{name}_raw.png'); n+=1
print(n,'images')
# contact sheets to check every box by eye
import glob
fs=sorted(glob.glob(f'{D}/TC-CD-*_run2312c_*.png'))
for k in range(0,len(fs),16):
    sh=Image.new('RGB',(1960,1160),'white')
    for i,f in enumerate(fs[k:k+16]):
        t=Image.open(f); t.thumbnail((486,286)); sh.paste(t,((i%4)*490,(i//4)*290))
    sh.save(f'{SP}/sheetc_{k//16}.png')
