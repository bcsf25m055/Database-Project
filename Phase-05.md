# Phase 5: Relational Schema and Normalization

**Project:** StadiumFlow: Mega-Event Logistics & Ticketing System
**Group:** G-19
**Members:** Dua Gillani (BCSF25M055), Taha Bilal Khan (BCSF25M001)

## 1. ERD-to-Relational Mapping Steps

* **Strong Entities:** Mapped directly to relations with their primary keys: `Stadium`, `Fan`, `Driver`, `Shuttle_Bus`, `Transport_Route`, and `Vendor`.
* **Weak Entities:** Mapped `Bus_Assignment` and `Vendor_Stall` into tables with their own primary keys (`AssignID`, `StallID`) and foreign keys from their parent entities.
* **1:N Relationships:** Placed the primary key of the "1" side as a foreign key in the "Many" side (e.g., `StadiumID` in `Seating_Block`, `Gate`, `Match`, and `Vendor_Stall`; `MatchID`, `FanID`, `BlockID`, and `GateID` in `Ticket`).
* **Multivalued Attribute:** Separated `Phone` from `Driver` into `Driver_Phone(DriverID, PhoneNumber)` to satisfy 1NF.
* **Specialization (ISA):** Used superclass/subclass tables for `Vendor`, where `Food_Vendor` and `Merch_Vendor` use `VendorID` as both PK and FK.

## 2. Complete Relational Schema & Referential Actions

*Notation: **Bold** = Primary Key (PK), *Italic* = Foreign Key (FK).*

| Relation | Attributes (PK & FK Notation) | Referential Actions & Justification |
| :--- | :--- | :--- |
| **Stadium** | **StadiumID**, Name, City | Parent relation (no Foreign Keys). |
| **Seating_Block** | **BlockID**, *StadiumID*, BlockName, MaxCapacity | `StadiumID` $\rightarrow$ `Stadium`: `ON DELETE RESTRICT`, `ON UPDATE CASCADE`. Prevents deleting a stadium while physical seating blocks exist. |
| **Gate** | **GateID**, *StadiumID*, GateName, Status | `StadiumID` $\rightarrow$ `Stadium`: `ON DELETE RESTRICT`, `ON UPDATE CASCADE`. Stadium gates cannot be orphaned from their parent venue. |
| **Match** | **MatchID**, *StadiumID*, MatchDate, BasePrice | `StadiumID` $\rightarrow$ `Stadium`: `ON DELETE RESTRICT`, `ON UPDATE CASCADE`. Protects historical and scheduled match records from accidental venue deletion. |
| **Fan** | **FanID**, FullName, Email | Parent relation (no Foreign Keys). `Email` is `UNIQUE`. |
| **Ticket** | **TicketID**, *MatchID*, *FanID*, *BlockID*, *GateID*, PurchaseDate, PaidPrice | All 4 FKs (`MatchID`, `FanID`, `BlockID`, `GateID`): `ON DELETE RESTRICT`, `ON UPDATE CASCADE`. Preserves financial audit logs and gate security history; sold tickets must never silently cascade-delete. |
| **Driver** | **DriverID**, Name, LicenseNumber | Parent relation (no Foreign Keys). `LicenseNumber` is `UNIQUE`. |
| **Driver_Phone** | ***DriverID***, **PhoneNumber** | `DriverID` $\rightarrow$ `Driver`: `ON DELETE CASCADE`, `ON UPDATE CASCADE`. Multivalued phone records have no independent existence; deleting a driver removes their contact numbers. |
| **Shuttle_Bus** | **BusID**, LicensePlate, MaxPassengers | Parent relation (no Foreign Keys). `LicensePlate` is `UNIQUE`. |
| **Transport_Route** | **RouteID**, StartLocation, EndLocation | Parent relation (no Foreign Keys). |
| **Bus_Assignment** | **AssignID**, *BusID*, *DriverID*, *RouteID*, ShiftDate | `BusID`, `DriverID`, `RouteID`: `ON DELETE RESTRICT`, `ON UPDATE CASCADE`. Prevents removing buses, drivers, or routes tied to active or historical transport shifts. |
| **Vendor** | **VendorID**, VendorName, Category | Supertype parent relation (no Foreign Keys). `VendorName` is `UNIQUE`. |
| **Food_Vendor** | ***VendorID***, HealthPermitNumber, FoodType | `VendorID` $\rightarrow$ `Vendor`: `ON DELETE CASCADE`, `ON UPDATE CASCADE`. Subtype instance depends strictly on its parent `Vendor` record. |
| **Merch_Vendor** | ***VendorID***, BrandLicense, ProductType | `VendorID` $\rightarrow$ `Vendor`: `ON DELETE CASCADE`, `ON UPDATE CASCADE`. Subtype instance depends strictly on its parent `Vendor` record. |
| **Vendor_Stall** | **StallID**, *VendorID*, *StadiumID*, ZoneLocation | `VendorID` $\rightarrow$ `Vendor`: `ON DELETE CASCADE` (terminating a vendor frees their assigned stall). `StadiumID` $\rightarrow$ `Stadium`: `ON DELETE RESTRICT` (prevents deleting a stadium with active stalls). |

## 3. Functional Dependencies (FDs) for Every Table

Below are the complete non-trivial functional dependencies and candidate keys for each of the 15 relations in the StadiumFlow schema:

* **Stadium:** $\text{StadiumID} \rightarrow \text{Name, City}$
* **Seating_Block:** $\text{BlockID} \rightarrow \text{StadiumID, BlockName, MaxCapacity}$; $(\text{StadiumID, BlockName}) \rightarrow \text{BlockID, MaxCapacity}$
* **Gate:** $\text{GateID} \rightarrow \text{StadiumID, GateName, Status}$; $(\text{StadiumID, GateName}) \rightarrow \text{GateID, Status}$
* **Match:** $\text{MatchID} \rightarrow \text{StadiumID, MatchDate, BasePrice}$
* **Fan:** $\text{FanID} \rightarrow \text{FullName, Email}$; $\text{Email} \rightarrow \text{FanID, FullName}$ *(Candidate Key)*
* **Ticket:** $\text{TicketID} \rightarrow \text{MatchID, FanID, BlockID, GateID, PurchaseDate, PaidPrice}$
* **Driver:** $\text{DriverID} \rightarrow \text{Name, LicenseNumber}$; $\text{LicenseNumber} \rightarrow \text{DriverID, Name}$ *(Candidate Key)*
* **Driver_Phone:** $(\text{DriverID, PhoneNumber}) \rightarrow \emptyset$ *(All-key relation; trivially in BCNF)*
* **Shuttle_Bus:** $\text{BusID} \rightarrow \text{LicensePlate, MaxPassengers}$; $\text{LicensePlate} \rightarrow \text{BusID, MaxPassengers}$ *(Candidate Key)*
* **Transport_Route:** $\text{RouteID} \rightarrow \text{StartLocation, EndLocation}$
* **Bus_Assignment:** $\text{AssignID} \rightarrow \text{BusID, DriverID, RouteID, ShiftDate}$; $(\text{DriverID, ShiftDate}) \rightarrow \text{AssignID, BusID, RouteID}$ *(Enforces BR-03: one driver shift per day)*
* **Vendor:** $\text{VendorID} \rightarrow \text{VendorName, Category}$; $\text{VendorName} \rightarrow \text{VendorID, Category}$ *(Candidate Key)*
* **Food_Vendor:** $\text{VendorID} \rightarrow \text{HealthPermitNumber, FoodType}$; $\text{HealthPermitNumber} \rightarrow \text{VendorID, FoodType}$ *(Candidate Key)*
* **Merch_Vendor:** $\text{VendorID} \rightarrow \text{BrandLicense, ProductType}$
* **Vendor_Stall:** $\text{StallID} \rightarrow \text{VendorID, StadiumID, ZoneLocation}$; $\text{ZoneLocation} \rightarrow \text{StallID, VendorID, StadiumID}$ *(Candidate Key; enforces BR-05)*

## 4. Step-by-Step Normalization Proofs (UNF / 1NF $\rightarrow$ 3NF / BCNF)

### Proof 1: Ticketing & Venue Allocation ($1\text{NF} \rightarrow 2\text{NF} \rightarrow 3\text{NF}/\text{BCNF}$)

* **1NF:** `Ticket_Manifest_1NF (TicketID, PurchaseDate, PaidPrice, FanID, FullName, Email, MatchID, MatchDate, BasePrice, StadiumID, StadiumName, City, BlockID, BlockName, MaxCapacity, GateID, GateName, Status)` — All values are atomic with single-column PK `TicketID`.
* **2NF:** Already in 2NF because `TicketID` is a non-composite key (no partial dependencies).
* **3NF / BCNF:** Removed transitive dependencies ($\text{TicketID} \rightarrow \text{FanID} \rightarrow \text{FullName, Email}$; $\text{TicketID} \rightarrow \text{MatchID} \rightarrow \text{StadiumID} \rightarrow \text{StadiumName, City}$; $\text{TicketID} \rightarrow \text{BlockID} \rightarrow \text{BlockName, MaxCapacity}$; $\text{TicketID} \rightarrow \text{GateID} \rightarrow \text{GateName, Status}$) by decomposing into:
  * `Fan (FanID, FullName, Email)`
  * `Stadium (StadiumID, Name, City)`
  * `Match (MatchID, StadiumID, MatchDate, BasePrice)`
  * `Seating_Block (BlockID, StadiumID, BlockName, MaxCapacity)`
  * `Gate (GateID, StadiumID, GateName, Status)`
  * `Ticket (TicketID, MatchID, FanID, BlockID, GateID, PurchaseDate, PaidPrice)`

### Proof 2: Shuttle Transport Dispatch ($\text{UNF} \rightarrow 1\text{NF} \rightarrow 2\text{NF} \rightarrow 3\text{NF}/\text{BCNF}$)

* **UNF:** `Transport_Dispatch_UNF (DriverID, ShiftDate, DriverName, LicenseNumber, {PhoneNumbers}, BusID, LicensePlate, MaxPassengers, RouteID, StartLocation, EndLocation)`
* **1NF (Split Multivalued Attribute):** Extracted `Driver_Phone (DriverID, PhoneNumber)`, leaving `Dispatch_1NF (DriverID, ShiftDate, DriverName, LicenseNumber, BusID, LicensePlate, MaxPassengers, RouteID, StartLocation, EndLocation)`.
* **2NF (Remove Partial Dependencies):** `DriverName` and `LicenseNumber` depend only on `DriverID`. Split into `Driver (DriverID, Name, LicenseNumber)` and `Dispatch_2NF (DriverID, ShiftDate, BusID, LicensePlate, MaxPassengers, RouteID, StartLocation, EndLocation)`.
* **3NF / BCNF (Remove Transitive Dependencies):** Extracted $\text{BusID} \rightarrow \text{LicensePlate, MaxPassengers}$ and $\text{RouteID} \rightarrow \text{StartLocation, EndLocation}$ into:
  * `Shuttle_Bus (BusID, LicensePlate, MaxPassengers)`
  * `Transport_Route (RouteID, StartLocation, EndLocation)`
  * `Bus_Assignment (AssignID, BusID, DriverID, RouteID, ShiftDate)`

## 5. Intentional Denormalization & Justifications

| Attribute | Justification | Anomaly Prevention |
| :--- | :--- | :--- |
| **Vendor.Category** | Acts as a discriminator column so dashboards can filter Food vs. Merchandise vendors directly from `Vendor` without outer-joining both subtype tables. | Enforced with a `CHECK` constraint and insert triggers on `Food_Vendor` and `Merch_Vendor`. |
| **Ticket.PaidPrice** | Stores the exact price paid at purchase time because dynamic pricing (BR-04) increases ticket prices by 15% after 85% capacity is sold. | Set automatically via a `BEFORE INSERT` trigger on `Ticket` and locked against manual updates. |