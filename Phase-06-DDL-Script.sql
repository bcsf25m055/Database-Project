-- ============================================================================
-- StadiumFlow: Mega-Event Logistics & Ticketing System (Group G-19)
-- Phase 6: Complete PostgreSQL DDL Script
-- Members: Dua Gillani (BCSF25M055), Taha Bilal (BCSF25M001)
-- ============================================================================

DROP TABLE IF EXISTS Ticket CASCADE;
DROP TABLE IF EXISTS Bus_Assignment CASCADE;
DROP TABLE IF EXISTS Vendor_Stall CASCADE;
DROP TABLE IF EXISTS Merch_Vendor CASCADE;
DROP TABLE IF EXISTS Food_Vendor CASCADE;
DROP TABLE IF EXISTS Vendor CASCADE;
DROP TABLE IF EXISTS Transport_Route CASCADE;
DROP TABLE IF EXISTS Shuttle_Bus CASCADE;
DROP TABLE IF EXISTS Driver_Phone CASCADE;
DROP TABLE IF EXISTS Driver CASCADE;
DROP TABLE IF EXISTS Fan CASCADE;
DROP TABLE IF EXISTS Match CASCADE;
DROP TABLE IF EXISTS Gate CASCADE;
DROP TABLE IF EXISTS Seating_Block CASCADE;
DROP TABLE IF EXISTS Stadium CASCADE;

-- 1. Independent Parent Tables
CREATE TABLE Stadium (
    StadiumID INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    Name VARCHAR(100) NOT NULL,
    City VARCHAR(80) NOT NULL,
    CONSTRAINT uq_stadium_name_city UNIQUE (Name, City)
);

CREATE TABLE Fan (
    FanID INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    FullName VARCHAR(100) NOT NULL,
    Email VARCHAR(150) NOT NULL UNIQUE,
    CONSTRAINT chk_fan_email CHECK (Email LIKE '%@%.%')
);

CREATE TABLE Driver (
    DriverID INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    Name VARCHAR(100) NOT NULL,
    LicenseNumber VARCHAR(30) NOT NULL UNIQUE
);

CREATE TABLE Shuttle_Bus (
    BusID INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    LicensePlate VARCHAR(20) NOT NULL UNIQUE,
    MaxPassengers INT NOT NULL,
    CONSTRAINT chk_bus_capacity CHECK (MaxPassengers > 0 AND MaxPassengers <= 120)
);

CREATE TABLE Transport_Route (
    RouteID INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    StartLocation VARCHAR(120) NOT NULL,
    EndLocation VARCHAR(120) NOT NULL,
    CONSTRAINT chk_route_locations CHECK (StartLocation <> EndLocation)
);

CREATE TABLE Vendor (
    VendorID INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    VendorName VARCHAR(100) NOT NULL UNIQUE,
    Category VARCHAR(20) NOT NULL,
    CONSTRAINT chk_vendor_category CHECK (Category IN ('Food', 'Merchandise'))
);

-- 2. Dependent and Subtype Tables
CREATE TABLE Seating_Block (
    BlockID INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    StadiumID INT NOT NULL,
    BlockName VARCHAR(50) NOT NULL,
    MaxCapacity INT NOT NULL,
    CONSTRAINT fk_block_stadium FOREIGN KEY (StadiumID)
        REFERENCES Stadium(StadiumID) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT chk_block_capacity CHECK (MaxCapacity > 0),
    CONSTRAINT uq_stadium_block UNIQUE (StadiumID, BlockName)
);

CREATE TABLE Gate (
    GateID INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    StadiumID INT NOT NULL,
    GateName VARCHAR(50) NOT NULL,
    Status VARCHAR(15) NOT NULL DEFAULT 'Open',
    CONSTRAINT fk_gate_stadium FOREIGN KEY (StadiumID)
        REFERENCES Stadium(StadiumID) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT chk_gate_status CHECK (Status IN ('Open', 'Closed', 'Maintenance')),
    CONSTRAINT uq_stadium_gate UNIQUE (StadiumID, GateName)
);

CREATE TABLE Match (
    MatchID INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    StadiumID INT NOT NULL,
    MatchDate TIMESTAMP NOT NULL,
    BasePrice NUMERIC(10, 2) NOT NULL,
    CONSTRAINT fk_match_stadium FOREIGN KEY (StadiumID)
        REFERENCES Stadium(StadiumID) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT chk_match_price CHECK (BasePrice >= 0)
);

CREATE TABLE Driver_Phone (
    DriverID INT NOT NULL,
    PhoneNumber VARCHAR(25) NOT NULL,
    PRIMARY KEY (DriverID, PhoneNumber),
    CONSTRAINT fk_phone_driver FOREIGN KEY (DriverID)
        REFERENCES Driver(DriverID) ON DELETE CASCADE ON UPDATE CASCADE
);

CREATE TABLE Food_Vendor (
    VendorID INT PRIMARY KEY,
    HealthPermitNumber VARCHAR(40) NOT NULL UNIQUE,
    FoodType VARCHAR(60) NOT NULL,
    CONSTRAINT fk_food_vendor FOREIGN KEY (VendorID)
        REFERENCES Vendor(VendorID) ON DELETE CASCADE ON UPDATE CASCADE
);

CREATE TABLE Merch_Vendor (
    VendorID INT PRIMARY KEY,
    BrandLicense VARCHAR(50) NOT NULL,
    ProductType VARCHAR(60) NOT NULL,
    CONSTRAINT fk_merch_vendor FOREIGN KEY (VendorID)
        REFERENCES Vendor(VendorID) ON DELETE CASCADE ON UPDATE CASCADE
);

CREATE TABLE Vendor_Stall (
    StallID INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    VendorID INT NOT NULL,
    StadiumID INT NOT NULL,
    ZoneLocation VARCHAR(60) NOT NULL UNIQUE,
    CONSTRAINT fk_stall_vendor FOREIGN KEY (VendorID)
        REFERENCES Vendor(VendorID) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_stall_stadium FOREIGN KEY (StadiumID)
        REFERENCES Stadium(StadiumID) ON DELETE RESTRICT ON UPDATE CASCADE
);

CREATE TABLE Bus_Assignment (
    AssignID INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    BusID INT NOT NULL,
    DriverID INT NOT NULL,
    RouteID INT NOT NULL,
    ShiftDate DATE NOT NULL,
    CONSTRAINT fk_assign_bus FOREIGN KEY (BusID)
        REFERENCES Shuttle_Bus(BusID) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_assign_driver FOREIGN KEY (DriverID)
        REFERENCES Driver(DriverID) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_assign_route FOREIGN KEY (RouteID)
        REFERENCES Transport_Route(RouteID) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT uq_driver_shift UNIQUE (DriverID, ShiftDate),
    CONSTRAINT uq_bus_shift UNIQUE (BusID, ShiftDate)
);

-- 3. Largest Transactional Table
CREATE TABLE Ticket (
    TicketID INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    MatchID INT NOT NULL,
    FanID INT NOT NULL,
    BlockID INT NOT NULL,
    GateID INT NOT NULL,
    PurchaseDate TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PaidPrice NUMERIC(10, 2) NOT NULL,
    ScanStatus VARCHAR(15) NOT NULL DEFAULT 'Unused',
    CONSTRAINT fk_ticket_match FOREIGN KEY (MatchID)
        REFERENCES Match(MatchID) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_ticket_fan FOREIGN KEY (FanID)
        REFERENCES Fan(FanID) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_ticket_block FOREIGN KEY (BlockID)
        REFERENCES Seating_Block(BlockID) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_ticket_gate FOREIGN KEY (GateID)
        REFERENCES Gate(GateID) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT chk_ticket_paid_price CHECK (PaidPrice >= 0),
    CONSTRAINT chk_ticket_scan_status CHECK (ScanStatus IN ('Unused', 'Scanned', 'Cancelled'))
);