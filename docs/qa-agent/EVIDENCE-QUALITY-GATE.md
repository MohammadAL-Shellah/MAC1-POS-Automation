# Evidence Quality Gate

Read before setting a result to Passed, and again before a report is sent. This is a check I do myself; no script enforces it.

## 1. Before a case is Passed

All must be true:

1. The case was really executed in the application, by me or by a named tester.
2. The environment, company, branch and build are the right ones and were read in this session.
3. The actual result matches the expected result, and the expected result has a source of level 1 to 3 (or the case is marked Provisional).
4. The UI evidence exists.
5. The required database evidence exists and its query is Verified. A case without a database effect says "no DB impact".
6. The evidence belongs to this case (name, caption and content).
7. The screenshots are readable and show the checked value.
8. The raw originals are kept.
9. The annotation did not change the captured content.
10. The result can be traced: Test Run, case, query, file.
11. For a transaction: the Executive Summary check and the Stock quantity check were done.

## 2. Which result to give

| Situation | Result of the case | DevOps outcome |
|---|---|---|
| All of section 1 is true | Passed | Passed |
| Confirmed difference | Failed | Failed |
| The database cannot be reached and the screen matches the expected result | Passed, marked "UI Test". Comment: "UI Test. DB verification Not Executed: <reason>" | Passed |
| The database cannot be reached and the case checks only the database, so the screen shows nothing to test | Blocked, with the reason | Blocked |
| Difference or unclear result, or an open business question | Needs Investigation, with the reason | Inconclusive |
| Could not be completed | Blocked, with the reason | Blocked |
| Not started | Not Tested | No outcome |

A confirmed failure on the screen is Failed even if the database could not be read.

UI Test rule (user, 2026-12-27): when the database is down the case is still tested on the screen. "UI Test" stands next to its result in the Test Run comment, the QA Task, the reports and the dashboard notes, and the reports count these cases on their own line. Point 5 of section 1 does not apply to them, and point 11 is checked on the screen only. When the database is back, do the database check, add its evidence and remove the mark. If it shows a difference, the result changes.

Only agreed exception (user, 2026-12-23, regression runs only): cases that need a printer, drawer or OTP that is not available. Follow section 3 of `docs/regression/flow/Regression_Flow.md`, use its fixed comment and show these cases on their own line in the report.

## 3. Before a report is sent

1. No executed result without attachments, and no broken attachment.
2. No wrong test case reference.
3. Build and environment are the same in the Test Run, captions, dashboard and report. Several builds are listed one by one.
4. Dates are the real execution dates.
5. Every conclusion has evidence behind it.
6. Every DB screenshot has its query in the SQL file and in the index.
7. No contradiction between the Test Run, dashboard, QA Task and both reports.
8. Results of earlier runs are named Historical and are not counted.

One open point here means the report is not ready, or the point is written in the report as a limitation.
