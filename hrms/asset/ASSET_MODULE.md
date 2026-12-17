# Asset Module — How It Works

Covers the Asset menu of CW-HRMS: items, quantity-based stock, assignment with employee
acceptance, returns, service, New / Replace requests, gate pass and reports.

- **Frontend (this repo):** `hrms/asset/*.aspx` (WebForms + jQuery, calls the API with the user's JWT)
- **Backend (CW-HRMS-API):** `Controllers/Asset`, `Implementation/Asset`, `Entities/Asset`, `DTO/Asset`
- **Database:** 8 tables in `dbo` (see [Tables](#tables))

---

## 1. Stock — the core rule

An asset entry (`Assets` row) holds a **quantity** of one item (e.g. 10 chairs). Every piece is in
exactly one place, and `AvailableQty` is what can still be given out:

```
            assign (admin)          accept (employee, Asset Receive)
  [In store] ───────────────▶ [Waiting for employee] ───────────────▶ [With employee]
      ▲  ▲   ◀── reject ─────────────┘                                      │
      │  │                                              return (admin) /    │
      │  │                                              approved Replace    ▼
      │  └──────────── Back to Stock ─────────────────────────────── [Return list]
      │                                                                     │ Send to Service Center
      └── Return to Store ◀── [Service Done] ◀── receive ◀── [At service center] ◀──┘
```

| Action | Stock (AvailableQty) | Where the pieces go |
|---|---|---|
| Create entry with quantity N | +N | in store |
| Assign k (admin) | −k | assignment `Pending` (waiting for the employee) |
| Employee **accepts** | — | assignment `Received` → counts in the assign report |
| Employee **rejects** | +k | assignment `Rejected` |
| Return (admin) / approved Replace request | — | assignment `Returned`; a `Return` transaction **Pending** = in the return list |
| Return list → **Send to Service Center** | — | Return `Sent to Service`; a `Service` transaction **In Service** |
| Return list → **Back to Stock** | +k | Return `Restocked` |
| Send from stock to service | −k | `Service` **In Service** |
| Receive back from the service center (date + **received by**, required) | — | `Service` **Service Done** (still counted as in service) |
| **Return to Store** (date, kept at) | +k | `Service` **Returned to Store** |

`Assets.Status` follows the stock: **Available** while `AvailableQty > 0`, otherwise **Out of Stock**.
All changes go through `Implementation/Asset/AssetStock.cs` (`Take` / `Put`). Asking for more than
is available is refused with HTTP 400 and the number that is free.

---

## 2. Pages and menu

In the top bar (`hrms/HRMS.Master`) there is ONE **Asset** menu with three groups side by side;
the menu shows when any of its pages is allowed, and each link / group only when allowed
(`PermissionManager.IsUrlAllowed("<key>")`):

- **Asset** — Asset List, Asset Item Setup, Supplier & Service Center, Assign / Receive / Return,
  Service / Repair, Request Asset, Request Approval, Asset Receive
- **Gate Pass** — Entry, Approval, Gate Desk, History
- **Report** — every Asset Report tab + Asset History (all `asset/report#<tab>`)

In the database they all stay children of the one `Asset` parent module (`Url = 'asset'`), so the
route keys below and the permissions do not change.

| Menu key / route (`/hrms/<key>`) | Page | Who uses it |
|---|---|---|
| `asset/item-setup` | AssetItemSetup.aspx | Admin — item master: name, brand, status, description |
| `asset/supplier-service-center` | SupplierServiceCenter.aspx | Admin — suppliers and service centers (tabs; `#service-center` opens the 2nd tab) |
| `asset/list` | AssetList.aspx | Admin — stock entries with quantity, available / with employees / in service / in return list |
| `asset/assignment` | AssetAssignment.aspx | Admin — assign (with quantity), return, Assigned List |
| `asset/service` | AssetService.aspx | Admin — **Service Center List** (everything sent to service, by status; Receive / Return to Store; click a row for the printable service voucher) and Send to Service from stock |
| `asset/report` | AssetReport.aspx | Admin — all reports + Asset History, one tab each: `#list`, `#value`, `#employee`, `#warranty`, `#replace`, `#returns` (the return list, with actions), `#inservicing`, `#history` |
| `asset/my-assets` | MyAssets.aspx | Employee — **Asset Receive**: accept / reject what was sent, see own assets |
| `asset/request` | AssetRequest.aspx | Employee — request a new asset, or a replacement for one they hold |
| `asset/request-approval` | AssetRequestApproval.aspx | Admin — approve (auto-assigns) / reject |
| `asset/gatepass-entry` | GatePassEntry.aspx | Employee/Admin — request a gate pass |
| `asset/gatepass-approval` | GatePassApproval.aspx | Admin — approve / reject gate passes |
| `asset/gatepass-gate` | GatePassGate.aspx | Security / gate — Gate Out and Gate In |
| `asset/gatepass-history` | GatePassHistory.aspx | Admin — gate pass history |

`asset/recognition-approval` (the old acknowledgement approval) is no longer in the menu: employees
accept directly in Asset Receive. Employees reach Asset Receive / Request Asset / Gate Pass Entry
from the user dashboard quick links.

---

## 3. Flows step by step

### 3.1 Setup
1. **Supplier & Service Center** — add suppliers and service centers (also "+ New" beside the
   dropdowns on Asset List and Asset Service). One that is already used cannot be deleted;
   switch it to Inactive instead.
2. **Asset Item Setup** — item name, brand, status (active), description.
3. **Asset List** — a stock entry: item, supplier, serial no, purchase date, price **per piece**,
   depreciation % per month, warranty dates, **quantity**. Asset code is generated when empty.
   Editing the quantity moves the free stock by the same amount; it cannot go below what is out.

### 3.2 Assign → Asset Receive (accept)
1. Admin, **Asset Assignment → Assign Asset**: pick an entry (shows "N of M available"), quantity,
   employee, date. Stock goes down at once; the assignment is **Pending**.
2. Employee, **Asset Receive** (user dashboard): *Waiting for you* lists it → **Accept** (now
   **Received**, shows in the assign report) or **Reject** (pieces go back to stock).
3. **Assigned List** tab / **Employee Wise** report: *Received* by default, also *Waiting for the
   employee* and *All*.

### 3.3 Return → Return list → Service or Stock
1. Admin, **Asset Assignment → Return Asset**: pick the employee, then one of the assets they have,
   condition, remarks / problem, **Received By** (required) and **Kept At**.
   The assignment becomes *Returned* and the pieces go to the **Return list**; stock does not change yet.
2. **Report → Return Report** (the return list) shows each return with its warranty
   (till date and days left, or expired) and two actions:
   - **Send to Service Center** — only while under warranty: a modal asks for the service center
     (required), sending date, expected return date and remarks. The row leaves the return list
     and appears in **In-Servicing**.
   - **Back to Stock** — the pieces become available again.
3. **Asset Service → Service Center List** shows every service record (`GET api/AssetTransaction/service/list?companyId=&status=all|In Service|Service Done|Returned to Store`):
   - **Receive** (In Service): received date + who received it → **Service Done** (`PUT service/complete`, `receivedByEmpId` required). Stock does not change yet.
   - **Return to Store** (Service Done): date + kept at → **Returned to Store** (`POST service/returnToStore`); the pieces are available again.
   - Clicking a row opens the **service voucher** (`SV-000123`): product, brand, model, asset no, serial, qty, problem,
     service center, sent on, expected back, received on, received by, returned to store on, kept at — with Print.
   Pieces can also be sent straight from stock (Send to Service tab, with quantity; service center required).
   Model comes from Asset Item Setup (Model field).

### 3.4 Asset request (New / Replace)
1. Employee, **Request Asset**: *A new asset*, or *Replace an old asset with a new one* (pick one of
   the assets they have received), then item, quantity, reason. The user must be linked to an employee.
2. Admin, **Request Approval** shows the type, the old asset and how many of the item are in stock.
   **Approve** takes the pieces from stock (the chosen entry or the oldest one with enough) and sends
   them to the employee as *Pending*; for a **Replace** the old asset is returned automatically and
   lands in the **return list** (condition *Replaced*). Not enough stock → 400, nothing changes.
3. Employee accepts in **Asset Receive**. Approved Replace requests appear in the **Replacement** report.

### 3.5 Gate pass
1. **Gate Pass Entry** — for an employee or a visitor: item, qty, optional linked asset,
   purpose, destination, vehicle, type (`Delivery` / `Return` / `Non-Returnable`; any other
   value is rejected). Status `Pending`.
2. **Gate Pass Approval** — approve → `Approved`, or reject → `Rejected`.
3. **Gate Desk** (security at the gate):
   - *Ready for Gate Out* lists `Approved` passes. **Gate Out** records time and user:
     - `Delivery` / `Non-Returnable` → `Completed` (the item is not coming back);
     - `Return` → `GateOut` and the pass moves to *Out – Awaiting Return*.
   - *Out – Awaiting Return* lists `GateOut` passes. **Gate In** when the item is back → `Completed`.
4. **Gate Pass History** — filter by date and status; shows gate out / gate in times.

```
Pending ──approve──▶ Approved ──Gate Out──▶ Completed                (Delivery / Non-Returnable)
   │                     │
   └─reject─▶ Rejected   └────Gate Out──▶ GateOut ──Gate In──▶ Completed   (Return)
```

### 3.6 Asset History
Asset Report → **Asset History** tab (or the history icon on an Asset List row). Search by
Asset ID, Serial No or item name (`GET api/Asset/lookup`), then the full timeline
(`GET api/Asset/history/{id}`), oldest first:

`Purchase → Assignment → Received → Return → Re-Assignment → … → Service → Service Done → Returned to Store`

- *Purchase* shows price, supplier and warranty end (entry date if no purchase date).
- The first assignment is *Assignment*, later ones *Re-Assignment*.
- *Service* shows problem, service center and expected return; receiving it back is *Service Done*
  (with who received it), then *Returned to Store* (with where it is kept).
- For the new asset the first events are *Purchase → Replacement* ("issued as replacement for …")
  followed by its automatic *Assignment*.

### 3.7 Reports
All on the Asset Report page; every tab has search, Excel and Print, and money columns are totalled.

| Report (tab) | Columns | Filter |
|---|---|---|
| Asset List (`#list`) | Asset ID, Item, Serial No, Purchase Date, Qty, Available, Purchase Price (× qty), Current Value (× qty), Warranty End, Status | status |
| Asset Value (`#value`) | Asset-wise: Asset ID, Item, Serial No, Purchase Price, Depreciation, Current Value. Item-wise summary: pcs by status, avg price, totals | view |
| Employee Wise (`#employee`) = assign report | Employee, Department, Asset ID, Item, Serial No, Qty, Issue Date, Received On, Status (Received / Waiting for employee / Rejected / Returned) | received / waiting / all |
| Warranty (`#warranty`) | Asset ID, Item, Serial No, Employee (current holder), Warranty End, Remaining Days (negative = expired), Status | expired / within 30, 60, 90 days |
| Replacement (`#replace`) | Employee, Old Asset, Old Serial, New Asset, New Serial, Date, Reason, Status | — |
| In-Servicing (`#inservicing`) | Asset ID, Item, Serial No, Employee, Problem, Service Center, Service Date, Expected Return, Status | — |
| Returns (`#returns`) = the return list | Return Date, Asset ID, Item, Serial, Qty, Returned By, Condition / Problem, Remarks, Received By, Kept At, Warranty (till / days left / expired), Status, Action (**Send to Service Center** while under warranty, **Back to Stock**) — `GET api/AssetTransaction/report/returns?scope=pending|problem|all`, `POST …/return/sendToService`, `POST …/return/restock` | return list / with a problem / all |
| Assigned List | Asset Assignment page, tab 3: what employees have (Received), what waits for them, or all | received / waiting / all |

### 3.8 Stock on the pages
- `GET api/Asset/list` returns every Asset field plus `itemName`, `supplierName`, `quantity`,
  `availableQty`, `assignedQty` (Pending + Received), `inServiceQty`, `returnedQty` (in the return list).
- Asset List and Asset Assignment show these as cards (Total Pieces, Available, With employees,
  In Service, In return list; on Asset List a card click filters the list), the Assign tab has
  "Available Stock by Item", picking an entry shows "N of M available", and the message after
  assigning says how many are left.
- Values in reports are price × quantity (the price is per piece).
- **Quick add**: Supplier (Asset List form) and Service Center (Asset Service form) can be added
  from a "+ New" link beside the dropdown, without the Supplier & Service Center page.
- **Gate Pass Entry** item name is a dropdown of asset items (`AssetItem/basicInfo`); another name
  can be typed. Picking an item narrows "Linked Asset"; picking an asset fills the item.

**Current value** = purchase price − (purchase price × depreciation % per month × months
since purchase date), never below 0. Assets without a price count as 0.

### 3.x Notifications (asset bell + desktop alerts)

A box-icon bell in the top bar (`hrms/HRMS.Master`, next to the leave bell) shows the user's asset
notifications; the page polls `GET api/AssetNotification/mine?userId=&companyId=` every 60 s and shows
new ones as **browser desktop notifications** (after the user clicks *Turn on* in the panel) or as an
in-page toast. Clicking one marks it read (`PUT api/AssetNotification/read`) and opens its page.

| When | Who gets it | Opens |
|---|---|---|
| Employee submits an asset request (New / Replace) | asset admins | Request Approval |
| Request approved (asset auto-assigned) | the requester | Asset Receive |
| Request rejected (with the admin's remark) | the requester | Request Asset |
| Admin assigns an asset | the employee | Asset Receive |
| **Daily**: entries whose warranty ends within 60 days | asset admins | Report → Warranty |
| **Daily**: an active employee's birthday is 10 days away (only if a date of birth is entered) | asset admins | — (just marks read) |

- **Asset admin** = active user of the company with `IsAdministrator`, or with any permission of
  *Asset Request Approval* or *Asset List* (role + additional − removed permissions).
- **Employee** = users whose `ReferenceID` is the EmpId.
- The daily alert is `AssetWarrantyAlertService` (hosted in the API): checks hourly, sends one summary per
  company per day from 9:00 (server time). Settings in `appsettings.json` (optional):
  `"AssetNotifications": { "WarrantyDays": 60, "WarrantyAlertHour": 9, "Enabled": true }`.
  Run it by hand: `POST api/AssetNotification/warranty/run?companyId=&force=true`.
- The birthday alert runs in the same service: active employees (`IsActive = 1`, `EmpStatus` 1 / 8) with
  `Personnel_EmpPersonnal.DateOfBirth`; one notification per employee per birthday (RefKey
  `birthday:<EmpId>:<date>`). Birthdays 1–10 days away that were missed (server down, employee added late)
  are sent too. 29 Feb counts as 28 Feb. Settings: `"BirthdayDaysBefore": 10, "BirthdayEnabled": true`.
  Run it by hand: `POST api/AssetNotification/birthday/run?companyId=&force=true`.
- Notifications are saved in the same transaction as the action, so a failed action sends nothing.
- Desktop alerts work while an HRMS tab is open (any page). Alerts with the browser fully closed
  would need Web Push (service worker + HTTPS + VAPID keys) — not implemented.

---

## 4. Tables

| Table | Purpose | Key columns |
|---|---|---|
| `AssetItems` | item master | ItemId, ItemName, Category, Brand, Model, Unit, IsActive |
| `Suppliers` | supplier master | SupplierId, SupplierName |
| `ServiceCenters` | service center master | ServiceCenterId, ServiceCenterName |
| `Assets` | each physical asset | AssetId, AssetCode, ItemId→AssetItems, SupplierId, SerialNo, PurchasePrice, DepreciationPercentPerMonth, Warranty*, **Status** |
| `AssetAssignments` | who got which asset | AssignmentId, AssetId, **EmpId**, IssueDate, ReceivedConfirmation, ReceivedDate |
| `AssetTransactions` | Return / Service / Acknowledgement events | TransactionId, AssetId, **EmployeeId** (EmpId string), TransactionType, Status, ServiceCenterId, ReplacementAssetId |
| `AssetRequests` | employee requests | RequestId, EmpId, ItemId, Quantity, Status (Pending/Approved/Rejected), DecidedBy |
| `GatePasses` | gate passes | GatePassId, GatePassNo (unique per company), EmpId / Visitor*, AssetId, Status |

Employee ids are always the HRMS `EmpId` string (e.g. `00000001`), in every table.

---

## 5. Setting up on a new database

Scripts are in `DatabaseScripts/`. Both are safe to run more than once.

1. `CreateAssetTables.sql` — creates the 8 tables, keys and indexes. Also upgrades an old
   `AssetTransactions.EmployeeId int` column to `nvarchar(50)` and restores the leading zeros.
2. `AddAssetModule.sql` — adds the **Asset** parent module, 14 child modules and their
   permissions (View/Add/Update/Delete, View/Approve/Reject, or View/Gate Out/Gate In for the
   Gate Desk). Change `@CreatedBy` if needed. Re-running it on a database that already has the
   module only adds what is missing.
3. Restart the API and the web app (routes are registered at startup).
4. **Access Control → User Roles**: give the asset permissions to roles
   (admin pages to admins; *My Assets*, *Request Asset*, *Gate Pass Entry* to employees).
5. Users log out and in again to see the menu.

---

## 6. Known gaps

- **Approved requests are not linked to an assignment.** The admin assigns manually.
- **Quantity on a request** is informational; each physical asset is assigned separately.

---

## 7. Notes for developers

- **EF + SQL Server 2012 compatibility.** Client databases run at compatibility level 110.
  The API sets `UseCompatibilityLevel(110)` (Program.cs and ApplicationDbContext) so that
  `list.Contains(x)` becomes `IN (...)` instead of `OPENJSON` (which fails with
  "Incorrect syntax near '$'"). Keep it.
- **Tabs layout.** The legacy `style/main.css` has `.nav { float:right }`, which floated every
  Bootstrap tab bar right and squeezed the tab content to the left. `style/asset.css` overrides it
  for `.asset-tabs` (`float:none; width:100%`) and clears `.tab-content`; keep that when adding tabs.
- **Do not return EF navigation graphs.** Asset entity navigation properties are
  `[JsonIgnore]`; otherwise responses such as *assign* crash with "object cycle detected"
  after the data is already saved.
- **Dates.** The API returns dates without a time zone (`2026-11-10T00:00:00`). In JS take
  the first 10 characters; do not use `new Date(x).toISOString()` — in UTC+6 that shifts the
  date one day back.
- **Times.** Event times (gate pass, request date, gate out/in) are saved with `DateTime.UtcNow`
  but also sent without a zone. Add `Z` before `new Date(...)` so they show in local time
  (see `toDateTimeDisplay` in the gate pass pages); otherwise they show 6 hours early.
- **Status strings** are compared literally: `Available`, `Assigned`, `In Service`,
  `Replaced`; transaction types `Return`, `Service`, `Acknowledgement`.

## 8. Verification

The quantity flow was run end to end against a temporary copy of the database (45 of 45 checks):
stock entry with quantity → assign (stock down, Pending) → accept / reject (back to stock) → return
(into the return list, warranty shown) → send to service center → complete (back to stock) → New
request auto-assigned on approval → Replace request (old one to the return list, new one assigned)
→ Back to Stock → quantity edit → item-wise value, asset value (price × qty) and warranty holder.
Blocked cases were checked too: assigning more than available, accepting someone else's asset,
accepting twice, a replacement without the old asset or for another employee's asset, sending to
service without a service center, restocking twice, approving without enough stock, and lowering
the quantity below what is out.
