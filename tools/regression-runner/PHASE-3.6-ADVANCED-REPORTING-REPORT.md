# Phase 3.6: Advanced QA Reporting and Quality Intelligence, Report

| Item | Value |
|---|---|
| Date | 2026-12-19 |
| Status | Implemented; tested with **simulated** exploration data and one real run folder (read only) |
| New file | `app/lib/Quality.ps1` (`New-RRQuality`) |
| Changed | `app/server.ps1` (route `GET /api/run/quality`), `app/lib/WordReport.ps1` (PDF section 4d), `app/web/app.js` (Finish card and HTML section 8d) |

## 1. One source for both reports

`New-RRQuality <run folder>` reads these files and returns one object:

1. `run.json`
2. `auto\explore.json`
3. `auto\intel.jsonl`
4. The knowledge view of the PC

Both reports take their figures from this object:

| Report | How it gets the object |
|---|---|
| HTML report and the Finish card | Through `/api/run/quality` |
| PDF report | Directly |

So they show the same figures. U36-04 and Q36-11 check this: the same counted texts are found in both.

## 2. Content

| No | Requirement | Part of the report |
|---|---|---|
| 1 | Test case results | Results and their basis: cases with a result, automatic or manual, per outcome (Passed and Passed on UI, DB Not Verified apart) |
| 2 | Exploration results | Actions run, skipped, isolated; findings per class |
| 3, 4 | Explored screens, coverage, unvisited areas | "n of m catalog scenarios explored on build B on this PC (measured)"; the list not explored with related cases; areas without actions and the 7 excluded areas with reasons |
| 5 to 9 | Defects, unexpected, risks, observations, not verified | Exploration findings table: Verified defects, Unexpected Behavior, Potential Risks, Unverified observations |
| 10 | Duplicates and known issues | Known (qa-rules.json), duplicate of another run, seen before on this PC, new |
| 11 | Recovery and success rate | "n of m recovery attempts recovered and verified", outcomes, refused repeats, the attempts table; second chances and data risks of the cases |
| 12 | Failed and blocked | Scenarios not run with reason, isolated areas; cases Failed, Blocked, Needs investigation in the recommendations |
| 13 | Evidence quality | Expected screenshots checked on disk, each missing one named; cases passed without a screenshot |
| 14 | Decision log | Every scenario and recovery with its decision and reason |
| 15 | Knowledge reuse and learning | Skipped as explored, known findings, seen before, new and updated entries, screen changes, contradictions, findings not reproduced; knowledge status per kind |
| 16 | Confidence explained | A table of what each class and level means |
| 17 | Health and stability | Duration, stop reason, recoveries, not responding, session checks and pauses, second chances, data risks, records per class |
| 18 | Risk-based recommendations | Each one names the counted fact it comes from, sorted by priority |

## 3. Honest figures

1. **Counted figures only:** every figure is counted from the files. The only "rates" are written "n of m".
2. **No percentage:** no percentage of MAC1 coverage is given. Coverage counts the approved catalog only, and the report says so.
3. **Simulation:** an exploration run on a simulation is labelled SIMULATION (not real MAC1), in red. Its first recommendation is to repeat it on the real MAC1.
4. **A run without exploration** has no exploration, coverage or knowledge part. Only its test case results are shown (Q36-12, real run 1739, read only).
5. **Separate rows:** test case results and exploration findings are always in separate rows, each with its basis.

## 4. Tests

| Test | Kind | Result |
|---|---|---|
| Q36-01 to Q36-10: basis, coverage without percentage, recovery counts, evidence on disk, a missing screenshot reported, recommendations from facts, duplicates, decision log, knowledge, health | Simulated exploration data | Passed |
| Q36-11: PDF body has section 4d with the same texts as the object | Simulated data, real PDF build (Edge) | Passed |
| Q36-12: run without exploration claims no coverage | Real run folder, read only | Passed |
| U36-01 to U36-07: route, Finish card (SIMULATION label), separate rows, HTML 8d same texts, all parts present, PDF builds, no page error | Browser, simulated data | Passed |

Evidence:

1. **Reports:**
   - `test-evidence/phase3b/T-3b_ui_finish_quality.png`
   - `T-3b_pdf_quality.pdf`
   - `T-3b_pdf_quality_from_page.pdf`
2. **Data and results:**
   - `T-3b_sim_quality_unknown_dialog.json`
   - `T-3b_ui-tests.json`

## 5. Limitations

1. **Decision log:** the table is limited to 200 rows in the data, and to 60 rows in the PDF.
2. **Knowledge of the server's PC:** the HTML report shows the knowledge view of the PC that runs the server. A run folder copied from another PC shows its own exploration data, but this PC's knowledge.
3. **Cases passed without a screenshot:** counts results that have no attached screenshot. Results of mode B that rely on screen checks only are counted too.
4. **Not run on the real MAC1:** no report of an exploration on the real MAC1 exists yet.
