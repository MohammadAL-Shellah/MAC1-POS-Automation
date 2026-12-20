# Phase 3.5: QA Knowledge and Learning Engine, Report

| Item | Value |
|---|---|
| Date | 2026-12-19 |
| Status | Implemented and tested on a **simulated** MAC1. **Not filled from the real MAC1 yet** (Pending Verification) |
| New file | `app/auto/smart/Knowledge.ps1` |
| Changed | `app/auto/smart/Explore.ps1` (writes the knowledge at the end of a session), `app/data/screen-catalog.json` (new `exclusions` list), `app/server.ps1` (loads the reader for the reports) |
| Store | `%LOCALAPPDATA%\MAC1RegressionRunner\knowledge.json` (Machine layer; `RR_MACHINE_DIR` in tests) |

## 1. Plan and placement

1. **Earlier memory files:** the memory files of Phases 3.1 and 3.2 stay as they are and keep their work:

   | File | Work |
   |---|---|
   | `learned-screens.json` | screen ids |
   | `explored.json` | skips what was explored on a build |
   | `findings.json` | marks findings seen before |

2. **The new store** brings them together with the verification level, the sources and the history.
3. **Written:** once, at the end of every exploration session, from what the session saw.
4. **Read:** by the reports (Phase 3.6).
5. **Never read by the decisions:** the catalog, the written QA rules and the current screen always win. Historical knowledge cannot override current evidence or a requirement.

## 2. What is stored

| Kind | Key | Content |
|---|---|---|
| screen | `screen\|<id>` | labels without digits, tabs, filter names, whether the catalog marks it verified |
| navigation | `nav\|Dashboard\|tab X\|<screen>` | from, action, to |
| scenario | `scenario\|<build>\|<id>` | screen, action, input token (not the typed value), checks, classes, related cases |
| finding | `finding\|<fingerprint>` | class, rule, source, screen, scenario, runs and builds seen, history (not reproduced, seen again) |
| behavior | `behavior\|<fingerprint>` | an Exploratory Observation. Marked "observation only: not a rule and not expected behaviour" |
| catalog | `catalog\|<id>` | a catalog definition that the current MAC1 contradicted |

Each entry carries these fields:

1. **Where it was seen:** source, evidence (screenshots), builds, runs.
2. **When:** first and last seen, the last verified build, a count.
3. **What changed:** a history of changes and contradictions.

## 3. Verification and the rules against wrong learning

| Status | When |
|---|---|
| Verified (real MAC1) | seen on the real MAC1 on the current build |
| Verified (simulation) | seen in an automated simulation only |
| Inferred (requirement) | a written rule or test case, not seen (the QA rules of `qa-rules.json`) |
| Historical (revalidate) | verified on an older build, contradicted later, or a finding not reproduced |
| Unknown | not verified (a screen named only by the tab clicked, a heuristic) |

1. **Simulation versus real:**
   - A simulation never replaces real evidence.
   - Real evidence replaces a simulation, an inference or an unknown.
2. **Repetition** never raises a level: five sightings of an Unknown stay Unknown.
3. **Observations** are stored as behaviour, never as a rule or expected behaviour.
4. **Build changes:**
   - An entry verified on an older build becomes Historical (revalidate) on a new build.
   - Labels of a screen that changed since an older build are recorded, with both builds.
5. **A contradicted catalog definition** becomes Historical (revalidate) and is listed for revalidation. Example: a verified tab whose content no longer matches its signature.
6. **A finding not reproduced:** it is marked "not reproduced" when its scenario ran again on the same build and its rule passed. It is never deleted and never called fixed: a person decides. When it is seen again, the mark is resolved.
7. **Duplicates:** a finding seen in another run is a duplicate of that run, and the report says so.
8. **Unexplored areas:** measured from the catalog, as n of m scenarios on the build. The report also lists:
   - the screens without an approved action;
   - the 7 areas the catalog leaves out on purpose, each with its reason. The list is in the new `exclusions` of the catalog.
9. **No sensitive data:**
   - Labels with digits or secret-looking words are dropped.
   - No typed value, figure value, credential or `.env` content is stored.
   - Inputs are stored as their token, for example `@firstItemNumber`.

## 4. Tests (all simulated)

| Test | Result |
|---|---|
| K35-01, K35-02: screens, the five tab paths, scenarios written; nothing claims the real MAC1 | Passed |
| K35-03: no item number typed, no 256-character input, no Arabic input, no figure, no password text in the file | Passed |
| K35-04: same finding in a second run: duplicate of the first run | Passed |
| K35-05, K35-05b: not reproduced: Historical (revalidate); seen again: resolved | Passed |
| K35-06: an observation is stored as behaviour, not a rule | Passed |
| K35-07: Cash content contradicting its verified signature: contradicted, revalidate | Passed |
| K35-08: WO info labels changed since an older build: recorded | Passed |
| K35-09: after the contradiction the catalog still decides the screen | Passed |
| K35-10: simulation never replaces real; repetition never raises; new evidence raises | Passed |
| K35-11: verified on 1.2.602, asked on 1.2.603: Historical (revalidate) | Passed |
| K35-12: unexplored areas measured, 7 exclusions with reasons | Passed |
| K35-13: knowledge view: counts per kind and status, entries to revalidate, rules with their basis | Passed |

Evidence: `test-evidence/phase3b/T-3b_sim_knowledge.json` (the store after the simulated sessions), `FINAL_P3B.txt`.

## 5. Limitations

1. **Live sessions:** the store on this PC is empty for now. No exploration session has run on the real MAC1 since the engine exists. The live tour of 2026-12-19 ran before it.
2. **Automatic cases:** they do not write knowledge yet. Their records stay in `intel.jsonl` and are reported by Phase 3.6. Adding them needs a change to `Run-Auto.ps1`, which was left untouched.
3. **One PC:** the store is per PC. Sharing it across the team (Team layer) is not built.
4. **Label changes:** screen labels are compared only when they were stored for an older verified build.
