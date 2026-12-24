# US-432 run 6 (2026-12-23, settings, access card, permissions, reminder, Portal, reports). Caption band above the untouched capture + box on the checked field.
# Boxes of UI captures are given in preview sheet pixels (3 x 3 grid of 640 x 350) and converted; database rows by row number.
import shutil,os,json,glob
from PIL import Image,ImageDraw,ImageFont
SP=os.path.join(os.environ['TEMP'],'mac1-shots'); D='C:/Users/m.alshellah/MAC1-POS-Automation/QA-Database-Reference/Screenshots/US-432-Closing-Day'
PO='C:/Users/m.alshellah/AppData/Local/Temp/claude/69ad5ad35d59726c/3acab800-0261-4011-88d7-77aa2774e4f8/scratchpad'
F=lambda s,b='':ImageFont.truetype(f'C:/Windows/Fonts/segoeui{b}.ttf',s)
UI='23/12/2026 | Build 1.2.610 (950) | QA - Company, branch Alshellah | user m98'; RO=UI.replace('user m98','user Role (Branch Manager)')
DB='23/12/2026 | Build 1.2.610 (950) | QA database, ReadUser (read only) | US-432-Closing-Day.sql'
PT='23/12/2026 | Portal 2026.12.23.1 | QA - Company, branch Alshellah'; PR='23/12/2026 | Build 1.2.610 (950) | printed with Microsoft Print to PDF | branch Alshellah'
def U(a,b,c,e):
    k,r=a//648,b//380; return (int((a-2-k*648)*3.025),int((b-22-r*380)*2.994),int((c-2-k*648)*3.025),int((e-22-r*380)*2.994))
def P(a,b,c,e):
    k,r=a//648,b//380; f=1580/614; return (int((a-2-k*648)*f),int((b-22-r*380)*f),int((c-2-k*648)*f),int((e-22-r*380)*f))
R=lambda a,b=None,x=884:(10,611+19*(a-1),x,630+19*((b or a)-1))
REG=(1350,325,1908,430); EXP=(1350,396,1908,430)
A=[
('073','ui','1_paid','r8_dash073','INV - TO_11000386, 149.99 paid with cash 50, Mada 40, Visa 40 and Tabby 19.99. Check: Credit Card 80.00, Tabby 19.99',UI,[(800,690,1130,960)]),
('073','ui','2_counted','c073_2_counted','Counted Payment. Check: one Credit Card line of 80.00 for the two card types, Tabby 19.99, cash 33.00',UI,[U(660,104,1064,206)]),
('073','db','D37','D37_c8','D37: the split payment is saved as Cash 50, Credit Card 40 + 40 and Tabby 19.99 on the working day',DB,[R(7,10,645)]),
('007','ui','1_signin','c007_1_signin','sign-in panel of Close Day with the QA user',UI,[U(8,486,146,532)]),
('007','ui','2_list','c007_2_list','after Sign In. Check: Opened Working Days opens with the open day',UI,[U(656,500,1284,522)]),
('100','ui','1_deposit','c100_1_deposit','Cash Deposit step, a voucher action is chosen but the day is not closed',UI,[U(1306,470,1714,554)]),
('100','ui','2_question','c100_2_arrow','back arrow. Check: MAC1 asks before the chosen actions are discarded',UI,[U(248,916,396,1010)]),
('100','ui','3_after','c100_3_relogin','after leaving and signing in again. Check: day still open, 2 Pending, Expected Cash 33.00',UI,[U(876,864,984,924),REG]),
('100','db','D35','D35_c8','D35: no close row for the abandoned close, the last row is the reopen of 16:03:42',DB,[R(14)]),
('100','db','D40','D40_before','D40: the two Work Orders are still New and not shifted',DB,[R(3,4,800)]),
('093','ui','1_before','c093_before_overview','Dashboard before the close. Expected Cash 33.00',UI,[EXP]),
('093','ui','2_after','c093_after_overview','after the close with deposit 33.00. Check: sales unchanged, Expected Cash 1,940.00 (question e-20261223-016)',UI,[EXP]),
('093','db','D35','D35_c9','D35: the close of 16:30:25 saved system 33, counted 33, deposit 33. The day has 1,940',DB,[R(1),R(15)]),
('093','db','D36','D36_c9','D36: closing rows per method, Cash 1940, Credit Card 80, Hala 50, Tabby 19.99',DB,[R(1,10,1200)]),
('112','ui','1_reopen','c112_1_msg','23/12 closed, Open Day clicked: reopen message',UI,[U(896,544,1044,622)]),
('112','ui','2_holding','c112_2_holding','close again with no new document. Check: There is no pending voucher',UI,[U(1530,596,1612,610)]),
('112','ui','3_counted','c112_2_counted','Check: Cash 0.00, nothing new since the last close',UI,[U(12,866,416,888)]),
('112','ui','4_zreport','c112_5_zreport','Z-Report. Check: the day totals did not change, cash 1,940.00, deposit 1,940.00',UI,[U(656,860,1084,930),U(1086,860,1190,940)]),
('112','db','D35','D35_c11','D35: the empty close of 16:35:10 has 0 / 0 / 0, the day keeps 1,940',DB,[R(1),R(17)]),
('112','db','D36','D36_c11','D36: amounts per method unchanged, no doubled rows',DB,[R(1,10,1200)]),
('119','ui','1_role','c119_0_role','signed in as user Role, 23/12 is closed',RO,[U(676,48,700,66),REG]),
('119','ui','2_list','c119_2_list','after the reopen, user Role opens Close Day',RO,[U(1306,122,1932,142)]),
('119','ui','3_zreport','c119_5_zreport','Z-Report. Check: Opened By m.alshellah, Closed By Role User',RO,[U(430,446,544,470)]),
('119','db','D35','D35_c11','D35: the reopen of 16:36:05 and the close of 16:36:46 are saved with user Role',DB,[R(18,19)]),
('090','ui','1_purchase','c090_1','all days closed: Purchase Invoice opens (question e-20261222-083)',UI,[U(1216,420,1282,434)]),
('090','ui','2_opening','c090_3','all days closed: Opening Balance List opens',UI,[U(1828,420,1930,438)]),
('090','ui','3_adjustment','c090_5','all days closed: Stock Adjustment opens',UI,[U(1162,800,1246,818)]),
('090','ui','4_deposit','c090_6_newdeposit','all days closed: New Cash Deposit opens with an active Confirm. Nothing was saved in this test',UI,[U(1778,1106,1930,1122)]),
('017','ui','1_selected','c017_1_selected','Delete / Void is Deny for the role. The Void button is shown',RO,[U(504,95,538,109)]),
('017','ui','2_refused','c017_3_after','after Yes. Check: You do not have permission to perform this action, the voucher has no action',RO,[U(1544,170,1692,235),U(1306,350,1392,362)]),
('017','ui','3_permission','p_5_saved','POS Permissions during the test. Check: Delete / Void = Deny',UI,[U(1670,527,1926,541)]),
('017','db','D42','D42_deny','D42: permission Void of page 2 (Close Day) has type 3 (Deny) for Branch Manager',DB,[R(4,x=615)]),
('037','ui','1_count','c037_1_count','Edit Net Amount is Deny. Check: cash is filled with 50.00 and there is no copy icon',RO,[U(660,866,1064,888)]),
('037','ui','2_typed','c037_3_typed','keys typed in the Counted field. Check: it stays 50.00',RO,[U(12,106,416,128)]),
('037','ui','3_keypad','c037_4_keypad','keypad used. Check: You do not have permission to perform this action',RO,[U(896,170,1044,235)]),
('037','ui','4_restored','c102_6_editback','permission restored. Check: copy icon is back and the value can be typed',RO,[U(660,486,1064,508)]),
('037','db','D42','D42_deny','D42: EditNetAmountValue of page 2 (Close Day) has type 3 (Deny)',DB,[R(2,x=615)]),
('063','ui','1_panel','c063b_1_panel','Open Cash Drawer is Deny on Open Day, Workorder and Return Invoice. Check: the panel still opens (draft e-20261223-041)',RO,[U(654,796,802,970)]),
('063','ui','2_result','c063b_3_result','after Open drawer. Check: no refusal message',RO,[U(1770,830,1836,846)]),
('063','db','D41','D41_deny3','D41: user Role opened the drawer at 17:00:52 and 16:46:36 while the permission was Deny',DB,[R(1,2,1005)]),
('063','db','D42','D42_deny3','D42: OpenCashDrawer has type 3 (Deny) on every page that has it',DB,[R(1,4,615)]),
('063','db','D45','D45','D45: the permission exists for pages 1, 3 and 5 only, not for page 2 (Close Day)',DB,[R(3,5,265)]),
('102','ui','1_deny','c102_1_deny','POS Permissions: Close Working Day = Deny for Branch Manager',UI,[U(1022,511,1280,525)]),
('102','ui','2_refused','c102_4b','user Role signs in. Check: Sorry, you do not have permission to close the working day',RO,[U(1302,1082,1934,1102)]),
('102','ui','3_restored','c102_5_restored','after the test. Check: all permissions of Close Day are back',UI,[U(110,130,634,162)]),
('102','ui','4_drawer','c063b_1_panel','failed part: Open Cash Drawer is Deny but the drawer panel opens (draft e-20261223-041)',RO,[U(654,796,802,970)]),
('102','db','D41','D41_deny3','D41: drawer rows of user Role written while the permission was Deny',DB,[R(1,2,1005)]),
('020','ui','1_setting','opA_set','Operational Setting: Allow Keep Pending Vouchers = No',UI,[(28,805,420,950)]),
('020','ui','2_selected','c020_2_sel','voucher selected. Check: only Complete and Void, no Keep for next day',UI,[U(1750,94,1836,110)]),
('020','ui','3_menu','c020_3_menu','the menu of the voucher. Check: only Complete and Void',UI,[U(10,446,120,484)]),
('020','db','C3','C3_opA','C3: AllowKeepPendingVouchersInEOD = 0 (No) for Alshellah',DB,[R(2,x=770)]),
('023','ui','1_question','c023_2_ask','Keep setting = Yes with AC, Keep clicked: first the Carry to Next Day question',UI,[U(1526,534,1710,630)]),
('023','ui','2_empty','c023_6_result','Access Card Verification with an empty code. Check: Invalid PIN code',UI,[U(246,906,398,1020)]),
('023','ui','3_short','c023_7_result','3 digits. Check: Invalid PIN code',UI,[U(894,906,1046,1020)]),
('023','ui','4_kept','c023_9_kept','a valid user code was typed. Check: the voucher is Kept, nothing is saved before the close',UI,[U(1306,852,1836,908)]),
('031','ui','1_count','c031_1_count','Hide Net Cash = Yes. Check: System amount, copy icon and Variance are hidden',UI,[U(12,92,416,204)]),
('031','ui','2_typed','c031_2_counted','45 typed while the drawer has 50.00. Check: no variance shown',UI,[U(660,106,1064,128)]),
('031','ui','3_deposit','c031_3_deposit','next step. The toast still says that the count is lower (question e-20261223-043)',UI,[U(1306,95,1714,172),U(1306,322,1838,342)]),
('044','ui','1_panel','c044_1_panel','lock panel with Hide Net Cash = Yes. Check: no variance line',UI,[U(8,444,150,530)]),
('044','ui','2_zreport','c044_2_zreport','Z-Report. Check: System is ***, no Over / Short and no Cash Variance',UI,[U(656,562,1084,694),U(1086,482,1190,538)]),
('044','db','D48','D48_c13','D48: the close of 17:18:04 saved system 50, counted 45, deposit 45',DB,[R(2,x=745)]),
('058','ui','1_refused','c058_2_result','Allow Open & Close Working Day = Not Allowed. Check: Re-opening the day is not allowed',UI,[U(896,932,1044,994)]),
('058','db','D48','D48_c13','D48: closed 17:18:04, next row 17:19:53 is the reopen of TC-CD-059. The refused try left no row',DB,[R(1,2,745)]),
('059','ui','1_message','c059_1_msg','setting Allowed By Access Card, Open Day clicked: reopen question',UI,[U(248,164,396,242)]),
('059','ui','2_code','c059_2_ask','after Ok. Check: Access Card Verification',UI,[U(894,150,1046,256)]),
('059','ui','3_wrong','c059_3_wrong','wrong code. Check: Invalid PIN code, the day stays closed',UI,[U(1542,146,1694,260)]),
('059','ui','4_reopened','c059_4_reopened','valid user code. Check: the day is open again',UI,[U(448,484,632,562)]),
('059','db','D48','D48_c13','D48: one reopen row at 17:19:53 with the user, only for the valid code',DB,[R(1,x=745)]),
('066','ui','1_setting','c066_0_endtime','End Time 17:27 before saving. The reminder was switched Off in the same save (see C3)',UI,[U(660,818,1274,832)]),
('066','ui','2_none','c066_2_none','17:23, inside the 5 minutes before the end time. Check: no reminder',UI,[U(782,810,806,824)]),
('066','db','C3','C3_opD','C3: EODStaffReminder 0, EODReminderTime 5, WorkingDayEndTime 17:27 for Alshellah',DB,[R(12,13,770),R(16,x=770)]),
('101','ui','1_popup','c101_2_popup','reminder On, End Time 17:30, 5 minutes. Check: the popup comes over the Workorder screen at 17:25:02',UI,[U(1544,160,1692,246)]),
('101','ui','2_closeday','c101_4_closeday','second reminder (17:34, shown 17:29:03), Close Day clicked. Check: the sign-in opens over the Workorder',UI,[U(654,416,798,520)]),
('065','ui','1_popup','c101_2_popup','the reminder popup with Close Day and Ok',UI,[U(1544,160,1692,246)]),
('065','ui','2_ok','c065_1_ok','after Ok. Check: the popup is closed and the user stays on the same screen',UI,[U(1306,418,1366,434)]),
('064','ui','1_popup','c064_1_popup','End Time 17:57, 30 minutes. Check: the reminder comes at 17:27',UI,[U(248,920,396,1006),U(136,810,160,824)]),
('064','ui','2_closeday','c064_2_closeday','Close Day in the reminder. Check: the sign-in of Close Day opens',UI,[U(654,808,798,912)]),
('064','db','C3','C3_opF','C3: EODStaffReminder 1, EODReminderTime 30, WorkingDayEndTime 17:57',DB,[R(12,13,770),R(16,x=770)]),
('103','ui','1_portal_keep','@ps_AllowKeepPendingVouchersInEOD_No_dlg','Portal: Allow Keep Pending Vouchers = No for Alshellah',PT,[P(802,130,1110,156)]),
('103','ui','2_portal_hide','@ps_HideNetCash_Yes_dlg','Portal: Hide Net Cash = Yes for Alshellah',PT,[P(802,890,1110,916)]),
('103','ui','3_before_sync','c103_1_before','MAC1 before Sync. Check: the old behaviour, System amount is still shown',UI,[U(12,92,416,204)]),
('103','ui','4_sync','c103_3_sync','System & Devices > Sync',UI,[U(896,168,1044,238)]),
('103','ui','5_after_keep','c103_4_after_keep','after Sync. Check: no Keep for next day',UI,[U(1750,94,1836,110)]),
('103','ui','6_after_count','c103_5_after_count','after Sync. Check: System amount and Variance are hidden',UI,[U(12,472,416,584)]),
('103','ui','7_restored','c103_6_restored','Portal values set back and Sync. Check: the columns are back',UI,[U(660,472,1064,584)]),
('103','db','C3','C3_restored103','C3: Keep = 1 and HideNetCash = 0 for Alshellah after the test',DB,[R(2,x=770),R(14,x=770)]),
('098','ui','1_mac1','d2212_5_zreport','MAC1 Z-Report of 22/12. Cash 1,902.34, deposit 1,902.34',UI,[U(430,826,544,850),U(438,866,544,918)]),
('098','ui','2_portal_list','@p098_list','Portal Working Day list: TO_11000058 closed on 23/12/2026',PT,[P(1410,836,1906,850)]),
('098','ui','3_portal_detail','@p098_detail','Portal Working Day. Check: same close user, date and amounts as MAC1',PT,[(286,334,1564,500)]),
('097','ui','1_invoice','c097_3_380','INV - TO_11000380 of working day 21/12. Check: the report dates it 23/12, Payment Method is empty (e-20261221-012)',UI,[U(736,882,1198,896)]),
('097','ui','2_to2112','c097_5_to2112','same invoice with To Date 21/12. Check: No data available (question e-20261223-045)',UI,[U(1544,936,1692,990)]),
('097','db','D30','D30_paid','D30: the invoice belongs to working day TO_11000057 of 2026-12-21, 5,320.00 cash',DB,[R(1,x=1040)]),
('046','ui','1_zreport','c046_1_z','Z-Report on the screen. Cash 2,090.00, Cash Variance 0.00',UI,[U(1736,108,1838,160)]),
('046','ui','2_print','c046_3_hard','Share Z-Report > Hard Copy. Check: the print message comes and the report prints',UI,[U(236,522,408,642)]),
('046','ui','3_printed','@c046_pdf','printed report. Check: Expected 7,410.00, Difference -5,320.00',PR,[(222,584,870,666),(360,456,580,550)]),
('046','db','D50','D50_c046','D50: the extra 5,320.00 is INV - TO_11000380 of working day 21/12. The day itself has cash 1,680.00',DB,[R(1,2,760)]),
('095','ui','1_history','c095_3_hist','Vehicle History of 1111BBB. Check: completed WO 559 is there with 50.00, voided WO 560 is not',UI,[U(6,856,194,956),U(200,876,634,922)]),
('095','db','D51','D51_r1','D51: WO 560 Cancelled without invoice, WO 559 Submitted with INV - TO_11000389',DB,[R(2,3)]),
('004','ui','1_empty','c004_1_empty','both fields empty. Check: Username is required, Password is required',UI,[U(656,870,792,924)]),
('004','ui','2_wrong','c004_2_wrong','user usernot with a wrong password. Check: Invalid username or password, the list does not open',UI,[U(1302,1082,1934,1102)]),
('004','ui','3_cancel','c004_3_cancel','after Cancel. Check: back on the Dashboard',UI,[U(10,44,220,64)]),
('055','ui','1_no_sales','d0112_5_zreport','working day 01/12 has no invoice. Check: all sales 0.00, cash = opening balance 100.00',UI,[U(1304,482,1730,548)]),
('055','ui','2_zero_cash','c112_2_counted','a close with 0.00 cash in the drawer. Check: it is accepted',UI,[U(12,866,416,888)]),
('055','db','D54','D54_r1','D54: working day 01/12 has 0 invoices, 0 returns and is closed',DB,[R(18,x=1010)]),
('055','db','D35','D35_c11','D35: the close of 16:35:10 is saved with 0 / 0 / 0',DB,[R(17)]),
('120','ui','1_counted','c073_1_count','Counted Payment. Check: the numpad is shown',UI,[(1284,210,1624,690)]),
('120','ui','2_deposit','c100_1_deposit','Cash Deposit. Check: the numpad is shown',UI,[(1284,210,1624,630)]),
('122','ui','1_openday','r1_openday','Open Day while 23/12 is closed. Check: only the day of today is offered, no way to choose an earlier day (question e-20261223-021)',UI,[U(896,544,1044,622)]),
]
if __name__=='__main__':
    for f in glob.glob(f'{D}/TC-CD-*_run2312e_*.png'): os.remove(f)
    n=0
    for case,kind,suf,src,text,l2,boxes in A:
        cid='TC-CD-'+case; p=f'{PO}/{src[1:]}.png' if src[0]=='@' else f'{SP}/{src}.png'
        im=Image.open(p).convert('RGB'); w,h=im.size
        o=Image.new('RGB',(w,h+76),(24,40,72)); o.paste(im,(0,76)); d=ImageDraw.Draw(o)
        t1=f'{cid}: {text}'; s=20
        while F(s,'b').getlength(t1)>w-30: s-=1
        d.text((15,8),t1,font=F(s,'b'),fill='white'); d.text((15,42),l2,font=F(17 if w>1300 else 15),fill='white')
        for a,b,c,e in boxes: d.rectangle([a,b+76,c,e+76],outline=(255,0,0),width=4)
        name=f'{cid}_{kind}_run2312e_{suf}'
        o.save(f'{D}/{name}.png'); shutil.copy(p,f'{D}/raw/{name}_raw.png'); n+=1
    print(n,'images')
    fs=[f'{D}/TC-CD-{a[0]}_{a[1]}_run2312e_{a[2]}.png' for a in A]
    for k in range(0,len(fs),12):
        sh=Image.new('RGB',(1960,1180),'white')
        for i,f in enumerate(fs[k:k+12]):
            t=Image.open(f); t.thumbnail((650,290)); sh.paste(t,((i%3)*653,(i//3)*295))
        sh.save(f'{SP}/sheete_{k//12}.png')
