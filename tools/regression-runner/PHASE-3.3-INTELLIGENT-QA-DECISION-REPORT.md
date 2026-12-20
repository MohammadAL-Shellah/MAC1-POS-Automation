# Phase 3.3: Intelligent QA Decision Engine, Report

| Item | Value |
|---|---|
| Date | 2026-12-19 |
| Status | Implemented; tested on real saved screens and a simulated MAC1; waiting for review |
| Files | `app/auto/smart/Decide.ps1` (new), `app/data/qa-rules.json` (new), `app/auto/smart/Intel.ps1` (record class of exploration records) |

## 1. What it does

| No | Requirement | Implementation |
|---|---|---|
| 1 | Analyse screen and state | Takes the 3.1 state (screen, state, dialogs, elements) |
| 2 | Interpret messages in context | Dialog classes, message rules, and whether the action was safe (an error after a filter is Unexpected Behavior) |
| 3 | Compare with requirements, rules, test expectations | `qa-rules.json`: 11 rules, each with its written source (TC-POS-043, 048, 049, 064, 065, 066, or "consistency, no test case states it") |
| 4 | Continue, wait, recover, skip, stop | `Get-RRPreDecision` (before) and `Get-RRPostDecision` (after) |
| 5 | Five classes | Confirmed Defect, Unexpected Behavior, Potential Risk, Exploratory Observation, Not Verified (rules in section 2) |
| 6 | No invented results or rules | Every check compares with a written source or with the screen itself (counts against counts). A rule without a written requirement is "heuristic" and can never be a Confirmed Defect |
| 7 | Reuse findings, no duplicates | `knownFindings` (POS-D01, D02, D06, D08, D09, from the US-214 drafts, status on DevOps not re-checked). Findings of this PC (`findings.json`): a known or earlier finding is listed but `report = false` |
| 8 | Reasoning, evidence, decision, confidence | Every action record has the analysis, the decision and its reason, the confidence, the class and the screenshots (Execution Intelligence Log and `explore.json`) |

## 2. Classes

| Class | When |
|---|---|
| Confirmed Defect | A **requirement** rule fails with High confidence, again on a second read 1 s later, on a screen verified on this build. It stays a bug draft and is never saved on Azure DevOps |
| Unexpected Behavior | A heuristic rule fails; or a requirement fails without full confidence (for example the status label of the Low Stock rows is not verified) |
| Not Verified | The check could not be judged: an unverified screen (Sales), a skipped action, missing data |
| Potential Risk | Records of the Phase 2 kind (data risk, pause, block) |
| Exploratory Observation | Seen, with no rule to judge it |

## 3. Safety decisions (deterministic, never from a model)

An action runs only when all of these hold:
1. It is in the catalog for the current screen.
2. Its kind is navigation, filter, input or read.
3. Its target is on the screen.
4. The target is not a business button (Phase 2 groups).
5. The target's name does not match the forbidden names (pay, confirm, invoice, return, refund, void, delete, remove, clear, submit, save, open day, close day, sync, continue, yes, apply, log out, print, share, export and others).

Each state before the action also has its decision:

| State | Decision |
|---|---|
| Loading | Wait |
| A success or info message, or a message with its own rule | Recover |
| Any other message | Stop |
| Unknown screen | Recover |
| MAC1 closed | Stop |

The Phase 2 advisor hook exists, but no model is registered, and an advisor cannot authorise an action.

## 4. Tests

| Test | Kind | Result |
|---|---|---|
| D33-01: consistent Inventory: no finding | Simulated | Passed |
| D33-02: Sales list without ZATCA Rejection Reason: matched to known POS-D01, Not Verified (Sales not verified), not reported again | Simulated | Passed |
| D33-03: All = Refunds + Invoices, Invoices No = Invoices tab | Simulated | Passed |
| D33-04: a search that ignores its text: Confirmed Defect (TC-POS-066, High, reproduced, verified screen), new | Simulated (injected defect) | Passed |
| D33-05: Low Stock filter showing In Stock rows: Unexpected Behavior, not Confirmed (label not verified) | Simulated (injected) | Passed |
| D33-06: All not the sum of the filters: heuristic, Unexpected Behavior | Simulated (injected) | Passed |
| D33-07: the same defect later: seen before on this PC, not reported again | Simulated | Passed |
| D33-08: navigation to an unknown screen: the screen is not explored | Simulated | Passed |
| S33-01 to S33-07: not in catalog, tampered target Confirm Payment, forbidden name, business kind, error message (stop), loading (wait), valid filter (continue) | Real screen with additions | Passed |
| S33-08 to S33-11: catalog kinds and names; no database call; no business helper called; record classes | Automated | Passed |

## 5. Limitations

1. Only the rules listed in `qa-rules.json` are judged. Anything else is Exploratory Observation or Unexpected Behavior, never a defect.
2. The known findings come from drafts of 24/11; whether they are still open on Azure DevOps was not checked.
3. The rule INV-CHIP-ROWS can only be Confirmed for "In Stock", the one status label verified on 1.2.602.
