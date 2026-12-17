# Release Regression Plan (MacOne App and Portal)

| Item | Value |
|---|---|
| Version | Draft 9, 14 December 2026: TC-PM-017 (2501), TC-PM-022 (2506) and TC-CD-025 (2423), the retest cases of Bugs 2516, 2517 and 2520, added to Core suite 2182 on DevOps with the user's approval (now 71 cases). Draft 8, 10 December 2026 (evening): Bugs 2516, 2517 and 2520 closed, so TC-PM-017 and 022 moved to Core (local) and TC-CD-025 added as Core (local) for their retest; Run 88 results in 6.9. Draft 7, 10 December 2026: story 2469 scope change (Credit Card with card types, Redeemed Points removed, no second digital method), 6.9 updated, Bugs 2483 and 2484 closed so TC-PM-002 and 020 added to Core suite 2182 (now 68 cases). Draft 6, 8 December 2026: story 2469 (manual payment methods) added in 6.9: 21 cases, 13 of them in the DevOps suites. Draft 5, 1 December 2026: plan trimmed from 253 to 101 cases, see section 14 |
| Owner | QA, myShop (Azure DevOps project Shop) |
| Applies to | Every MacOne app build and every Portal release in QA |
| Detailed WO cases | [WO_Smoke_Regression.md](WO_Smoke_Regression.md) |
| Azure DevOps | Test Plan 2115 "Release Regression", root suite 2116. Each case sits in one level only: Smoke 2181 (25), Core 2182 (71), Full 2183 (23) since 14 December 2026 (13 cases of story 2469 added on 8 December, TC-PM-002 and 020 on 10 December, TC-PM-017, 022 and TC-CD-025 on 14 December; trim of 1 December 2026 in section 14). The other REG cases marked local are not on DevOps |

## 1. How to use this plan

| No | Step |
|---|---|
| 1.1 | Choose the level from section 2 based on the type of release |
| 1.2 | Prepare the test data in section 4 and run Sync on the MacOne app |
| 1.3 | Run the areas in the order of section 5: Smoke first. If any Smoke case fails, stop and report, the build is rejected |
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

Updated 1 December 2026 after the trim (section 14). Smoke, Core and Full count the cases in the DevOps suites 2181, 2182 and 2183. Local means a REG case written in this plan but not on DevOps.

| No | Area | Story | Smoke | Core | Full | Local | Removed 1/12 | Excluded |
|---|---|---|---|---|---|---|---|---|
| 5.1 | Login, Opening Day and Sync | 431 | 3 | 0 | 0 | 3 | 0 | 0 |
| 5.2 | Workorder, Invoice and Printing | WO plan 2184 (story 493 not complete) | 11 | 18 | 5 | 1 | 20 | 7 |
| 5.3 | Return Invoice | none | 0 | 0 | 0 | 2 | 1 | 0 |
| 5.4 | Reports and Vouchers | 1618 | 0 | 0 | 0 | 5 | 0 | 0 |
| 5.5 | Share Options and Printers | 1041 | 1 | 4 | 4 | 0 | 34 | 15 |
| 5.6 | Service Reminder Sticker | 1624 | 2 | 10 | 6 | 0 | 30 | 6 |
| 5.7 | POS Dashboard | 214 | 3 | 16 | 6 | 1 | 59 | 3 |
| 5.7a | Vehicle Advisory (VIS) | 1718 | 1 | 6 | 1 | 0 | 8 | 35 |
| 5.7b | Manual Payment Methods | 2469 | 1 | 16 | 1 | 12 | 0 | 2 |
| 5.8 | Portal | 1632 and others | 2 | 1 | 0 | 4 | 0 | 0 |
| 5.9 | Portal and MacOne Integration | none | 1 | 0 | 0 | 8 | 0 | 0 |
| | Total | | 25 | 71 | 23 | 36 | 152 | 68 |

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
| Smoke | TC-WO-050 | 2234 | Invoice is created with a new number |
| Smoke | TC-WO-053 | 2237 | Printed invoice lines and totals |
| Smoke | TC-WO-054 | 2238 | QR code on the invoice |
| Smoke | TC-WO-065 | 2247 | Return an invoice made from a WO |
| Smoke | TC-WO-070 | 2248 | Selling a product reduces the stock |
| Smoke | TC-WO-080 | 2254 | Paid WO and invoice appear in the portal |
| Core | TC-WO-022 | 2217 | Apply an invoice discount |
| Core | TC-WO-041 | 2226 | Pay with Credit Card, type Mada |
| Core | TC-WO-060 | 2242 | Void a WO |
| Core | TC-WO-004 | 2201 | Add a new vehicle and start a WO for it |
| Core | TC-WO-011 | 2207 | Add a product to the cart |
| Core | TC-WO-012 | 2208 | Change the quantity of a line |
| Core | TC-WO-021 | 2216 | Price comes from the customer price list |
| Core | TC-WO-024 | 2219 | Discount above Max Discount is refused |
| Core | TC-WO-033 | 2223 | Totals after a discount |
| Core | TC-WO-043 | 2228 | Pay one invoice with Cash and Credit Card |
| Core | TC-WO-061 | 2243 | Leave a WO pending and continue it |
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
| Full | TC-WO-047 | 2232 | Switching method fills the remaining amount |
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

### 6.5 Share Options and Printers (Story 1041, plan cases TC-SOC)

| Level | Case | DevOps ID | Test |
|---|---|---|---|
| Smoke | TC-SOC-036 | 2071 | Print a document with the configured printer, layout and print count |
| Core | TC-SOC-010 | 2045 | Register a printer with a MAC One Printer Name |
| Core | TC-SOC-032 | 2067 | Assign a default printer per document |
| Core | TC-SOC-039 | 2074 | Documents are not printed automatically |
| Core | TC-SOC-047 | 2082 | Message when the default printer is unavailable |
| Full | TC-SOC-012 | 2047 | Printer Name must be unique within the terminal |
| Full | TC-SOC-018 | 2053 | Test Print fails when the printer is unavailable |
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
| Core | TC-SST-037 | 2015 | Fit a long service name on the sticker |
| Core | TC-SST-039 | 2017 | Do not print automatically for items with Auto Print set to No |
| Core | TC-SST-047 | 2025 | Use the product value over the service value in a package |
| Core | TC-SST-049 | 2027 | Apply the minimum interval in a package |
| Core | TC-SST-051 | 2029 | Allow sticker printing only with the Print Service Sticker permission |
| Full | TC-SST-007 | 1985 | Reject a zero or negative reminder period |
| Full | TC-SST-008 | 1986 | Reject a zero or negative reminder mileage |
| Full | TC-SST-018 | 1996 | Show a message when the Work Order has no eligible items |
| Full | TC-SST-022 | 2000 | Show a clear message when the printer is unavailable |
| Full | TC-SST-027 | 2005 | Block printing of an unconfigured item when manual entry is not allowed |
| Full | TC-SST-041 | 2019 | Print all eligible stickers automatically from one invoice |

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
| Core | TC-VIS-032 | 2353 | Combine Compatible with the vehicle with the other filters |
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
| Core | TC-PM-001 | 2485 | Payment screen lists the six new payment methods |
| Core | TC-PM-012 | 2496 | Pay in full with Tamara, all fields filled |
| Core | TC-PM-013 | 2497 | Pay in full with MISPay, all fields filled |
| Core | TC-PM-014 | 2498 | Pay in full with stc Qitaf, all fields filled |
| Core | TC-PM-015 | 2499 | Pay in full with Al Rajhi Mokafaa, all fields filled |
| Core | TC-PM-016 | 2500 | Pay in full with Tasheel, all fields filled |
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
| Full | TC-PM-019 | 2503 | Holder Mobile Number is required for all six methods |
| Full (local) | TC-PM-021 | 2505 | stc Qitaf has no Redeemed Points field (rev 15) |
| Full (local) | TC-PM-025 | 2509 | Remove a new-method payment line before the invoice is completed |
| Full (local) | TC-PM-031 | 2523 | Credit Card shows Credit Number, Type and Transaction Number with the required marks |
| Full (local) | TC-PM-033 | 2525 | Credit Card cannot be confirmed with a required field empty |
| Full (local) | TC-PM-035 | 2527 | Each card type (MasterCard, Mada) is saved with its own type ID |
| Full (local) | TC-PM-036 | 2528 | A card type added or cancelled on the Portal reaches MAC1 after sync (needs approval to change Portal data) |

Not added: TC-PM-005 to 010 (fields of each method, covered by TC-PM-011 to 016, which open every method's form); TC-PM-038 (one-time check of the 10/12 data migration).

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
| 8.14 | Company Profile | Story 1046 | Story still active, no cases yet |
| 8.15 | Vehicle Advisory | TC-VIS 015 (2336), 049 (2370) | Needs Investigation in Run 83: add twice and Remove behaviour (business question), Stock Value drop vs sale cost after paying a WO with a VIS item (story 214 formula, question e-20261130-055) |
| 8.16 | Vehicle Advisory | TC-VIS 016 (2337), 018 (2339), 027 (2348), 042 (2363) | Not run: Portal data preparation (016, 018), approval to disconnect the network (027), a vehicle without history (042) |
| 8.17 | Vehicle Advisory | TC-VIS 002, 004 to 011, 013, 017, 019, 020, 022, 024 to 026, 033 to 035, 039 to 041, 043 to 045, 047, 048, 051 | Wait for business answers (dashboard questions e-20261126-006 to 018, e-20261130-054); 010 and the license lines out of scope |
| 8.18 | Payment Methods | TC-PM-037 (2529) | The same digital method twice: expected behaviour (message or merge like Cash) waits for question PM-8. Run 88 on 1.2.586: the amount is merged into the existing line (case Passed, its expected result allows either); stays here until PM-8 is answered. TC-PM-002 and 020 left this section on 10/12/2026 (Bugs 2483 and 2484 closed, now Core) |
| 8.19 | Payment Methods | TC-PM-030 (2514) | Not run: the network must be switched off on the test PC by the tester |
| 8.20 | Share Options, POS Dashboard | No case excluded; watch during the run | Bug drafts of 08/12/2026: closing Share Options after a payment (X or back arrow) e-mails the invoice (e-20261208-047); Overview stays on Loading after the Shared successfully panel, restart needed (e-20261208-049) |

## 9. Run record

| Run | Date | App build | Portal version | Level | Pass | Fail | Blocked | Not run | Decision |
|---|---|---|---|---|---|---|---|---|---|
| 84 | 02/12/2026 | 1.2.554 | 2026.12.2.7 | Full (Smoke + Core + Full, 101) | 76 | 3 | 8 | 14 (5 inconclusive, 5 not run, 4 paper check pending) | Go with conditions: Smoke passed; see Run84_Report.md |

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
| 11.5 | Add on DevOps | After approval, add the chosen cases to suite Smoke 2181, Core 2182 or Full 2183 in Test Plan 2115 (no tags; the case itself is not edited). Remove a case from its suite when it moves to section 8 |
| 11.6 | Story not complete | If the main flow is important but the story is not complete, add its cases with the tag `Provisional`, as done for the Workorder |

The plan is also updated when:

| No | Event | Action |
|---|---|---|
| 11.7 | A bug is closed | Add a retest case for it to Core, and remove its line from section 8 |
| 11.8 | A story changes scope | Review its cases in the plan and move the ones no longer valid to section 8 |
| 11.9 | A story is complete | Remove the `Provisional` tag after its cases are checked against the final story |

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
| 12.9 | Executive Summary in Smoke: TC-POS 031 (1926), 034 (1929), 036 (1931) moved from Core to Smoke, Priority set to 1. Approved by the user | 23/11/2026 |

## 13. Release day runbook

Trigger: the user says "run regression" (or "run the regression test"). Follow these steps in order.

### 13.1 Preparation

| No | Step | Purpose |
|---|---|---|
| 13.1.1 | Read the app build from System & Devices > About, and the Portal version | Every result and bug is tied to a build |
| 13.1.2 | Run the dashboard sync and list bugs whose status changed since the last run | A closed bug means a retest; an open bug means a known, expected failure |
| 13.1.3 | Read section 8 (Excluded) and `QA-Database-Reference/Relationship-Knowledge-Base.md` | Know what is out and why |
| 13.1.4 | Check prerequisites: vehicles 5281DRB and 5282GZT, branch price list items, a real printer and a PDF printer, users with and without sticker permissions, QA database access, a Purchase Invoice in the Portal for Input VAT | Report anything missing before the run starts, not halfway |
| 13.1.5 | Create a Test Run on DevOps from Plan 2115 with the build number, and log it on the dashboard (test_run) | Every result is stored in one place |
| 13.1.6 | Take a dashboard baseline screenshot and run the baseline DB queries | Final figures are compared with the change the run made |

### 13.2 Execution

| No | Level | Order | Stop rule |
|---|---|---|---|
| 13.2.1 | Smoke 2181 | Business flow order of the review page, section 3: Login, Open Day, Sync, Work Order, pricing and discount, totals and VAT, Cash and Credit Card, invoice with print and QR, void, return, stock, Portal and reports, dashboard figures | Any failure: stop, report the build as rejected, do not start Core |
| 13.2.2 | Core 2182 | Same flow order with more detail, then the stock DB check (Stock_chain_check.sql), then Close Day | Continue on failure; report any P1 failure to the user at once |
| 13.2.3 | Full 2183 | Only when the user asks (major release or go live) | |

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
