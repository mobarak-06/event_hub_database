# EventHive Event Management System

> **Database assignment submission.** EventHive is a PostgreSQL database project for managing events, users, and ticket bookings. It demonstrates relational database design, constraints, relationships, and practical SQL queries.

## Project Overview

EventHive is an event management database system built with PostgreSQL.

It stores users, events, and bookings. It supports practical operations such as finding events without booking history, identifying available tech events, displaying booking details, and calculating ticket sales and revenue.

The project demonstrates relational database concepts, including primary keys, foreign keys, constraints, table relationships, and four core SQL query techniques: JOIN, NOT EXISTS, WHERE, and GROUP BY with HAVING.

---

## Design Considerations

- The database contains three main tables: `users`, `events`, and `bookings`.
- A user can organize multiple events.
- A user can book multiple events as an attendee.
- An event can have multiple bookings from different attendees.
- The `bookings` table connects users and events and stores additional booking information.
- User roles use CHECK constraints with two allowed values: `attendee` and `organizer`.
- Booking statuses use CHECK constraints with two allowed values: `confirmed` and `cancelled`.
- The default user role is `attendee`.
- The default booking status is `confirmed`.
- Event titles are not unique because different events can have the same title.
- The same attendee can book the same event more than once.
- Event capacity must be greater than zero.
- Available seats must always remain between zero and total seats.
- New events initially have all their seats available.
- Event prices cannot be negative and support two decimal places.
- Each booking stores its original `total_price` at booking time. Later event price changes do not affect historical bookings.
- Cancelled bookings restore the corresponding available seats but remain in booking history.
- Cancelled bookings are excluded from confirmed ticket sales and revenue calculations.
- Passwords are stored as hashes, never as plain text.
- Every table has `created_at` and `updated_at` timestamps that are populated automatically. The `updated_at` value is refreshed when a record changes.
- SQL keywords are written in UPPERCASE, and table aliases are used to keep queries readable.

---

## Database Tables

### Users Table

Stores the users of the EventHive platform, including attendees and event organizers.

**Attributes:**

- `id` (Primary Key, auto-generated)
- `name` (required)
- `email` (required, unique)
- `password` (required, hashed)
- `role` (attendee or organizer, default attendee)
- `created_at` (automatically populated)
- `updated_at` (automatically populated and refreshed on updates)

### Events Table

Stores the events created and managed by organizers.

**Attributes:**

- `id` (Primary Key, auto-generated)
- `title` (required)
- `description` (required)
- `category` (required)
- `date` (required, event date and time)
- `location` (required)
- `total_seats` (required, greater than zero)
- `available_seats` (required, between zero and total seats; initially equal to total seats)
- `price` (required, zero or more, two decimal places)
- `organizer_id` (Foreign Key referencing Users)
- `created_at` (automatically populated)
- `updated_at` (automatically populated and refreshed on updates)

### Bookings Table

Stores every booking made by attendees for events.

**Attributes:**

- `id` (Primary Key, auto-generated)
- `event_id` (Foreign Key referencing Events)
- `attendee_id` (Foreign Key referencing Users)
- `tickets_booked` (required, at least one)
- `total_price` (required, stores the original booking total)
- `status` (confirmed or cancelled, default confirmed)
- `created_at` (automatically populated)
- `updated_at` (automatically populated and refreshed on updates)

---

## Table Relationships

| Relationship | Forward | Reverse | Meaning |
|---|:---:|:---:|---|
| Users → Events | 1:N | N:1 | One organizer can create multiple events. Each event belongs to one organizer. |
| Users → Bookings | 1:N | N:1 | One attendee can make multiple bookings. Each booking belongs to one attendee. |
| Events → Bookings | 1:N | N:1 | One event can have multiple bookings. Each booking belongs to one event. |
| Users ↔ Events | M:N | M:N | Users can attend multiple events, and events can have multiple attendees. The bookings table connects them and stores booking details. |

---

## ERD

[EventHive Database ERD] https://drawsql.app/teams/mobarak-hossain/diagrams/eventhive

The ERD represents the three database tables, their attributes, primary keys, foreign keys, constraints, and relationships.

It uses Crow's Foot notation to represent one-to-many relationships.

---

## queries.sql Explanation

All four queries are written in the `queries.sql` file, in order, and each query is labelled with a comment.

### Query 1: INNER JOIN

**Requirement:**

Show every booking with the attendee's name, event ID, event title, ticket quantity, original booking total, and booking status. Include cancelled bookings and order by booking ID from lowest to highest.

**Explanation:**

The bookings table is joined to events through `event_id` and to users through `attendee_id`, both using INNER JOIN.

The users table provides the attendee's name, while the events table provides the event title.

All booking statuses are included because there is no status filter in the query. This means both confirmed and cancelled bookings appear.

The result is sorted by booking ID in ascending order.

### Query 2: NOT EXISTS

**Requirement:**

Find events that have never received a booking. Return the event ID, title, and category in ascending event ID order.

**Explanation:**

The outer query starts with the events table and checks each event against the bookings table.

The inner SELECT searches for any booking associated with the current event using the condition `b.event_id = e.id`.

NOT EXISTS keeps an event only when the inner query finds no matching booking.

An event with only cancelled bookings still has booking history, so it must not appear in the result.

This query identifies events that have never received any booking, regardless of booking status.

### Query 3: WHERE

**Requirement:**

Find events in the tech category that have at least one available seat and start on or after 1 February 2027 at 09:00 in Dhaka.

Return the event ID, title, available seats, and price.

**Explanation:**

The WHERE clause uses three conditions connected with AND.

- The category must be `tech`.
- The available seats must be greater than zero.
- The event date must be on or after the fixed cutoff `2027-02-01 09:00:00+06`.

The fixed timestamp is used instead of NOW() or CURRENT_DATE because the requirement specifies a fixed date and time.

The result is sorted by event date in ascending order, followed by event ID in ascending order.

An event can still appear even if it has previous cancelled bookings, provided it has an available seat and meets the other conditions.

### Query 4: GROUP BY and HAVING

**Requirement:**

Report only events with more than two confirmed bookings. Show each qualifying event's ID, title, number of confirmed bookings, total tickets sold, and revenue from confirmed bookings.

Keep events with the same title separate. Show the highest revenue first. If two events have the same revenue, show the smaller event ID first.

**Explanation:**

The events table is joined to the bookings table using INNER JOIN.

The WHERE clause filters out cancelled bookings before grouping, keeping only confirmed bookings.

GROUP BY uses both event ID and event title. Grouping by event ID ensures that events with identical titles remain separate.

COUNT() calculates the number of confirmed bookings for each event.

SUM() calculates the total number of tickets sold using `tickets_booked`.

Another SUM() calculates the revenue using the original `total_price` stored in each booking.

HAVING filters the grouped results and keeps only events with more than two confirmed bookings.

Finally, ORDER BY sorts the results by revenue in descending order and event ID in ascending order when revenues are equal.

---

## Key Features

- Three-table relational database design using PostgreSQL.
- Primary keys and foreign keys to maintain referential integrity.
- UNIQUE, NOT NULL, DEFAULT, and CHECK constraints.
- One-to-many and many-to-many relationships.
- User roles and booking status validation.
- Event seat availability and capacity rules.
- Historical booking price preservation.
- Cancelled bookings remain part of booking history.
- Confirmed bookings are used for ticket sales and revenue reports.
- SQL queries using INNER JOIN, NOT EXISTS, WHERE, GROUP BY, HAVING, COUNT(), and SUM().
- Sorting results using ORDER BY with multiple columns.

---

## Viva Video

**Video Submission Link:**

https://drive.google.com/drive/folders/1TwmB9vVFmDIp5V_hBFugv_DweA-pCYI3?usp=sharing

Make sure the video link is publicly accessible or available to anyone with the link.

---

## Conclusion

EventHive demonstrates how a relational database can be designed for an event management system using PostgreSQL.

The project covers database design, relationships, constraints, data integrity, and practical SQL queries.

Through the four queries, it demonstrates how to retrieve related data, identify events without booking history, filter events using multiple conditions, and generate ticket sales and revenue reports using aggregate functions.

This project provides practical experience with PostgreSQL and the fundamental SQL concepts used in real-world database applications.