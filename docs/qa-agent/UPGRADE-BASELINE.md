# Upgrade Baseline (before V2, 2026-12-24)

A record of the instruction system before the upgrade. Not an instruction. Original file: `docs/qa-agent/backup/CLAUDE_before_V2_2026-12-24.md` (174 lines, SHA-256 starts with 8775ba71). Other changed files: git commit 32862db.

## 1. Sections of the original CLAUDE.md

| No | Section | Lines |
|---|---|---|
| 1 | MAIN RULE: never save a Bug on Azure DevOps | 3 to 10 |
| 2 | QA daily dashboard: Rule 1 log in the same step, Rule 2 IDs and approval, Rule 3 sync, commands | 12 to 60 |
| 3 | Release regression plan | 62 to 70 |
| 4 | QA Database Reference, with the screenshot rules | 72 to 78 |
| 5 | Permanent QA standards, 1 to 7 | 80 to 92 |
| 6 | Executive Summary check | 94 to 100 |
| 7 | Stock quantity check | 102 to 108 |
| 8 | QA Task layout | 110 to 116 |
| 9 | Bug text | 118 to 124 |
| 10 | Bug videos | 126 to 134 |
| 11 | Story test reports | 136 to 149 |
| 12 | New story workflow and Complete Scenario Coverage | 151 to 174 |

## 2. Rules that must not change

1. Only the user saves bugs.
2. No invented IDs; no DevOps work item without approval; test cases uploaded only after approval.
3. Everything on DevOps is logged on the dashboard in the same step; DevOps decides the status.
4. Real evidence only; no Pass without evidence; the result rules of standard 7.
5. UI and SQL Server verification; one SQL file per story; queries are never deleted; both indexes kept current.
6. Screenshot caption, raw original, first-run rule of the Test Case images.
7. Executive Summary check and Stock quantity check after every transaction.
8. QA Task layout, bug text, bug video, two PDF reports.
9. Complete Scenario Coverage; order of the new story workflow.
10. Every tested story joins the regression plan; suites change only with approval.

## 3. Workflows that existed

| Workflow | Where |
|---|---|
| New story, six steps | CLAUDE.md, one long paragraph |
| Release day runbook | `docs/regression/Regression_Plan.md` section 13 |
| Regression case order, two rounds | `docs/regression/flow/Regression_Flow.md` |
| Adding a story to the regression plan | Regression plan section 11 |
| Bug retest | Only single sentences in several places |
| Final delivery | Only standard 6 |

## 4. Scripts and dependencies

| Item | Path | Note |
|---|---|---|
| SessionStart hook | .claude/settings.json | Runs the dashboard sync, hides its error output, always ends without an error |
| Dashboard | `dashboard/server.js`, `dashboard/lib/store.js`, `dashboard/scripts/log.js` | Two PowerShell scripts read DevOps |
| Daily backup | `scripts/auto-push.ps1` | Commits and pushes the whole repository every day at 17:00 |
| Regression reports | `docs/regression/reporting/build_reports.py` | Inputs per run |
| Regression order | `docs/regression/flow/build_flow.py` | |
| MAC1, SSMS and video helpers | `docs/regression/runs/helpers/` | |
| Story reports | `docs/closing-day/build_us432_report.py`, `docs/closing-day/report-v1/` | Read DevOps live |
| Bug text | `docs/closing-day/bug-drafts/build_bug_drafts_v2.py` | |
| QA Task | `docs/payment-methods/Task2479_Build_v4.py` | |
| Trainee guide | `docs/training/guide/` | |

No existing script reads the text of CLAUDE.md. Three scripts name it in comments or texts only.

## 5. Gaps

1. No action classes; standing approvals were only in memory notes.
2. No order of sources and no procedure for conflicts.
3. No risk classes; exploratory testing was not described.
4. No rule for a database outage, except a memory note.
5. No fixed state file. US-432 has a run log written by hand.
6. No search for duplicates before a draft; `log.js add` accepts duplicates.
7. No bug retest and no final delivery workflow.
8. No check of links and paths in the instructions.

## 6. Conflicts and unclear points found

| No | Finding | Solved in V2 |
|---|---|---|
| 6.1 | Rule 3 had two points with number 4 | Numbered 4, 5, 6 |
| 6.2 | Rule 3 point 5: two sentences had run together ("never added as my task and refreshes the QA team snapshot") | Split into two sentences, checked against `dashboard/lib/store.js` |
| 6.3 | A memory note said that a clear "save it" counts as approval to save a bug; the MAIN RULE says never | Note corrected |
| 6.4 | Regression plan 13.4 describes an earlier way to build the business report; the later decision is the reporting system | Note added in 13.4 |
| 6.5 | Database README allowed UPDATE and DELETE in QA without naming an approval | Approval added |
| 6.6 | Two memory notes differed on sqlcmd or SSMS | SSMS is the evidence, note corrected |
| 6.7 | Standard 7 needs evidence for Passed, regression plan 12.16 allows device cases without it | Kept as the only named exception |
| 6.8 | "Never create a work item without approval" next to a standing approval for Test Run uploads | Standing approvals listed in CLAUDE.md section 2 |
| 6.9 | `docs/README.md` puts stories under a product folder, newer stories lie directly under `docs/` | Not changed, user decision |
| 6.10 | A second, empty QA-Database-Reference folder under docs (removed 2026-12-27) (empty Story-Index.md and empty folders) beside the real library in the root | Not changed, user decision |
