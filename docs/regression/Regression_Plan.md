# Release Regression Plan (MacOne App and Portal)

| Item | Value |
|---|---|
| Version | Draft 13, 23 December 2026: one run order for all 165 cases, 18 stages in two rounds ([flow/Regression_Flow.md](flow/Regression_Flow.md)); the DevOps suites are ordered the same way. No case added, removed or moved. Draft 12, 21 December 2026: 55 cases that repeat another case or are very close to it were removed from the suites at the user's request (POS Dashboard cases kept). Now Smoke 25, Core 103, Full 37; see section 16. Draft 11, 21 December 2026: the 101 cases of section 6.10 were added to the DevOps suites (Smoke 2181 +2, Core 2182 +67, Full 2183 +32) at the user's request. Draft 10, 21 December 2026: section 6.10 added, with 101 cases (Smoke 2, Core 67, Full 32) from the 27 Closed POS stories that got test cases on 19/12/2026. Exclusions are in 8.14, 8.21 and 8.22. Draft 9, 14 December 2026: TC-PM-017 (2501), TC-PM-022 (2506) and TC-CD-025 (2423), the retest cases of Bugs 2516, 2517 and 2520, added to Core suite 2182 on DevOps with the user's approval (now 71 cases). Draft 8, 10 December 2026 (evening): Bugs 2516, 2517 and 2520 closed, so TC-PM-017 and 022 moved to Core (local) and TC-CD-025 added as Core (local) for their retest; Run 88 results in 6.9. Draft 7, 10 December 2026: story 2469 scope change (Credit Card with card types, Redeemed Points removed, no second digital method), 6.9 updated, Bugs 2483 and 2484 closed so TC-PM-002 and 020 added to Core suite 2182 (now 68 cases). Draft 6, 8 December 2026: story 2469 (manual payment methods) added in 6.9: 21 cases, 13 of them in the DevOps suites. Draft 5, 1 December 2026: plan trimmed from 253 to 101 cases, see section 14 |
| Owner | QA, myShop (Azure DevOps project Shop) |
| Applies to | Every MacOne app build and every Portal release in QA |
| Detailed WO cases | [WO_Smoke_Regression.md](WO_Smoke_Regression.md) |
| Azure DevOps | Test Plan 2115 "Release Regression", root suite 2116. Each case sits in one level only: Smoke 2181 (25), Core 2182 (103), Full 2183 (37) since 21 December 2026 (101 cases of section 6.10 added and 55 near-duplicates removed on 21 December, section 16; 13 cases of story 2469 added on 8 December, TC-PM-002 and 020 on 10 December, TC-PM-017, 022 and TC-CD-025 on 14 December; trim of 1 December 2026 in section 14). The other REG cases marked local are not on DevOps |

## 1. How to use this plan

| No | Step |
|---|---|
| 1.1 | Choose the level from section 2 based on the type of release |
| 1.2 | Prepare the test data in section 4 and run Sync on the MacOne app |
| 1.3 | Run the cases in the order of [flow/Regression_Flow.md](flow/Regression_Flow.md): round 1 is Smoke. If any Smoke case fails, stop and report, the build is rejected. Round 2 is the rest, in the same Test Run |
| 1.4 | Run the cases listed for the chosen level in each area. A higher level includes all cases of the lower levels |
| 1.5 | Record the result in section 9 and log the run on the QA dashboard |
| 1.6 | After the run, update section 8: cases whose bug was fixed move into the plan, new cases are added |

## 2. Levels

| No | Level | When | Content | Estimated time |
|---|---|---|---|---|
| 2.1 | Smoke | Every new build | Main daily flows only. Failure means the build is rejected | 2 to 3 hours |
| 2.2 | Core | Every normal release | Smoke, plus the happy scenarios of every story and a retest of every fixed bug | 1 to 2 days |
| 2.3 | Full | Major release or before go live | Core, plus edge cases, validation and invalid input cases | 3 to 5 days |

## 3. How cases were chosen

| No | Rule | Level |
|---|---|---|
| 3.1 | The main flow a cashier uses every day. If it breaks, the release cannot go out | Smoke |
| 3.2 | The happy scenario of each Acceptance Criterion in the story | Core |
| 3.3 | A case that once had a bug which is now fixed (Closed or Resolved) | Core |
| 3.4 | Calculations: totals, VAT, discount, cash and sales figures | Core |
| 3.5 | Data that moves between the Portal and the app | Core |
| 3.6 | Validation, invalid input, edge cases and layout checks | Full |
| 3.7 | A case that fails now, has an open bug or draft, is not applicable, or waits for a business answer | Excluded (section 8) |

## 4. Test data needed

| No | Data | Where |
|---|---|---|
| 4.1 | Customer with a Default Price List, vehicle with mileage | Portal |
| 4.2 | Service item and product in a Business Category, on the price list, with service reminder settings | Portal |
| 4.3 | Service package with a Submitted Service Item Group | Portal |
| 4.4 | Discount with Reason and Tax Procedure | Portal |
| 4.5 | Branch bays, payment methods (Cash, Credit Card with card types Visa, MasterCard, Mada from Portal Finance > Credit Card Type) | Portal, Branch |
| 4.6 | Two printers registered (one receipt, one A4 or PDF) | MacOne, Share Option Configurations |
| 4.7 | Open business day with opening balance | MacOne |
| 4.8 | Payment methods Tabby, Tamara, MISPay, stc Qitaf, Al Rajhi Mokafaa and Tasheel enabled for the branch (lookup IDs 6 to 11) | Portal, Branch |

The current QA values are in [WO_Smoke_Regression.md](WO_Smoke_Regression.md), section 2.

## 5. Summary by area

Updated 21 December 2026 after the near-duplicate review (section 16); before that, 1 December 2026 after the trim (section 14). Smoke, Core and Full count the cases in the DevOps suites 2181, 2182 and 2183. Local means a REG case written in this plan but not on DevOps.

| No | Area | Story | Smoke | Core | Full | Local | Removed 1/12 | Excluded |
|---|---|---|---|---|---|---|---|---|
| 5.1 | Login, Opening Day and Sync | 431 | 3 | 0 | 0 | 3 | 0 | 0 |
| 5.2 | Workorder, Invoice and Printing | WO plan 2184 (story 493 not complete) | 9 | 13 | 4 | 1 | 28 | 7 |
| 5.3 | Return Invoice | none | 0 | 0 | 0 | 2 | 1 | 0 |
| 5.4 | Reports and Vouchers | 1618 | 0 | 0 | 0 | 5 | 0 | 0 |
| 5.5 | Share Options and Printers | 1041 | 1 | 3 | 3 | 0 | 36 | 15 |
| 5.6 | Service Reminder Sticker | 1624 | 2 | 9 | 3 | 0 | 34 | 6 |
| 5.7 | POS Dashboard | 214 | 3 | 16 | 6 | 1 | 59 | 3 |
| 5.7a | Vehicle Advisory (VIS) | 1718 | 1 | 5 | 1 | 0 | 9 | 35 |
| 5.7b | Manual Payment Methods | 2469 | 1 | 10 | 0 | 12 | 6 | 2 |
| 5.8 | Portal | 1632 and others | 2 | 1 | 0 | 4 | 0 | 0 |
| 5.9 | Portal and MacOne Integration | none | 1 | 0 | 0 | 8 | 0 | 0 |
| 5.10 | Closed POS stories, not run yet (6.10) | 27 stories (1586 and 26 others) | 2 | 46 | 20 | 0 | 33 | 3 (8.14, 8.21, 8.22) |
| | Total | | 25 | 103 | 37 | 36 | 207 | 71 |

## 6. MacOne App

### 6.1 Login, Opening Day and Sync (Story 431)

| ID | Level | Test | Source |
|---|---|---|---|
| REG-APP-001 (2263) | Smoke | Log in to the company with a valid user | Bug 1863 |
| REG-APP-002 (2264) | Smoke | Open the business day with an opening balance, then view the Opening Balance Summary with its details and delete icon | Story 431, Bug 1787 |
| REG-APP-003 (2265) | Smoke | Run Sync. A change made in the Portal appears in the app | Bug 689 |
| REG-APP-004 (local) | Core | Close the day and print the End of Day report with data | Bug 1851 |
| REG-APP-005 (local) | Core | Log in again after a company clean | Bug 1699 |
| REG-APP-006 (local) | Full | Login and Opening Day screens display correctly at 1920x1080 and at a smaller resolution | Bugs 1782, 1785, 1781 |

### 6.2 Workorder, Invoice and Printing (Story 493, not complete)

Cases come from QA's own Workorder test plan on DevOps, "MAC1 - Workorder (QA)" plan 2184 (not linked to the story), written in [WO_Test_Cases.md](../workorder/WO_Test_Cases.md). TC-WO-xxx numbers map to DevOps IDs 2198 to 2258. The story is not complete, so the cases carry the tag `Provisional`. They replace the local REG-WO-001 to REG-WO-021 of [WO_Smoke_Regression.md](WO_Smoke_Regression.md).

| Level | Case | DevOps ID | Test |
|---|---|---|---|
| Smoke | TC-WO-001 | 2198 | Open a new WO for an existing vehicle |
| Smoke | TC-WO-010 | 2206 | Add a service to the cart |
| Smoke | TC-WO-020 | 2215 | Price comes from the branch default price list |
| Smoke | TC-WO-031 | 2221 | Totals for a service and a product |
| Smoke | TC-WO-040 | 2225 | Pay the full amount in Cash |
| Smoke | TC-WO-053 | 2237 | Printed invoice lines and totals |
| Smoke | TC-WO-065 | 2247 | Return an invoice made from a WO |
| Smoke | TC-WO-070 | 2248 | Selling a product reduces the stock |
| Smoke | TC-WO-080 | 2254 | Paid WO and invoice appear in the portal |
| Core | TC-WO-004 | 2201 | Add a new vehicle and start a WO for it |
| Core | TC-WO-012 | 2208 | Change the quantity of a line |
| Core | TC-WO-021 | 2216 | Price comes from the customer price list |
| Core | TC-WO-024 | 2219 | Discount above Max Discount is refused |
| Core | TC-WO-033 | 2223 | Totals after a discount |
| Core | TC-WO-043 | 2228 | Pay one invoice with Cash and Credit Card |
| Core | TC-WO-063 | 2245 | Pending WO is completed on the next day |
| Core | TC-WO-071 | 2249 | Selling a service does not move stock |
| Core | TC-WO-072 | 2250 | Voided WO does not move stock |
| Core | TC-WO-073 | 2251 | Returning a product puts it back in stock |
| Core | TC-WO-081 | 2255 | Voided WO shows Cancelled in the portal |
| Core | TC-WO-082 | 2256 | New item from the portal reaches the WO catalog |
| Core | TC-WO-084 | 2258 | Return made in the app appears in the portal |
| Full | TC-WO-003 | 2200 | Search a vehicle by VIN |
| Full | TC-WO-013 | 2209 | Remove a line |
| Full | TC-WO-014 | 2210 | Search an item in the catalog |
| Full | TC-WO-064 | 2246 | Two WOs open at the same time |

Removed from the regression suites on 1 December 2026 (still in the story plan): 002 (2199), 051 (2235), 052 (2236), 005 (2202), 007 (2204), 023 (2218), 030 (2220), 032 (2222), 034 (2224), 042 (2227), 045 (2230), 046 (2231), 055 (2239), 075 (2253), 083 (2257), 015 (2211), 048 (2233), 056 (2240), 057 (2241), 062 (2244).

| Level | Case | Test |
|---|---|---|
| Core (local, not on DevOps) | REG-WO-022 | Invoice printed in the company localized language (Bug 1799) and with the right company image (Bug 1822) |

Excluded: 006, 008, 016, 017, 018, 044, 074, see section 8 (8.2, 8.2a, 8.2b).

### 6.3 Return Invoice

| ID | Level | Test | Source |
|---|---|---|---|
| REG-APP-010 (2266) | Removed 1/12/2026 (same flow as TC-WO-065) | Full return of an invoice with Cash refund, then print the return invoice with no error | Bug 1858 |
| REG-APP-011 (local) | Core | Returnable item list scrolls and shows the full item name | Bug 1786 |
| REG-APP-012 (local) | Core | Return of an invoice paid by card updates Daily Sales on the dashboard | Bug 1854 |

### 6.4 Reports and Vouchers (Story 1618)

| ID | Level | Test | Source |
|---|---|---|---|
| REG-APP-020 (local) | Smoke | Print any voucher with no error | Bug 1876 |
| REG-APP-021 (local) | Core | Print a completed WO voucher from the Voucher List. It prints the WO report, not the invoice | Bug 1801 |
| REG-APP-022 (local) | Core | Print the Opening Balance report with no error | Bug 1797 |
| REG-APP-023 (local) | Core | Open the Return Invoice report with no Application Error | Bug 1849 |
| REG-APP-024 (local) | Core | Invoice is not printed automatically unless configured | Bug 1833 |

The TC-RPE cases of Story 1618 and the report stories 1065 and 1621 are proposed in section 6.10.E.

### 6.5 Share Options and Printers (Story 1041, plan cases TC-SOC)

| Level | Case | DevOps ID | Test |
|---|---|---|---|
| Smoke | TC-SOC-036 | 2071 | Print a document with the configured printer, layout and print count |
| Core | TC-SOC-032 | 2067 | Assign a default printer per document |
| Core | TC-SOC-039 | 2074 | Documents are not printed automatically |
| Core | TC-SOC-047 | 2082 | Message when the default printer is unavailable |
| Full | TC-SOC-012 | 2047 | Printer Name must be unique within the terminal |
| Full | TC-SOC-030 | 2065 | Print Count rejects invalid values |
| Full | TC-SOC-040 | 2075 | Share a document by Email |

Removed from the regression suites on 1 December 2026 (still in the story plan): 021 (2056), 026 (2061), 038 (2073), 049 (2084), 002 (2037), 003 (2038), 004 (2039), 005 (2040), 006 (2041), 007 (2042), 008 (2043), 009 (2044), 011 (2046), 013 (2048), 016 (2051), 017 (2052), 019 (2054), 020 (2055), 023 (2058), 024 (2059), 025 (2060), 027 (2062), 028 (2063), 029 (2064), 031 (2066), 035 (2070), 042 (2077), 043 (2078), 044 (2079), 045 (2080), 053 (2088), 054 (2089), 056 (2091), 058 (2093).

### 6.6 Service Reminder Sticker (Story 1624, plan cases TC-SST)

| Level | Case | DevOps ID | Test |
|---|---|---|---|
| Smoke | TC-SST-013 | 1991 | Print a manual sticker with mileage and date reminder |
| Smoke | TC-SST-038 | 2016 | Print stickers automatically after the invoice is confirmed |
| Core | TC-SST-003 | 1981 | Save an item with mileage and period reminders |
| Core | TC-SST-012 | 1990 | List only configured items from the Work Order cart |
| Core | TC-SST-029 | 2007 | Calculate the next date for a period in days |
| Core | TC-SST-032 | 2010 | Print a mileage-only sticker without inventing a date |
| Core | TC-SST-034 | 2012 | Request the current mileage when it is missing |
| Core | TC-SST-039 | 2017 | Do not print stickers automatically when Auto print is off in Share Options |
| Core | TC-SST-047 | 2025 | Use the product value over the service value in a package |
| Core | TC-SST-049 | 2027 | Apply the minimum interval in a package |
| Core | TC-SST-051 | 2029 | Allow sticker printing only with the Print Service Sticker permission |
| Full | TC-SST-007 | 1985 | Reject a zero or negative reminder period |
| Full | TC-SST-018 | 1996 | Show a message when the Work Order has no eligible items |
| Full | TC-SST-027 | 2005 | Block printing of an unconfigured item when manual entry is not allowed |

Removed from the regression suites on 1 December 2026 (still in the story plan): 011 (1989), 014 (1992), 031 (2009), 033 (2011), 035 (2013), 048 (2026), 050 (2028), 052 (2030), 053 (2031), 001 (1978), 002 (1980), 004 (1982), 005 (1983), 006 (1984), 009 (1987), 010 (1988), 015 (1993), 016 (1994), 017 (1995), 021 (1999), 023 (2001), 024 (2002), 025 (2003), 026 (2004), 028 (2006), 030 (2008), 040 (2018), 042 (2020), 043 (2021), 045 (2023).

### 6.7 POS Dashboard (Story 214, plan cases TC-POS)

| Level | Case | DevOps ID | Test |
|---|---|---|---|
| Smoke | TC-POS-005 | 1890 | Calculate Overview Daily Sales with discount and returns |
| Smoke | TC-POS-022 | 1907 | Calculate expected cash for opening cash, cash sales, and cash refund |
| Smoke | TC-POS-031 | 1926 | Calculate Gross Profit from net sales and COGS |
| Core | TC-POS-034 | 1929 | Calculate Output VAT net of sales-return VAT |
| Core | TC-POS-036 | 1931 | Calculate Net VAT Payable |
| Core | TC-POS-007 | 1892 | Exclude ineligible documents from Overview Daily Sales |
| Core | TC-POS-013 | 1898 | Count today's confirmed invoices and fully paid invoices |
| Core | TC-POS-017 | 1902 | Count today's Work Orders by current status |
| Core | TC-POS-019 | 1904 | Classify Overview inventory stock states |
| Core | TC-POS-023 | 1908 | Exclude electronic sales and electronic refunds from physical cash |
| Core | TC-POS-027 | 1912 | Calculate payment-method distribution from actual confirmed collections |
| Core | TC-POS-071 | 1918 | Count Work Orders by creation date and current status |
| Core | TC-POS-074 | 1921 | Calculate Cash Sales Balance and Cash Refunds Balance, including split payments |
| Core | TC-POS-075 | 1922 | Reduce Expected Cash Balance by a confirmed cash deposit |
| Core | TC-POS-035 | 1930 | Calculate Input VAT net of purchase-return VAT |
| Core | TC-POS-043 | 1939 | Calculate Sales Total Sales, Net Sales, and invoice count |
| Core | TC-POS-058 | 1961 | Calculate Total Payment Received and payment-method breakdown |
| Core | TC-POS-086 | 1966 | Apply Cash tab period controls and reject an invalid range |
| Core | TC-POS-063 | 1968 | Classify Inventory stock at minimum, zero, negative, and normal levels |
| Full | TC-POS-009 | 1894 | Show New Sales when yesterday is zero and today is positive |
| Full | TC-POS-029 | 1924 | Calculate current Inventory Value |
| Full | TC-POS-046 | 1942 | Calculate Refund Amount and Return Rate using return date |
| Full | TC-POS-078 | 1948 | Include documents on the boundary dates of a custom range |
| Full | TC-POS-079 | 1949 | Verify Items and Method values for multi-quantity, multi-line, and split-paid documents |
| Full | TC-POS-087 | 1972 | Exclude inactive items from Inventory counts, value, and grid |

Removed from the regression suites on 1 December 2026 (still in the story plan): 002 (1887), 028 (1913), 068 (1915), 072 (1919), 076 (1923), 032 (1927), 077 (1932), 040 (1936), 052 (1953), 084 (1960), 001 (1886), 006 (1891), 008 (1893), 010 (1895), 011 (1896), 012 (1897), 014 (1899), 015 (1900), 016 (1901), 018 (1903), 020 (1905), 021 (1906), 024 (1909), 025 (1910), 026 (1911), 067 (1914), 069 (1916), 070 (1917), 073 (1920), 030 (1925), 033 (1928), 037 (1933), 038 (1934), 039 (1935), 041 (1937), 042 (1938), 044 (1940), 045 (1941), 047 (1943), 048 (1944), 049 (1945), 050 (1946), 051 (1947), 080 (1950), 081 (1951), 082 (1952), 053 (1954), 054 (1955), 055 (1956), 056 (1957), 057 (1958), 083 (1959), 059 (1962), 061 (1964), 085 (1965), 062 (1967), 064 (1969), 065 (1970), 066 (1971).

| Level | Check | Test |
|---|---|---|
| Core (local DB check) | Stock tables chain, queries H11 to H14, H22, H24, H27, H30, H32 of [US-214-POS-Dashboard.sql](../../QA-Database-Reference/Database-Queries/US-214-POS-Dashboard.sql) | Every sale of a product writes a Stock Out with its line and store transaction at the item cost; returns, purchases, purchase returns and adjustments write the matching Stock In or Stock Out |

### 6.8 Vehicle Advisory, VIS (Story 1718, plan 1882 suite 2321, cases TC-VIS)

Added after Run 83 (30/11/2026, build 1.2.532, vehicle 1111BBB). License is out of scope (Development field).

| Level | Case | DevOps ID | Test |
|---|---|---|---|
| Smoke | TC-VIS-014 | 2335 | Add a compatible customer item to the Work Order |
| Core | TC-VIS-021 | 2342 | Do not create or change customer items from VIS results |
| Core | TC-VIS-030 | 2351 | Show only compatible items when the filter is enabled |
| Core | TC-VIS-037 | 2358 | Show the same compatibility in VIS results and the item list |
| Core | TC-VIS-046 | 2367 | Show Added to Current WO in green for services in this Work Order |
| Core | TC-VIS-050 | 2371 | Show the completed Work Order in Vehicle History on the next visit |
| Full | TC-VIS-038 | 2359 | Do not show the tag on items without confirmed compatibility |

Removed from the regression suites on 1 December 2026 (still in the story plan): 001 (2322), 003 (2324), 012 (2333), 023 (2344), 029 (2350), 031 (2352), 036 (2357), 028 (2349).

### 6.9 Manual Payment Methods (Story 2469, plan 1882 suite 2482, cases TC-PM)

Added after Runs 85 and 86 (08/12/2026, build 1.2.577, vehicle 1111AAA, service Car Wash). Six manual methods (Tabby, Tamara, MISPay, stc Qitaf, Al Rajhi Mokafaa, Tasheel); details saved in SalInvoiceReceiptPayment.PaymentInfoJson, checks Q1 to Q10 in QA-Database-Reference/Database-Queries/US-2469-Manual-Payment-Methods.sql. On DevOps since 08/12/2026 (user approval, top 13 only): Smoke 2181 TC-PM-011; Core 2182 TC-PM-001, 012 to 016, 023, 024, 026, 028, 029; Full 2183 TC-PM-019. The other 8 cases (marked local) stay in this plan only.

Updated 10/12/2026 (story rev 14 and 15 of 09/12, MAC1 1.2.584): Mada, Visa and Master are now card types of one Credit Card method (types from the Portal form Credit Card Type List, saved as PaymentInfoJson.CreditCardTypeID, checks Q11 to Q15); stc Qitaf has no Redeemed Points; two digital methods, or the same digital method twice, on one invoice are not allowed. TC-PM-023 now checks that a second digital method is rejected, TC-PM-021 that Redeemed Points is gone. Bugs 2483 and 2484 are Closed (09/12): their retest cases TC-PM-002 and 020 were added to Core suite 2182 on 10/12/2026 (user approval). New Credit Card cases TC-PM-031 to 038 are on DevOps in suite 2482 (2523 to 2530) and stay local in this plan.

Updated 10/12/2026 evening (Run 88, MAC1 1.2.586, vehicle 5281DRB, checks Q16 to Q19): all 9 cases left passed. A second digital method is stopped with "Only one payment method besides Cash and Credit Card is allowed per invoice" (TC-PM-023); the same digital method again is merged into one line, as with Cash (TC-PM-037); a card type added or cancelled on the Portal reaches MAC1 after Sync (TC-PM-036). Bugs 2516, 2517 and 2520 were closed on 10/12/2026: their retest rows are TC-PM-017 and TC-PM-022 (moved from Full to Core) and TC-CD-025 of Story 432; all three were added to Core suite 2182 on DevOps on 14/12/2026 with the user's approval.

| Level | Case | DevOps ID | Test |
|---|---|---|---|
| Smoke | TC-PM-011 | 2495 | Pay a Work Order in full with Tabby, all fields filled; details saved in PaymentInfoJson |
| Core | TC-PM-023 | 2507 | Two different digital methods on one invoice are not allowed (rev 14) |
| Core | TC-PM-024 | 2508 | Split one invoice between a new method and Cash |
| Core | TC-PM-026 | 2510 | POS Dashboard Cash tab lists the new methods with their amounts |
| Core (local) | TC-PM-027 | 2511 | Payments with a new method are not counted as cash |
| Core | TC-PM-028 | 2512 | Executive Summary after an invoice paid with a new method |
| Core | TC-PM-029 | 2513 | Return of an invoice paid with a new method is refunded in Cash only |
| Core | TC-PM-002 | 2486 | Retest of Bug 2483 (closed 09/12): each payment method card shows its icon |
| Core | TC-PM-020 | 2504 | Retest of Bug 2484 (closed 09/12): Holder Mobile Number format |
| Core | TC-PM-017 | 2501 | Pay with each new method using the required fields only; retest of Bug 2516 (closed 10/12): the label stays above each filled field |
| Core | TC-PM-022 | 2506 | Arabic text and special characters in the detail fields are saved as typed; retest of Bug 2517 (closed 10/12): letters can be typed in the text fields |
| Core | TC-CD-025 | 2423 | Retest of Bug 2520 (closed 10/12): Close Day lists every payment type with its picture (Story 432 case) |
| Core (local) | TC-PM-032 | 2524 | Credit Card Type list shows the Submitted types of the Portal |
| Core (local) | TC-PM-034 | 2526 | Pay in full with Credit Card, type Visa; CreditCardTypeID, masked CardNumber, TransactionNo saved |
| Full (local) | TC-PM-003 | 2487 | Every payment method card can be reached when the grid has more rows |
| Full (local) | TC-PM-004 | 2488 | The payment method lookup holds the new methods and one Credit Card method (DB, Q11) |
| Full (local) | TC-PM-018 | 2502 | Holder Name is required for Tabby, Tamara, MISPay and Tasheel |
| Full (local) | TC-PM-021 | 2505 | stc Qitaf has no Redeemed Points field (rev 15) |
| Full (local) | TC-PM-025 | 2509 | Remove a new-method payment line before the invoice is completed |
| Full (local) | TC-PM-031 | 2523 | Credit Card shows Credit Number, Type and Transaction Number with the required marks |
| Full (local) | TC-PM-033 | 2525 | Credit Card cannot be confirmed with a required field empty |
| Full (local) | TC-PM-035 | 2527 | Each card type (MasterCard, Mada) is saved with its own type ID |
| Full (local) | TC-PM-036 | 2528 | A card type added or cancelled on the Portal reaches MAC1 after sync (needs approval to change Portal data) |

Not added: TC-PM-005 to 010 (fields of each method, covered by TC-PM-011 to 016, which open every method's form); TC-PM-038 (one-time check of the 10/12 data migration).

### 6.10 Closed POS stories without earlier test cases (added 21/12/2026, not run yet)

On 19/12/2026, test cases were written in plan 1882 for the 27 POS stories that were Closed without test cases: 1586 (About, cases 2570 to 2585) plus 26 stories (cases 2588 to 2966). Each story has a requirement suite inside a static folder named after its screen. The JSON files are in `docs/closed-stories/` and `docs/about/`. The cases below were chosen by the rules of section 3.

Status: **on DevOps since 21/12/2026, not run yet**. 33 of them were removed again the same day as near-duplicates (section 16); 68 stay. The user asked for all 101 cases to be added to the suites of Test Plan 2115: Smoke 2181 (2), Core 2182 (67, now 46) and Full 2183 (32, now 20). Section 11 normally adds a case only after its first run, so these rules apply until each case has passed once:
1. A failure of one of the two new Smoke cases (TC-MIL-002, TC-DRW-001) does not reject the build. It is reported to the user and analysed before a verdict is given.
2. After its first run with evidence, a case keeps its level or moves to another one. If it fails or waits for an answer, it goes to section 8 and leaves its suite.

Not added:
1. Stories 356 (Demo) and 1809 (Demo Loyalty): static demo screens with no business rule.
2. Layout, Arabic, navigation, search and paging cases of every story, following the trim rule of section 14.
3. Cases that repeat a plan case already in place:
   - TC-DSH-006 repeats TC-SOC-047.
   - TC-RPT-001 and TC-RPE-011 printing repeat REG-APP-004.
   - TC-VCL-009 for a WO voucher repeats REG-APP-021.
   - TC-BAY-011 repeats REG-INT-005.
   - TC-VEH-003 and TC-WO-004 are kept on purpose: TC-VEH-003 checks the vehicle record, and TC-WO-004 checks the Work Order start.

#### 6.10.A Sign In, users and company

| Level | Case | DevOps ID | Story | Test |
|---|---|---|---|---|
| Core | TC-SGN-001 | 2588 | 137 | Log in with a registered mobile number and OTP |
| Core | TC-SGN-019 | 2606 | 137 | Change the password and log in with the new one |
| Core | TC-SGN-020 | 2607 | 137 | Keep the user logged in after closing and reopening the app |
| Full | TC-SGN-009 | 2596 | 137 | Show the forgot-password warning after 3 failed password attempts |
| Full | TC-SGN-016 | 2603 | 137 | Reject an OTP after its expiry time |
| Core | TC-MOB-006 | 2640 | 197 | KSA: store a number typed with 05 in the standard format |
| Full | TC-MOB-009 | 2643 | 197 | KSA: reject a number with an invalid network prefix |
| Core | TC-GDB-012 | 2623 | 139 | Open the Company Dashboard from the company card and keep the last company |
| Full | TC-GDB-017 | 2628 | 139 | Require the admin PIN before Remove Company |
| Core | TC-CPR-003 | 2872 | 1046 | Show the company information |
| Core | TC-USR-008 | 2659 | 213 | Block a user and stop their access |
| Core | TC-USR-012 | 2663 | 213 | Accept, reject or ignore a join request from the notification |
| Core | TC-ABT-012 | 2581 | 1586 | Show the date and time of the last successful synchronization |
| Full | TC-ABT-013 | 2582 | 1586 | Open the About screen while the application is offline |
| Core | TC-WF-002 | 2897 | 1561 | Use the built-in workflow New > Draft > Submit when EnableWorkflow = No |
| Core | TC-WF-004 | 2899 | 1561 | Keep mandatory validations and stock integrity with the built-in workflow |

#### 6.10.B Customer, vehicle, mileage and bay

| Level | Case | DevOps ID | Story | Test |
|---|---|---|---|---|
| Core | TC-VEH-008 | 2678 | 219 | Warn about an already registered plate and select the existing vehicle |
| Full | TC-VEH-004 | 2674 | 219 | Reject a VIN that is not 17 characters |
| Full | TC-VEH-015 | 2685 | 219 | Accept only past, current and next year |
| Core | TC-CUS-004 | 2741 | 450 | Require VAT number and address for a Saudi company customer (ZATCA) |
| Core | TC-CUS-009 | 2746 | 450 | Change the mobile number after a valid OTP |
| Core | TC-CUS-014 | 2751 | 450 | Use a customer created on the Work Order and sync it |
| Smoke | TC-MIL-002 | 2903 | 1567 | Accept a mileage greater than the last and show the difference |
| Core | TC-MIL-003 | 2904 | 1567 | Reject a mileage lower than the last |
| Core | TC-MIL-008 | 2909 | 1567 | Override a lower mileage with the permission |
| Core | TC-MIL-011 | 2912 | 1567 | Keep a mileage history and save the mileage type on the WO |
| Full | TC-MIL-010 | 2911 | 1567 | Not offer override to a user without the permission |
| Core | TC-BAY-005 | 2758 | 496 | Mark a capacity-1 bay as occupied and block a second vehicle |
| Core | TC-BAY-006 | 2759 | 496 | Return the bay to Available when the service is completed |
| Full | TC-BAY-007 | 2760 | 496 | Allow unlimited vehicles with capacity 0 |

#### 6.10.C Items and service packages on the Work Order

| Level | Case | DevOps ID | Story | Test |
|---|---|---|---|---|
| Core | TC-IFP-016 | 2734 | 445 | Create the Item, ItemKindProperties and ItemPriceList records on save |
| Core | TC-IFP-017 | 2735 | 445 | Show the new active item in the WO list, filters and search |
| Full | TC-IFP-007 | 2725 | 445 | Accept an empty barcode and reject a duplicate barcode |
| Full | TC-IFP-014 | 2732 | 445 | Reject a selling price of zero or less |
| Core | TC-IFS-009 | 2815 | 963 | Put the price on the WO price list and continue the transaction |
| Core | TC-IFSP-012 | 2828 | 964 | Labor Only: price is the sum of the service prices and no items are needed |
| Core | TC-IFSP-013 | 2829 | 964 | Labor & Item: require items for the service and include their value |
| Core | TC-IFSP-014 | 2830 | 964 | Apply Editable Qty Yes and No in the Work Order |
| Full | TC-IFSP-007 | 2823 | 964 | Block adding the same service twice |
| Core | TC-ITD-008 | 2774 | 497 | Show the real stock quantity and Out of Stock |
| Core | TC-ITD-010 | 2776 | 497 | Change the price for this voucher only |
| Core | TC-ITD-011 | 2777 | 497 | Change the price for all next vouchers |
| Core | TC-ITD-021 | 2787 | 497 | Reset the price and keep the screen responsive after changing the unit in the cart |
| Full | TC-ITD-019 | 2785 | 497 | Prevent removing the default unit |
| Core | TC-SPS-014 | 2713 | 435 | Add the completed package to the WO with its tax |
| Full | TC-SPS-015 | 2714 | 435 | Not allow an item without a defined price |
| Core | TC-SPD-004 | 2805 | 868 | Keep the package details after saving and reopening the WO |

#### 6.10.D Cash drawer and opening balance

| Level | Case | DevOps ID | Story | Test |
|---|---|---|---|---|
| Smoke | TC-DRW-001 | 2863 | 1029 | Open the drawer for a cash payment with the default mode |
| Core | TC-DRW-003 | 2865 | 1029 | Open the drawer only for cash with mode 'Open when payment method is cash' |
| Core | TC-DRW-004 | 2866 | 1029 | Never open the drawer with mode 'Not opened' |
| Core | TC-OB-017 | 2852 | 1021 | Submit and create the stock transaction |
| Core | TC-OB-018 | 2853 | 1021 | Block editing a submitted opening balance |
| Core | TC-OB-022 | 2857 | 1021 | Import a valid Excel file |
| Full | TC-OB-004 | 2839 | 1021 | Block a date before the system start date |
| Full | TC-OB-019 | 2854 | 1021 | Block an opening balance for an item already opened or with transactions |
| Full | TC-OB-023 | 2858 | 1021 | Import a file with some invalid rows |

#### 6.10.E Vouchers, reports and sharing

| Level | Case | DevOps ID | Story | Test |
|---|---|---|---|---|
| Core | TC-VCL-009 | 2798 | 658 | Print a voucher with the template of its type |
| Core | TC-RPE-002 | 2918 | 1618 | Invoice report: filters, columns and split payments |
| Core | TC-RPE-003 | 2919 | 1618 | Daily Sales report: summary and details |
| Core | TC-RPE-006 | 2922 | 1618 | Inventory Balance report: opening and closing for the period |
| Core | TC-RPE-011 | 2927 | 1618 | End of Day report: closed by and payment totals |
| Full | TC-RPE-013 | 2929 | 1618 | Reject Date From after Date To |
| Full | TC-RPE-015 | 2931 | 1618 | Totals cover the whole filtered result and show a no-results message |
| Core | TC-WOR-003 | 2937 | 1621 | Match the WO Detail report count and totals with the database |
| Core | TC-WOR-005 | 2939 | 1621 | Match the WO report lines and totals with the WO |
| Core | TC-DSH-010 | 2950 | 1726 | Save & Send the entered mobile to the customer |
| Core | TC-DSH-017 | 2957 | 1726 | Keep the document status unchanged after sharing |
| Full | TC-DSH-005 | 2945 | 1726 | Block printing when no printer is assigned |

## 7. Portal

### 7.1 Portal screens and reports

| ID | Level | Test | Source |
|---|---|---|---|
| REG-PRT-001 (2267) | Smoke | Portal opens with no Application Error and the Item list loads (automated: `npm run test:portal:smoke`) | Bug 1864 |
| REG-PRT-002 (2268) | Smoke | Invoice report layout is correct and its QR code scans | Bugs 1976, 1857, Story 1632 |
| REG-PRT-003 (2269) | Core | Return Invoice report layout is correct | Bug 1865 |
| REG-PRT-004 (local) | Core | End of Day report works and shows data | Bug 1850 |
| REG-PRT-005 (local) | Core | Create a new E-Invoice Certificate, and a clear message is shown on error | Bug 1696 |
| REG-PRT-006 (local) | Core | Only items whose status is assigned to a document type are offered | Bug 1750 |
| REG-PRT-007 (local) | Core | Company data and image match the app Company Profile | Bug 1822 |

### 7.2 Portal and MacOne Integration

Based on [Portal_MacOne_Integration_Report.md](../integration/Portal_MacOne_Integration_Report.md), section 4.

| ID | Level | Test | Report ref |
|---|---|---|---|
| REG-INT-001 (2270) | Smoke | New customer and vehicle reach the app after Sync | 4.1, 4.2 |
| REG-INT-002 (local) | Smoke | New item reaches My items and the WO catalog with the right price | 4.3, 4.4, 4.18 |
| REG-INT-003 (local) | Smoke | WO, invoice and return made in the app appear in the Portal at once | Section 5 |
| REG-INT-004 (local) | Core | New discount reaches the app and applies correctly | 4.12, 4.13 |
| REG-INT-005 (local) | Core | New bay reaches the app with its capacity | 4.9 |
| REG-INT-006 (local) | Core | Branch payment methods appear on the Payment screen | 4.10 |
| REG-INT-007 (local) | Core | Cancelled item disappears from the app after Sync | 4.5 |
| REG-INT-008 (local) | Core | New vehicle make and bank reach the app | 4.6, 4.7 |
| REG-INT-009 (local) | Core | Tax procedure 15 percent applies on taxable items | 4.15 |

## 8. Excluded for now

These join the plan when the bug is fixed, the feature is complete, or the business answers.

| No | Area | Cases | Reason |
|---|---|---|---|
| 8.1 | Workorder | Discount label | Bug 1975 open |
| 8.2 | Workorder | TC-WO-017 (package added with qty 1), TC-WO-018 (Clear cart removes the discount); also package oil in Portal, package lines and Sync | Bug drafts not yet opened |
| 8.2a | Workorder | TC-WO-006 (lower mileage), TC-WO-008 (full bay), TC-WO-016 (out of stock product), TC-WO-044 (change shown) | Expected result not confirmed by QA lead yet (open points in WO_Test_Cases.md section 5) |
| 8.2b | Workorder | TC-WO-074 (return of a service adds no stock) | Fails: bug draft e-20261120-007 |
| 8.3 | Workorder | Promotion, store item assignment | Feature not finished (6.12), finding 6.6 |
| 8.4 | Share Options | TC-SOC 001, 022, 033, 034, 037, 052 | Fail in the last run |
| 8.5 | Share Options | TC-SOC 041, 046, 048, 050, 051, 055, 057 | Open bug drafts |
| 8.6 | Share Options | TC-SOC 014, 015 | Need a second POS terminal |
| 8.8 | Service Sticker | TC-SST 019, 020 | Not needed: the business dropped the template Active flag and Branch link (18/11/2026) |
| 8.9 | Service Sticker | TC-SST 044 | Out of scope: "Mark the sticker as printed" struck out in the story (revision of 17/11/2026) |
| 8.10 | Service Sticker | TC-SST 046, 054, 055 | Print History not supported yet |
| 8.11 | POS Dashboard | TC-POS 003 (1888), 004 (1889) | Blocked in Run 80: a second account with other permissions and a second branch, terminal and session are needed. Checked by the tester on 25/11/2026 (OK), kept here until evidence is attached |
| 8.11a | POS Dashboard | TC-POS 060 (1963) | Not applicable: the Cash Deposit button was removed from the story |
| 8.12d | Stock tables | Sales Return of a service item; duplicate Stock Out header (H25); duplicate Stock Adjustment number | Bug draft e-20261120-007, bug draft for H25, Bug 2287 (Story 990) |
| 8.13 | Version update | Update environment | Bug 1861 open (Story 928) |
| 8.14 | About | TC-ABT-002 (2571), TC-ABT-015 (2584) | Wait for question e-20261219-018: which fields are company-specific, and how a missing value is shown. Story 1046 (Company Profile) left this row on 21/12/2026: it is Closed and its cases are proposed in 6.10.A |
| 8.15 | Vehicle Advisory | TC-VIS 015 (2336), 049 (2370) | Needs Investigation in Run 83: add twice and Remove behaviour (business question), Stock Value drop vs sale cost after paying a WO with a VIS item (story 214 formula, question e-20261130-055) |
| 8.16 | Vehicle Advisory | TC-VIS 016 (2337), 018 (2339), 027 (2348), 042 (2363) | Not run: Portal data preparation (016, 018), approval to disconnect the network (027), a vehicle without history (042) |
| 8.17 | Vehicle Advisory | TC-VIS 002, 004 to 011, 013, 017, 019, 020, 022, 024 to 026, 033 to 035, 039 to 041, 043 to 045, 047, 048, 051 | Wait for business answers (dashboard questions e-20261126-006 to 018, e-20261130-054); 010 and the license lines out of scope |
| 8.18 | Payment Methods | TC-PM-037 (2529) | The same digital method twice: expected behaviour (message or merge like Cash) waits for question PM-8. Run 88 on 1.2.586: the amount is merged into the existing line (case Passed, its expected result allows either); stays here until PM-8 is answered. TC-PM-002 and 020 left this section on 10/12/2026 (Bugs 2483 and 2484 closed, now Core) |
| 8.19 | Payment Methods | TC-PM-030 (2514) | Not run: the network must be switched off on the test PC by the tester |
| 8.20 | Share Options, POS Dashboard | No case excluded; watch during the run | Bug drafts of 08/12/2026: closing Share Options after a payment (X or back arrow) e-mails the invoice (e-20261208-047); Overview stays on Loading after the Shared successfully panel, restart needed (e-20261208-049) |
| 8.21 | Item Form (Service Package) | No case written | Story 964: the story does not describe the behaviour of the pricing type "Labor & Item (fixed)". A business question is needed before a case is written |
| 8.22 | Open Drawer | No case written | Story 1029: the story does not say which level wins when OpenCashDrawerMode is set on more than one level. A business question is needed before a case is written |

## 9. Run record

| Run | Date | App build | Portal version | Level | Pass | Fail | Blocked | Not run | Decision |
|---|---|---|---|---|---|---|---|---|---|
| 84 | 02/12/2026 | 1.2.554 | 2026.12.2.7 | Full (Smoke + Core + Full, 101) | 76 | 3 | 8 | 14 (5 inconclusive, 5 not run, 4 paper check pending) | Go with conditions: Smoke passed; see Run84_Report.md |
| 89 | 21/12/2026 | 1.2.606 | 2026.12.21.2 | Smoke (25) | 21 | 1 | 3 | 0 | No-Go by the Smoke stop rule (TC-SST-013 failed, draft e-20261221-007, Medium); see Run89_Business_Report.pdf |
| 90 | 21/12/2026 | 1.2.606 | 2026.12.21.2 | Full (Smoke + Core + Full, 165) | 61 | 2 | 4 | 98 (12 inconclusive, 86 not run) | No-Go recommended: card number saved unmasked (draft e-20261221-011), Daily Sales Report payment columns wrong (draft e-20261221-012), TC-SST-013 failed in Run 89; see Run90_Business_Report.pdf |
| 91 | 22/12/2026 | 1.2.606 | 2026.12.21.2 | Full from the start (Smoke + Core + Full, 165), new day TO_11000058 | 108 | 2 | 41 | 14 (14 inconclusive, 0 not run; continued 08:54-09:50, 5 cases passed by user verification) | Smoke: no failure (19 pass, 1 inconclusive TC-WO-053 rounding, 4 blocked printer/drawer). No-Go recommended unless the business accepts: card number saved unmasked (draft e-20261221-011), Daily Sales Report payment columns empty (TC-RPE-003, draft e-20261221-012); new: End of Day report cash difference wrong (TC-RPE-011, draft e-20261222-005, High); saved by the user as Bug 3085 and Bug 3086. See reporting/runs/91/out (Business_Release_Report_Run_91_v5.pdf/.html, QA_Technical_Report_Run_91_v5.html/.pdf, Release_Email_Report_Run_91_v5.pdf/.html) |

## 10. Suggestions

| No | Suggestion | Benefit |
|---|---|---|
| 10.1 | Create a Test Plan "Release Regression" on DevOps with three suites (Smoke, Core, Full), built as query based suites on the tags `Regression-Smoke`, `Regression-Core`, `Regression-Full` | Each run is saved on DevOps with the build number, and a newly tagged case joins by itself |
| 10.2 | Create the REG-APP, REG-WO, REG-PRT and REG-INT cases on DevOps after review (with your approval) | All regression cases live in one place |
| 10.3 | Automate the Portal parts first with Playwright (REG-PRT and the Portal checks of REG-INT) | Saves time on every release |
| 10.4 | After each release, move fixed bugs from section 8 into Core | The plan stays current |

## 11. Adding a new story

Every story that QA tests joins this plan. The steps below are done when the first execution run of the story finishes.

| No | Step | Details |
|---|---|---|
| 11.1 | Choose the cases | Apply the rules of section 3 to the story's cases: the main daily flow goes to Smoke, the happy scenarios and calculations go to Core, validation and edge cases go to Full |
| 11.2 | Add the story section | Add a subsection under section 6 (MacOne App) or section 7 (Portal) with the story ID, and list the cases per level with their DevOps IDs |
| 11.3 | Record the exclusions | Cases that fail, have an open bug, are not applicable or wait for a business answer go to section 8 with the reason |
| 11.4 | Update the summary | Update the counts in section 5 |
| 11.4a | Add to the flow | Put each new case in its stage in flow/build_flow.py, update the suite counts (EXPECTED) and the case export it reads, and run it. After the cases are on DevOps, run flow/Reorder_Suites.ps1 (with approval) |
| 11.5 | Add on DevOps | After approval, add the chosen cases to suite Smoke 2181, Core 2182 or Full 2183 in Test Plan 2115 (no tags; the case itself is not edited). Remove a case from its suite when it moves to section 8 |
| 11.6 | Story not complete | If the main flow is important but the story is not complete, add its cases with the tag `Provisional`, as done for the Workorder |

The plan is also updated when:

| No | Event | Action |
|---|---|---|
| 11.7 | A bug is closed | Add a retest case for it to Core, and remove its line from section 8 |
| 11.8 | A story changes scope | Review its cases in the plan and move the ones no longer valid to section 8 |
| 11.9 | A story is complete | Remove the `Provisional` tag after its cases are checked against the final story |
| 11.10 | A new story is analysed | Write in its QA analysis: related modules, shared logic, affected tables, dependent workflows, integrations, the chosen regression cases and each exclusion with its reason (`docs/workflows/NEW-STORY-WORKFLOW.md`, step 2) |
| 11.11 | A bug is fixed | Besides 11.7: list the related workflows the fix can affect, check if existing cases cover them, and add coverage or write why it is not needed (`docs/workflows/BUG-RETEST-WORKFLOW.md`). Suites on DevOps change only with approval |

## 12. Review of 20 November 2026

| No | Change | Applied |
|---|---|---|
| 12.1 | 44 cases moved between suites and 4 put on hold, by priority (P0 Smoke, P1 Core, P2 and P3 Full) and business flow. The DevOps suites now take precedence over the level lists of sections 6.2 and 6.5 to 6.7 | 20/11/2026 |
| 12.2 | Priority field set on 132 test cases to match the review | 20/11/2026 |
| 12.3 | TC number added to the titles of the 92 Share Options and Service Sticker cases (from the AzureDevOps_Map.csv files) | 20/11/2026 |
| 12.4 | Release day runs by business flow: before start, Start WO, cart and pricing, totals and VAT, payment, invoice and printing, share options, sticker, WO lifecycle, stock, returns, Portal, dashboard, close day | Run order in the review page, section 3 |
| 12.5 | On hold until the answer or fix: 1904 and 1968 (inventory counting rule, question e-20261120-075), 1950 (expected result not confirmed), 2014 (outdated: miles are converted to km) | 20/11/2026 |
| 12.6 | 8 Smoke cases created on DevOps and added to Smoke 2181: REG-APP-001 (2263), 002 (2264), 003 (2265), 010 (2266), REG-PRT-001 (2267), 002 (2268), 003 (2269), REG-INT-001 (2270). Text in [Smoke_Gap_Cases_Draft.md](Smoke_Gap_Cases_Draft.md) | 20/11/2026 |
| 12.7 | TC-POS-010 (1895) and TC-POS-033 (1928) added to Full 2183 after their pass in Run 77, approved by the user | 22/11/2026 |
| 12.8 | After Run 80 of Story 214: 13 TC-POS cases added (Core 1922, 1927, 1968; Full 1891, 1914, 1952, 1924, 1925, 1967, 1969, 1942, 1965, 1950), 3 removed from Full (1936, 1953, 1966, Bug 2288). On hold now only 1904 (Bug 2286) and 2014. Approved by the user | 23/11/2026 |
| 12.10 | TC-POS-009 (1894) added to Full 2183 after its pass in Demo Company on 24/11/2026 (Run 80). Approved by the user | 24/11/2026 |
| 12.11 | Bugs 2286, 2288 and 2294 Closed: retest cases 1904, 1936, 1953, 1966, 1918 added to Core and removed from Excluded (8.12a, b, c). Passed in Run 82. Added to Core suite 2182 on DevOps with the user's approval (Core 78 cases) | 25/11/2026 |
| 12.12 | Bugs 2516, 2517 and 2520 Closed (10/12): retest cases TC-PM-017 (2501), TC-PM-022 (2506) and TC-CD-025 (2423) added to Core suite 2182 on DevOps with the user's approval (Core 71 cases) | 14/12/2026 |
| 12.13 | 101 cases of the 27 Closed POS stories (section 6.10) added to the suites at the user's request: Smoke 2181 +2 (27), Core 2182 +67 (138), Full 2183 +32 (55). They have not run yet; see the rules in 6.10 | 21/12/2026 |
| 12.14 | One run order for the 165 cases ([flow/Regression_Flow.md](flow/Regression_Flow.md)), Smoke as a separate first round in the same Test Run, and the cases reordered inside suites 2181, 2182 and 2183. Replaces the order of 12.4. Approved by the user | 23/12/2026 |
| 12.15 | TC-SST-038 (2016), TC-SST-039 (2017) and TC-SOC-039 (2074): preconditions and notes now name the Auto print flag of Share Option Configurations; title of TC-SST-039 changed. Steps and expected results not changed. Approved by the user | 23/12/2026 |
| 12.16 | Printer, drawer or OTP not available: the device part counts as Passed by decision of the QA lead, with a fixed comment and its own line in the report (flow file, section 3). Exception to the rule that a Pass needs evidence, for these cases only | 23/12/2026 |
| 12.17 | Rows 11.10 and 11.11 added, and a note in 13.4 that the reports come from the reporting system. No case, level or suite changed | 24/12/2026 |
| 12.9 | Executive Summary in Smoke: TC-POS 031 (1926), 034 (1929), 036 (1931) moved from Core to Smoke, Priority set to 1. Approved by the user | 23/11/2026 |

## 13. Release day runbook

Trigger: the user says "run regression" (or "run the regression test"). Follow these steps in order.

### 13.1 Preparation

| No | Step | Purpose |
|---|---|---|
| 13.1.1 | Read the app build from System & Devices > About, and the Portal version | Every result and bug is tied to a build |
| 13.1.2 | Run the dashboard sync and list bugs whose status changed since the last run | A closed bug means a retest; an open bug means a known, expected failure |
| 13.1.3 | Read section 8 (Excluded) and `QA-Database-Reference/Relationship-Knowledge-Base.md` | Know what is out and why |
| 13.1.4 | Prepare what section 3 of [flow/Regression_Flow.md](flow/Regression_Flow.md) lists: vehicles 5281DRB and 5282GZT, branch price list items, QA database access, user Role with the permission each case needs, the Purchase Invoice of the run day, printer, drawer and OTP if available | Report anything missing before the run starts, not halfway |
| 13.1.5 | Create a Test Run on DevOps from Plan 2115 with the build number, and log it on the dashboard (test_run) | Every result is stored in one place |
| 13.1.6 | Take a dashboard baseline screenshot and run the baseline DB queries | Final figures are compared with the change the run made |

### 13.2 Execution

| No | Level | Order | Stop rule |
|---|---|---|---|
| 13.2.1 | Round 1: Smoke 2181 | The 25 cases in the order of [flow/Regression_Flow.md](flow/Regression_Flow.md), section 4. Prepare section 3 of that file first | Any failure: stop, report the build as rejected, do not start round 2 |
| 13.2.2 | Round 2: Core 2182 | Section 5 of the same file, stages 1 to 18, without the Full cases. Run the stock DB check (Stock_chain_check.sql) before stage 17 (Close Day) | Continue on failure; report any P1 failure to the user at once |
| 13.2.3 | Round 2: Full 2183 | Only when the user asks (major release or go live). The Full cases run inside the same stages, together with Core | As Core |

For every case:
1. Execute it in the visible app.
2. Take real UI and SSMS screenshots, named `TC-xxx_ui_*.png` and `TC-xxx_db_Qn.png`.
3. Save each query in the story SQL file and the indexes.
4. Record the outcome in the Test Run and attach the screenshots.
5. Use one customer and vehicle through the flows, so the dashboard checks at the end verify the run's own transactions.

### 13.3 On failure

1. Repeat once and confirm the build number.
2. Check for an existing open bug or draft on the same issue.
3. New failure: log a `bug_draft` on the dashboard and describe the finding to the user. Never open a bug on DevOps; the user writes and opens it.

### 13.4 Close

1. Update the test_run on the dashboard and the run record in section 9.
2. Write a short report: results per level and flow, new bugs, known failures, cases not run with the reason, and a Go or No-Go recommendation with its reason.
   Since 22/12/2026 (user decision) all reports of a run are built only with [reporting/README.md](reporting/README.md): QA Technical, Business Release and Release Email. The next paragraph is the earlier way and stays as the description of the content.
   Also produce a formal business report as PDF (user request, 2026-12-21): `docs/regression/runs/RunNN_Business_Report.pdf`, built like `Run89_Business_Report_Build.py`. It explains to the business what was tested and how (method, result rules, environment), the results by business area in plain language, the financial figures check, findings with business impact, checks not completed, the recommendation with the decision needed and a glossary, in the formal layout of QA-RTR-2026-090 (Run90_Business_Report_Build.py: document control and sign-off table). No screenshots in the report (user decision 2026-12-21); all evidence goes to the results of the Test Run and the QA Task.
3. Hand to the user: the QR scan on a phone (REG-PRT-002), the real printer check, and the Go or No-Go decision when a Core case fails.

Expected time: Smoke 2 to 3 hours, Core 1 to 2 days.

## 14. Trim of 1 December 2026

The plan had grown to 253 cases (Smoke 36, Core 89, Full 128). With the user's approval it was cut to 101, keeping only important flows. Removed cases leave the regression suites only; they stay in their story plans and can come back at any time.

**The DevOps suites are the source of truth.** Sections 5 and 6 were rebuilt from them on 1 December 2026.

| Rule | Applied as |
|---|---|
| Smoke | The cashier's daily flow only: open WO, add, price, totals, pay Cash, invoice, print with QR, return, stock, Portal, login, opening day, sync, sticker print, Daily Sales, expected cash, Gross Profit, add from VIS |
| Core | One case per business rule or calculation, plus retests of fixed bugs. Duplicate and near-duplicate cases removed (for example the same total with quantity 2, a second card method, a second invalid date range on another tab) |
| Full | Only edge cases with real risk: invalid values, boundaries, unavailable printer, inactive items, two WOs at once. Layout, navigation, link-opening, search and export cases removed |

| Area | Smoke | Core | Full | Removed |
|---|---|---|---|---|
| Workorder (TC-WO) | 11 | 18 | 5 | 20 |
| POS Dashboard (TC-POS) | 3 | 16 | 6 | 59 |
| Service Sticker (TC-SST) | 2 | 10 | 6 | 30 |
| Share Options (TC-SOC) | 1 | 4 | 4 | 34 |
| Vehicle Advisory (TC-VIS) | 1 | 6 | 1 | 8 |
| App, Portal, Integration (REG) | 6 | 1 | 0 | 1 |
| Total | 24 | 55 | 22 | 152 |

| File | Content |
|---|---|
| [review/Suites_before_trim_2026-12-01.tsv](review/Suites_before_trim_2026-12-01.tsv) | All 253 cases and their suite before the trim (to restore) |
| [review/Trim_2026-12-01.tsv](review/Trim_2026-12-01.tsv) | Every case: old level, new level (S, C, F, R = removed), ID, title |
| [review/trim_decisions.py](review/trim_decisions.py) | The decisions as lists of IDs |

## 15. Regression Runner tool

Added 17 December 2026. A local tool that guides a tester or the manager through this plan on their own PC and writes the report. It reads the suites of Test Plan 2115 and the QA database read only, and never writes to Azure DevOps or opens bugs.

| No | Item | Value |
|---|---|---|
| 15.1 | Folder | `tools/regression-runner` (guide for the user of the tool: its README.md) |
| 15.2 | Start | `Start-Regression.bat`, opens the tool in the browser on this PC only |
| 15.3 | Flow | Prepare (section 13.1), Execute in business flow order (section 13.2.1) with steps, result, screenshots with caption band and highlight, DB checks; Executive Summary before and after; Finish with the suggested decision (Smoke failure rejects the build) |
| 15.4 | Output | One folder per run: report.html, results.tsv (same columns as Run84_results.tsv), evidence (captioned and _raw), db (exact SQL and CSV) |
| 15.5 | DB checks | 14 read only checks in `app/data/checks.json`, also in General-Queries.sql as G-RR1 to G-RR14 (G-RR14 finds the return of an invoice for the automatic run) |
| 15.6 | Hand over | `build/Package.ps1` refreshes the cases from DevOps and this plan (sections 4, 8, 9), then builds `dist/MAC1-Regression-Runner_<date>.zip` without settings or runs |
| 15.7 | After a manager run | QA reads the zip, writes and opens the bugs from the drafts, and records the run in section 9 |
| 15.8 | Automatic cases | 13 Smoke cases run by themselves on MAC1 (UI Automation and the real mouse, `app/auto`): REG-APP-002 (partly: Open Day; Opening Balance Summary by hand), TC-WO-001, 010, 020, 031, 040, 050, 070, 065, TC-POS-022, 005, 031 (flow sale) and TC-PM-011 (Tabby). Each compares the screen with the expected result and with the QA database and takes screenshots with a red box on the checked value. Verified on build 1.2.602 on 2026-12-17: all 12 complete cases Passed |
| 15.9 | Automatic run data | Per run: QA vehicle 5281DRB (Settings), Car Wash and Tire - Item (600.00 Cash), a 25.00 QA_SST Brake Check sale returned in Cash (QA limits Cash refunds to 50.00), a 100.00 Tabby payment. Cases of prepared data (TC-POS-005, 022, 031) check the same rule with the documents of the run |
| 15.10 | Written, not tried yet | 47 more automatic cases (A? in the tool) written from the DevOps steps and the Run 84 notes on 2026-12-17, not run on MAC1 yet: TC-PM-001, 002, 012 to 017, 019, 020, 022 to 024, 026, 028, 029; TC-WO-003, 011 to 014, 021, 022, 033, 041, 043, 047, 060, 061, 071, 072; TC-POS-009, 013, 017, 019, 023, 027, 034, 035, 036, 071; TC-SOC-039; TC-VIS-014, 030, 037, 038, 046. Until a case is verified a mismatch gives Needs investigation, never Failed. First run to do when the PC is free; TC-VIS cases need WO TO_11000372 on 1111BBB closed |
| 15.11 | Still manual | Printed paper, QR scan, stickers (TC-SST), printers (TC-SOC except 039), email received, Close Day (PIN), next day (TC-WO-063), discount above max (TC-WO-024), new vehicle (TC-WO-004), two WOs (TC-WO-064), product return (TC-WO-073, Cash refund limit 50.00), other user or terminal, Portal cases (REG-PRT, REG-INT, TC-WO-080 to 084), TC-VIS-021, 032, 050 |
| 15.12 | Checks before a run | The tool finds MAC1 on the PC by itself (open app, settings, app package, shortcuts, installed programs, usual folders), saves its path and opens it; not found: message 'MAC1 is not installed on this PC', nothing runs. QA database not reachable: the run goes on with screen checks only, DB checks skipped, 16 cases that need the database marked Not run |
| 15.13 | Recovery during a run | Business day not open (dashboard '--' or MAC1 message): opened with the Settings start cash and the step repeated; messages closed with safe buttons only and quoted in the comment; panels closed; company card opened; MAC1 restarted if closed; after a case that did not pass, back to the dashboard before the next case. Stops with a message only for: MAC1 not installed, sign-in screen, Arabic screen. Screen areas are mapped to the MAC1 window size (reference 1920 x 1032). Verified on 2026-12-17 with a read-only case (version read, day check, 1.00 mapping) |
| 15.14 | Never stops by itself | Mouse or keyboard used: pause until the PC is free for 20 s, then go on (Stop button, 30 minutes in use, MAC1 not installed, sign-in without a saved MAC1 user, Arabic screen are the only ends). Vehicle busy or missing: second QA vehicle (autoPlate2 5282GZT), the busy work order is left untouched; missing bay: first available bay; missing return item: cheapest available item up to 45.00. Verified 2026-12-17: pause and resume with TC-POS-017 (now verified) and TC-POS-036 |
| 15.15 | MAC1 sign-in before a run | After the precheck the tool asks for the MAC1 user name and password and signs in with them when MAC1 shows the sign-in screen: environment next to the version checked against Settings (5 taps on the version change it, repeated until it matches, else stop before signing in), then Login with username/Email, user name, password, Log In (screen layout given by the user 2026-12-17). Remember on this PC: saved in Settings with DPAPI; otherwise kept encrypted in auto\login.json, read and deleted by the runner at its start. Never sent back to the page, never logged |

## 16. Near-duplicate review of 21 December 2026

The user asked for fewer cases: no case that repeats another or is very close to it. POS Dashboard cases (TC-POS, TC-PM-028) were kept as they are, at the user's request. 55 cases left the suites (Smoke 2, Core 35, Full 18). They stay in their story plans and can come back at any time. Copy of the suites before the change: [review/Suites_before_dedup_2026-12-21.tsv](review/Suites_before_dedup_2026-12-21.tsv).

| Old level | Case | DevOps ID | Covered by, or why removed |
|---|---|---|---|
| Smoke | TC-WO-054 | 2238 | Check the QR code during TC-WO-053 (same printed invoice) |
| Smoke | TC-WO-050 | 2234 | Paying in TC-WO-040 creates the invoice; check the new number there |
| Core | TC-SST-037 | 2015 | Layout check (trim rule) |
| Core | TC-SOC-010 | 2045 | Registering the printer is the first step of TC-SOC-032 |
| Core | TC-DSH-003 | 2943 | Same as Smoke TC-SOC-036 (print with the configured printer) |
| Core | TC-WO-011 | 2207 | A product is added in Smoke TC-WO-031 (service and product) |
| Core | TC-WO-022 | 2217 | The discount is applied inside TC-WO-033 (totals after discount) |
| Core | TC-WO-041 | 2226 | Credit Card is paid inside TC-WO-043 (Cash and Credit Card) |
| Core | TC-WO-060 | 2242 | The void is done inside TC-WO-072 and TC-WO-081 |
| Core | TC-WO-061 | 2243 | Continuing a pending WO is done inside TC-WO-063 |
| Core | TC-VEH-003 | 2673 | New vehicle created in TC-WO-004; check the vehicle record there |
| Core | TC-VEH-022 | 2692 | Same flow as TC-WO-004 (new vehicle used in a WO) |
| Core | TC-VIS-032 | 2353 | Filter combination; the filter itself stays in TC-VIS-030 |
| Core | TC-PM-001 | 2485 | The six method cards are seen in TC-PM-002 (bug retest) |
| Core | TC-PM-012 | 2496 | Each method is paid in TC-PM-017; all fields filled stays in Smoke TC-PM-011 |
| Core | TC-PM-013 | 2497 | As TC-PM-012 |
| Core | TC-PM-014 | 2498 | As TC-PM-012 |
| Core | TC-PM-015 | 2499 | As TC-PM-012 |
| Core | TC-PM-016 | 2500 | As TC-PM-012 |
| Core | TC-ABT-005 | 2574 | The build is read from About at the start of every run (13.1.1) |
| Core | TC-MOB-011 | 2645 | Same rule as TC-MOB-006 for another country |
| Core | TC-GDB-016 | 2627 | Display only; the company card is opened in TC-GDB-012 |
| Core | TC-CPR-006 | 2875 | Display only; Company Profile is checked in TC-CPR-003 |
| Core | TC-USR-009 | 2660 | Unblock the user at the end of TC-USR-008 |
| Core | TC-BAY-004 | 2757 | Available and Occupied are seen in TC-BAY-005 and 006 |
| Core | TC-IFP-004 | 2722 | Defaults and tax are checked with the saved records in TC-IFP-016 |
| Core | TC-SPS-012 | 2711 | Screen validation; the package flow stays in TC-SPS-014 |
| Core | TC-SPD-002 | 2803 | Editable quantity is checked in TC-IFSP-014 (Yes and No) |
| Core | TC-VCL-005 | 2794 | Filter case (trim rule) |
| Core | TC-VCL-010 | 2799 | Status unchanged after sharing is checked in TC-DSH-017 |
| Core | TC-OB-008 | 2843 | The value is checked while submitting in TC-OB-017 |
| Core | TC-RPT-002 | 2880 | Same report as TC-RPE-011 (End of Day) |
| Core | TC-RPT-004 | 2882 | Same report as TC-RPE-003 (Daily Sales) |
| Core | TC-RPT-005 | 2883 | Same report as TC-RPE-006 (Inventory Balance) |
| Core | TC-RPE-012 | 2928 | Work Order report is checked in TC-WOR-005 |
| Core | TC-DSH-007 | 2947 | SMS is sent inside TC-DSH-010 |
| Core | TC-MIL-001 | 2902 | The mileage request is the first step of Smoke TC-MIL-002 |
| Full | TC-SOC-018 | 2053 | Unavailable printer is checked in TC-SOC-047 |
| Full | TC-SST-022 | 2000 | Unavailable printer is checked in TC-SOC-047 |
| Full | TC-SST-008 | 1986 | Same rule as TC-SST-007 (zero or negative value) |
| Full | TC-SST-041 | 2019 | Automatic printing is checked in Smoke TC-SST-038 |
| Full | TC-PM-019 | 2503 | Empty Holder Mobile is checked in TC-PM-020 |
| Full | TC-WO-047 | 2232 | The remaining amount is checked in the split of TC-PM-024 |
| Full | TC-MOB-010 | 2644 | Mobile validation is kept in TC-MOB-009 |
| Full | TC-CUS-003 | 2740 | Same mobile rule as TC-MOB-009 |
| Full | TC-DSH-009 | 2949 | Same mobile rule as TC-MOB-009 |
| Full | TC-BAY-002 | 2755 | Duplicate code rule, kept in TC-IFP-007 and TC-SOC-012 |
| Full | TC-ITD-005 | 2771 | Duplicate item rule, kept in TC-IFP-007 |
| Full | TC-IFS-008 | 2814 | Same price rule as TC-IFP-014 |
| Full | TC-SPS-016 | 2715 | Near TC-SPS-015 (item not allowed) |
| Full | TC-SPD-003 | 2804 | Checked in TC-IFSP-014 (Editable Qty No) |
| Full | TC-VCL-006 | 2795 | Same date rule as TC-RPE-013 |
| Full | TC-MENU-003 | 2889 | Navigation (trim rule) |
| Full | TC-WF-003 | 2898 | Minor; the built-in workflow is checked in TC-WF-002 |
| Full | TC-MIL-004 | 2905 | Near TC-MIL-003 (lower mileage refused) |

When a case is removed because another case covers it, its check is done in the case named here. For example, check the QR code during TC-WO-053 and unblock the user at the end of TC-USR-008.
