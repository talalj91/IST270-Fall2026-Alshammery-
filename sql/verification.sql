-- IST 270 Final Project - Starlight Cinemas-- Database verification and constraint checks-- 1. TABLE COUNTSSELECT 'locations' AS table_name, COUNT(*) AS total FROM locationsUNION ALL SELECT 'genres', COUNT(*) FROM genresUNION ALL SELECT 'movies', COUNT(*) FROM moviesUNION ALL SELECT 'customers', COUNT(*) FROM customersUNION ALL SELECT 'concession_items', COUNT(*) FROM concession_itemsUNION ALL SELECT 'auditoriums', COUNT(*) FROM auditoriumsUNION ALL SELECT 'employees', COUNT(*) FROM employeesUNION ALL SELECT 'movie_genres', COUNT(*) FROM movie_genresUNION ALL SELECT 'seats', COUNT(*) FROM seatsUNION ALL SELECT 'showtimes', COUNT(*) FROM showtimesUNION ALL SELECT 'tickets', COUNT(*) FROM ticketsUNION ALL SELECT 'sales', COUNT(*) FROM salesUNION ALL SELECT 'sale_items', COUNT(*) FROM sale_itemORDER BY table_name;-- 2. DAILY BOX OFFICE VIEWSELECT *FROM vw_daily_box_officeORDER BY show_date, location_id;-- 3. SHOWTIME OCCUPANCY VIEWSELECT *FROM vw_showtime_occupancyORDER BY showtime_id;-- 4. REUSABLE FUNCTIONSELECT    showtime_ticket_revenue(1) AS showtime_1_revenue,    showtime_ticket_revenue(5) AS showtime_5_revenue;-- 5. VERIFY AUDITORIUM CSELECT    a.auditorium_id,    a.capacity,    COUNT(s.seat_id) AS actual_seatsFROM auditoriums aLEFT JOIN seats s    ON a.audito-- 6. VERIFY TICKET SEAT AND SHOWTIME AUDITORIUM AGREEMENTSELECT    t.ticket_id,    t.seat_id,    t.showtime_idFROM tickets tJOIN seats s ON t.seat_id = s.seat_idJOIN showtimes st ON t.showtime_id = st.showtime_idWHERE s.auditorium_id <> st.auditorium_id;-- 7. VERIFY NO OVERLAPPING SHOWTIMESSELECT    s1.showtime_id AS first_showtime,    s2.showtime_id AS second_showtime,    s1.auditorium_idFROM showtimes s1JOIN showtimes s2    ON s1.auditorium_id = s2.auditorium_id   AND s1.showtime_id < s2.showtime_idJOIN movies m1 ON s1.movie_id = m1.movie_idJOIN movies m2 ON s2.movie_id = m2.movie_idWHERE    (s1.show_date + s1.start_time        < (s2.show_date + s2.start_time           + (m2.runtime_minutes * INTERVAL '1 minute'))AND    (s2.show_date + s2.start_time)        < (s1.show_date + s1.start_time           + (m1.runtime_minutes * INTERVAL '1 minute'));-- 8. VERIFY EVERY SALE HAS AT LEAST ONE SALE ITEMSELECT    s.sale_idFROM sales sLEFT JOIN sale_items si ON s.sale_id = si.sale_idWHERE si.sale_id IS NULL;-- 9. VERIFY EXPECTED SAMPLE RESULTSSELECT    showtime_id,    occupancy_percentageFROM vw_showtime_occupancyWERE showtime_id IN (1, 5)ORDER BY showtime_id;

-- IST 270 - Starlight Cinemas
-- DATABASE VERIFICATION

-- 1. TABLE COUNTS
SELECT 'locations' AS table_name, COUNT(*) AS total FROM locations
UNION ALL SELECT 'genres', COUNT(*) FROM genres
UNION ALL SELECT 'movies', COUNT(*) FROM movies
UNION ALL SELECT 'customers', COUNT(*) FROM customers
UNION ALL SELECT 'concession_items', COUNT(*) FROM concession_items
UNION ALL SELECT 'auditoriums', COUNT(*) FROM auditoriums
UNION ALL SELECT 'employees', COUNT(*) FROM employees
UNION ALL SELECT 'movie_genres', COUNT(*) FROM movie_genres
UNION ALL SELECT 'seats', COUNT(*) FROM seats
UNION ALL SELECT 'showtimes', COUNT(*) FROM showtimes
UNION ALL SELECT 'tickets', COUNT(*) FROM tickets
UNION ALL SELECT 'sales', COUNT(*) FROM sales
UNION ALL SELECT 'sale_items', COUNT(*) FROM sale_items
ORDER BY table_name;


-- 2. DAILY BOX OFFICE VIEW
SELECT *
FROM vw_daily_box_office
ORDER BY show_date, location_id, movie_id
LIMIT 10;


-- 3. SHOWTIME OCCUPANCY VIEW
SELECT *
FROM vw_showtime_occupancy
ORDER BY showtime_id
LIMIT 10;


-- 4. REUSABLE FUNCTION
SELECT showtime_ticket_revenue(1) AS showtime_1_revenue;

SELECT showtime_ticket_revenue(5) AS showtime_5_revenue;


-- 5. VERIFY AUDITORIUM CAPACITY AGAINST SEAT COUNTS
-- EXPECTED RESULT: ZERO ROWS
SELECT
    a.auditorium_id,
    a.capacity,
    COUNT(s.seat_id) AS actual_seats
FROM auditoriums a
LEFT JOIN seats s
    ON a.auditorium_id = s.auditorium_id
GROUP BY a.auditorium_id, a.capacity
HAVING a.capacity <> COUNT(s.seat_id);


-- 6. VERIFY TICKET SEAT AND SHOWTIME AUDITORIUM AGREEMENT
-- EXPECTED RESULT: ZERO ROWS
SELECT
    t.ticket_id,
    t.seat_id,
    t.showtime_id
FROM tickets t
JOIN seats s
    ON t.seat_id = s.seat_id
JOIN showtimes st
    ON t.showtime_id = st.showtime_id
WHERE s.auditorium_id <> st.auditorium_id;


-- 7. VERIFY SHOWTIMES DO NOT OVERLAP
-- EXPECTED RESULT: ZERO ROWS
WITH schedule AS (
    SELECT
        s.showtime_id,
        s.auditorium_id,
        s.show_date + s.start_time AS starts,
        s.show_date + s.start_time
            + m.runtime_minutes * INTERVAL '1 minute' AS ends
    FROM showtimes s
    JOIN movies m
        ON m.movie_id = s.movie_id
)
SELECT
    a.showtime_id,
    b.showtime_id AS conflicts_with
FROM schedule a
JOIN schedule b
    ON b.auditorium_id = a.auditorium_id
WHERE a.showtime_id < b.showtime_id
  AND a.starts < b.ends
  AND b.starts < a.ends;


-- 8. VERIFY EVERY SALE HAS AT LEAST ONE SALE ITEM
-- EXPECTED RESULT: ZERO ROWS
SELECT
    s.sale_id
FROM sales s
LEFT JOIN sale_items si
    ON s.sale_id = si.sale_id
WHERE si.sale_id IS NULL;


-- 9. CHECK EXPECTED SHOWTIME OCCUPANCY
SELECT
    showtime_id,
    tickets_sold,
    occupancy_pct
FROM vw_showtime_occupancy
WHERE showtime_id IN (1, 5)
ORDER BY showtime_id;
