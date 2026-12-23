# US-432 Closing Day: execution log (2026-12-23, build 1.2.610, QA - Company, branch Alshellah, user m98)

Working log to continue without repeating steps. Raw shots: `%TEMP%\mac1-shots`. Helper: `docs/regression/runs/helpers/closeday.ps1`.

## Days closed (cannot be repeated)

| Day | System cash | Counted | Left | Deposit | Expected Cash Balance after | Notes |
|---|---|---|---|---|---|---|
| 2026-11-16 TO_11000027 | 910.00 | 910.00 | 50.00 | 860.00 | 23,896.00 to 22,986.00 (-910) | Note saved, D18, D19, C6 match |
| 2026-11-17 TO_11000028 | 825.25 | 825.00 (denominations) | 0.00 | 825.00 | 22,160.75 (-825.25) | Variance -0.25 on Z-Report |
| 2026-11-18 TO_11000029 | 300.00 | 310.00 | 50.00 | 260.00 | 21,860.75 (-300.00) | Over 10.00 |
| 2026-11-19 11:11 TO_11000030 | 25.10 (DB 150.00) | 25.10 | 0.00 | 25.10 | 21,710.75 (-150.00) | BUG e-20261223-004: returns 124.90 of the 11:27 day deducted |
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

## Open now

1. Working day 23/12 is open (reopened at 16:03) with no pending WO, Expected Cash -17.00. WO 371 (1998LLL) is kept.
2. Not run yet (47 of the 105 on DevOps): 004 to 007, 017, 020, 022 to 024, 031, 037, 044, 046, 051, 052, 054, 055, 058, 059, 063 to 066, 068, 073 to 082, 084, 085, 090, 093, 095, 097 to 104.
