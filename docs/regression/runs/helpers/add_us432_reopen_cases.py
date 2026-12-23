# Adds TC-CD-106 to 122 (repeated close and reopen, story revisions 128 and 129) to the JSON and MD files. Refuses to run twice.
import json
J='docs/closing-day/US-432_Test_Cases.json'; M='docs/closing-day/US-432_Closing_Day_Test_Cases.md'
c=json.load(open(J,encoding='utf-8')); assert len(c)==105
O='Open MAC1, confirm company QA - Company and branch Alshellah on the header.'
RE='Click the Menu icon (top left), then Open Day under Quick Access, and click Ok on the reopen message.'
CL='Click the Menu icon, then Close Day; sign in with Username and Password (.env), open the day, and go through Holding Vouchers, Counted Payment and Cash Deposit to Close Day on the Lock panel.'
S='SalWorkingDay, SalWorkingDayLog (D35)'; SP=S+', SalWorkingDayPaymentCounted (D36)'
P='AllowOpenCloseWorkingDay = Yes (Alshellah).'; H='H. Reopen and close again'; MM='M. Effect of Close Day on other screens'; K='K. Story changes since 2026-12-07 (log, actions, decimals, payment methods)'
def a(n,t,g,sec,cat,db,q,pre,steps,exp): c.append(dict(id=f'TC-CD-{n}',group=g,title=t,sec=sec,cat=cat,db=db,q=q,pre=pre,steps=[O]+steps,exp=exp))
a(106,'Reopen does not ask for the opening values again',H,'6.1.4 (rev 128)','Positive',S,'',[P,"Today's day closed, with an amount in Left in Drawer."],[RE,'Read the Cash Register card on the Dashboard.','Run D35.'],'The day opens at once, no start balance screen appears. Opening Cash Balance and Opening Date and Time stay those of the first opening. The log has one new row for the reopen with user and time.')
a(107,'Close and reopen the same day several times: one working day, one log row per action',H,'6.2; AC log','Positive / Repeated',S,'',[P,'Today open.'],[CL,RE,'Repeat the close and the reopen at least five times.','Run D35.'],'There is one working day for the date. The log has one row per open, close and reopen, in the right order, each with user and date-time; no row is missing, repeated or changed.')
a(108,'Day totals stay right after several closes',H,'5; 6.1','Data integrity',SP+', payments (D37)','',[P,'A day closed at least twice, with sales between the closes.'],[CL,'Compare the Z-Report with D37: opening + cash receipts - cash refunds.','Run D35 and D36.'],'The Z-Report and the saved day show the money of the whole day once: sold, returned, cash, other methods, and the deposit = the sum of the deposits of every close. There is one counted row per payment method.')
a(109,'Second close after an exact count starts from Left in Drawer',H,'3; 6','Positive / Calculation',S,'e-20261223-007, 017',[P,'Day closed with counted = system and an amount in Left in Drawer.'],[RE,'Make one cash sale.','Open Close Day and go to Counted Payment.'],'System amount of Cash = Left in Drawer of the close before + the cash sale. Expected Cash Balance on the Dashboard shows the same amount.')
a(110,'Reopen after a close with cash over',H,'3; 6','Negative / Calculation',S,'e-20261223-018',[P,'Day closed with counted more than system (over), and an amount in Left in Drawer.'],[RE,'Read Expected Cash Balance on the Dashboard.','Open Close Day and go to Counted Payment, count the cash that is really in the drawer.','Close the day and run D35.'],'The expected cash equals the cash left in the drawer at the close before. Counting that cash gives Match; the over amount of the earlier close is not shown a second time, and an empty drawer is never negative. Rule to be confirmed by the business.')
a(111,'Reopen after a close with cash short',H,'3; 6','Negative / Calculation',S,'e-20261223-018',[P,'Day closed with counted less than system (short), and an amount in Left in Drawer.'],[RE,'Read Expected Cash Balance on the Dashboard.','Open Close Day and go to Counted Payment, count the cash that is really in the drawer.','Close the day and run D35.'],'The expected cash equals the cash left in the drawer at the close before. Counting that cash gives Match; the short amount of the earlier close is not shown a second time. Rule to be confirmed by the business.')
a(112,'Reopen and close again without any movement, after an exact count',H,'6','Boundary',SP,'',[P,'Day closed with counted = system and Left in Drawer 0.'],[RE,CL,'Run D35 and D36.'],'System amount of Cash is 0.00, the day closes with 0.00, and the saved totals of the day do not change.')
a(113,'Payment method other than cash is counted once over two closes',H,'2; 6','Data integrity',SP,'e-20261223-019',[P,'Today open.'],['Make one Hala sale and close the day.',RE,'Close the day again without a new Hala sale.','Run D36.'],'The Z-Report and D36 show the Hala amount once after both closes. If Counted Payment shows only the new amounts after a reopen or the whole day is a question.')
a(114,'Kept Work Order can be used after the reopen and is in the next close',H,'6; Holding 1.3','Integration','SalWorkOrder (D34), payments (D37)','',[P,'A pending Work Order kept (Keep for next day) in the first close of today.'],[RE,'Open Workorder, search the plate, continue and pay the Work Order in cash.','Close the day again.','Run D34 and D37.'],'The kept Work Order opens with its items, its invoice belongs to the reopened day, and the payment is in the next close.')
a(115,'Cash refund on a reopened day',H,'6; Return Invoice','Integration','SalReturn WorkingDayID (D38)','e-20261223-020',[P,'A reopened day with a cash invoice of today, 50.00 or less (cash refund limit).'],['Open Return Invoice, Full Return of the invoice, method Cash, and confirm.','Read Expected Cash Balance.','Run D38.'],'The return is saved on the reopened working day and Expected Cash Balance goes down by the refund. If a refund above the cash in the drawer must be refused is a question.')
a(116,'A negative counted amount cannot close the day',H,'4','Negative / Validation',S,'',['An open day whose system cash is negative.'],['Open Close Day and go to Counted Payment.','Click the copy icon of Cash, then Next, then Close Day.','Run D35.'],"The day is not closed ('Cash to deposit cannot be negative.') and no log row is saved.")
a(117,'Close Day when no day is open',MM,'3','Negative',S,'',['All working days of the branch closed.'],['Click the Menu icon, then Close Day.','Run D35.'],"'No opened days' appears, no sign-in and no list are shown, and nothing is saved.")
a(118,'Expected Cash Balance after the last open day is closed',MM,'5; Dashboard','Integration',S,'e-20261223-016',['Only today open, with cash; the day is then closed with an amount in Left in Drawer.'],['Close the day.','Refresh the Dashboard and read Expected Cash Balance.'],'The balance matches the cash that stays in the drawer. Rule to be confirmed by the business.')
a(119,'Reopen and second close by another user',H,'6.2','Alternative / Permission',S,'',[P,'Today closed by m98; a second user who may close the day.'],['Sign in as the second user, reopen the day and close it again.','Run D35.'],'The log shows the second user on the reopen and on the second close, and m98 on the first rows; Closed By on the Z-Report is the second user.')
a(120,'HideNumpadfromClosingDay = No (default)',K,'10.1.5 (rev 129)','Setting / Positive','GenSettingValueBranch (C3)','',['Setting not changed for Alshellah.'],['Open Close Day, go to Counted Payment and then to Cash Deposit.'],'The numpad is shown on both tabs.')
a(121,'HideNumpadfromClosingDay = Yes',K,'10.1.5 (rev 129)','Setting / Alternative','GenSettingValueBranch (C3)','',['Note the current value (C3).'],['In the Portal set HideNumpadfromClosingDay to Yes for Alshellah and refresh MAC1.','Open Close Day, go to Counted Payment and to Cash Deposit and type the amounts.','Set the value back.'],'The numpad is hidden in Close Day; amounts can still be typed with the keyboard and the day can be closed. After setting it back the numpad is shown again.')
a(122,'Reopen a closed day that is not today',H,'6.1','State',S,'e-20261223-021',[P,'Yesterday closed, today open or closed.'],['Look for a way to reopen the closed day of yesterday (Open Day, Close Day list).'],'Behaves as answered in the question: only today can be reopened, or the earlier day is reopened with the message of 6.1.4 and a log row.')
json.dump(c,open(J,'w',encoding='utf-8'),ensure_ascii=False,indent=1)
m=open(M,encoding='utf-8').read(); new=c[105:]
rows='| **Repeated close and reopen, story change of 2026-12-23 (not on DevOps yet)** | | | | | |\n'+''.join(f"| {x['id']} | | {x['title']} | {x['sec']} | {x['cat']} | {x['q']} |\n" for x in new)
i=m.index('\n## Coverage matrix'); m=m[:i].rstrip('\n')+'\n'+rows+m[i:]
cov='''## Coverage after the change of 2026-12-23 (revisions 128 and 129)

| Area | Cases | Status |
|---|---|---|
| 6.1.4 Reopen without entering the opening values again | 106 | Covered |
| 6.2 Log over several closes and reopens | 107, 119, 069 | Covered; 119 needs a second user |
| Calculation over several closes | 108 to 113 | Covered; 110 and 111 wait for the rule (e-20261223-018) |
| Kept Work Order, refund, negative count on a reopened day | 114 to 116 | Covered |
| No open day | 117, 118, 050, 087 to 090 | Covered |
| 10.1.5 HideNumpadfromClosingDay | 120, 121 | Not Tested: no such setting in the QA database on 1.2.610 (D39) |
| Reopen a day that is not today | 122 | Not Tested: waits for e-20261223-021 |

'''
i=m.index('## Cases\n'); m=m[:i]+cov+m[i:]
m=m.rstrip('\n')+'\n'
for x in new:
    m+=f"\n#### {x['id']}: {x['title']}\n\nSection {x['sec']}. Category {x['cat']}. DB check: {x['db']}."+(f" Depends on {x['q']}." if x['q'] else '')+'\n\nPreconditions: '+' '.join(x['pre'])+'\n\n| # | Action | Expected result |\n|---|---|---|\n'
    for k,s in enumerate(x['steps'],1): m+=f"| {k} | {s} | {x['exp'] if k==len(x['steps']) else ''} |\n"
open(M,'w',encoding='utf-8',newline='\n').write(m); print(len(c))
