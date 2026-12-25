# Release Regression Workflow

Read when the user says "run regression" or a release must be accepted. The runbook is section 13 of `docs/regression/Regression_Plan.md` and the case order is `docs/regression/flow/Regression_Flow.md`. This file adds the checks around them and does not replace them.

## 1. Before the run

1. Build: MAC1 from About, the Portal version, the environment. If the build is not the one to be released, stop and ask.
2. Context: company, branch, database ([DATA-SAFETY.md](../qa-agent/DATA-SAFETY.md) section 2).
3. Scope: Smoke, Core or Full as in section 2 of the plan. Full only when the user asks.
4. Changes since the last release: closed bugs, new stories, changed scope. Every closed bug has its retest in Core; if not, tell the user before the run.
5. Risk: mark the cases that touch the changed areas ([RISK-BASED-TESTING.md](../qa-agent/RISK-BASED-TESTING.md)). They get extra attention. The flow order stays.
6. Prepare the data of section 3 of the flow file, and report what is missing before the start.
7. One Test Run for the whole release. Create it once, log it, and create the state file of the run.

## 2. During the run

1. Round 1 is Smoke. Any failure: stop, report the build as rejected, do not start round 2.
2. Round 2 as in section 13.2 of the plan. A Critical or High failure is reported to the user at once.
3. Evidence and result per case as in [EVIDENCE-QUALITY-GATE.md](../qa-agent/EVIDENCE-QUALITY-GATE.md), with its one agreed exception for missing devices.
4. Update the state file after every stage of the flow. A run over two days continues in the same Test Run.
5. Results of earlier runs are Historical and are not counted.
6. A failure: repeat once, check the build, look for a known bug, then [DEFECT-MANAGEMENT.md](../qa-agent/DEFECT-MANAGEMENT.md). Drafts only.
7. A build that changes during the run: stop and ask whether to go on or start again.
8. Lockout cases run last and never with the run user.

## 3. Close

1. Read the Test Run back: no executed result without attachments.
2. Update the run record (section 9 of the plan), section 8 (Excluded) and the dashboard.
3. Build the reports only with the reporting system: `docs/regression/reporting/README.md`. It makes the QA Technical, the Business Release and the Release Email report. Attach them to the Test Run.
4. Give the recommendation, Go, Go with conditions or No-Go, with its reason, the failed and unverified cases by risk, and the known failures. The user decides.
5. Propose changes of the plan (new cases, cases to retire). Suites change only with approval.
