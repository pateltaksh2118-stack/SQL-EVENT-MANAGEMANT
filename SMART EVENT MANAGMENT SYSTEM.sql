DROP DATABASE IF EXISTS event_management;
CREATE DATABASE event_management;
USE event_management;


CREATE TABLE Venues (
    venue_id   INT AUTO_INCREMENT PRIMARY KEY,
    venue_name VARCHAR(100) NOT NULL,
    location   VARCHAR(100) NOT NULL,          -- city name
    capacity   INT NOT NULL CHECK (capacity > 0)
);

CREATE TABLE Organizers (
    organizer_id   INT AUTO_INCREMENT PRIMARY KEY,
    organizer_name VARCHAR(100) NOT NULL,
    contact_email  VARCHAR(100),
    phone_number   VARCHAR(15)
);

CREATE TABLE Events (
    event_id        INT AUTO_INCREMENT PRIMARY KEY,
    event_name      VARCHAR(100) NOT NULL,
    event_date      DATE NOT NULL,
    venue_id        INT NOT NULL,
    organizer_id    INT NOT NULL,
    ticket_price    DECIMAL(10,2) NOT NULL CHECK (ticket_price >= 0),
    total_seats     INT NOT NULL CHECK (total_seats > 0),
    available_seats INT NOT NULL CHECK (available_seats >= 0),
    FOREIGN KEY (venue_id) REFERENCES Venues(venue_id),
    FOREIGN KEY (organizer_id) REFERENCES Organizers(organizer_id)
);

CREATE TABLE Attendees (
    attendee_id  INT AUTO_INCREMENT PRIMARY KEY,
    name         VARCHAR(100) NOT NULL,
    email        VARCHAR(100) UNIQUE,
    phone_number VARCHAR(15)
);

CREATE TABLE Tickets (
    ticket_id    INT AUTO_INCREMENT PRIMARY KEY,
    event_id     INT NOT NULL,
    attendee_id  INT NOT NULL,
    booking_date DATE NOT NULL,
    status       ENUM('Confirmed','Cancelled','Pending') NOT NULL DEFAULT 'Pending',
    -- An attendee cannot book the same event twice
    UNIQUE (event_id, attendee_id),
    FOREIGN KEY (event_id) REFERENCES Events(event_id) ON DELETE CASCADE,
    FOREIGN KEY (attendee_id) REFERENCES Attendees(attendee_id) ON DELETE CASCADE
);

CREATE TABLE Payments (
    payment_id     INT AUTO_INCREMENT PRIMARY KEY,
    ticket_id      INT NOT NULL,
    amount_paid    DECIMAL(10,2) NOT NULL CHECK (amount_paid >= 0),
    payment_status ENUM('Success','Failed','Pending') NOT NULL DEFAULT 'Pending',
    payment_date   DATETIME NOT NULL,
    FOREIGN KEY (ticket_id) REFERENCES Tickets(ticket_id) ON DELETE CASCADE
);


DELIMITER $$

CREATE TRIGGER trg_ticket_insert BEFORE INSERT ON Tickets
FOR EACH ROW
BEGIN
    IF NEW.status <> 'Cancelled' THEN
        IF (SELECT available_seats FROM Events WHERE event_id = NEW.event_id) <= 0 THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Event is fully booked';
        END IF;
        UPDATE Events SET available_seats = available_seats - 1 WHERE event_id = NEW.event_id;
    END IF;
END$$

CREATE TRIGGER trg_ticket_update BEFORE UPDATE ON Tickets
FOR EACH ROW
BEGIN
    IF OLD.status <> 'Cancelled' THEN
        UPDATE Events SET available_seats = available_seats + 1 WHERE event_id = OLD.event_id;
    END IF;
    IF NEW.status <> 'Cancelled' THEN
        IF (SELECT available_seats FROM Events WHERE event_id = NEW.event_id) <= 0 THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Event is fully booked';
        END IF;
        UPDATE Events SET available_seats = available_seats - 1 WHERE event_id = NEW.event_id;
    END IF;
END$$

CREATE TRIGGER trg_ticket_delete AFTER DELETE ON Tickets
FOR EACH ROW
BEGIN
    IF OLD.status <> 'Cancelled' THEN
        UPDATE Events SET available_seats = available_seats + 1 WHERE event_id = OLD.event_id;
    END IF;
END$$

DELIMITER ;


INSERT INTO Venues (venue_name, location, capacity) VALUES
('Indoor Stadium',      'Surat',     500),
('City Convention Hall','Ahmedabad', 300),
('Riverfront Arena',    'Surat',     200),
('Tech Park Auditorium','Mumbai',    400);

INSERT INTO Organizers (organizer_name, contact_email, phone_number) VALUES
('Bright Events', 'contact@bright.com', '9000000001'),
('Star Planners', 'hello@star.com',     '9000000002'),
('Urban Shows',   'info@urban.com',     '9000000003');

INSERT INTO Events
(event_name, event_date, venue_id, organizer_id, ticket_price, total_seats, available_seats) VALUES
('Winter Music Fest', '2026-12-27', 1, 1,  800, 10, 10),
('Startup Summit',    '2026-12-30', 2, 1, 1500,  5,  5),
('AI Conference',     '2027-01-15', 4, 1, 2000,  8,  8),
('Food Carnival',     '2027-02-10', 3, 1,  300,  6,  6),
('Comedy Night',      '2027-01-05', 3, 2,  500,  4,  4),
('Art Exhibition',    '2027-03-20', 2, 3,  200, 20, 20),
('Diwali Mela',       '2026-11-05', 1, 2,  100, 10, 10);

INSERT INTO Attendees (name, email, phone_number) VALUES
('  Aarav Shah  ', 'aarav@mail.com', '9100000001'),
('Diya Patel',     'diya@mail.com',  '9100000002'),
('Rohan Mehta   ', NULL,             '9100000003'),
('Isha Desai',     'isha@mail.com',  '9100000004'),
('   Kabir Joshi', 'kabir@mail.com', '9100000005'),
('Meera Nair',     NULL,             '9100000006'),
('Neel Trivedi',   'neel@mail.com',  '9100000007'),
('Priya Rao',      'priya@mail.com', '9100000008');

-- Booking dates are relative to today so "last 7 days" always returns rows
INSERT INTO Tickets (event_id, attendee_id, booking_date, status) VALUES
(1,1,CURDATE() - INTERVAL 20 DAY,'Confirmed'),
(1,2,CURDATE() - INTERVAL 15 DAY,'Confirmed'),
(1,3,CURDATE() - INTERVAL 3 DAY, 'Pending'),
(2,1,CURDATE() - INTERVAL 12 DAY,'Confirmed'),
(2,2,CURDATE() - INTERVAL 10 DAY,'Confirmed'),
(2,4,CURDATE() - INTERVAL 6 DAY, 'Confirmed'),
(2,5,CURDATE() - INTERVAL 2 DAY, 'Confirmed'),
(2,7,CURDATE() - INTERVAL 1 DAY, 'Confirmed'),
(3,1,CURDATE() - INTERVAL 9 DAY, 'Confirmed'),
(3,4,CURDATE() - INTERVAL 5 DAY, 'Confirmed'),
(3,6,CURDATE() - INTERVAL 4 DAY, 'Cancelled'),
(4,2,CURDATE() - INTERVAL 8 DAY, 'Confirmed'),
(5,5,CURDATE() - INTERVAL 2 DAY, 'Confirmed'),
(5,7,CURDATE(),                  'Pending'),
(5,4,CURDATE() - INTERVAL 1 DAY, 'Confirmed');

INSERT INTO Payments (ticket_id, amount_paid, payment_status, payment_date)
SELECT t.ticket_id,
       e.ticket_price,
       CASE WHEN t.ticket_id = 14 THEN 'Failed'
            WHEN t.status = 'Pending' THEN 'Pending'
            ELSE 'Success' END,
       TIMESTAMP(t.booking_date, '10:30:00')
FROM Tickets t
JOIN Events e ON e.event_id = t.event_id;


INSERT INTO Venues (venue_name, location, capacity) VALUES ('Demo Hall', 'Vadodara', 100);
SET @venue = LAST_INSERT_ID();
INSERT INTO Organizers (organizer_name, contact_email, phone_number)
VALUES ('Demo Organizer', 'demo@org.com', '9999999999');
SET @org = LAST_INSERT_ID();
INSERT INTO Events
(event_name, event_date, venue_id, organizer_id, ticket_price, total_seats, available_seats)
VALUES ('Demo Event', '2027-04-01', @venue, @org, 250, 50, 50);
SET @event = LAST_INSERT_ID();
INSERT INTO Attendees (name, email, phone_number) VALUES ('Demo User', 'demo@mail.com', '9888888888');
SET @att = LAST_INSERT_ID();
INSERT INTO Tickets (event_id, attendee_id, booking_date, status)
VALUES (@event, @att, CURDATE(), 'Pending');      -- book a ticket
SET @ticket = LAST_INSERT_ID();


SELECT * FROM Events     WHERE event_name LIKE '%Demo%';
SELECT * FROM Venues     WHERE location = 'Vadodara';
SELECT * FROM Organizers WHERE organizer_name LIKE 'Demo%';
SELECT * FROM Attendees  WHERE email = 'demo@mail.com';
SELECT * FROM Tickets    WHERE ticket_id = @ticket;


UPDATE Events     SET ticket_price = 300          WHERE event_id = @event;
UPDATE Venues     SET capacity = 150              WHERE venue_id = @venue;
UPDATE Organizers SET phone_number = '9777777777' WHERE organizer_id = @org;
UPDATE Attendees  SET name = 'Demo User Updated'  WHERE attendee_id = @att;
UPDATE Tickets    SET status = 'Confirmed'        WHERE ticket_id = @ticket;  -- modify
UPDATE Tickets    SET status = 'Cancelled'        WHERE ticket_id = @ticket;  -- cancel


DELETE FROM Tickets    WHERE ticket_id = @ticket;
DELETE FROM Attendees  WHERE attendee_id = @att;
DELETE FROM Events     WHERE event_id = @event;
DELETE FROM Organizers WHERE organizer_id = @org;
DELETE FROM Venues     WHERE venue_id = @venue;


SELECT e.event_name, e.event_date, v.venue_name, v.location
FROM Events e
JOIN Venues v ON v.venue_id = e.venue_id
WHERE v.location = 'Surat' AND e.event_date >= CURDATE()
ORDER BY e.event_date;


SELECT e.event_id, e.event_name, SUM(p.amount_paid) AS revenue
FROM Events e
JOIN Tickets t  ON t.event_id = e.event_id AND t.status <> 'Cancelled'
JOIN Payments p ON p.ticket_id = t.ticket_id AND p.payment_status = 'Success'
GROUP BY e.event_id, e.event_name
HAVING SUM(p.amount_paid) > 0
ORDER BY revenue DESC
LIMIT 5;


SELECT DISTINCT a.attendee_id, TRIM(a.name) AS name
FROM Attendees a
JOIN Tickets t ON t.attendee_id = a.attendee_id
WHERE t.booking_date >= CURDATE() - INTERVAL 7 DAY;


SELECT event_name, event_date, available_seats, total_seats
FROM Events
WHERE MONTH(event_date) = 12 AND available_seats > total_seats * 0.5;


SELECT DISTINCT a.attendee_id, TRIM(a.name) AS name
FROM Attendees a
LEFT JOIN Tickets t  ON t.attendee_id = a.attendee_id
LEFT JOIN Payments p ON p.ticket_id = t.ticket_id
WHERE t.status = 'Confirmed' OR p.payment_status = 'Pending';

SELECT event_name, available_seats
FROM Events
WHERE NOT available_seats = 0;



SELECT event_name, event_date FROM Events ORDER BY event_date ASC;


SELECT e.event_name, COUNT(t.ticket_id) AS attendees
FROM Events e
LEFT JOIN Tickets t ON t.event_id = e.event_id AND t.status = 'Confirmed'
GROUP BY e.event_id, e.event_name
ORDER BY attendees DESC;


SELECT e.event_name, COALESCE(SUM(p.amount_paid), 0) AS revenue
FROM Events e
LEFT JOIN Tickets t  ON t.event_id = e.event_id AND t.status <> 'Cancelled'
LEFT JOIN Payments p ON p.ticket_id = t.ticket_id AND p.payment_status = 'Success'
GROUP BY e.event_id, e.event_name
ORDER BY revenue DESC;


SELECT SUM(p.amount_paid) AS total_revenue
FROM Payments p
JOIN Tickets t ON t.ticket_id = p.ticket_id
WHERE p.payment_status = 'Success' AND t.status <> 'Cancelled';


SELECT e.event_name, COUNT(*) AS attendees
FROM Events e
JOIN Tickets t ON t.event_id = e.event_id
WHERE t.status = 'Confirmed'
GROUP BY e.event_id, e.event_name
ORDER BY attendees DESC
LIMIT 1;

SELECT ROUND(AVG(ticket_price), 2) AS avg_price,
       MAX(ticket_price) AS max_price,
       MIN(ticket_price) AS min_price
FROM Events;

-- =============================================================
-- 6. KEY RELATIONSHIPS
-- =============================================================
-- Rules are defined in section A:
--   * UNIQUE (event_id, attendee_id) blocks duplicate bookings.
--     To re-book a cancelled ticket, UPDATE its status.
--   * Payments.ticket_id is a FOREIGN KEY to Tickets.ticket_id.
-- To test, remove "--" and run one line (each must give an error):
-- INSERT INTO Tickets (event_id, attendee_id, booking_date) VALUES (1, 1, CURDATE());
-- INSERT INTO Payments (ticket_id, amount_paid, payment_date) VALUES (999, 100, NOW());

SELECT e.event_name, e.event_date, v.venue_name, v.location, v.capacity
FROM Events e
INNER JOIN Venues v ON v.venue_id = e.venue_id;

SELECT TRIM(a.name) AS name, t.ticket_id, t.event_id
FROM Tickets t
LEFT JOIN Payments p  ON p.ticket_id = t.ticket_id AND p.payment_status = 'Success'
LEFT JOIN Attendees a ON a.attendee_id = t.attendee_id
WHERE p.payment_id IS NULL AND t.status <> 'Cancelled';

SELECT e.event_id, e.event_name
FROM Tickets t
RIGHT JOIN Events e ON e.event_id = t.event_id AND t.status <> 'Cancelled'
WHERE t.ticket_id IS NULL;

-- 7.4 FULL OUTER JOIN: attendees who have not booked any ticket
-- MySQL has no FULL OUTER JOIN, so it is emulated with LEFT JOIN UNION RIGHT JOIN
SELECT TRIM(name) AS name
FROM (
    SELECT a.attendee_id, a.name, t.ticket_id
    FROM Attendees a LEFT JOIN Tickets t ON t.attendee_id = a.attendee_id
    UNION
    SELECT a.attendee_id, a.name, t.ticket_id
    FROM Attendees a RIGHT JOIN Tickets t ON t.attendee_id = a.attendee_id
) AS full_join
WHERE ticket_id IS NULL;

SELECT event_name, revenue
FROM (
    SELECT e.event_name, COALESCE(SUM(p.amount_paid), 0) AS revenue
    FROM Events e
    LEFT JOIN Tickets t  ON t.event_id = e.event_id AND t.status <> 'Cancelled'
    LEFT JOIN Payments p ON p.ticket_id = t.ticket_id AND p.payment_status = 'Success'
    GROUP BY e.event_id, e.event_name
) AS r
WHERE revenue > (
    SELECT SUM(p.amount_paid) / (SELECT COUNT(*) FROM Events)
    FROM Payments p
    JOIN Tickets t ON t.ticket_id = p.ticket_id
    WHERE p.payment_status = 'Success' AND t.status <> 'Cancelled'
);

SELECT TRIM(name) AS name
FROM Attendees
WHERE attendee_id IN (
    SELECT attendee_id FROM Tickets
    WHERE status <> 'Cancelled'
    GROUP BY attendee_id
    HAVING COUNT(DISTINCT event_id) > 1
);

SELECT organizer_name
FROM Organizers
WHERE organizer_id IN (
    SELECT organizer_id FROM Events
    GROUP BY organizer_id
    HAVING COUNT(*) > 3
);

SELECT MONTH(event_date) AS month_no, MONTHNAME(event_date) AS month_name,
       COUNT(*) AS total_events
FROM Events
GROUP BY MONTH(event_date), MONTHNAME(event_date)
ORDER BY month_no;

SELECT event_name, DATEDIFF(event_date, CURDATE()) AS days_remaining
FROM Events
WHERE event_date >= CURDATE()
ORDER BY days_remaining;

SELECT payment_id, DATE_FORMAT(payment_date, '%Y-%m-%d %H:%i:%s') AS formatted_date
FROM Payments;

SELECT UPPER(organizer_name) AS organizer_name FROM Organizers;

SELECT attendee_id, TRIM(name) AS clean_name FROM Attendees;

SELECT TRIM(name) AS name, COALESCE(email, 'Not Provided') AS email FROM Attendees;

SELECT e.event_name,
       COALESCE(SUM(p.amount_paid), 0) AS revenue,
       RANK() OVER (ORDER BY COALESCE(SUM(p.amount_paid), 0) DESC) AS revenue_rank
FROM Events e
LEFT JOIN Tickets t  ON t.event_id = e.event_id AND t.status <> 'Cancelled'
LEFT JOIN Payments p ON p.ticket_id = t.ticket_id AND p.payment_status = 'Success'
GROUP BY e.event_id, e.event_name;

SELECT p.payment_id, p.payment_date, p.amount_paid,
       SUM(p.amount_paid) OVER (ORDER BY p.payment_date, p.payment_id) AS cumulative_sales
FROM Payments p
JOIN Tickets t ON t.ticket_id = p.ticket_id
WHERE p.payment_status = 'Success' AND t.status <> 'Cancelled';

SELECT event_id, attendee_id, booking_date,
       COUNT(*) OVER (PARTITION BY event_id ORDER BY booking_date, ticket_id) AS running_total
FROM Tickets
WHERE status <> 'Cancelled';

SELECT event_name, available_seats, total_seats,
       CASE
           WHEN available_seats < total_seats * 0.20 THEN 'High Demand'
           WHEN available_seats <= total_seats * 0.50 THEN 'Moderate Demand'
           ELSE 'Low Demand'
       END AS demand
FROM Events;

SELECT payment_id, ticket_id,
       CASE payment_status
           WHEN 'Success' THEN 'Successful'
           WHEN 'Failed'  THEN 'Failed'
           ELSE 'Pending'
       END AS status_label
FROM Payments;