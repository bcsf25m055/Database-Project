-- ============================================================================
-- StadiumFlow: Mega-Event Logistics & Ticketing System (Group G-19)
-- Phase 7: Queries, Views, and Indexes (PostgreSQL)
-- Members: Dua Gilani (BCSF25 M055), Taha Bilal (BCSF25 M001)
-- Repository: github.com/bcsf25m055/Database-Project
-- ============================================================================

-- ----------------------------------------------------------------------------
-- SECTION 1: MULTI-TABLE JOINS (Q1 - Q5)
-- ----------------------------------------------------------------------------

-- Q1. Full Ticket Receipt Details (5-Table Inner Join)
SELECT
    t.TicketID,
    f.FullName AS FanName,
    s.Name AS StadiumName,
    sb.BlockName,
    g.GateName,
    t.PaidPrice
FROM Ticket t
JOIN Fan f ON t.FanID = f.FanID
JOIN Match m ON t.MatchID = m.MatchID
JOIN Stadium s ON m.StadiumID = s.StadiumID
JOIN Seating_Block sb ON t.BlockID = sb.BlockID
JOIN Gate g ON t.GateID = g.GateID
WHERE t.ScanStatus = 'Scanned'
ORDER BY t.TicketID
LIMIT 15;

-- Q2. Daily Shuttle Dispatch Schedule (4-Table Inner Join)
SELECT
    ba.ShiftDate,
    d.Name AS DriverName,
    sb.LicensePlate,
    tr.StartLocation,
    tr.EndLocation
FROM Bus_Assignment ba
JOIN Driver d ON ba.DriverID = d.DriverID
JOIN Shuttle_Bus sb ON ba.BusID = sb.BusID
JOIN Transport_Route tr ON ba.RouteID = tr.RouteID
ORDER BY ba.ShiftDate, d.Name
LIMIT 15;

-- Q3. Food Vendor Concourse Directory (4-Table Inner Join)
SELECT
    v.VendorName,
    fv.HealthPermitNumber,
    fv.FoodType,
    s.Name AS StadiumName,
    vs.ZoneLocation
FROM Vendor v
JOIN Food_Vendor fv ON v.VendorID = fv.VendorID
JOIN Vendor_Stall vs ON v.VendorID = vs.VendorID
JOIN Stadium s ON vs.StadiumID = s.StadiumID
ORDER BY s.Name, v.VendorName;

-- Q4. Drivers & Their Multiple Phone Numbers (LEFT JOIN)
SELECT
    d.DriverID,
    d.Name AS DriverName,
    d.LicenseNumber,
    dp.PhoneNumber
FROM Driver d
LEFT JOIN Driver_Phone dp ON d.DriverID = dp.DriverID
ORDER BY d.DriverID, dp.PhoneNumber
LIMIT 20;

-- Q5. Unused Routes Check (LEFT JOIN)
SELECT
    tr.RouteID,
    tr.StartLocation,
    tr.EndLocation,
    ba.AssignID,
    ba.ShiftDate
FROM Transport_Route tr
LEFT JOIN Bus_Assignment ba ON tr.RouteID = ba.RouteID
ORDER BY ba.AssignID NULLS FIRST, tr.RouteID;

-- ----------------------------------------------------------------------------
-- SECTION 2: GROUP BY AND HAVING QUERIES (Q6 - Q8)
-- ----------------------------------------------------------------------------

-- Q6. High-Revenue Stadiums
SELECT
    s.Name AS StadiumName,
    s.City,
    COUNT(t.TicketID) AS TicketsSold,
    SUM(t.PaidPrice) AS TotalRevenue
FROM Stadium s
JOIN Match m ON s.StadiumID = m.StadiumID
JOIN Ticket t ON m.MatchID = t.MatchID
WHERE t.ScanStatus <> 'Cancelled'
GROUP BY s.StadiumID, s.Name, s.City
HAVING SUM(t.PaidPrice) > 5500
ORDER BY TotalRevenue DESC;

-- Q7. Frequent Fans (Adjusted to >= 12)
SELECT
    f.FanID,
    f.FullName,
    COUNT(t.TicketID) AS TotalTickets,
    SUM(t.PaidPrice) AS TotalSpent
FROM Fan f
JOIN Ticket t ON f.FanID = t.FanID
GROUP BY f.FanID, f.FullName
HAVING COUNT(t.TicketID) >= 12
ORDER BY TotalTickets DESC;

-- Q8. Multi-Shift Drivers
SELECT
    d.DriverID,
    d.Name AS DriverName,
    COUNT(ba.AssignID) AS ShiftCount
FROM Driver d
JOIN Bus_Assignment ba ON d.DriverID = ba.DriverID
GROUP BY d.DriverID, d.Name
HAVING COUNT(ba.AssignID) > 1
ORDER BY ShiftCount DESC, d.Name;

-- ----------------------------------------------------------------------------
-- SECTION 3: SUBQUERIES (Q9 - Q11)
-- ----------------------------------------------------------------------------

-- Q9. Tickets Priced Above the Global Average (Non-Correlated Subquery)
SELECT
    TicketID,
    MatchID,
    FanID,
    PaidPrice
FROM Ticket
WHERE PaidPrice > (SELECT AVG(PaidPrice) FROM Ticket)
ORDER BY PaidPrice DESC
LIMIT 15;

-- Q10. Stadiums Hosting High-Base-Price Matches (Non-Correlated Subquery)
SELECT
    StadiumID,
    Name,
    City
FROM Stadium
WHERE StadiumID IN (
    SELECT DISTINCT StadiumID
    FROM Match
    WHERE BasePrice >= 150
)
ORDER BY Name;

-- Q11. Above-Average Priced Tickets per Stadium (Correlated Subquery - Modified)
SELECT
    t1.TicketID,
    m1.StadiumID,
    t1.MatchID,
    t1.FanID,
    t1.PaidPrice
FROM Ticket t1
JOIN Match m1 ON t1.MatchID = m1.MatchID
WHERE t1.PaidPrice > (
    SELECT AVG(t2.PaidPrice)
    FROM Ticket t2
    JOIN Match m2 ON t2.MatchID = m2.MatchID
    WHERE m2.StadiumID = m1.StadiumID
)
ORDER BY m1.StadiumID, t1.PaidPrice DESC
LIMIT 15;

-- ----------------------------------------------------------------------------
-- SECTION 4: CTEs AND WINDOW FUNCTIONS (Q12 - Q13)
-- ----------------------------------------------------------------------------

-- Q12. Stadium Revenue Ranking (CTE + RANK() Window Function)
WITH StadiumRevenue AS (
    SELECT
        s.StadiumID,
        s.Name AS StadiumName,
        COUNT(t.TicketID) AS TicketsSold,
        SUM(t.PaidPrice) AS TotalRevenue
    FROM Stadium s
    JOIN Match m ON s.StadiumID = m.StadiumID
    JOIN Ticket t ON m.MatchID = t.MatchID
    WHERE t.ScanStatus <> 'Cancelled'
    GROUP BY s.StadiumID, s.Name
)
SELECT
    RANK() OVER (ORDER BY TotalRevenue DESC) AS RevenueRank,
    StadiumName,
    TicketsSold,
    TotalRevenue,
    ROUND(100.0 * TotalRevenue / SUM(TotalRevenue) OVER (), 2) AS PctOfTotalRevenue
FROM StadiumRevenue
ORDER BY RevenueRank;

-- Q13. Running Cumulative Revenue by Match Date (SUM() OVER)
WITH MatchSales AS (
    SELECT
        m.MatchID,
        m.MatchDate,
        SUM(t.PaidPrice) AS MatchRevenue
    FROM Match m
    JOIN Ticket t ON m.MatchID = t.MatchID
    WHERE t.ScanStatus <> 'Cancelled'
    GROUP BY m.MatchID, m.MatchDate
)
SELECT
    MatchID,
    MatchDate,
    MatchRevenue,
    SUM(MatchRevenue) OVER (ORDER BY MatchDate, MatchID) AS RunningTotalRevenue
FROM MatchSales
ORDER BY MatchDate, MatchID;

-- ----------------------------------------------------------------------------
-- SECTION 5: SET OPERATIONS (Q14 - Q15)
-- ----------------------------------------------------------------------------

-- Q14. Fans With Both Scanned and Cancelled Tickets (INTERSECT)
SELECT FanID FROM Ticket WHERE ScanStatus = 'Scanned'
INTERSECT
SELECT FanID FROM Ticket WHERE ScanStatus = 'Cancelled'
ORDER BY FanID;

-- Q15. Combined Directory of Event People (UNION)
SELECT FullName AS PersonName, 'Fan' AS Role FROM Fan
UNION
SELECT Name AS PersonName, 'Driver' AS Role FROM Driver
ORDER BY Role, PersonName
LIMIT 25;

-- ----------------------------------------------------------------------------
-- SECTION 6: VIEWS (Q16 - Q18)
-- ----------------------------------------------------------------------------

-- Q16. Security View: Gate Ticket Verification (hides fan email)
CREATE OR REPLACE VIEW vw_gate_security_tickets AS
SELECT
    t.TicketID,
    t.MatchID,
    f.FullName AS FanName,
    sb.BlockName,
    g.GateName,
    g.Status AS GateStatus,
    t.ScanStatus
FROM Ticket t
JOIN Fan f ON t.FanID = f.FanID
JOIN Seating_Block sb ON t.BlockID = sb.BlockID
JOIN Gate g ON t.GateID = g.GateID;

SELECT * FROM vw_gate_security_tickets LIMIT 10;

-- Q17. Reporting View: Stadium Revenue Summary
CREATE OR REPLACE VIEW vw_stadium_revenue_report AS
SELECT
    s.StadiumID,
    s.Name AS StadiumName,
    s.City,
    COUNT(t.TicketID) AS ValidTicketsSold,
    SUM(t.PaidPrice) AS TotalRevenue,
    ROUND(AVG(t.PaidPrice), 2) AS AvgTicketPrice
FROM Stadium s
JOIN Match m ON s.StadiumID = m.StadiumID
JOIN Ticket t ON m.MatchID = t.MatchID
WHERE t.ScanStatus <> 'Cancelled'
GROUP BY s.StadiumID, s.Name, s.City;

SELECT * FROM vw_stadium_revenue_report ORDER BY TotalRevenue DESC;

-- Q18. Operations View: Shuttle Dispatch Board
CREATE OR REPLACE VIEW vw_shuttle_dispatch AS
SELECT
    ba.AssignID,
    ba.ShiftDate,
    d.Name AS DriverName,
    d.LicenseNumber,
    sb.LicensePlate,
    sb.MaxPassengers,
    tr.StartLocation,
    tr.EndLocation
FROM Bus_Assignment ba
JOIN Driver d ON ba.DriverID = d.DriverID
JOIN Shuttle_Bus sb ON ba.BusID = sb.BusID
JOIN Transport_Route tr ON ba.RouteID = tr.RouteID;

SELECT * FROM vw_shuttle_dispatch ORDER BY ShiftDate LIMIT 10;

-- ----------------------------------------------------------------------------
-- SECTION 7: INDEXES & EXPLAIN ANALYZE (Q19 - Q20)
-- ----------------------------------------------------------------------------

-- Q19. Composite Index on Ticket (MatchID, ScanStatus)
CREATE INDEX idx_ticket_match_status ON Ticket (MatchID, ScanStatus);

EXPLAIN ANALYZE
SELECT TicketID, FanID, PaidPrice
FROM Ticket
WHERE MatchID = 5 AND ScanStatus = 'Scanned';

-- Q20. Single-Column Index on Bus_Assignment (ShiftDate)
CREATE INDEX idx_bus_assignment_shiftdate ON Bus_Assignment (ShiftDate);

EXPLAIN ANALYZE
SELECT AssignID, BusID, DriverID, RouteID
FROM Bus_Assignment
WHERE ShiftDate = '2026-11-21';
