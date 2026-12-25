# Evidence Standards

Read before collecting, annotating or uploading evidence. The seven Permanent QA standards are in CLAUDE.md section 5.

## 1. Queries and database reference

Every story or bug tested gets UI plus SQL Server verification. All queries go to `QA-Database-Reference/Database-Queries/US-<ID>-<Name>.sql` (one file per story, created when a new story starts; for a retest of an old story, extend its existing file; queries are never deleted). Lookups that belong to no story go to `QA-Database-Reference/Database-Queries/General-Queries.sql`. Write each query into the file first, then run it from that file in SSMS. Queries are added at once to `ALL-QUERIES-INDEX.md` and `Story-Index.md`. Only real screenshots, in `QA-Database-Reference/Screenshots/US-<ID>-<Name>/`. See its README.md.

1. Write one readable block per query as in `QA-Database-Reference/README.md` section 4: test case, purpose, expected, status, then the SQL. Plain table names without a database prefix.
2. The run that counts is the run from the story file in SSMS, with an SSMS screenshot. Check the selected text before Execute, so that not the whole file runs. A terminal query is only for quick look-ups and is not evidence.
3. Status: Written (saved), Executed (ran without error), Verified (result compared with the screen).
4. A case without a database effect says "no DB impact" and why.

## 2. Screenshots

After each test case is executed, attach its real UI and SSMS screenshots to its Test Result in the Azure DevOps Test Run (standing approval from the user, 2026-11-20). Name them `TC-xxx_ui_*.png` and `TC-xxx_db_Qn.png`.
Every screenshot attached to a Test Case, Test Result, QA Task or Bug (including screenshots prepared for bug drafts) must explain itself (added 2026-11-26): add a caption band on the image (outside the captured area, never covering or changing it) with the case ID, what the image shows and what to check, the date, the build and the environment. Highlight the field or value being checked with a box or arrow. Keep the original unedited screenshot next to it as raw evidence.
Also attach the same screenshots to the Test Case work item, only on its first run with evidence, as a fixed reference. If the test case already has attachments, do not add or replace them on later runs. Only exception: the case failed because of a bug, the bug was fixed, and the retest passed. Then replace the reference images with the passing ones, and name the bug ID and build in the attachment comment.

1. Folder: `QA-Database-Reference/Screenshots/US-<ID>-<Name>/`. The raw file keeps the same name with `_raw` or lies in a `raw` folder next to it.
2. Draw the caption and the highlight on a copy. The highlight marks a value and never hides or changes it.
3. Before taking it: find the window (`python docs/regression/runs/helpers/record_bug.py --where`), capture the window and not a fixed screen, and look at the result.
4. After an upload: read the Test Run back and check that no executed result has zero attachments.
5. Never crop away something that changes the meaning, such as an error message, the date or the branch.

## 3. Knowledge base

1. A relationship becomes Verified only with metadata, real records and application behaviour together.
2. Each entry names the query, the story and the build.
3. A contradiction with an entry: mark it "Needs re-check" with date and story, then correct it after verification.

## 4. Evidence that is missing

Say which evidence, for which case, why, and what it means for the result. Never replace it with an image of another case, build or run without naming it Historical.
