# US-1718 Vehicle Advisory (VIS) in Work Order: Test Cases

## Document purpose

Manual test cases for User Story 1718 "myShop POS - Vehicle Advisory (VIS) in Work Order".

| Item | Value |
|---|---|
| Target | MAC One desktop application, QA environment, QA - Company |
| Azure DevOps | Plan 1882 "MAC1 - POS", suite 2321 (requirement-based, story 1718). IDs 2322 to 2372, map in [VIS_AzureDevOps_Map.csv](./VIS_AzureDevOps_Map.csv). Expected result on the last step only |
| Created | 2026-11-28; steps rewritten 2026-11-30 from the real screen on build 1.2.532 |
| Not applicable | License validation BR-1.1 and AC-02 (Development field: license not supported now) |
| VIS vehicle | 1111BBB NISSAN NAVARA 2019, VIN VSKVD3C4XKA111192 (given by the user for VIS). Second vehicle for changes: 5281DRB |
| SQL file | [US-1718-Vehicle-Advisory-VIS.sql](../../../QA-Database-Reference/Database-Queries/US-1718-Vehicle-Advisory-VIS.sql) |

## Screen observed on build 1.2.532 (2026-11-30)

| # | Element | Observed |
|---|---|---|
| 1 | Entry point | Work Order, three dots menu next to the WO number, Cart Actions tab, Vehicle Advisory |
| 2 | Tabs | VIS Compatible Items, Vehicle History, Maintenance |
| 3 | VIS Compatible Items | Recommended Engine Oil (Mineral 15W-40, 6 L) with related item engine oil - f; "1 Compatible items": Battery 70Ah, 1520865F0E, 97.75, tags INFINITI and OEM, Add + |
| 4 | Vehicle History | Visit list (date, WO number); Last completed visit: Last visit date, Mileage, WO total value, User ID; table Kind, Item Number, Item Name, Qty, Total |
| 5 | Maintenance | Current mileage; columns Service name, Service number, Last date, Next date, Next mileage, Status |
| 6 | Filter | Filter Items panel, switch Compatible with the vehicle, Apply and Reset; matching cards get the tag Compatible |

## Evidence rule

1. Each case lists the screenshots it needs, each with the English caption to print on it.
2. Screenshots are taken during execution only. No image is attached before the case runs, and none is mock-up or edited.
3. File names: `TC-VIS-xxx_ui_<name>.png` and `TC-VIS-xxx_db_<query>.png`, saved in `QA-Database-Reference/Screenshots/US-1718-Vehicle-Advisory-VIS/`.
4. The caption band goes outside the captured area and shows: case ID, the caption, date, build and environment. A red box marks the checked field. The raw original is kept beside it.

## 1. Access and vehicle eligibility

### TC-VIS-001: Show the Vehicle Advisory (VIS) icon on the Work Order

| Field | Value |
|---|---|
| Azure DevOps ID | 2322 |
| Story section | Scope, BR-01 |
| Category | Positive / UI |
| DB check | No DB impact (UI only) |

**Preconditions**

1. Vehicle 1111BBB NISSAN NAVARA 2019 (VIN VSKVD3C4XKA111192) exists in MAC1 and returns VIS data.
2. A working day is open on the POS.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1 and confirm the company QA - Company and the branch on the header. |  |
| 2 | Click the Menu icon (top left), then click Workorder under Quick Access. |  |
| 3 | On Vehicles List, Plate Number tab, type 1111BBB with the keypad (use ABC.. for the letters) and click Search. |  |
| 4 | In Search Results click 1111BBB NISSAN NAVARA - 2019. |  |
| 5 | On the Enter mileage panel click Skip, then click Continue. |  |
| 6 | On the Bay screen select Bay - 01 and click Assign Bay. |  |
| 7 | Click the three dots menu next to the WO number (top left). |  |
| 8 | Review the Cart Actions tab. | Vehicle Advisory is listed on the Cart Actions tab with its icon, under the WO number. |

**Screenshots to capture**

| File | Caption on the image |
|---|---|
| TC-VIS-001_ui_menu_vehicle_advisory.png | TC-VIS-001: Cart Actions menu, Vehicle Advisory entry boxed |

### TC-VIS-002: Open the Vehicle Advisory screen with its sections

| Field | Value |
|---|---|
| Azure DevOps ID | 2323 |
| Story section | Scope, BR-1, BR-2 |
| Category | Positive / UI |
| DB check | No DB impact (UI only) |

**Preconditions**

1. Vehicle 1111BBB NISSAN NAVARA 2019 (VIN VSKVD3C4XKA111192) exists in MAC1 and returns VIS data.
2. A working day is open on the POS.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1 and confirm the company QA - Company and the branch on the header. |  |
| 2 | Click the Menu icon (top left), then click Workorder under Quick Access. |  |
| 3 | On Vehicles List, Plate Number tab, type 1111BBB with the keypad (use ABC.. for the letters) and click Search. |  |
| 4 | In Search Results click 1111BBB NISSAN NAVARA - 2019. |  |
| 5 | On the Enter mileage panel click Skip, then click Continue. |  |
| 6 | On the Bay screen select Bay - 01 and click Assign Bay. |  |
| 7 | Click the three dots menu next to the WO number (top left). |  |
| 8 | On the Cart Actions tab click Vehicle Advisory. |  |
| 9 | Review the screen header and the tabs. | The Vehicle Advisory screen opens with the WO number, the vehicle 1111BBB NISSAN NAVARA - 2019, the bay and the user in the header, and three tabs: VIS Compatible Items, Vehicle History and Maintenance. |

**Screenshots to capture**

| File | Caption on the image |
|---|---|
| TC-VIS-002_ui_vis_screen.png | TC-VIS-002: Vehicle Advisory screen: header and the three tabs boxed |

**Note:** Needs Clarification (Q12, confirm the three tabs are the final layout): expected result pending the business answer; executed after the answer.

### TC-VIS-003: Open VIS directly for a vehicle that has full details

| Field | Value |
|---|---|
| Azure DevOps ID | 2324 |
| Story section | BR-01, AC-01 |
| Category | Positive |
| DB check | Query B1 |

**Preconditions**

1. Vehicle 1111BBB NISSAN NAVARA 2019 (VIN VSKVD3C4XKA111192) exists in MAC1 and returns VIS data.
2. A working day is open on the POS.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1 and confirm the company QA - Company and the branch on the header. |  |
| 2 | Click the Menu icon (top left), then click Workorder under Quick Access. |  |
| 3 | On Vehicles List, Plate Number tab, type 1111BBB with the keypad (use ABC.. for the letters) and click Search. |  |
| 4 | In Search Results click 1111BBB NISSAN NAVARA - 2019. |  |
| 5 | On the Enter mileage panel click Skip, then click Continue. |  |
| 6 | On the Bay screen select Bay - 01 and click Assign Bay. |  |
| 7 | Click the three dots menu next to the WO number (top left). |  |
| 8 | On the Cart Actions tab click Vehicle Advisory. |  |
| 9 | Review the VIS Compatible Items tab. |  |
| 10 | Run query B1 for 1111BBB in SSMS. | No VIN prompt is shown; the VIS Compatible Items tab loads the results for 1111BBB. Make, Model and Year on the header match the vehicle row in the database. |

**Screenshots to capture**

| File | Caption on the image |
|---|---|
| TC-VIS-003_ui_vis_loaded.png | TC-VIS-003: VIS Compatible Items loaded for 1111BBB, header boxed |
| TC-VIS-003_db_Q_B1.png | TC-VIS-003: SSMS: AutVehicle row of 1111BBB, Make/Model/Year boxed |

### TC-VIS-004: Block VIS when no vehicle is on the Work Order

| Field | Value |
|---|---|
| Azure DevOps ID | 2325 |
| Story section | BR-01, UI messages |
| Category | Negative |
| DB check | No DB impact (UI only) |

**Preconditions**

1. A Work Order can be opened without a vehicle (vehicle tracking setting allows it).

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, click the Menu icon, then click Workorder. |  |
| 2 | Open a Work Order without selecting a vehicle. |  |
| 3 | Click the three dots menu next to the WO number. |  |
| 4 | Click Vehicle Advisory. | Message: "Please select a vehicle before checking product compatibility." The user is asked to enter the vehicle details; no lookup starts. |

**Screenshots to capture**

| File | Caption on the image |
|---|---|
| TC-VIS-004_ui_no_vehicle_msg.png | TC-VIS-004: Message for a Work Order without a vehicle, text boxed |

**Note:** Needs Clarification (Q4, how a WO without a vehicle is opened): expected result pending the business answer; executed after the answer.

### TC-VIS-005: Show a message when the vehicle details are incomplete

| Field | Value |
|---|---|
| Azure DevOps ID | 2326 |
| Story section | BR-01, UI messages |
| Category | Negative |
| DB check | Query B1 |

**Preconditions**

1. A QA vehicle with Make, Model or Year missing (prepared in the Portal).

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1 and confirm the company QA - Company and the branch on the header. |  |
| 2 | Click the Menu icon (top left), then click Workorder under Quick Access. |  |
| 3 | On Vehicles List, Plate Number tab, type <incomplete vehicle plate> with the keypad (use ABC.. for the letters) and click Search. |  |
| 4 | In Search Results click <incomplete vehicle plate> <its model>. |  |
| 5 | On the Enter mileage panel click Skip, then click Continue. |  |
| 6 | On the Bay screen select Bay - 01 and click Assign Bay. |  |
| 7 | Click the three dots menu next to the WO number (top left). |  |
| 8 | On the Cart Actions tab click Vehicle Advisory. | Message: "The vehicle details are incomplete. Please complete the required information to check compatibility." |

**Screenshots to capture**

| File | Caption on the image |
|---|---|
| TC-VIS-005_ui_incomplete_msg.png | TC-VIS-005: Incomplete-details message, missing field boxed |
| TC-VIS-005_db_Q_B1.png | TC-VIS-005: SSMS: vehicle row with the empty column |

**Note:** Needs Clarification (Q3, minimum required fields): expected result pending the business answer; executed after the answer.

### TC-VIS-006: Retrieve Make, Model and Year from a valid VIN

| Field | Value |
|---|---|
| Azure DevOps ID | 2327 |
| Story section | Scope, BR-01 |
| Category | Positive |
| DB check | No DB impact (UI only) |

**Preconditions**

1. A vehicle without Make/Model/Year (or vehicle tracking off) and a valid VIN known to the provider.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1 and confirm the company QA - Company and the branch on the header. |  |
| 2 | Click the Menu icon (top left), then click Workorder under Quick Access. |  |
| 3 | On Vehicles List, Plate Number tab, type <vehicle without details> with the keypad (use ABC.. for the letters) and click Search. |  |
| 4 | In Search Results click <vehicle without details> <plate only>. |  |
| 5 | On the Enter mileage panel click Skip, then click Continue. |  |
| 6 | On the Bay screen select Bay - 01 and click Assign Bay. |  |
| 7 | Click the three dots menu next to the WO number (top left). |  |
| 8 | On the Cart Actions tab click Vehicle Advisory. |  |
| 9 | Enter the valid VIN when the VIN prompt opens and confirm. | The user must enter the VIN before VIS opens; Make, Model and Year are retrieved and the Vehicle Advisory details are displayed. |

**Screenshots to capture**

| File | Caption on the image |
|---|---|
| TC-VIS-006_ui_vin_prompt.png | TC-VIS-006: VIN entry prompt before VIS opens |
| TC-VIS-006_ui_vin_result.png | TC-VIS-006: Retrieved Make/Model/Year, values boxed |

**Note:** Needs Clarification (Q2 and Q4, known VIN and the VIN flow): expected result pending the business answer; executed after the answer.

### TC-VIS-007: Reject an invalid VIN

| Field | Value |
|---|---|
| Azure DevOps ID | 2328 |
| Story section | BR-01 |
| Category | Negative |
| DB check | No DB impact (UI only) |

**Preconditions**

1. Same vehicle as TC-VIS-006.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1 and confirm the company QA - Company and the branch on the header. |  |
| 2 | Click the Menu icon (top left), then click Workorder under Quick Access. |  |
| 3 | On Vehicles List, Plate Number tab, type <vehicle without details> with the keypad (use ABC.. for the letters) and click Search. |  |
| 4 | In Search Results click <vehicle without details> <plate only>. |  |
| 5 | On the Enter mileage panel click Skip, then click Continue. |  |
| 6 | On the Bay screen select Bay - 01 and click Assign Bay. |  |
| 7 | Click the three dots menu next to the WO number (top left). |  |
| 8 | On the Cart Actions tab click Vehicle Advisory. |  |
| 9 | Enter a VIN with a wrong length or invalid characters and confirm. | No vehicle details are retrieved and the user is informed; the lookup does not start. |

**Screenshots to capture**

| File | Caption on the image |
|---|---|
| TC-VIS-007_ui_invalid_vin.png | TC-VIS-007: Invalid VIN and the system response, VIN field boxed |

**Note:** Needs Clarification (Q3, exact message): expected result pending the business answer; executed after the answer.

### TC-VIS-008: Require the VIN when it is left empty

| Field | Value |
|---|---|
| Azure DevOps ID | 2329 |
| Story section | BR-01 |
| Category | Negative / Boundary |
| DB check | No DB impact (UI only) |

**Preconditions**

1. Same vehicle as TC-VIS-006.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1 and confirm the company QA - Company and the branch on the header. |  |
| 2 | Click the Menu icon (top left), then click Workorder under Quick Access. |  |
| 3 | On Vehicles List, Plate Number tab, type <vehicle without details> with the keypad (use ABC.. for the letters) and click Search. |  |
| 4 | In Search Results click <vehicle without details> <plate only>. |  |
| 5 | On the Enter mileage panel click Skip, then click Continue. |  |
| 6 | On the Bay screen select Bay - 01 and click Assign Bay. |  |
| 7 | Click the three dots menu next to the WO number (top left). |  |
| 8 | On the Cart Actions tab click Vehicle Advisory. |  |
| 9 | Leave the VIN empty and confirm. | The user cannot continue without a VIN. |

**Screenshots to capture**

| File | Caption on the image |
|---|---|
| TC-VIS-008_ui_empty_vin.png | TC-VIS-008: Empty VIN field and the blocking behaviour |

**Note:** Needs Clarification (Q4): expected result pending the business answer; executed after the answer.

### TC-VIS-009: Save the vehicle details retrieved by the VIN

| Field | Value |
|---|---|
| Azure DevOps ID | 2330 |
| Story section | BR-01 |
| Category | Integration / Data integrity |
| DB check | Query B1 before and after |

**Preconditions**

1. TC-VIS-006 data; run query B1 for the vehicle before the lookup.

| # | Action | Expected result |
|---|---|---|
| 1 | Run query B1 for the vehicle in SSMS and save the result. |  |
| 2 | Open MAC1 and confirm the company QA - Company and the branch on the header. |  |
| 3 | Click the Menu icon (top left), then click Workorder under Quick Access. |  |
| 4 | On Vehicles List, Plate Number tab, type <vehicle without details> with the keypad (use ABC.. for the letters) and click Search. |  |
| 5 | In Search Results click <vehicle without details> <plate only>. |  |
| 6 | On the Enter mileage panel click Skip, then click Continue. |  |
| 7 | On the Bay screen select Bay - 01 and click Assign Bay. |  |
| 8 | Click the three dots menu next to the WO number (top left). |  |
| 9 | On the Cart Actions tab click Vehicle Advisory. |  |
| 10 | Enter the valid VIN and confirm. |  |
| 11 | Run query B1 again. | The database change matches the business answer (VIN and Make/Model/Year stored or not stored) and no other vehicle row changes. |

**Screenshots to capture**

| File | Caption on the image |
|---|---|
| TC-VIS-009_db_Q_B1_before.png | TC-VIS-009: SSMS before: vehicle row without details |
| TC-VIS-009_db_Q_B1_after.png | TC-VIS-009: SSMS after: changed columns boxed |

**Note:** Needs Clarification (Q4, where the details are saved): expected result pending the business answer; executed after the answer.

### TC-VIS-010: Use VIS with no license check

| Field | Value |
|---|---|
| Azure DevOps ID | 2331 |
| Story section | BR-1.1, Development field |
| Category | Positive |
| DB check | No DB impact (UI only) |

**Preconditions**

1. Vehicle 1111BBB NISSAN NAVARA 2019 (VIN VSKVD3C4XKA111192) exists in MAC1 and returns VIS data.
2. A working day is open on the POS.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1 and confirm the company QA - Company and the branch on the header. |  |
| 2 | Click the Menu icon (top left), then click Workorder under Quick Access. |  |
| 3 | On Vehicles List, Plate Number tab, type 1111BBB with the keypad (use ABC.. for the letters) and click Search. |  |
| 4 | In Search Results click 1111BBB NISSAN NAVARA - 2019. |  |
| 5 | On the Enter mileage panel click Skip, then click Continue. |  |
| 6 | On the Bay screen select Bay - 01 and click Assign Bay. |  |
| 7 | Click the three dots menu next to the WO number (top left). |  |
| 8 | On the Cart Actions tab click Vehicle Advisory. |  |
| 9 | Review the screen for any license message. | Vehicle Advisory opens without any license message (license is not supported in this release). |

**Screenshots to capture**

| File | Caption on the image |
|---|---|
| TC-VIS-010_ui_no_license_msg.png | TC-VIS-010: Vehicle Advisory opened with no license prompt |

**Note:** Needs Clarification (Q1, VIS open to every user): expected result pending the business answer; executed after the answer.

## 2. VIS compatible items

### TC-VIS-011: Retrieve compatible items with Item Code, Kind and OEM tag

| Field | Value |
|---|---|
| Azure DevOps ID | 2332 |
| Story section | BR-1, AC-03 |
| Category | Positive |
| DB check | No DB impact (UI only) |

**Preconditions**

1. Vehicle 1111BBB NISSAN NAVARA 2019 (VIN VSKVD3C4XKA111192) exists in MAC1 and returns VIS data.
2. A working day is open on the POS.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1 and confirm the company QA - Company and the branch on the header. |  |
| 2 | Click the Menu icon (top left), then click Workorder under Quick Access. |  |
| 3 | On Vehicles List, Plate Number tab, type 1111BBB with the keypad (use ABC.. for the letters) and click Search. |  |
| 4 | In Search Results click 1111BBB NISSAN NAVARA - 2019. |  |
| 5 | On the Enter mileage panel click Skip, then click Continue. |  |
| 6 | On the Bay screen select Bay - 01 and click Assign Bay. |  |
| 7 | Click the three dots menu next to the WO number (top left). |  |
| 8 | On the Cart Actions tab click Vehicle Advisory. |  |
| 9 | Stay on the VIS Compatible Items tab. |  |
| 10 | Review the counter "N Compatible items" and each item card. | Each compatible item card shows item name, item code, price per unit, brand tag (for example INFINITI) and the OEM tag on OEM items. The counter equals the number of cards. |

**Screenshots to capture**

| File | Caption on the image |
|---|---|
| TC-VIS-011_ui_vis_list.png | TC-VIS-011: Compatible items list: counter, code, brand and OEM tags boxed |

**Note:** Needs Clarification (Q2 expected list, Q8 OEM rule): expected result pending the business answer; executed after the answer.

### TC-VIS-012: Show the Add button only beside matching customer items

| Field | Value |
|---|---|
| Azure DevOps ID | 2333 |
| Story section | BR-1, AC-05 |
| Category | Positive |
| DB check | Item match query (to write after query A4) |

**Preconditions**

1. Vehicle 1111BBB NISSAN NAVARA 2019 (VIN VSKVD3C4XKA111192) exists in MAC1 and returns VIS data.
2. A working day is open on the POS.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1 and confirm the company QA - Company and the branch on the header. |  |
| 2 | Click the Menu icon (top left), then click Workorder under Quick Access. |  |
| 3 | On Vehicles List, Plate Number tab, type 1111BBB with the keypad (use ABC.. for the letters) and click Search. |  |
| 4 | In Search Results click 1111BBB NISSAN NAVARA - 2019. |  |
| 5 | On the Enter mileage panel click Skip, then click Continue. |  |
| 6 | On the Bay screen select Bay - 01 and click Assign Bay. |  |
| 7 | Click the three dots menu next to the WO number (top left). |  |
| 8 | On the Cart Actions tab click Vehicle Advisory. |  |
| 9 | Review every compatible item card. |  |
| 10 | Run the item match query for the codes shown. | Every card whose code exists in the customer items shows Add +. The code on the card matches the customer item in the database. |

**Screenshots to capture**

| File | Caption on the image |
|---|---|
| TC-VIS-012_ui_add_button.png | TC-VIS-012: Compatible item card with Add + boxed |
| TC-VIS-012_db_Q_match.png | TC-VIS-012: SSMS: InvItem row with the same code |

### TC-VIS-013: Show external items as references that cannot be added

| Field | Value |
|---|---|
| Azure DevOps ID | 2334 |
| Story section | BR-1, BR-07, AC-04 |
| Category | Negative |
| DB check | Item match query |

**Preconditions**

1. Vehicle 1111BBB NISSAN NAVARA 2019 (VIN VSKVD3C4XKA111192) exists in MAC1 and returns VIS data.
2. A working day is open on the POS.
3. VIS returns at least one code that is not in the customer items.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1 and confirm the company QA - Company and the branch on the header. |  |
| 2 | Click the Menu icon (top left), then click Workorder under Quick Access. |  |
| 3 | On Vehicles List, Plate Number tab, type 1111BBB with the keypad (use ABC.. for the letters) and click Search. |  |
| 4 | In Search Results click 1111BBB NISSAN NAVARA - 2019. |  |
| 5 | On the Enter mileage panel click Skip, then click Continue. |  |
| 6 | On the Bay screen select Bay - 01 and click Assign Bay. |  |
| 7 | Click the three dots menu next to the WO number (top left). |  |
| 8 | On the Cart Actions tab click Vehicle Advisory. |  |
| 9 | Look for VIS items that are not in the customer items. |  |
| 10 | Run the item match query. | Items not in the customer database are shown as fitment references without Add + and cannot be added to the Work Order. |

**Screenshots to capture**

| File | Caption on the image |
|---|---|
| TC-VIS-013_ui_external_item.png | TC-VIS-013: External reference without Add +, boxed |
| TC-VIS-013_db_Q_match.png | TC-VIS-013: SSMS: no InvItem row for that code |

**Note:** Needs Clarification (Q2, on 1.2.532 only customer items were seen; need a vehicle with external references): expected result pending the business answer; executed after the answer.

### TC-VIS-014: Add a compatible customer item to the Work Order

| Field | Value |
|---|---|
| Azure DevOps ID | 2335 |
| Story section | BR-1, AC-05, Workflow A |
| Category | Positive / Integration |
| DB check | WO lines query (to write after query A3) |

**Preconditions**

1. Vehicle 1111BBB NISSAN NAVARA 2019 (VIN VSKVD3C4XKA111192) exists in MAC1 and returns VIS data.
2. A working day is open on the POS.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1 and confirm the company QA - Company and the branch on the header. |  |
| 2 | Click the Menu icon (top left), then click Workorder under Quick Access. |  |
| 3 | On Vehicles List, Plate Number tab, type 1111BBB with the keypad (use ABC.. for the letters) and click Search. |  |
| 4 | In Search Results click 1111BBB NISSAN NAVARA - 2019. |  |
| 5 | On the Enter mileage panel click Skip, then click Continue. |  |
| 6 | On the Bay screen select Bay - 01 and click Assign Bay. |  |
| 7 | Click the three dots menu next to the WO number (top left). |  |
| 8 | On the Cart Actions tab click Vehicle Advisory. |  |
| 9 | Click Add + on Battery 70Ah (1520865F0E). |  |
| 10 | Click the back arrow to return to the Work Order. |  |
| 11 | Review the cart, then run the WO lines query. | Battery 70Ah is added to the cart once with qty 1 and price 97.75 per Each; Total, Sub-total and Tax update. The Work Order line exists in the database after the cart is saved. |

**Screenshots to capture**

| File | Caption on the image |
|---|---|
| TC-VIS-014_ui_added_to_wo.png | TC-VIS-014: Cart with Battery 70Ah added from VIS, line and totals boxed |
| TC-VIS-014_db_Q_wo_lines.png | TC-VIS-014: SSMS: Work Order line row for the item |

### TC-VIS-015: Add the same compatible item twice

| Field | Value |
|---|---|
| Azure DevOps ID | 2336 |
| Story section | BR-07 |
| Category | Negative / Duplicate |
| DB check | WO lines query |

**Preconditions**

1. Vehicle 1111BBB NISSAN NAVARA 2019 (VIN VSKVD3C4XKA111192) exists in MAC1 and returns VIS data.
2. A working day is open on the POS.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1 and confirm the company QA - Company and the branch on the header. |  |
| 2 | Click the Menu icon (top left), then click Workorder under Quick Access. |  |
| 3 | On Vehicles List, Plate Number tab, type 1111BBB with the keypad (use ABC.. for the letters) and click Search. |  |
| 4 | In Search Results click 1111BBB NISSAN NAVARA - 2019. |  |
| 5 | On the Enter mileage panel click Skip, then click Continue. |  |
| 6 | On the Bay screen select Bay - 01 and click Assign Bay. |  |
| 7 | Click the three dots menu next to the WO number (top left). |  |
| 8 | On the Cart Actions tab click Vehicle Advisory. |  |
| 9 | Click Add + on Battery 70Ah. |  |
| 10 | Click Add + on Battery 70Ah again. |  |
| 11 | Return to the Work Order and review the cart, then run the WO lines query. | The cart follows the existing rule for a repeated item, the same as adding it twice from the item list (quantity 2 on one line, or the rule in force). |

**Screenshots to capture**

| File | Caption on the image |
|---|---|
| TC-VIS-015_ui_add_twice.png | TC-VIS-015: Cart after the second Add, quantity or lines boxed |
| TC-VIS-015_db_Q_wo_lines.png | TC-VIS-015: SSMS: Work Order lines after save |

### TC-VIS-016: Match VIS items by Item Code, not by description

| Field | Value |
|---|---|
| Azure DevOps ID | 2337 |
| Story section | BR-07 |
| Category | Negative |
| DB check | Item match query |

**Preconditions**

1. Vehicle 1111BBB NISSAN NAVARA 2019 (VIN VSKVD3C4XKA111192) exists in MAC1 and returns VIS data.
2. A working day is open on the POS.
3. A customer item with a name similar to a VIS item but a different code (prepared in the Portal).

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1 and confirm the company QA - Company and the branch on the header. |  |
| 2 | Click the Menu icon (top left), then click Workorder under Quick Access. |  |
| 3 | On Vehicles List, Plate Number tab, type 1111BBB with the keypad (use ABC.. for the letters) and click Search. |  |
| 4 | In Search Results click 1111BBB NISSAN NAVARA - 2019. |  |
| 5 | On the Enter mileage panel click Skip, then click Continue. |  |
| 6 | On the Bay screen select Bay - 01 and click Assign Bay. |  |
| 7 | Click the three dots menu next to the WO number (top left). |  |
| 8 | On the Cart Actions tab click Vehicle Advisory. |  |
| 9 | Review the compatible items. |  |
| 10 | Run the item match query. | The similar-name customer item is not shown as compatible; matching uses the item code only. |

**Screenshots to capture**

| File | Caption on the image |
|---|---|
| TC-VIS-016_ui_no_desc_match.png | TC-VIS-016: Compatible list without the similar-name item |
| TC-VIS-016_db_Q_match.png | TC-VIS-016: SSMS: the codes differ |

### TC-VIS-017: Match Item Code with case, space and dash differences

| Field | Value |
|---|---|
| Azure DevOps ID | 2338 |
| Story section | BR-07 |
| Category | Boundary |
| DB check | Item match query |

**Preconditions**

1. Vehicle 1111BBB NISSAN NAVARA 2019 (VIN VSKVD3C4XKA111192) exists in MAC1 and returns VIS data.
2. A working day is open on the POS.
3. Customer items whose codes differ from a VIS code only by case, spaces or dashes (prepared in the Portal).

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1 and confirm the company QA - Company and the branch on the header. |  |
| 2 | Click the Menu icon (top left), then click Workorder under Quick Access. |  |
| 3 | On Vehicles List, Plate Number tab, type 1111BBB with the keypad (use ABC.. for the letters) and click Search. |  |
| 4 | In Search Results click 1111BBB NISSAN NAVARA - 2019. |  |
| 5 | On the Enter mileage panel click Skip, then click Continue. |  |
| 6 | On the Bay screen select Bay - 01 and click Assign Bay. |  |
| 7 | Click the three dots menu next to the WO number (top left). |  |
| 8 | On the Cart Actions tab click Vehicle Advisory. |  |
| 9 | Review the compatible items. |  |
| 10 | Run the item match query. | Matching follows the business rule for code format. |

**Screenshots to capture**

| File | Caption on the image |
|---|---|
| TC-VIS-017_ui_code_format.png | TC-VIS-017: VIS code and customer code side by side |
| TC-VIS-017_db_Q_match.png | TC-VIS-017: SSMS: exact stored codes |

**Note:** Needs Clarification (Q7): expected result pending the business answer; executed after the answer.

### TC-VIS-018: Block adding a compatible item that breaks Work Order rules

| Field | Value |
|---|---|
| Azure DevOps ID | 2339 |
| Story section | BR-07, AC-13 |
| Category | Negative |
| DB check | Item eligibility query (to write after query A4) |

**Preconditions**

1. Vehicle 1111BBB NISSAN NAVARA 2019 (VIN VSKVD3C4XKA111192) exists in MAC1 and returns VIS data.
2. A working day is open on the POS.
3. A compatible customer item set inactive, not in the branch, or without a price in the customer price list (prepared in the Portal, then Sync on MAC1).

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1 and confirm the company QA - Company and the branch on the header. |  |
| 2 | Click the Menu icon (top left), then click Workorder under Quick Access. |  |
| 3 | On Vehicles List, Plate Number tab, type 1111BBB with the keypad (use ABC.. for the letters) and click Search. |  |
| 4 | In Search Results click 1111BBB NISSAN NAVARA - 2019. |  |
| 5 | On the Enter mileage panel click Skip, then click Continue. |  |
| 6 | On the Bay screen select Bay - 01 and click Assign Bay. |  |
| 7 | Click the three dots menu next to the WO number (top left). |  |
| 8 | On the Cart Actions tab click Vehicle Advisory. |  |
| 9 | Click Add + on the ineligible item. |  |
| 10 | Review the message and the cart. |  |
| 11 | Run the item eligibility query. | The item stays unavailable for selection or addition, the same as in the normal item list; the cart is unchanged. |

**Screenshots to capture**

| File | Caption on the image |
|---|---|
| TC-VIS-018_ui_ineligible_item.png | TC-VIS-018: Ineligible item: blocked Add or message boxed |
| TC-VIS-018_db_Q_item_state.png | TC-VIS-018: SSMS: item status, branch and price rows |

### TC-VIS-019: Show a message when no compatible products are found

| Field | Value |
|---|---|
| Azure DevOps ID | 2340 |
| Story section | BR-1, UI messages |
| Category | Negative |
| DB check | No DB impact (UI only) |

**Preconditions**

1. A vehicle for which the provider returns no products.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1 and confirm the company QA - Company and the branch on the header. |  |
| 2 | Click the Menu icon (top left), then click Workorder under Quick Access. |  |
| 3 | On Vehicles List, Plate Number tab, type <vehicle with no VIS results> with the keypad (use ABC.. for the letters) and click Search. |  |
| 4 | In Search Results click <vehicle with no VIS results> <its model>. |  |
| 5 | On the Enter mileage panel click Skip, then click Continue. |  |
| 6 | On the Bay screen select Bay - 01 and click Assign Bay. |  |
| 7 | Click the three dots menu next to the WO number (top left). |  |
| 8 | On the Cart Actions tab click Vehicle Advisory. | Message: "No compatible products were found for the selected vehicle". |

**Screenshots to capture**

| File | Caption on the image |
|---|---|
| TC-VIS-019_ui_no_products.png | TC-VIS-019: No compatible products message boxed |

**Note:** Needs Clarification (Q2, vehicle with no results): expected result pending the business answer; executed after the answer.

### TC-VIS-020: Show a message when no compatible items exist in the customer database

| Field | Value |
|---|---|
| Azure DevOps ID | 2341 |
| Story section | BR-05, UI messages |
| Category | Negative |
| DB check | Item match query |

**Preconditions**

1. A vehicle whose VIS items have no matching code in the customer items.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1 and confirm the company QA - Company and the branch on the header. |  |
| 2 | Click the Menu icon (top left), then click Workorder under Quick Access. |  |
| 3 | On Vehicles List, Plate Number tab, type <vehicle with no matching items> with the keypad (use ABC.. for the letters) and click Search. |  |
| 4 | In Search Results click <vehicle with no matching items> <its model>. |  |
| 5 | On the Enter mileage panel click Skip, then click Continue. |  |
| 6 | On the Bay screen select Bay - 01 and click Assign Bay. |  |
| 7 | Click the three dots menu next to the WO number (top left). |  |
| 8 | On the Cart Actions tab click Vehicle Advisory. |  |
| 9 | Run the item match query. | Message: "No compatible products available in your item database match the selected vehicle." No Add + is shown. |

**Screenshots to capture**

| File | Caption on the image |
|---|---|
| TC-VIS-020_ui_no_customer_items.png | TC-VIS-020: Message with no Add + buttons |
| TC-VIS-020_db_Q_match.png | TC-VIS-020: SSMS: no matches |

**Note:** Needs Clarification (Q2): expected result pending the business answer; executed after the answer.

### TC-VIS-021: Do not create or change customer items from VIS results

| Field | Value |
|---|---|
| Azure DevOps ID | 2342 |
| Story section | BR-07 |
| Category | Data integrity |
| DB check | InvItem count query (to write) |

**Preconditions**

1. Vehicle 1111BBB NISSAN NAVARA 2019 (VIN VSKVD3C4XKA111192) exists in MAC1 and returns VIS data.
2. A working day is open on the POS.

| # | Action | Expected result |
|---|---|---|
| 1 | Run the InvItem count query and save the result. |  |
| 2 | Open MAC1 and confirm the company QA - Company and the branch on the header. |  |
| 3 | Click the Menu icon (top left), then click Workorder under Quick Access. |  |
| 4 | On Vehicles List, Plate Number tab, type 1111BBB with the keypad (use ABC.. for the letters) and click Search. |  |
| 5 | In Search Results click 1111BBB NISSAN NAVARA - 2019. |  |
| 6 | On the Enter mileage panel click Skip, then click Continue. |  |
| 7 | On the Bay screen select Bay - 01 and click Assign Bay. |  |
| 8 | Click the three dots menu next to the WO number (top left). |  |
| 9 | On the Cart Actions tab click Vehicle Advisory. |  |
| 10 | Click Add + on Battery 70Ah, then click the back arrow. |  |
| 11 | Run the InvItem count query again. | No item is created and no item data changes (same count and values before and after). |

**Screenshots to capture**

| File | Caption on the image |
|---|---|
| TC-VIS-021_db_Q_items_before.png | TC-VIS-021: SSMS before: item count and matched rows |
| TC-VIS-021_db_Q_items_after.png | TC-VIS-021: SSMS after: same count and values |

### TC-VIS-022: Show the engine oil recommendation with related customer items

| Field | Value |
|---|---|
| Azure DevOps ID | 2343 |
| Story section | BR-1, Objective |
| Category | Positive |
| DB check | No DB impact (UI only) |

**Preconditions**

1. Vehicle 1111BBB NISSAN NAVARA 2019 (VIN VSKVD3C4XKA111192) exists in MAC1 and returns VIS data.
2. A working day is open on the POS.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1 and confirm the company QA - Company and the branch on the header. |  |
| 2 | Click the Menu icon (top left), then click Workorder under Quick Access. |  |
| 3 | On Vehicles List, Plate Number tab, type 1111BBB with the keypad (use ABC.. for the letters) and click Search. |  |
| 4 | In Search Results click 1111BBB NISSAN NAVARA - 2019. |  |
| 5 | On the Enter mileage panel click Skip, then click Continue. |  |
| 6 | On the Bay screen select Bay - 01 and click Assign Bay. |  |
| 7 | Click the three dots menu next to the WO number (top left). |  |
| 8 | On the Cart Actions tab click Vehicle Advisory. |  |
| 9 | Review the Recommended Engine Oil section at the top of the VIS Compatible Items tab. | Recommended Engine Oil shows the oil type, viscosity and quantity (for 1111BBB: Mineral 15W-40, 6 L) and the related customer item (engine oil - f, 8847, 150.00 per Each) with Add +. |

**Screenshots to capture**

| File | Caption on the image |
|---|---|
| TC-VIS-022_ui_oil.png | TC-VIS-022: Recommended Engine Oil: grade, quantity and related item boxed |

**Note:** Needs Clarification (Q2, confirm the expected oil values for this vehicle): expected result pending the business answer; executed after the answer.

### TC-VIS-023: Close VIS without adding items

| Field | Value |
|---|---|
| Azure DevOps ID | 2344 |
| Story section | Lifecycle |
| Category | Alternative / Cancel |
| DB check | WO lines query |

**Preconditions**

1. Vehicle 1111BBB NISSAN NAVARA 2019 (VIN VSKVD3C4XKA111192) exists in MAC1 and returns VIS data.
2. A working day is open on the POS.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1 and confirm the company QA - Company and the branch on the header. |  |
| 2 | Click the Menu icon (top left), then click Workorder under Quick Access. |  |
| 3 | On Vehicles List, Plate Number tab, type 1111BBB with the keypad (use ABC.. for the letters) and click Search. |  |
| 4 | In Search Results click 1111BBB NISSAN NAVARA - 2019. |  |
| 5 | On the Enter mileage panel click Skip, then click Continue. |  |
| 6 | On the Bay screen select Bay - 01 and click Assign Bay. |  |
| 7 | Note the cart lines and Total. |  |
| 8 | Click the three dots menu next to the WO number (top left). |  |
| 9 | On the Cart Actions tab click Vehicle Advisory. |  |
| 10 | Click the back arrow without clicking Add +. |  |
| 11 | Review the cart and run the WO lines query. | The cart lines and the Total are unchanged and no new Work Order line is saved. |

**Screenshots to capture**

| File | Caption on the image |
|---|---|
| TC-VIS-023_ui_close_no_change.png | TC-VIS-023: Cart before and after closing VIS |
| TC-VIS-023_db_Q_wo_lines.png | TC-VIS-023: SSMS: no new Work Order lines |

## 3. Fitment service failure and recovery

### TC-VIS-024: Show an error and Retry when the Fitment Database is unavailable

| Field | Value |
|---|---|
| Azure DevOps ID | 2345 |
| Story section | BR-1, AC-11 |
| Category | Failure |
| DB check | No DB impact (UI only) |

**Preconditions**

1. Vehicle 1111BBB NISSAN NAVARA 2019 (VIN VSKVD3C4XKA111192) exists in MAC1 and returns VIS data.
2. A working day is open on the POS.
3. Fitment service made unavailable (method from Q13).

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1 and confirm the company QA - Company and the branch on the header. |  |
| 2 | Click the Menu icon (top left), then click Workorder under Quick Access. |  |
| 3 | On Vehicles List, Plate Number tab, type 1111BBB with the keypad (use ABC.. for the letters) and click Search. |  |
| 4 | In Search Results click 1111BBB NISSAN NAVARA - 2019. |  |
| 5 | On the Enter mileage panel click Skip, then click Continue. |  |
| 6 | On the Bay screen select Bay - 01 and click Assign Bay. |  |
| 7 | Click the three dots menu next to the WO number (top left). |  |
| 8 | On the Cart Actions tab click Vehicle Advisory. | Message: "The Fitment Database is currently unavailable. Please try again later." A Retry option is available. |

**Screenshots to capture**

| File | Caption on the image |
|---|---|
| TC-VIS-024_ui_service_down.png | TC-VIS-024: Service unavailable message and Retry boxed |

**Note:** Needs Clarification (Q13): expected result pending the business answer; executed after the answer.

### TC-VIS-025: Load the results with Retry after the service is back

| Field | Value |
|---|---|
| Azure DevOps ID | 2346 |
| Story section | AC-11 |
| Category | Recovery |
| DB check | No DB impact (UI only) |

**Preconditions**

1. Vehicle 1111BBB NISSAN NAVARA 2019 (VIN VSKVD3C4XKA111192) exists in MAC1 and returns VIS data.
2. A working day is open on the POS.
3. Fitment service made unavailable (method from Q13).

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1 and confirm the company QA - Company and the branch on the header. |  |
| 2 | Click the Menu icon (top left), then click Workorder under Quick Access. |  |
| 3 | On Vehicles List, Plate Number tab, type 1111BBB with the keypad (use ABC.. for the letters) and click Search. |  |
| 4 | In Search Results click 1111BBB NISSAN NAVARA - 2019. |  |
| 5 | On the Enter mileage panel click Skip, then click Continue. |  |
| 6 | On the Bay screen select Bay - 01 and click Assign Bay. |  |
| 7 | Click the three dots menu next to the WO number (top left). |  |
| 8 | On the Cart Actions tab click Vehicle Advisory. |  |
| 9 | Check that the unavailable message and Retry are shown. |  |
| 10 | Restore the fitment service. |  |
| 11 | Click Retry on the error message. | The request is sent again and the compatible items and the oil recommendation are shown. |

**Screenshots to capture**

| File | Caption on the image |
|---|---|
| TC-VIS-025_ui_retry_ok.png | TC-VIS-025: Results loaded after Retry |

**Note:** Needs Clarification (Q13): expected result pending the business answer; executed after the answer.

### TC-VIS-026: Do not flag items as compatible when the request fails

| Field | Value |
|---|---|
| Azure DevOps ID | 2347 |
| Story section | AC-11, BR-05, BR-06 |
| Category | Failure / Data integrity |
| DB check | No DB impact (UI only) |

**Preconditions**

1. Vehicle 1111BBB NISSAN NAVARA 2019 (VIN VSKVD3C4XKA111192) exists in MAC1 and returns VIS data.
2. A working day is open on the POS.
3. Fitment service unavailable.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1 and confirm the company QA - Company and the branch on the header. |  |
| 2 | Click the Menu icon (top left), then click Workorder under Quick Access. |  |
| 3 | On Vehicles List, Plate Number tab, type 1111BBB with the keypad (use ABC.. for the letters) and click Search. |  |
| 4 | In Search Results click 1111BBB NISSAN NAVARA - 2019. |  |
| 5 | On the Enter mileage panel click Skip, then click Continue. |  |
| 6 | On the Bay screen select Bay - 01 and click Assign Bay. |  |
| 7 | Click Filter Items (right of the item groups). |  |
| 8 | Switch on Compatible with the vehicle. |  |
| 9 | Click Apply. |  |
| 10 | Review the item list. | No item is listed or tagged Compatible. |

**Screenshots to capture**

| File | Caption on the image |
|---|---|
| TC-VIS-026_ui_no_false_flags.png | TC-VIS-026: Item list during the failure, no Compatible tags |

**Note:** Needs Clarification (Q13): expected result pending the business answer; executed after the answer.

### TC-VIS-027: Handle a connection loss during the fitment request

| Field | Value |
|---|---|
| Azure DevOps ID | 2348 |
| Story section | Failure and recovery |
| Category | Failure |
| DB check | No DB impact (UI only) |

**Preconditions**

1. Vehicle 1111BBB NISSAN NAVARA 2019 (VIN VSKVD3C4XKA111192) exists in MAC1 and returns VIS data.
2. A working day is open on the POS.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1 and confirm the company QA - Company and the branch on the header. |  |
| 2 | Click the Menu icon (top left), then click Workorder under Quick Access. |  |
| 3 | On Vehicles List, Plate Number tab, type 1111BBB with the keypad (use ABC.. for the letters) and click Search. |  |
| 4 | In Search Results click 1111BBB NISSAN NAVARA - 2019. |  |
| 5 | On the Enter mileage panel click Skip, then click Continue. |  |
| 6 | On the Bay screen select Bay - 01 and click Assign Bay. |  |
| 7 | Click the three dots menu next to the WO number. |  |
| 8 | Disconnect the network, then click Vehicle Advisory. |  |
| 9 | Review the screen. |  |
| 10 | Reconnect the network and retry. | An error is shown while offline, MAC1 stays usable and nothing is shown as compatible; after reconnecting the results load normally. |

**Screenshots to capture**

| File | Caption on the image |
|---|---|
| TC-VIS-027_ui_conn_loss.png | TC-VIS-027: Error after network loss |
| TC-VIS-027_ui_conn_retry.png | TC-VIS-027: Results after reconnect and retry |

### TC-VIS-028: Click VIS repeatedly

| Field | Value |
|---|---|
| Azure DevOps ID | 2349 |
| Story section | BR-1.2, Lifecycle |
| Category | Negative / Repeat |
| DB check | No DB impact (UI only) |

**Preconditions**

1. Vehicle 1111BBB NISSAN NAVARA 2019 (VIN VSKVD3C4XKA111192) exists in MAC1 and returns VIS data.
2. A working day is open on the POS.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1 and confirm the company QA - Company and the branch on the header. |  |
| 2 | Click the Menu icon (top left), then click Workorder under Quick Access. |  |
| 3 | On Vehicles List, Plate Number tab, type 1111BBB with the keypad (use ABC.. for the letters) and click Search. |  |
| 4 | In Search Results click 1111BBB NISSAN NAVARA - 2019. |  |
| 5 | On the Enter mileage panel click Skip, then click Continue. |  |
| 6 | On the Bay screen select Bay - 01 and click Assign Bay. |  |
| 7 | Click the three dots menu next to the WO number. |  |
| 8 | Click Vehicle Advisory several times quickly. |  |
| 9 | Click the back arrow and review the cart. | Only one Vehicle Advisory screen opens and no line is added to the cart. |

**Screenshots to capture**

| File | Caption on the image |
|---|---|
| TC-VIS-028_ui_repeat_click.png | TC-VIS-028: Single Vehicle Advisory screen after repeated clicks |

## 4. Compatibility filter

### TC-VIS-029: Show the Compatible with the vehicle filter in Work Order item selection

| Field | Value |
|---|---|
| Azure DevOps ID | 2350 |
| Story section | BR-05 |
| Category | Positive / UI |
| DB check | No DB impact (UI only) |

**Preconditions**

1. Vehicle 1111BBB NISSAN NAVARA 2019 (VIN VSKVD3C4XKA111192) exists in MAC1 and returns VIS data.
2. A working day is open on the POS.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1 and confirm the company QA - Company and the branch on the header. |  |
| 2 | Click the Menu icon (top left), then click Workorder under Quick Access. |  |
| 3 | On Vehicles List, Plate Number tab, type 1111BBB with the keypad (use ABC.. for the letters) and click Search. |  |
| 4 | In Search Results click 1111BBB NISSAN NAVARA - 2019. |  |
| 5 | On the Enter mileage panel click Skip, then click Continue. |  |
| 6 | On the Bay screen select Bay - 01 and click Assign Bay. |  |
| 7 | Click Filter Items (right of the item groups). |  |
| 8 | Review the Filter Items panel. | The panel shows the switch Compatible with the vehicle (off by default) together with Price Range, Items with a discount, Sort By, Availability and Item Type, and the Reset and Apply buttons. |

**Screenshots to capture**

| File | Caption on the image |
|---|---|
| TC-VIS-029_ui_filter_present.png | TC-VIS-029: Filter Items panel, Compatible with the vehicle boxed |

### TC-VIS-030: Show only compatible items when the filter is enabled

| Field | Value |
|---|---|
| Azure DevOps ID | 2351 |
| Story section | BR-05, AC-06, Workflow B |
| Category | Positive |
| DB check | Item match query |

**Preconditions**

1. Vehicle 1111BBB NISSAN NAVARA 2019 (VIN VSKVD3C4XKA111192) exists in MAC1 and returns VIS data.
2. A working day is open on the POS.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1 and confirm the company QA - Company and the branch on the header. |  |
| 2 | Click the Menu icon (top left), then click Workorder under Quick Access. |  |
| 3 | On Vehicles List, Plate Number tab, type 1111BBB with the keypad (use ABC.. for the letters) and click Search. |  |
| 4 | In Search Results click 1111BBB NISSAN NAVARA - 2019. |  |
| 5 | On the Enter mileage panel click Skip, then click Continue. |  |
| 6 | On the Bay screen select Bay - 01 and click Assign Bay. |  |
| 7 | Click Filter Items (right of the item groups). |  |
| 8 | Switch on Compatible with the vehicle. |  |
| 9 | Click Apply. |  |
| 10 | Review the item list. |  |
| 11 | Run the item match query. | Only compatible customer items are listed (for 1111BBB: Battery 70Ah, 1520865F0E), each with the Compatible tag; the list equals the matched codes in the database. |

**Screenshots to capture**

| File | Caption on the image |
|---|---|
| TC-VIS-030_ui_filter_on.png | TC-VIS-030: Item list with the filter on, Compatible tag boxed |
| TC-VIS-030_db_Q_match.png | TC-VIS-030: SSMS: matched codes equal the listed items |

### TC-VIS-031: Show the normal list when the filter is disabled

| Field | Value |
|---|---|
| Azure DevOps ID | 2352 |
| Story section | BR-05, AC-07 |
| Category | Positive |
| DB check | No DB impact (UI only) |

**Preconditions**

1. Vehicle 1111BBB NISSAN NAVARA 2019 (VIN VSKVD3C4XKA111192) exists in MAC1 and returns VIS data.
2. A working day is open on the POS.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1 and confirm the company QA - Company and the branch on the header. |  |
| 2 | Click the Menu icon (top left), then click Workorder under Quick Access. |  |
| 3 | On Vehicles List, Plate Number tab, type 1111BBB with the keypad (use ABC.. for the letters) and click Search. |  |
| 4 | In Search Results click 1111BBB NISSAN NAVARA - 2019. |  |
| 5 | On the Enter mileage panel click Skip, then click Continue. |  |
| 6 | On the Bay screen select Bay - 01 and click Assign Bay. |  |
| 7 | Click Filter Items (right of the item groups). |  |
| 8 | Switch on Compatible with the vehicle and select Availability In Stock. |  |
| 9 | Click Apply. |  |
| 10 | Click Filter Items, switch off Compatible with the vehicle and click Apply. |  |
| 11 | Review the item list. | The normal item list is shown with the In Stock filter still applied. |

**Screenshots to capture**

| File | Caption on the image |
|---|---|
| TC-VIS-031_ui_filter_off.png | TC-VIS-031: List after switching off the filter, In Stock still selected |

### TC-VIS-032: Combine Compatible with the vehicle with the other filters

| Field | Value |
|---|---|
| Azure DevOps ID | 2353 |
| Story section | BR-05, AC-14 |
| Category | Alternative |
| DB check | No DB impact (UI only) |

**Preconditions**

1. Vehicle 1111BBB NISSAN NAVARA 2019 (VIN VSKVD3C4XKA111192) exists in MAC1 and returns VIS data.
2. A working day is open on the POS.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1 and confirm the company QA - Company and the branch on the header. |  |
| 2 | Click the Menu icon (top left), then click Workorder under Quick Access. |  |
| 3 | On Vehicles List, Plate Number tab, type 1111BBB with the keypad (use ABC.. for the letters) and click Search. |  |
| 4 | In Search Results click 1111BBB NISSAN NAVARA - 2019. |  |
| 5 | On the Enter mileage panel click Skip, then click Continue. |  |
| 6 | On the Bay screen select Bay - 01 and click Assign Bay. |  |
| 7 | Click Filter Items (right of the item groups). |  |
| 8 | Switch on Compatible with the vehicle. |  |
| 9 | Select Item Type Product, Availability In Stock and a Price Range that includes 97.75. |  |
| 10 | Click Apply and review the list. |  |
| 11 | Type part of the item name in Search by item name, number or barcode. |  |
| 12 | Change the Price Range to exclude 97.75 and click Apply. | All active filters are applied together: the compatible item is listed while it meets every filter and disappears when the price range excludes it. |

**Screenshots to capture**

| File | Caption on the image |
|---|---|
| TC-VIS-032_ui_filter_combo.png | TC-VIS-032: List with the compatibility filter plus other filters, all boxed |
| TC-VIS-032_ui_filter_combo_excluded.png | TC-VIS-032: Empty list after excluding the price |

### TC-VIS-033: Use Compatible with the vehicle on Service, Package and Item screens

| Field | Value |
|---|---|
| Azure DevOps ID | 2354 |
| Story section | BR-05 |
| Category | Alternative |
| DB check | No DB impact (UI only) |

**Preconditions**

1. Vehicle 1111BBB NISSAN NAVARA 2019 (VIN VSKVD3C4XKA111192) exists in MAC1 and returns VIS data.
2. A working day is open on the POS.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1 and confirm the company QA - Company and the branch on the header. |  |
| 2 | Click the Menu icon (top left), then click Workorder under Quick Access. |  |
| 3 | On Vehicles List, Plate Number tab, type 1111BBB with the keypad (use ABC.. for the letters) and click Search. |  |
| 4 | In Search Results click 1111BBB NISSAN NAVARA - 2019. |  |
| 5 | On the Enter mileage panel click Skip, then click Continue. |  |
| 6 | On the Bay screen select Bay - 01 and click Assign Bay. |  |
| 7 | Click Filter Items (right of the item groups). |  |
| 8 | Switch on Compatible with the vehicle, tick Item Type Service and click Apply. |  |
| 9 | Repeat with Service package, Product Package and Product. |  |
| 10 | Repeat inside an item group (for example Services Gr...). | The filter works with every item type and inside the item groups named by the business. |

**Screenshots to capture**

| File | Caption on the image |
|---|---|
| TC-VIS-033_ui_filter_service.png | TC-VIS-033: Filter with Service type |
| TC-VIS-033_ui_filter_package.png | TC-VIS-033: Filter with Service package type |

**Note:** Needs Clarification (Q9): expected result pending the business answer; executed after the answer.

### TC-VIS-034: Hide or disable the filter when no vehicle is selected

| Field | Value |
|---|---|
| Azure DevOps ID | 2355 |
| Story section | BR-05 |
| Category | Negative |
| DB check | No DB impact (UI only) |

**Preconditions**

1. A Work Order can be opened without a vehicle.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, click the Menu icon, then click Workorder. |  |
| 2 | Open a Work Order without selecting a vehicle. |  |
| 3 | Click Filter Items. | Compatible with the vehicle is not available. |

**Screenshots to capture**

| File | Caption on the image |
|---|---|
| TC-VIS-034_ui_filter_no_vehicle.png | TC-VIS-034: Filter Items panel without a vehicle, switch state boxed |

**Note:** Needs Clarification (Q4): expected result pending the business answer; executed after the answer.

### TC-VIS-035: Show a clear indication when the filter finds no customer items

| Field | Value |
|---|---|
| Azure DevOps ID | 2356 |
| Story section | BR-05 |
| Category | Negative |
| DB check | No DB impact (UI only) |

**Preconditions**

1. A vehicle with no matching customer items.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1 and confirm the company QA - Company and the branch on the header. |  |
| 2 | Click the Menu icon (top left), then click Workorder under Quick Access. |  |
| 3 | On Vehicles List, Plate Number tab, type <vehicle with no matching items> with the keypad (use ABC.. for the letters) and click Search. |  |
| 4 | In Search Results click <vehicle with no matching items> <its model>. |  |
| 5 | On the Enter mileage panel click Skip, then click Continue. |  |
| 6 | On the Bay screen select Bay - 01 and click Assign Bay. |  |
| 7 | Click Filter Items (right of the item groups). |  |
| 8 | Switch on Compatible with the vehicle. |  |
| 9 | Click Apply. | A clear indication that no products are available is shown instead of an empty grid. |

**Screenshots to capture**

| File | Caption on the image |
|---|---|
| TC-VIS-035_ui_filter_empty.png | TC-VIS-035: Empty filtered list with its message |

**Note:** Needs Clarification (Q2): expected result pending the business answer; executed after the answer.

## 5. Compatibility indicator

### TC-VIS-036: Show the Compatible tag on compatible item cards

| Field | Value |
|---|---|
| Azure DevOps ID | 2357 |
| Story section | BR-06, AC-08 |
| Category | Positive |
| DB check | No DB impact (UI only) |

**Preconditions**

1. Vehicle 1111BBB NISSAN NAVARA 2019 (VIN VSKVD3C4XKA111192) exists in MAC1 and returns VIS data.
2. A working day is open on the POS.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1 and confirm the company QA - Company and the branch on the header. |  |
| 2 | Click the Menu icon (top left), then click Workorder under Quick Access. |  |
| 3 | On Vehicles List, Plate Number tab, type 1111BBB with the keypad (use ABC.. for the letters) and click Search. |  |
| 4 | In Search Results click 1111BBB NISSAN NAVARA - 2019. |  |
| 5 | On the Enter mileage panel click Skip, then click Continue. |  |
| 6 | On the Bay screen select Bay - 01 and click Assign Bay. |  |
| 7 | Click Filter Items (right of the item groups). |  |
| 8 | Switch on Compatible with the vehicle. |  |
| 9 | Click Apply. |  |
| 10 | Review the card of Battery 70Ah. |  |
| 11 | Click Filter Items, click Reset and find Battery 70Ah in the full list. | Battery 70Ah shows the Compatible tag in the filtered list and in the full list. |

**Screenshots to capture**

| File | Caption on the image |
|---|---|
| TC-VIS-036_ui_indicator.png | TC-VIS-036: Battery 70Ah card with the Compatible tag boxed |
| TC-VIS-036_ui_indicator_full.png | TC-VIS-036: Same card in the full list |

### TC-VIS-037: Show the same compatibility in VIS results and the item list

| Field | Value |
|---|---|
| Azure DevOps ID | 2358 |
| Story section | BR-06 |
| Category | Integration / UI |
| DB check | No DB impact (UI only) |

**Preconditions**

1. Vehicle 1111BBB NISSAN NAVARA 2019 (VIN VSKVD3C4XKA111192) exists in MAC1 and returns VIS data.
2. A working day is open on the POS.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1 and confirm the company QA - Company and the branch on the header. |  |
| 2 | Click the Menu icon (top left), then click Workorder under Quick Access. |  |
| 3 | On Vehicles List, Plate Number tab, type 1111BBB with the keypad (use ABC.. for the letters) and click Search. |  |
| 4 | In Search Results click 1111BBB NISSAN NAVARA - 2019. |  |
| 5 | On the Enter mileage panel click Skip, then click Continue. |  |
| 6 | On the Bay screen select Bay - 01 and click Assign Bay. |  |
| 7 | Click the three dots menu next to the WO number (top left). |  |
| 8 | On the Cart Actions tab click Vehicle Advisory. |  |
| 9 | Note the compatible items. |  |
| 10 | Click the back arrow. |  |
| 11 | Click Filter Items (right of the item groups). |  |
| 12 | Switch on Compatible with the vehicle. |  |
| 13 | Click Apply. |  |
| 14 | Compare the list with the noted items. | The items in the compatible list of VIS and the items tagged Compatible in the item list are the same. |

**Screenshots to capture**

| File | Caption on the image |
|---|---|
| TC-VIS-037_ui_indicator_vis.png | TC-VIS-037: Compatible items in VIS |
| TC-VIS-037_ui_indicator_list.png | TC-VIS-037: Same items tagged Compatible in the item list |

### TC-VIS-038: Do not show the tag on items without confirmed compatibility

| Field | Value |
|---|---|
| Azure DevOps ID | 2359 |
| Story section | BR-06 |
| Category | Negative |
| DB check | No DB impact (UI only) |

**Preconditions**

1. Vehicle 1111BBB NISSAN NAVARA 2019 (VIN VSKVD3C4XKA111192) exists in MAC1 and returns VIS data.
2. A working day is open on the POS.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1 and confirm the company QA - Company and the branch on the header. |  |
| 2 | Click the Menu icon (top left), then click Workorder under Quick Access. |  |
| 3 | On Vehicles List, Plate Number tab, type 1111BBB with the keypad (use ABC.. for the letters) and click Search. |  |
| 4 | In Search Results click 1111BBB NISSAN NAVARA - 2019. |  |
| 5 | On the Enter mileage panel click Skip, then click Continue. |  |
| 6 | On the Bay screen select Bay - 01 and click Assign Bay. |  |
| 7 | Review cards of items not returned by VIS (for example Car Wash, Tire - Item). | No Compatible tag is shown on these cards. |

**Screenshots to capture**

| File | Caption on the image |
|---|---|
| TC-VIS-038_ui_no_indicator.png | TC-VIS-038: Non-compatible cards without the tag |

## 6. Vehicle change

### TC-VIS-039: Refresh results and tags when the vehicle changes

| Field | Value |
|---|---|
| Azure DevOps ID | 2360 |
| Story section | BR-01, BR-06, AC-10 |
| Category | State |
| DB check | No DB impact (UI only) |

**Preconditions**

1. Vehicle 1111BBB NISSAN NAVARA 2019 (VIN VSKVD3C4XKA111192) exists in MAC1 and returns VIS data.
2. A working day is open on the POS.
3. Vehicle 5281DRB KIA SPORTAGE 2023 exists; the vehicle can be changed on the Work Order (vehicle not tracked).

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1 and confirm the company QA - Company and the branch on the header. |  |
| 2 | Click the Menu icon (top left), then click Workorder under Quick Access. |  |
| 3 | On Vehicles List, Plate Number tab, type 1111BBB with the keypad (use ABC.. for the letters) and click Search. |  |
| 4 | In Search Results click 1111BBB NISSAN NAVARA - 2019. |  |
| 5 | On the Enter mileage panel click Skip, then click Continue. |  |
| 6 | On the Bay screen select Bay - 01 and click Assign Bay. |  |
| 7 | Click the three dots menu next to the WO number (top left). |  |
| 8 | On the Cart Actions tab click Vehicle Advisory. |  |
| 9 | Note the results, then click the back arrow. |  |
| 10 | Click the edit (pencil) icon next to the vehicle and change it to 5281DRB. |  |
| 11 | Open Vehicle Advisory again. |  |
| 12 | Click the back arrow, then apply Compatible with the vehicle. | Results and Compatible tags of 1111BBB are cleared; the new results and tags belong to 5281DRB. |

**Screenshots to capture**

| File | Caption on the image |
|---|---|
| TC-VIS-039_ui_vehicle_a.png | TC-VIS-039: Results for 1111BBB |
| TC-VIS-039_ui_vehicle_b.png | TC-VIS-039: Results for 5281DRB after the change |

**Note:** Needs Clarification (Q4, when the vehicle can be changed): expected result pending the business answer; executed after the answer.

### TC-VIS-040: Refresh compatibility when the vehicle changes on Quick Sales

| Field | Value |
|---|---|
| Azure DevOps ID | 2361 |
| Story section | BR-05 |
| Category | Integration |
| DB check | No DB impact (UI only) |

**Preconditions**

1. Quick Sales allows a vehicle (1111BBB, then 5281DRB).

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1, click the Menu icon and open Quick Sales. |  |
| 2 | Select vehicle 1111BBB. |  |
| 3 | Click Filter Items, switch on Compatible with the vehicle and click Apply. |  |
| 4 | Change the vehicle to 5281DRB. |  |
| 5 | Review the item list. | The compatible list refreshes for 5281DRB. |

**Screenshots to capture**

| File | Caption on the image |
|---|---|
| TC-VIS-040_ui_qs_before.png | TC-VIS-040: Quick Sales list for 1111BBB |
| TC-VIS-040_ui_qs_after.png | TC-VIS-040: Quick Sales list after the change |

**Note:** Needs Clarification (Q9): expected result pending the business answer; executed after the answer.

## 7. Vehicle History

### TC-VIS-041: Show the last visits of the vehicle in Vehicle History

| Field | Value |
|---|---|
| Azure DevOps ID | 2362 |
| Story section | BR-2 |
| Category | Positive / Integration |
| DB check | Query B2 |

**Preconditions**

1. Vehicle 1111BBB NISSAN NAVARA 2019 (VIN VSKVD3C4XKA111192) exists in MAC1 and returns VIS data.
2. A working day is open on the POS.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1 and confirm the company QA - Company and the branch on the header. |  |
| 2 | Click the Menu icon (top left), then click Workorder under Quick Access. |  |
| 3 | On Vehicles List, Plate Number tab, type 1111BBB with the keypad (use ABC.. for the letters) and click Search. |  |
| 4 | In Search Results click 1111BBB NISSAN NAVARA - 2019. |  |
| 5 | On the Enter mileage panel click Skip, then click Continue. |  |
| 6 | On the Bay screen select Bay - 01 and click Assign Bay. |  |
| 7 | Click the three dots menu next to the WO number (top left). |  |
| 8 | On the Cart Actions tab click Vehicle Advisory. |  |
| 9 | Click the Vehicle History tab. |  |
| 10 | Click each visit in the left list. |  |
| 11 | Run query B2 for 1111BBB. | The left list shows each visit with date and WO number, newest first. The selected visit shows Last visit date, Mileage, WO total value and User ID, and a table with Kind, Item Number, Item Name, Qty and Total. The visits and values match the database. |

**Screenshots to capture**

| File | Caption on the image |
|---|---|
| TC-VIS-041_ui_history.png | TC-VIS-041: Vehicle History: visit list and Last completed visit boxed |
| TC-VIS-041_db_Q_B2.png | TC-VIS-041: SSMS: Work Orders of 1111BBB, same row boxed |

**Note:** Needs Clarification (Q5, number of visits and which statuses count): expected result pending the business answer; executed after the answer.

### TC-VIS-042: Show Vehicle History for a vehicle with no previous visits

| Field | Value |
|---|---|
| Azure DevOps ID | 2363 |
| Story section | BR-2 |
| Category | Boundary |
| DB check | Query B2 |

**Preconditions**

1. A vehicle with no earlier Work Orders (new QA vehicle).

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1 and confirm the company QA - Company and the branch on the header. |  |
| 2 | Click the Menu icon (top left), then click Workorder under Quick Access. |  |
| 3 | On Vehicles List, Plate Number tab, type <new vehicle> with the keypad (use ABC.. for the letters) and click Search. |  |
| 4 | In Search Results click <new vehicle> <its model>. |  |
| 5 | On the Enter mileage panel click Skip, then click Continue. |  |
| 6 | On the Bay screen select Bay - 01 and click Assign Bay. |  |
| 7 | Click the three dots menu next to the WO number (top left). |  |
| 8 | On the Cart Actions tab click Vehicle Advisory. |  |
| 9 | Click the Vehicle History tab. |  |
| 10 | Run query B2 for the vehicle. | An empty history is shown without errors. |

**Screenshots to capture**

| File | Caption on the image |
|---|---|
| TC-VIS-042_ui_history_empty.png | TC-VIS-042: Empty Vehicle History tab |
| TC-VIS-042_db_Q_B2.png | TC-VIS-042: SSMS: no earlier Work Orders |

## 8. Maintenance

### TC-VIS-043: List services performed on the vehicle in Maintenance

| Field | Value |
|---|---|
| Azure DevOps ID | 2364 |
| Story section | BR-2 Maintenance |
| Category | Positive |
| DB check | Maintenance query (to write after query A1, A4) |

**Preconditions**

1. Vehicle 1111BBB NISSAN NAVARA 2019 (VIN VSKVD3C4XKA111192) exists in MAC1 and returns VIS data.
2. A working day is open on the POS.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1 and confirm the company QA - Company and the branch on the header. |  |
| 2 | Click the Menu icon (top left), then click Workorder under Quick Access. |  |
| 3 | On Vehicles List, Plate Number tab, type 1111BBB with the keypad (use ABC.. for the letters) and click Search. |  |
| 4 | In Search Results click 1111BBB NISSAN NAVARA - 2019. |  |
| 5 | On the Enter mileage panel click Skip, then click Continue. |  |
| 6 | On the Bay screen select Bay - 01 and click Assign Bay. |  |
| 7 | Click the three dots menu next to the WO number (top left). |  |
| 8 | On the Cart Actions tab click Vehicle Advisory. |  |
| 9 | Click the Maintenance tab. |  |
| 10 | Run the maintenance query. | Current mileage is shown on top. Each service row shows Service name, Service number, Last date, Next date, Next mileage and Status, matching the service setup and history in the database. |

**Screenshots to capture**

| File | Caption on the image |
|---|---|
| TC-VIS-043_ui_maint.png | TC-VIS-043: Maintenance tab: Current mileage and columns boxed |
| TC-VIS-043_db_Q_maint.png | TC-VIS-043: SSMS: service lines and intervals of the vehicle |

**Note:** Needs Clarification (Q6, source of Next date and Next mileage): expected result pending the business answer; executed after the answer.

### TC-VIS-044: Show Overdue in red when the due date or mileage is exceeded

| Field | Value |
|---|---|
| Azure DevOps ID | 2365 |
| Story section | BR-2 Maintenance |
| Category | Positive / State |
| DB check | Maintenance query |

**Preconditions**

1. Vehicle 1111BBB NISSAN NAVARA 2019 (VIN VSKVD3C4XKA111192) exists in MAC1 and returns VIS data.
2. A working day is open on the POS.
3. A service on 1111BBB whose next date or next mileage has passed.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1 and confirm the company QA - Company and the branch on the header. |  |
| 2 | Click the Menu icon (top left), then click Workorder under Quick Access. |  |
| 3 | On Vehicles List, Plate Number tab, type 1111BBB with the keypad (use ABC.. for the letters) and click Search. |  |
| 4 | In Search Results click 1111BBB NISSAN NAVARA - 2019. |  |
| 5 | On the Enter mileage panel click Skip, then click Continue. |  |
| 6 | On the Bay screen select Bay - 01 and click Assign Bay. |  |
| 7 | Click the three dots menu next to the WO number (top left). |  |
| 8 | On the Cart Actions tab click Vehicle Advisory. |  |
| 9 | Click the Maintenance tab. |  |
| 10 | Review the status of that service. | Status Overdue in red. |

**Screenshots to capture**

| File | Caption on the image |
|---|---|
| TC-VIS-044_ui_overdue.png | TC-VIS-044: Overdue row in red, boxed |

**Note:** Needs Clarification (Q6): expected result pending the business answer; executed after the answer.

### TC-VIS-045: Show Up to Date in black when the service is not due

| Field | Value |
|---|---|
| Azure DevOps ID | 2366 |
| Story section | BR-2 Maintenance |
| Category | Positive / State |
| DB check | Maintenance query |

**Preconditions**

1. Vehicle 1111BBB NISSAN NAVARA 2019 (VIN VSKVD3C4XKA111192) exists in MAC1 and returns VIS data.
2. A working day is open on the POS.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1 and confirm the company QA - Company and the branch on the header. |  |
| 2 | Click the Menu icon (top left), then click Workorder under Quick Access. |  |
| 3 | On Vehicles List, Plate Number tab, type 1111BBB with the keypad (use ABC.. for the letters) and click Search. |  |
| 4 | In Search Results click 1111BBB NISSAN NAVARA - 2019. |  |
| 5 | On the Enter mileage panel click Skip, then click Continue. |  |
| 6 | On the Bay screen select Bay - 01 and click Assign Bay. |  |
| 7 | Click the three dots menu next to the WO number (top left). |  |
| 8 | On the Cart Actions tab click Vehicle Advisory. |  |
| 9 | Click the Maintenance tab. |  |
| 10 | Review RService (TO_12000002). | Status Up to Date in black. |

**Screenshots to capture**

| File | Caption on the image |
|---|---|
| TC-VIS-045_ui_uptodate.png | TC-VIS-045: Up to Date row in black, boxed |

**Note:** Needs Clarification (Q6): expected result pending the business answer; executed after the answer.

### TC-VIS-046: Show Added to Current WO in green for services in this Work Order

| Field | Value |
|---|---|
| Azure DevOps ID | 2367 |
| Story section | BR-2 Maintenance |
| Category | Positive / Integration |
| DB check | No DB impact (UI only) |

**Preconditions**

1. Vehicle 1111BBB NISSAN NAVARA 2019 (VIN VSKVD3C4XKA111192) exists in MAC1 and returns VIS data.
2. A working day is open on the POS.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1 and confirm the company QA - Company and the branch on the header. |  |
| 2 | Click the Menu icon (top left), then click Workorder under Quick Access. |  |
| 3 | On Vehicles List, Plate Number tab, type 1111BBB with the keypad (use ABC.. for the letters) and click Search. |  |
| 4 | In Search Results click 1111BBB NISSAN NAVARA - 2019. |  |
| 5 | On the Enter mileage panel click Skip, then click Continue. |  |
| 6 | On the Bay screen select Bay - 01 and click Assign Bay. |  |
| 7 | Add the service RService to the cart from the item list. |  |
| 8 | Click the three dots menu next to the WO number (top left). |  |
| 9 | On the Cart Actions tab click Vehicle Advisory. |  |
| 10 | Click the Maintenance tab. | RService shows the status Added to Current WO in green. |

**Screenshots to capture**

| File | Caption on the image |
|---|---|
| TC-VIS-046_ui_added_green.png | TC-VIS-046: Service in the cart and green status in Maintenance |

### TC-VIS-047: Give priority to Overdue when date and mileage disagree

| Field | Value |
|---|---|
| Azure DevOps ID | 2368 |
| Story section | BR-2 Maintenance |
| Category | Boundary |
| DB check | Maintenance query |

**Preconditions**

1. Vehicle 1111BBB NISSAN NAVARA 2019 (VIN VSKVD3C4XKA111192) exists in MAC1 and returns VIS data.
2. A working day is open on the POS.
3. A service overdue by mileage but not by date, and another overdue by date but not by mileage.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1 and confirm the company QA - Company and the branch on the header. |  |
| 2 | Click the Menu icon (top left), then click Workorder under Quick Access. |  |
| 3 | On Vehicles List, Plate Number tab, type 1111BBB with the keypad (use ABC.. for the letters) and click Search. |  |
| 4 | In Search Results click 1111BBB NISSAN NAVARA - 2019. |  |
| 5 | On the Enter mileage panel click Skip, then click Continue. |  |
| 6 | On the Bay screen select Bay - 01 and click Assign Bay. |  |
| 7 | Click the three dots menu next to the WO number (top left). |  |
| 8 | On the Cart Actions tab click Vehicle Advisory. |  |
| 9 | Click the Maintenance tab. |  |
| 10 | Review both services. | Status Overdue for both services. |

**Screenshots to capture**

| File | Caption on the image |
|---|---|
| TC-VIS-047_ui_overdue_priority.png | TC-VIS-047: Rows with one limit exceeded, Overdue boxed |

**Note:** Needs Clarification (Q6): expected result pending the business answer; executed after the answer.

### TC-VIS-048: Show Maintenance for a service with no interval configured

| Field | Value |
|---|---|
| Azure DevOps ID | 2369 |
| Story section | BR-2 Maintenance |
| Category | Boundary |
| DB check | No DB impact (UI only) |

**Preconditions**

1. Vehicle 1111BBB NISSAN NAVARA 2019 (VIN VSKVD3C4XKA111192) exists in MAC1 and returns VIS data.
2. A working day is open on the POS.
3. A service on the vehicle without next reminder period or mileage.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1 and confirm the company QA - Company and the branch on the header. |  |
| 2 | Click the Menu icon (top left), then click Workorder under Quick Access. |  |
| 3 | On Vehicles List, Plate Number tab, type 1111BBB with the keypad (use ABC.. for the letters) and click Search. |  |
| 4 | In Search Results click 1111BBB NISSAN NAVARA - 2019. |  |
| 5 | On the Enter mileage panel click Skip, then click Continue. |  |
| 6 | On the Bay screen select Bay - 01 and click Assign Bay. |  |
| 7 | Click the three dots menu next to the WO number (top left). |  |
| 8 | On the Cart Actions tab click Vehicle Advisory. |  |
| 9 | Click the Maintenance tab. |  |
| 10 | Review that service row. | Next date, Next mileage and Status follow the business answer (no invalid date is shown). |

**Screenshots to capture**

| File | Caption on the image |
|---|---|
| TC-VIS-048_ui_no_interval.png | TC-VIS-048: Service without interval in Maintenance |

**Note:** Needs Clarification (Q6; on 1.2.532 Car Wash shows Next date 28 Apr 2273, to investigate): expected result pending the business answer; executed after the answer.

## 9. End to end and data integrity

### TC-VIS-049: Save and pay a Work Order with an item added from VIS

| Field | Value |
|---|---|
| Azure DevOps ID | 2370 |
| Story section | Workflow A, BR-07 |
| Category | Integration |
| DB check | Stock chain queries (to write, as in US-214) |

**Preconditions**

1. Vehicle 1111BBB NISSAN NAVARA 2019 (VIN VSKVD3C4XKA111192) exists in MAC1 and returns VIS data.
2. A working day is open on the POS.

| # | Action | Expected result |
|---|---|---|
| 1 | Capture the POS Dashboard Executive Summary and the Inventory quantity of Battery 70Ah. |  |
| 2 | Open MAC1 and confirm the company QA - Company and the branch on the header. |  |
| 3 | Click the Menu icon (top left), then click Workorder under Quick Access. |  |
| 4 | On Vehicles List, Plate Number tab, type 1111BBB with the keypad (use ABC.. for the letters) and click Search. |  |
| 5 | In Search Results click 1111BBB NISSAN NAVARA - 2019. |  |
| 6 | On the Enter mileage panel click Skip, then click Continue. |  |
| 7 | On the Bay screen select Bay - 01 and click Assign Bay. |  |
| 8 | Click the three dots menu next to the WO number (top left). |  |
| 9 | On the Cart Actions tab click Vehicle Advisory. |  |
| 10 | Click Add + on Battery 70Ah and click the back arrow. |  |
| 11 | Click Payment, select Cash and confirm. |  |
| 12 | Run the stock chain queries and capture the Executive Summary and Inventory again. | Totals, price and VAT equal adding the same item from the item list. Stock out, store transaction and invoice link exist as for any Work Order item; Inventory and Executive Summary change by the item cost and sale. |

**Screenshots to capture**

| File | Caption on the image |
|---|---|
| TC-VIS-049_ui_wo_paid.png | TC-VIS-049: Paid Work Order with the VIS item boxed |
| TC-VIS-049_db_Q_stock_chain.png | TC-VIS-049: SSMS: stock out, store transaction and invoice link rows |

### TC-VIS-050: Show the completed Work Order in Vehicle History on the next visit

| Field | Value |
|---|---|
| Azure DevOps ID | 2371 |
| Story section | BR-2 |
| Category | Integration |
| DB check | Query B2 |

**Preconditions**

1. TC-VIS-049 completed.

| # | Action | Expected result |
|---|---|---|
| 1 | Open MAC1 and confirm the company QA - Company and the branch on the header. |  |
| 2 | Click the Menu icon (top left), then click Workorder under Quick Access. |  |
| 3 | On Vehicles List, Plate Number tab, type 1111BBB with the keypad (use ABC.. for the letters) and click Search. |  |
| 4 | In Search Results click 1111BBB NISSAN NAVARA - 2019. |  |
| 5 | On the Enter mileage panel click Skip, then click Continue. |  |
| 6 | On the Bay screen select Bay - 01 and click Assign Bay. |  |
| 7 | Click the three dots menu next to the WO number (top left). |  |
| 8 | On the Cart Actions tab click Vehicle Advisory. |  |
| 9 | Click the Vehicle History tab. |  |
| 10 | Run query B2. | The Work Order paid in TC-VIS-049 is the newest visit with its date, total and items. |

**Screenshots to capture**

| File | Caption on the image |
|---|---|
| TC-VIS-050_ui_history_new.png | TC-VIS-050: Vehicle History with the new visit on top |
| TC-VIS-050_db_Q_B2.png | TC-VIS-050: SSMS: the same Work Order |

### TC-VIS-051: Record the VIS usage event

| Field | Value |
|---|---|
| Azure DevOps ID | 2372 |
| Story section | BR-1.2, AC-12 |
| Category | Integration |
| DB check | Usage query (after query A1) |

**Preconditions**

1. Vehicle 1111BBB NISSAN NAVARA 2019 (VIN VSKVD3C4XKA111192) exists in MAC1 and returns VIS data.
2. A working day is open on the POS.

| # | Action | Expected result |
|---|---|---|
| 1 | Run the usage query and save the result. |  |
| 2 | Open MAC1 and confirm the company QA - Company and the branch on the header. |  |
| 3 | Click the Menu icon (top left), then click Workorder under Quick Access. |  |
| 4 | On Vehicles List, Plate Number tab, type 1111BBB with the keypad (use ABC.. for the letters) and click Search. |  |
| 5 | In Search Results click 1111BBB NISSAN NAVARA - 2019. |  |
| 6 | On the Enter mileage panel click Skip, then click Continue. |  |
| 7 | On the Bay screen select Bay - 01 and click Assign Bay. |  |
| 8 | Click the three dots menu next to the WO number (top left). |  |
| 9 | On the Cart Actions tab click Vehicle Advisory. |  |
| 10 | Run the usage query again. | One usage record is created with the fields in BR-1.2. |

**Screenshots to capture**

| File | Caption on the image |
|---|---|
| TC-VIS-051_db_Q_usage.png | TC-VIS-051: SSMS: usage record row |

**Note:** Needs Clarification (Q1, usage counter in scope or not): expected result pending the business answer; executed after the answer.

## Case index

| ID | DevOps | Title | Category | Status |
|---|---|---|---|---|
| TC-VIS-001 | 2322 | Show the Vehicle Advisory (VIS) icon on the Work Order | Positive / UI | Ready |
| TC-VIS-002 | 2323 | Open the Vehicle Advisory screen with its sections | Positive / UI | Needs Clarification |
| TC-VIS-003 | 2324 | Open VIS directly for a vehicle that has full details | Positive | Ready |
| TC-VIS-004 | 2325 | Block VIS when no vehicle is on the Work Order | Negative | Needs Clarification |
| TC-VIS-005 | 2326 | Show a message when the vehicle details are incomplete | Negative | Needs Clarification |
| TC-VIS-006 | 2327 | Retrieve Make, Model and Year from a valid VIN | Positive | Needs Clarification |
| TC-VIS-007 | 2328 | Reject an invalid VIN | Negative | Needs Clarification |
| TC-VIS-008 | 2329 | Require the VIN when it is left empty | Negative / Boundary | Needs Clarification |
| TC-VIS-009 | 2330 | Save the vehicle details retrieved by the VIN | Integration / Data integrity | Needs Clarification |
| TC-VIS-010 | 2331 | Use VIS with no license check | Positive | Needs Clarification |
| TC-VIS-011 | 2332 | Retrieve compatible items with Item Code, Kind and OEM tag | Positive | Needs Clarification |
| TC-VIS-012 | 2333 | Show the Add button only beside matching customer items | Positive | Ready |
| TC-VIS-013 | 2334 | Show external items as references that cannot be added | Negative | Needs Clarification |
| TC-VIS-014 | 2335 | Add a compatible customer item to the Work Order | Positive / Integration | Ready |
| TC-VIS-015 | 2336 | Add the same compatible item twice | Negative / Duplicate | Ready |
| TC-VIS-016 | 2337 | Match VIS items by Item Code, not by description | Negative | Ready |
| TC-VIS-017 | 2338 | Match Item Code with case, space and dash differences | Boundary | Needs Clarification |
| TC-VIS-018 | 2339 | Block adding a compatible item that breaks Work Order rules | Negative | Ready |
| TC-VIS-019 | 2340 | Show a message when no compatible products are found | Negative | Needs Clarification |
| TC-VIS-020 | 2341 | Show a message when no compatible items exist in the customer database | Negative | Needs Clarification |
| TC-VIS-021 | 2342 | Do not create or change customer items from VIS results | Data integrity | Ready |
| TC-VIS-022 | 2343 | Show the engine oil recommendation with related customer items | Positive | Needs Clarification |
| TC-VIS-023 | 2344 | Close VIS without adding items | Alternative / Cancel | Ready |
| TC-VIS-024 | 2345 | Show an error and Retry when the Fitment Database is unavailable | Failure | Needs Clarification |
| TC-VIS-025 | 2346 | Load the results with Retry after the service is back | Recovery | Needs Clarification |
| TC-VIS-026 | 2347 | Do not flag items as compatible when the request fails | Failure / Data integrity | Needs Clarification |
| TC-VIS-027 | 2348 | Handle a connection loss during the fitment request | Failure | Ready |
| TC-VIS-028 | 2349 | Click VIS repeatedly | Negative / Repeat | Ready |
| TC-VIS-029 | 2350 | Show the Compatible with the vehicle filter in Work Order item selection | Positive / UI | Ready |
| TC-VIS-030 | 2351 | Show only compatible items when the filter is enabled | Positive | Ready |
| TC-VIS-031 | 2352 | Show the normal list when the filter is disabled | Positive | Ready |
| TC-VIS-032 | 2353 | Combine Compatible with the vehicle with the other filters | Alternative | Ready |
| TC-VIS-033 | 2354 | Use Compatible with the vehicle on Service, Package and Item screens | Alternative | Needs Clarification |
| TC-VIS-034 | 2355 | Hide or disable the filter when no vehicle is selected | Negative | Needs Clarification |
| TC-VIS-035 | 2356 | Show a clear indication when the filter finds no customer items | Negative | Needs Clarification |
| TC-VIS-036 | 2357 | Show the Compatible tag on compatible item cards | Positive | Ready |
| TC-VIS-037 | 2358 | Show the same compatibility in VIS results and the item list | Integration / UI | Ready |
| TC-VIS-038 | 2359 | Do not show the tag on items without confirmed compatibility | Negative | Ready |
| TC-VIS-039 | 2360 | Refresh results and tags when the vehicle changes | State | Needs Clarification |
| TC-VIS-040 | 2361 | Refresh compatibility when the vehicle changes on Quick Sales | Integration | Needs Clarification |
| TC-VIS-041 | 2362 | Show the last visits of the vehicle in Vehicle History | Positive / Integration | Needs Clarification |
| TC-VIS-042 | 2363 | Show Vehicle History for a vehicle with no previous visits | Boundary | Ready |
| TC-VIS-043 | 2364 | List services performed on the vehicle in Maintenance | Positive | Needs Clarification |
| TC-VIS-044 | 2365 | Show Overdue in red when the due date or mileage is exceeded | Positive / State | Needs Clarification |
| TC-VIS-045 | 2366 | Show Up to Date in black when the service is not due | Positive / State | Needs Clarification |
| TC-VIS-046 | 2367 | Show Added to Current WO in green for services in this Work Order | Positive / Integration | Ready |
| TC-VIS-047 | 2368 | Give priority to Overdue when date and mileage disagree | Boundary | Needs Clarification |
| TC-VIS-048 | 2369 | Show Maintenance for a service with no interval configured | Boundary | Needs Clarification |
| TC-VIS-049 | 2370 | Save and pay a Work Order with an item added from VIS | Integration | Ready |
| TC-VIS-050 | 2371 | Show the completed Work Order in Vehicle History on the next visit | Integration | Ready |
| TC-VIS-051 | 2372 | Record the VIS usage event | Integration | Needs Clarification |
