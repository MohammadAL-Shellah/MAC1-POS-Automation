# Bug Retest Workflow

Read when a sync shows a bug as Resolved or Closed, or when the user asks for a retest. A retest does not change the bug on DevOps: the user changes its state and text.

## 1. Before the retest

1. Read the bug, its history, comments and Found In build, and the case that found it.
2. Look at the earlier evidence: screenshots, video, SQL block, dashboard draft.
3. Confirm that the installed build contains the fix: the build from About is the fixed build or newer. If not, the retest is Blocked by the version.
4. Write what "fixed" means: the expected result and its source.
5. List what the fix can affect: the same function on other screens, shared logic, tables, workflows, integrations. Never assume that a fix touches only one place.
6. Prepare the same kind of data as in the bug.

## 2. Retest

1. Run the original steps with the original kind of data.
2. Run the original test case in full.
3. Try the nearest variations (other value, other user, repeated action, cancel).
4. Run the related regression cases of step 1.5. If no existing case covers the fix, propose a new one.
5. Verify the screen and the database ([EVIDENCE-STANDARDS.md](../qa-agent/EVIDENCE-STANDARDS.md)); extend the existing SQL file of the story. After a transaction: Executive Summary check and Stock quantity check.
6. Old wrong data may stay wrong after a fix. Check new data and old data separately and say which is which.

## 3. Result

| Result | What to do |
|---|---|
| Fixed, gate passed ([EVIDENCE-QUALITY-GATE.md](../qa-agent/EVIDENCE-QUALITY-GATE.md)) | Case Passed. Replace the reference images of the Test Case, name the bug ID and build in the comment. Tell the user that the bug can be closed |
| Still there | Case Failed with the same bug ID. New evidence and video. Tell the user; no new draft |
| Fixed, but something else broke | A new finding: [DEFECT-MANAGEMENT.md](../qa-agent/DEFECT-MANAGEMENT.md) |
| Unclear | Needs Investigation with the reason |

## 4. After the retest

1. Test Run with the results and screenshots; log the `test_run` on the dashboard.
2. Run the sync, so the bug status on the dashboard is the one of DevOps. Log `bug_closed` only when DevOps shows it Closed.
3. Bug Closed: add its retest case to Core and remove it from the Excluded section of the regression plan (suites on DevOps only with approval). Decide if more regression coverage is needed, and write the reason if not.
4. Update the state file, the story documents and the affected knowledge base entries.
5. If the story reports were already sent, tell the user that their numbers changed and offer a new version. Keep the old one.
