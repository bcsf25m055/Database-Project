# Phase 4: ERD & Design Justification

**Project:** StadiumFlow: Mega-Event Logistics & Ticketing  
**Group:** G-19

---

## 1. Entity Relationship Diagram (ERD)

The diagram below uses Crow's Foot notation to show keys, cardinalities, and participation constraints. Weak entities are represented by rounded corners.

![Crow's Foot Entity Relationship Diagram for StadiumFlow](Phase-04-ERD.png)

*Figure 1: Crow's Foot Entity Relationship Diagram for StadiumFlow: Mega-Event Logistics & Ticketing.*

---

## 2. Specialization / Generalization

For this system, we implemented a **Specialization hierarchy for the Vendor entity**.

- A `Vendor` can be specialized into `Food_Vendor` (which has attributes like `Food_Type`, `Health_Permit_Number`) and `Merch_Vendor` (which has attributes like `Team_Brand`, `Product_Type`).
- We chose specialization here because food vendors have strict health and safety rules, while merchandise vendors do not. Keeping them in a single table would result in many empty (NULL) columns.

---

## 3. Design Justifications (3 Key Decisions)

### Decision 1: Separating Stadium, Seating_Block, and Gate into different tables

- **Why we did it:** A stadium is too large to be one table. By separating the blocks and gates, we can track the capacity of a specific block (e.g., North Stand) and close a specific gate without affecting the whole stadium.
- **Alternative rejected:** Putting all stadium data into one giant table. We rejected this because it would cause massive data duplication and make it impossible to track crowd flow at a specific gate.

### Decision 2: Creating a separate Bus_Assignment table

- **Why we did it:** A bus is driven by different drivers on different days, and drivers switch buses. By making `Bus_Assignment` a separate table, we can track exactly who drove which bus on which date, preventing double-booking.
- **Alternative rejected:** Putting the `DriverID` directly inside the `Shuttle_Bus` table. We rejected this because it would mean a bus could only ever have one driver assigned to it.

### Decision 3: Not storing the "Final Ticket Price" inside the Ticket table

- **Why we did it:** The ticket price changes dynamically based on sales (e.g., it goes up by 15% after 85% of seats are sold). Instead of storing the price, we calculate it using the `BasePrice` from the `Match` table. This keeps the data accurate and prevents conflicts.
- **Alternative rejected:** Storing a fixed price in the `Ticket` table. We rejected this because if the price changes, we would have to manually update hundreds of ticket rows, which causes errors.

---

## 4. Tools Used

- **draw.io** was used to generate the Crow's Foot ERD.