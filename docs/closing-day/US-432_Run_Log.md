# US-432 Closing Day: execution log (2026-12-23, build 1.2.610, QA - Company, branch Alshellah, user m98)

Working log to continue without repeating steps. Raw shots: `%TEMP%\mac1-shots`. Helper: `docs/regression/runs/helpers/closeday.ps1`.

## Days closed (cannot be repeated)

| Day | System cash | Counted | Left | Deposit | Expected Cash Balance after | Notes |
|---|---|---|---|---|---|---|
| 2026-11-16 TO_11000027 | 910.00 | 910.00 | 50.00 | 860.00 | 23,896.00 to 22,986.00 (-910) | Note saved, D18, D19, C6 match |
| 2026-11-17 TO_11000028 | 825.25 | 825.00 (denominations) | 0.00 | 825.00 | 22,160.75 (-825.25) | Variance -0.25 on Z-Report |
| 2026-11-18 TO_11000029 | 300.00 | 310.00 | 50.00 | 260.00 | 21,860.75 (-300.00) | Over 10.00 |
| 2026-11-19 11:11 TO_11000030 | 25.10 (DB 150.00) | 25.10 | 0.00 | 25.10 | 21,710.75 (-150.00) | BUG e-20261223-004: returns 124.90 of the 11:27 day deducted. Closed 2026-12-27, not a bug (user): two days on one date was an old, solved problem |
| 2026-11-19 11:27 TO_11000030 | 1,057.59 | 1,057.59 | 0.00 | 1,057.59 | 20,653.16 | |
| 2026-11-21 TO_11000032 | 200.00 | 200.00 | 0.00 | 200.00 | 20,453.16 | |
| 2026-11-22 TO_11000033 | 730.00 | 730.00 | 0.00 | 730.00 | 19,723.16 | |
| 2026-11-25 TO_11000036 | 248.05 | 248.05 | 248.05 | 0.00 | 19,475.11 | Left equal to total is accepted |
| 2026-11-26 TO_11000037 | 3,248.32 | 3,248.32 | 30.00 | 3,218.32 | 16,226.79 | TC-CD-083: today's opening stays 500 |
| 2026-11-27 TO_11000038 | 514.00 | 514.00 | 0.00 | 514.00 | 15,712.79 | Left 600 refused: 'Cash to deposit cannot be negative.' |
| 2026-11-28 TO_11000039 | 100.00 | 0.00 | 0.00 | 0.00 | 15,612.79 | No documents, counted 0, short 100.00 |
| 2026-11-29 TO_11000040 | 1,259.99 | 1,259.99 | 0.00 | 1,259.99 | 14,352.80 | |
| 2026-12-01 TO_11000042 | 100.00 | 100.00 | 0.00 | 100.00 | 14,252.80 | |
| 2026-12-02 TO_11000043 | 439.20 | 439.20 | 0.00 | 439.20 | 13,813.59 | |
| 2026-12-03 TO_11000044 | 440.00 | 440.00 | 0.00 | 440.00 | 13,373.59 | |
| 2026-12-07 TO_11000046 (reopened day) | 0.00 on screen, 1,299.99 saved | 0.00 on screen, 1,299.99 on Z-Report | 0.00 | 0.00 on screen, 1,299.99 on Z-Report | 13,373.59 (no change) | Only the amount since the earlier close is counted; Z-Report shows the total |
| 2026-12-08 | -1,669.41 | 0.00 | 0.00 | 0.00 | 15,043.00 | Copying the negative amount is refused: 'Cash to deposit cannot be negative.'; closed with counted 0, over 1,669.41 |
| 2026-12-09 | 760.00 | 760.00 | 0.00 | 760.00 | 14,283.00 | |
| 2026-12-13 (reopened day) | 0.00 on screen, 820.00 on Z-Report | 0.00 on screen | 0.00 | 0.00 on screen | 14,283.00 (no change) | Same behaviour as 07/12 |
| 2026-12-14 (reopened day) | 0.00 on screen, 2,115.28 on Z-Report | 0.00 on screen | 0.00 | 0.00 on screen | 14,283.00 (no change) | Same behaviour as 07/12 |
| 2026-12-15 (reopened day) | 0.00 on screen, 700.00 on Z-Report | 0.00 on screen | 0.00 | 0.00 on screen | 14,283.00 (no change) | Same behaviour as 07/12 |
| 2026-12-16 | 123.00 | 123.00 | 0.00 | 123.00 | 14,160.00 | |
| 2026-12-17 | 2,500.00 | 2,500.00 | 0.00 | 2,500.00 | 11,660.00 | |
| 2026-12-18 | 2,830.00 | 2,830.00 | 0.00 | 2,830.00 | 8,830.00 | Eight payment methods |
| 2026-12-20 TO_11000056 | 4,575.00 | 4,575.00 | 0.00 | 4,575.00 | 4,255.00 | WO - TO_11000371 kept |
| 2026-12-21 TO_11000057 | 7,172.66 | 7,172.66 | 0.00 | 7,172.66 | 2,402.34 (9,575.00 after the payment of WO 377) | WO - TO_11000377 completed, 5,320.00 Cash |
| 2026-12-22 TO_11000058 | 1,902.34 | 1,902.34 | 0.00 | 1,902.34 | 500.00 | WO - TO_11000373 and 547 voided |

## Observations

1. TC-CD-061: a message now appears, 'Please select a reason.' (the case text says no message: correct it).
2. Close Day on Cash Deposit opens a panel 'Lock <day>?' with a second Close Day button (not in the story or the cases).
3. SalWorkingDayPaymentCounted exists since 2026-12-23 and is filled on close (answers e-20261222-076).
4. Expected Cash Balance drops by the full system cash; Left in Drawer is not kept in it (TC-CD-048).
5. Completed on the list: first 19/11 day shows 2 while it has no submitted WO, invoice or return; 22/11 shows 9 against 8.
6. Z-Report 'Number of Transactions' = work orders + invoices + returns (22/11: 7 + 7 + 1 = 15).
7. Negative and letters are not accepted in Counted, a third decimal is cut, 99,999,999,999 is accepted.
8. Expected Cash Balance = sum of (opening + cash in - cash out) of the open days, without days that were closed once and reopened: 13,373.59 on 2026-12-23 14:26, exact match with B5.
9. Denominations used on 17/11 leave no row in SalWorkingDayCashCounted (question e-20261222-078).
10. A typed Counted 0 is shown as 'method not counted' but the day can be closed.

## Uploaded

1. Test Run 92: TC-CD-001 to 003.
2. Test Run 93: 33 cases (24 Passed, 4 Failed, 5 Inconclusive), 66 screenshots, read back on 2026-12-23.
3. Test Run 94: 13 cases (6 Passed, 5 Failed, 2 Inconclusive), 48 screenshots, read back on 2026-12-23: 012, 014, 015, 016, 018, 019, 021, 070, 071, 091, 092, 094, 096.

Still open: 23/12 (today).

## Details of Test Run 94

1. TC-CD-096 Failed, existing Bug 3086 (no new draft). End of Day report 23/11 to 23/12, 26 pages (raw c096_3, c096_p02 to p26), DB D23, D24, D25:
   - The 9 open days (14 to 18, 20 to 23/12) are shown as Submitted with a Closing At and a Closed By. Days 16/12 and later have Closing At = Open At.
   - 30/11: Expected 197.75, database 697.75. 01/12: Expected 600.00, database 100.00. Cause: INV - TO_11000174 (499.997, dated 01/12 08:55:32) belongs to working day 30/11; the report uses the invoice date, not the working day.
   - All other closed days match. The report has no Deposit and no Left in Drawer column.
2. TC-CD-091 Passed. Cash Deposit > Select Days (after choosing a Cash Collector) lists every closed day with its Cash to Deposit (16/11 860.00, 18/11 260.00); days with deposit 0 (25/11, 28/11, 08/12) and open days are not listed. 300 typed for 18/11 goes back to 260.00 without a message. Deposit TO_11000009 (slip QA091-2312, 260.00) submitted: DB D26 links it to TO_11000029 with 260. Expected Cash Balance 14,283.00 before and after. Raw: c096_reports (before), c091_8_1611, c091_9, c091_14_300, c091_15_after, c091_16_submitted, c091_17_dash, D26. Case used 260 instead of 300 because 18/11 was closed with 260.
3. Pending Work Orders (D27): 371 (20/12), 377 (21/12), 373 and 547 (22/12). The user approved using all four on 2026-12-23, including the two on 1111AAA.
4. TC-CD-015 Passed. Void question 'Are you sure you want to delete the selected vouchers?'; No keeps the voucher. c015_void_question, c015_after_no, D28_1_afterback.
5. TC-CD-071 Passed. Back after an action asks to discard it; Yes returns to the list, database unchanged. c071_back2, c071_list, c071_reopened, D28_1_afterback.
6. TC-CD-021 Failed (draft e-20261223-013). WO 371 kept on 20/12: IsShiftedEOD = 1 and ShiftedFrom = TO_11000056 saved at Close Day, but WorkingDayID is still the closed day and it is not listed on 21/12. Check again after the next Open Day. c021_question, c021_after, d2012_*, D28_2_keep.
7. TC-CD-018 Passed for the flow (question, payment, invoice INV - TO_11000380 on day 21/12). c018_*, D28_4_paid, D30_paid. Package stock finding: draft e-20261223-010 (D31, D32, D33).
8. TC-CD-070: Keep and Void are saved only at Close Day; Complete is saved at payment, before Close Day (question e-20261223-012). D28_4_paid, D28_5_void1_beforeclose, D28_6_void.
9. TC-CD-019 Failed: no Complete button with two vouchers selected, same as closed Bug 1283 (draft e-20261223-011). c019_two_selected, c019_row_menu.
10. TC-CD-022: Keep for two vouchers gets the 'Kept' label (c022_question, c022_after, c022_kept_menu). Discarded with Back, so the saved result still needs a run with two kept vouchers and an invoice.
11. TC-CD-014 (one) and TC-CD-016 (two = all) Passed: label Voided, database New before Close Day, Cancelled at 15:12:03 when 22/12 was closed, no stock movement. c014_*, c016_*, d2212_*, D28_5, D28_6, D31_6_void. 'Two of three or more' was not possible with two vouchers.
12. TC-CD-092 Failed on the label of the kept WO only. c092_*.
13. TC-CD-094 Failed: WO - TO_11000550 (5282GZT, Package 1 qty 2, 1,180.00, INV - TO_11000381, paid by Complete on 23/12) moved the parts of one package. Dashboard after: Expected Cash 1,680.00, Inventory Value 692,509.76 to 691,957.76, Net 1,026.09, Gross Profit -105.91, VAT 153.91. c094_*, wo2_*, D31_wo550, D33_2.
14. TC-CD-012 Inconclusive: rows match D34, but no pending invoice and no contract to check.
15. The kept WO 371 opens by its plate and in Pending WOs on the Workorder screen, and keeps its place in Bay - 01. No label (c024_*).
16. Adding Package 1 to WO 550 showed "The work order could not be saved." although DB D34 has it saved (wo2_cart, D34_1). Seen once.

## Close and reopen of 23/12 (TO_11000059, first opening 500.00)

| Close | Time | In the session | System cash | Counted | Left | Deposit | Day total saved: system / counted / deposit | Expected Cash after the next reopen |
|---|---|---|---|---|---|---|---|---|
| 1 | 15:35:34 | Cash 1,180.00; WO 549 kept | 1,680.00 | 1,680.00 | 100.00 | 1,580.00 | 1,680 / 1,680 / 1,580 | 100.00 |
| 2 | 15:48:17 | Cash 210.00 and 50.00 | 360.00 | 365.00 (over 5) | 60.00 | 305.00 | 1,940 / 1,945 / 1,885 | 5.00 (drawer 10.00 after a refund of 50.00) |
| 3 | 15:53:00 | none after the reopen | 5.00 | 10.00 (over 5) | 0.00 | 10.00 | 1,890 / 1,895 / 1,895 | -5.00 (drawer 0.00) |
| 4 | 15:55:57 | none | -5.00 | 0.00 (over 5) | 0.00 | 0.00 | 1,890 / 1,895 / 1,895 | -5.00 |
| 5 | 16:00:45 | Hala 50.00, Cash 40.00 | 35.00 | 32.00 (short 3) | 20.00 | 12.00 | 1,930 / 1,927 / 1,907 | 23.00 (drawer 20.00) |
| 6 | 16:02:48 | none | 23.00 | 20.00 (short 3) | 20.00 | 0.00 | 1,930 / 1,927 / 1,907 | 23.00 |

1. Reopen: message of 6.1.4, no opening values asked (rev 128), toast 'The working day has been reopened', one log row. Cancel and X change nothing.
2. The Z-Report and the saved day are right after every close. The difference is only in the cash of the session after a close with over or short (draft e-20261223-018).
3. Cash return while closed is completed, RTN - TO_11000040, WorkingDayID NULL (draft e-20261223-015). Workorder: 'Working day not opened'. Close Day: 'No opened days'.
4. Dashboard after the last close keeps the full cash of the day until the reopen (question e-20261223-016).
5. Executive Summary of WO 549 (210.00): sales, net 182.61 and VAT 27.39 right, Inventory Value -88.00, but Gross Profit +182.61: no cost taken. Same subject as Knowledge Base item 22.
6. Test data made: WO 551, 552 and one more WO (40.00), INV 382 to 385, RTN 40 (50.00) and 41 (40.00).
7. Story rev 129: HideNumpadfromClosingDay has no column in the QA database (D39), so it cannot be tested yet.
8. Test Run 95: 9 cases (3 Passed, 2 Failed, 4 Inconclusive), 32 screenshots, read back.
9. New cases TC-CD-106 to 122 are on DevOps (3304 to 3320). Test Run 96: 12 cases (9 Passed, 3 Inconclusive), 41 screenshots, read back. Not run: 112, 119, 120, 121, 122.

## Closes 7 to 12 of 23/12, settings and permissions (Test Run 97)

| Close | Time | In the session | System cash | Counted | Left | Deposit | Reopened |
|---|---|---|---|---|---|---|---|
| 7 | 16:30:25 | Refund 40.00, cash 50.00 of INV 386; WO 555 and 556 kept | 33.00 | 33.00 | 0.00 | 33.00 | 16:33:46 |
| 8 | 16:35:10 | nothing | 0.00 | 0.00 | 0.00 | 0.00 | 16:36:05 by Role |
| 9 | 16:36:46 (Role) | nothing | 0.00 | 0.00 | 0.00 | 0.00 | 16:38:25 |
| 10 | 17:18:04 | Cash 50.00 (INV 387), Hide Net Cash = Yes | 50.00 | 45.00 (short 5) | 0.00 | 45.00 | 17:19:53 with access card |
| 11 | 17:30:36 | nothing, 5.00 is the old difference | 5.00 | 5.00 | 0.00 | 5.00 | 17:35:52 |
| 12 | 17:58 | Cash 50.00 (INV 388) and 50.00 (INV 389, Complete at Close Day); WO 560 voided, 558 kept | 100.00 | 100.00 | 0.00 | 100.00 | 18:01 |

1. Test Run 97: 36 cases (23 Passed, 3 Failed, 4 Inconclusive, 6 Blocked), 108 screenshots, read back.
2. TC-CD-046 Failed: the printed End Of Day report adds INV - TO_11000380 of working day 21/12 (Expected 7,410.00, Difference -5,320.00) while the screen shows variance 0.00. Draft e-20261223-046, query D50.
3. Story 6.1.3 (local TC-CD-123) checked: End Time 17:34, reopen question at 17:30:47, refused at 17:35:10 with 'You can not reopen the closing day after 05:34 PM.' c058e_before_end, c058e_after_end, D48_c14.
4. Settings: Operational Setting works at once, a Portal change works after Sync. All values of Alshellah are back (C3_restored103).
5. Stock check D52: the parts out match WO 377 and WO 550 at one package each. A returned service adds 1 to the stock (D53, draft e-20261223-047).
6. Expected Cash 100.00 (WO 561, INV 390) is left in the drawer for the next-day cases.

## Open now

1. Next-day cases are done (Test Run 98, see the end of this file). Partly checked and to finish on other new days: 075, 076, 077, 080.
2. Blocked: 005, 006, 054, 099 (network cable), 104 (second terminal), 121 (setting missing).

## Pending Work Orders asked by the user (2026-12-23, 18:47 to 18:52)

Created on build 1.2.610, 50.00 each, status New (Pending on the Dashboard), working day TO_11000059. Checked on the Dashboard (7 Pending) and with D51. Do not pay, void or complete them.

| WO | Vehicle | Bay |
|---|---|---|
| WO - TO_11000562 | 1111BBB | Bay - 02 |
| WO - TO_11000563 | 8484RGB | Bay - 02 |
| WO - TO_11000564 | 8989RGB | Bay - QA_INT |
| WO - TO_11000565 | 9191RGB | Bay - QA_INT |
| WO - TO_11000566 | 9393RGB | Bay - QA_INT |

The other two pending Work Orders (556 on 5282GZT, 558 on 5281DRB) are for the next-day cases (024, 051).

## Next working day, 24/12 (Test Run 98, 00:01 to 00:25)

| Time | Action | Result |
|---|---|---|
| 23:54 | Reminder for End Time 23:59 | Shown over the Dashboard, 5 minutes before |
| 00:02 | Open Day with 23/12 open | Message with Close Day, Continue without closing, Cancel |
| 00:03 | Log out and log in | No message (draft e-20261224-001) |
| 00:04 | Must Close Day = Yes | Only Close Day and Cancel; restored |
| 00:07 | User Role with Close Working Day and Edit Start Balance = Deny | Same options, no access card, balance can be edited (drafts e-20261224-002, 003); permissions restored, D42 |
| 00:13 | Close 13 of 23/12: WO 562 to 566 kept, cash 100.00, left 50.00, deposit 50.00 | TO_11000059 closed, day total 2,190.00 |
| 00:14 | Open Day 50.00 / 550.00, Cancel, Workorder, Close Day, Reports | No day created, sales blocked, no record of the cancel |
| 00:17 | Display Lift and Display Start Balance = No | Viewed, not confirmed; restored, C3 |
| 00:19 | Open shift with 550.00 | TO_11000060 open, 8 pending Work Orders moved to it (D56) |
| 00:22 | WO 556 paid 50.00 cash | INV - TO_11000391 on TO_11000060, Expected Cash 600.00, no stock row (D58) |

1. Test Run 98: 16 cases (4 Passed, 6 Failed, 6 Inconclusive), 67 screenshots, read back.
2. Correction: the kept vouchers do move, at the next Open Day. Draft e-20261223-013 is now about the missing label. The comments of TC-CD-021 and 092 in Test Run 94 still have the old reason; the result Failed stays because of the label.
3. MustCloseDayBeforeOpening of Alshellah is now saved as 0; before the test it was empty (same meaning, default 0).
4. Overall: 123 cases, 72 Passed, 20 Failed, 25 Inconclusive, 6 Blocked.

## Pending Work Orders asked by the user (2026-12-28, 16:52 to 17:00)

Created on build 1.2.620, QA - Company, Alshellah, one QA Run91 Service (50.00) each, working day TO_11000062. The Dashboard shows 5 Pending (0 before). Checked on the screen only, not in the database. Not paid, voided or completed.

| WO | Vehicle | Bay |
|---|---|---|
| WO - TO_11000573 | 1111BBB | Bay - 02 |
| WO - TO_11000574 | 8484RGB | Bay - 02 |
| WO - TO_11000575 | 8989RGB | Bay - 02 |
| WO - TO_11000576 | 9191RGB | Bay - 02 |
| WO - TO_11000577 | 9393RGB | Bay - QA_INT |

Close of 28/12 (TO_11000062) at 17:01:13, asked by the user, build 1.2.620: WO 573 to 577 kept with an access card code; cash system 710.00, counted 710.00, left 0.00, deposit 710.00. Day total 860.00 = 150.00 (close 10:00) + 710.00. Z-Report, SalWorkingDay, SalWorkingDayLog and SalWorkingDayPaymentCounted match (D65 to D68). The five WOs: status New, IsShiftedEOD 1, ShiftedFrom TO_11000062, no invoice. Two Cash rows are still in SalWorkingDayPaymentCounted (IsClosed 0: 500 / 0 from 08:46, IsClosed 1: 860 / 860); this is the accepted behaviour (user, 28/12/2026: Bug 3351 is no longer a bug), no retest needed. Pictures: raw/close2812_*.

## Opens and closes of 29/12 made by the user (TO_11000063), checked in the database (D69 to D73, 11:08 to 11:10)

| Session | Open to close | Cash in the session | System cash | Counted | Deposit | Left |
|---|---|---|---|---|---|---|
| 1 | 09:17:05 to 09:54:19 | Opening 100.00 | 100.00 | 100.00 | 100.00 | 0.00 |
| 2 | 09:56:15 to 10:05:42 | none | 0.00 | 0.00 | 0.00 | 0.00 |
| 3 | 10:09:14 to 10:42:48 | INV 400 +50.00, RTN 43 -100.00 | -50.00 | 0.00 (over 50) | 0.00 | 0.00 |
| Day | | 100 + 50 - 100 | 50.00 | 100.00 | 100.00 | 0.00 |

1. SalWorkingDay, SalWorkingDayLog, SalWorkingDayPaymentCounted and the payments match. Other methods, system = counted = payments: Credit Card 100, Hala 100, Tabby 50, Tamara 50, MISPay 50.
2. RTN - TO_11000043 refunds 100.00 in cash for INV - TO_11000284 (18/12, TO_11000055, paid with Tasheel). It is on the day of the refund. The session had only 50.00 cash, so the system cash is negative. Accepted behaviour: it depends on a flag (user, 29/12/2026; flag name not confirmed yet). Not a bug.
3. WO 573 to 577 were paid by the user (INV 399 to 403). WO and invoice both have IsShiftedEOD 1 and ShiftedFrom TO_11000062, working day TO_11000063: as expected in Bug 3324.
4. Not checked: Z-Report and Dashboard screens of this day.
Pictures: raw/day2912_1 to 3.

## Expected Cash Balance before and after a close, Demo Company, 29/12 14:18 to 14:20 (asked by the user)

Day TO_1000010 (demo user), opened 11:52, reopened by the user before this check. Closed by me: system -50.00, counted 0.00, left 0.00, deposit 0.00 (Z-Report closed 2:19 PM). Screen only, no database check in Demo Company.

| Cash tab | Day open | After Close Day |
|---|---|---|
| Opening Cash Balance | 100.00 | 100.00 |
| Cash Sales Balance | 50.00 | 50.00 |
| Cash Refunds Balance | 100.00 | 100.00 |
| Cash to Deposit | 100.00 | 0.00 |
| Expected Cash Balance | -50.00 | 50.00 |

Cause: after the close the Dashboard no longer subtracts the deposit of 100.00. The Z-Report of the same day shows Cash to Deposit 100.00 and Left in Drawer 0.00. Same subject as question e-20261223-016. Pictures: raw/demo2912_*.
One sign-in attempt with m98 at 14:17 did not open Close Day in Demo Company; the demo user of .env works.

## Retest of Bug 3477 on build 1.2.624, QA - Company, 29/12 16:45 to 16:50 (asked by the user)

Bug state on DevOps at the time: New (the user said the developer forgot to move it). Day TO_11000063 was closed; reopened 16:47:36 and closed 16:49:24 by me: system -50.00, counted 0.00, left 0.00, deposit 0.00.

| Cash tab | Closed (before) | Open | Closed again |
|---|---|---|---|
| Cash to Deposit | 100.00 | 100.00 | 100.00 |
| Expected Cash Balance | -50.00 | -50.00 | -50.00 |

1. Result: fixed for this scenario. 100 + 50 - 100 - 100 = -50 with the day open and closed. Z-Report: system 50, counted 100, over 50, deposit 100.
2. Database (D74, Verified): the day row stays 50 / 100 / 100 / 0.
3. Same as draft e-20261223-018, still there on 1.2.624: after a reopen without a new sale or refund, Close Day shows system cash -50.00 again. SalWorkingDayLog has -50.00 for three closes (10:42:48, 16:41:11, 16:49:24), so the log rows no longer add up to the day row (50.00). Session 2 of this morning started from 0.00.
4. Draft e-20261229-001 (Cash to Deposit 0.00 after the close) is also not reproduced any more: 100.00 on the Dashboard and the Z-Report.
5. Not done: Demo Company, a close with a new cash sale, video, Test Run on DevOps.
Pictures: raw/rt3477_1 to 8.
