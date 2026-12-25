# Story Report Template

The design is the US-432 pair of reports. This file holds the rules; the builders are the real template.

## 1. Rules (fixed, agreed 2026-12-24)

Every new User Story ends with two PDF reports, in English, at most 10 A4 pages each, sent to the user in the chat. Reference: US-432.
1. Summary report: `docs/closing-day/report-v1/` (builder `build_us432_report.py`, texts `us432_report_data.py`). Cover with recommendation, donut and result cards; results by area and every case; settings (story default, database default, branch value, behaviour); value comparisons between screen, database and print; defects by area; business questions; not tested, risks, next steps, data changed in QA, evidence.
2. Detailed report: `docs/closing-day/` (same file names). Adds Expected and Actual per defect, defects per stage of the flow, defects in pictures, a chart where the numbers need one, an empty Answer column for every question, and the list "Before the release" with empty Owner, Must and Done.

Rules:
1. Copy both builders to the story folder and change the texts, stages, tags and pictures. Do not edit the US-432 files. Leave out a section only when it does not apply to the story, and tell the user which one.
2. Results are read live from the Test Runs on DevOps. Both reports show the same numbers.
3. Every open bug draft and every open question of the story on the dashboard is in both reports with its dashboard number. Compare them with the dashboard before sending.
4. Fixed colours: green Passed, red Failed, amber Needs decision, gray Blocked, always with the symbol. Area tags are not a severity.
5. An expected result without a written rule is marked "rule to be confirmed". Owner, Must and Answer stay empty for the user.
6. Look at every page before sending: no overflow, no cut text. Keep the earlier version when a report changes.
These are story reports. Release regression reports keep their own templates in `docs/regression/reporting`.

### Third file: Bug Drafts (user, 2026-12-24)

1. After the test cases are executed, the Bug Drafts PDF is delivered together with the two reports. It is part of the story delivery.
2. It holds every open bug draft of the story, written with `docs/qa-templates/BUG-TEMPLATE.md`. Reference: `docs/closing-day/bug-drafts/US-432_Bug_Drafts_Plain.pdf`. The limit of 10 pages is for the two reports, not for this file.
3. The drafts in it are the same as in both reports and on the dashboard: same dashboard numbers, same count.
4. No open draft: no file, and the message to the user says so.
5. It is still for review. The user saves the bugs, never I.

## 2. Steps

1. Finish `docs/workflows/FINAL-DELIVERY-WORKFLOW.md` up to the reports.
2. Copy `docs/closing-day/build_us432_report.py`, `docs/closing-day/us432_report_data.py` to the story folder, and `build_us432_report.py` and `us432_report_data.py` of `docs/closing-day/report-v1/` to a `report-v1` folder inside it. Both pairs have the same file names, so never put them in one folder.
3. Fill the texts. The 12 points of the final report (Permanent QA standard 6) must all be found in the two reports or in the QA document of the story.
4. Build both, compare the numbers, look at every page.
5. Build the Bug Drafts PDF with a copy of `docs/closing-day/bug-drafts/build_bug_drafts_v2.py` in the `bug-drafts` folder of the story.
6. Send the three PDF files in the chat as files, not only as links.
