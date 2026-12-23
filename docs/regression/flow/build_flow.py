"""Builds Regression_Flow.md and Regression_Flow.tsv: the 165 regression cases in one business flow.

Edit STAGES to change the order, then run: python docs/regression/flow/build_flow.py
Titles and levels come from runs/Run91_cases.md (export of suites 2181, 2182, 2183).
The script stops if a case is missing, repeated or unknown.
"""
import re, sys
from collections import Counter
from pathlib import Path

HERE = Path(__file__).resolve().parent
SRC = HERE.parent / "runs" / "Run91_cases.md"

# Suites as read from Azure DevOps on 23/12/2026: Smoke 25, Core 103, Full 37
EXPECTED = {"Smoke": 25, "Core": 103, "Full": 37}

# Still in the DevOps suites but not run: case -> reason
EXCLUDED = {}

# (title, purpose, [(case, needs, note)])
STAGES = [
 ("Sign in and company", "Enter the app as the cashier does and confirm the right company.", [
  ("REG-APP-001", "", ""),
  ("TC-SGN-020", "", "Close and reopen MAC1; log out, then sign in again"),
  ("TC-GDB-012", "", ""),
  ("TC-CPR-003", "Portal", ""),
 ]),
 ("Open the day and bring data from the Portal", "The day is open and the master data of the run is in the app.", [
  ("REG-APP-002", "", "Take the dashboard baseline right after it"),
  ("REG-PRT-001", "Portal", ""),
  ("REG-INT-001", "Portal", ""),
  ("TC-WO-082", "Portal", ""),
  ("REG-APP-003", "Portal", ""),
  ("TC-ABT-012", "", "Read directly after the Sync of TC-WO-082"),
 ]),
 ("Printers and sticker settings", "Everything needed for printing is set before the first sale.", [
  ("TC-DSH-005", "Setting", "Remove the printer assignment first; uses an invoice of round 1. TC-SOC-032 assigns it again"),
  ("TC-SOC-012", "Printer", ""),
  ("TC-SOC-030", "Printer", ""),
  ("TC-SOC-032", "Printer", "Leaves the printer assigned for stages 11 and 12"),
  ("TC-SST-007", "", "Invalid values first"),
  ("TC-SST-003", "", "Leaves the item configured for stage 12"),
 ]),
 ("Vehicle, customer, mileage and bay", "Start the Work Order: find or add the vehicle, enter the mileage, choose the bay.", [
  ("TC-WO-001", "", ""),
  ("TC-WO-003", "", ""),
  ("TC-VEH-008", "", ""),
  ("TC-VEH-004", "", "New vehicle form: invalid values first"),
  ("TC-VEH-015", "", "Same form"),
  ("TC-WO-004", "", "Same form, now saved with valid values"),
  ("TC-MOB-009", "", "New customer form: invalid number first"),
  ("TC-MOB-006", "", "Same form"),
  ("TC-CUS-004", "", ""),
  ("TC-CUS-014", "", "Completes its Work Order, then Sync"),
  ("TC-MIL-002", "", ""),
  ("TC-MIL-003", "", ""),
  ("TC-MIL-008", "", "User with the override permission"),
  ("TC-MIL-011", "", "Completes a Work Order"),
  ("TC-BAY-005", "Setting", "Bay capacity 1"),
  ("TC-BAY-006", "Setting", "Completes the Work Order of TC-BAY-005"),
  ("TC-BAY-007", "Setting", "Bay capacity 0; restore the bay after it"),
  ("TC-WO-064", "", "Two open Work Orders"),
 ]),
 ("New items from the Work Order", "The forms open from a Work Order (Quick Add Item), so one must be open.", [
  ("TC-IFP-014", "", "Invalid price first"),
  ("TC-IFP-016", "", "Create the run's product, price 50.00 or less, used in stages 6 and 13"),
  ("TC-IFP-007", "", ""),
  ("TC-IFP-017", "", "Finds the product of TC-IFP-016"),
  ("TC-IFS-009", "", ""),
 ]),
 ("Opening balance and stock", "Give the run's product a quantity before it is sold.", [
  ("TC-OB-004", "", ""),
  ("TC-OB-017", "", "For the product of TC-IFP-016; note Inventory Value before and after"),
  ("TC-OB-018", "", "The balance of TC-OB-017"),
  ("TC-OB-019", "", "The product of TC-OB-017 is now already opened"),
  ("TC-OB-022", "", ""),
  ("TC-OB-023", "", ""),
  ("TC-WF-002", "Setting", "EnableWorkflow = No"),
  ("TC-WF-004", "Setting", "Same setting; restore it after the case"),
  ("TC-ITD-008", "", ""),
 ]),
 ("Cart, price and discount", "Build the cart and check every amount before payment.", [
  ("TC-WO-010", "", ""),
  ("TC-WO-020", "", "Same line as TC-WO-010"),
  ("TC-WO-012", "", "Cart with one Car Wash line"),
  ("TC-WO-014", "", ""),
  ("TC-WO-031", "", "Service and product"),
  ("TC-WO-013", "", "Use a cart with a service and a product, as in TC-WO-031"),
  ("TC-WO-021", "", "Vehicle with a customer price list"),
  ("TC-ITD-010", "", "Price for this voucher only"),
  ("TC-ITD-011", "", "Price for all next vouchers; restore the price"),
  ("TC-ITD-021", "", ""),
  ("TC-ITD-019", "", ""),
  ("TC-WO-024", "", "Refused discount first"),
  ("TC-WO-033", "", "Then the accepted discount"),
 ]),
 ("Service packages", "Create a package, add it to the Work Order and reopen it.", [
  ("TC-IFSP-012", "", ""),
  ("TC-IFSP-007", "", ""),
  ("TC-IFSP-013", "", ""),
  ("TC-IFSP-014", "", ""),
  ("TC-SPS-015", "", ""),
  ("TC-SPS-014", "", ""),
  ("TC-SPD-004", "", "The package of TC-SPS-014"),
 ]),
 ("Vehicle Advisory (VIS)", "One visit of vehicle 1111BBB from the advice to the history.", [
  ("TC-VIS-030", "", ""),
  ("TC-VIS-037", "", ""),
  ("TC-VIS-038", "", ""),
  ("TC-VIS-014", "", ""),
  ("TC-VIS-046", "", "Add a compatible item as in TC-VIS-014"),
  ("TC-VIS-021", "", "Take its item count query before TC-VIS-030"),
  ("TC-VIS-050", "", "Pay the Work Order first, then open the vehicle again"),
 ]),
 ("Payment", "Cash, then card, then the digital methods.", [
  ("TC-WO-040", "", "Pays the cart of TC-WO-031"),
  ("TC-DRW-001", "Drawer", "Same payment as TC-WO-040"),
  ("TC-WO-070", "", "Stock query for the invoice of TC-WO-040"),
  ("TC-WO-071", "", "Stock query for the service line of the TC-WO-040 invoice"),
  ("TC-WO-043", "", "Cash and Credit Card"),
  ("TC-DRW-003", "Drawer, Setting", "One cash and one card sale"),
  ("TC-DRW-004", "Drawer, Setting", "Restore the drawer mode after it"),
  ("TC-PM-002", "", ""),
  ("TC-PM-011", "", ""),
  ("TC-PM-020", "", "Invalid mobile number first"),
  ("TC-PM-026", "", "Note the Cash tab before paying"),
  ("TC-PM-017", "", ""),
  ("TC-PM-022", "", ""),
  ("TC-PM-028", "", "Note the Executive Summary before paying"),
  ("TC-PM-023", "", ""),
  ("TC-PM-024", "", ""),
 ]),
 ("Invoice, printing and sharing", "Check, print and send a paid invoice.", [
  ("TC-SOC-039", "Setting", "Share Option Configurations, Sales Invoice, Hard Copy: Auto print off before paying; restore it after the case"),
  ("TC-WO-053", "Printer", ""),
  ("TC-SOC-036", "Printer", ""),
  ("TC-VCL-009", "Printer", ""),
  ("TC-SOC-040", "", "Customer with an email the tester can open"),
  ("TC-DSH-010", "Phone", "Sends a real SMS; test customer only"),
  ("TC-DSH-017", "", "After printing and sending"),
  ("TC-SOC-047", "Printer", "Unplug the printer; plug it in again after it"),
 ]),
 ("Service reminder sticker", "Uses the items configured in stage 3.", [
  ("TC-SST-012", "Printer", ""),
  ("TC-SST-013", "Printer", ""),
  ("TC-SST-032", "Printer", ""),
  ("TC-SST-029", "Printer", ""),
  ("TC-SST-034", "Printer", ""),
  ("TC-SST-047", "Printer", ""),
  ("TC-SST-049", "Printer", ""),
  ("TC-SST-018", "Printer", ""),
  ("TC-SST-027", "Printer", "Same Work Order as TC-SST-018"),
  ("TC-SST-038", "Printer, Setting", "Share Option Configurations, Service Reminder Stickers, Hard Copy: Auto print on. Pay a Work Order with a configured item"),
  ("TC-SST-039", "Printer, Setting", "Same setting: Auto print off. Restore it after the case"),
 ]),
 ("Void and return", "Undo sales after the normal sales are done.", [
  ("TC-WO-072", "", "Void a Work Order that has a product"),
  ("TC-WO-065", "", "Cash refund limit in QA is 50.00: return the invoice of a cheap service"),
  ("TC-WO-073", "", "Sell and return the run's product (50.00 or less), so the limit does not block it"),
  ("TC-PM-029", "", "Invoice of 50.00 or less paid with a digital method"),
 ]),
 ("Portal check of the run", "The same documents, seen from the Portal.", [
  ("TC-WO-080", "Portal", "Work Order and invoice of TC-WO-040"),
  ("REG-PRT-002", "Portal, Phone", "The phone scans the QR code"),
  ("TC-WO-081", "Portal", "Work Order voided in TC-WO-072"),
  ("TC-WO-084", "Portal", "Return of TC-WO-065"),
  ("REG-PRT-003", "Portal", "Same return"),
 ]),
 ("POS Dashboard", "All documents of the run exist now, so each figure is checked once against the database.", [
  ("TC-POS-005", "", "Overview: sales"),
  ("TC-POS-007", "", ""),
  ("TC-POS-013", "", ""),
  ("TC-POS-009", "", "Possible only when the day before the run had no sales"),
  ("TC-POS-017", "", "Overview: Work Orders"),
  ("TC-POS-071", "", ""),
  ("TC-POS-022", "", "Overview: cash"),
  ("TC-POS-074", "", ""),
  ("TC-POS-023", "", ""),
  ("TC-POS-027", "", ""),
  ("TC-POS-031", "", "Executive Summary"),
  ("TC-POS-034", "", ""),
  ("TC-POS-035", "", "Note Input VAT first, then submit a Purchase Invoice in MAC1 on the run day (Operations, Purchase Invoice: Air Filter 041, 100.00 + VAT 15.00, as in Run 84). Check with G-REG2"),
  ("TC-POS-036", "", "Output VAT minus Input VAT"),
  ("TC-POS-029", "", ""),
  ("TC-POS-043", "", "Sales tab"),
  ("TC-POS-046", "", ""),
  ("TC-POS-079", "", ""),
  ("TC-POS-078", "", ""),
  ("TC-POS-058", "", "Cash tab"),
  ("TC-POS-086", "", ""),
  ("TC-POS-019", "", "Inventory"),
  ("TC-POS-063", "", "Inventory tab"),
  ("TC-POS-087", "", "Search Air Filter 039 (Cancelled, 50 in stock on 23/12/2026). Check with G-REG1"),
 ]),
 ("Reports", "The reports must agree with the dashboard figures of stage 15.", [
  ("TC-RPE-003", "", ""),
  ("TC-RPE-002", "", ""),
  ("TC-WOR-003", "", ""),
  ("TC-WOR-005", "", ""),
  ("TC-RPE-006", "", ""),
  ("TC-RPE-015", "", ""),
  ("TC-RPE-013", "", ""),
 ]),
 ("Close the day, then the next day", "Leave one Work Order pending before Close Day. The next day is opened on the next date.", [
  ("TC-CD-025", "", "Close the run's day; keep the pending Work Order"),
  ("TC-RPE-011", "", "End of Day report of the closed day"),
  ("TC-WO-063", "Next day", "Open the new day, then complete the pending Work Order"),
  ("TC-POS-075", "Next day", "Deposit cash of the day closed in TC-CD-025"),
 ]),
 ("Users, OTP and account security", "Last on purpose: these cases change users or can lock an account. Never use the run user for wrong passwords.", [
  ("TC-SST-051", "User Role, Setting", "Deny the sticker permission for Branch Manager, test, restore at once"),
  ("TC-MIL-010", "User Role, Setting", "Workorder allowed, mileage override on Deny for Branch Manager, test, restore at once"),
  ("TC-USR-012", "Second user", ""),
  ("TC-USR-008", "User Role", "Unblock Role at the end"),
  ("TC-CUS-009", "OTP", ""),
  ("TC-SGN-001", "OTP", ""),
  ("TC-SGN-016", "OTP", ""),
  ("TC-SGN-019", "Second user", "Test user only, not the shared QA user"),
  ("TC-GDB-017", "", "Cancel at the end; the company must stay"),
  ("TC-ABT-013", "Network off", "Run at the PC, not over remote desktop"),
  ("TC-SGN-009", "Second user", "Use usernot, never m98 or Role. Locks the account, so it is the very last case"),
 ]),
]

cases = {}
for m in re.finditer(r"^\W*### \[(\w+)\] (\d+) (\S+) — (.+)$", SRC.read_text(encoding="utf-8-sig"), re.M):
    cases[m[3]] = (m[1], m[2], m[4].strip())

# Title changed on DevOps on 23/12/2026, after the export
cases["TC-SST-039"] = cases["TC-SST-039"][:2] + ("Do not print stickers automatically when Auto print is off in Share Options",)

order = [c for _, _, rows in STAGES for c, _, _ in rows]
errors = [f"repeated: {c}" for c, n in Counter(order).items() if n > 1]
errors += [f"missing: {c}" for c in cases if c not in order and c not in EXCLUDED]
errors += [f"unknown: {c}" for c in order if c not in cases]
errors += [f"excluded but in a stage: {c}" for c in order if c in EXCLUDED]
if not errors:
    got = Counter(cases[c][0] for c in order + list(EXCLUDED))
    errors += [f"{k}: {got[k]} instead of {v}" for k, v in EXPECTED.items() if got[k] != v]
total = Counter(cases[c][0] for c in order if c in cases)
if errors:
    sys.exit("\n".join(errors))

md = ["# Regression Flow: one order from start to end", "",
      "| Item | Value |", "|---|---|",
      "| Status | Two rounds in one Test Run approved by the QA lead on 23 December 2026. The cases inside the DevOps suites 2181, 2182 and 2183 have the same order (Reorder_Suites.ps1) |",
      f"| Content | The {len(order)} cases of Test Plan 2115: Smoke {total['Smoke']}, Core {total['Core']}, Full {total['Full']}. No case added, removed or moved to another level |",
      "| Built by | build_flow.py (edit the order there, not in this file). Regression_Flow.tsv has the same run order for scripts |",
      "", "## 1. How to run it", "",
      "1. Create one Test Run for the release and record both rounds in it.",
      "2. Round 1, Smoke: run the 25 cases of section 4 in order. Any failure stops the run and the build is reported as rejected; round 2 does not start.",
      "3. Round 2: run the other cases of section 5, stage 1 to 18. Smoke cases are not repeated. For a Core release, skip the Full cases; if a skipped case makes data that a later case needs, prepare that data first.",
      "4. Needs: Printer, Drawer, OTP, Phone (SMS or QR scan), Portal, User Role, Second user (another account), Next day, Network off. Setting means a setting is changed for the case and restored after it.",
      "", "## 2. Stages", "", "| Stage | Name | Round 1: Smoke | Round 2: Core | Round 2: Full | Total |", "|---|---|---|---|---|---|"]
for i, (t, _, rows) in enumerate(STAGES, 1):
    n = Counter(cases[c][0] for c, _, _ in rows)
    md.append(f"| {i} | {t} | {n['Smoke']} | {n['Core']} | {n['Full']} | {len(rows)} |")
md.append(f"| | Total | {total['Smoke']} | {total['Core']} | {total['Full']} | {len(order)} |")
md += ["", "## 3. Prepare before round 1", "",
       "1. Read the build from About and the Portal version.",
       "2. Printer, cash drawer and OTP: use them if they are available. If not, follow the rule below.",
       "3. The printer is assigned to Sales Invoice, one item has sticker reminders, and Auto print is on for Service Reminder Stickers (Share Option Configurations, Hard Copy). The Core cases that check these settings (TC-SOC-032, TC-SST-003) run only in round 2, but the Smoke print cases need them.",
       "4. Second user: Role (.env), role Branch Manager. Claude sets the permission a case needs in Administration > Permissions, notes the original value and restores it right after the case. The role is shared by 5 users.",
       "5. Claude prepares the data: the Purchase Invoice on the run day (step of TC-POS-035) and the inactive item (Air Filter 039, already there).",
       "", "### Printer, drawer or OTP not available", "",
       "Decision of the QA lead, 23 December 2026: these cases count as Passed in the next runs.", "",
       "1. It applies only to cases with Printer, Drawer or OTP under Needs, and only to the part that needs the device.",
       "2. Run everything that can be checked on the screen, in the PDF and in the database. A failure seen there is recorded as Failed.",
       "3. Otherwise record Passed, and start the comment with: `[Accepted by QA lead, device part not checked]`, then say what was not checked.",
       "4. The report shows the number of these cases on its own line and lists them, so nobody reads them as tested on a device."]
tsv = ["Order\tRound\tStage\tStageName\tStep\tCase\tTCID\tLevel\tTitle\tNeeds\tNote"]
HEAD = ["| Step | Level | Case | DevOps ID | Test | Needs | Note |", "|---|---|---|---|---|---|---|"]
k = 0
def add(step, rnd, i, t, c, need, note):
    global k
    k += 1
    lv, tid, title = cases[c]
    md.append(f"| {step} | {lv} | {c} | {tid} | {title} | {need} | {note} |")
    tsv.append("\t".join(map(str, (k, rnd, i, t, step, c, tid, lv, title, need, note))))
md += ["", "## 4. Round 1: Smoke", ""] + HEAD
for i, (t, _, rows) in enumerate(STAGES, 1):
    for c, need, note in rows:
        if cases[c][0] == "Smoke":
            add(f"S{k + 1}", 1, i, t, c, need, note)
md += ["", "## 5. Round 2: Core and Full"]
for i, (t, why, rows) in enumerate(STAGES, 1):
    md += ["", f"### Stage {i}. {t}", "", why, ""] + HEAD
    rest = [x for x in rows if cases[x[0]][0] != "Smoke"]
    for j, (c, need, note) in enumerate(rest, 1):
        add(f"{i}.{j}", 2, i, t, c, need, note)
assert k == len(order)
if EXCLUDED:
    md += ["", "## 6. Not run", "", "| Level | Case | DevOps ID | Test | Reason |", "|---|---|---|---|---|"]
    md += [f"| {cases[c][0]} | {c} | {cases[c][1]} | {cases[c][2]} | {why} |" for c, why in EXCLUDED.items()]
(HERE / "Regression_Flow.md").write_text("\n".join(md) + "\n", encoding="utf-8")
(HERE / "Regression_Flow.tsv").write_text("\n".join(tsv) + "\n", encoding="utf-8")
print("OK", len(order), "cases,", len(STAGES), "stages")
