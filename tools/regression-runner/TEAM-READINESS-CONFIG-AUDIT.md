# MAC1 Regression Runner: Configuration and Multi-User Readiness Audit

| Item | Value |
|---|---|
| Tool | MAC1 Release Regression Runner, app version 1.1.0 (`app/server.ps1` line 5) |
| Revision | 3, 2026-12-19: answers to four open questions added (section 1.1) |
| Revision 2 | 2026-12-19: updated for the approved business and architectural decisions (section 1) |
| Previous revision | 1, 2026-12-19: first audit |
| Scope | Every file under `tools/regression-runner` except `runs/` and `dist/` |
| Method | Static reading of the code. No file of the tool was changed. No run was started for this audit. |
| Evidence level | Each finding is marked **Verified** (seen in the code or in a real run), **Partially Verified**, **Assumed** (likely, not proven) or **Unknown** (needs inspection, a test or an answer). |

---

## 1. Approved Decisions

The decisions below are copied exactly as approved. They override any earlier recommendation of this report.

1. Team Configuration:
   - Included inside the distributed ZIP.
   - Contains shared project-level configuration.

2. Automatic Environment Detection:
   - After launching the Regression Runner, detect the active MAC1 environment.
   - Automatically identify Company, Branch, Stores, Workday, and Cashbox using the existing MAC1 capabilities.
   - Display detected information to the user for confirmation.
   - Do not assume information can be retrieved until the existing implementation is inspected.

3. User Configuration:
   - Each QA engineer has their own Branch and Store configuration.
   - User-specific settings must remain independent.
   - Do not inherit another Windows user's personal settings.

4. Test Vehicles:
   - Shared across users and branches because they belong to the same database.
   - No Vehicle Execution Lock.
   - No vehicle validation or reservation mechanism.

5. Workday and Cashbox:
   - Branch-level, not machine-level.

6. Database Access:
   - Do not assume every company employee has SQL Server installed locally.
   - Do not assume every user has direct SQL Server access.
   - Do not distribute SQL credentials inside the ZIP.
   - Keep the existing SQL authentication approach for now.

7. Execution Modes:

   A. Execute Full Regression:
   - Execute all existing test cases.
   - Execute UI Automation and Database Checks.

   B. Execute Without DB Checks:
   - Execute ALL existing test cases through MAC1 UI.
   - Do not establish any SQL connection.
   - Do not execute any SQL query.
   - Do not skip test cases just because they previously included DB checks.
   - Replace DB validations with equivalent UI validations wherever possible.
   - If a validation cannot be verified through UI, clearly report it as Not Verified.
   - Clearly distinguish UI execution results from DB validation coverage.

8. Reporting:
   - Reports must identify the execution mode.
   - Include tester, date, build, environment, branch, and execution results.
   - Make limitations of DB validation visible to QA Leads and Management.

### 1.1 Answers received on 2026-12-19 (revision 3)

| No | Question (section 18.5) | Answer | Effect on this report |
|---|---|---|---|
| 1.1.A | Where does MAC1 show the invoice number after payment? | On the POS Dashboard, **Sales** tab | Mode B reads the invoice number of the run from the Sales tab (12.3.2, 12.4.1). How the tab lists invoices (columns, totals, order) still needs one inspection before the reader is written. |
| 1.1.B | What does the line under the Cash Register title show on an open day? | The time the business day was opened | The cashbox line is a second source of the workday opening time. MAC1 does not show a cashbox name or number, so the cashbox is detected as "open since <time>" or "closed" (10.6). |
| 1.1.C | Can two testers choose the same branch? | **No, not for now.** Two testers must not share a branch. | A team rule. The tool states it on the confirmation card. It cannot enforce the rule itself, because it has no shared list of who uses which branch (9.1, 15.12). |
| 1.1.D | Which execution mode is the default? | **The tester chooses** for every run | No default mode in the Team file. The page asks for the mode before each run, and nothing is preselected (11.3, 12). |

### 1.2 Recommendations of revision 1 removed or changed by these decisions

| No | Revision 1 recommendation | Change | Decision |
|---|---|---|---|
| 1.2.1 | Vehicles (`autoPlate`, `autoPlate2`, `autoVisPlate`) are personal User settings | Moved to Team configuration | 4 |
| 1.2.2 | Readiness check: vehicles exist and have no open work order | Removed | 4 |
| 1.2.3 | C7: warn about parallel testers and reserve own vehicles | Vehicle part removed. Branch part replaced by the team rule (section 9.1, answer 1.1.C). | 4, 3 |
| 1.2.4 | Business question: business day and cash register per terminal or per branch | Answered: per branch | 5 |
| 1.2.5 | C6: one SQL login per tester, or Windows authentication | Deferred, not part of this plan | 6 |
| 1.2.6 | Project file shipped or kept in a shared location (open question) | Answered: shipped in the ZIP | 1 |
| 1.2.7 | `sqlUser` as a Project (team) default | Moved to User configuration: the login name is part of the SQL credentials and is not shipped | 6 |
| 1.2.8 | Branch, branch ID and store IDs typed by hand | Detected from MAC1 where possible, confirmed by the user, saved in User configuration | 2, 3 |
| 1.2.9 | When the database is not reachable, DB checks are skipped and `needsDb` cases end Not run (current behaviour) | Replaced by two explicit execution modes (section 12) | 7 |
| 1.2.10 | Migration copies the old `config/settings.json` to the new files | Changed: personal values are imported only for the Windows user who saved them (section 11.2 rule 4) | 3 |

---

## 2. Summary

The tool works on the machine it was built on. It is **not ready for the team** yet, for these reasons:

1. **Personal values ship in the ZIP.** `app/data/defaults.json` holds the maintainer's branch `Alshellah`, its branch and store GUIDs, and the SQL login name `ReadUser`. With them, another tester's DB checks read the wrong branch, and the ZIP carries part of the SQL credentials. This conflicts with decisions 3 and 6. Risk: **High**. Verified.
2. **One settings file for everyone on the PC.** `config/settings.json` sits in the tool folder. Every Windows user who starts that copy of the tool shares it. That conflicts with decision 3. Risk: **High**. Verified.
3. **No environment detection.** The tool does not read the company, branch, stores, workday or cashbox from MAC1 before a run. It only checks the company and branch names inside one case (TC-PM-011). Section 10 lists what the code can read today. Risk: **High**. Verified.
4. **No execution mode.** Today the tool always tries SQL: at the precheck, at the start of a run, after the first work order, and in the cases. When SQL fails, 16 cases end Not run. Decision 7 needs two explicit modes, and mode B must make no SQL connection at all. Risk: **High**. Verified.
5. **The flow itself depends on SQL, not only the checks.** The invoice number, totals and payment lines of every sale come from the database (`Get-RRInvoiceRecord`, `Get-RRPayLines`). Without SQL, later cases such as the returns have no invoice number to use. Equivalent UI sources must be found before mode B can run ALL cases. Risk: **High**. Verified (code); UI sources Unknown.
6. **Reports do not state the mode or the DB coverage.** They list skipped DB checks per case. They do not have a coverage summary that QA Leads and Management can read at a glance. Risk: **Medium**. Verified.

---

## 3. Where configuration lives today

| No | File | Shipped in ZIP | Written by | Read by | Holds |
|---|---|---|---|---|---|
| 3.1 | `app/data/defaults.json` | Yes | Hand edit only | `lib/Common.ps1` `Get-RRSettings` (line 36) | 29 default values (section 4) |
| 3.2 | `config/settings.json` | No (`build/Package.ps1` refuses it) | `Save-RRSettings` (`lib/Common.ps1` line 48) from the Settings page, the run start dialog (Remember), the MAC1 path auto-detect | `Get-RRSettings` (overrides 3.1) | Every key of 3.1 plus `sqlPasswordEnc`, `mac1PasswordEnc` (DPAPI) |
| 3.3 | `config/auto-wos.json` | No | `Add-RRToolWo` (`auto/Mac1Flows2.ps1` line 39) | `Read-RRToolWoList` (line 18), `Resolve-RRLeaveWo` (`auto/Mac1Screens.ps1`) | Work orders this copy of the tool created; it voids only these |
| 3.4 | `runs/<runId>/auto/login.json` | No | `server.ps1` `/api/auto/start` | `auto/Run-Auto.ps1` line 33, deleted after reading | MAC1 user and DPAPI password for one run (Remember off) |
| 3.5 | `runs/<runId>/run.json`, `summary.json`, `auto/*` | No | `server.ps1`, `auto/Run-Auto.ps1` | Page, report | Run data; the run header copies the labels of settings |
| 3.6 | `app/data/cases.json` | Yes | `/api/cases/refresh`, `build/Build-Snapshot.ps1` | Page, server, runner | DevOps cases of plan 2115 (snapshot) |
| 3.7 | `app/data/checks.json` | Yes | Hand edit | `lib/Db.ps1`, server, runner | 14 fixed read-only SQL checks; `BranchID` and `StoreIDs` come from settings |
| 3.8 | `app/data/flow.json`, `plan-info.json` | Yes | Hand edit, `build/Build-Snapshot.ps1` | Page | Group order, plan text, exclusions |
| 3.9 | `.env` at the repository root | No | Hand edit | Not read by the tool | Maintainer's credentials for own scripts |
| 3.10 | Code constants | Yes | Code change | Code | Section 5 |

---

## 4. Settings in `defaults.json` (all 29 keys) and their new layer

**Saved** says whether `Save-RRSettings` accepts the key (whitelist, `lib/Common.ps1` lines 50 to 52). **New layer** follows the approved decisions: Application (A), Team (T, shipped), User (U, per Windows user), Machine (M, per PC), Detected (D, read from MAC1 and confirmed, then saved in User).

| No | Key | Shipped value | Read by | Saved | New layer |
|---|---|---|---|---|---|
| 4.1 | `testerName` | empty | `web/app.js` 195, 216, 377; run, report | Yes | U |
| 4.2 | `devopsUrl` | `https://devops2.minerets.com/DefaultCollection/Shop` | `lib/DevOps.ps1` 64 | Yes | T |
| 4.3 | `planId` | `2115` | `lib/DevOps.ps1` 65 | Yes | T |
| 4.4 | `suiteSmoke` | `2181` | `lib/DevOps.ps1` 66 | Yes | T |
| 4.5 | `suiteCore` | `2182` | `lib/DevOps.ps1` 66 | Yes | T |
| 4.6 | `suiteFull` | `2183` | `lib/DevOps.ps1` 66 | Yes | T |
| 4.7 | `environmentLabel` | `QA` | `auto/Mac1Screens.ps1` 420, `lib/Capture.ps1` 165, page, report | Yes | T (expected value); D (shown on the sign-in screen) |
| 4.8 | `sqlServer` | `qadb.minerets.com,55009` | `lib/Db.ps1` 5, 116 | Yes | T (address only, not a credential) |
| 4.9 | `sqlDatabase` | `MacOne_255b98...` | `lib/Db.ps1` 6, 116 | Yes | T |
| 4.10 | `companyLabel` | `QA - Company` | `auto/Mac1Screens.ps1` 326, 368; `auto/Cases.ps1` 463; captions | Yes | T (expected); D (header) |
| 4.11 | `sqlUser` | `ReadUser` | `lib/Db.ps1` 7 | Yes | U (credential, not shipped) |
| 4.12 | `sqlPasswordEnc` | empty | `Get-RRSqlPassword` | Through `sqlPassword` | U secret |
| 4.13 | `branchId` | `ff31fb19-...` | `lib/Db.ps1` 92 | Yes | D, saved in U |
| 4.14 | `branchLabel` | `Alshellah` | `auto/Cases.ps1` 464; `lib/Db.ps1` 116; captions | Yes | D, saved in U |
| 4.15 | `storeIds` | 2 GUIDs | `lib/Db.ps1` 92 | Yes | D (Unknown, section 10), saved in U |
| 4.16 | `mac1Process` | `Minerets.Shop.MacOne` | `server.ps1` 220, 311; `auto/Run-Auto.ps1` 353, 366; `auto/Mac1Screens.ps1` 347 | Yes | A |
| 4.17 | `mac1Exe` | empty | `Find-RRMac1Exe`; auto-detect saves it | Yes | M |
| 4.18 | `mac1User` | empty | `auto/Run-Auto.ps1` 38, `auto/Mac1Screens.ps1` 418 | Yes | U |
| 4.19 | `mac1PasswordEnc` | empty | `auto/Run-Auto.ps1` 38 | Through `mac1Password` | U secret |
| 4.20 | `autoPlate` | `5281DRB` | `auto/Cases.ps1` 14, `auto/Mac1Flows2.ps1` 7 | Yes | T (decision 4) |
| 4.21 | `autoPlate2` | `5282GZT` | `auto/Mac1Flows2.ps1` 7 | Yes | T |
| 4.22 | `autoBay` | `Bay - 01` | `auto/Cases.ps1` 15 | Yes | U (bays belong to a branch) |
| 4.23 | `autoService` | `Car Wash` | `auto/Cases.ps1` 16 | Yes | T |
| 4.24 | `autoProduct` | `Tire - Item` | `auto/Cases.ps1` 17 | Yes | T |
| 4.25 | `autoReturnItem` | `QA_SST Brake Check` | `auto/Cases.ps1` 18 | Yes | T |
| 4.26 | `autoOpeningCash` | `500` | `auto/Cases.ps1` 19; `auto/Mac1Flows.ps1` 85, 92, 97 | Yes | T |
| 4.27 | `autoVisPlate` | `1111BBB` | `auto/Cases2.ps1` 230 | Yes | T (decision 4) |
| 4.28 | `autoPricePlate` | `4114BDR` | `auto/Cases2.ps1` 789 | Yes | T |
| 4.29 | `autoPriceItem` | `QA_INT Service 1114` | `auto/Cases2.ps1` 790 | Yes | T |

### 4.1 Key read by a case but missing from every settings file

| No | Key | Read by | Problem | Status |
|---|---|---|---|---|
| 4.1.1 | `autoDiscount` | `auto/Cases2.ps1` 602 (TC-WO-022), fallback `QA_INT Disc 10` | Not in `defaults.json`, not in the whitelist, not on the page. The fallback discount no longer exists in QA data (2026-12-18). New layer: T. | Verified |

### 4.2 Defects in the settings code

| No | Finding | Where | Status |
|---|---|---|---|
| 4.2.1 | `clearPassword` clears only the SQL password; the MAC1 password cannot be removed from the page | `lib/Common.ps1` lines 65 to 66 | Verified |
| 4.2.2 | A DPAPI decrypt error is swallowed and returns an empty password, shown as "No SQL password saved" | `Get-RRSqlPassword` | Verified |
| 4.2.3 | No format check on any value (GUIDs, numbers) | `Save-RRSettings` | Verified |
| 4.2.4 | New keys are not added to the whitelist automatically (cause of 4.1.1) | `lib/Common.ps1` lines 50 to 52 | Verified |

---

## 5. Values hardcoded in the application

### 5.1 Technical constants (Application layer)

| No | Value | Where | Effect on another PC |
|---|---|---|---|
| 5.1.1 | HTTP port 4190, tries 4190 to 4199 | `app/server.ps1` lines 3, 47 | Two Windows users on one PC share the range |
| 5.1.2 | Reference layout 1920 x 1032 at 100 percent, right panel 530, bottom band 300 | `lib/Mac1.ps1` lines 244 to 247 | Other sizes are mapped by edges; not tried yet |
| 5.1.3 | Minimum screen 1280 x 700 | `Test-RRScreenSize` | Smaller screens stop the run |
| 5.1.4 | Click delay 650 ms; user idle wait 20 s up to 30 min | `lib/Mac1.ps1` lines 37, 203 | A slower PC may need more |
| 5.1.5 | 46 fixed timeouts and sleeps | `auto/*.ps1` | Not tunable without code |
| 5.1.6 | OCR language `en-US`, fallback to profile languages | `lib/Mac1.ps1` line 533 | Without the English OCR pack, amounts are misread |
| 5.1.7 | MAC1 search roots | `lib/Mac1.ps1` lines 101 to 103 | Usually fine |
| 5.1.8 | DevOps `api-version=5.0`, Windows login | `lib/DevOps.ps1` lines 17, 24 | Refresh needs DevOps access; the snapshot still works |
| 5.1.9 | SQL `Encrypt=true`, `TrustServerCertificate=true`, `ReadOnly`, timeout 20 s | `lib/Db.ps1` lines 9 to 13 | Server certificate not validated (section 13) |
| 5.1.10 | `runs/` and `config/` next to `app/` | `server.ps1` lines 10 to 11; `auto/Run-Auto.ps1` line 16 | Shared by all Windows users of that folder; fails in read-only folders |
| 5.1.11 | English screen texts and button names | `auto/Mac1Screens.ps1` | MAC1 must be in English (checked) |
| 5.1.12 | Plan path `docs/regression/Regression_Plan.md` | `build/Build-Snapshot.ps1` line 21 | Maintainer only, acceptable |

### 5.2 Test data written into the case code (move to Team configuration)

| No | Value | Where | Effect |
|---|---|---|---|
| 5.2.1 | Defaults repeated as `Get-RRSet` fallbacks | `auto/Cases.ps1` 14 to 19; `auto/Cases2.ps1` 230, 602, 789, 790; `auto/Mac1Flows.ps1` 85, 92, 97; `auto/Mac1Flows2.ps1` 7 | Second source of defaults. It is acceptable only while the fallbacks equal the Team file. |
| 5.2.2 | Same values as page placeholders | `web/app.js` 399 to 410, 568 | Third source |
| 5.2.3 | TC-WO-014 searches `Brake` and expects `QA_SST Brake Check` | `auto/Cases2.ps1` 584 to 586 | Does not follow `autoReturnItem` |
| 5.2.4 | Card type `Mada`, card number `1234` | `auto/Cases2.ps1` 655, 669, 703 | Needs the Credit Card Type List of the Portal |
| 5.2.5 | Payment method names | `auto/Cases2.ps1` 64 to 90, 874; `auto/Mac1Flows.ps1` 390 to 397; `auto/Mac1Flows2.ps1` 315 | Correct for the product; belongs to Team data |

---

## 6. Files that read or change settings

| No | File | Reads | Changes |
|---|---|---|---|
| 6.1 | `app/lib/Common.ps1` | `defaults.json`, `config/settings.json` | `config/settings.json` |
| 6.2 | `app/server.ps1` | All settings | `/api/settings`, `/api/auto/start` (Remember), `/api/auto/precheck` (MAC1 path), `login.json`, `cases.json` |
| 6.3 | `app/auto/Run-Auto.ps1` | All settings, `login.json` | `mac1Exe` |
| 6.4 | `app/auto/Cases.ps1`, `Cases2.ps1`, `Mac1Flows.ps1`, `Mac1Flows2.ps1`, `Mac1Screens.ps1` | `auto*` keys, labels, MAC1 user | `config/auto-wos.json` |
| 6.5 | `app/lib/Db.ps1` | `sql*`, `branchId`, `storeIds`, labels | None |
| 6.6 | `app/lib/DevOps.ps1` | DevOps keys | None |
| 6.7 | `app/lib/Capture.ps1`, `app/lib/WordReport.ps1` | Labels | None |
| 6.8 | `app/lib/Mac1.ps1` | `mac1Process`, `mac1Exe` | None |
| 6.9 | `app/web/app.js` | Public settings (no passwords) | Posts to `/api/settings` |
| 6.10 | `build/Build-Snapshot.ps1`, `build/Package.ps1` | DevOps keys, repository plan | `cases.json`, `plan-info.json`, `dist/*.zip` |

---

## 7. Every SQL use in the code today

This list matters for mode B, which must make no SQL connection.

| No | Place | When | Purpose | Status |
|---|---|---|---|---|
| 7.1 | `server.ps1` `/api/auto/precheck` line 314, `Test-RRConnection` | Ready to run card | DB reachable | Verified |
| 7.2 | `server.ps1` `/api/db/test` line 323 | Settings, Test connection | Same | Verified |
| 7.3 | `server.ps1` `/api/db/check` line 331 | Manual DB checks and Settings lookups | Branch and store lists, manual checks | Verified |
| 7.4 | `auto/Run-Auto.ps1` line 358, `Test-RRConnection` | Start of every automatic run | DB reachable | Verified |
| 7.5 | `auto/Run-Auto.ps1` `Test-RRDbFresh` line 119, `lib/Db.ps1` `Test-RRWoInDb` | After the first new work order | Data reaches the QA database | Verified |
| 7.6 | `auto/Run-Auto.ps1` `Db`, `DbWait` lines 194, 221 | Inside cases | All DB checks (25 cases call them) | Verified |
| 7.7 | `auto/Cases.ps1` `Get-RRInvoiceRecord` line 117 | After every payment | **Invoice number, totals and cash part of the sale**, kept in the run context | Verified |
| 7.8 | `auto/Cases2.ps1` `Get-RRPayLines` line 42 | Payment method cases | Payment lines and `PaymentInfoJson` | Verified |

Today the gate is `$script:DbOk`: when it is false, `Db` returns nothing and the case continues. When `DbOk` is true, the code calls SQL. There is no single switch that guarantees that no connection is opened. Items 7.1 to 7.3 run in the server, outside the runner, and do not look at `DbOk`.

---

## 8. Classification under the approved decisions

| Layer | Content | Owner | Location |
|---|---|---|---|
| Application | Section 5.1 constants, `mac1Process` | Tool maintainer | `app/data/app-config.json` (shipped, read only) |
| Team | DevOps keys, `environmentLabel` (expected), `sqlServer`, `sqlDatabase`, `companyLabel` (expected), shared vehicles, shared items, discount, card type, opening cash, price-list vehicle and item, payment method list (no default execution mode, answer 1.1.D) | QA lead | `app/data/team.json` (shipped in the ZIP, decision 1) |
| User | `testerName`, `mac1User`, `sqlUser`, both passwords (DPAPI), confirmed branch, branch ID, store IDs, bay, last confirmed detection | Each tester, per Windows user | `%APPDATA%\MAC1RegressionRunner\user.json` and `user.secrets.json` |
| Machine | `mac1Exe`, port override, runs folder, timing and screen overrides, the tool work order registry | Each PC | `%LOCALAPPDATA%\MAC1RegressionRunner\machine.json`; registry `auto-wos.json` in the same folder |
| Detected | Company, branch, stores, workday, cashbox, environment, MAC1 version and build, branch online or local database | Read from MAC1 at start, confirmed by the user | Kept in the run (`run.json`), and the confirmed branch and stores in User |

The Team file contains no SQL login name, no password and no personal value (decision 6). The vehicles are Team data and are not validated or reserved (decision 4). The existing fallback, which uses the second vehicle when MAC1 refuses the first one, is part of the current automation flow. It is not a reservation, and this plan does not change it.

---

## 9. Dependencies between settings and cases

| No | Setting | Cases | When it is wrong |
|---|---|---|---|
| 9.1 | SQL settings and password | Mode A: all DB checks; today 16 `needsDb` cases end Not run without them | Mode A cannot run (section 12.3) |
| 9.2 | `branchId`, `storeIds` | Every DB check | Silent wrong DB verdicts, if not detected and confirmed |
| 9.3 | `companyLabel`, `branchLabel` | Start screens, TC-PM-011 | Company screen not passed, TC-PM-011 fails |
| 9.4 | `environmentLabel` | Sign-in | Run stops before sign-in |
| 9.5 | `mac1User`, MAC1 password | Sign-in during the run | Run stops |
| 9.6 | `autoPlate`, `autoPlate2` | All work order flows | Case Blocked when both have an open work order made by someone else (no reservation, decision 4) |
| 9.7 | `autoBay` | TC-WO-001 | First free bay used, noted |
| 9.8 | `autoService`, `autoProduct` | Cart, invoice, stock, Executive Summary | Add item fails |
| 9.9 | `autoReturnItem` | TC-WO-065, 070, 071 (not TC-WO-014, see 5.2.3) | Cheapest item used |
| 9.10 | `autoOpeningCash` | REG-APP-002, every day opening | Cash checks shift |
| 9.11 | `autoVisPlate` | TC-VIS-014, 030, 037, 038, 046 | Blocked by an open work order of someone else |
| 9.12 | `autoPricePlate`, `autoPriceItem` | TC-WO-021 | Fails or Blocked |
| 9.13 | `autoDiscount` | TC-WO-022 | First discount used, noted |

### 9.1 Effect of branch-level workday and cashbox (decision 5)

1. Testers who work on the same branch share one business day and one cash register. A run on one PC changes Expected Cash Balance and the Executive Summary that another run on the same branch reads. The comparison cases (TC-WO-040 group, TC-POS-013, 027, 031, 034, 035) then fail with differences that are not defects. This is Assumed, since no parallel run has been made yet.
2. The tool opens the day when it is closed (`Ensure-RRDayOpen`). On a shared branch, one tester's run can open the day that another tester expects to open in REG-APP-002.
3. Sharing a branch is not allowed for now (answer 1.1.C), so 1 and 2 should not happen. The rule is kept by the team: the tool cannot see which branch another tester uses, in either mode.
4. The confirmation card shows the rule ("This branch must not be used by another tester during the run"). It also shows the workday state and opening time, so a day that someone else opened is visible before the run starts.
5. If the rule is broken anyway, the comparison cases fail with differences that are not defects. The report cannot tell these apart from real defects, so the rule must be kept.

---

## 10. Automatic environment detection: what the existing implementation can read

The code was inspected before any capability was assumed, as decision 2 requires.

| No | Item | Existing capability | Mode A (with SQL) | Mode B (no SQL) | Status |
|---|---|---|---|---|---|
| 10.1 | Company name | Dashboard header text (UI Automation), used today in TC-PM-011 (`auto/Cases.ps1` 463) and for the company cards (`auto/Mac1Screens.ps1` 326) | UI | UI | Verified |
| 10.2 | Branch name | Dashboard header text, read in TC-PM-011 (`auto/Cases.ps1` 464). Seen on 2026-12-19: `Alshellah` next to `QA - Company`. | UI | UI | Verified |
| 10.3 | Branch ID (GUID) | Not shown in the UI. The `branches` check (`SELECT TOP 50 * FROM GenBranch`) lists the branches. Matching by name needs the name column of `GenBranch`, which is not yet mapped in the knowledge base. | SQL lookup by the detected name | Not available | Partially Verified |
| 10.4 | Stores | No UI reader exists. The `stores` check lists all stores of the company (`InvStore`) without a branch filter. The branch-to-store link is not verified. | SQL, after the link is verified | Not available, unless a MAC1 screen shows the store (Unknown) | Unknown |
| 10.5 | Workday (open or closed, opening time) | `Get-RRDayState` and `Get-RRDayOpening` read "Opening Date and Time" on the Cash Register card (`auto/Mac1Flows.ps1` lines 13 to 30) | UI; the working day number from `SalWorkingDay` | UI (state and time only) | Verified |
| 10.6 | Cashbox | The Cash Register card shows a line under its title: `-- / --` when no day is open (seen 2026-12-19), the time the day was opened when it is open (answer 1.1.B). No reader for this line exists yet. Opening and Expected Cash Balance are read by `Read-RRDashboardFigures`. MAC1 shows no cashbox name or number. | UI: state and opening time; SQL: working day number | UI: state and opening time | Partially Verified (no cashbox identity in the UI) |
| 10.7 | Environment (QA) | `Get-RRLoginEnv` reads it from the sign-in screen only. About shows version and build; whether it shows the environment is Unknown. | UI, only when the sign-in screen is shown | Same | Partially Verified |
| 10.8 | MAC1 version and build | `Read-RRMac1Version` (About). It failed at display scale 125 percent on 2026-12-19. | UI | UI | Verified (fails at 125 percent) |
| 10.9 | Branch works online or with a local database | `Test-RRBranchOffline` looks for Sync in the menu | UI | UI | Verified |
| 10.10 | MAC1 local data file (local database branches) | A file exists under `%LOCALAPPDATA%\Minerets\MineretsMacOne\Data`. The tool does not read it. Reading it would be a new capability, not an existing one. | Not proposed | Not proposed | Not used |

### 10.1 Proposed detection flow

1. After the tool starts and MAC1 is found, the tool reads 10.1, 10.2, 10.5, 10.6, 10.8 and 10.9 from the screen. In mode A it also reads 10.3 and 10.4 through the existing read-only checks.
2. The page shows a "Detected environment" card with each value, its source (Screen or Database) and its status (Read, Not available in this mode, Not found).
3. The user confirms, or corrects the branch and stores by choosing from a list. A run cannot start without this confirmation.
4. The confirmed values are saved in User configuration and in the run header. A later run compares the new detection with the saved values and asks again when they differ.
5. When a value cannot be read, the card says so, and the report shows it as Not detected (decision 2: no assumption).

### 10.2 Technical limitations of detection

| No | Limitation | Consequence |
|---|---|---|
| 10.2.1 | Branch ID and store IDs are database values. In mode B they cannot be detected. | Mode B does not need them, because it makes no SQL query. The report shows them as Not detected. |
| 10.2.2 | The branch-to-store link is not verified in the knowledge base | Store detection in mode A waits for this mapping. Until then, stores are chosen from the list and confirmed. |
| 10.2.3 | The cashbox line shows only the opening time (answer 1.1.B) | The cashbox is reported by its state and opening time. A cashbox identity is available only in mode A, through the working day of the branch. |
| 10.2.4 | The environment is visible only on the sign-in screen | The run shows it as Not detected when MAC1 is already signed in. Expected value comes from Team. |
| 10.2.5 | About fails at 125 percent | Version detection needs the screen fix (revision 1, C8) |

---

## 11. Updated architecture

### 11.1 Layers

| Layer | File | Shipped | Who writes |
|---|---|---|---|
| Application | `app/data/app-config.json` | Yes | Maintainer |
| Team | `app/data/team.json` | Yes (decision 1) | QA lead, then rebuild the ZIP |
| User | `%APPDATA%\MAC1RegressionRunner\user.json`, `user.secrets.json` | No | The tester through Settings and the detection confirmation |
| Machine | `%LOCALAPPDATA%\MAC1RegressionRunner\machine.json`, `auto-wos.json` | No | The tool |
| Run | `runs/<runId>/run.json` (existing) plus the detection and the mode | No | The tool |

### 11.2 Rules

1. **Same names.** Every existing key keeps its name and meaning. Only its home file changes.
2. **One owner per key.** A resolver knows the layer of each key. A key found in the wrong layer is ignored and reported. For example, the Team file cannot carry a branch or a password.
3. **Reading order.** Each layer is read for its own keys: first Application, then Team, then Machine, then User, then the confirmed detection for that run. `Get-RRSettings` keeps its name and return shape, so the callers do not change.
4. **No inheritance between Windows users (decision 3).** User files live in the user's own profile. The old `config/settings.json` is imported only once, and only for the Windows user whose DPAPI password in it decrypts. That proves the same user saved it. For anyone else it is ignored, and the tester starts with empty User values.
5. **No personal values in the ZIP.** `build/Package.ps1` refuses a Team file that has any User key, a password field or a SQL login name.
6. **No defaults in code for personal values.** Branch, stores and logins have no fallback. The Team test data may keep the current fallbacks only while they equal the Team file.

### 11.3 Updated execution flow

| Step | Mode A: Full Regression | Mode B: Without DB Checks |
|---|---|---|
| 1. Start | Tool starts, reads the layers | Same |
| 2. Choose mode | The tester chooses mode A. Nothing is preselected (answer 1.1.D). | The tester chooses mode B. Nothing is preselected. |
| 3. Precheck | MAC1 found, screen, PC checks, **SQL reachable** | MAC1 found, screen, PC checks. **No SQL call** (7.1 is not made) |
| 4. Detection | Section 10, UI and SQL lookups | Section 10, UI only |
| 5. Confirmation | User confirms company, branch, stores, workday, cashbox | User confirms company, branch, workday, cashbox; stores shown as Not detected |
| 6. Sign-in and version | Existing flow | Existing flow |
| 7. Local database branch | Sync, then the data-arrival check (7.5) | Sync only if the Team setting asks for it; **no data-arrival check** |
| 8. Cases | All cases; UI checks and DB checks | All cases; UI checks, UI replacements of DB checks, Not Verified for the rest |
| 9. Report | Mode A, full coverage table | Mode B, DB coverage table with every Not Verified item, banner on the first page |

---

## 12. Execution modes

### 12.1 Mode A: Execute Full Regression

1. Every automatic case runs, with its UI checks and its DB checks.
2. When SQL is not reachable at the precheck or the start, the run does not start. The page offers mode B instead. This replaces the current silent fallback (1.2.9), so a mode A report never contains skipped DB checks without the tester's choice.
3. When the data of the run does not reach the QA database (local database branch, Sync failure, 7.5), the run continues. Every DB check after that point is reported as Not Verified, with the reason. The report shows the mode as "A, DB data not available from <time>". This is the current behaviour, made visible.

### 12.2 Mode B: Execute Without DB Checks

1. **No SQL at all.** A single switch in `lib/Db.ps1` (`New-RRConnection`) refuses to open a connection when the run is in mode B. The server routes 7.1 to 7.3 also check the switch. A run in mode B therefore cannot open a SQL connection, even through a missed code path.
2. **All cases run.** The `needsDb` rule that ends 16 cases as Not run (`auto/Run-Auto.ps1` line 284) does not apply in mode B.
3. **UI replacements.** Each DB check gets a defined UI replacement, or is marked Not Verified (section 12.4).
4. **Flow data from the UI.** The invoice number and totals that come from SQL today (7.7, 7.8) must come from the MAC1 screen in mode B. Where MAC1 shows them is not known yet, so this is Unknown and needs inspection (section 12.5).
5. **Separate results.** Each case keeps its outcome from UI execution (Passed, Failed, Blocked, Needs investigation). DB coverage is reported next to it, per check: DB Verified (mode A), UI Verified (replacement passed), Not Verified (no UI equivalent, or the source was not available).
6. **No Pass from UI when a required check is Not Verified.** This follows standard 7 of the project: a case with a required check Not Verified ends Needs investigation, with the reason "Not Verified without DB". The QA lead decides whether the UI result is enough for the release.

### 12.3 DB checks of the automatic cases and their possible UI replacements

The table groups the DB checks used by the 25 cases that call SQL. **Possible** means a UI source is known to exist. **To inspect** means the source is not confirmed. **None** means no UI equivalent is expected. All of these must be confirmed during Phase 3.

| No | DB check (`checks.json`) | Used by | What it verifies | UI replacement | Status |
|---|---|---|---|---|---|
| 12.3.1 | `wo` | TC-WO-010, 050, 060, 072, TC-WO-020, 021 | Work order header, status, lines, store rows | Work order screen and list: number, status, lines, totals. Store rows: none. | Possible, store rows None |
| 12.3.2 | `wo-payment` (`Get-RRInvoiceRecord`) | Sale flow, PM cases, returns | Invoice number, totals, payment lines | POS Dashboard, Sales tab (answer 1.1.A): invoice number. Totals and payment lines: to inspect on the same tab. | Invoice number: source known, reader not built. Totals and payment lines: To inspect |
| 12.3.3 | `wo-payment` `PaymentInfoJson` | TC-PM-011 to 029 | Every typed payment field is saved under its key | Only if an invoice or payment detail screen shows the fields | To inspect |
| 12.3.4 | `invoice-stock` | TC-WO-040, 041, 043 | Stock out rows, cost, store transactions | Inventory tab Current Qty before and after | Possible for quantity; cost and store rows None |
| 12.3.5 | `return`, `return-by-invoice` | TC-WO-065, 070, 071 | Return documents, refund, stock back | Return Completed screen, Inventory tab | Possible, partly |
| 12.3.6 | `day` | REG-APP-002, TC-POS-009, 013, 027, 034, 035 | Day totals of the branch: invoices, VAT, payments, purchase VAT | Dashboard figures, before and after the run's own documents | Partially: the deltas can be checked; absolute day totals None |
| 12.3.7 | `item-stock`, `stock-status` | TC-POS-019, TC-WO-072 | Stock counts and status per item | Inventory tab counters and item rows | Possible |
| 12.3.8 | `customer`, `item-setup` | TC-WO-021, TC-VIS-014 | Price list, vehicle and customer data | Cart price, vehicle screen | Possible, partly |
| 12.3.9 | `payment-setup` | TC-PM-001, 002 | Payment methods and card types configured | Payment screen lists | Possible |
| 12.3.10 | `stores`, `branches` | Settings, detection | Lookups | None (section 10.2.1) | None |
| 12.3.11 | Data-arrival check (`Test-RRWoInDb`) | Start of run | MAC1 data reaches the QA database | Not applicable in mode B | Not applicable |

### 12.4 Technical limitations of mode B

| No | Limitation | Consequence | Status |
|---|---|---|---|
| 12.4.1 | The sale flow takes the invoice number from SQL (7.7). The returns (TC-WO-065, 070, 071) search by that number. | The source is the POS Dashboard Sales tab (answer 1.1.A). A reader that finds the run's invoice there (by work order, time or amount) must be built in Phase 3. Until then these cases end Blocked with "invoice number not available without DB", not skipped. | Verified (code); UI source confirmed by the user, layout to inspect |
| 12.4.2 | Day totals include every document of the branch, including documents of other testers on the same branch (decision 5) | Only the change caused by the run can be checked in the UI, and only if no one else works on the branch during the run | Assumed |
| 12.4.3 | Store transactions, batch cost and document links (stock chain check) are not shown in the UI | Reported Not Verified in mode B | Verified |
| 12.4.4 | `PaymentInfoJson` keys | Not Verified, unless a MAC1 screen shows the saved payment details | Unknown |
| 12.4.5 | Input VAT (purchase invoices) is not created by the tool | Only "no change during the run" can be checked | Verified |
| 12.4.6 | Replacing DB checks with UI checks adds new UI steps to existing cases | This changes automation flows. It needs separate approval, case by case (Phase 3). | Verified |

---

## 13. Security recommendations (updated)

| No | Item | Recommendation | Decision |
|---|---|---|---|
| 13.1 | SQL credentials | Never in the ZIP. `sqlUser` and `sqlPasswordEnc` live only in `user.json` and `user.secrets.json`. `Package.ps1` fails the build if the Team file, defaults or any shipped file contains a SQL login name or a non-empty `*Enc` value. | 6 |
| 13.2 | SQL authentication | Keep the existing SQL login with the password encrypted by DPAPI for the current Windows user. The per-tester login of revision 1 is deferred. | 6 |
| 13.3 | Testers without SQL access | Mode B needs no SQL client, server access or credentials. The tool uses the .NET SqlClient built into Windows; it does not need SQL Server or SSMS installed. Mode B does not load or call it. | 6, 7 |
| 13.4 | Windows user isolation | User and secrets files in the user's own profile; no import of another user's settings (11.2 rule 4) | 3 |
| 13.5 | DPAPI decrypt error | Report "saved by another Windows user or PC, enter it again", not "no password saved" (4.2.2) | 3 |
| 13.6 | Clearing passwords | A Clear action for each saved password (4.2.1) | 3 |
| 13.7 | `login.json` | Deleted by the server when the runner exits or fails; never added to the run ZIP | 6 |
| 13.8 | `TrustServerCertificate=true` | Keep for now as an accepted risk on the company network; record it in the README | 6 |
| 13.9 | Mode B guarantee | The single connection switch (12.2 rule 1) is the control. The test is that no TCP connection to the SQL port is opened during a mode B run. | 7 |
| 13.10 | `.env` | Not used by the tool and refused by `Package.ps1`; keep it so | 6 |

---

## 14. Reporting (decision 8)

| No | Where | Required content | Today |
|---|---|---|---|
| 14.1 | Run header (`run.json`, page header) | Execution mode, tester, date, build (typed and read from About), environment, company, branch (confirmed), stores (or Not detected), workday opening time | Tester, build, environment, company and branch from settings; no mode, no detection |
| 14.2 | Word report, first page | Same as 14.1, plus a banner in mode B: "Database checks were not executed. N checks were replaced by UI checks; M are Not Verified." | No mode, no banner |
| 14.3 | Word report, new section "DB validation coverage" | Table per case: DB Verified, UI Verified, Not Verified, with the reason | Skipped checks listed per case only |
| 14.4 | Results summary and exports (TSV, zip) | Mode column and coverage counts | No |
| 14.5 | Detected environment | Values, source (Screen or Database), confirmed by whom and when | No |
| 14.6 | Case outcomes | UI outcome and DB coverage shown side by side, never merged into one Pass | Merged |

---

## 15. Missing validation and risks on another Windows machine

| No | Item | Level | Status |
|---|---|---|---|
| 15.1 | Personal values in the ZIP (section 2 item 1) | High | Verified |
| 15.2 | Shared `config/settings.json` for all Windows users of a tool folder | High | Verified |
| 15.3 | No detection and confirmation of company, branch and stores before a run | High | Verified |
| 15.4 | No mode; SQL always tried; `needsDb` cases end Not run | High | Verified |
| 15.5 | Flow data (invoice number) only from SQL | High for mode B | Verified |
| 15.6 | Screen size and scale other than 1920 x 1080 at 100 percent; menu fix of 2026-12-19 not yet tried in a full run; About fails at 125 percent | High until tested | Verified |
| 15.7 | No settings format checks | Medium | Verified |
| 15.8 | DPAPI error hidden | Medium | Verified |
| 15.9 | OCR language pack, PowerShell 5.1 and Full Language mode, `Add-Type` blocked by policy | Medium | Assumed |
| 15.10 | Keyboard layout (Arabic) while the tool types | Medium | Assumed |
| 15.11 | Tool in a shared network folder or a read-only folder | Medium | Verified (design) |
| 15.12 | Two testers on the same branch at the same time (shared workday and cashbox, decision 5). Not allowed for now (answer 1.1.C). The rule is kept by the team; the tool cannot detect it. | Medium | Assumed |
| 15.13 | Shared vehicles: a case is Blocked when both vehicles have an open work order made by someone else. Accepted by decision 4; the report states the reason. | Low (accepted) | Verified |
| 15.14 | Use of the PC during a run | Medium | Verified |

---

## 16. Required tests

### 16.1 Configuration tests

| ID | Test | Expected |
|---|---|---|
| T-01 | Fresh install from the ZIP for a new Windows user | Team values loaded; User values empty; detection and confirmation required before a run |
| T-02 | Upgrade on the maintainer's PC with the old `config/settings.json` | Values imported for this Windows user only; backup kept; Smoke run gives the same results as before |
| T-03 | Second Windows user starts the same tool folder | No value of the first user is shown or used |
| T-04 | DPAPI password saved by another user | Message says it was saved by another user; asks again |
| T-05 | Clear each password | Next run asks for it |
| T-06 | ZIP build with a User key or a password in the Team file | Build fails with the file and key named |
| T-07 | Every key appears on the page in its layer; a new key needs no whitelist edit | Pass |
| T-08 | Team file changed by the QA lead, ZIP rebuilt, tester updates | Team values change; User values kept |

### 16.2 Environment detection tests

| ID | Test | Expected |
|---|---|---|
| T-10 | Detection on the reference PC, day open | Company, branch, workday time and cashbox line read from the screen; branch ID and stores from SQL in mode A |
| T-11 | Detection with the day closed | Workday shown as closed; cashbox line `-- / --` |
| T-12 | Detection in mode B | No SQL call; branch ID and stores shown as Not detected |
| T-13 | MAC1 signed into a branch other than the confirmed one | Run asks for confirmation again; does not start silently |
| T-14 | Detection at 125 percent and at 1366 x 768 | Same values as at the reference size |
| T-15 | A value cannot be read (for example the cashbox) | Card shows Not detected; the report says the same |

### 16.3 Mode A tests

| ID | Test | Expected |
|---|---|---|
| T-20 | Full run, SQL reachable, online branch | All cases run with DB checks; report says Mode A; coverage table shows DB Verified |
| T-21 | SQL not reachable at start | Run does not start; page offers mode B |
| T-22 | Local database branch with Sync working | Sync, data-arrival check passes, DB checks run |
| T-23 | Local database branch with Sync failing | DB checks after that point Not Verified with the reason; report header shows it |
| T-24 | Compare the mode A results with the last reference run (20261218-0554) | No case changes outcome except the cases that were Not run for lack of DB |

### 16.4 Mode B tests

| ID | Test | Expected |
|---|---|---|
| T-30 | Full run in mode B on a PC with no SQL access (SQL port blocked) | All cases run; none is skipped as "needs the database" |
| T-31 | Network trace during a mode B run (for example `Get-NetTCPConnection` on port 55009 every few seconds) | No connection to the SQL server at any time |
| T-32 | Settings DB lookups, Test connection and manual DB checks while in mode B | Refused with "Mode B: no database" |
| T-33 | Case with a UI replacement (for example stock quantity on the Inventory tab) | Check reported UI Verified |
| T-34 | Case with no UI equivalent (for example store transaction rows) | Check reported Not Verified; case is Needs investigation, not Passed |
| T-35 | Return cases in mode B | They use the invoice number read from the screen; if none is available, Blocked with the reason, never skipped |
| T-36 | Word report of a mode B run | Mode on the first page, banner, coverage table with every Not Verified item |
| T-37 | Same build, mode A run and mode B run | UI outcomes match; DB coverage differs only as reported |

### 16.5 Existing tests kept from revision 1

The tests for screen sizes (full run at 125 percent and at 1366 x 768), PC checks (OCR, language mode), the runs folder location, and the stopped-run voiding of the tool's own work orders (TC-WO-001 after a stop) all still apply. Every change also needs the existing automatic Smoke run on the reference PC.

---

## 17. Revised implementation plan

| Phase | Step | Content | Exit criterion |
|---|---|---|---|
| 1 | 1.1 | Split configuration into Application, Team (shipped), User (per Windows user), Machine. Resolver, legacy import for the same Windows user only, Package guard. | T-01 to T-08 |
| 1 | 1.2 | Execution mode choice (A or B) on the page and in the run header; mode B connection switch in `lib/Db.ps1` and the server routes; mode A refuses to start without SQL | T-21, T-30 (cases may still be Blocked), T-31, T-32 |
| 1 | 1.3 | `needsDb` cases run in mode B. A DB check in mode B is reported Not Verified instead of skipped. Coverage section and mode banner in the report. | T-34, T-36 |
| 2 | 2.1 | Environment detection from the screen (company, branch, workday, cashbox, version, online or local database) and the confirmation card | T-10, T-11, T-12, T-13, T-15 |
| 2 | 2.2 | Mode A lookups for branch ID and stores, after the branch-to-store link is verified in the knowledge base | T-10 in mode A |
| 3 | 3.1 | Inspect the POS Dashboard Sales tab (invoice number, answer 1.1.A): columns, totals, order, how the run's invoice is found. Inspect MAC1 for the payment details of 12.3.3. | Findings recorded; business questions raised if needed |
| 3 | 3.1a | Reader for the Sales tab invoice and for the Cash Register opening time line | Return cases run in mode B with the invoice number from the screen (T-35) |
| 3 | 3.2 | UI replacements of DB checks, case by case. Each case change goes to the user for approval before it is made, because it changes an automation flow. | T-33, T-35, T-37 |
| 4 | 4.1 | Screen and timing configuration; finish 125 percent (About) | T-14 and the screen size tests |
| 4 | 4.2 | PC checks (OCR, language mode, keyboard layout), runs folder location, README for new testers | Tests of 16.5 |
| Deferred | - | Per-tester SQL login or Windows authentication; parallel-tester warning on a shared branch | When the decisions change |

---

## 18. Closing summary

### 18.1 Updated architecture

There are five layers: Application (shipped, maintainer), Team (shipped in the ZIP, shared project data and vehicles, no credentials), User (per Windows user, in the user profile, own branch, stores, logins and encrypted passwords), Machine (per PC, MAC1 path, runs folder, work order registry) and Run (detected environment, confirmed by the tester, with the execution mode). Two execution modes are available. Mode A runs UI and DB checks. Mode B runs every case through the UI behind a hard switch that opens no SQL connection, and reports each DB validation as UI Verified or Not Verified.

### 18.2 Revised implementation plan

1. **Phase 1:** configuration layers, execution modes, and reporting of the mode and DB coverage.
2. **Phase 2:** environment detection and confirmation.
3. **Phase 3:** UI sources and UI replacements of DB checks, approved case by case.
4. **Phase 4:** screen sizes, PC checks, team README.

Section 17 has the details.

### 18.3 Files expected to change in Phase 1

| No | File | Change |
|---|---|---|
| 18.3.1 | `app/lib/Common.ps1` | Layer resolver, legacy import for the same Windows user, secrets file, DPAPI error text, clear actions, whitelist from the layer key lists |
| 18.3.2 | `app/data/defaults.json` | Split into the new files; personal values and `sqlUser` removed from what ships |
| 18.3.3 | `app/data/team.json` (new) | Team values, including `autoDiscount`; no default mode (answer 1.1.D) |
| 18.3.4 | `app/data/app-config.json` (new) | Application constants that are read from configuration in Phase 1 (port range at least) |
| 18.3.5 | `app/lib/Db.ps1` | Mode B connection switch in `New-RRConnection` and `Test-RRWoInDb` |
| 18.3.6 | `app/server.ps1` | Mode in `/api/auto/start`; precheck, `/api/db/test` and `/api/db/check` obey mode B; paths of User and Machine files; `login.json` clean-up |
| 18.3.7 | `app/auto/Run-Auto.ps1` | Mode parameter; no `Test-RRConnection` or `Test-RRDbFresh` in mode B; `needsDb` rule; Not Verified instead of skipped; coverage data in results |
| 18.3.8 | `app/auto/Mac1Flows2.ps1` | Path of `auto-wos.json` moved to the Machine folder (logic unchanged) |
| 18.3.9 | `app/web/app.js` | Mode choice, Settings grouped by layer, coverage display |
| 18.3.10 | `app/lib/WordReport.ps1` | Mode on the first page, mode B banner, coverage section |
| 18.3.11 | `build/Package.ps1` | Ships `team.json` and `app-config.json`; refuses credentials and User keys |
| 18.3.12 | `README.md` | Modes, layers, first start for a new tester |

`app/auto/Cases.ps1` and `Cases2.ps1` are not expected to change in Phase 1. The case steps stay as they are. Only the runner decides how a DB check is reported in mode B.

### 18.4 Potential regression risks

| No | Risk | Level | Control |
|---|---|---|---|
| 18.4.1 | The resolver returns a value different from today's merge, and a case reads another item or vehicle | High | T-02 and a full mode A run compared with run 20261218-0554 |
| 18.4.2 | Legacy import misses a value or a password on the maintainer's PC | Medium | T-02, backup of the old file |
| 18.4.3 | The mode B switch blocks a SQL call that mode A needs (wrong mode passed to the runner) | High | T-20, T-24 |
| 18.4.4 | A missed SQL path still connects in mode B | High | T-31 network trace |
| 18.4.5 | `needsDb` cases run in mode B before Phase 3 and end Blocked (invoice number missing) | Medium, expected | Reported with the reason. QA leads see that mode B is partial until Phase 3. |
| 18.4.6 | Moving `auto-wos.json` loses the list of open tool work orders; the tool then leaves them open | Medium | Copy the old file on first start; TC-WO-001 after a stopped run |
| 18.4.7 | Report changes break the Word file or the run ZIP | Medium | T-36 on a mode A and a mode B run; open both reports in Word |
| 18.4.8 | Settings page grouping hides a field that was editable before | Low | T-07 |

### 18.5 Questions that still need confirmation

| No | Question | For |
|---|---|---|
| 18.5.1 | **Answered (1.1.A):** the POS Dashboard Sales tab. Still open: its columns and totals, and how the run's invoice is found there. | Technical, inspection of MAC1 |
| 18.5.2 | Does any MAC1 screen show the saved payment details (the `PaymentInfoJson` fields)? | Technical, inspection of MAC1 |
| 18.5.3 | **Answered (1.1.B):** the time the day was opened. | Closed |
| 18.5.4 | Which stores belong to a branch (the link between `GenBranch` and `InvStore`)? It must be verified from metadata before stores can be detected in mode A. | Technical, database metadata |
| 18.5.5 | Can a store be seen anywhere in the MAC1 UI, so that mode B can show it? | Technical, inspection of MAC1 |
| 18.5.6 | In mode B on a local database branch, should the tool still press Sync? It is not needed for verification, but it sends the run's documents to the server. | Business |
| 18.5.7 | **Answered (1.1.C):** not allowed for now; kept as a team rule. | Closed |
| 18.5.8 | When a case ends Needs investigation only because a check is Not Verified in mode B, can the QA lead accept the UI result for the release? | QA lead |
| 18.5.9 | **Answered (1.1.D):** no default; the tester chooses for every run. | Closed |
| 18.5.10 | Must laptops at 125 percent be supported in this release? | QA lead |

Nothing in this report has been implemented. Implementation starts only after this revision is reviewed and approved.
