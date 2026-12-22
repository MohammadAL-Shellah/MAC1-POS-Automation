# Run 90 follow-up: cases still to do for release 1.2.606

Source: Run90_results.tsv (DevOps Test Run 90, 2026-12-21). Every case not Passed, grouped by outcome and reason.

## Not run | not reached in the time of this run.

TC-POS-019 (1904), TC-POS-027 (1912), TC-POS-035 (1930), TC-POS-063 (1968), TC-WO-004 (2201), TC-WO-021 (2216), TC-WO-033 (2223), TC-POS-023 (1908), TC-POS-075 (1922), TC-VIS-021 (2342), TC-PM-026 (2510), TC-PM-028 (2512), TC-PM-002 (2486), TC-CUS-009 (2746), TC-CUS-014 (2751), TC-ITD-021 (2787), TC-IFSP-012 (2828), TC-IFSP-013 (2829), TC-IFSP-014 (2830), TC-VCL-009 (2798), TC-SPD-004 (2805), TC-OB-022 (2857), TC-RPE-002 (2918), TC-DSH-010 (2950), TC-DSH-017 (2957), TC-POS-078 (1948), TC-WO-003 (2200), TC-WO-013 (2209), TC-WO-014 (2210), TC-WO-064 (2246), TC-POS-087 (1972), TC-POS-029 (1924), TC-POS-009 (1894), TC-ABT-013 (2582), TC-IFP-007 (2725), TC-IFSP-007 (2823), TC-ITD-019 (2785), TC-OB-004 (2839), TC-OB-023 (2858), TC-RPE-015 (2931), TC-DSH-005 (2945)

## Not run | needs the receipt/sticker printer POS-80C, which is not connected on this PC (only Microsoft Print to PDF); sticker and printer configuratio

TC-SOC-032 (2067), TC-SST-003 (1981), TC-SST-012 (1990), TC-SST-029 (2007), TC-SST-032 (2010), TC-SST-034 (2012), TC-SST-039 (2017), TC-SST-047 (2025), TC-SST-049 (2027), TC-SST-051 (2029), TC-SST-007 (1985), TC-SST-027 (2005), TC-SOC-012 (2047), TC-SOC-030 (2065), TC-SOC-040 (2075), TC-SST-018 (1996)

## Not run | needs the sign-in screen (MAC1 has no Log out in the menu), an OTP sent to a real mobile, or a password change on the QA account.

TC-SGN-001 (2588), TC-SGN-019 (2606), TC-SGN-020 (2607), TC-MOB-006 (2640), TC-SGN-009 (2596), TC-SGN-016 (2603), TC-MOB-009 (2643)

## Not run | on branch Alshellah a new WO does not ask for mileage (5281DRB, 5282GZT, 1111BBB), so the mileage mode is not Mandatory; changing it needs a

TC-MIL-002 (2903), TC-MIL-003 (2904), TC-MIL-008 (2909), TC-MIL-011 (2912), TC-MIL-010 (2911)

## Not run | Portal check, not reached in the time of this run (Run 89 verified the Portal smoke cases the same day).

TC-WO-082 (2256), TC-WO-084 (2258), TC-WO-081 (2255), REG-PRT-003 (2269)

## Not run | needs another user account, the admin flows of the company card or a change to real users; not done without approval.

TC-GDB-012 (2623), TC-USR-008 (2659), TC-USR-012 (2663), TC-GDB-017 (2628)

## Not run | no cash drawer is connected to this PC, so the drawer opening cannot be observed.

TC-DRW-001 (2863), TC-DRW-003 (2865), TC-DRW-004 (2866)

## Not run | Close Day and the next Open Day were left for the end of the run and not reached in time (the user allows closing and opening the day again)

TC-CD-025 (2423), TC-RPE-011 (2927)

## Not run | needs a company with EnableWorkflow = No; QA - Company setting not changed.

TC-WF-002 (2897), TC-WF-004 (2899)

## Not run | no bay with capacity 1 or 0 on branch Alshellah (Bay - QA_INT 3, Bay - 01 2, Bay - 02 4); a new bay needs the Portal.

TC-BAY-005 (2758), TC-BAY-007 (2760)

## Inconclusive | Cart of 2 services and 2 products: lines add up to 500.31 incl. VAT but Total shows 500.30 (Sub-total 448.09 + Tax 52.21). Printed invoice: 

TC-WO-031 (2221)

## Inconclusive | Car Wash quantity raised to 2: line shows 200.00, Tire - Item 500.00, but Total 699.99 (Sub-total 608.69, Tax 91.30) instead of 700.00. Same

TC-WO-012 (2208)

## Inconclusive | Invoice printed by itself to Microsoft Print to PDF after payment (TC-WO-053_invoice_WO515.pdf): number INV - TO_11000364, customer, plate 5

TC-WO-053 (2237)

## Inconclusive | The invoice was printed without a print request right after Confirm Payment (Save Print Output As for Microsoft Print to PDF, then the POS-8

TC-SOC-039 (2074)

## Inconclusive | Gross Profit 871.62 -> 1,319.71 after INV 364 (+448.09, the whole net) while Inventory Value fell 162.00; then 1,552.63 after INV 365 (net 2

TC-POS-031 (1926)

## Blocked | Product return could not be done: the Full Return of INV - TO_11000365 (Item Price - 02 177.35, 302.36 in all) was refused with 'The refund 

TC-WO-073 (2251)

## Failed | Daily Sales Report 21/12/2026: 11 rows (9 invoices, 2 returns), Net Sales 2,051.03 and Tax 228.40 match the dashboard, but Payment Method is

TC-RPE-003 (2919)

## Inconclusive | Work Order Detail 21/11 to 21/12/2026 for 1111BBB has 36 pages (one per WO). DB S8: 52 WOs in the range, 37 with lines (20 submitted, 17 can

TC-WOR-003 (2937)

## Inconclusive | Add a new vehicle with VIN KNDPUCAF4P71 (12 characters): Create does nothing and no message is shown (Make, Model and Customer also empty). 

TC-VEH-004 (2674)

## Inconclusive | Add a new vehicle with the plate 5281DRB (already registered): no warning while typing or on Create; Create does nothing because the other r

TC-VEH-008 (2678)

## Inconclusive | New Customer, type Company, name 'QA Run90 ZATCA Co', Company Name 'QA Run90 ZATCA Company', no VAT number and no billing address: Create Cu

TC-CUS-004 (2741)

## Inconclusive | Product QA Run90 Product created on My items > New item (General, New Items, Each, 15% Tax Procedure, Taxable, Active, Apply to all price li

TC-IFP-016 (2734)

## Failed | Result of Regression Run 89 the same day on the same build 1.2.606 (DevOps Test Run 89): WO TO_11000512, 5281DRB at 120,000 km, QA_SST Oil C

TC-SST-013 (1991)

## Blocked | Result of Regression Run 89 the same day on the same build 1.2.606 (DevOps Test Run 89): WO TO_11000509 with QA_SST Oil Change Service paid:

TC-SST-038 (2016)

## Blocked | Result of Regression Run 89 the same day on the same build 1.2.606 (DevOps Test Run 89): Hard Copy offers Invoice 3 Inch on POS-80C; POS-80C

TC-SOC-036 (2071)

## Blocked | Result of Regression Run 89 the same day on the same build 1.2.606 (DevOps Test Run 89): Day TO_11000057 was already open since 09:27 with O

REG-APP-002 (2264)

## Inconclusive | WO - TO_11000523 on 1111BBB: Package 1 (5 services) completed step by step (out-of-stock tablet item refused with a message, inactive Air Fi

TC-SPS-014 (2713)

## Inconclusive | Package 1, step Filter Group: Air Filter 064 with price 0.00 could be selected and the package confirmed. Whether 0.00 means no defined pric

TC-SPS-015 (2714)

