# Phase 3: Final Integration Report (3.1 to 3.6)

| Item | Value |
|---|---|
| Date | 2026-12-19 |
| Scope | Phase 3.1 Application Understanding, 3.2 Autonomous Exploration, 3.3 Intelligent QA Decisions, 3.4 Smart Recovery, 3.5 QA Knowledge and Learning, 3.6 Advanced QA Reporting |
| Status | All six components implemented and integrated. Tested by simulation. Two parts verified on the real MAC1 (screen understanding read-only, and the cross-tab tour of the five dashboard tabs). Everything else is **Pending Verification** on the real MAC1 |
| Not done, as instructed | No ZIP, no distribution, no Phase 4, no live exploration session, no full Mode A or Mode B run |

Detailed reports:

1. `PHASE-3.1-APPLICATION-UNDERSTANDING-REPORT.md`
2. `PHASE-3.2-AUTONOMOUS-EXPLORATION-REPORT.md` (its section 6 covers the cross-tab tour and the live tour)
3. `PHASE-3.3-INTELLIGENT-QA-DECISION-REPORT.md`
4. `PHASE-3.4-SMART-RECOVERY-REPORT.md`
5. `PHASE-3.5-QA-KNOWLEDGE-REPORT.md`
6. `PHASE-3.6-ADVANCED-REPORTING-REPORT.md`
7. `PHASE-3-COMBINED-IMPLEMENTATION-REPORT.md` (3.1 to 3.3)

## 1. Architecture

```
                 Page (app.js)  --  Server (server.ps1, HttpListener, this PC only)
                        |                       |
        Explore MAC1 (safe) button     /api/explore/start, /api/explore/result, /api/run/quality, /api/run/pdf
                        |                       |
                 auto/Explore-Run.ps1 (own process; RRNoDb always on; MAC1 must already be open)
                        |
   +--------------------+-------------------------------------------------------------+
   | 3.1 Understand.ps1   state, screen id (catalog signatures, learned screens), elements |
   | 3.2 Explore.ps1      cross-tab tour, catalog scenarios, the way back, limits          |
   | 3.3 Decide.ps1       before: continue/wait/recover/skip/stop; after: QA rules, classes |
   | 3.4 SmartRecovery.ps1  cause -> one strategy -> verify -> outcome; isolate or stop    |
   | 3.5 Knowledge.ps1    knowledge.json: screens, paths, scenarios, findings, behaviour    |
   +--------------------+-------------------------------------------------------------+
                        |  records: auto/intel.jsonl + auto/intel/*.png ; result: auto/explore.json
                        v
   3.6 lib/Quality.ps1 (New-RRQuality)  ->  Finish card, HTML section 8d, PDF section 4d
   Phase 2 underneath: Intel.ps1 (records), Dialogs.ps1 (exact message rules), Session.ps1
   (company and branch), Recovery.ps1 (cases only), Mac1.ps1 / Mac1Screens.ps1 (UI Automation and clicks)
   Data: screen-catalog.json (screens, approved actions, exclusions), qa-rules.json (rules with sources,
   cross-tab figures, known findings), dialog-rules.json (message rules)
```

**Unchanged:** the automatic test cases (`Run-Auto.ps1`) run independently, as before. They load only the Phase 2 engines and never the exploration.

## 2. Implemented capabilities

| Component | Capabilities |
|---|---|
| 3.1 Understanding | MAC1 state (Idle, Loading, Blocked, Unexpected, NotResponding, Closed), screen id with confidence and evidence, overlays, buttons with group and forbidden flag, fields, tabs, chips, cards, grid, fingerprint, learned screens, expected against actual |
| 3.2 Exploration | Catalog actions only (navigation, filter, input, read); inputs from the screen, never invented; cross-tab tour of the five tabs at start and end; screenshots before and after; the way back; limits of 50 actions and 600 s; skip what was explored on the build |
| 3.3 Decisions | Pre-decisions; QA rules with written sources; five classes; Confirmed Defect only for a requirement, High confidence, reproduced, verified screen; known findings POS-D01 to D09; cross-tab rules |
| 3.4 Recovery | Fixed strategy table; exact message rules; waits for loading and response; one follow-up navigation; verification of screen and header; no blind retry; six outcomes; isolate or stop; every attempt recorded |
| 3.5 Knowledge | One store per PC with five verification levels; duplicates across runs; not-reproduced and seen-again; contradicted catalog; label changes between builds; unexplored areas measured; no sensitive data; never used by decisions |
| 3.6 Reporting | One quality object for HTML and PDF: basis per part, coverage n of m, recovery n of m, evidence on disk, decision log, knowledge, health, confidence explained, recommendations from counted facts |

## 3. How the six components work together

| Step | Component | What happens |
|---|---|---|
| 1. Understand the state | 3.1 | `Get-RRAppState` reads the screen once and names it from the catalog |
| 2. Identify safe opportunities | 3.3 + catalog | `Get-RRPreDecision` allows only catalog actions of the screen, and only if their target is not business or forbidden |
| 3. Explore | 3.2 | The first tour of the five tabs runs, then the scenarios of each screen, with screenshots before and after |
| 4. Analyse | 3.3 | The QA rules check the new state; a failed check is read again; the finding gets its class and is marked known or seen before |
| 5. Recover when safe | 3.4 | On a wait, recover or stop decision, the engine picks one strategy and verifies it; failure isolates the screen or stops |
| 6. Update knowledge | 3.5 | At the end, the session's screens, paths, scenarios, findings and observations go into `knowledge.json` with their basis, and `explore.json` gets the knowledge summary |
| 7. Findings and reports | 3.6 | `New-RRQuality` builds the Finish card, HTML 8d and PDF 4d. A Confirmed Defect becomes a recommendation to prepare a bug draft; a person saves bugs |

The traced example is INT-01 (simulated):

1. **Tour:** an Overview Low stock figure differing from Inventory in both tours gives a Confirmed Defect, with source TC-POS-072.
2. **Knowledge:** the defect is stored under the same fingerprint.
3. **Report:** it shows as a row with the recommendation "Prepare a bug draft for X-INV-COUNTS".

INT-02 traces a recovery inside the same session.

## 4. Files created and modified in Phase 3

| File | 3.1 to 3.3 | 3.4 to 3.6 and the cross-tab work |
|---|---|---|
| `app/auto/smart/Understand.ps1` | new | |
| `app/auto/smart/Decide.ps1` | new | cross-tab figures and checks |
| `app/auto/smart/Explore.ps1` | new | cross-tab tour; smart recovery in all recovery points; isolation; safe start and end; knowledge update |
| `app/auto/smart/SmartRecovery.ps1` | | **new** (3.4) |
| `app/auto/smart/Knowledge.ps1` | | **new** (3.5) |
| `app/lib/Quality.ps1` | | **new** (3.6) |
| `app/auto/Explore-Run.ps1` | new | loads 3.4 and 3.5; 50 actions; screenshot limit 160 |
| `app/auto/smart/Intel.ps1` | exploration class | `smart recovery` class |
| `app/auto/smart/Session.ps1` | | full check proves sign-in by the real menu content (no Log out entry on 1.2.602; found live) |
| `app/auto/Mac1Screens.ps1` | | dashboard tab row up to y 360 (tabs at y 248 on 1.2.602; found live) |
| `app/data/screen-catalog.json` | new | tab global actions; WO info and Cash verified live; Cash signature; `exclusions` |
| `app/data/qa-rules.json` | new | `crossTab` figures and rules; five figures verified live; X-REGISTER business answer |
| `app/server.ps1` | explore routes | `/api/run/quality`; loads Understand, Knowledge, Quality |
| `app/lib/WordReport.ps1` | PDF 4c | PDF 4c tours; PDF **4d** quality intelligence |
| `app/web/app.js` | Explore button, card, HTML 8c | tour tables; **Quality intelligence** card; HTML **8d**; 50 actions text |
| `README.md` | Safe exploration | cross-tab tour, recovery, knowledge, quality |

**Not modified:**

1. `app/data/cases.json`, the test case definitions (INT-03 checks its hash).
2. The flows and `Run-Auto.ps1`.
3. `Recovery.ps1` (Phase 2).
4. `Db.ps1` and every SQL query.

## 5. Automated test results (Phase 3.4 to 3.6, simulated)

`test-evidence/phase3b/FINAL_P3B.txt`: **Passed 50 of 50**.

| Group | Tests | Result |
|---|---|---|
| Smart recovery, one state each | R34-01 to R34-16 | 16 of 16 |
| Recovery inside sessions | I34-01 to I34-04 | 4 of 4 |
| Knowledge | K35-01 to K35-13 with K35-05b | 14 of 14 |
| Quality intelligence | Q36-01 to Q36-12 | 12 of 12 |
| Integration | INT-01 to INT-04 | 4 of 4 |

Page and report test: `T-3b_ui-tests.json`: **Passed 7 of 7**, U36-01 to U36-07, in a browser on simulated data.

## 6. Integration test results

| Test | What it proves | Result |
|---|---|---|
| INT-01 | Understand, Explore, Decide, Knowledge and Quality carry one finding end to end | Passed |
| INT-02 | Recovery inside a session is recorded in the log and in the report, and the session goes on | Passed |
| INT-03 | The test case definitions are not written by any session | Passed |
| INT-04 | No database connection object was created by the sessions or the reports | Passed |
| I34-01 to I34-03 | Exploration plus recovery: continue, stop, isolate with independent scenarios | Passed |
| Q36-11, U36-04 | HTML and PDF show the same counted texts | Passed |

## 7. Existing regression results (after all Phase 3 changes)

`test-evidence/phase3b/FINAL_regression_suites.txt`:

| Suite | Result |
|---|---|
| Phase 3.1 to 3.3 and cross-tab (U31, E32, D33, S33, X33) | Passed 51 of 51 |
| Phase 3.1 to 3.3 page and reports | Passed 10 of 10 |
| Phase 2 step 2.1 | Passed 16 of 16 |
| Phase 2 step 2.2 | Passed 20 of 20 |
| Phase 2 steps 2.3 to 2.6 | Passed 38 of 38 |
| Phase 2 guards on the real functions | 9 of 9 installed, originals unchanged |
| Phase 2 page and reports | Passed 7 of 7 |
| Phase 1 configuration | Passed 36 of 36 |
| Phase 1 page (modes, settings, reports, old run) | Passed 18 of 18 |
| All PowerShell files parse; app.js parses | 0 errors |

No regression found. The test runs created for the page tests were deleted afterwards; the runs of other people and the earlier real runs were not touched.

## 8. Evidence and screenshots

| Folder or file | What it is |
|---|---|
| `test-evidence/phase3b/FINAL_P3B.txt`, `T-3b_tests.json` | Phase 3.4 to 3.6 results (simulation) |
| `T-3b_sim_explore_known_dialog.json`, `T-3b_sim_explore_unknown_dialog.json`, `T-3b_sim_explore_duplicate.json` | Simulated sessions with recoveries, isolation, duplicates |
| `T-3b_sim_knowledge.json` | The knowledge store after the simulated sessions |
| `T-3b_sim_quality_unknown_dialog.json` | A quality object |
| `T-3b_ui_finish_quality.png`, `T-3b_pdf_quality.pdf`, `T-3b_pdf_quality_from_page.pdf` | Finish card and PDF with section 4d (simulated data) |
| `FINAL_regression_suites.txt` | Phase 1 to 3 suites |
| `test-evidence/phase3/live_tour/` | **Real MAC1**, 2026-12-19: five tab screenshots, tab texts, `FINAL_live_tour.txt`, the real menu read |
| `test-evidence/phase3/` | Phase 3.1 to 3.3 evidence and the live Inventory fixture |

## 9. Verified by simulation only

1. Every Smart Recovery strategy and outcome. The input is the saved real dumps of the Server Error dialog, the menu and the work order screen. Everything else is synthetic.
2. Isolation and stopping inside a session.
3. All of the knowledge engine: entries, levels, duplicates, not reproduced, contradictions, label changes.
4. The quality object on exploration data; the reports built from it.
5. Exploration scenarios after a real click: filters, search inputs, Sales.

## 10. Known limitations

1. **Automatic cases:** they keep the Phase 2 recovery and do not write knowledge. Both stay so because `Run-Auto.ps1` and the flows must not change.
2. **Unknown screens:** an unknown screen without the dashboard tabs is no longer left with Back or Esc. The session stops and a person looks.
3. **Restarts and sign-in:** the exploration never restarts MAC1 and never signs in.
4. **Knowledge per PC:** knowledge is per PC; no team sharing.
5. **Coverage:** covers the catalog, the dashboard only. Work order, payment, returns, reports and settings are never explored.
6. **Sales:** the Sales screen is not verified on 1.2.602, because no rows were seen. Its rules give Not Verified until it is.
7. **Search timing:** whether the Inventory search filters while typing on the real MAC1 is not known. The engine reads 1.5 s after typing.

## 11. Remaining technical risks

| Risk | Effect | Mitigation now |
|---|---|---|
| Real MAC1 dialogs differ from the saved dumps (position, unnamed X) | A known message is not matched, so NotSafe and the session stops | Safe direction: nothing pressed; the report shows the stop |
| Busy states of MAC1 that show no progress bar or busy text | A wait is missed, so a check reads too early | The second read before a finding; Not Verified when a figure cannot be read |
| Screen layout changes in a new build (as the tab row at y 248) | Screens are not recognised | Knowledge marks contradictions and label changes for revalidation |
| A session on a busy PC | Clicks paused by the idle guard, the session takes longer | Existing Phase 1 and 2 idle guard |
| Screenshot volume (up to 160 per session) | Disk use per run | Counted; missing evidence is reported |

## 12. Pending verification on the real MAC1

| Feature | Needed |
|---|---|
| A full safe exploration session (scenarios of Inventory and Sales) | One session with the PC free, about 10 minutes |
| Smart recovery of a real message | Happens only when MAC1 shows one; the Server Error and Sync messages are the expected cases |
| Inventory search behaviour (typing, results, way back) | The same session |
| Sales screen with rows (verification of the screen) | A day with invoices |
| Knowledge filled from a real session; duplicates across two real runs | Two sessions |
| Reports of a real exploration (Finish card, HTML 8d, PDF 4d) | After the first session |
| Phase 1 full runs, mode A and mode B | Deferred by the user, unchanged |

Already verified on the real MAC1, on 1.2.602 on 2026-12-19:

1. Screen understanding, read only.
2. The cross-tab tour: five tabs, 21 figures, 11 checks passed.
3. The full session check by the real menu content.
4. The dashboard tab detection at y 248.

## 13. Recommended next steps

1. **Review:** review this report and the four detailed reports.
2. **Live verification session:** with the PC free, run one safe exploration on the real MAC1. Then check all of these:
   - the scenarios;
   - any recovery records;
   - `knowledge.json`;
   - the Finish card, HTML 8d and PDF 4d.
3. **Second session:** run it on the same build, to see the skip of explored scenarios and duplicate detection on real data.
4. **Sales:** verify the Sales screen on a day with invoices.
5. **Later decision:** whether the automatic cases should use the Smart Recovery engine and write knowledge. This would change `Run-Auto.ps1`, so it needs approval.
6. **Packaging:** only after the live verification, decide on a new ZIP for the team.
