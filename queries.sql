--EventHive 
-- Database: PostgreSQL
-- Tables used: users, bookings, events

-- Query 1
-- Return the booking ID, attendee’s name, event ID, event title, ticket quantity, original booking total, and status for every booking. 
-- Include cancelled bookings and order by booking ID from lowest to highest.

SELECT
    b.id AS booking_id,
    u.name AS attendee_name,
    e.id AS event_id,
    e.title AS event_title,
    b.tickets_booked,
    b.total_price,
    b.status
FROM bookings AS b
INNER JOIN events AS e
    ON b.event_id = e.id
INNER JOIN users AS u
    ON b.attendee_id = u.id
ORDER BY b.id ASC;


-- Query 2 
-- Find events that have never received a booking. An event with only cancelled bookings still has booking history.
-- Return the event ID, title, and category in ascending event ID order.

SELECT
    e.id AS event_id,
    e.title,
    e.category
FROM events AS e
WHERE NOT EXISTS (
    SELECT 1
    FROM bookings AS b
    WHERE b.event_id = e.id
)
ORDER BY e.id ASC;


-- Query 3
-- Find events in the tech category that have at least one available seat and start on or after 1 February 2027 
--   at 09:00 in Dhaka (2027-02-01 09:00:00+06). Use this fixed cutoff even if you run the query on another day. 
--   Return the event ID, title, available seats, and price. Sort by start time, then event ID, both ascending.

 SELECT
    id AS event_id,
    title,
    available_seats,
    price
FROM events
WHERE category = 'tech'
    AND available_seats > 0
    AND date >= '2027-02-01 09:00:00+06'
ORDER BY date ASC, id ASC;


-- Query 4 
-- Report only events with more than two confirmed bookings.
--   For each qualifying event, show its ID, title, number of confirmed bookings, total tickets sold, and revenue from confirmed bookings. 
--   Keep events with the same title separate. Show the highest revenue first. 
--   If two events have the same revenue, show the smaller event ID first.

SELECT
    e.id AS event_id,
    e.title,
    COUNT(b.id) AS confirmed_bookings,
    SUM(b.tickets_booked) AS tickets_sold,
    SUM(b.total_price) AS revenue
FROM events AS e
INNER JOIN bookings AS b
    ON b.event_id = e.id
WHERE b.status = 'confirmed'
GROUP BY e.id, e.title
HAVING COUNT(b.id) > 2
ORDER BY revenue DESC, event_id ASC;








