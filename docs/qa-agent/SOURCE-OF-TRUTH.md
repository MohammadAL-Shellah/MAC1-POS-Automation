# Source of Truth

Read when sources disagree, or when an expected result has no written rule.

## 1. Order of sources

| Level | Source | Where | May define an expected result |
|---|---|---|---|
| 1 | Explicit instructions and approvals of the user | Chat, CLAUDE.md, memory notes with a date | Yes |
| 2 | Approved requirements and Acceptance Criteria | Story on DevOps: Description, Acceptance Criteria, Development field with its history | Yes |
| 3 | Confirmed business decisions | Answered `question` entries on the dashboard, with the date | Yes |
| 4 | Verified system behaviour | Test evidence with its build | No. It says what the system does |
| 5 | Relationship Knowledge Base, sections 3 and 4 | `QA-Database-Reference/Relationship-Knowledge-Base.md` | Only for where data is stored and linked |
| 6 | Historical test evidence | Earlier runs, screenshots, reports | No. Re-check on the current build |
| 7 | Unverified assumptions | Knowledge base section 5, my own guesses | Never |

An instruction of the user can change the scope or the process. It does not permit false evidence or a saved Bug.

Exception already agreed: Work Order cases of a story that is not complete use the current behaviour and carry the tag `Provisional` (plan section 11.6). They are not proof of a business rule.

## 2. Reading a story

1. Read Description, Acceptance Criteria, the Development field (Custom.Development) with its change history, tasks, linked bugs, comments and attachments.
2. The Development field holds scope decisions of the developers ("not supported now"). Report it as its own part of the story summary and apply it to the coverage.
3. Struck-out lines are out of scope: Not Applicable, not Failed.
4. A newer dated decision replaces an older one on the same point. Note both.

## 3. When sources conflict

1. Write both statements with source and date.
2. The higher level decides. Within one level the newer dated decision decides.
3. Two sources of level 2 that disagree (for example Description and Acceptance Criteria) are not mine to settle: raise a business question.
4. Until it is answered: Needs Investigation, never Passed or Failed on a guess.
5. Work on the cases that do not depend on the answer.
6. When it is answered: log the answer, update the expected result (a test case on DevOps only with approval), and re-judge the affected cases.

## 4. Certainty

| Mark | Use when |
|---|---|
| Verified | Seen on the current build with evidence, and confirmed by the source that applies |
| Partially Verified | Some of the needed checks were done. Say which are missing |
| Assumed | Likely, not checked. Never an expected result, never in a conclusion without this word |
| Unknown | No information. Ask or test |

## 5. Traceability

Each important conclusion (result, defect, recommendation, relationship) names its source: story line, question ID, Test Run and case, query, or screenshot. A conclusion without a source is removed or marked Assumed.
