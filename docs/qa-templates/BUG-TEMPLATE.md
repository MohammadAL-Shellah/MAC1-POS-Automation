# Bug Template

For local drafts only. The MAIN RULE of CLAUDE.md applies: the user saves the bug, never I.

## 1. Rules (every bug, agreed 2026-12-24)

Every bug draft is written in simple English that a person who does not know the system understands. Reference builder: `docs/closing-day/bug-drafts/build_bug_drafts_v2.py`.
1. Fixed order: Summary, Good to know (words explained), Preconditions, Steps to Reproduce, Expected Result (green), Actual Result (red), a table Expected and Actual when there are numbers, Impact (amber), Environment (version, company, branch, terminal, test date), Test Case (work item ID and title only), Pictures (each with a sentence that explains it), Details for the developer.
2. Document numbers, table and column names and story item numbers go only in "Details for the developer". The title is a plain sentence after "MAC1 - Screen |".
3. Reproducibility (for example 2 of 2) and the video are added only from real attempts. The impact says only what follows from the test result. An expected result without a written rule says "to be confirmed".
4. The text goes to the user as a PDF for review. The MAIN RULE stays: I never save a bug.

## 2. Fields

| Field | Value |
|---|---|
| Title | MAC1 - Screen \| plain sentence |
| Bug Type | Leave empty |
| QA Bug Type | Happy Scenario or Other. Never Invalid |
| Issue Type, Severity, Screen | From the lists in CLAUDE.md section 4. Severity from the real effect |
| Found In | Build read from About |
| Suggested parent | Story ID, only if the link is certain. Otherwise ask the user |
| Dashboard draft | e-YYYYMMDD-NNN |
| Duplicate check | Date, words searched, related bug IDs or "none found" |

## 3. Text

```
Title: MAC1 - <Screen> | <plain sentence>

Summary
Good to know
Preconditions
Steps to Reproduce
Expected Result            (green)
Actual Result              (red)
Table: Expected and Actual (only when there are numbers)
Impact                     (amber)
Environment                version, company, branch, terminal, test date
Test Case                  work item ID and title only
Pictures                   each with one sentence that explains it
Details for the developer  document numbers, tables, columns, story items
```

Add the reproducibility (for example 2 of 2) only from real attempts. The video is a separate file, `<draft id>.webm`: rules in `docs/qa-agent/DEFECT-MANAGEMENT.md` section 5.

Duplicate check, suggested parent and the dashboard number are for the user and stay outside the bug text.
