
# 🎉 Smart Event Management System

## 📌 Project Overview

The **Smart Event Management System** is a database management project developed using MySQL. It is designed to manage events, venues, organizers, attendees, ticket bookings, and payments efficiently.

This project demonstrates the use of SQL queries, database relationships, triggers, joins, subqueries, aggregate functions, and window functions.

## 🎯 Project Objectives

- Manage event details and schedules.
- Store venue and organizer information.
- Maintain attendee records.
- Handle ticket booking and cancellation.
- Track payment details and payment status.
- Automatically update available seats.
- Generate event revenue and attendance reports.

## 🛠️ Technologies Used

- Database: MySQL
- Language: SQL
- Software: MySQL Workbench
- Project Type: Database Management System (DBMS)

## 🗂️ Database Tables

The project contains six main tables:

| Table Name | Description |
|---|---|
| Venues | Stores venue details, locations, and capacities. |
| Organizers | Stores organizer names and contact details. |
| Events | Stores event information, dates, prices, and seats. |
| Attendees | Stores attendee details. |
| Tickets | Manages ticket bookings and booking status. |
| Payments | Stores payment information and payment status. |

## ⚙️ Key Features

### 1. Event Management
- Add and manage events.
- Store event dates and ticket prices.
- Connect events with venues and organizers.

### 2. Ticket Booking
- Book tickets for available events.
- Manage Confirmed, Cancelled, and Pending bookings.
- Prevent duplicate bookings for the same event.

### 3. Automatic Seat Management
Uses MySQL triggers to update available seats automatically.

- `trg_ticket_insert`
- `trg_ticket_update`
- `trg_ticket_delete`

### 4. Payment Management
- Store payment amounts.
- Track successful, failed, and pending payments.
- Calculate event-wise revenue.

### 5. Reports and Analysis
- Upcoming events in Surat.
- Top 5 revenue-generating events.
- Recent ticket bookings.
- Event attendance reports.
- Total revenue calculation.
- Average, maximum, and minimum ticket prices.
- Event demand analysis.

## 📚 SQL Concepts Used

- CREATE DATABASE
- CREATE TABLE
- INSERT INTO
- UPDATE
- DELETE
- PRIMARY KEY
- FOREIGN KEY
- UNIQUE Constraint
- CHECK Constraint
- NOT NULL Constraint
- AUTO_INCREMENT
- SELECT
- WHERE
- ORDER BY
- GROUP BY
- HAVING
- DISTINCT
- LIKE
- INNER JOIN
- LEFT JOIN
- RIGHT JOIN
- FULL OUTER JOIN using UNION
- Subqueries
- Aggregate Functions
- String Functions
- Date and Time Functions
- CASE Statements
- COALESCE
- Triggers
- Window Functions
- RANK()
- UNION

## 🚀 How to Run the Project

1. Install MySQL Server and MySQL Workbench.
2. Download or clone this repository.
3. Open MySQL Workbench.
4. Open the `SMART EVENT MANAGMENT SYSTEM.sql` file.
5. Execute the complete SQL script.
6. The `event_management` database will be created automatically.
7. Run the SELECT queries to view the results and reports.

## 📁 Project Structure

```text
SMART-EVENT-MANAGEMENT-SYSTEM/
│
├── SMART EVENT MANAGMENT SYSTEM.sql
│
└── README.md
```

## 🎓 Learning Outcomes

- Learned relational database management.
- Understood primary and foreign keys.
- Practiced SQL queries and database operations.
- Learned joins and subqueries.
- Implemented triggers for automatic seat management.
- Practiced aggregate and window functions.
- Generated reports using SQL.

## 🔮 Future Enhancements

- Develop a web-based event booking system.
- Integrate online payment gateways.
- Add user authentication.
- Create an admin dashboard.
- Generate downloadable event reports.
- Add automatic booking notifications.

## 👨‍💻 Author

**Name:** Taksh Patel

**Course:** B.E. Computer Engineering

**Semester:** 1st Semester

**Project:** Smart Event Management System

**Technology:** MySQL

---

⭐ If you find this project useful, don't forget to explore the SQL queries.

**Thank You!**
