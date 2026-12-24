"""Crops real screenshots for the trainee guide v2. Usage: python prepare_images.py <capture folder>"""
import sys, os
from PIL import Image
CAP = sys.argv[1]; ROOT = '../../../'
R = ROOT + 'QA-Database-Reference/Screenshots/'
R91 = R + 'Regression-Run91-1.2.606/'; CD = R + 'US-432-Closing-Day/raw/'
MAP = ROOT + 'docs/integration/evidence/macone-app/'; PO = ROOT + 'docs/integration/evidence/portal/'
E13 = ROOT + 'docs/macone-app/pos-dashboard/evidence/run13-2026-11-22/'
# name: (source, crop box or None)
J = {
 'm_companies': (CAP+'m3_Company_list', (0,95,1500,560)),
 'm_company': (CAP+'m3_Company_form', (0,95,1500,900)),
 'm_product': (CAP+'m5_product', (0,95,1500,530)),
 'p_terminal': (CAP+'portal_GenTerminal_form', (0,0,1500,850)),
 'p_branch': (CAP+'portal_GenBranch_form', (0,0,1500,380)),
 'p_setting': (CAP+'portal_GenLkpSetting_list', (0,0,1500,640)),
 'p_role': (CAP+'portal_SecSystemRole_form', (270,60,1500,560)),
 'p_tax': (CAP+'portal_SalTaxProcedure_form', (270,0,1500,400)),
 'p_unit': (CAP+'portal_InvUnit_form', (0,0,1500,560)),
 'p_groups': (CAP+'portal_InvItemGroup_list', (270,0,1500,540)),
 'p_stores': (CAP+'portal_InvStore_list', (270,0,1500,690)),
 'p_status': (CAP+'portal_InvItemStatus_form', (270,0,1500,520)),
 'p_item': (CAP+'portal_InvItem_form', (270,0,1500,500)),
 'p_itemunit': (R91+'TC-WO-082_ui_1_portal_item_unit_selected', (290,60,1600,820)),
 'p_category': (CAP+'portal_GenLkpBusinessCategory_form', (270,0,1500,480)),
 'p_ob': (CAP+'portal_InvOpeningBalance_form', (270,0,1500,710)),
 'p_adj': (CAP+'portal_InvStockAdjustment_form', (270,0,1500,790)),
 'p_price': (PO+'int_pl_saved', (290,0,1392,340)),
 'p_discount': (CAP+'portal_SalDiscount_form', (270,0,1500,600)),
 'p_customer': (CAP+'portal_SalCustomer_form', (270,0,1500,730)),
 'p_supplier': (CAP+'portal_ProSupplier_form', (270,0,1500,480)),
 'p_wday': (CAP+'portal_SalWorkingDay_form', (270,0,1500,570)),
 'p_bay': (R91+'TC-BAY-005_ui_1_bay_cap1_filled', (270,0,1600,290)),
 'x_login': (R91+'REG-APP-001_ui_1_login_screen', (790,22,1408,660)),
 'x_companies': (R91+'REG-APP-001_ui_4_my_companies', (0,22,1408,320)),
 'x_menu': (CD+'TC-CD-001_ui_run2312_menu_raw', (8,40,440,760)),
 'x_sync': (R91+'REG-APP-003_ui_2_sync_completed', (0,22,1408,665)),
 'x_opset': (MAP+'map_OperationalSetting', (0,20,1920,1010)),
 'x_perm': (R+'US-432-Closing-Day/TC-CD-002_ui_run2312_1_role_denied', (0,95,1936,1010)),
 'x_notclosed': (R91+'TC-CD-025_ui_1_previous_day_not_closed', (0,22,1408,665)),
 'x_openday': (R91+'REG-APP-002_ui_2_after_continue', (0,22,1408,665)),
 'x_newitem': (R91+'TC-IFP-016_ui_1_new_item_form', (0,22,1408,440)),
 'x_product': (R91+'TC-IFP-016_ui_2_product_form', (0,22,1408,665)),
 'x_package': (R91+'TC-IFSP-012_ui_1_labor_only_2_services', (0,22,1408,665)),
 'x_ob1': (R91+'TC-OB-017_ui_1_new_ob', (0,22,1408,665)),
 'x_ob2': (R91+'TC-WF-004_ui_2_item_qty2_cost10', (0,30,1936,1030)),
 'x_ob3': (R91+'TC-OB-017_ui_2_step2', (0,22,1408,665)),
 'x_adj1': (E13+'T9_ui_01_adjustment_new_number', (0,20,1920,1075)),
 'x_adj3': (E13+'T9_ui_02_adjustment_review', (0,20,1920,1075)),
 'x_pur1': (R+'Regression-Run84-1.2.554/TC-POS-035_ui_1_purchase_invoice_info', (0,30,1936,1030)),
 'x_pur3': (E13+'T6_ui_01_purchase_summary', (0,20,1920,1075)),
 'x_purret': (MAP+'map_ReturnPurchaseInvoice', (0,20,1920,500)),
 'x_inv': (R91+'TC-POS-063_ui_1_inventory_tab', (0,22,1408,665)),
 'x_invrep': (R91+'TC-RPE-006_ui_1_inventory_balance', (0,22,1408,440)),
 'x_vehicle': (R91+'TC-WO-001_ui_1_vehicle_search', (0,22,1408,665)),
 'x_newveh': (R91+'TC-WO-004_ui_1_new_vehicle_form', (0,22,1408,665)),
 'x_mileage': (R91+'TC-MIL-002_ui_1_greater_mileage_difference', (0,22,1408,665)),
 'x_bay': (R91+'TC-BAY-005_ui_2_bay_list_wo1', (0,22,1408,665)),
 'x_cart': (R91+'TC-WO-031_ui_1_cart_service_product', (0,22,1408,665)),
 'x_steps': (R91+'TC-SPS-014_ui_step1', (0,22,1408,665)),
 'x_vis': (R91+'TC-VIS-014_ui_1_vehicle_advisory', (0,22,1408,500)),
 'x_pay': (R91+'TC-WO-040_ui_1_payment_cash', (0,22,1408,665)),
 'x_card': (R91+'TC-WO-043_ui_1_credit_card_form', (0,22,1408,665)),
 'x_share': (R+'US-1041-Share-Options/Q-20261217-002_ui_1_share_options_open_raw', (0,30,380,330)),
 'x_sticker': (R+'Regression-Run84-1.2.554/TC-SST-013_ui_1_sticker_values', (0,30,1936,1030)),
 'x_return': (R+'Regression-Run90-1.2.606/TC-WO-065_ui_1_full_return_inv366', (0,30,1936,1030)),
 'x_retdone': (R91+'TC-WO-065_ui_2_return_completed', (0,22,1408,665)),
 'x_dash': (R91+'TC-PM-028_ui_2_overview_after_tasheel', (0,22,1408,665)),
 'x_woinfo': (R91+'TC-WO-063_ui_1_pending_mtd', (0,22,1408,665)),
 'x_cash': (R91+'TC-POS_ui_tab_Cash', (0,60,1408,665)),
 'x_reports': (MAP+'map_Report', (0,20,1920,680)),
 'x_repfilter': (R91+'TC-RPE-003_ui_0_report_params', (345,150,1062,620)),
 'x_cdsign': (CD+'TC-CD-003_ui_run2312_1_signin_filled_raw', (8,40,440,520)),
 'x_cddays': (CD+'TC-CD-003_ui_run2312_2_open_days_list_raw', (0,30,1936,760)),
 'x_cdlock': (CD+'TC-CD-010_ui_run2312b_1_lock_raw', (0,30,1936,900)),
 'x_cdhold': (CD+'TC-CD-022_ui_run2412a_1_selected_raw', (0,30,1936,1030)),
 'x_cdcount': (CD+'TC-CD-025_ui_run2312b_1_methods_raw', (0,30,1936,1030)),
 'x_cddenom': (CD+'TC-CD-026_ui_run2312b_1_denoms_raw', (0,30,1936,1030)),
 'x_cdshort': (CD+'TC-CD-033_ui_run2312b_1_deficit_raw', (0,30,1936,1030)),
 'x_cddep': (CD+'TC-CD-100_ui_run2312e_1_deposit_raw', (0,30,1936,1030)),
 'x_cdz': (CD+'TC-CD-042_ui_run2312b_2_zreport_raw', (0,30,1936,1030)),
 'x_deposit': (R91+'TC-POS-075_ui_2_new_deposit', (0,22,1408,665)),
}
bad = 0
for k, (src, box) in J.items():
    p = src + '.png'
    if not os.path.exists(p): print('MISSING', k, p); bad += 1; continue
    im = Image.open(p).convert('RGB')
    if box and (box[2] > im.width or box[3] > im.height): print('BOX', k, im.size, box); bad += 1
    im = im.crop(box) if box else im
    # remove only the black window edge around the capture
    g = im.convert('L')
    def dark(b): c = g.crop(b); return sum(c.histogram()[:70]) > 0.9*c.width*c.height
    l, t, r, b = 0, 0, im.width, im.height
    while l < 45 and dark((l,t,l+1,b)): l += 1
    while im.width-r < 45 and dark((r-1,t,r,b)): r -= 1
    while t < 25 and dark((l,t,r,t+1)): t += 1
    while im.height-b < 25 and dark((l,b-1,r,b)): b -= 1
    im = im.crop((l,t,r,b))
    if im.width > 1400: im = im.resize((1400, round(im.height*1400/im.width)), Image.LANCZOS)
    im.save('img/'+k+'.jpg', quality=88)
print(len(J), 'pictures,', bad, 'problems')
