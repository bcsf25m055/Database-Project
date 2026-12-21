# Phase 1 Proposal: Group and Project Definition

**Database Systems Semester Project**

---

## Group Details

| | |
|---|---|
| **Group Name** | Group 19 (G-19) |
| **Member 1** | Dua Gilani — Roll No: BCSF25 M055 |
| **Member 2** | Taha Bilal — Roll No: BCSF25 M001 |
| **GitHub** | https://github.com/bcsf25m055/Database-Project |

---

## Project Title

**StadiumFlow: Mega-Event Logistics & Ticketing System**

---

## Problem Statement

Hosting a massive global sporting event, like the FIFA World Cup, requires coordinating hundreds of thousands of fans across metro stations, shuttle buses, stadium gates, and ticketing systems. Currently, organizers struggle to manage this flow manually. If a shuttle bus is delayed, massive crowds build up at stadium gates. If a seating block fills up, fans are still directed towards it, causing dangerous bottlenecks. Furthermore, organizers lose out on revenue because ticket prices aren't updated quickly enough when demand is high.

This project is a database system designed to manage the chaotic relationship between transport, stadium capacity, and ticket sales. It will track real-time limits, automatically enforce crowd-control rules (like closing gates when a block is full), and adjust ticket prices dynamically to prevent chaos and ensure safety.

---

## Who Will Use This System (Stakeholders)

- **Event Organizers:** to monitor the entire event, view overall crowd flow, and check revenue.
- **Transport Managers:** to assign drivers, manage shuttle routes, and ensure buses are not overloaded.
- **Gate Security:** to scan tickets, check if a seating block is full, and close off specific entry gates if needed.
- **Vendors (Food/Merchandise):** to check their assigned stall locations and verify they are in a safe area.

---

## Why This Topic Is Important and Unique

This topic is unique because it avoids simple "management system" ideas. Instead of just storing static lists, this database manages a highly complex, moving environment. It connects human safety (crowd control) with transport logistics (bus routing) and finance (dynamic ticket pricing). The rules required to run this system are strict and mirror real-world physics: for example, a bus cannot be in two places at once, and a stadium section physically cannot hold more people than its seats. It solves a real-world problem of physical crowd safety and logistics.

---

## 3 Sample Questions the Database Should Be Able to Answer

1. **Logistics:** "Which shuttle bus route has the longest average wait time during a match, and how many buses are currently stuck in traffic?"
2. **Safety:** "Which stadium gate is currently the most congested, and what is the fastest way to redirect the crowd before the next match starts?"
3. **Finance:** "How much revenue did the food and merchandise stalls generate compared to the ticket sales for today's match?"

---

## Initial List of 10+ Possible Entities

1. Event (The overall tournament)
2. Match (Individual games within the event)
3. Stadium (The venue)
4. Seating_Block (Specific sections within the stadium)
5. Gate (Entrances/exits connecting to seating blocks)
6. Ticket (Issued to fans for specific matches and seats)
7. Fan (The attendees buying tickets)
8. Shuttle_Bus (Transport vehicles)
9. Driver (Staff driving the buses)
10. Transport_Route (The path the buses take)
11. Vendor (Food and merchandise companies)
12. Vendor_Stall (Physical locations assigned to vendors)
13. Staff_Shift (When security and transport staff are working)

---

## Optional AI-Built Application Track

**Yes.** We plan to use the optional track to build a basic dashboard. This dashboard will allow Event Organizers to view a simple, visual map of the gates (Open/Closed) and see a live list of vendor revenue.