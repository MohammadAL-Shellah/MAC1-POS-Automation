# Regression reporting system (QA Technical + Business Release)

One validated dataset per run, two reports from it. Read only: nothing changes run data, Azure DevOps or SQL.

| Step | Command |
|---|---|
| 1. Export DevOps sources (read only) | `powershell -File Export-RunSources.ps1 -RunId <ID>` |
| 2. Fill the run inputs | `runs/<ID>/run.json`, `findings.json`, `dbchecks.json`, `reconciliation.json` (copy the Run 90 files as the model) |
| 3. Build | `python build_reports.py <ID>` |
| Self-test (synthetic data only) | `python build_reports.py --selftest` |

Outputs: `runs/<ID>/out/` with a new version each build (never overwrites): `Reporting_Dataset_Run_<ID>_vN.json`, `QA_Technical_Report_Run_<ID>_vN.html/.pdf`, `Business_Release_Report_Run_<ID>_vN.html/.pdf`.

Rules built in: Executed = Passed + Failed + Inconclusive + Blocked; Deferred = planned but not executed (results of earlier runs are Historical and counted as Deferred); Planned = Executed + Deferred is validated; pass rate = Passed / Executed; coverage = Executed / Planned; run record is primary, DevOps secondary, differences shown as Source Conflict; missing values shown as Not Recorded / Not Verified, never zero; Mode B never claims database verification; card numbers are withheld from the reports; the release decision comes only from `releaseCriteria` in run.json.
