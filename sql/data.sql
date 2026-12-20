
-- IST 270 Final Project - Starlight Cinemas
-- Load the individual CSV files while preserving source IDs.

BEGIN;

-- 1. LOCATIONS
CREATE TEMP TABLE stg_locations (
    location_id INTEGER,
    location_name TEXT,
    city TEXT
);

COPY stg_locations
FROM '/project-data/locations.csv'
WITH (FORMAT CSV, HEADER TRUE, NULL '');

INSERT INTO locations (location_id, location_name, city)
OVERRIDING SYSTEM VALUE
SELECT location_id, location_name, city
FROM stg_locations;

-- 2. GENRES
CREATE TEMP TABLE stg_genres (
    genre_id INTEGER,
    genre_name TEXT
);

COPY stg_genres
FROM '/project-data/genres.csv'
WITH (FORMAT CSV, HEADER TRUE, NULL '');

INSERT INTO genres (genre_id, genre_name)
OVERRIDING SYSTEM VALUE
SELECT genre_id, genre_name
FROM stg_genres;

-- 3. MOVIES
CREATE TEMP TABLE stg_movies (
    movie_id INTEGER,
    title TEXT,
    rating TEXT,
    runtime_minutes INTEGER,
    release_date DATE
);

COPY stg_movies
FROM '/project-data/movies.csv'
WITH (FORMAT CSV, HEADER TRUE, NULL '');

INSERT INTO movies
(movie_id, title, rating, runtime_minutes, release_date)
OVERRIDING SYSTEM VALUE
SELECT movie_id, title, rating, runtime_minutes, release_date
FROM stg_movies;

-- 4. CUSTOMERS
CREATE TEMP TABLE stg_customers (
    customer_id INTEGER,
    first_name TEXT,
    last_name TEXT,
    email TEXT,
    join_date DATE,
    loyalty_tier TEXT
);

COPY stg_customers
FROM '/project-data/customers.csv'
WITH (FORMAT CSV, HEADER TRUE, NULL '');

INSERT INTO customers
(customer_id, first_name, last_name, email, join_date, loyalty_tier)
OVERRIDING SYSTEM VALUE
SELECT customer_id, first_name, last_name, email, join_date, loyalty_tier
FROM stg_customers;

-- 5. CONCESSION ITEMS
CREATE TEMP TABLE stg_concession_items (
    item_id INTEGER,
    item_name TEXT,
    category TEXT,
    price NUMERIC(10,2),
    stock_quantity INTEGER
);

COPY stg_concession_items
FROM '/project-data/concession_items.csv'
WITH (FORMAT CSV, HEADER TRUE, NULL '');

INSERT INTO concession_items
(item_id, item_name, category, price, stock_quantity)
OVERRIDING SYSTEM VALUE
SELECT item_id, item_name, category, price, stock_quantity
FROM stg_concession_items;

-- 6. AUDITORIUMS
CREATE TEMP TABLE stg_auditoriums (
    auditorium_id INTEGER,
    location_id INTEGER,
    auditorium_name TEXT,
    capacity INTEGER
);

COPY stg_auditoriums
FROM '/project-data/auditoriums.csv'
WITH (FORMAT CSV, HEADER TRUE, NULL '');

INSERT INTO auditoriums
(auditorium_id, location_id, auditorium_name, capacity)
OVERRIDING SYSTEM VALUE
SELECT auditorium_id, location_id, auditorium_name, capacity
FROM stg_auditoriums;

-- 7. EMPLOYEES
CREATE TEMP TABLE stg_employees (
    employee_id INTEGER,
    location_id INTEGER,
    first_name TEXT,
    last_name TEXT,
    role TEXT
);

COPY stg_employees
FROM '/project-data/employees.csv'
WITH (FORMAT CSV, HEADER TRUE, NULL '');

INSERT INTO employees
(employee_id, location_id, first_name, last_name, role)
OVERRIDING SYSTEM VALUE
SELECT employee_id, location_id, first_name, last_name, role
FROM stg_employees;

-- 8. MOVIE GENRES
CREATE TEMP TABLE stg_movie_genres (
    movie_id INTEGER,
    genre_id INTEGER
);

COPY stg_movie_genres
FROM '/project-data/movie_genres.csv'
WITH (FORMAT CSV, HEADER TRUE, NULL '');

INSERT INTO movie_genres (movie_id, genre_id)
SELECT movie_id, genre_id
FROM stg_movie_genres;

-- 9. SEATS
CREATE TEMP TABLE stg_seats (
    seat_id INTEGER,
    auditorium_id INTEGER,
    row_label TEXT,
    seat_number INTEGER
);

COPY stg_seats
FROM '/project-data/seats.csv'
WITH (FORMAT CSV, HEADER TRUE, NULL '');

INSERT INTO seats
(seat_id, auditorium_id, row_label, seat_number)
OVERRIDING SYSTEM VALUE
SELECT seat_id, auditorium_id, row_label, seat_number
FROM stg_seats;

-- 10. SHOWTIMES
CREATE TEMP TABLE stg_showtimes (
    showtime_id INTEGER,
    movie_id INTEGER,
    auditorium_id INTEGER,
    show_date DATE,
    start_time TIME,
    ticket_price NUMERIC(10,2)
);

COPY stg_showtimes
FROM '/project-data/showtimes.csv'
WITH (FORMAT CSV, HEADER TRUE, NULL '');

INSERT INTO showtimes
(showtime_id, movie_id, auditorium_id, show_date, start_time, ticket_price)
OVERRIDING SYSTEM VALUE
SELECT showtime_id, movie_id, auditorium_id, show_date, start_time, ticket_price
FROM stg_showtimes;

-- 11. TICKETS
CREATE TEMP TABLE stg_tickets (
    ticket_id INTEGER,
    showtime_id INTEGER,
    seat_id INTEGER,
    customer_id INTEGER,
    price_paid NUMERIC(10,2),
    purchased_at TIMESTAMPTZ
);

COPY stg_tickets
FROM '/project-data/tickets.csv'
WITH (FORMAT CSV, HEADER TRUE, NULL '');

INSERT INTO tickets
(ticket_id, showtime_id, seat_id, customer_id, price_paid, purchased_at)
OVERRIDING SYSTEM VALUE
SELECT ticket_id, showtime_id, seat_id, customer_id, price_paid, purchased_at
FROM stg_tickets;

-- 12. SALES
CREATE TEMP TABLE stg_sales (
    sale_id INTEGER,
    customer_id INTEGER,
    employee_id INTEGER,
    sold_at TIMESTAMPTZ
);

COPY stg_sales
FROM '/project-data/sales.csv'
WITH (FORMAT CSV, HEADER TRUE, NULL '');

INSERT INTO sales
(sale_id, customer_id, employee_id, sold_at)
OVERRIDING SYSTEM VALUE
SELECT sale_id, customer_id, employee_id, sold_at
FROM stg_sales;

-- 13. SALE ITEMS
CREATE TEMP TABLE stg_sale_items (
    sale_id INTEGER,
    item_id INTEGER,
    quantity INTEGER,
    unit_price NUMERIC(10,2)
);

COPY stg_sale_items
FROM '/project-data/sale_items.csv'
WITH (FORMAT CSV, HEADER TRUE, NULL '');

INSERT INTO sale_items (sale_id, item_id, quantity, unit_price)
SELECT sale_id, item_id, quantity, unit_price
FROM stg_sale_items;

-- Reset identity sequences to the next available ID.
SELECT setval(pg_get_serial_sequence('locations','location_id'), COALESCE(MAX(location_id), 1)) FROM locations;
SELECT setval(pg_get_serial_sequence('genres','genre_id'), COALESCE(MAX(genre_id), 1)) FROM genres;
SELECT setval(pg_get_serial_sequence('movies','movie_id'), COALESCE(MAX(movie_id), 1)) FROM movies;
SELECT setval(pg_get_serial_sequence('customers','customer_id'), COALESCE(MAX(customer_id), 1)) FROM customers;
SELECT setval(pg_get_serial_sequence('concession_items','item_id'), COALESCE(MAX(item_id), 1)) FROM concession_items;
SELECT setval(pg_get_serial_sequence('auditoriums','auditorium_id'), COALESCE(MAX(auditorium_id), 1)) FROM auditoriums;
SELECT setval(pg_get_serial_sequence('employees','employee_id'), COALESCE(MAX(employee_id), 1)) FROM employees;
SELECT setval(pg_get_serial_sequence('seats','seat_id'), COALESCE(MAX(seat_id), 1)) FROM seats;
SELECT setval(pg_get_serial_sequence('showtimes','showtime_id'), COALESCE(MAX(showtime_id), 1)) FROM showtimes;
SELECT setval(pg_get_serial_sequence('tickets','ticket_id'), COALESCE(MAX(ticket_id), 1)) FROM tickets;
SELECT setval(pg_get_serial_sequence('sales','sale_id'), COALESCE(MAX(sale_id), 1)) FROM sales;

COMMIT;