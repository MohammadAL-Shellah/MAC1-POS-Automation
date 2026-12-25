# Test Case Template

Model: `docs/closing-day/US-432_Closing_Day_Test_Cases.md`. Coverage rules: `docs/workflows/NEW-STORY-WORKFLOW.md` section 3. Upload to DevOps only after approval.

## 1. Rules

1. Related cases stand together in a logical flow, not in the order of the story sections. Each case names its story section.
2. The expected result stands only on the last step, with the results in step order.
3. The expected result has a source of level 1 to 3. Without one: open question, and the case waits.
4. Labels are written as on the current build.
5. Steps name the data by its property ("one pending Work Order") unless a fixed record is needed.
6. No password or PIN in a case. Write "(.env)".
7. No two cases that prove the same thing.

## 2. File layout

Header table (target, DevOps plan and suite, build of the labels, SQL file, open questions), case list, coverage matrix, coverage summary (Covered, Not Applicable, Not Tested with reasons), cases.

| ID | DevOps | Title | Story section | Category | Risk | Open question |
|---|---|---|---|---|---|---|

Coverage matrix, one row per Acceptance Criterion, business rule and validation:

| AC, rule or validation | Test cases | Status (Covered, Not Applicable, Not Tested) | Reason |
|---|---|---|---|

Scenario categories, checked for every operation:

| Operation | Positive | Negative | Boundary | Alternative | State and lifecycle | Integration | Failure and recovery | Data integrity |
|---|---|---|---|---|---|---|---|---|

## 3. Case

```
#### TC-<PREFIX>-<NNN> (<DevOps ID, empty until uploaded>): <Title>

Section <story section>. Category <Positive, Negative, Boundary, Alternative, State, Integration, Failure, Data integrity>.
Risk <Critical, High, Medium, Low>. Source <AC, rule or question ID>.
DB check: <tables and what must match, or "no DB impact" with the reason>. Depends on <question or case>.

Preconditions: <state, data, user and permission>

| # | Action | Expected result |
|---|---|---|
| 1 | <action> |  |
| 2 | <action> |  |
| 3 | <last action, with the checks> | <all expected results in step order> |
```
