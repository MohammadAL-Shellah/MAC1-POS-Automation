# Final Delivery Checklist

Used by `docs/workflows/FINAL-DELIVERY-WORKFLOW.md`. Copy the table into the QA document of the story and fill it with real values. "Done" needs a number, a link or a file name.

| No | Check | How to check | Done, or open with reason |
|---|---|---|---|
| 1 | Acceptance Criteria coverage | Each criterion has cases in the coverage matrix | |
| 2 | Complete Scenario Coverage | Each scenario is Covered, Not Applicable or Not Tested, with a reason | |
| 3 | Execution results | Each case has its latest result, build and run | |
| 4 | Bug drafts, open and closed | `log.js open`, and bugs of the story on DevOps | |
| 5 | Business questions | Open and answered; answers applied to the cases | |
| 6 | Blockers | Resolved, or in the report | |
| 7 | UI evidence | [EVIDENCE-QUALITY-GATE.md](EVIDENCE-QUALITY-GATE.md) section 3 | |
| 8 | Database evidence | Query status in the SQL file, `QA-Database-Reference/ALL-QUERIES-INDEX.md` and `QA-Database-Reference/Story-Index.md` | |
| 9 | Knowledge base | Verified relationships in section 3 or 4, the others in section 5 | |
| 10 | Regression plan | Section 11 steps done, counts updated | |
| 11 | Test Run | Read back from DevOps: outcomes, comments, attachments | |
| 12 | QA Task | All story lines have a QA block; summary counts equal the Test Run | |
| 13 | Dashboard | Sync succeeded; `node dashboard/scripts/check.js` has no open finding for the story | |
| 14 | Two PDF reports and the Bug Drafts PDF | All built, reports at most 10 pages, every page looked at, drafts equal to the dashboard | |
| 15 | Same numbers everywhere | Section 1 below | |
| 16 | Evidence can be opened | Links and files opened, not only listed | |
| 17 | Unverified items and risks | Listed in both reports | |
| 18 | Test data | List complete, settings and permissions restored | |
| 19 | Execution state file | Updated, next action written | |
| 20 | Trainee guide | If the story changes what a trainee sees: `docs/training/guide/README.md` | |

## 1. Numbers to compare

Total, Passed, Failed, Needs Investigation, Blocked, Not Tested, build, dates, number of open drafts, number of open questions: in the Test Runs, dashboard, QA Task, summary report, detailed report and (for the drafts) the Bug Drafts PDF. The Test Runs decide the results, the dashboard decides drafts and questions.

Total = Passed + Failed + Needs Investigation + Blocked + Not Tested. A case that ran more than once counts once, with its latest valid result.

## 2. Recommendation

| Recommendation | Only when |
|---|---|
| Passed | All cases of Critical and High risk are Passed with evidence, no open confirmed defect of severity 1 or 2, no important item unverified. Smaller open defects and points that the user accepted are named one by one |
| Partially Verified | Important checks are missing. Name them |
| Failed | A confirmed defect breaks an Acceptance Criterion or the main flow |
| Blocked or Needs Clarification | The decision depends on an environment, permission or business answer |

The decision on the release is made by the user. The recommendation never sounds better than the results.
