# Builds QA Task 2479 in the fixed layout (agreed 2026-12-08, CLAUDE.md "QA Task layout"): the table summary first
# (1 execution info, 2 results, 3 findings, 4 notes, 5 not run, recommendation, 6 details), then the story text line by line
# with the QA block and that line's screenshots under every line, then integration checks.
# v4 (2026-12-10): story rev 16 (Credit Card with card types, Redeemed Points removed, no second digital method), Run 87.
# Output: Task2479_description_v4.html.
import json, html, os
from collections import OrderedDict
D = os.path.dirname(os.path.abspath(__file__))
U = "https://devops2.minerets.com/DefaultCollection/Shop/_workitems/edit/"
RUNU = "https://devops2.minerets.com/DefaultCollection/Shop/_TestManagement/Runs?_a=runCharts&amp;runId="
ids = json.load(open(os.path.join(D, "US-2469_Test_Cases_DevOps_IDs.json"), encoding="utf-8-sig"))
cl = json.load(open(os.path.join(D, "US-2469_Test_Cases.json"), encoding="utf-8-sig"))
cases = {c["id"]: c for c in cl}
res = json.load(open(os.path.join(D, "Latest_results.json"), encoding="utf-8-sig"))
att = {}
for fn in ("TC_attachments.json", "Task2479_run87_attachments.json"):
    for k, v in json.load(open(os.path.join(D, fn), encoding="utf-8-sig")).items():
        v = [v] if isinstance(v, dict) else (v or [])
        att.setdefault(k, []).extend(v)
H = html.escape
COL = {"Passed": "#107c10", "Failed": "#c5221f", "Not run": "#605e5c"}
BUILD = {"85": "1.2.577", "86": "1.2.577", "87": "1.2.584"}
shown = set()


def img(case, name, nth=0):
    hits = [a for a in att.get(case, []) if a["name"] == name]
    if len(hits) <= nth:
        raise SystemExit("missing image %s %s" % (case, name))
    a = hits[nth]
    kind = "Database (SSMS)" if "_db_" in name else ("Portal" if "_portal_" in name else "System (UI)")
    return '<br><i>%s: %s</i><br><a href="%s"><img src="%s" style="max-width:560px;border:1px solid #ccc;"></a>' % (kind, H(name), a["url"], a["url"])


def link(case):
    return '<a href="%s%d">%s (%d)</a>' % (U, ids[case], case, ids[case])


def qa(case, images=(), extra=""):
    """One QA line: full text the first time, 'details above' after; the line's images always shown."""
    r = res[case]; out = r["outcome"]; note = r["note"]; run = ""
    for p in ("Run 85: ", "Run 86: ", "Run 87: "):
        if note.startswith(p):
            run = p[4:6]; note = note[len(p):]
    word = {"Not run": "Not Run"}.get(out, out)
    head = '<b>QA:</b> %s %s: <b style="color:%s;">%s</b>' % (link(case), H(cases[case]["title"]), COL[out], word)
    if case in shown:
        line = head + " (details above)" + (". " + H(extra) if extra else "")
    else:
        shown.add(case)
        line = head + (", build %s, run %s. " % (BUILD[run], run) if run else ". ") + H(note) + (" " + H(extra) if extra else "")
    for im in images:
        n, nth = (im, 0) if isinstance(im, str) else im
        line += img(case, n, nth)
    return line


def qa_old(case, images, text):
    """Evidence of Run 85/86 kept for a story line, from a case whose scope changed on 10/12/2026."""
    line = '<b>QA (evidence of 08/12/2026, build 1.2.577, before the scope change):</b> %s: %s' % (link(case), H(text))
    for im in images:
        n, nth = (im, 0) if isinstance(im, str) else im
        line += img(case, n, nth)
    return line


def block(*lines):
    return '<div style="margin:4px 0 10px 0;padding:6px 8px;border-left:4px solid #0078d4;background:#f3f9fd;">' + "<br>".join(lines) + "</div>"


def story(text, bold=False):
    t = H(text)
    return "<div><b>%s</b></div>" % t if bold else "<div>%s</div>" % t


def field(name, req):
    return '<div style="margin-top:8px;">&bull; <b>%s</b>: %s</div>' % (H(name), H(req))


# ================= summary (tables) =================
TD = 'style="padding:3px 7px;border:1px solid #ccc;vertical-align:top;"'
TK = 'style="padding:3px 7px;border:1px solid #ccc;vertical-align:top;background:#f1f3f4;font-weight:bold;width:170px;"'
TH = 'style="padding:3px 7px;border:1px solid #ccc;background:#1f3a5f;color:#fff;font-weight:bold;"'


def kv(rows):
    return '<table style="border-collapse:collapse;">' + "".join('<tr><td %s>%s </td><td %s>%s </td></tr>' % (TK, k, TD, v) for k, v in rows) + "</table>"


def grid(head, rows):
    return ('<table style="border-collapse:collapse;"><tr>' + "".join("<td %s>%s </td>" % (TH, h) for h in head) + "</tr>"
            + "".join("<tr>" + "".join("<td %s>%s </td>" % (TD, c) for c in r) + "</tr>" for r in rows) + "</table>")


def bug(n):
    return '<a href="%s%d">Bug %d</a>' % (U, n, n)


s = ['<div style="border:2px solid #0078d4;padding:10px;margin-bottom:14px;background:#f3f9fd;">',
     '<h2 style="margin:0 0 6px 0;">QA Summary: Story 2469, myShop POS - Add a new payment method (Manual) </h2>', "<b>1. Execution info</b>"]
s.append(kv([
    ("Story", '<a href="%s2469">2469</a>: Resolved 08/12/2026; back to Active on 09/12/2026 with new scope (rev 14 and 15: Credit Card with card types, no second digital method, Redeemed Points removed); Task 2522 (reports) added 10/12' % U),
    ("Build", "Runs 85 and 86: MAC1 1.2.577 (build 917), Portal / API / DB 2026.12.08.3. Run 87: MAC1 1.2.584 (10 Dec 2026), Portal / API / DB 2026.12.10.1 (System &amp; Devices &gt; About)"),
    ("Date", "08/12/2026, 14:27 to 17:35 (runs 85 and 86); 10/12/2026, 11:15 to 11:30 (run 87)"),
    ("Tester", "Mohammad Al Shellah"),
    ("Environment", "QA - Company, branch Alshellah, terminal TO_11; customer Mohammad Alshellah; vehicle 1111AAA (BMW M5), Bay QA_INT; service Car Wash 100.00; Portal Finance &gt; Credit Card Type"),
    ("Test cases", 'Plan 1882 &quot;MAC1 - POS&quot;, suite 2482: 38 cases, TC-PM-001 to 030 (2485 to 2514) and TC-PM-031 to 038 (2523 to 2530, added 10/12). On 10/12 TC-PM-001, 004, 008, 014 to 016, 021 and 023 were updated for the new scope'),
    ("Test Runs", '<a href="%s85">Run 85</a>: the check of 08/12/2026 mapped to the test cases (14 Passed, 2 Failed, 14 Not run).<br><a href="%s86">Run 86</a>: the 14 cases not run, 08/12/2026 16:15 to 17:35 (13 Passed, 1 Not run).<br><a href="%s87">Run 87</a>: scope change, 10/12/2026 (8 Passed, 1 Not run). UI, Portal and SSMS screenshots on each result.' % (RUNU, RUNU, RUNU)),
    ("Type of check", "Quick check first (5 invoices), test cases written afterwards; run 87 checks the Credit Card change on the Portal, MAC1 and SSMS. A case is Passed or Failed only when done as written; a case done in part is Not run, with what was covered in the note. Cases whose scope changed on 10/12 are Not run until re-run."),
    ("Database", "SalInvoice, SalInvoiceReceiptInvoice, SalInvoiceReceipt, SalInvoiceReceiptPayment (PaymentMethodID, PaymentAmount, PaymentInfoJson), GenLkpPaymentMethod, FinCreditCardType (card type, saved as PaymentInfoJson.CreditCardTypeID, no FK). Queries Q1 to Q15 in US-2469-Manual-Payment-Methods.sql, executed in SSMS, all Verified."),
    ("Regression", "Plan 2115: TC-PM-011 (Smoke); TC-PM-001, 002, 012 to 016, 020, 023, 024, 026, 028, 029 (Core); TC-PM-019 (Full). Other cases kept local in docs/regression/Regression_Plan.md section 6.9"),
]))
groups = OrderedDict()
for c in cl:
    g = groups.setdefault(c["group"], [0, 0, 0, 0])
    g[0] += 1; g[{"Passed": 1, "Failed": 2, "Not run": 3}[res[c["id"]]["outcome"]]] += 1
tot = [sum(v[i] for v in groups.values()) for i in range(4)]
s.append("<br><b>2. Results (latest result per case, runs 85 to 87, %d cases)</b>" % tot[0])
s.append(grid(["Group", "Cases", "Passed", "Failed", "Not run"], [[H(g)] + [str(x) for x in v] for g, v in groups.items()] + [["<b>Total</b>"] + ["<b>%d</b>" % x for x in tot]]))
s.append("Invoices: run 85 INV - TO_11000197 to 201; run 86 INV - TO_11000202 to 211 and return RTN - TO_11000028 (Q8 to Q10); run 87 INV - TO_11000224 (WO - TO_11000337, Credit Card Visa, Q13).")
s.append("<br><br><b>3. Findings</b>")
s.append(grid(["Bug", "Finding", "Status"], [
    ["3.1 %s (TC-PM-002)" % bug(2483), "Tabby, Tamara, Tasheel and stc Qitaf had no icon on the Payment screen (Run 85).", "Closed 09/12/2026. Retest Passed in Run 87 on 1.2.584: all nine cards show their icon."],
    ["3.2 %s (TC-PM-020)" % bug(2484), "Holder Mobile Number had no format check: &quot;abcd&quot; and &quot;5&quot; were accepted and saved (Run 85).", "Closed 09/12/2026. Retest pending (format still open in question PM-1)."],
    ["3.3 %s, %s, %s" % (bug(2516), bug(2517), bug(2520)), "Other bugs under the story: field hint after entering data (2516), characters could not be typed in the new methods' fields (2517), Close Day did not show the new methods' pictures (2520, Rahaf Abudelleh).", "Resolved, waiting for retest."],
]))
s.append("<br><b>4. Notes and questions</b>")
s.append(grid(["No", "Note"], [
    ["4.1", "Scope change 09/12/2026 (rev 14 and 15): &quot;Replace Visa to be Credit card (Manual), this method will have Multi card type as visa, master, Mada&quot;; multi digital payment not allowed; the same digital payment more than once not allowed (same as Cash); stc Qitaf Redeemed Points removed. The card types come from the Portal form Credit Card Type List (Finance &gt; Credit Card Type); only Submitted types are offered in MAC1."],
    ["4.2", "Payment method IDs changed on 10/12/2026 10:12: 1 Cash, 2 Credit Card, 3 Al Rajhi Mokafaa, 4 Tasheel, 5 Hala, 6 Tabby, 7 Tamara, 8 MISPay, 9 stc Qitaf (before: 2 Mada, 3 Visa, 4 Master, 10 Mokafaa, 11 Tasheel). Old lines were moved per type in three batches (Mada 10:08:53, Visa 10:10:09, MasterCard 10:24:27): 73 Mada, 75 MasterCard, 55 Visa; Mokafaa and Tasheel lines keep their details (Q14, Q15)."],
    ["4.3", "Credit Card is saved as PaymentInfoJson {CreditCardTypeID, CardNumber, TransactionNo}; the card number is kept masked (only the last 4 digits). The story lists no Credit Card fields; MAC1 requires Credit Number, Type and Transaction Number (question PM-11)."],
    ["4.4", "POS Dashboard (Overview chart, Cash tab) shows Credit Card as one method, not split by type; the Cash Register note still reads &quot;Visa, Mada and other electronic payments are excluded from physical cash balance.&quot; (question PM-10). Task 2522 covers the reports."],
    ["4.5", "PaymentInfoJson keeps only the fields that were filled; empty optional fields are not saved; Cash lines save {}. Old stc Qitaf lines keep RedeemedPoints (text)."],
    ["4.6", "INV - TO_11000195 (08/12 13:50, not part of the runs): Mada 499.997 with {&quot;CardType&quot;:&quot;Tabby&quot;}; after the change it is Credit Card type Mada and still carries the CardType key. To be explained."],
    ["4.7", "Holder Email is validated (&quot;Please enter a valid email address.&quot;), part answer to PM-2. On 1.2.584 the nine cards fit in two rows; Al Rajhi Mokafaa no longer needs scrolling."],
    ["4.8", "Outside this story (bug drafts on the QA dashboard, not on DevOps): closing Share Options after a payment with X or the back arrow e-mails the invoice (seen again for WO - TO_11000337 on 10/12); the dashboard stayed on Loading after it twice on 08/12."],
    ["4.9", "Business questions open on the QA dashboard: PM-1 mobile format, PM-2 email format, PM-4 maximum field length, PM-5 amount above the remaining, PM-6 details on the printed invoice, PM-7 Close Day and Portal reports, PM-8 same digital method twice (message or merge), PM-9 Close Day per card type, PM-10 dashboard per card type, PM-11 Credit Card fields. PM-3 (Redeemed Points limits) closed: field removed."],
]))
nr = [c["id"] for c in cl if res[c["id"]]["outcome"] != "Passed"]
why = {
    "TC-PM-008": "Changed 10/12: re-run without Redeemed Points.",
    "TC-PM-014": "Changed 10/12: re-run without Redeemed Points.",
    "TC-PM-020": "Retest of Bug 2484 (closed 09/12); format waits for PM-1.",
    "TC-PM-021": "Changed 10/12: check that Redeemed Points is gone.",
    "TC-PM-023": "Changed 10/12: a second digital method must be rejected (makes invoices; to run next).",
    "TC-PM-030": "Needs the network off on the test PC; left for the tester.",
    "TC-PM-033": "Empty Type message still to check (empty numbers done).",
    "TC-PM-035": "MasterCard and Mada payments still to run.",
    "TC-PM-036": "Needs approval to add and cancel a card type on the Portal (shared company data).",
    "TC-PM-037": "Expected behaviour waits for question PM-8.",
}
s.append("<br><b>5. Not run yet, or retest pending</b>")
s.append(grid(["Test case", "Result now", "What is missing"], [[link(c), res[c]["outcome"], H(why[c])] for c in nr]))
s.append('<br><b>Recommendation:</b> <span style="background:#fef3e0;color:#b06000;padding:2px 6px;font-weight:bold;">Re-test in progress (scope changed 09/12)</span>. '
         "%d of %d cases passed. Bug 2483 is fixed (retest passed). The Credit Card change works on 1.2.584: types come from the Portal, only Submitted types are offered, the type is saved with the payment and the old card payments were moved with their type. "
         "Before closing: run the two new validations (TC-PM-023, 037), the cases changed on 10/12 (008, 014, 021), the Bug 2484 retest (020) and the remaining Credit Card cases (033, 035, 036), and get answers to PM-8 to PM-11. TC-PM-030 (offline) is left for the tester." % (tot[1], tot[0]))
s.append("<br><br><b>6. Details per story line</b> (under every line of the story: its test case with the result, then that line's System (UI), Portal and Database (SSMS) screenshots)</div>")

# ================= story text, line by line =================
b = []
b.append(story("Add below payment method with their icons: [Manual / No integration]"))
b.append(block(qa("TC-PM-001", ["TC-PM-001_ui_02_payment_methods_9.jpg", "TC-PM-001_ui_00_about_1.2.584.jpg"]),
               qa("TC-PM-002", ["TC-PM-002_ui_02_payment_methods_9.jpg"], "Retest of Bug 2483."),
               qa("TC-PM-004", ["TC-PM-004_db_Q11.jpg"])))
for m in ["Tabby", "Tamara", "MISPay", "stc Qitaf"]:
    b.append(field(m, "payment method card"))
b.append(field("الراجحي مكافأة (Al Rajhi Mokafaa)", "payment method card"))
b.append(block(qa("TC-PM-003", ["TC-PM-003_ui_02_payment_methods_9.jpg"])))
b.append(field("تساهيل (Tasheel)", "payment method card"))
b.append(story("The user can enter below details per each payment method :"))
b.append(block(qa("TC-PM-017", [("TC-PM-017_ui_saved.jpg", 0), "TC-PM-017_db_Q9_run2_fields_2.jpg"]),
               qa("TC-PM-024", ["TC-PM-024_ui_4_cash_30_after_qitaf_70.jpg", "TC-PM-024_db_Q5.jpg"], "One digital method plus Cash stays allowed."),
               qa("TC-PM-025", ["TC-PM-025_ui_2_tabby_line_added.jpg", "TC-PM-025_ui_3_after_delete.jpg", "TC-PM-025_db_Q8_run2_chain.jpg"])))

# A. Tabby
b.append("<br>" + story("A. Tabby – تابي", True)); b.append(story("Buy Now, Pay Later (BNPL)"))
b.append(block(qa("TC-PM-005", ["TC-PM-005_ui_1_fields.jpg"]),
               qa("TC-PM-011", ["TC-PM-011_ui_3_all_fields_filled.jpg", "TC-PM-011_ui_4_payment_line_added.jpg", "TC-PM-011_db_Q5.jpg"])))
b.append(field("Holder Name", "Required")); b.append(block(qa("TC-PM-018", ["TC-PM-018_ui_Tabby.jpg"])))
b.append(field("Holder Mobile Number", "Required")); b.append(block(qa("TC-PM-019", ["TC-PM-019_ui_Tabby.jpg"])))
b.append(field("Holder Email", "Optional")); b.append(block(qa("TC-PM-017", [("TC-PM-017_ui_saved.jpg", 0)], "Tabby paid with Holder Name and Mobile only (INV - TO_11000207).")))
b.append(field("Tabby Payment No.", "Optional")); b.append(block(qa("TC-PM-011", ["TC-PM-011_db_Q7.jpg"], "Saved as TabbyPaymentNo.")))
b.append(field("Reference No", "Optional")); b.append(block(qa("TC-PM-011", [], "Saved as ReferenceNo (Q7 above).")))
b.append(field("Approval Code", "If provided")); b.append(block(qa("TC-PM-011", [], "Saved as ApprovalCode (Q7 above).")))
b.append(field("Cashier Notes", "Optional")); b.append(block(qa("TC-PM-011", [], "Saved as CashierNotes (Q7 above).")))

# B. Tamara
b.append("<br>" + story("B. Tamara – تمارا", True)); b.append(story("Buy Now, Pay Later (BNPL)"))
b.append(block(qa("TC-PM-006", ["TC-PM-006_ui_1_fields.jpg"]),
               qa("TC-PM-012", ["TC-PM-012_ui_1_all_fields_filled.jpg", "TC-PM-012_ui_2_payment_saved.jpg", "TC-PM-012_db_Q8_run2_chain.jpg"])))
b.append(field("Holder Name", "Required")); b.append(block(qa("TC-PM-018", ["TC-PM-018_ui_Tamara.jpg"])))
b.append(field("Holder Mobile Number", "Required")); b.append(block(qa("TC-PM-019", ["TC-PM-019_ui_Tamara.jpg"]),
                                                                    qa("TC-PM-020", ["TC-PM-020_ui_3_mobile_letters_entered.jpg", "TC-PM-020_ui_4_saved_with_letters.jpg", "TC-PM-020_db_Q7.jpg"], "Bug 2484.")))
b.append(field("Holder Email", "Optional")); b.append(block(qa("TC-PM-012", ["TC-PM-012_ui_NOTE_email_validation_message.jpg"], "An invalid email is rejected: \"Please enter a valid email address.\"")))
b.append(field("Tamara Order No.", "Optional")); b.append(block(qa("TC-PM-012", ["TC-PM-012_db_Q9_run2_fields_1.jpg"], "Saved as TamaraOrderNo.")))
b.append(field("Reference No.", "Optional")); b.append(block(qa("TC-PM-012", [], "Saved as ReferenceNo (Q9 above).")))
b.append(field("Approval Code", "If provided")); b.append(block(qa("TC-PM-012", [], "Saved as ApprovalCode (Q9 above).")))
b.append(field("Cashier Notes", "Optional")); b.append(block(qa("TC-PM-012", [], "Saved as CashierNotes (Q9 above).")))
b.append(story("Tamara has a unique order ID and supports retrieving transaction details and payment events against that ID."))
b.append(block("<b>QA:</b> Not applicable: manual method, no integration call on the screen; Tamara Order No. is saved as typed (TC-PM-012)."))

# C. MISPay
b.append("<br>" + story("C. MISPay – ميس باي", True)); b.append(story("Installment Payment"))
b.append(block(qa("TC-PM-007", ["TC-PM-007_ui_1_fields.jpg"]),
               qa("TC-PM-013", ["TC-PM-013_ui_1_all_fields_filled.jpg", "TC-PM-013_ui_2_payment_saved.jpg", "TC-PM-013_db_Q8_run2_chain.jpg"])))
b.append(field("Holder Name", "Required")); b.append(block(qa("TC-PM-018", ["TC-PM-018_ui_MISPay.jpg"])))
b.append(field("Holer Mobile Number", "Required")); b.append(block(qa("TC-PM-019", ["TC-PM-019_ui_MISPay.jpg"])))
b.append(field("MISPay Transaction No.", "Optional")); b.append(block(qa("TC-PM-013", ["TC-PM-013_db_Q9_run2_fields_1.jpg"], "Saved as MISPayTransactionNo.")))
b.append(field("Approval Code", "If provided")); b.append(block(qa("TC-PM-013", [], "Saved as ApprovalCode (Q9 above).")))
b.append(field("Reference No.", "Optional")); b.append(block(qa("TC-PM-013", [], "Saved as ReferenceNo (Q9 above).")))
b.append(field("Cashier Notes", "Optional")); b.append(block(qa("TC-PM-017", [("TC-PM-017_ui_saved.jpg", 1)], "MISPay paid with Holder Name and Mobile only (INV - TO_11000208).")))

# D. stc Qitaf (rev 15: Redeemed Points removed)
b.append("<br>" + story("D. stc Qitaf – قطاف", True)); b.append(story("Loyalty Points Redemption"))
b.append(block(qa("TC-PM-008"), qa("TC-PM-014"), qa("TC-PM-021"),
               qa_old("TC-PM-014", ["TC-PM-014_ui_1_filled.jpg", "TC-PM-014_ui_2_payment_saved.jpg", "TC-PM-014_db_Q8_run2_chain.jpg"], "stc Qitaf paid 100.00 with all fields, then including Redeemed Points (INV - TO_11000205).")))
b.append(field("Holder Mobile Number", "Required")); b.append(block(qa("TC-PM-019", ["TC-PM-019_ui_stc_Qitaf.jpg"])))
b.append(field("Qitaf Member Number", "Optional")); b.append(block(qa_old("TC-PM-014", ["TC-PM-014_db_Q9_run2_fields_1.jpg"], "Saved as QitafMemberNumber.")))
b.append(field("Holder Name", "Optional")); b.append(block(qa("TC-PM-017", [("TC-PM-017_ui_saved.jpg", 3)], "stc Qitaf paid with Holder Mobile Number only (INV - TO_11000210).")))
b.append(field("Transaction Reference No.", "Optional")); b.append(block(qa_old("TC-PM-014", [], "Saved as TransactionReferenceNo (Q9 above).")))
b.append(field("Approval Code", "If provided")); b.append(block(qa_old("TC-PM-014", [], "Saved as ApprovalCode (Q9 above).")))
b.append(field("Cashier Notes", "Optional")); b.append(block(qa_old("TC-PM-014", [], "Saved as CashierNotes (Q9 above).")))
b.append(block("<b>QA:</b> Redeemed Points was removed from the story on 09/12/2026 (rev 15). Old lines keep their RedeemedPoints value (INV - TO_11000200, 205). TC-PM-021 now checks that the field is gone (Not Run, above)."))

# E. Al Rajhi Mokafaa
b.append("<br>" + story("E. Al Rajhi Mokafaa – مكافأة الراجحي", True)); b.append(story("Bank Loyalty Points Redemption"))
b.append(block(qa("TC-PM-009", ["TC-PM-009_ui_1_fields_after_mispay_60.jpg"]),
               qa("TC-PM-015", ["TC-PM-015_ui_1_filled.jpg", "TC-PM-015_ui_2_payment_saved.jpg", "TC-PM-015_db_Q8_run2_chain.jpg"])))
b.append(field("Holder Name", "Optional")); b.append(block(qa_old("TC-PM-023", ["TC-PM-023_ui_2_mobile_only_no_name.jpg", "TC-PM-023_db_Q7.jpg"], "Al Rajhi Mokafaa paid without Holder Name (INV - TO_11000199, split with MISPay made before the rule of rev 14).")))
b.append(field("Holder Mobile Number", "Required")); b.append(block(qa("TC-PM-019", ["TC-PM-019_ui_Al_Rajhi_Mokafaa.jpg"])))
b.append(field("Mokafaa Member Number", "Optional")); b.append(block(qa("TC-PM-015", ["TC-PM-015_db_Q9_run2_fields_1.jpg"], "Saved as MokafaaMemberNumber.")))
b.append(field("Transaction Reference No.", "Optional")); b.append(block(qa("TC-PM-015", [], "Saved as TransactionReferenceNo (Q9 above).")))
b.append(field("Approval Code", "If provide")); b.append(block(qa("TC-PM-015", [], "Saved as ApprovalCode (Q9 above).")))
b.append(field("Cashier Notes", "Optional")); b.append(block(qa("TC-PM-015", [], "Saved as CashierNotes (Q9 above).")))

# F. Tasheel
b.append("<br>" + story("F. Tasheel – تساهيل", True)); b.append(story("Consumer Financing / Installments"))
b.append(block(qa("TC-PM-010", ["TC-PM-010_ui_1_fields.jpg"]),
               qa("TC-PM-016", ["TC-PM-016_ui_2_arabic_name_filled.jpg", "TC-PM-016_db_Q5.jpg"])))
b.append(field("Holder Name", "Required")); b.append(block(qa("TC-PM-018", ["TC-PM-018_ui_Tasheel.jpg"]),
                                                         qa("TC-PM-022", ["TC-PM-022_ui_1_arabic_and_symbols_filled.jpg", "TC-PM-022_ui_2_payment_saved.jpg", "TC-PM-022_db_Q9_run2_fields_1.jpg"])))
b.append(field("Holder Mobile Number", "Required")); b.append(block(qa("TC-PM-019", ["TC-PM-019_ui_Tasheel.jpg"])))
b.append(field("National ID / Iqama", "Optional")); b.append(block(qa("TC-PM-016", ["TC-PM-016_db_Q7.jpg"], "Saved as NationalIdIqama.")))
b.append(field("Contract Number", "Optional")); b.append(block(qa("TC-PM-016", [], "Saved as ContractNumber (Q7 above).")))
b.append(field("Approval Code", "If provided")); b.append(block(qa("TC-PM-016", [], "Saved as ApprovalCode (Q7 above).")))
b.append(field("Cashier Notes", "Optional")); b.append(block(qa("TC-PM-017", [("TC-PM-017_ui_saved.jpg", 2)], "Tasheel paid with Holder Name and Mobile only (INV - TO_11000209).")))

# New lines of rev 14
b.append("<br>" + story("Add validation on multi digital payment (not allowed)"))
b.append(block(qa("TC-PM-023")))
b.append(story("Same digital payment multi time (not allowed/ Same as cash)"))
b.append(block(qa("TC-PM-037")))
b.append(story("Replace Visa to be Credit card (Manual), this method will have Multi card type as visa, master, Mada."))
b.append(block(qa("TC-PM-031", ["TC-PM-031_ui_03_credit_card_form.jpg"]),
               qa("TC-PM-032", ["TC-PM-032_portal_01_credit_card_type_list.jpg", "TC-PM-032_portal_02_type_visa_submitted.jpg", "TC-PM-032_portal_03_type_test_cancelled.jpg", "TC-PM-032_ui_04_type_list_from_portal.jpg", "TC-PM-032_db_Q12.jpg"]),
               qa("TC-PM-033", ["TC-PM-033_ui_05_required_messages.jpg"]),
               qa("TC-PM-034", ["TC-PM-034_ui_06_filled_visa.jpg", "TC-PM-034_ui_07_paid_share_options.jpg", "TC-PM-034_db_Q13.jpg"]),
               qa("TC-PM-035"), qa("TC-PM-036"),
               qa("TC-PM-038", ["TC-PM-038_db_Q14.jpg", "TC-PM-038_db_Q15.jpg", "TC-PM-038_ui_10_sales_list_old_invoices_credit_card.jpg"])))

# Integration (not story lines)
b.append("<br>" + story("QA: integration checks (not lines of the story)", True))
b.append(story("POS Dashboard, Cash tab: the methods per row"))
b.append(block(qa("TC-PM-026", ["TC-PM-026_ui_2_payment_methods_table.jpg", "TC-PM-026_db_Q4.jpg"]),
               qa("TC-PM-034", ["TC-PM-034_ui_09_cash_tab_credit_card_row.jpg"], "On 1.2.584 Credit Card is one row (440.00), not split by card type (question PM-10).")))
b.append(story("Cash drawer: the new methods are not physical cash"))
b.append(block(qa("TC-PM-027", ["TC-PM-027_ui_1_cash_before.jpg", "TC-PM-027_ui_2_cash_after.jpg", "TC-PM-027_ui_3_overview_after.jpg"])))
b.append(story("Executive Summary after an invoice paid with a new method"))
b.append(block(qa("TC-PM-028", ["TC-PM-028_ui_1_overview_before.jpg", "TC-PM-028_ui_2_overview_after.jpg"]),
               qa("TC-PM-034", ["TC-PM-034_ui_01_exec_summary_before.jpg", "TC-PM-034_ui_08_exec_summary_after.jpg"], "Credit Card Visa 100.00: Daily Sales +100.00, Net Sales and Gross Profit +86.96, Output VAT +13.04, Expected Cash unchanged.")))
b.append(story("Return of an invoice paid with a new method"))
b.append(block(qa("TC-PM-029", ["TC-PM-029_ui_2_refund_methods.jpg", "TC-PM-029_ui_6_after_confirm.jpg", "TC-PM-029_ui_7_cash_tab_after_return.jpg", "TC-PM-029_db_Q10_return_refund.jpg"])))
b.append(story("Payment made offline, uploaded after Sync"))
b.append(block(qa("TC-PM-030")))

out = "\n".join(s) + "\n<div>" + "\n".join(b) + "</div>"
missing = [c for c in ids if c not in shown]
open(os.path.join(D, "Task2479_description_v4.html"), "w", encoding="utf-8").write(out)
print("length", len(out), "images", out.count("<img "), "cases shown", len(shown), "missing", missing, "results", tot)
