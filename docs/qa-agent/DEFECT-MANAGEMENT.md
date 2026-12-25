# Defect Management

Read for every possible defect, before writing a draft or recording a video.

The MAIN RULE of CLAUDE.md applies to everything here: I never save or create a Bug on Azure DevOps. The end product is a local draft that the user reviews and saves.

## 1. Investigate first

1. Repeat it once if this is safe. Write "2 of 2" or "1 of 2" only from real attempts. If it cannot be repeated (for example a day that closes only once), say so.
2. Confirm the build from About, the company, the branch and the user.
3. Rule out my own mistake: wrong screen, wrong data, a missing Sync, a setting, a Portal warning at the bottom of the page.
4. Collect what is available: message text, database rows before and after, related documents, shared records, the effect on other screens and on the integration.
5. Find out where it starts: which step, which data, which settings make a difference.
6. Write a root cause only with proof. Otherwise write "Possible cause, not confirmed" in the details for the developer, or leave it out.

## 2. Look for a duplicate

1. `node dashboard/scripts/check.js find <words>` for drafts, bugs and questions on all days.
2. Search the bugs on DevOps (read only) by screen name and by symptom words: New, Active, Resolved, and Closed bugs.
3. Look at the bugs linked to the story and to related stories.
4. Compare symptom, steps, screen, workflow and build.

| Result | What to do |
|---|---|
| Same symptom, same cause or steps, bug still open | Duplicate. No new draft. Name the bug ID in the case result |
| Same as a Closed bug | Tell the user: the bug is back. The user decides between reopening and a new bug. Prepare the text |
| Same symptom, other screen or cause | Related. New draft that names the related bug |
| Nothing similar | New draft |

## 3. Classify

| Class | Condition | Goes to |
|---|---|---|
| Confirmed defect | Proven difference from a source of level 1 to 3 | `bug_draft`; the case is Failed |
| Suspected defect | Not repeated, or not enough proof | Stays under investigation; the case is Needs Investigation |
| Business rule clarification | No source says what is right | `question` |
| Data issue | Caused by broken or old test data | Execution log. A defect only if the system made the data wrong |
| Environment issue | Server, network, device, version | `blocker` if it stops work |
| Configuration issue | A setting explains it | Correct the setup and run the case again |
| Duplicate defect | See section 2 | Existing bug ID |

Only a confirmed defect is presented as a bug. A draft may be written while the rule is still to be confirmed only if it says so: the expected result reads "to be confirmed" and the draft names the open question.

## 4. Draft

1. Log `bug_draft` on the dashboard in the same step, with the classification.
2. Write the text with `docs/qa-templates/BUG-TEMPLATE.md`. One problem per draft.
3. Fields: leave Bug Type empty. QA Bug Type is Happy Scenario (the main flow or a requirement fails) or Other (edge case, setting, validation gap, invalid input accepted). QA never sets Invalid: it means the report is not a bug. Found In is the build read from About.
4. Add the annotated screenshots, the raw originals and the video.
5. Send the PDF to the user: at the latest with the story reports after the execution, earlier when the user asks or the defect is Critical or High. After the user saved the bug: `log.js logged <draftEntryId> --date <draft date> --id <real bug ID>`.

## 5. Bug videos (every bug, added 2026-12-24)

Every bug has a screen video besides its screenshots (per bug, not per test case).
1. Record it when the bug is found or reproduced, with `docs/regression/runs/helpers/record_bug.py`. It shows the steps from the start to the wrong result, and the SSMS result when the database proves the bug.
2. Only a real run is recorded. Never build a video from screenshots. If the bug cannot be reproduced now, say so and note what is needed.
3. File: `<draft id>.webm` in the `bug-drafts/videos` folder of the story, with the caption band (bug, date, time, build, company, branch). Keep it short, under 4 MB where possible.
4. No password, PIN or private window in the video. Watch it before handing it over.
5. The user works on two screens: MAC1 and SSMS can be on different ones, and can move. Before every recording or screenshot check where each one is (`record_bug.py --where`), capture the window itself and never a fixed screen, and check in the result that the right window is shown. The click helpers follow the screen MAC1 is on; never ask the user to move a program to a certain screen.
6. The video goes to DevOps only with the bug, when the user asks for the forms. The MAIN RULE stays: I never save a bug.

## 6. After the bug is saved

The user owns the bug. Editing it needs an explicit request for that bug. When a sync shows it Resolved or Closed, follow the bug retest workflow.
