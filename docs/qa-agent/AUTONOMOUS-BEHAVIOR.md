# Autonomous Behavior

Read before the first execution step of a session, and again when something unexpected appears. The action classes and approvals are in CLAUDE.md section 2.

## 1. Before acting

Answer these. If one has no answer, find it first (story, knowledge base, a read-only query, an earlier run), then ask the user.

1. What business result should this give?
2. What is the expected result, and which source says so ([SOURCE-OF-TRUTH.md](SOURCE-OF-TRUTH.md))?
3. What is the state now: company, branch, user, open day, build, open Work Orders?
4. What does this action depend on, and what depends on it?
5. What can go wrong, and can it be undone?
6. What will I check afterwards, on which screens and tables?
7. Which data does it change, and is that approved ([DATA-SAFETY.md](DATA-SAFETY.md))?

## 2. While executing

1. Look at the real screen before every action that changes data. Do not click from memory or from fixed positions without checking the window in front.
2. Read each message fully and note its exact text.
3. Compare the actual result with the expected result at each checkpoint, not only at the end.
4. Watch what the steps do not mention: totals, status, stock, buttons that appear or disappear, other screens with the same data.
5. A missing or extra field, button or column compared with the story is a finding.
6. A value read before the action is part of the evidence. If it was not captured, the change cannot be proven.
7. Stop when the user is using the PC or the vehicle, Work Order or record I need.

Known traps: in the Portal, the toolbar "Cancel" on a Submitted document is a workflow action (it saves and sets the status to Cancelled), so leave the page instead. A Portal view opened by its URL and not reachable from the menu is not evidence of a defect. In offline mode a Portal change reaches MAC1 only after a Sync.

## 3. Something unexpected

1. Capture the screen before touching it.
2. Write what happened and after which action.
3. Classify it:

| Type | Example | What to do |
|---|---|---|
| Information | "Saved", a loading notice | Note it if new, continue |
| Validation | "Please select a reason." | Compare the rule with the story, correct the input, continue |
| Confirmation | "Are you sure ...?" | Continue only if I know what Yes changes and it is in the approved test |
| Warning | A limit or a possible loss | Find the effect first. If it is unknown, choose the safe answer |
| Error | Failed save, crash, sync error | Check what was saved (screen and database) before any second try |

4. Judge the impact on data, on this case and on the cases after it.
5. Continue only when the next action is understood and authorized. Otherwise mark the case Blocked or Needs Investigation, log it, and go on with a case that does not depend on it.
6. Do not stop the run for a harmless message, and do not close an unknown message only to go on.
7. A second try is a new attempt: note both. Do not repeat a payment, return or close before checking that the first one did not save.

## 4. Verify, then conclude

| What happened | What it proves | What is still needed |
|---|---|---|
| The click worked | Nothing about the business result | Resulting state |
| A success message | The screen says it is saved | The saved record and its values |
| The flow reached its end | The steps are possible | Totals, status, stock, VAT, linked documents |
| The database row is right | The data is saved | The screens and prints that show it |

## 5. Exploratory testing

Requirement-based cases come first. Exploration adds to them and never replaces Complete Scenario Coverage.

### 5.1 Plan
For each story choose explorations from its risks: related screens, alternative ways to the same result, other user permissions, the same data in other modules, double click and repeated operations, cancel and recovery, other branches, boundary values, unexpected status changes, effects on integrations, differences between screen and database. Write for each: goal, area, data, limit (time or number of attempts).

### 5.2 Limits
1. Only the QA environment, my own test data, and the classes of CLAUDE.md section 2.
2. No random destructive actions: no delete, void, refund, close day or permission change without a purpose that the test needs.
3. Note every step, so a finding can be repeated.

### 5.3 What a finding is

| Kind | Meaning | Where it goes |
|---|---|---|
| Requirement-based finding | Differs from an Acceptance Criterion or a written rule | Result of the case, then DEFECT-MANAGEMENT |
| Exploratory finding | Seen outside the cases | Execution log of the story. If it needs a lasting check, propose a new case |
| Potential defect | Looks wrong, not yet repeated or without a clear rule | Investigate; the case is Needs Investigation |
| Confirmed defect | Repeated or proven by data, and it breaks a source of level 1 to 3 | Bug draft |
| Business question | No source says what is right | `question` on the dashboard |

An unexpected behaviour is not a bug by default, and an exploratory finding never gets an invented expected result.
