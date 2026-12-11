
-- Library Management System
-- File 3: 30 SQL queries (task, SQL code, result)
-- Results were produced on the test data from 02_data.sql (run date 2026-12-11)




-- BASIC SQL QUERIES (1-7)

-- Query 1. Show books published from 1940 to 1960: title in uppercase, year and number of pages. Sort by publish year.

SELECT UPPER(title) AS title_upper, publish_year, pages
FROM books
WHERE publish_year BETWEEN 1940 AND 1960
ORDER BY publish_year, title;



-- Query 2. Find readers without a phone number (NULL or empty string). Show 'not provided' instead of an empty value.

SELECT user_id, full_name, email,
       COALESCE(NULLIF(TRIM(phone), ''), 'not provided') AS phone
FROM users
WHERE role = 'reader'
  AND (phone IS NULL OR TRIM(phone) = '')
ORDER BY full_name;


-- Query 3. Show Science Fiction and Fantasy books (genre_id IN (2, 4)) with more than 250 pages and at least one available copy.

SELECT title, genre_id, pages, available_copies
FROM books
WHERE genre_id IN (2, 4)
  AND pages > 250
  AND available_copies > 0
ORDER BY pages DESC;


-- Query 4. Find authors whose last name starts with 'St' or who are from the UK (case-insensitive). Show the name as 'First LAST'.

SELECT author_id,
       CONCAT(first_name, ' ', UPPER(last_name)) AS author_name,
       country, birth_year
FROM authors
WHERE last_name LIKE 'St%'
   OR country ILIKE 'uk'
ORDER BY last_name;

-- Query 5. Get the list of unique author countries (without empty values).

SELECT DISTINCT country
FROM authors
WHERE country IS NOT NULL
ORDER BY country;


-- Query 6. Show the 5 longest books in the library.

SELECT title, pages, publish_year
FROM books
ORDER BY pages DESC
LIMIT 5;

-- Query 7. Find readers with a gmail.com email registered in 2024-2025. Show email in lowercase, phone without hyphens and registration date as DD.MM.YYYY.

SELECT full_name,
       LOWER(email)                                   AS email,
       REPLACE(COALESCE(phone, '—'), '-', '')         AS phone_digits,
       TO_CHAR(registered_at, 'DD.MM.YYYY')           AS registered
FROM users
WHERE email ILIKE '%@gmail.com'
  AND EXTRACT(YEAR FROM registered_at) IN (2024, 2025)
ORDER BY registered_at;


-- Query 8. Show the catalog: book title, genre, publisher and all authors separated by commas.

SELECT b.book_id, b.title, g.name AS genre,
       COALESCE(p.name, '—') AS publisher,
       COALESCE(STRING_AGG(a.first_name || ' ' || a.last_name, ', ' ORDER BY a.last_name), 'Unknown author') AS authors
FROM books b
JOIN genres g          ON g.genre_id = b.genre_id
LEFT JOIN publishers p ON p.publisher_id = b.publisher_id
LEFT JOIN book_authors ba ON ba.book_id = b.book_id
LEFT JOIN authors a    ON a.author_id = ba.author_id
GROUP BY b.book_id, b.title, g.name, p.name
ORDER BY b.book_id;


-- Query 9. How many titles, total copies and available copies does each genre have?

SELECT g.name AS genre,
       COUNT(b.book_id)                     AS titles,
       COALESCE(SUM(b.total_copies), 0)     AS total_copies,
       COALESCE(SUM(b.available_copies), 0) AS available_copies
FROM genres g
LEFT JOIN books b ON b.genre_id = g.genre_id
GROUP BY g.name
ORDER BY total_copies DESC;


-- Query 10. For each publisher, count books and show average pages, oldest and newest publish year.

SELECT p.name AS publisher,
       COUNT(b.book_id)        AS books,
       ROUND(AVG(b.pages))     AS avg_pages,
       MIN(b.publish_year)     AS oldest,
       MAX(b.publish_year)     AS newest
FROM publishers p
LEFT JOIN books b ON b.publisher_id = p.publisher_id
GROUP BY p.name
ORDER BY books DESC;


-- Query 11. Find the most active readers - those with 10 or more requests.

SELECT u.full_name, COUNT(l.loan_id) AS loans_count
FROM users u
JOIN loans l ON l.user_id = u.user_id
GROUP BY u.user_id, u.full_name
HAVING COUNT(l.loan_id) >= 10
ORDER BY loans_count DESC;


-- Query 12. Show authors with more than one book in the library and list those books.

SELECT a.first_name || ' ' || a.last_name AS author,
       COUNT(*) AS books_count,
       STRING_AGG(b.title, '; ' ORDER BY b.title) AS books
FROM authors a
JOIN book_authors ba ON ba.author_id = a.author_id
JOIN books b         ON b.book_id = ba.book_id
GROUP BY a.author_id, a.first_name, a.last_name
HAVING COUNT(*) > 1
ORDER BY books_count DESC, author;


-- Query 13. Total, average and maximum fine for each reader (only readers with fines).

SELECT u.full_name,
       COUNT(*) FILTER (WHERE l.fine > 0) AS fined_loans,
       SUM(l.fine)                        AS total_fine,
       ROUND(AVG(NULLIF(l.fine, 0)), 2)   AS avg_fine,
       MAX(l.fine)                        AS max_fine
FROM users u
JOIN loans l ON l.user_id = u.user_id
GROUP BY u.user_id, u.full_name
HAVING SUM(l.fine) > 0
ORDER BY total_fine DESC;


-- Query 14. How many loan records are in each status and what is their total fine?

SELECT status, COUNT(*) AS loans_count, SUM(fine) AS total_fine
FROM loans
GROUP BY status
ORDER BY loans_count DESC;


-- Query 15. Average reading time (days from issue to return) by genre. Show only genres where it is more than 12 days.

SELECT g.name AS genre,
       COUNT(*)                                    AS returned_loans,
       ROUND(AVG(l.return_date - l.issue_date), 1) AS avg_days,
       MIN(l.return_date - l.issue_date)           AS min_days,
       MAX(l.return_date - l.issue_date)           AS max_days
FROM loans l
JOIN books b  ON b.book_id = l.book_id
JOIN genres g ON g.genre_id = b.genre_id
WHERE l.status = 'returned'
GROUP BY g.name
HAVING AVG(l.return_date - l.issue_date) > 12
ORDER BY avg_days DESC;


-- Query 16. Number of requests and total fines per month in 2026.

SELECT TO_CHAR(DATE_TRUNC('month', request_date), 'YYYY-MM') AS month,
       COUNT(*)  AS loans_count,
       SUM(fine) AS fines
FROM loans
WHERE EXTRACT(YEAR FROM request_date) = 2026
GROUP BY DATE_TRUNC('month', request_date)
ORDER BY DATE_TRUNC('month', request_date);


-- Query 17. Split books by size: 'Short' (< 300 pages), 'Medium' (300-600), 'Long' (> 600) and count books in each category.

SELECT CASE
           WHEN pages < 300  THEN 'Short'
           WHEN pages <= 600 THEN 'Medium'
           ELSE 'Long'
       END AS size_category,
       COUNT(*)            AS books,
       ROUND(AVG(pages))   AS avg_pages
FROM books
GROUP BY size_category
ORDER BY avg_pages;


-- Query 18. Find books borrowed more often than the average book (subquery + CTE).

WITH book_loans AS (
    SELECT book_id, COUNT(*) AS cnt
    FROM loans
    WHERE status IN ('issued', 'returned')
    GROUP BY book_id
)
SELECT b.title, bl.cnt AS times_taken,
       (SELECT ROUND(AVG(cnt), 2) FROM book_loans) AS avg_per_book
FROM book_loans bl
JOIN books b ON b.book_id = bl.book_id
WHERE bl.cnt > (SELECT AVG(cnt) FROM book_loans)
ORDER BY times_taken DESC;


-- Query 19. Assign each reader an activity level: 'Active' (10+ loans), 'Regular' (5-9), 'Rare' (< 5).

WITH reader_stats AS (
    SELECT u.user_id, u.full_name, COUNT(l.loan_id) AS loans_count
    FROM users u
    LEFT JOIN loans l ON l.user_id = u.user_id
    WHERE u.role = 'reader'
    GROUP BY u.user_id, u.full_name
)
SELECT full_name, loans_count,
       CASE
           WHEN loans_count >= 10 THEN 'Active'
           WHEN loans_count >= 5  THEN 'Regular'
           ELSE 'Rare'
       END AS activity_level
FROM reader_stats
ORDER BY loans_count DESC;


-- Query 20. List of overdue loans as of today: reader, book, days overdue and expected fine (50 KZT per day).

SELECT u.full_name, b.title, l.issue_date, l.due_date,
       CURRENT_DATE - l.due_date          AS days_overdue,
       (CURRENT_DATE - l.due_date) * 50   AS expected_fine,
       CASE WHEN CURRENT_DATE - l.due_date > 14 THEN 'Critical' ELSE 'Remind' END AS action
FROM loans l
JOIN users u ON u.user_id = l.user_id
JOIN books b ON b.book_id = l.book_id
WHERE l.status = 'issued'
  AND l.due_date < CURRENT_DATE
ORDER BY days_overdue DESC;


-- Query 21. Compare loans by genre in 2025 and 2026 and calculate growth in percent.

WITH by_year AS (
    SELECT g.name AS genre,
           SUM(CASE WHEN EXTRACT(YEAR FROM l.request_date) = 2025 THEN 1 ELSE 0 END) AS y2025,
           SUM(CASE WHEN EXTRACT(YEAR FROM l.request_date) = 2026 THEN 1 ELSE 0 END) AS y2026
    FROM loans l
    JOIN books b  ON b.book_id = l.book_id
    JOIN genres g ON g.genre_id = b.genre_id
    GROUP BY g.name
)
SELECT genre, y2025, y2026,
       y2026 - y2025 AS difference,
       ROUND((y2026 - y2025) * 100.0 / NULLIF(y2025, 0), 1) AS growth_percent
FROM by_year
ORDER BY difference DESC;


-- Query 22. What share (%) of all loans does each genre have?

WITH genre_loans AS (
    SELECT g.name AS genre, COUNT(*) AS cnt
    FROM loans l
    JOIN books b  ON b.book_id = l.book_id
    JOIN genres g ON g.genre_id = b.genre_id
    GROUP BY g.name
),
total AS (
    SELECT SUM(cnt) AS all_cnt FROM genre_loans
)
SELECT gl.genre, gl.cnt,
       ROUND(gl.cnt * 100.0 / t.all_cnt, 1) AS share_percent
FROM genre_loans gl, total t
ORDER BY share_percent DESC;


-- Query 23. Find the most popular book in each genre.

WITH book_cnt AS (
    SELECT b.genre_id, b.title, COUNT(l.loan_id) AS cnt
    FROM books b
    JOIN loans l ON l.book_id = b.book_id
    GROUP BY b.genre_id, b.book_id, b.title
)
SELECT g.name AS genre, bc.title AS top_book, bc.cnt AS loans_count
FROM book_cnt bc
JOIN genres g ON g.genre_id = bc.genre_id
WHERE bc.cnt = (SELECT MAX(cnt) FROM book_cnt x WHERE x.genre_id = bc.genre_id)
ORDER BY loans_count DESC;


-- Query 24. Number of loans by year and genre with subtotals per year and a grand total (ROLLUP + GROUPING).

SELECT CASE WHEN GROUPING(EXTRACT(YEAR FROM l.request_date)) = 1 THEN 'TOTAL'
            ELSE EXTRACT(YEAR FROM l.request_date)::TEXT END            AS year,
       CASE WHEN GROUPING(g.name) = 1 THEN 'Year total' ELSE g.name END AS genre,
       COUNT(*) AS loans_count
FROM loans l
JOIN books b  ON b.book_id = l.book_id
JOIN genres g ON g.genre_id = b.genre_id
GROUP BY ROLLUP (EXTRACT(YEAR FROM l.request_date), g.name)
ORDER BY EXTRACT(YEAR FROM l.request_date), GROUPING(g.name), g.name;


-- Query 25. Total fines by year and quarter with subtotals (ROLLUP).

SELECT COALESCE(EXTRACT(YEAR FROM return_date)::TEXT, 'TOTAL')               AS year,
       CASE WHEN GROUPING(EXTRACT(QUARTER FROM return_date)) = 1 THEN 'Total'
            ELSE 'Q' || EXTRACT(QUARTER FROM return_date) END                  AS quarter,
       COUNT(*)  AS returned,
       SUM(fine) AS fines
FROM loans
WHERE status = 'returned'
GROUP BY ROLLUP (EXTRACT(YEAR FROM return_date), EXTRACT(QUARTER FROM return_date))
ORDER BY EXTRACT(YEAR FROM return_date), EXTRACT(QUARTER FROM return_date);


-- Query 26. Number of records by genre and loan status in all combinations (CUBE).

SELECT CASE WHEN GROUPING(g.name)   = 1 THEN 'All genres'  ELSE g.name   END AS genre,
       CASE WHEN GROUPING(l.status) = 1 THEN 'All statuses' ELSE l.status END AS status,
       COUNT(*) AS loans_count
FROM loans l
JOIN books b  ON b.book_id = l.book_id
JOIN genres g ON g.genre_id = b.genre_id
GROUP BY CUBE (g.name, l.status)
ORDER BY GROUPING(g.name), g.name, GROUPING(l.status), l.status;


-- Query 27. Number of book copies by publisher and publishing period (before 1950 / from 1950) in all combinations (CUBE).

SELECT CASE WHEN GROUPING(p.name) = 1 THEN 'All publishers' ELSE p.name END AS publisher,
       CASE WHEN GROUPING(CASE WHEN b.publish_year < 1950 THEN 'before 1950' ELSE 'from 1950' END) = 1
            THEN 'All periods'
            ELSE CASE WHEN b.publish_year < 1950 THEN 'before 1950' ELSE 'from 1950' END
       END AS period,
       SUM(b.total_copies) AS copies
FROM books b
JOIN publishers p ON p.publisher_id = b.publisher_id
GROUP BY CUBE (p.name, CASE WHEN b.publish_year < 1950 THEN 'before 1950' ELSE 'from 1950' END)
ORDER BY GROUPING(p.name), p.name, period;


-- Query 28. Number of loans by genre, by year and the grand total in one query (GROUPING SETS).

SELECT CASE WHEN GROUPING(g.name) = 1 THEN '—' ELSE g.name END                       AS genre,
       CASE WHEN GROUPING(EXTRACT(YEAR FROM l.request_date)) = 1 THEN '—'
            ELSE EXTRACT(YEAR FROM l.request_date)::TEXT END                          AS year,
       COUNT(*) AS loans_count,
       CASE WHEN GROUPING(g.name) = 0 THEN 'by genre'
            WHEN GROUPING(EXTRACT(YEAR FROM l.request_date)) = 0 THEN 'by year'
            ELSE 'grand total' END                                                     AS level
FROM loans l
JOIN books b  ON b.book_id = l.book_id
JOIN genres g ON g.genre_id = b.genre_id
GROUP BY GROUPING SETS ((g.name), (EXTRACT(YEAR FROM l.request_date)), ())
ORDER BY level, loans_count DESC;


-- Query 29. Reader statistics: loans by email domain, by registration year and the grand total (GROUPING SETS).

SELECT COALESCE(SPLIT_PART(LOWER(u.email), '@', 2), 'All domains')          AS email_domain,
       COALESCE(EXTRACT(YEAR FROM u.registered_at)::TEXT, 'All years')      AS reg_year,
       COUNT(DISTINCT u.user_id) AS readers,
       COUNT(l.loan_id)          AS loans_count
FROM users u
LEFT JOIN loans l ON l.user_id = u.user_id
WHERE u.role = 'reader'
GROUP BY GROUPING SETS ((SPLIT_PART(LOWER(u.email), '@', 2)),
                        (EXTRACT(YEAR FROM u.registered_at)),
                        ())
ORDER BY GROUPING(SPLIT_PART(LOWER(u.email), '@', 2)), email_domain, reg_year;


-- Query 30. Loans in 2026 by quarter and month with subtotals; GROUPING() shows the row level (0 - detail, 1 - quarter subtotal, 3 - grand total).

SELECT EXTRACT(QUARTER FROM request_date)                         AS quarter,
       TO_CHAR(DATE_TRUNC('month', request_date), 'Mon YYYY')     AS month,
       GROUPING(EXTRACT(QUARTER FROM request_date),
                DATE_TRUNC('month', request_date))                AS grouping_level,
       COUNT(*)                                                   AS loans_count,
       SUM(fine)                                                  AS fines
FROM loans
WHERE EXTRACT(YEAR FROM request_date) = 2026
GROUP BY ROLLUP (EXTRACT(QUARTER FROM request_date), DATE_TRUNC('month', request_date))
ORDER BY EXTRACT(QUARTER FROM request_date), DATE_TRUNC('month', request_date);

