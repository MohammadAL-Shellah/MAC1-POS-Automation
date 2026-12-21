# Phase 4: autonomous run ("start run regression")

Requested by the QA engineer on 2026-12-21. The tool must work on any station without settings prepared by
hand: it finds where it is, which data to use, and walks the steps itself, the way Claude does when told
"start run regression". Nothing found is saved; every run discovers it again.

## Decisions of the user (2026-12-21)

| Question | Decision |
|---|---|
| Vehicle for the work orders | The tool creates its own customer and vehicle in MAC1 and uses them |
| Execution mode | Chosen by the tool: mode A when the QA database is reachable, otherwise mode B, with the reason logged |
| Saving discovered data | Never: discovered again in every run |
| Hung MAC1 | Closed and reopened by Claude, not by the tool |

## Where the facts come from

| Fact | Source |
|---|---|
| MAC1 program, version, build | Program search, then System and Devices, About (already done) |
| Environment (QA) | MAC1 preference MasterEnvironment; the run stops when it is not the team environment |
| Company, branch | MAC1 header; matched in MAC1's local data |
| Branch ID, stores, bays, users, payment methods | MAC1's local company data on the PC (read only, `lib/Mac1Local.ps1`) |
| Service, product, return item | Team items when the branch sells them (and has the product in stock); otherwise items chosen from the local data |
| Vehicle and customer | Phase 4.2: created by the tool, found again by a plate derived from the PC and branch |
| Passwords | Never read: the MAC1 password and the SQL password stay with the tester |

## Phases

| Phase | Content | Needs live MAC1 | State |
|---|---|---|---|
| 4.1 | Environment guard; branch, stores, bay, user from MAC1 every run (in memory); test data chosen per branch; fixed case values checked only with the prepared items | No | Done 2026-12-21 |
| 4.2 | Own customer and vehicle: learned live on 1.2.605 (Demo Company, 2026-12-21), `auto/OwnData.ps1`: customer 'RR Auto <PC>', vehicle plate from the PC and company (M-ALSHELLAH, Demo Company: 4535RRT), VIN required; the Enter mileage panel before a work order is filled; VIS vehicle still the team one | Yes | Done, except the VIS vehicle |
| 4.3 | One command: "Start regression" on the home page (`/api/regression/plan` finds build from MAC1 preferences, environment, company from the last written local data, tester, mode A or B with the reason); the page makes a Full run and starts every automatic case | Yes, one run started from the page | Built 2026-12-21, waiting for its first run |
| 4.4 | Payment cases follow the methods enabled for the branch: a method the branch lacks ends Not run with the reason | No | Waiting |

## Limits that stay

1. The tool never saves a bug on Azure DevOps; failures become bug drafts.
2. The tool never touches a work order of another person, and never closes MAC1.
3. Mode B makes no connection to the QA database server. Reading MAC1's own local file on the PC is not a
   database connection; it is reported in the run log.
4. Expected values that belong to prepared data are checked only when that data is used; otherwise the rules
   of the case (sums, VAT) are checked and the reason is written in the result.

## Learned on MAC1 1.2.605 (2026-12-21)

| Screen | What MAC1 does |
|---|---|
| Menu | A Customers & Vehicles section with Customers and Add New Vehicle |
| New Customer | Only Customer Name is required; Create Customer |
| Add a new vehicle | Plate search first, then Add a new vehicle; the VIN is required (17 characters), with no message when it is empty; make, model and engine lists open on the right side |
| After the vehicle is created | MAC1 shows the Vehicles List with an Enter mileage panel |
| Work order of a vehicle | The Enter mileage panel comes first (Current mileage, Save Mileage, Cancel; Skip when there is a reading); a deleted work order does not keep the mileage |
| Leaving an empty work order | "You are leaving this WO, do you want to save it?" Delete it or Save as Draft |
| Demo Branch | The work order opens without the bay screen, and the WO number stays empty (WO No. #) until it is saved |
