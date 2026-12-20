# Phase 3.4: Smart Recovery Engine, Report

| Item | Value |
|---|---|
| Date | 2026-12-19 |
| Status | Implemented and tested on a **simulated** MAC1. **Not run on the real MAC1** (Pending Verification) |
| New file | `app/auto/smart/SmartRecovery.ps1` |
| Changed | `app/auto/smart/Explore.ps1` (uses the engine), `app/auto/smart/Intel.ps1` (record class), `app/auto/Explore-Run.ps1` (loads it, screenshot limit 160) |
| Not changed | `app/auto/smart/Recovery.ps1` (Phase 2 recovery of the automatic cases), the test cases, the flows, the SQL |

## 1. Plan and placement

1. **Existing code reused:**

   | Piece | From | What the engine uses it for |
   |---|---|---|
   | State reader `Get-RRAppState` | Phase 3.1 | The screen, the state and the messages |
   | Exact message rules (`Get-RRMessageRule`) and `Close-RRMessage` | Phase 2 | Closing a known message |
   | `Test-RRBusy` and the `busyCapSec` limit | Phase 2 | The loading state |
   | Session check `Test-RRSession` | Phase 2 | The header company and branch |
   | Catalog navigation `Enter-RRExploreScreen` | Phase 3.2 | Getting back to the expected screen |

2. **Scope:** the engine serves the exploration only.
   - The automatic cases keep the Phase 2 recovery (`Recovery.ps1`). It was not changed, because the flows must not change.
   - Using the new engine in the cases is a later decision.

## 2. How it works

```
read the state -> name the cause -> pick ONE strategy (fixed table) -> run it once
-> read again -> verify (expected screen, idle, header company and branch) -> outcome -> record
```

| State seen | Cause | Strategy | Presses |
|---|---|---|---|
| MAC1 closed | process ended | none | nothing (SessionLost) |
| Not responding | process not responding | wait-responsive (up to `busyCapSec`) | nothing |
| Loading | progress bar or busy text | wait-idle (up to `busyCapSec`) | nothing |
| Message with an exact rule | for example Server Error | dialog-rule | the button of the rule |
| Success or info message | | dialog-safe | Ok, Close or the X (Phase 2 safe handler) |
| Unknown, error, confirmation or business message | | none | nothing (NotSafe) |
| Session message, sign-in, company cards | | none | nothing (SessionLost). The engine never signs in |
| Work order, payment, return, invoice screen | holds a document | none | nothing (NotSafe). Never left by recovery |
| Unknown screen without the dashboard tabs | | none | nothing (UnknownState) |
| Another window in front | lost focus | focus | brings MAC1 back |
| Menu open | | dashboard | menu close |
| Another dashboard screen than expected | | navigate | dashboard, then the catalog tab |

1. **One follow-up step:** after a message, a wait or the focus, MAC1 may be idle on another dashboard screen. Then the catalog navigation runs once to reach the expected screen.
2. **No blind retry:** the same strategy on the same screen fingerprint runs once per session. A second request is refused and recorded (`repeatRefused`).
3. **Verification:** Recovered is given only when all of these hold:
   - MAC1 is idle on the expected screen, or on a dashboard screen when no screen is expected.
   - The header shows the company and the branch of the run.
4. **Never:** the engine never:
   - signs in, answers an unknown dialog, or presses a business button;
   - leaves a document screen;
   - repeats a business action.

   It never calls the database.

## 3. Outcomes and what exploration does next

| Outcome | Meaning | Exploration |
|---|---|---|
| Recovered | Expected screen back, header verified | continues with the next scenario |
| RecoveryFailed | A strategy ran, the screen is not the expected one | the screen is isolated; independent screens continue only if MAC1 is proven idle on a dashboard screen with the run's company and branch, else stop |
| NotSafe | No safe strategy (unknown or business dialog, document screen) | isolated; stop unless MAC1 is proven safe |
| UnknownState | Screen not understood, nothing pressed | isolated; stop unless MAC1 is proven safe |
| NotResponding | No response within the limit | stop |
| SessionLost | Sign-in, company screen, wrong company or branch, MAC1 closed | stop |

**Where it is used in exploration:**

1. When a screen is not reached.
2. Before an action whose decision is wait, recover or stop.
3. After an action whose decision is recover or stop.
4. Before the cross-tab tour, and when a tab does not show its screen.

Navigation now starts only from a screen that recovery may leave. The end of the session returns to the dashboard only from such a screen.

**Records:** each attempt is written:

1. As one intelligence record, event `smart recovery`. It holds the cause, the strategy, what was done, the outcome, the confidence, and screenshots before and after.
2. In `explore.json` under `recoveries`.

The record class is one of these:

| Outcome | Class |
|---|---|
| Recovered | Verified |
| RecoveryFailed | Unexpected Behavior |
| UnknownState | Not Verified |
| NotSafe, NotResponding, SessionLost | Potential Risk |

A recovery record is never a Confirmed Defect.

## 4. Tests (all simulated)

| Test | Result |
|---|---|
| R34-01: known message (Server Error, rule `sync-server-error`): closed by its rule, Recovered | Passed |
| R34-02: unknown confirmation ("delete this record?"): NotSafe, nothing pressed | Passed |
| R34-03, R34-04: loading, not responding then responding: waited, Recovered, no click | Passed |
| R34-05: never responding: NotResponding, no click | Passed |
| R34-06: sign-in screen: SessionLost, no click, no typing | Passed |
| R34-07: work order screen: NotSafe, never left | Passed |
| R34-08 to R34-10: menu open, focus lost, wrong dashboard screen: Recovered | Passed |
| R34-11: branch changed in the header: SessionLost | Passed |
| R34-12: unknown screen: UnknownState, no click | Passed |
| R34-13: navigation that fails: RecoveryFailed, second attempt refused | Passed |
| R34-14, R34-15: every attempt recorded with two screenshots; classes correct, never Confirmed Defect | Passed |
| R34-16: consequences continue, isolate and stop | Passed |
| I34-01: known message after a filter click inside a session: recovered, the session goes on | Passed |
| I34-02: unknown message after a filter click: NotSafe, isolated, session stops, no click after it, no last tour | Passed |
| I34-03: Sales not reached: isolated; Inventory scenarios still run | Passed |
| I34-04: no business or forbidden control clicked in any test | Passed |

Evidence: `test-evidence/phase3b/FINAL_P3B.txt`, `T-3b_sim_explore_known_dialog.json`, `T-3b_sim_explore_unknown_dialog.json`.

## 5. Limitations and deviations

1. **Real MAC1:** nothing of the engine has run on the real MAC1. The saved real dumps are the only real input: the Server Error dialog, the menu and the work order screen.
2. **Stricter than before:** an unknown screen without the dashboard tabs is no longer left with Back or Esc. Phase 3.2 did that. Now the engine presses nothing, and the session stops. This is deliberate, because a person decides.
3. **NotResponding:** MAC1 is never restarted or killed by the exploration.
4. **Sign-in:** a lost session is not repaired. The automatic cases still sign in through their own existing handler.
5. **Screenshot limit:** the limit of an exploration was raised from 80 to 160, so a session of 50 actions keeps its evidence. Missing screenshots are counted in the report (Phase 3.6).
