-- ============================================================================
-- StadiumFlow: Mega-Event Logistics & Ticketing System (Group G-19)
-- Phase 6: Realistic Sample Data Script (DML)
-- Members: Dua Gillani (BCSF25M055), Taha Bilal (BCSF25M001)
-- ============================================================================

BEGIN;

-- 1. Stadiums (10 rows)
INSERT INTO Stadium (Name, City) VALUES
('Lusail Iconic Stadium', 'Lusail'),
('Al Bayt Stadium', 'Al Khor'),
('Khalifa International Stadium', 'Al Rayyan'),
('Education City Stadium', 'Al Rayyan'),
('Ahmad Bin Ali Stadium', 'Al Rayyan'),
('Al Thumama Stadium', 'Doha'),
('Stadium 974', 'Doha'),
('Al Janoub Stadium', 'Al Wakrah'),
('Gaddafi Stadium', 'Lahore'),
('National Bank Arena', 'Karachi');

-- 2. Seating_Block (40 rows: 4 blocks per stadium)
INSERT INTO Seating_Block (StadiumID, BlockName, MaxCapacity)
SELECT s.StadiumID, b.BlockName, b.MaxCapacity
FROM Stadium s
CROSS JOIN (VALUES
    ('North Stand Lower', 12000),
    ('South Stand Lower', 12000),
    ('East VIP Pavilion', 4500),
    ('West General Tier', 15000)
) AS b(BlockName, MaxCapacity);

-- 3. Gate (40 rows: 4 gates per stadium)
INSERT INTO Gate (StadiumID, GateName, Status)
SELECT s.StadiumID, g.GateName, g.Status
FROM Stadium s
CROSS JOIN (VALUES
    ('Gate A - North Plaza', 'Open'),
    ('Gate B - South Metro', 'Open'),
    ('Gate C - East VIP', 'Open'),
    ('Gate D - West Concourse', 'Maintenance')
) AS g(GateName, Status);

-- 4. Match (30 rows: 3 matches per stadium)
INSERT INTO Match (StadiumID, MatchDate, BasePrice)
SELECT
    ((gs - 1) % 10) + 1 AS StadiumID,
    TIMESTAMP '2026-11-20 18:00:00' + (gs * INTERVAL '1 day') + ((gs % 2) * INTERVAL '3 hours'),
    (80 + ((gs % 5) * 25))::NUMERIC(10,2)
FROM generate_series(1, 30) AS gs;

-- 5. Fan (50 realistic rows)
INSERT INTO Fan (FullName, Email)
SELECT
    first_names[((gs - 1) % 25) + 1] || ' ' || last_names[((gs - 1) % 20) + 1],
    LOWER(first_names[((gs - 1) % 25) + 1] || '.' || last_names[((gs - 1) % 20) + 1] || gs || '@stadiumfan.com')
FROM generate_series(1, 50) AS gs,
LATERAL (SELECT ARRAY[
    'Aarav','Zainab','Bilal','Ayesha','Omar','Fatima','Hamza','Hira','Usman','Mariam',
    'Tariq','Sana','Hassan','Noor','Ali','Khadija','Zayd','Amna','Ibrahim','Rida',
    'Yusuf','Mina','Kamran','Sara','Daniyal'
] AS first_names) fn,
LATERAL (SELECT ARRAY[
    'Khan','Ahmed','Malik','Raza','Siddiqui','Chaudhry','Sheikh','Qureshi','Mirza','Butt',
    'Farooq','Hussain','Javed','Mahmood','Anwar','Tariq','Iqbal','Zafar','Baig','Gillani'
] AS last_names) ln;

-- 6. Driver (40 realistic rows)
INSERT INTO Driver (Name, LicenseNumber)
SELECT
    d_first[((gs - 1) % 20) + 1] || ' ' || d_last[((gs - 1) % 20) + 1],
    'LIC-PK-' || LPAD((10000 + gs)::TEXT, 6, '0')
FROM generate_series(1, 40) AS gs,
LATERAL (SELECT ARRAY[
    'Imran','Shahid','Nadeem','Asif','Waqas','Faisal','Rashid','Junaid','Salman','Adnan',
    'Babar','Shoaib','Naveed','Rizwan','Sohail','Zahid','Khalid','Arslan','Taimoor','Yasir'
] AS d_first) df,
LATERAL (SELECT ARRAY[
    'Akram','Mehmood','Bhatti','Gondal','Cheema','Virk','Tarar','Awan','Rana','Niazi',
    'Hashmi','Bukhari','Kiani','Abbasi','Lashari','Mughal','Dar','Khattak','Afridi','Yousafzai'
] AS d_last) dl;

-- 7. Driver_Phone (60 rows: 40 primary + 20 secondary phone numbers)
INSERT INTO Driver_Phone (DriverID, PhoneNumber)
SELECT DriverID, '+92-300-' || LPAD((1000000 + DriverID * 137)::TEXT, 7, '0') FROM Driver;

INSERT INTO Driver_Phone (DriverID, PhoneNumber)
SELECT DriverID, '+92-321-' || LPAD((2000000 + DriverID * 251)::TEXT, 7, '0') FROM Driver WHERE DriverID <= 20;

-- 8. Shuttle_Bus (40 rows)
INSERT INTO Shuttle_Bus (LicensePlate, MaxPassengers)
SELECT
    'BUS-' || LPAD((100 + gs)::TEXT, 4, '0'),
    CASE (gs % 4) WHEN 0 THEN 60 WHEN 1 THEN 50 WHEN 2 THEN 45 ELSE 55 END
FROM generate_series(1, 40) AS gs;

-- 9. Transport_Route (30 rows)
INSERT INTO Transport_Route (StartLocation, EndLocation)
SELECT
    hubs[((gs - 1) % 10) + 1] || ' Terminal ' || ((gs - 1) / 10 + 1),
    s.Name || ' Drop-off Zone'
FROM generate_series(1, 30) AS gs
JOIN Stadium s ON s.StadiumID = ((gs - 1) % 10) + 1,
LATERAL (SELECT ARRAY[
    'Central Metro Station','Hamad Airport Hub','West Bay Transit','Souq Waqif Park & Ride',
    'Al Sadd Metro Link','Kalma Chowk Hub','Thokar Niaz Baig Terminal','Gulberg Shuttle Point',
    'Airport Express Gate','City Center Hub'
] AS hubs) h;

-- 10. Bus_Assignment (45 rows)
INSERT INTO Bus_Assignment (BusID, DriverID, RouteID, ShiftDate)
SELECT
    ((gs - 1) % 40) + 1,
    ((gs - 1) % 40) + 1,
    ((gs - 1) % 30) + 1,
    DATE '2026-11-20' + ((gs - 1) / 20) * INTERVAL '1 day'
FROM generate_series(1, 45) AS gs;

-- 11. Vendor (40 rows: 20 Food + 20 Merchandise)
INSERT INTO Vendor (VendorName, Category)
SELECT
    CASE WHEN gs <= 20 THEN 'Stadium Bites Kitchen #' || gs ELSE 'Official Fan Gear Hub #' || (gs - 20) END,
    CASE WHEN gs <= 20 THEN 'Food' ELSE 'Merchandise' END
FROM generate_series(1, 40) AS gs;

-- 12. Food_Vendor (20 rows) & 13. Merch_Vendor (20 rows)
INSERT INTO Food_Vendor (VendorID, HealthPermitNumber, FoodType)
SELECT VendorID, 'HP-2026-' || LPAD(VendorID::TEXT, 4, '0'),
    CASE (VendorID % 4)
        WHEN 0 THEN 'Burgers & Fries' WHEN 1 THEN 'Shawarma & Wraps'
        WHEN 2 THEN 'Biryani & Karahi Bowls' ELSE 'Beverages & Snacks'
    END
FROM Vendor WHERE Category = 'Food';

INSERT INTO Merch_Vendor (VendorID, BrandLicense, ProductType)
SELECT VendorID, 'FIFA-LIC-&#39; || LPAD(VendorID::TEXT, 4, '0'),
    CASE (VendorID % 4)
        WHEN 0 THEN 'Official Match Jerseys' WHEN 1 THEN 'Scarves & Flags'
        WHEN 2 THEN 'Collectible Mini-Balls' ELSE 'Caps & Keychains'
    END
FROM Vendor WHERE Category = 'Merchandise';

-- 14. Vendor_Stall (40 rows)
INSERT INTO Vendor_Stall (VendorID, StadiumID, ZoneLocation)
SELECT v.VendorID, ((v.VendorID - 1) % 10) + 1,
    'Stadium-' || (((v.VendorID - 1) % 10) + 1) || '-Concourse-Bay-' || v.VendorID
FROM Vendor v;

-- 15. Ticket (600 realistic rows)
INSERT INTO Ticket (MatchID, FanID, BlockID, GateID, PurchaseDate, PaidPrice, ScanStatus)
SELECT
    m.MatchID,
    ((gs * 7) % 50) + 1,
    sb.BlockID,
    g.GateID,
    m.MatchDate - ((gs % 15 + 1) * INTERVAL '4 hours'),
    CASE WHEN gs % 5 = 0 THEN ROUND(m.BasePrice * 1.15, 2) ELSE m.BasePrice END,
    CASE WHEN gs % 10 = 0 THEN 'Cancelled' WHEN gs % 3 = 0 THEN 'Unused' ELSE 'Scanned' END
FROM generate_series(1, 600) AS gs
JOIN Match m ON m.MatchID = ((gs - 1) % 30) + 1
JOIN Seating_Block sb ON sb.StadiumID = m.StadiumID AND sb.BlockID = ((m.StadiumID - 1) * 4) + ((gs % 4) + 1)
JOIN Gate g ON g.StadiumID = m.StadiumID AND g.GateID = ((m.StadiumID - 1) * 4) + ((gs % 4) + 1);

COMMIT;

-- Row-count verification query across all 15 tables
SELECT 'Stadium' AS table_name, COUNT(*) AS row_count FROM Stadium
UNION ALL SELECT 'Seating_Block', COUNT(*) FROM Seating_Block
UNION ALL SELECT 'Gate', COUNT(*) FROM Gate
UNION ALL SELECT 'Match', COUNT(*) FROM Match
UNION ALL SELECT 'Fan', COUNT(*) FROM Fan
UNION ALL SELECT 'Ticket', COUNT(*) FROM Ticket
UNION ALL SELECT 'Driver', COUNT(*) FROM Driver
UNION ALL SELECT 'Driver_Phone', COUNT(*) FROM Driver_Phone
UNION ALL SELECT 'Shuttle_Bus', COUNT(*) FROM Shuttle_Bus
UNION ALL SELECT 'Transport_Route', COUNT(*) FROM Transport_Route
UNION ALL SELECT 'Bus_Assignment', COUNT(*) FROM Bus_Assignment
UNION ALL SELECT 'Vendor', COUNT(*) FROM Vendor
UNION ALL SELECT 'Food_Vendor', COUNT(*) FROM Food_Vendor
UNION ALL SELECT 'Merch_Vendor', COUNT(*) FROM Merch_Vendor
UNION ALL SELECT 'Vendor_Stall', COUNT(*) FROM Vendor_Stall
ORDER BY row_count DESC;