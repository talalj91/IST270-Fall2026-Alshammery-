


-- IST 270 Final Project - Part 2
-- Student: Talal Jaber Alshammery

-- Question 1
-- List all showtimes for Dune: Part Two on December 5, 2026.
SELECT
    m.title,
    s.show_date,
    s.start_time,
    s.ticket_price
FROM showtimes s
JOIN movies m ON s.movie_id = m.movie_id
WHERE m.title = 'Dune: Part Two'
  AND s.show_date = '2026-12-05'
ORDER BY s.start_time;


-- Question 2
-- Show daily ticket revenue for December 2026.
SELECT
    s.show_date,
    SUM(t.price_paid) AS daily_ticket_revenue
FROM showtimes s
JOIN tickets t ON s.showtime_id = t.showtime_id
WHERE s.show_date >= '2026-12-01'
  AND s.show_date < '2027-01-01'
GROUP BY s.show_date
ORDER BY s.show_date;


-- Question 3
-- Show the three most attended showtimes by tickets sold.
SELECT
    s.showtime_id,
    m.title,
    s.show_date,
    s.start_time,
    COUNT(t.ticket_id) AS tickets_sold
FROM showtimes s
JOIN movies m ON s.movie_id = m.movie_id
LEFT JOIN tickets t ON s.showtime_id = t.showtime_id
GROUP BY s.showtime_id, m.title, s.show_date, s.start_time
ORDER BY tickets_sold DESC, s.showtime_id
LIMIT 3;


-- Question 4
-- List movies with total ticket revenue above $20.
SELECT
    m.movie_id,
    m.title,
    SUM(t.price_paid) AS total_ticket_revenue
FROM movies m
JOIN showtimes s ON m.movie_id = s.movie_id
JOIN tickets t ON s.showtime_id = t.showtime_id
GROUP BY m.movie_id, m.title
HAVING SUM(t.price_paid) > 20
ORDER BY total_ticket_revenue DESC;


-- Question 6
-- Compute total ticket and concession spending per registered customer.
WITH ticket_spending AS (
    SELECT
        customer_id,
        SUM(price_paid) AS ticket_total
    FROM tickets
    WHERE customer_id IS NOT NULL
    GROUP BY customer_id
),
concession_spending AS (
    SELECT
        sa.customer_id,
        SUM(si.quantity * si.unit_price) AS concession_total
    FROM sales sa
    JOIN sale_items si ON sa.sale_id = si.sale_id
    WHERE sa.customer_id IS NOT NULL
    GROUP BY sa.customer_id
)
SELECT
    c.customer_id,
    c.first_name,
    c.last_name,
    COALESCE(ts.ticket_total, 0) AS ticket_spending,
    COALESCE(cs.concession_total, 0) AS concession_spending,
    COALESCE(ts.ticket_total, 0) +
    COALESCE(cs.concession_total, 0) AS total_spending
FROM customers c
LEFT JOIN ticket_spending ts ON c.customer_id = ts.customer_id
LEFT JOIN concession_spending cs ON c.customer_id = cs.customer_id
ORDER BY total_spending DESC, c.customer_id
LIMIT 5;


-- Question 8
-- Show daily ticket revenue and its running total for December 2026.
SELECT
    s.show_date,
    SUM(t.price_paid) AS daily_ticket_revenue,
    SUM(SUM(t.price_paid)) OVER (
        ORDER BY s.show_date
    ) AS running_total
FROM showtimes s
JOIN tickets t ON s.showtime_id = t.showtime_id
WHERE s.show_date >= '2026-12-01'
  AND s.show_date < '2027-01-01'
GROUP BY s.show_date
ORDER BY s.show_date;


-- Question 9
-- List registered customers who bought tickets but never made a concession purchase.
SELECT DISTINCT
    c.customer_id,
    c.first_name,
    c.last_name
FROM customers c
JOIN tickets t ON c.customer_id = t.customer_id
WHERE NOT EXISTS (
    SELECT 1
    FROM sales sa
    JOIN sale_items si ON sa.sale_id = si.sale_id
    WHERE sa.customer_id = c.customer_id
)
ORDER BY c.customer_id;


-- Question 10
-- List every showtime and any matching ticket customer_id.
SELECT
    s.showtime_id,
    s.show_date,
    s.start_time,
    t.ticket_id,
    t.customer_id
FROM showtimes s
LEFT JOIN tickets t ON s.showtime_id = t.showtime_id
ORDER BY s.showtime_id, t.ticket_id;


-- Question 12
-- Classify each showtime by occupancy.
SELECT
    s.showtime_id,
    m.title,
    s.show_date,
    COUNT(t.ticket_id) AS tickets_sold,
    a.capacity,
    ROUND(
        COUNT(t.ticket_id) * 100.0 / a.capacity, 2
    ) AS occupancy_percentage,
    CASE
        WHEN COUNT(t.ticket_id) = 0 THEN 'Empty'
        WHEN COUNT(t.ticket_id) * 1.0 / a.capacity < 0.40 THEN 'Low'
        WHEN COUNT(t.ticket_id) * 1.0 / a.capacity < 0.75 THEN 'Moderate'
        WHEN COUNT(t.ticket_id) * 1.0 / a.capacity < 1.00 THEN 'High'
        ELSE 'Sold Out'
    END AS occupancy_level
FROM showtimes s
JOIN movies m ON s.movie_id = m.movie_id
JOIN auditoriums a ON s.auditorium_id = a.auditorium_id
LEFT JOIN tickets t ON s.showtime_id = t.showtime_id
GROUP BY s.showtime_id, m.title, s.show_date, a.capacity
ORDER BY s.show_date, s.showtime_id;


-- Question 13
-- Find customers using gmail.com or whose last name starts with J.
SELECT
    customer_id,
    first_name,
    last_name,
    email
FROM customers
WHERE LOWER(COALESCE(email, '')) LIKE '%@gmail.com'
   OR LOWER(last_name) LIKE 'j%'
ORDER BY customer_id;
