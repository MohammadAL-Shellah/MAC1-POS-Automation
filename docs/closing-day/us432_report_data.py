# Text and values of the US-432 test report. Case results are not here, they are read from DevOps.
RUNS=[92,93,94,95,96,97,98]
LOCAL={'TC-CD-123':('Passed',0)}
INC_WHY='rule missing or partly checked'
BLOCK_WHY='cable, 2nd terminal, setting'
NOTRUN_WHY='needs the next working day'
VERDICT='Not ready for release'
SUMMARY=['<b>The basic close works.</b> Sign-in, vouchers, counting, deposit, Z-Report, reopen, settings and the reminder work, and the day total stays right even after 13 closes of the same day.',
'<b>Cash can be wrong in four places:</b> a refund on a closed day, a cash difference that comes back after a reopen, returns taken from the wrong day, and the printed End Of Day report.',
'<b>Open Day after Close Day works for the money:</b> 50.00 left in the drawer became an opening balance of 550.00, and kept Work Orders moved to the new day. They have no label there.',
'<b>Two permissions are not respected:</b> Open Cash Drawer in Close Day and Edit Start Balance in Open Day.',
'Cases marked "Needs decision" wait for a business answer, or could only be partly checked because a date can be opened once (075, 076, 077, 080).']
ENV=[['Build','MAC1 1.2.610 (950), Portal 2026.12.23.1'],['Company and branch','QA - Company, Alshellah'],['Date','23/12/2026 and 24/12/2026 (after midnight)'],
['How','Every step on the real MAC1 screen, then checked with SQL queries in SSMS (read only) and in the Portal'],
['Users','m98 (full rights), Role (Branch Manager, permissions changed for the test), usernot (wrong password)']]
RUNROWS=[['92','23/12',3,'Access'],['93','23/12',33,'Closing the old open days: counting, deposit, Z-Report, Dashboard'],['94','23/12',13,'Holding vouchers: Keep, Complete, Void, stock, End of Day report'],['95','23/12',9,'Closed day, reopen, blocked operations'],['96','23/12',12,'The same day closed and reopened again and again'],['97','23/12',36,'Settings, access card, permissions, reminder, Portal, print'],['98','24/12',16,'Next working day: Open Day, kept vouchers, opening balance']]
SETTINGS=[['Allow Keep Pending Vouchers','No','No','Yes','No hides Keep. Yes shows it. Yes with AC asks for a user code; wrong codes are refused','Passed'],
['Allow Open &amp; Close Working Day (reopen)','No','No','Allowed before end time','Not Allowed: refused. Allowed: asks, then reopens. Access Card: asks for a code. After the end time: refused','Passed'],
['Hide Net Cash','No','No','No','Yes hides System amount, copy icon and variance. A message still tells that the count is too low','Passed'],
['Remind Staff to Close the Day','Not stated','No','Yes','Off: no message. On: message over any screen, with Close Day and Ok','Passed'],
['Reminder time (minutes)','Not stated','30','5','30 gave 17:27 for the end time 17:57; 5 gave 17:25 for 17:30','Passed'],
['Working Day End Time','23:59','23:59','23:59','Used by the reminder and by the reopen limit','Passed'],
['Must Close Day Before Opening','No','No','No','Yes: only Close Day and Cancel are offered. No: Continue without closing is offered too','Passed'],
['Display Lift Cash Balance','No','No','Yes','No hides Lift in drawer, but the cash left is still added to the start balance','Inconclusive'],
['Display Start Balance Value','No','No','Yes','No shows 0.00 and the user types the amount. Yes shows cash left + default amount','Inconclusive'],
['Default Start Cash Balance','0','0','500','Added to the cash left in the drawer: 50 + 500 = 550','Passed'],
['Hide Numpad','No','Missing','Missing','The numpad is shown. The setting does not exist in this build','Blocked']]
LEVELS=[['MAC1, Operational Setting','At once, for the current branch only','Database value read before and after each change'],['Portal, Branch Level','After Sync on MAC1','Keep and Hide Net Cash changed, then restored']]
SETNOTE='<b>Differences from the story:</b> the reopen setting has 3 values, the story lists 4. AllowUseLeftCashBalance, HideNumpadfromClosingDay and ClosingReminderTime are in the story but not in this build. The company value of Keep is Yes with AC; the branch value Yes wins over it.'
CLOSES=[['1','15:35','Cash 1,180.00','1,680.00','1,680.00','0.00','100.00','1,580.00'],['2','15:48','Cash 260.00','360.00','365.00','+5.00','60.00','305.00'],['3','15:53','Refund 50.00','5.00','10.00','+5.00','0.00','10.00'],['4','15:55','Nothing','-5.00','0.00','+5.00','0.00','0.00'],['5','16:00','Cash 40.00, Hala 50.00','35.00','32.00','-3.00','20.00','12.00'],['6','16:02','Nothing','23.00','20.00','-3.00','20.00','0.00'],['7','16:30','Refund 40.00, cash 50.00','33.00','33.00','0.00','0.00','33.00'],['8','16:35','Nothing','0.00','0.00','0.00','0.00','0.00'],['9','16:36','Nothing, closed by user Role','0.00','0.00','0.00','0.00','0.00'],['10','17:18','Cash 50.00, Hide Net Cash on','50.00','45.00','-5.00','0.00','45.00'],['11','17:30','Nothing','5.00','5.00','0.00','0.00','5.00'],['12','17:58','Cash 100.00','100.00','100.00','0.00','0.00','100.00'],['13','00:13 (24/12)','Nothing new, 5 Work Orders kept','100.00','100.00','0.00','50.00','50.00']]
RECON=[['Cash of the day','500.00 + 1,780.00 cash sales - 90.00 refunds = 2,190.00','2,190.00','Yes'],['Deposit of the day','Sum of the 13 deposits 2,140.00 + 50.00 left in the drawer = 2,190.00','2,140.00 and 50.00','Yes'],['Sales','10 invoices 1,929.99 - 90.00 returned = 1,839.99','1,839.99','Yes'],['Log','One row per open, close and reopen, with user and time','Complete','Yes']]
CLOSENOTE='<b>Problem in closes 3, 4, 6 and 11:</b> after a close with a difference, the next close expects money that is not in the drawer. At close 3 the drawer had 10.00 and the system expected 5.00. At close 11 the 5.00 missing from close 10 was expected again.'
COMPARE_WHEN='Working day 23/12 after the close at 17:58.'
COMPARE=[['Expected cash','2,090.00','2,090.00','2,090.00','<b>7,410.00</b>'],['Counted cash','2,090.00','2,090.00','2,090.00','2,090.00'],['Difference','0.00','0.00','0.00','<b>-5,320.00</b>'],['Refunds','90.00','90.00','90.00','90.00'],['Other payment methods','149.99','149.99','149.99','149.99']]
OTHER=[['Dashboard','Sales, invoices, Work Orders and Executive Summary do not change by closing','Passed'],['Dashboard, Expected Cash','Stays at the full cash after the close, not at the cash left in the drawer','Inconclusive'],['Portal, Working Day','User, date and amounts of 22/12 are the same as on MAC1','Passed'],['Vehicle History','The completed Work Order is listed, the voided one is not','Passed'],['Stock','A voided Work Order moves nothing. A package with quantity 2 moves the parts of one package only','Failed'],['Daily Sales Report','An invoice completed at Close Day of 21/12 is shown on 23/12','Inconclusive'],['End of Day report','Counts invoices by date, not by working day (see Bug 3086, Resolved)','Failed']]
DEFECTS=[['<b>A refund can be made while the day is closed,</b> and it belongs to no working day','50.00 cash refunded at 15:50, day closed at 15:48','050, 089'],
['<b>The printed End Of Day report shows a false cash shortage.</b> Same kind of error as Bug 3086, which is Resolved','Screen 0.00, printed -5,320.00','046, 096'],
['<b>Returns of another working day with the same date</b> are deducted from the day being closed','19/11: cash 25.10 instead of 150.00','008, 032, 043'],
['<b>After a close with a difference and a reopen,</b> the system expects cash that is not in the drawer','Drawer 20.00, system 23.00','110, 111'],
['<b>A voucher kept for the next day</b> has no label on the new day. If a later day is already open, it stays on the closed day until the next Open Day','WO 371 kept on 20/12, moved on 24/12','021, 022, 024, 085, 092'],
['<b>A user without the Open Cash Drawer permission</b> can open the drawer in Close Day','Two log rows while the permission was Deny','063, 102'],
['<b>A user without the Edit Start Balance permission</b> can change the start balance (Bug 1408 is back)','500.00 changed to 5,001.00, not saved','078'],
['<b>Previous day not closed:</b> a user without permission sees the same options as an authorised user, and Continue asks no access card','Text of the story never shown','082'],
['<b>No message after login</b> on a new day while the previous day is open','It comes only after Open Day is clicked','051'],
['<b>A service package with quantity above 1</b> takes the parts of one package from stock','WO 550: 2 sold, parts of 1 moved','094'],
['<b>Complete is missing</b> when several vouchers are selected (Bug 1283 is back)','Only Keep and Void are shown','019'],
['<b>A counted value is accepted for a method with no sales</b> (Bug 1194 is back)','Tabby 25.00 counted, system 0.00','029'],
['<b>Returning a service adds 1 to its stock.</b> Found on the way, outside this story','17 such rows in the branch store','Stock check']]
OLDBUGS=[['2471 Decimals in Counted','Closed','Works'],['2472 Keep setting does nothing','Resolved','Works: No, Yes and Yes with AC checked'],['2473 Keep applied before Close Day','Resolved','Works: Keep and Void are saved only at Close Day'],['2474 Messages for Keep, Complete, Void','Closed','Works']]
QUESTIONS=[['Previous day not closed: which text and buttons are right, and must Continue ask an access card?','Same text for everyone, no access card, back to the Dashboard after closing','079, 080, 081'],
['With Display Lift Cash Balance off, is the cash left still added to the start balance?','Yes, it is added but not shown','076'],
['Where is a cancelled Open Day recorded, and which screens are allowed then?','No record found. Reports open, Workorder is blocked','084'],
['What should Expected Cash show after the close: the cash left in the drawer, or the full cash?','Full cash until the day is reopened','048, 049, 093, 118'],
['Which operations must be blocked when no day is open, and with which text?','Work Orders are blocked. Purchase, stock and deposit screens open','087, 088, 090'],
['Should Complete wait for Close Day, like Keep and Void?','The Work Order is paid at once','070'],
['Must the earlier close be marked as cancelled after a reopen?','No mark, both closes stay in the log','056, 069'],
['Should sales reports use the working day or the invoice date?','Invoice date','097'],
['Can an earlier closed day be reopened, or only today?','Only today','122'],
['May Cash to Deposit be 0.00?','Accepted','041'],
['Which limits apply to a counted value?','Minus refused, third decimal cut, 99,999,999,999 accepted','028'],
['Must the counted notes and coins be saved?','Used for the total, not saved','026'],
['Is hiding Close Day enough for a user without permission?','Hidden in the menu, and another text than in the story','002'],
['Is the access card code meant to be a user PIN saved as readable text?','Readable in the database','023, 059'],
['With Hide Net Cash on, may the amounts be guessed from other fields?','Electronic methods are prefilled and a message says the count is too low','031']]
def NEXTDAY(table,chips,fig):
    return ('<p class="s">Day 23/12 was still open after midnight. It was closed at 00:13 with 50.00 left in the drawer and the five pending Work Orders kept. 24/12 was opened at 00:19.</p>'
    +table(['Case','What was checked','What we saw','Result'],chips([
    ['051','Login on the new day','No message after login. It comes after Open Day is clicked','Failed'],
    ['079','Close the previous day from the message','23/12 closed, 24/12 opened. The text differs from the story and Open Day must be clicked again','Inconclusive'],
    ['080','Continue without closing','Start balance screen opens without an access card. Not confirmed','Inconclusive'],
    ['081','Must Close Day = Yes','Only Close Day and Cancel','Passed'],
    ['082','User without Close Working Day','Close Day is refused, but the message and options are not the ones of the story','Failed'],
    ['078','User without Edit Start Balance','The value can be changed','Failed'],
    ['052, 074','Left in Drawer 50.00','Lift 50.00, start balance 550.00, saved as 550.00','Passed'],
    ['068','Log of Open Day','One row with user, time and 550.00','Passed'],
    ['075','Nothing left in the drawer','Lift 0.00, start balance 500.00. Not confirmed','Inconclusive'],
    ['076, 077','Display settings off','Lift is hidden; start balance 0.00 and typed by the user. Not confirmed','Inconclusive'],
    ['084','Cancel on the start balance screen','No day is created, Workorder blocked, Reports open. No record of the cancel','Inconclusive'],
    ['022, 085','Kept Work Orders','All moved to the new day and are Pending. No label','Failed'],
    ['024','Kept Work Order paid on the new day','Invoice, cash and sales are on 24/12. No label','Failed']]),'t')
    +'<h2>Dashboard before and after paying the kept Work Order (50.00)</h2>'
    +table(['Value','Before','After','Expected change','Match'],[['Daily Sales (Incl. VAT)','0.00','50.00','+50.00','Yes'],['Daily Net Sales','0.00','43.48','+43.48','Yes'],['Output VAT','0.00','6.52','+6.52','Yes'],['Expected Cash Balance','550.00','600.00','+50.00','Yes'],['Pending / Completed','8 / 0','7 / 1','-1 / +1','Yes'],['Inventory Value','691,869.76','691,869.76','0.00 (service)','Yes']],al=(1,2,3))
    +'<div class="two">'+fig("TC-CD-074_ui_run2412a_2_openday.png",(900,290,1700,545),'Open Day: 50.00 left + 500.00 default = 550.00')+fig("TC-CD-078_ui_run2412a_3_changed.png",(900,290,1700,545),'User without permission changed 500.00 to 5,001.00')+'</div>')
BLOCKED=[['005, 006, 054, 099','Offline sign-in, offline close, connection lost','A person at the PC to unplug the network cable'],['104','Two terminals of the branch at the same time','A second POS terminal'],['121','Hide Numpad = Yes','The setting is not in this build'],['012 (partly)','Pending invoice and contract number in Holding Vouchers','Test data with a pending invoice and a contract']]
RISKS=['A user without permission can type another start balance on the Open Day screen. Saving it was not tested; if it is accepted, the difference shows only at the close.','Cash refunded on a closed day is not tied to any working day, so the closing of that day can be wrong without a warning.','A false shortage on the printed report can lead to wrong conclusions about a cashier.','Closing without a connection is untested.']
NEXT=['Review the drafts and save the bugs you accept.','Answer the questions of sections 6 and 7, so the "Needs decision" cases get a final result.','Retest the fixed bugs, run the blocked cases, and finish 075, 076, 077 and 080 on other new days.']
DATA=['All working days of Alshellah up to 23/12 are closed. 24/12 (TO_11000060) is open with 600.00 expected cash.','Pending on 24/12: Work Orders 562 to 566 as requested, 558 (QA vehicle) and 371 (not made by QA).','Work Orders of others, used with approval: 371 kept, 377 completed, 373 and 547 voided.','Settings and permissions were changed and restored. Must Close Day is now saved as No for the branch; before it was empty, which also means No.']
EVID=[['DevOps','Test Runs 92 to 98, plan 1882, suite 2398, with screenshots on the executed cases'],['Database queries','QA-Database-Reference/Database-Queries/US-432-Closing-Day.sql'],['Screenshots','QA-Database-Reference/Screenshots/US-432-Closing-Day (originals in raw)'],['Drafts and questions','QA dashboard, 07/12 to 24/12']]

# Entry IDs on the QA dashboard (e-2026 + ref), same order as DEFECTS and QUESTIONS.
DEFECT_REF=['1223-015','1223-046','1223-004','1223-018','1223-013','1223-041','1224-002','1224-003','1224-001','1223-010','1223-011','1223-005','1223-047']
QUESTION_REF=['1224-004','1224-008','1224-006','1223-006, 1223-016','1207-008, 1222-083','1223-012','1222-077, 1223-042','1223-045','1223-021','1207-007','1207-016','1222-078','1223-003','1223-044','1223-043']
QUESTIONS2=[['Must Close Day = Yes: is a full block right? The story also lists Continue with an access card','Only Close Day and Cancel are offered','1224-005'],
['After a reopen, should Counted Payment show the whole day or only what came after the last close?','Cash shows only the new part, Hala shows the whole day again','1223-019'],
['Which opening balance should the second close save in the working day log?','500.00 is saved (first opening), the reopen row has 100.00','1223-017'],
['An old day reopened: which values should its second close show?','07/12 and 13/12 show system cash 0.00, the Z-Report shows the full amounts','1223-007'],
['Should a cash refund above the cash in the drawer be refused?','40.00 was refunded with 20.00 in the drawer; Expected Cash became -17.00','1223-020'],
['Is the new Close Day design approved?','No number of vouchers per method, green Match instead of black, new text under Left in Drawer','1222-085'],
['Variance sign: the story says net cash minus counted. Is counted minus system right?','Counted minus system: short is minus and red, over is plus and green','1207-006'],
['Which payment method name is right?','STC Pay in Close Day, stc Qitaf in the setup table and on the Dashboard','1223-008'],
['Bug 1208 removed some settings: which ones still apply?','The settings of section 2 are in the build, except Hide Numpad','1207-002'],
['Is Left in Drawer always allowed? The story controls it with AllowUseLeftCashBalance','Always allowed in the test, the setting does not exist','1207-011'],
['Is the reopen option "Allowed before the end of working time" dropped?','Three values only. Allowed already stops at the end time','1207-013'],
['Are EODClosingType, the discrepancy settings and AutoCloseDay part of this story?','They exist in the database, are not in the story, and were not tested','1207-012'],
['Which permission opens Close Day, and which one controls Void?','Close Working Day opens it. The two permissions named in the story do not exist','1207-010'],
['Are Return and Transfer Vouchers out of scope in Holding Vouchers?','Not implemented (Development note), not tested','1207-009'],
['Can two working days of one branch have the same number?','TO_11000030 is used twice on 19/11','1207-014']]

# Version 2: expected and actual per defect, stages, pictures, chart and release list.
DEFECTS2=[['A refund can be made while the day is closed','Refused until a day is open','50.00 refunded at 15:50 (closed 15:48), saved with no working day','050, 089'],
['Printed End Of Day report shows a false cash shortage (like Bug 3086, Resolved)','Expected cash 2,090.00, difference 0.00','Expected cash 7,410.00, difference -5,320.00','046, 096'],
['Returns of another working day with the same date are deducted','System cash 150.00 for the first day of 19/11','25.10','008, 032, 043'],
['After a close with a difference and a reopen, system cash is wrong','20.00, the cash left in the drawer (rule to be confirmed)','23.00, so the same 3.00 is short again','110, 111'],
['A voucher kept for the next day has no label','A label on the next working day','No label. WO 371, kept on 20/12, moved only on 24/12','021, 022, 024, 085, 092'],
['Drawer opens without the Open Cash Drawer permission','Drawer stays closed, no log row','No refusal, two log rows','063, 102'],
['Start balance can be changed without the Edit Start Balance permission (Bug 1408 is back)','The value cannot be changed','500.00 changed to 5,001.00, not saved','078'],
['Previous day not closed: no access card for a user without permission','"Contact your Administrator", and Continue asks an access card','Same options as an authorised user, no access card','082'],
['No message at login while the previous day is open','Message right after login','Only after Open Day is clicked','051'],
['Service package with quantity above 1 moves too little stock','Parts of 2 packages for WO 550 (rule to be confirmed)','Parts of 1 package','094'],
['Complete is missing for several vouchers (Bug 1283 is back)','Keep, Complete and Void','Only Keep and Void','019'],
['A counted value is accepted for a method with no sales (Bug 1194 is back)','The method cannot be counted','Tabby 25.00 accepted, system 0.00','029'],
['Returning a service adds stock (outside this story)','No stock row, like the sale of a service','+1 for each returned service','Stock check']]
STAGES=[['Open Day',[7,8,9]],['Sales and returns',[10,13]],['Holding Vouchers',[5,11]],['Counted Payment',[3,6,12]],['Cash Deposit',[]],['Close and print',[2]],['Day closed',[1]],['Reopen',[4]]]
REPEATED=['3','4','6']
CHARTNOTE='At close 11 the difference is 0.00, but the 5.00 missing from close 10 was in the system amount again.'
GATE=[['Review the 13 drafts and save the accepted bugs','Section 4'],['Choose the bugs that must be fixed first','Product decision'],['Fix and retest these bugs','A new build'],['Answer the 15 questions of section 6','They decide open cases'],['Answer the 15 questions of section 7','They confirm scope and design'],['Finish cases 075, 076, 077 and 080','Other new days, one opening per date'],['Run the offline cases 005, 006, 054, 099','Someone to unplug the network cable'],['Run case 104','A second POS terminal'],['Decide on Hide Numpad (121)','The setting is not in this build']]
