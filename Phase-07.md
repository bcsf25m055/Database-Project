# Phase 7: Queries, Views, and Indexes

**Project:** StadiumFlow: Mega-Event Logistics & Ticketing System
**Group:** G-19
**Members:** Dua Gillani (BCSF25M055), Taha Bilal Khan (BCSF25M001)
**DBMS / Tool:** PostgreSQL / pgAdmin 4

## 1. Multi-Table JOIN Queries (Q1–Q5)

### Q1. Full Ticket Receipt Details (5-Table Inner Join)

**Requirement:** Combine data across `Ticket`, `Fan`, `Match`, `Stadium`, `Seating_Block`, and `Gate` to build a complete receipt for scanned tickets.

```sql
SELECT t.TicketID, f.FullName AS FanName, s.Name AS StadiumName,
       sb.BlockName, g.GateName, t.PaidPrice
FROM Ticket t
JOIN Fan f ON t.FanID = f.FanID
JOIN Match m ON t.MatchID = m.MatchID
JOIN Stadium s ON m.StadiumID = s.StadiumID
JOIN Seating_Block sb ON t.BlockID = sb.BlockID
JOIN Gate g ON t.GateID = g.GateID
WHERE t.ScanStatus = 'Scanned'
ORDER BY t.TicketID
LIMIT 15;
```

**Result Analysis:** Returns 15 scanned tickets joined across all 6 tables. For example, Ticket #1 shows Hira Qureshi at Lusail Iconic Stadium (South Stand Lower, Gate B - South Metro, paid 105.00), and Ticket #4 shows Ayesha Mirza at Education City Stadium (180.00).

---

### Q2. Daily Shuttle Dispatch Schedule (4-Table Inner Join)

**Requirement:** Show transport managers which driver is assigned to which bus and route on each shift date.

```sql
SELECT ba.ShiftDate, d.Name AS DriverName, sb.LicensePlate,
       tr.StartLocation, tr.EndLocation
FROM Bus_Assignment ba
JOIN Driver d ON ba.DriverID = d.DriverID
JOIN Shuttle_Bus sb ON ba.BusID = sb.BusID
JOIN Transport_Route tr ON ba.RouteID = tr.RouteID
ORDER BY ba.ShiftDate, d.Name
LIMIT 15;
```

**Result Analysis:** Returns 15 dispatch records for shift date `2026-11-20` sorted by driver name (e.g., Adnan Niazi driving `BUS-0110` from Souq Waqif Park & Ride Terminal to Education City Stadium Drop-off Zone). Completed in 0.737 s.

---

### Q3. Food Vendor Concourse Directory (4-Table Inner Join)

**Requirement:** List all food vendors with their health permit number, food type, assigned stadium, and concourse bay location.

```sql
SELECT v.VendorName, fv.HealthPermitNumber, fv.FoodType,
       s.Name AS StadiumName, vs.ZoneLocation
FROM Vendor v
JOIN Food_Vendor fv ON v.VendorID = fv.VendorID
JOIN Vendor_Stall vs ON v.VendorID = vs.VendorID
JOIN Stadium s ON vs.StadiumID = s.StadiumID
ORDER BY s.Name, v.VendorName;
```

**Result Analysis:** Returns all 20 food vendors joined with `Food_Vendor` and `Vendor_Stall`, such as Stadium Bites Kitchen #15 (`HP-2026-0015`, Beverages & Snacks) at Ahmad Bin Ali Stadium (`Stadium-5-Concourse-Bay-15`).

---

### Q4. Drivers & Their Multiple Phone Numbers (LEFT JOIN)

**Requirement:** List every driver alongside all phone numbers on file, keeping drivers even if they have no recorded phone number.

```sql
SELECT d.DriverID, d.Name AS DriverName, d.LicenseNumber, dp.PhoneNumber
FROM Driver d
LEFT JOIN Driver_Phone dp ON d.DriverID = dp.DriverID
ORDER BY d.DriverID, dp.PhoneNumber
LIMIT 20;
```

**Result Analysis:** Correctly displays the multivalued 1:N phone relationship. For example, Imran Akram (`DriverID = 1`, `LIC-PK-010001`) appears twice with two numbers (`+92-300-1000137` and `+92-321-2000251`).

---

### Q5. Unused Routes Check (LEFT JOIN)

**Requirement:** Display all transport routes with any bus assignments, placing unassigned (`NULL`) rows first to reveal coverage gaps.

```sql
SELECT tr.RouteID, tr.StartLocation, tr.EndLocation,
       ba.AssignID, ba.ShiftDate
FROM Transport_Route tr
LEFT JOIN Bus_Assignment ba ON tr.RouteID = ba.RouteID
ORDER BY ba.AssignID NULLS FIRST, tr.RouteID;
```

**Result Analysis:** Shows every route matched to its shift on `2026-11-20` (e.g., Routes 1–3 serving Lusail Iconic Stadium Drop-off Zone). Because all 30 seeded routes are assigned, no `NULL` rows appear at the top.

---

## 2. GROUP BY and HAVING Queries (Q6–Q8)

### Q6. High-Revenue Stadiums

**Requirement:** Calculate non-cancelled ticket counts and total revenue per stadium, keeping only stadiums over 5,500 in revenue.

```sql
SELECT s.Name AS StadiumName, s.City,
       COUNT(t.TicketID) AS TicketsSold,
       SUM(t.PaidPrice) AS TotalRevenue
FROM Stadium s
JOIN Match m ON s.StadiumID = m.StadiumID
JOIN Ticket t ON m.MatchID = t.MatchID
WHERE t.ScanStatus <> 'Cancelled'
GROUP BY s.StadiumID, s.Name, s.City
HAVING SUM(t.PaidPrice) > 5500
ORDER BY TotalRevenue DESC;
```

**Result Analysis:** Returns 9 stadiums above 5,500, each with 60 valid tickets sold. Gaddafi Stadium (Lahore) and Education City Stadium (Al Rayyan) tie at 10,800.00; Ahmad Bin Ali Stadium is lowest in the filtered list at 5,520.00.

---

### Q7. Frequent Fans

**Requirement:** Find high-volume ticket buyers along with their total tickets purchased and total spending (adjusted to `>= 12` so top buyers display).

```sql
SELECT f.FanID, f.FullName,
       COUNT(t.TicketID) AS TotalTickets,
       SUM(t.PaidPrice) AS TotalSpent
FROM Fan f
JOIN Ticket t ON f.FanID = t.FanID
GROUP BY f.FanID, f.FullName
HAVING COUNT(t.TicketID) >= 12
ORDER BY TotalTickets DESC;
```

**Result Analysis:** Returns frequent fans who each bought 12 tickets, such as Mina Ahmed (1,860.00), Ibrahim Raza (2,160.00), and Usman Mirza (2,160.00).

---

### Q8. Multi-Shift Drivers

**Requirement:** List all shuttle drivers scheduled for more than one shift.

```sql
SELECT d.DriverID, d.Name AS DriverName,
       COUNT(ba.AssignID) AS ShiftCount
FROM Driver d
JOIN Bus_Assignment ba ON d.DriverID = ba.DriverID
GROUP BY d.DriverID, d.Name
HAVING COUNT(ba.AssignID) > 1
ORDER BY ShiftCount DESC, d.Name;
```

**Result Analysis:** Returns 5 drivers, each assigned 2 shifts: Asif Gondal, Imran Akram, Nadeem Bhatti, Shahid Mehmood, and Waqas Cheema.

---

## 3. Subqueries (Q9–Q11)

### Q9. Tickets Priced Above the Global Average (Non-Correlated Subquery)

**Requirement:** Find tickets priced strictly above the overall average paid price across all 600 tickets.

```sql
SELECT TicketID, MatchID, FanID, PaidPrice
FROM Ticket
WHERE PaidPrice > (SELECT AVG(PaidPrice) FROM Ticket)
ORDER BY PaidPrice DESC
LIMIT 15;
```

**Result Analysis:** Returns the top 15 tickets above the global average, starting at `PaidPrice = 180.00` (Tickets #49, #69, #39, #44, #54, etc.).

---

### Q10. Stadiums Hosting High-Base-Price Matches (Non-Correlated Subquery)

**Requirement:** List the ID, name, and city of stadiums hosting at least one match with `BasePrice >= 150`.

```sql
SELECT StadiumID, Name, City
FROM Stadium
WHERE StadiumID IN (
    SELECT DISTINCT StadiumID
    FROM Match
    WHERE BasePrice >= 150
)
ORDER BY Name;
```

**Result Analysis:** Returns 4 stadiums: Al Janoub Stadium (Al Wakrah), Education City Stadium (Al Rayyan), Gaddafi Stadium (Lahore), and Khalifa International Stadium (Al Rayyan).

---

### Q11. Above-Average Priced Tickets per Stadium (Correlated Subquery — Modified)

**Requirement:** Use a correlated subquery to find tickets priced above the average within their own group. *Note: Because uniform seeding gave identical prices to all tickets within the same `MatchID`, the original query returned 0 rows. It was modified to compare each ticket against its own `StadiumID` average.*

```sql
SELECT t1.TicketID, m1.StadiumID, t1.MatchID, t1.FanID, t1.PaidPrice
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
```

**Result Analysis:** Returns matching tickets priced above their stadium average, such as `StadiumID = 1` tickets priced at `105.00` (Tickets #81, #131, #51, #71, etc.).

---

## 4. CTEs and Window Functions (Q12–Q13)

### Q12. Stadium Revenue Ranking (CTE + `RANK()` Window Function)

**Requirement:** Rank stadiums by valid ticket revenue and show each stadium's percentage share of total tournament revenue.

```sql
WITH StadiumRevenue AS (
    SELECT s.StadiumID, s.Name AS StadiumName,
           COUNT(t.TicketID) AS TicketsSold,
           SUM(t.PaidPrice) AS TotalRevenue
    FROM Stadium s
    JOIN Match m ON s.StadiumID = m.StadiumID
    JOIN Ticket t ON m.MatchID = t.MatchID
    WHERE t.ScanStatus <> 'Cancelled'
    GROUP BY s.StadiumID, s.Name
)
SELECT RANK() OVER (ORDER BY TotalRevenue DESC) AS RevenueRank,
       StadiumName, TicketsSold, TotalRevenue,
       ROUND(100.0 * TotalRevenue / SUM(TotalRevenue) OVER (), 2) AS PctOfTotalRevenue
FROM StadiumRevenue
ORDER BY RevenueRank;
```

**Result Analysis:** Ranks all 9 stadiums cleanly with ties: Gaddafi Stadium and Education City Stadium tie at Rank 1 (10,800.00; 14.61% each), Al Janoub and Khalifa International tie at Rank 3 (9,300.00; 12.58% each), down to Ahmad Bin Ali Stadium at Rank 9 (5,520.00; 7.47%).

---

### Q13. Running Cumulative Revenue by Match Date (`SUM() OVER`)

**Requirement:** Show each match's revenue alongside a cumulative running total ordered by match date.

```sql
WITH MatchSales AS (
    SELECT m.MatchID, m.MatchDate, SUM(t.PaidPrice) AS MatchRevenue
    FROM Match m
    JOIN Ticket t ON m.MatchID = t.MatchID
    WHERE t.ScanStatus <> 'Cancelled'
    GROUP BY m.MatchID, m.MatchDate
)
SELECT MatchID, MatchDate, MatchRevenue,
       SUM(MatchRevenue) OVER (ORDER BY MatchDate, MatchID) AS RunningTotalRevenue
FROM MatchSales
ORDER BY MatchDate, MatchID;
```

**Result Analysis:** Accumulates revenue chronologically from Match 1 (2,100.00) -> Match 2 (4,700.00) -> Match 3 (7,800.00) -> Match 4 (11,400.00) through Match 9 (24,640.00).

---

## 5. Set Operations (Q14–Q15)

### Q14. Fans With Both Scanned and Cancelled Tickets (`INTERSECT`)

**Requirement:** Find fans who appear in both the `Scanned` and `Cancelled` ticket sets.

```sql
SELECT FanID FROM Ticket WHERE ScanStatus = 'Scanned'
INTERSECT
SELECT FanID FROM Ticket WHERE ScanStatus = 'Cancelled'
ORDER BY FanID;
```

**Result Analysis:** Returns 0 rows (empty `fanid` column), confirming no single fan simultaneously holds both a Scanned and a Cancelled ticket in the seeded dataset.

---

### Q15. Combined Directory of Event People (`UNION`)

**Requirement:** Combine all fans and drivers into one unified list labeled by role with duplicates removed.

```sql
SELECT FullName AS PersonName, 'Fan' AS Role FROM Fan
UNION
SELECT Name AS PersonName, 'Driver' AS Role FROM Driver
ORDER BY Role, PersonName
LIMIT 25;
```

**Result Analysis:** Returns the unified directory sorted alphabetically by role, beginning with Drivers (Adnan Niazi, Arslan Khattak, Asif Gondal, Babar Hashmi, Faisal Virk, etc.).

---

## 6. Views (Q16–Q18)

### Q16. Security View — Gate Ticket Verification (`vw_gate_security_tickets`)

**Requirement:** Provide gate staff with ticket, fan name, block, gate status, and scan status while hiding sensitive columns such as fan `Email`.

```sql
CREATE OR REPLACE VIEW vw_gate_security_tickets AS
SELECT t.TicketID, t.MatchID, f.FullName AS FanName,
       sb.BlockName, g.GateName, g.Status AS GateStatus, t.ScanStatus
FROM Ticket t
JOIN Fan f ON t.FanID = f.FanID
JOIN Seating_Block sb ON t.BlockID = sb.BlockID
JOIN Gate g ON t.GateID = g.GateID;

SELECT * FROM vw_gate_security_tickets LIMIT 10;
```

**Result Analysis:** Returns 10 rows showing `Open` and `Maintenance` gate statuses without exposing email addresses (e.g., Ticket #1 Hira Qureshi, Gate B - South Metro, Open, Scanned). Runtime: ~1 s.

---

### Q17. Reporting View — Stadium Revenue Summary (`vw_stadium_revenue_report`)

**Requirement:** Create a reusable summary view of valid ticket counts, total revenue, and average ticket price per stadium.

```sql
CREATE OR REPLACE VIEW vw_stadium_revenue_report AS
SELECT s.StadiumID, s.Name AS StadiumName, s.City,
       COUNT(t.TicketID) AS ValidTicketsSold,
       SUM(t.PaidPrice) AS TotalRevenue,
       ROUND(AVG(t.PaidPrice), 2) AS AvgTicketPrice
FROM Stadium s
JOIN Match m ON s.StadiumID = m.StadiumID
JOIN Ticket t ON m.MatchID = t.MatchID
WHERE t.ScanStatus <> 'Cancelled'
GROUP BY s.StadiumID, s.Name, s.City;

SELECT * FROM vw_stadium_revenue_report ORDER BY TotalRevenue DESC;
```

**Result Analysis:** Displays all 9 stadiums with 60 valid tickets each, ranging from Gaddafi Stadium and Education City Stadium (10,800.00 total, 180.00 avg) to Ahmad Bin Ali Stadium (5,520.00 total, 92.00 avg).

---

### Q18. Operations View — Shuttle Dispatch Board (`vw_shuttle_dispatch`)

**Requirement:** Save the 4-table shuttle assignment join as a reusable operational view for transport managers.

```sql
CREATE OR REPLACE VIEW vw_shuttle_dispatch AS
SELECT ba.AssignID, ba.ShiftDate, d.Name AS DriverName,
       d.LicenseNumber, sb.LicensePlate, sb.MaxPassengers,
       tr.StartLocation, tr.EndLocation
FROM Bus_Assignment ba
JOIN Driver d ON ba.DriverID = d.DriverID
JOIN Shuttle_Bus sb ON ba.BusID = sb.BusID
JOIN Transport_Route tr ON ba.RouteID = tr.RouteID;

SELECT * FROM vw_shuttle_dispatch ORDER BY ShiftDate LIMIT 10;
```

**Result Analysis:** Returns 10 active dispatch rows for `2026-11-20` with driver licenses, bus plates, max passenger capacities (45–60), and route endpoints. Runtime: 1 s 53 msec.

---

## 7. Indexes & Performance Analysis (Q19–Q20)

### Q19. Composite Index on `Ticket (MatchID, ScanStatus)`

**Requirement:** Speed up filtered lookups by match and scan status on `Ticket` and verify index usage with `EXPLAIN ANALYZE`.

```sql
CREATE INDEX idx_ticket_match_status ON Ticket (MatchID, ScanStatus);

EXPLAIN ANALYZE
SELECT TicketID, FanID, PaidPrice
FROM Ticket
WHERE MatchID = 5 AND ScanStatus = 'Scanned';
```

**Result Analysis:** PostgreSQL selected `Index Scan using idx_ticket_match_status on ticket` (`cost=0.15..8.17`, Index Searches: 1, Buffers: `shared hit=6 read=1`). Execution time: `0.121 ms` (planning time: `2.208 ms`).

---

### Q20. Single-Column Index on `Bus_Assignment (ShiftDate)`

**Requirement:** Index `ShiftDate` on `Bus_Assignment` to speed up daily dispatch queries and inspect the execution plan.

```sql
CREATE INDEX idx_bus_assignment_shiftdate ON Bus_Assignment (ShiftDate);

EXPLAIN ANALYZE
SELECT AssignID, BusID, DriverID, RouteID
FROM Bus_Assignment
WHERE ShiftDate = '2026-11-21';
```

**Result Analysis:** Because `Bus_Assignment` currently holds only 45 rows (1 memory page, Buffers: `shared hit=1`), PostgreSQL's optimizer chose `Seq Scan on bus_assignment` (`cost=0.00..1.56`, Rows Removed by Filter: 25), executing in `0.053 ms` (planning time: `2.416 ms`). On larger production data, the index will avoid full table scans.