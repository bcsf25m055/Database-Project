# Phase 6: Data Dictionary & Execution Proof

**Project:** StadiumFlow: Mega-Event Logistics & Ticketing System
**Group:** G-19
**Members:** Dua Gillani (BCSF25M055), Taha Bilal (BCSF25M001)
**DBMS:** PostgreSQL 18

## 1. Execution Proof Summary (PostgreSQL / pgAdmin 4)

Both `01_schema.sql` and `02_seed_data.sql` executed cleanly on a fresh database without errors, generating all 15 tables with 30 to 60 rows in main tables and 600 rows in the `Ticket` table.

## 2. Complete Data Dictionary

### 2.1 Stadium

| Column | Type | Meaning | Constraints |
| --- | --- | --- | --- |
| `StadiumID` | `INT` | Unique identifier for each tournament stadium. | `PRIMARY KEY`, `IDENTITY`, `NOT NULL` |
| `Name` | `VARCHAR(100)` | Official name of the stadium venue. | `NOT NULL`, `UNIQUE (Name, City)` |
| `City` | `VARCHAR(80)` | City where the stadium is located. | `NOT NULL`, `UNIQUE (Name, City)` |

### 2.2 Seating_Block

| Column | Type | Meaning | Constraints |
| --- | --- | --- | --- |
| `BlockID` | `INT` | Unique identifier for a stadium seating section. | `PRIMARY KEY`, `IDENTITY`, `NOT NULL` |
| `StadiumID` | `INT` | Stadium containing this seating block. | `NOT NULL`, `FK -> Stadium(StadiumID)` `ON DELETE RESTRICT` `ON UPDATE CASCADE`, `UNIQUE (StadiumID, BlockName)` |
| `BlockName` | `VARCHAR(50)` | Name of the stand or section. | `NOT NULL`, `UNIQUE (StadiumID, BlockName)` |
| `MaxCapacity` | `INT` | Maximum physical seat capacity of the block. | `NOT NULL`, `CHECK (MaxCapacity > 0)` |

### 2.3 Gate

| Column | Type | Meaning | Constraints |
| --- | --- | --- | --- |
| `GateID` | `INT` | Unique identifier for a stadium entry/exit gate. | `PRIMARY KEY`, `IDENTITY`, `NOT NULL` |
| `StadiumID` | `INT` | Stadium to which the gate belongs. | `NOT NULL`, `FK -> Stadium(StadiumID)` `ON DELETE RESTRICT` `ON UPDATE CASCADE`, `UNIQUE (StadiumID, GateName)` |
| `GateName` | `VARCHAR(50)` | Label or name of the entry gate. | `NOT NULL`, `UNIQUE (StadiumID, GateName)` |
| `Status` | `VARCHAR(15)` | Operational state of the gate for crowd control. | `NOT NULL`, `DEFAULT 'Open'`, `CHECK (Status IN ('Open', 'Closed', 'Maintenance'))` |

### 2.4 Match

| Column | Type | Meaning | Constraints |
| --- | --- | --- | --- |
| `MatchID` | `INT` | Unique identifier for each scheduled match. | `PRIMARY KEY`, `IDENTITY`, `NOT NULL` |
| `StadiumID` | `INT` | Venue hosting the match. | `NOT NULL`, `FK -> Stadium(StadiumID)` `ON DELETE RESTRICT` `ON UPDATE CASCADE` |
| `MatchDate` | `TIMESTAMP` | Scheduled kickoff date and time. | `NOT NULL` |
| `BasePrice` | `NUMERIC(10, 2)` | Standard initial ticket price before dynamic surge adjustments. | `NOT NULL`, `CHECK (BasePrice >= 0)` |

### 2.5 Fan

| Column | Type | Meaning | Constraints |
| --- | --- | --- | --- |
| `FanID` | `INT` | Unique identifier for a registered ticket buyer. | `PRIMARY KEY`, `IDENTITY`, `NOT NULL` |
| `FullName` | `VARCHAR(100)` | Full name of the fan. | `NOT NULL` |
| `Email` | `VARCHAR(150)` | Contact email address for ticket delivery. | `NOT NULL`, `UNIQUE`, `CHECK (Email LIKE '%@%.%')` |

### 2.6 Ticket

| Column | Type | Meaning | Constraints |
| --- | --- | --- | --- |
| `TicketID` | `INT` | Unique identifier for an issued match ticket. | `PRIMARY KEY`, `IDENTITY`, `NOT NULL` |
| `MatchID` | `INT` | Match for which the ticket is valid. | `NOT NULL`, `FK -> Match(MatchID)` `ON DELETE RESTRICT` `ON UPDATE CASCADE` |
| `FanID` | `INT` | Fan who purchased the ticket. | `NOT NULL`, `FK -> Fan(FanID)` `ON DELETE RESTRICT` `ON UPDATE CASCADE` |
| `BlockID` | `INT` | Assigned seating block inside the stadium. | `NOT NULL`, `FK -> Seating_Block(BlockID)` `ON DELETE RESTRICT` `ON UPDATE CASCADE` |
| `GateID` | `INT` | Designated entry gate for the ticket holder. | `NOT NULL`, `FK -> Gate(GateID)` `ON DELETE RESTRICT` `ON UPDATE CASCADE` |
| `PurchaseDate` | `TIMESTAMP` | Exact timestamp when the ticket was bought. | `NOT NULL`, `DEFAULT CURRENT_TIMESTAMP` |
| `PaidPrice` | `NUMERIC(10, 2)` | Final price paid at purchase (includes +15% surge under BR-04 if triggered). | `NOT NULL`, `CHECK (PaidPrice >= 0)` |
| `ScanStatus` | `VARCHAR(15)` | Turnstile validation status of the ticket. | `NOT NULL`, `DEFAULT 'Unused'`, `CHECK (ScanStatus IN ('Unused', 'Scanned', 'Cancelled'))` |

### 2.7 Driver

| Column | Type | Meaning | Constraints |
| --- | --- | --- | --- |
| `DriverID` | `INT` | Unique identifier for a shuttle bus driver. | `PRIMARY KEY`, `IDENTITY`, `NOT NULL` |
| `Name` | `VARCHAR(100)` | Full name of the driver. | `NOT NULL` |
| `LicenseNumber` | `VARCHAR(30)` | Official commercial driving license number. | `NOT NULL`, `UNIQUE` |

### 2.8 Driver_Phone

| Column | Type | Meaning | Constraints |
| --- | --- | --- | --- |
| `DriverID` | `INT` | Driver associated with the contact number. | `PRIMARY KEY (DriverID, PhoneNumber)`, `NOT NULL`, `FK -> Driver(DriverID)` `ON DELETE CASCADE` `ON UPDATE CASCADE` |
| `PhoneNumber` | `VARCHAR(25)` | Personal or work contact number (multivalued attribute). | `PRIMARY KEY (DriverID, PhoneNumber)`, `NOT NULL` |

### 2.9 Shuttle_Bus

| Column | Type | Meaning | Constraints |
| --- | --- | --- | --- |
| `BusID` | `INT` | Unique identifier for a fleet shuttle bus. | `PRIMARY KEY`, `IDENTITY`, `NOT NULL` |
| `LicensePlate` | `VARCHAR(20)` | Vehicle registration plate number. | `NOT NULL`, `UNIQUE` |
| `MaxPassengers` | `INT` | Maximum safe passenger capacity of the bus. | `NOT NULL`, `CHECK (MaxPassengers > 0 AND MaxPassengers <= 120)` |

### 2.10 Transport_Route

| Column | Type | Meaning | Constraints |
| --- | --- | --- | --- |
| `RouteID` | `INT` | Unique identifier for a shuttle transit route. | `PRIMARY KEY`, `IDENTITY`, `NOT NULL` |
| `StartLocation` | `VARCHAR(120)` | Origin transit hub or pickup station. | `NOT NULL`, `CHECK (StartLocation <> EndLocation)` |
| `EndLocation` | `VARCHAR(120)` | Destination stadium drop-off zone. | `NOT NULL`, `CHECK (StartLocation <> EndLocation)` |

### 2.11 Bus_Assignment

| Column | Type | Meaning | Constraints |
| --- | --- | --- | --- |
| `AssignID` | `INT` | Unique identifier for a daily shuttle dispatch shift. | `PRIMARY KEY`, `IDENTITY`, `NOT NULL` |
| `BusID` | `INT` | Shuttle bus assigned to the shift. | `NOT NULL`, `FK -> Shuttle_Bus(BusID)` `ON DELETE RESTRICT` `ON UPDATE CASCADE`, `UNIQUE (BusID, ShiftDate)` |
| `DriverID` | `INT` | Driver operating the bus on the shift. | `NOT NULL`, `FK -> Driver(DriverID)` `ON DELETE RESTRICT` `ON UPDATE CASCADE`, `UNIQUE (DriverID, ShiftDate)` |
| `RouteID` | `INT` | Transit route covered during the shift. | `NOT NULL`, `FK -> Transport_Route(RouteID)` `ON DELETE RESTRICT` `ON UPDATE CASCADE` |
| `ShiftDate` | `DATE` | Calendar date of the scheduled shift. | `NOT NULL`, `UNIQUE (DriverID, ShiftDate)`, `UNIQUE (BusID, ShiftDate)` |

### 2.12 Vendor

| Column | Type | Meaning | Constraints |
| --- | --- | --- | --- |
| `VendorID` | `INT` | Unique identifier for a registered event vendor (supertype). | `PRIMARY KEY`, `IDENTITY`, `NOT NULL` |
| `VendorName` | `VARCHAR(100)` | Registered business name of the vendor. | `NOT NULL`, `UNIQUE` |
| `Category` | `VARCHAR(20)` | Subtype discriminator for Food or Merchandise vendor. | `NOT NULL`, `CHECK (Category IN ('Food', 'Merchandise'))` |

### 2.13 Food_Vendor

| Column | Type | Meaning | Constraints |
| --- | --- | --- | --- |
| `VendorID` | `INT` | Subtype key referencing the parent `Vendor` record. | `PRIMARY KEY`, `NOT NULL`, `FK -> Vendor(VendorID)` `ON DELETE CASCADE` `ON UPDATE CASCADE` |
| `HealthPermitNumber` | `VARCHAR(40)` | Municipal food hygiene and safety permit number. | `NOT NULL`, `UNIQUE` |
| `FoodType` | `VARCHAR(60)` | Category of food or beverages sold. | `NOT NULL` |

### 2.14 Merch_Vendor

| Column | Type | Meaning | Constraints |
| --- | --- | --- | --- |
| `VendorID` | `INT` | Subtype key referencing the parent `Vendor` record. | `PRIMARY KEY`, `NOT NULL`, `FK -> Vendor(VendorID)` `ON DELETE CASCADE` `ON UPDATE CASCADE` |
| `BrandLicense` | `VARCHAR(50)` | Official tournament merchandising authorization code. | `NOT NULL` |
| `ProductType` | `VARCHAR(60)` | Type of merchandise items sold. | `NOT NULL` |

### 2.15 Vendor_Stall

| Column | Type | Meaning | Constraints |
| --- | --- | --- | --- |
| `StallID` | `INT` | Unique identifier for an allocated physical stall booth. | `PRIMARY KEY`, `IDENTITY`, `NOT NULL` |
| `VendorID` | `INT` | Vendor operating the stall. | `NOT NULL`, `FK -> Vendor(VendorID)` `ON DELETE CASCADE` `ON UPDATE CASCADE` |
| `StadiumID` | `INT` | Stadium where the stall is situated. | `NOT NULL`, `FK -> Stadium(StadiumID)` `ON DELETE RESTRICT` `ON UPDATE CASCADE` |
| `ZoneLocation` | `VARCHAR(60)` | Unique concourse bay identifier (enforces BR-05). | `NOT NULL`, `UNIQUE` |