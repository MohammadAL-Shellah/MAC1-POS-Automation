# Dashboard and Azure DevOps Governance

Read this for dashboard work beyond the daily commands, for a sync problem, and before the final delivery of a story. Rule 1 (log in the same step), Rule 2 (IDs and approval) and the commands are in CLAUDE.md section 4 and are not repeated here.

## 1. Sync in detail (Rule 3)

1. A SessionStart hook runs `node dashboard/scripts/log.js sync --hook` at the start of each session. Read its output; if it failed, run the sync again.
2. Whenever the user says "sync", run `node dashboard/scripts/log.js sync` (or `sync YYYY-MM-DD` for another day).
3. Azure DevOps is the source of truth for status. Every sync also re-reads the current state of every item with a DevOps ID on that day, plus bugs, questions and blockers still open from earlier days (scripts/refresh-items.ps1). It updates status, title, assignee and parent story, and keeps a per-bug status history (statusLog). A bug that went from Closed to any other state is marked reopened. Counters use the current status, so a bug that was closed and then reopened counts as open, not closed. Manual entries without an ID are not touched. After a sync, report the items whose status changed (log.js prints them).
4. While the server runs it also syncs today by itself every autoSyncMinutes (config/team.json, default 15; 0 turns it off). Its output goes to dashboard/server.log. The page checks /api/version every 30 seconds and redraws when the data changed.
5. If a sync fails, the error is saved on the day (lastSyncError) and shown on the dashboard.
6. The sync is read only. It adds my missing items: stories assigned to me or created by me, stories I wrote test cases or opened or closed bugs under, test cases I wrote, and bugs I opened or closed. An item I only edited is never added as my task. The sync also refreshes the QA team snapshot (Rahaf Abdullah, Ahmad Hayajneh), whose names and DevOps accounts are in `dashboard/config/team.json`.

The hook hides its error output and never stops the session. No output from it means the result is unknown: run the sync by hand.

### Useful commands
- `node dashboard/scripts/log.js list [date]` shows a day.
- `node dashboard/scripts/log.js open` shows open drafts, questions and blockers on all days.
- `node dashboard/scripts/log.js update <entryId> --date <date> --status ... --notes ...` changes an entry.

Do not touch application code when working on the dashboard. Everything stays inside `dashboard/`.

## 2. Safeguards

| No | Safeguard | How | Type |
|---|---|---|---|
| 2.1 | Entry data is valid; a DevOps item always has a real ID | `log.js` refuses a wrong entry | Automatic |
| 2.2 | No duplicate draft, question or blocker | `node dashboard/scripts/check.js find <words>` before adding | Run by me |
| 2.3 | Duplicates, broken links between a draft and its bug, invalid entries, failed syncs | `node dashboard/scripts/check.js` (read only) before the final delivery and when numbers look wrong | Run by me |
| 2.4 | Dashboard and DevOps agree | Run the sync, then compare the story's cases, bugs and Test Runs on DevOps with `log.js list` | Run by me |
| 2.5 | Nothing on the dashboard is only planned | Log after the action happened, never before | Instruction |

`log.js add` itself does not refuse a duplicate. The same work item may correctly appear on several days (opened, worked on, closed); on one day it appears once per type.

`log.js update` with any count replaces the whole run line: a count or build that is not given becomes 0 or empty. When updating a `test_run`, always pass `--build --pass --fail --blocked --not-run` together. The same holds for the bug fields: pass `--issue-type --qa-type --severity --screen` together.

## 3. Planned, executed, completed

1. Planned work stays in the execution state file of the story, not on the dashboard.
2. Executed: a `test_run` entry with the real counts. `--not-run` is the number of cases of that run without a result.
3. The entry has no field for Needs Investigation. Write the number and the case IDs in the notes, for example "Also 5 Inconclusive (TC-CD-026, ...)".
4. Completed: the DevOps status after a sync, never my own judgement.

## 4. When something does not match

1. DevOps decides the status, title, assignee and parent of a work item. Run the sync; do not change these by hand.
2. An item exists on DevOps and is missing here: sync its day (`log.js sync YYYY-MM-DD`).
3. An entry has an ID that DevOps does not know: report it to the user, do not guess the right ID.
4. A real duplicate entry: show it to the user before using `log.js delete`.
5. The status history (statusLog) and old days are never rewritten.
6. A bug without a parent story is allowed and stays in "Bugs without a user story".
