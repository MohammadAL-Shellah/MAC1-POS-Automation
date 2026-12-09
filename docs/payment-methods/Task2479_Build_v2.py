# Builds QA Task 2479 in the same layout as Tasks 2303 / 2179: a short QA evidence box, then the story text line by line,
# and under every line the covering test case(s) with the result and the System (UI) / Database (SSMS) screenshots
# attached to that test case. Output: Task2479_description_v2.html (uploaded by Task2479_Apply_v2.ps1).
import json, html, os
D = os.path.dirname(os.path.abspath(__file__))
U = "https://devops2.minerets.com/DefaultCollection/Shop/_workitems/edit/"
ids = json.load(open(os.path.join(D, "US-2469_Test_Cases_DevOps_IDs.json"), encoding="utf-8-sig"))
cases = {c["id"]: c for c in json.load(open(os.path.join(D, "US-2469_Test_Cases.json"), encoding="utf-8-sig"))}
res = json.load(open(os.path.join(D, "Latest_results.json"), encoding="utf-8-sig"))
att_raw = json.load(open(os.path.join(D, "TC_attachments.json"), encoding="utf-8-sig"))
att = {}
for k, v in att_raw.items():
    v = [v] if isinstance(v, dict) else (v or [])
    att[k] = v
H = html.escape
COL = {"Passed": "#107c10", "Failed": "#c5221f", "Not run": "#605e5c"}
shown = set()


def img(case, name, nth=0):
    hits = [a for a in att.get(case, []) if a["name"] == name]
    if len(hits) <= nth:
        raise SystemExit("missing image %s %s" % (case, name))
    a = hits[nth]
    kind = "Database (SSMS)" if "_db_" in name else "System (UI)"
    return '<br><i>%s: %s</i><br><a href="%s"><img src="%s" style="max-width:560px;border:1px solid #ccc;"></a>' % (kind, H(name), a["url"], a["url"])


def qa(case, images=(), extra=""):
    """One QA line for a case; full text the first time, short 'details above' after; images always shown."""
    wid = ids[case]; r = res[case]; out = r["outcome"]
    note = r["note"]; run = ""
    for p in ("Run 85: ", "Run 86: "):
        if note.startswith(p):
            run = p[4:6]; note = note[len(p):]
    word = {"Not run": "Not Run"}.get(out, out)
    head = '<b>QA:</b> <a href="%s%d">%s (%d)</a> %s: <b style="color:%s;">%s</b>' % (U, wid, case, wid, H(cases[case]["title"]), COL[out], word)
    if case in shown:
        line = head + " (details above)" + (". " + H(extra) if extra else "")
    else:
        shown.add(case)
        line = head + (", build 1.2.577, run %s. " % run if run else ". ") + H(note) + (" " + H(extra) if extra else "")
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


b = []
# ---- QA evidence box (same style as Task 2303) ----
b.append('<div id=QA-EVIDENCE-RUNS style="border:2px solid #0078d4;padding:10px;margin-bottom:12px;">'
         "<b>QA evidence, runs 85 and 86 (2026-12-08)</b><br>"
         "Plan 1882, suite 2482, Test Runs 85 and 86. Build MAC1 1.2.577 (917), Portal / API / DB 2026.12.08.3, company QA - Company, branch Alshellah, vehicle 1111AAA (BMW M5), service Car Wash 100.00.<br>"
         '30 cases: 27 Passed, 2 Failed (TC-PM-002, <a href="%s2483">Bug 2483</a> icons; TC-PM-020, <a href="%s2484">Bug 2484</a> mobile format), 1 Not run (TC-PM-030 offline, left for the tester).<br>'
         "Under every line below: the covering test case, its result, and the System (UI) and Database (SSMS) screenshots.<br>"
         "SQL: QA-Database-Reference/Database-Queries/US-2469-Manual-Payment-Methods.sql (Q1 to Q10, all Verified). Details are saved in SalInvoiceReceiptPayment.PaymentInfoJson; empty optional fields are not saved.<br>"
         "Regression plan 2115: TC-PM-011 (Smoke); TC-PM-001, 012 to 016, 023, 024, 026, 028, 029 (Core); TC-PM-019 (Full).<br>"
         "Open business questions PM-1 to PM-7 on the QA dashboard (mobile format, email format, Redeemed Points limits, field length, amount above the remaining, details on the printed invoice, Close Day and Portal reports).<br>"
         "Tip: Al Rajhi Mokafaa is on the third row of the methods grid (scroll). Refund of any new method is Cash only. Outside this story: closing Share Options after a payment e-mails the invoice, and the dashboard can stay on Loading after it (bug drafts on the QA dashboard).<br>"
         '<b>Recommendation:</b> <b style="color:#c5221f;">Failed (2 bugs open)</b>. Not ready to close until Bugs 2483 and 2484 are fixed and retested.</div>' % (U, U))

# ---- story text with QA under every line ----
b.append(story("Add below payment method with their icons: [Manual / No integration]"))
b.append(block(qa("TC-PM-001", ["TC-PM-001_ui_1_payment_methods_icons.jpg"]),
               qa("TC-PM-002", ["TC-PM-002_ui_1_payment_methods_icons.jpg"], "Bug 2483."),
               qa("TC-PM-004", ["TC-PM-004_db_Q1.jpg"])))
for m in ["Tabby", "Tamara", "MISPay", "stc Qitaf"]:
    b.append(field(m, "payment method card"))
b.append(field("الراجحي مكافأة (Al Rajhi Mokafaa)", "payment method card"))
b.append(block(qa("TC-PM-003", ["TC-PM-003_ui_2_mokafaa_after_scroll.jpg"])))
b.append(field("تساهيل (Tasheel)", "payment method card"))
b.append(story("The user can enter below details per each payment method :"))
b.append(block(qa("TC-PM-017", [("TC-PM-017_ui_saved.jpg", 0), "TC-PM-017_db_Q9_run2_fields_2.jpg"]),
               qa("TC-PM-023", ["TC-PM-023_ui_3_split_saved.jpg", "TC-PM-023_db_Q5.jpg"]),
               qa("TC-PM-024", ["TC-PM-024_ui_4_cash_30_after_qitaf_70.jpg", "TC-PM-024_db_Q5.jpg"]),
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

# D. stc Qitaf
b.append("<br>" + story("D. stc Qitaf – قطاف", True)); b.append(story("Loyalty Points Redemption"))
b.append(block(qa("TC-PM-008", ["TC-PM-008_ui_1_fields.jpg"]),
               qa("TC-PM-014", ["TC-PM-014_ui_1_filled.jpg", "TC-PM-014_ui_2_payment_saved.jpg", "TC-PM-014_db_Q8_run2_chain.jpg"])))
b.append(field("Holder Mobile Number", "Required")); b.append(block(qa("TC-PM-019", ["TC-PM-019_ui_stc_Qitaf.jpg"])))
b.append(field("Qitaf Member Number", "Optional")); b.append(block(qa("TC-PM-014", ["TC-PM-014_db_Q9_run2_fields_1.jpg"], "Saved as QitafMemberNumber.")))
b.append(field("Holder Name", "Optional")); b.append(block(qa("TC-PM-017", [("TC-PM-017_ui_saved.jpg", 3)], "stc Qitaf paid with Holder Mobile Number only (INV - TO_11000210).")))
b.append(field("Transaction Reference No.", "Optional")); b.append(block(qa("TC-PM-014", [], "Saved as TransactionReferenceNo (Q9 above).")))
b.append(field("Approval Code", "If provided")); b.append(block(qa("TC-PM-014", [], "Saved as ApprovalCode (Q9 above).")))
b.append(field("Redeemed Points", "Optional")); b.append(block(qa("TC-PM-021", ["TC-PM-021_ui_points_10.5.jpg"]),
                                                             qa("TC-PM-024", [], "Points 7000 saved as RedeemedPoints with a Cash 30.00 split.")))
b.append(field("Cashier Notes", "Optional")); b.append(block(qa("TC-PM-014", [], "Saved as CashierNotes (Q9 above).")))

# E. Al Rajhi Mokafaa
b.append("<br>" + story("E. Al Rajhi Mokafaa – مكافأة الراجحي", True)); b.append(story("Bank Loyalty Points Redemption"))
b.append(block(qa("TC-PM-009", ["TC-PM-009_ui_1_fields_after_mispay_60.jpg"]),
               qa("TC-PM-015", ["TC-PM-015_ui_1_filled.jpg", "TC-PM-015_ui_2_payment_saved.jpg", "TC-PM-015_db_Q8_run2_chain.jpg"])))
b.append(field("Holder Name", "Optional")); b.append(block(qa("TC-PM-023", ["TC-PM-023_ui_2_mobile_only_no_name.jpg", "TC-PM-023_db_Q7.jpg"], "Al Rajhi Mokafaa paid without Holder Name (INV - TO_11000199).")))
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

# Integration (not story lines)
b.append("<br>" + story("QA: integration checks (not lines of the story)", True))
b.append(story("POS Dashboard, Cash tab: the new methods per row"))
b.append(block(qa("TC-PM-026", ["TC-PM-026_ui_2_payment_methods_table.jpg", "TC-PM-026_db_Q4.jpg"])))
b.append(story("Cash drawer: the new methods are not physical cash"))
b.append(block(qa("TC-PM-027", ["TC-PM-027_ui_1_cash_before.jpg", "TC-PM-027_ui_2_cash_after.jpg", "TC-PM-027_ui_3_overview_after.jpg"])))
b.append(story("Executive Summary after an invoice paid with a new method"))
b.append(block(qa("TC-PM-028", ["TC-PM-028_ui_1_overview_before.jpg", "TC-PM-028_ui_2_overview_after.jpg"])))
b.append(story("Return of an invoice paid with a new method"))
b.append(block(qa("TC-PM-029", ["TC-PM-029_ui_2_refund_methods.jpg", "TC-PM-029_ui_6_after_confirm.jpg", "TC-PM-029_ui_7_cash_tab_after_return.jpg", "TC-PM-029_db_Q10_return_refund.jpg"])))
b.append(story("Payment made offline, uploaded after Sync"))
b.append(block(qa("TC-PM-030")))

out = "\n".join(b)
missing = [c for c in ids if c not in shown]
open(os.path.join(D, "Task2479_description_v2.html"), "w", encoding="utf-8").write(out)
print("length", len(out), "images", out.count("<img "), "cases shown", len(shown), "missing", missing)
