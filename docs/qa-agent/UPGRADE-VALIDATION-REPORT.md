# Upgrade Validation Report, CLAUDE.md V2 (2026-12-24)

A record, not an instruction. State before the upgrade: [UPGRADE-BASELINE.md](UPGRADE-BASELINE.md).

## 1. Result

The upgrade of the documents is complete. All original rules have a place in V2. The new instructions were checked as documents only: no story, retest or regression was run with them yet.

## 2. Files

| Change | Files |
|---|---|
| Rewritten | `CLAUDE.md` (174 lines and 21,444 bytes before, about 170 lines and 17,000 bytes now) |
| Small additions | `docs/regression/Regression_Plan.md` (rows 11.10, 11.11, 12.17, a note in 13.4), `QA-Database-Reference/README.md` (approval in section 4 point 4), `docs/README.md` (one line with links) |
| New in `docs/qa-agent/` | AUTONOMOUS-BEHAVIOR, SOURCE-OF-TRUTH, RISK-BASED-TESTING, DATA-SAFETY, TEST-DATA-MANAGEMENT, SESSION-CONTINUITY, DEFECT-MANAGEMENT, EVIDENCE-STANDARDS, EVIDENCE-QUALITY-GATE, FINAL-DELIVERY-CHECKLIST, DASHBOARD-GOVERNANCE, INSTRUCTION-INDEX, UPGRADE-BASELINE, this report, the backup of CLAUDE.md |
| New in `docs/qa-templates/` | BUG, QA-TASK, STORY-REPORT, TEST-CASE, EXECUTION-STATE |
| New in `docs/workflows/` | NEW-STORY, BUG-RETEST, RELEASE-REGRESSION, FINAL-DELIVERY |
| New read-only scripts | `docs/qa-agent/tools/check_instructions.js`, `dashboard/scripts/check.js` |
| Outside the repository | My memory notes: three corrected or given a pointer, one new, index line added |

DASHBOARD-GOVERNANCE was not in the requested list. It was added because the sync details had no other place outside CLAUDE.md.

Not touched: application code, databases, test cases, Azure DevOps items, `log.js`, the hook, the report builders. Files in `dashboard/data/` changed on this day through the normal sync at the session start, not through this upgrade.

## 3. Preservation audit

Method: a script compared every non-empty line of the original (130, without code fences) with the new files. 117 lines are there word for word. The other 13:

| Lines | Reason |
|---|---|
| 11 headings | New number or name, or the text moved to its own file |
| Line 52 | Only its list number changed (4 to 5) |
| Line 53 | Two sentences that had run together were separated (baseline 6.2) |

### Where each rule is now

| Original rule | V2 location |
|---|---|
| Never save a Bug | CLAUDE.md, top, unchanged |
| Rule 1 log in the same step, commands, what to log | CLAUDE.md section 4 |
| Rule 2 IDs and approval | CLAUDE.md section 4, classes in section 2 |
| Rule 3 sync | Short in CLAUDE.md section 4, full in DASHBOARD-GOVERNANCE section 1 |
| Useful commands, stay inside dashboard | DASHBOARD-GOVERNANCE section 1, short in CLAUDE.md section 4 |
| Regression plan rules 1 to 5 | CLAUDE.md section 6 |
| Database reference, SQL files, indexes | EVIDENCE-STANDARDS section 1 |
| Screenshot, caption and first-run rules | EVIDENCE-STANDARDS section 2 |
| Permanent QA standards 1 to 7 | CLAUDE.md section 5 |
| Executive Summary check, Stock quantity check | CLAUDE.md, after section 5 |
| QA Task layout | QA-TASK-TEMPLATE section 1 |
| Bug text | BUG-TEMPLATE section 1 |
| Bug videos | DEFECT-MANAGEMENT section 5 |
| Two PDF story reports | STORY-REPORT-TEMPLATE section 1 |
| New story workflow | NEW-STORY-WORKFLOW section 1 |
| Complete Scenario Coverage | NEW-STORY-WORKFLOW section 3 |

Moved rules are no longer in every session by themselves. CLAUDE.md keeps a one-line version of each and says when the full text must be read.

## 4. New capabilities

1. Action classes with a list of the standing approvals.
2. Order of sources and a procedure for conflicts.
3. Risk classes and a risk table per story.
4. Handling of unexpected messages; exploratory testing with limits and finding types.
5. Defect investigation, duplicate search and classes before a draft.
6. Gate before Passed, and a result table that also covers a database outage.
7. State file per story and a procedure to continue.
8. Bug retest and final delivery as full workflows.
9. Search for similar dashboard entries, and a check of the dashboard data.

## 5. Conflict audit

The ten findings and their solution are in section 6 of the baseline. In four places your upgrade request and existing rules could be read in two ways. V2 uses the stricter reading:

| Point | V2 |
|---|---|
| "Saving Azure DevOps Bugs" was listed under actions that need authorization | It is in the class Never |
| Changing Production data was listed under actions that need authorization, and as never in the database part | Never |
| Passed is possible with DB verification "Not Executed", and also not possible when required verification is missing | Not Passed if the case needs the database: Blocked on DevOps, Partially Verified in documents. Changed on 2026-12-27, see section 8 row 2 |
| Verified system behaviour is level 4 of the sources | It never creates an expected result |

## 6. Structural validation

| Check | Result |
|---|---|
| Links and paths in the instruction files | All exist |
| Loops between files | None |
| Every file in the index and reached by a trigger | Yes |
| Main rule texts present in CLAUDE.md | Yes |
| The checker finds errors | Tested on a copy with a broken link, a loop, a file without a trigger and a removed rule: all found |
| `dashboard/scripts/check.js` | Tested on a copy with a duplicate draft: found. Real data: 1,363 entries on 43 days, 1 problem (e-20261121-007, Run 76 without counts) |

The checker proves that paths and texts exist. It cannot prove that two rules agree in meaning; that part was read by hand.

## 7. Limitations

1. The rules are instructions. Only the sync, the validation in `log.js` and the two check scripts are programs, and the check scripts run only when started.
2. The templates were not used on a real story yet.
3. US-432 has no state file yet. It needs the real Test Run state, so it is made when the story is continued.
4. Existing defect in `log.js`, fixed on 2026-12-27 (section 8): `update` on a test run replaces all counts. What is not passed becomes 0 or empty. Confirmed on a copy. The entries of Run 90 and Run 91 have no build, which fits this. V2 tells the agent to pass all values.
5. The daily backup pushes these files at 17:00 like all others.

## 8. Decisions for the user

Answered by the user on 2026-12-27.

| No | Question | Decision |
|---|---|---|
| 1 | Are the five standing approvals in CLAUDE.md section 2 correct? They come from my notes of your earlier decisions | 1 to 4 yes. 5 no: ask every time, only Quality and Release |
| 2 | A case that needs the database while the database is down: Blocked, or another result? | Test it on the screen and mark the result "UI Test" |
| 3 | Approval before the first change of each QA Task, or a standing approval? | Ask once per story, the first time |
| 4 | Fix `log.js update` so that it keeps the values that are not passed? | Yes, fixed |
| 5 | Folder of a new story: `docs/<story>` as in recent stories, or `docs/<product>/<story>` as in `docs/README.md`? | Same place as before: `docs/<story>` |
| 6 | QA-Database-Reference folder under docs (removed 2026-12-27) in the wrong place (an empty index and empty folders): remove or keep? | Removed |
