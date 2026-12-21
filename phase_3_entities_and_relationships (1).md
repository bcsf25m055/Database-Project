# Phase 3: Entities and Relationships

**Project Name:** StadiumFlow: Mega-Event Logistics & Ticketing

**Group:** G-19

**Group Members:**

* **Dua Gillani** — Roll No: BCSF25M055

* **Taha Bilal Khan** — Roll No: BCSF25M001

## 1. Entity and Attribute List

*PK = Primary Key, FK = Foreign Key*

| Entity Name | Description | Attributes (Name, Data Type) | Key | Nullable? | Unique? | 
| ----- | ----- | ----- | ----- | ----- | ----- | 
| **Stadium** | The physical venue. | `StadiumID` (Int), `Name` (Varchar), `City` (Varchar) | PK (`StadiumID`) | No | Yes | 
| **Seating_Block** | Sections of seats inside a stadium. | `BlockID` (Int), `StadiumID` (Int), `BlockName` (Varchar), `Max_Capacity` (Int) | PK (`BlockID`), FK (`StadiumID`) | No | No | 
| **Gate** | Entrances connecting to seating blocks. | `GateID` (Int), `StadiumID` (Int), `GateName` (Varchar), `Status` (Varchar) | PK (`GateID`), FK (`StadiumID`) | No | No | 
| **Match** | Individual games held at the stadium. | `MatchID` (Int), `StadiumID` (Int), `MatchDate` (Datetime), `BasePrice` (Decimal) | PK (`MatchID`), FK (`StadiumID`) | No | No | 
| **Fan** | Attendees buying tickets. | `FanID` (Int), `FullName` (Varchar), `Email` (Varchar) | PK (`FanID`) | No | Yes (`Email`) | 
| **Ticket** | Issued entry pass for a match. | `TicketID` (Int), `MatchID` (Int), `FanID` (Int), `BlockID` (Int), `GateID` (Int), `PurchaseDate` (Datetime) | PK (`TicketID`), FKs (`MatchID`, `FanID`, `BlockID`, `GateID`) | No | Yes (`TicketID`) | 
| **Driver** | Staff driving shuttle buses. | `DriverID` (Int), `Name` (Varchar), `LicenseNum` (Varchar), `Phone` (Varchar) | PK (`DriverID`) | No | Yes (`LicenseNum`) | 
| **Shuttle_Bus** | Transport vehicles for fans. | `BusID` (Int), `LicensePlate` (Varchar), `MaxPassengers` (Int) | PK (`BusID`) | No | Yes (`LicensePlate`) | 
| **Transport_Route** | Paths driven by buses. | `RouteID` (Int), `StartLocation` (Varchar), `EndLocation` (Varchar) | PK (`RouteID`) | No | No | 
| **Bus_Assignment** | Links a bus, driver, and route. | `AssignID` (Int), `BusID` (Int), `DriverID` (Int), `RouteID` (Int), `ShiftDate` (Date) | PK (`AssignID`), FKs (`BusID`, `DriverID`, `RouteID`) | No | No | 
| **Vendor** | Companies selling food/merch. | `VendorID` (Int), `VendorName` (Varchar), `Category` (Varchar) | PK (`VendorID`) | No | Yes | 
| **Vendor_Stall** | Physical locations for vendors. | `StallID` (Int), `VendorID` (Int), `StadiumID` (Int), `ZoneLocation` (Varchar) | PK (`StallID`), FKs (`VendorID`, `StadiumID`) | No | Yes (`ZoneLocation`) | 

## 2. Relationships

* **Stadium and Seating_Block:** One `Stadium` contains many `Seating_Blocks`; a `Seating_Block` belongs to exactly one `Stadium`. *(1:N. Participation: Total for Block, Partial for Stadium)*

* **Stadium and Gate:** One `Stadium` has many `Gates`; a `Gate` is located in exactly one `Stadium`. *(1:N. Participation: Total for Gate)*

* **Stadium and Match:** One `Stadium` hosts many `Matches` over time; a `Match` is hosted in exactly one `Stadium`. *(1:N)*

* **Fan and Ticket:** One `Fan` can purchase many `Tickets` over time; a `Ticket` is owned by exactly one `Fan`. *(1:N. Participation: Total for Ticket)*

* **Match and Ticket:** One `Match` has many `Tickets`; a `Ticket` is valid for exactly one `Match`. *(1:N)*

* **Seating_Block and Ticket:** One `Seating_Block` contains many `Tickets`; a `Ticket` is assigned to exactly one `Seating_Block`. *(1:N)*

* **Driver and Shuttle_Bus (via Bus_Assignment):** A `Driver` can drive many `Shuttle_Buses` over time; a `Shuttle_Bus` can be driven by many `Drivers` over time. *(M:N)*

* **Vendor and Vendor_Stall:** One `Vendor` can operate many `Vendor_Stalls`; a `Vendor_Stall` is operated by exactly one `Vendor`. *(1:N)*

## 3. Special Attributes

### Weak Entities

* **Vendor_Stall:** It cannot exist without a `Vendor` and a `Stadium`. Its existence depends on them.

* **Bus_Assignment:** It connects a bus, driver, and route for a specific date.

### Composite Attribute

* **StartLocation** and **EndLocation** in `Transport_Route` can be broken down into `(Street, Area, City)`.

### Multivalued Attribute

* **Phone** in `Driver`. A driver might have a personal phone and a work phone.

### Derived Attributes

* **Final_Ticket_Price:** Not stored in the `Ticket` table. It is the `BasePrice` from the `Match` table plus the dynamic price increase (applied when sales exceed 85%).

* **Current_Occupancy:** The number of people inside a `Seating_Block`, derived by counting the `Tickets` scanned at the gate for that block.

## 4. Business Rules and Enforcement

| ID | Business Rule | Enforcement | 
| ----- | ----- | ----- | 
| **BR-01** | A stadium gate must automatically close if its linked seating block is at 100% capacity. | Trigger on the `Ticket` table. When a ticket is scanned, it checks the count. If `count = capacity`, it sets the `Gate Status` to `'Closed'`. | 
| **BR-02** | A shuttle bus cannot be assigned to two different routes at the same time. | `UNIQUE` constraint on `(BusID, ShiftDate, TimeSlot)` in the assignment table. | 
| **BR-03** | A driver cannot be double-booked for two buses on the same day. | Trigger on `Bus_Assignment`. Before inserting, it checks if the driver already has a shift on that date. | 
| **BR-04** | Ticket prices increase by 15% once 85% of seats for a match are sold. | Stored procedure / trigger. When a ticket is sold, it checks tickets sold vs. capacity. If the ratio is above `0.85`, later ticket inserts use the higher price. | 
| **BR-05** | A vendor cannot reserve a stall location already taken by another vendor. | `UNIQUE` constraint on `ZoneLocation` in `Vendor_Stall`. | 
| **BR-06** | A fan cannot buy a ticket for a match that has already started. | `CHECK` constraint or trigger comparing the current time (`NOW()`) to `MatchDate` in `Match`. | 
| **BR-07** | Gate security staff cannot be assigned to two different gates at the same time. | Trigger on the staff scheduling table checking for time overlaps. | 
| **BR-08** | No vehicle can carry more passengers than its registered maximum capacity. | `CHECK` constraint on the log table: `Passengers_Onboard <= MaxPassengers`. | 
| **BR-09** | A ticket's seat number must fall within the seat range of its assigned seating block. | `CHECK` constraint comparing `SeatNumber` against the `Max_Capacity` of the `BlockID`. | 
