# QA Task Template

## 1. Layout (fixed, agreed 2026-12-08)

Every QA Task (child of the story) is written in English in this order, always:
1. Summary box with tables at the top ("QA Summary: Story ..."): 1. Execution info (story, build, date, tester, environment, test cases, Test Runs with links, type of check, database, regression), 2. Results table per test case group (cases, passed, failed, not run, total), 3. Findings (bug links with the failed case and severity), 4. Notes and questions, 5. Not run yet (case and what is missing), Recommendation, 6. Details per story line.
2. Then the story text line by line (every field row of a story table becomes its own line). Under every line: a block `QA: TC-xx (ID) Title: Result (colour), build, run. note`, followed directly by that line's own screenshots, "System (UI): name" and "Database (SSMS): name" (the test case attachments). A repeated case says "(details above)" but still shows the screenshot of that line.
3. Integration checks that are not story lines go in a last section in the same QA block format.
Reference: Task 2479 (rev 16, 2026-12-10), builder docs/payment-methods/Task2479_Build_v4.py (summary tables and line-by-line body in one script; a case whose scope changed shows its old evidence as "evidence of <date>, before the scope change").

## 2. Working rules

1. Before the first change to a Task, ask the user for approval for that story, and save a backup of the current description next to the builder.
2. Copy the builder to the story folder and change the texts. Do not edit the files of story 2469.
3. The counts are read from the Test Run, not typed from memory.
4. A struck-out story line gets "Not Applicable, struck out in the story" and no result.
5. After saving, read the Task back and check that all images load.

## 3. Order of the Task

```
QA Summary: Story <ID> <title>
  1. Execution info       story, build, date, tester, environment, test cases, Test Runs (links), type of check, database, regression
  2. Results              table per test case group: cases, passed, failed, not run, total
  3. Findings             bug link, failed case, severity
  4. Notes and questions
  5. Not run yet          case, what is missing
  Recommendation
  6. Details per story line (pointer to the part below)
Story text, line by line  a QA block under every line
Integration checks        checks that are not story lines, same QA block
```

## 4. QA block under a story line

```
QA: TC-xx (<ID>) <Title>: <Result in its colour>, build <build>, run <run>. <one-line note>
System (UI): <screenshot name>
[image]
Database (SSMS): <screenshot name>
[image]
```
