-- =========================================================
-- Football Ticket Booking System
-- Full SQL Solution File
-- Includes:
-- 1. Table creation
-- 2. Sample data insertion
-- 3. Required assignment queries
-- Database: PostgreSQL
-- =========================================================


-- =========================================================
-- DROP OLD TABLES IF THEY ALREADY EXIST
-- =========================================================

DROP TABLE IF EXISTS bookings;
DROP TABLE IF EXISTS matches;
DROP TABLE IF EXISTS users;


-- =========================================================
-- PART A: CREATE TABLES
-- =========================================================

-- 1. Users Table
CREATE TABLE users (
    user_id INT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    role VARCHAR(50) NOT NULL,
    phone_number VARCHAR(20)
);


-- 2. Matches Table
CREATE TABLE matches (
    match_id INT PRIMARY KEY,
    fixture VARCHAR(150) NOT NULL,
    tournament_category VARCHAR(100) NOT NULL,
    base_ticket_price DECIMAL(10,2) NOT NULL,
    match_status VARCHAR(50) NOT NULL
);


-- 3. Bookings Table
CREATE TABLE bookings (
    booking_id INT PRIMARY KEY,
    user_id INT NOT NULL,
    match_id INT NOT NULL,
    seat_number VARCHAR(20),
    payment_status VARCHAR(50),
    total_cost DECIMAL(10,2) NOT NULL,

    CONSTRAINT fk_booking_user
        FOREIGN KEY (user_id)
        REFERENCES users(user_id)
        ON DELETE CASCADE,

    CONSTRAINT fk_booking_match
        FOREIGN KEY (match_id)
        REFERENCES matches(match_id)
        ON DELETE CASCADE
);


-- =========================================================
-- PART B: INSERT SAMPLE DATA
-- =========================================================

-- Insert data into Users table
INSERT INTO users (user_id, full_name, email, role, phone_number)
VALUES
(1, 'Tanvir Rahman', 'tanvir@mail.com', 'Football Fan', '+8801711111111'),
(2, 'Asif Haque', 'asif@mail.com', 'Football Fan', '+8801722222222'),
(3, 'Sajjad Rahman', 'sajjad@mail.com', 'Ticket Manager', '+8801733333333'),
(4, 'Jannat Ara', 'jannat@mail.com', 'Football Fan', NULL);


-- Insert data into Matches table
INSERT INTO matches (match_id, fixture, tournament_category, base_ticket_price, match_status)
VALUES
(101, 'Real Madrid vs Barcelona', 'Champions League', 150, 'Available'),
(102, 'Man City vs Liverpool', 'Premier League', 120, 'Selling Fast'),
(103, 'Bayern Munich vs PSG', 'Champions League', 130, 'Available'),
(104, 'AC Milan vs Inter Milan', 'Serie A', 90, 'Sold Out'),
(105, 'Juventus vs Roma', 'Serie A', 80, 'Available');


-- Insert data into Bookings table
INSERT INTO bookings (booking_id, user_id, match_id, seat_number, payment_status, total_cost)
VALUES
(501, 1, 101, 'A-12', 'Confirmed', 150),
(502, 1, 102, 'B-04', 'Confirmed', 120),
(503, 2, 101, 'A-13', 'Confirmed', 150),
(504, 2, 101, NULL, NULL, 150),
(505, 3, 102, 'C-20', 'Pending', 120);


-- =========================================================
-- PART C: SQL QUERIES
-- =========================================================


-- =========================================================
-- Query 1:
-- Retrieve all upcoming football matches belonging to the
-- 'Champions League' where the match status is 'Available'.
-- =========================================================

SELECT 
    match_id,
    fixture,
    base_ticket_price
FROM matches
WHERE tournament_category = 'Champions League'
  AND match_status = 'Available';


-- =========================================================
-- Query 2:
-- Search for all users whose full names start with 'Tanvir'
-- or contain the phrase 'Haque' case-insensitively.
-- Concepts used: LIKE, ILIKE
-- =========================================================

SELECT 
    user_id,
    full_name,
    email
FROM users
WHERE full_name ILIKE 'Tanvir%'
   OR full_name ILIKE '%Haque%';


-- =========================================================
-- Query 3:
-- Retrieve all booking records where the payment status is
-- missing NULL, replacing the empty result with
-- 'Action Required'.
-- Concepts used: IS NULL, COALESCE
-- =========================================================

SELECT 
    booking_id,
    user_id,
    match_id,
    COALESCE(payment_status, 'Action Required') AS systematic_status
FROM bookings
WHERE payment_status IS NULL;


-- =========================================================
-- Query 4:
-- Retrieve match booking details along with the user's full
-- name and the scheduled match fixture teams.
-- Concept used: INNER JOIN
-- =========================================================

SELECT 
    b.booking_id,
    u.full_name,
    m.fixture,
    b.total_cost
FROM bookings AS b
INNER JOIN users AS u
    ON b.user_id = u.user_id
INNER JOIN matches AS m
    ON b.match_id = m.match_id
ORDER BY b.booking_id;


-- =========================================================
-- Query 5:
-- Display a comprehensive list of all users and their booking
-- IDs, ensuring that fans who have never bought a ticket are
-- still listed.
-- Concept used: LEFT JOIN
-- =========================================================

SELECT 
    u.user_id,
    u.full_name,
    b.booking_id
FROM users AS u
LEFT JOIN bookings AS b
    ON u.user_id = b.user_id
ORDER BY u.user_id, b.booking_id;


-- =========================================================
-- Query 6:
-- Find all ticket bookings where the total cost is strictly
-- higher than the average cost of all ticket bookings.
-- Concept used: Subquery with AVG()
-- =========================================================

SELECT 
    booking_id,
    match_id,
    total_cost
FROM bookings
WHERE total_cost > (
    SELECT AVG(total_cost)
    FROM bookings
)
ORDER BY booking_id;


-- =========================================================
-- Query 7:
-- Retrieve the top 2 most expensive matches sorted by base
-- ticket price, skipping the absolute highest premium match.
-- Concepts used: ORDER BY, LIMIT, OFFSET
-- =========================================================

SELECT 
    match_id,
    fixture,
    base_ticket_price
FROM matches
ORDER BY base_ticket_price DESC
LIMIT 2 OFFSET 1;


-- =========================================================
-- END OF FILE
-- =========================================================
