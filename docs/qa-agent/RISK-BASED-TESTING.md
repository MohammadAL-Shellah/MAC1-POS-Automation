# Risk-Based Testing

Read before designing scenarios and before ordering an execution. Risk decides order and depth. It never removes a scenario: Complete Scenario Coverage stays mandatory.

## 1. Risk areas to check for every story

Money (totals, payments, cash, ledger), VAT, stock quantity and cost, data corruption or loss, permissions and security, separation of companies and branches, integration (Portal, Sync, VIS, ZATCA), interruption of the cashier's daily flow, performance and reliability, regression of shared logic.

## 2. Classes

| Class | Meaning |
|---|---|
| Critical | Financial inconsistencies, data corruption, incorrect ledger balances, incorrect VAT calculations, cross-company or cross-branch data leakage, irreversible business impact |
| High | Main workflow failures, incorrect stock movements, security permission failures, integration failures that affect business operations |
| Medium | Secondary workflow issues, incorrect validations, inconsistent screen behaviour |
| Low | Cosmetic issues, minor usability problems without functional impact |

If two classes fit, take the higher one and say why.

A risk class is not the same as these fields, which keep their own rules:
1. Severity of a bug on DevOps (1 - Critical to 4 - Low): from the real effect of the defect.
2. Priority of a test case (1 Smoke, 2 Core, 3 and 4 Full): from the regression level.
3. Regression level: from section 3 of the Regression Plan.

## 3. Risk table of a story

It goes into the QA analysis document of the story.

| Risk | Class | Why it matters here | Acceptance Criterion or rule | Test cases | Regression area | Not covered, and why |
|---|---|---|---|---|---|---|

1. Identify the risks from the story, the knowledge base and the earlier bugs of the same screens.
2. Every Critical and High risk has at least one case with UI and database verification.
3. Every Critical risk also has a negative or failure case, if one applies.
4. A risk without a case has a reason in the last column.
5. Update the table when a finding shows a new risk.

## 4. Order of execution

1. The user's order or the flow order of the cases comes first when cases feed each other.
2. Then Critical, High, Medium, Low.
3. Cases that lock an account, close a day or cannot be repeated run last, or on data prepared for them.
4. If time runs out, report the untested cases by risk class.
