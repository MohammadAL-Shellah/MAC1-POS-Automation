# Instruction Index

Read when changing the instruction system. The table "What to read and when" is in CLAUDE.md section 3 and is not repeated here.

## 1. Files

| File | Holds | Kind |
|---|---|---|
| `CLAUDE.md` | Global rules, authorization, triggers, daily commands, transaction checks | Loaded in every session |
| [AUTONOMOUS-BEHAVIOR.md](AUTONOMOUS-BEHAVIOR.md) | How to act, unexpected situations, exploratory testing | Instruction |
| [SOURCE-OF-TRUTH.md](SOURCE-OF-TRUTH.md) | Order of sources, conflicts, certainty | Instruction |
| [RISK-BASED-TESTING.md](RISK-BASED-TESTING.md) | Risk classes and risk table | Instruction |
| [DATA-SAFETY.md](DATA-SAFETY.md) | SQL rules, context check, credentials, DB outage | Instruction |
| [TEST-DATA-MANAGEMENT.md](TEST-DATA-MANAGEMENT.md) | Test data rules and list | Instruction |
| [SESSION-CONTINUITY.md](SESSION-CONTINUITY.md) | State file, resume, differences | Instruction |
| [DEFECT-MANAGEMENT.md](DEFECT-MANAGEMENT.md) | Investigation, duplicates, classes, bug videos | Instruction |
| [EVIDENCE-STANDARDS.md](EVIDENCE-STANDARDS.md) | Queries, screenshots, knowledge base | Instruction |
| [EVIDENCE-QUALITY-GATE.md](EVIDENCE-QUALITY-GATE.md) | Conditions for Passed, result table, check before a report | Instruction |
| [FINAL-DELIVERY-CHECKLIST.md](FINAL-DELIVERY-CHECKLIST.md) | 20 checks, numbers, recommendation | Checklist |
| [DASHBOARD-GOVERNANCE.md](DASHBOARD-GOVERNANCE.md) | Sync details, safeguards, differences | Instruction |
| `docs/workflows/` | New story, bug retest, release regression, final delivery | Workflow |
| `docs/qa-templates/` | Bug, QA Task, story report, test case, execution state | Template |
| [tools/check_instructions.js](tools/check_instructions.js) | Checks paths, links, loops, main rules | Read-only script |
| [UPGRADE-BASELINE.md](UPGRADE-BASELINE.md), [UPGRADE-VALIDATION-REPORT.md](UPGRADE-VALIDATION-REPORT.md), `docs/qa-agent/backup/` | Record of the V2 upgrade | Archive, not instructions |

## 2. Existing documents that stay the source for their subject

| Subject | Document |
|---|---|
| Regression levels, cases, exclusions, runbook, run record | `docs/regression/Regression_Plan.md` |
| Regression case order and preparation | `docs/regression/flow/Regression_Flow.md` |
| Regression reports | `docs/regression/reporting/README.md` |
| Query format and library | `QA-Database-Reference/README.md` |
| Verified relationships | `QA-Database-Reference/Relationship-Knowledge-Base.md` |
| Connections between screens, tables and stories | `QA-Database-Reference/System-Map.md` |
| Work Order cases | `docs/workorder/WO_Test_Cases.md` |
| Folder layout of the documents | `docs/README.md` |
| Trainee guide | `docs/training/guide/README.md` |

## 3. Rules for changes

1. One rule has one full text. Other files point to it.
2. A global or safety rule goes to CLAUDE.md, a detail to its detailed file. Keep CLAUDE.md under 200 lines.
3. A rule agreed with the user is removed or weakened only with the user's approval. Add the date to a new rule.
4. Links go down only: CLAUDE.md, then workflows, then qa-agent, then templates. A file names CLAUDE.md in plain text, not as a link, so there are no loops.
5. Do not use the @path import of Claude Code for these files: it would load them in every session.
6. A new file gets a row here and a trigger in CLAUDE.md.
7. After every change run `node docs/qa-agent/tools/check_instructions.js`.
