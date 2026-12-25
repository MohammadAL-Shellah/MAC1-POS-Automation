# Session Continuity and Recovery

Read when continuing a story or a run from an earlier session.

## 1. The state file

1. Every active story has `US-<ID>-EXECUTION-STATE.md` in its story folder under `docs/`, made from `docs/qa-templates/EXECUTION-STATE-TEMPLATE.md`. A release regression uses the same template as `Run<NN>-EXECUTION-STATE.md` in `docs/regression/runs/`.
2. It is a short picture of now, with links. Details stay where they are: results in the Test Run, history in the run log of the story, drafts and questions on the dashboard. If the state file differs from them, they win.
3. A story started before V2 gets its file the next time it is continued.

## 2. When to update it

After each of these, before going on: a finished group of cases or at the latest 10 cases, an upload to DevOps, a new draft, question or blocker, a new build, a changed setting that is not yet restored, the end of the work or a stop by the user. Write the real date and time.

## 3. Before continuing

1. Read the state file, then the run log of the story.
2. Read `log.js open` and the latest day of the story on the dashboard.
3. Read the real Test Run on DevOps: which cases have a result and attachments.
4. Read the build from About, the Portal version, company, branch and open day.
5. List the finished and the open cases.
6. Solve differences with section 4.
7. Check for a setting or permission that was not restored.
8. Go on at the first open case, and tell the user in one or two lines where I start.

## 4. Differences

| Difference | Decision |
|---|---|
| The state file says done, DevOps has no result | Look for the evidence (screenshots, query status). Complete evidence: upload it with its real date and build. Otherwise the case is Not Tested |
| DevOps has a result, the state file does not | DevOps wins. Correct the file |
| Dashboard counts differ from the Test Run | The Test Run wins. Correct the entry with `log.js update` |
| The build changed | Finished cases keep their result with their build. Open cases run on the new build. Ask which finished cases should run again if the change touches them |
| A plan or note says "will do" | Not done until proven |

## 5. Rules

1. Never assume that an action was completed because it was planned.
2. Never repeat a finished case without a written reason (bug fixed, scope changed, build changed, evidence invalid, user request).
3. A missing state file is rebuilt from the Test Run, the dashboard, the evidence folder, the SQL file status and git history. Mark what stays uncertain as Unknown.
4. A result of an earlier run is Historical in a new run. It keeps its run ID, date and build and is not counted as executed.
