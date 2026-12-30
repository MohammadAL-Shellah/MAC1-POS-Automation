# New Story Workflow

Read when the user gives a new story ID. Follow the steps in order without being asked for each one.

## 1. Agreed order (2026-11-21)

When the user gives a new story ID, follow in order: 1) read it on DevOps, log it on the dashboard, read the knowledge base, raise business questions; 2) create its SQL file, screenshot folder and Story-Index row, map screens to tables, analyse regression impact; 3) write test cases in a logical flow, covering for every operation the happy path plus negative and boundary cases (empty or invalid data, minimum and maximum limits, duplicates and existing data, permissions and blocking an unauthorised user, cancel and undo, failure while saving or on connection loss) and integration cases (when the operation affects another screen, module or external service, test the data transfer and the resulting effect, not only the main screen); upload only after approval; 4) execute with the build from About, including the negative, boundary and integration cases, UI + DB evidence per case (query written in the story SQL file, readable style, run from that file), results per standard 7, bugs as drafts; 5) Test Run with screenshots, Test Case reference images, QA Task annotated, dashboard and query indexes updated; 6) add to the regression plan and write the final report as the two PDFs of "Story test reports".

The steps below keep this order and add the V2 checks. Approval points: before the test cases are uploaded, before the first change of a QA Task, and for everything Restricted in CLAUDE.md section 2.

## 2. Steps

### Step 1. Start
1. Read the story as in [SOURCE-OF-TRUTH.md](../qa-agent/SOURCE-OF-TRUTH.md) section 2, including the Development field.
2. Log the story on the dashboard.
3. Look in `docs/` and in the indexes for earlier work on the same screens.
4. Read `QA-Database-Reference/Relationship-Knowledge-Base.md` and list the entries to re-validate.
5. Compare the sources. Log business questions for conflicts and gaps.
6. Check the missing connections (user rule, 2026-12-30, mandatory for every new story):
   - Run `python QA-Database-Reference/system-map/impact.py story <ID>` and read `QA-Database-Reference/System-Map.md`.
   - Read the whole story myself against each line. The tool only searches for words: its lines are points to check, not defects, and it can miss a connection.
   - Tell the user which connected screens, tables, settings and permissions the story does not mention, and why each one matters. Do this before the test cases are written.
   - Log an unclear point as a business question. Use the confirmed connections in the regression impact and in the integration cases.
   - Add every new connection found during the story to `QA-Database-Reference/system-map/links.json`.
7. Create the execution state file ([EXECUTION-STATE-TEMPLATE.md](../qa-templates/EXECUTION-STATE-TEMPLATE.md)).

### Step 2. Prepare
1. Create the story's own SQL file `QA-Database-Reference/Database-Queries/US-<ID>-<Name>.sql`, the screenshot folder `QA-Database-Reference/Screenshots/US-<ID>-<Name>/` and the row in `QA-Database-Reference/Story-Index.md`. Rules: [EVIDENCE-STANDARDS.md](../qa-agent/EVIDENCE-STANDARDS.md) section 1.
2. Map screens, actions and tables from metadata (Permanent QA standard 2).
3. Make the risk table ([RISK-BASED-TESTING.md](../qa-agent/RISK-BASED-TESTING.md)).
4. Regression impact: related modules, shared logic, affected tables, dependent workflows, integrations, screens that use the same data. Choose the regression cases and write each exclusion with its reason.
5. Plan the test data ([TEST-DATA-MANAGEMENT.md](../qa-agent/TEST-DATA-MANAGEMENT.md)), first the data that can be used only once.

### Step 3. Test cases
1. Analyse all scenarios with section 3 of this file.
2. Write the cases ([TEST-CASE-TEMPLATE.md](../qa-templates/TEST-CASE-TEMPLATE.md)) and link them to the risks.
3. Plan the explorations ([AUTONOMOUS-BEHAVIOR.md](../qa-agent/AUTONOMOUS-BEHAVIOR.md) section 5).
4. Show the user the cases with the coverage summary: covered, excluded and why, still unclear.
5. Upload only after approval, then log with the real IDs (sync after a batch).

### Step 4. Execute
1. Read the build, check the context ([DATA-SAFETY.md](../qa-agent/DATA-SAFETY.md) section 2), and prepare the data.
2. Execute as in [AUTONOMOUS-BEHAVIOR.md](../qa-agent/AUTONOMOUS-BEHAVIOR.md): UI and database evidence per case ([EVIDENCE-STANDARDS.md](../qa-agent/EVIDENCE-STANDARDS.md)).
3. Every query goes into the story SQL file first and is added at once to `QA-Database-Reference/ALL-QUERIES-INDEX.md` and `QA-Database-Reference/Story-Index.md` (mandatory, not left for the end).
4. After every transaction: Executive Summary check and Stock quantity check (CLAUDE.md section 5).
5. Set the result with [EVIDENCE-QUALITY-GATE.md](../qa-agent/EVIDENCE-QUALITY-GATE.md).
6. Possible defects: [DEFECT-MANAGEMENT.md](../qa-agent/DEFECT-MANAGEMENT.md). Drafts only.
7. Run the planned explorations inside their limits.
8. Update the state file at each milestone.

### Step 5. DevOps
1. Create the Test Run, set the outcomes, attach the screenshots, and read it back.
2. Attach reference images to the Test Cases by the first-run rule.
3. Log the run on the dashboard with its real counts.
4. Build the QA Task ([QA-TASK-TEMPLATE.md](../qa-templates/QA-TASK-TEMPLATE.md)) after approval: ask once per story, before the first change of its QA Task.
5. Check that no query is missing in the two indexes, and update the knowledge base.

### Step 6. Close
1. Add the story to the regression plan (section 11 of the plan) and tell the user what was added.
2. Follow [FINAL-DELIVERY-WORKFLOW.md](FINAL-DELIVERY-WORKFLOW.md), including the two PDF reports and the Bug Drafts PDF.

## 3. Complete Scenario Coverage (mandatory, added 2026-11-21)

Before writing test cases, analyse every operation, Acceptance Criterion, validation, business rule, state transition and dependency of the story. Do not stop at the categories below; derive all applicable scenarios from the real requirements and system behaviour.

For each operation consider:
1. Positive: valid inputs, successful operations, expected state transitions, completion.
2. Negative: invalid inputs, missing required data, validation failures, unauthorised access, duplicate records, rejected operations.
3. Boundary: minimum and maximum values, empty values, limits, date and numeric boundaries, special characters.
4. Alternative: other valid paths, optional fields, different configurations, supported user choices.
5. State and lifecycle: valid and invalid status transitions, repeated operations, cancel, reopen, edit, delete.
6. Integration: data propagation and business impact across related screens, modules, tables and external services.
7. Failure and recovery: save failures, network interruptions, timeouts, partial failures, retries, recovery.
8. Data integrity: successful and failed operations leave no unexpected, duplicate, missing or inconsistent data.

Coverage requirements:
- Map every Acceptance Criterion, business rule and validation to one or more test cases (coverage matrix).
- Never invent scenarios or expected results without requirement or confirmed behaviour; unclear behaviour becomes a Business Question and waits.
- Mark every scenario Covered, Not Applicable (reason) or Not Tested (reason). Never claim complete coverage while a relevant scenario is untested or unresolved.
- No unnecessary duplicate test cases.
- Before asking for approval of the test cases, give a coverage summary: covered, excluded and why, still unclear.
