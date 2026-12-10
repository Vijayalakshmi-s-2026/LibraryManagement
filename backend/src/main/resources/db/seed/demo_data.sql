-- ShelfSpace demo data
-- Run after the Flyway migrations:
--   mysql -h <host> -P <port> -u <user> -p <database> < backend/src/main/resources/db/seed/demo_data.sql
--
-- The script is re-runnable. It removes only the rows it owns:
--   * users whose e-mail ends in @demo.shelfspace.dev
--   * books with the ISBNs listed below
--   * copies whose barcode starts with DEMO-
-- Anything created by real users is left alone.
--
-- All seeded members use the password Member@12345, the same as the built-in demo member.
-- Cover artwork comes from Open Library (https://covers.openlibrary.org).

START TRANSACTION;

-- ---------- 1. Clear the previous run (children before parents) ----------

DELETE f FROM fines f
JOIN loans l       ON l.id = f.loan_id
JOIN book_copies c ON c.id = l.copy_id
WHERE c.barcode LIKE 'DEMO-%';

DELETE l FROM loans l
JOIN book_copies c ON c.id = l.copy_id
WHERE c.barcode LIKE 'DEMO-%';

DELETE FROM reservations
WHERE book_id IN (SELECT id FROM books WHERE isbn IN (
    '9780132350884','9780062316097','9780441172719','9780735211292','9780756404741',
    '9780547928227','9780451524935','9780061120084','9780743273565','9780141439518',
    '9780525559474','9780593135204','9780399590504','9781524763138','9781250301697',
    '9780735219090','9780062060624','9780316556347','9780062315007','9780374533557',
    '9780553380163','9780135957059','9781449373320','9780262046305','9780857197689',
    '9781455586691','9780807014295','9780156012195','9780747532699','9780316769488'));

DELETE FROM wishlist_items
WHERE member_id IN (SELECT id FROM users WHERE email LIKE '%@demo.shelfspace.dev')
   OR book_id IN (SELECT id FROM books WHERE isbn IN (
    '9780132350884','9780062316097','9780441172719','9780735211292','9780756404741',
    '9780547928227','9780451524935','9780061120084','9780743273565','9780141439518',
    '9780525559474','9780593135204','9780399590504','9781524763138','9781250301697',
    '9780735219090','9780062060624','9780316556347','9780062315007','9780374533557',
    '9780553380163','9780135957059','9781449373320','9780262046305','9780857197689',
    '9781455586691','9780807014295','9780156012195','9780747532699','9780316769488'));

DELETE FROM notifications
WHERE user_id IN (SELECT id FROM users WHERE email LIKE '%@demo.shelfspace.dev');

DELETE FROM refresh_tokens
WHERE user_id IN (SELECT id FROM users WHERE email LIKE '%@demo.shelfspace.dev');

-- Seeded audit rows carry a marker so they can be removed even after the rows they
-- mention (loans, fines, users) have been recreated with new ids.
DELETE FROM audit_log WHERE details LIKE '%[seed=demo]%';

DELETE FROM book_copies WHERE barcode LIKE 'DEMO-%';

DELETE FROM books WHERE isbn IN (
    '9780132350884','9780062316097','9780441172719','9780735211292','9780756404741',
    '9780547928227','9780451524935','9780061120084','9780743273565','9780141439518',
    '9780525559474','9780593135204','9780399590504','9781524763138','9781250301697',
    '9780735219090','9780062060624','9780316556347','9780062315007','9780374533557',
    '9780553380163','9780135957059','9781449373320','9780262046305','9780857197689',
    '9781455586691','9780807014295','9780156012195','9780747532699','9780316769488');

DELETE FROM users WHERE email LIKE '%@demo.shelfspace.dev';

-- ---------- 2. Staff and members (password: Member@12345) ----------

INSERT INTO users (name, email, phone, password_hash, role, membership_tier, status, token_version, created_at, updated_at) VALUES
('Lakshmi Raman',      'librarian@demo.shelfspace.dev', '9000000000', '$2a$10$l0Ug8JMhoBBMvV93sifQlebYHMPvocG/MoobjlS1IPfZ499ZmTFQe', 'ADMIN',  'FACULTY', 'ACTIVE',    0, NOW(6) - INTERVAL 400 DAY, NOW(6) - INTERVAL 400 DAY),
('Priya Nair',         'priya.nair@demo.shelfspace.dev', '9000000001', '$2a$10$uHKk07cEyzCh2HrvWzjqPO0GRLqy3v7uwKCpmgGt4Un1sEHlof38C', 'MEMBER', 'STUDENT', 'ACTIVE',    0, NOW(6) - INTERVAL 120 DAY, NOW(6) - INTERVAL 120 DAY),
('Arjun Menon',        'arjun.menon@demo.shelfspace.dev', '9000000002', '$2a$10$uHKk07cEyzCh2HrvWzjqPO0GRLqy3v7uwKCpmgGt4Un1sEHlof38C', 'MEMBER', 'FACULTY', 'ACTIVE',    0, NOW(6) - INTERVAL 210 DAY, NOW(6) - INTERVAL 210 DAY),
('Sara Iyer',          'sara.iyer@demo.shelfspace.dev', '9000000003', '$2a$10$uHKk07cEyzCh2HrvWzjqPO0GRLqy3v7uwKCpmgGt4Un1sEHlof38C', 'MEMBER', 'STUDENT', 'ACTIVE',    0, NOW(6) - INTERVAL 90 DAY, NOW(6) - INTERVAL 90 DAY),
('Rahul Verma',        'rahul.verma@demo.shelfspace.dev', '9000000004', '$2a$10$uHKk07cEyzCh2HrvWzjqPO0GRLqy3v7uwKCpmgGt4Un1sEHlof38C', 'MEMBER', 'GUEST',   'ACTIVE',    0, NOW(6) - INTERVAL 30 DAY, NOW(6) - INTERVAL 30 DAY),
('Ananya Rao',         'ananya.rao@demo.shelfspace.dev', '9000000005', '$2a$10$uHKk07cEyzCh2HrvWzjqPO0GRLqy3v7uwKCpmgGt4Un1sEHlof38C', 'MEMBER', 'STUDENT', 'ACTIVE',    0, NOW(6) - INTERVAL 60 DAY, NOW(6) - INTERVAL 60 DAY),
('Karthik Subramanian','karthik.subramanian@demo.shelfspace.dev', '9000000006', '$2a$10$uHKk07cEyzCh2HrvWzjqPO0GRLqy3v7uwKCpmgGt4Un1sEHlof38C', 'MEMBER', 'FACULTY', 'ACTIVE',    0, NOW(6) - INTERVAL 300 DAY, NOW(6) - INTERVAL 300 DAY),
('Meera Joshi',        'meera.joshi@demo.shelfspace.dev', '9000000007', '$2a$10$uHKk07cEyzCh2HrvWzjqPO0GRLqy3v7uwKCpmgGt4Un1sEHlof38C', 'MEMBER', 'STUDENT', 'ACTIVE',    0, NOW(6) - INTERVAL 45 DAY, NOW(6) - INTERVAL 45 DAY),
('Dev Patel',          'dev.patel@demo.shelfspace.dev', '9000000008', '$2a$10$uHKk07cEyzCh2HrvWzjqPO0GRLqy3v7uwKCpmgGt4Un1sEHlof38C', 'MEMBER', 'GUEST',   'SUSPENDED', 0, NOW(6) - INTERVAL 80 DAY, NOW(6) - INTERVAL 5 DAY),
('Nisha Kulkarni',     'nisha.kulkarni@demo.shelfspace.dev', '9000000009', '$2a$10$uHKk07cEyzCh2HrvWzjqPO0GRLqy3v7uwKCpmgGt4Un1sEHlof38C', 'MEMBER', 'STUDENT', 'ACTIVE',    0, NOW(6) - INTERVAL 15 DAY, NOW(6) - INTERVAL 15 DAY),
('Vikram Singh',       'vikram.singh@demo.shelfspace.dev', '9000000010', '$2a$10$uHKk07cEyzCh2HrvWzjqPO0GRLqy3v7uwKCpmgGt4Un1sEHlof38C', 'MEMBER', 'FACULTY', 'ACTIVE',    0, NOW(6) - INTERVAL 150 DAY, NOW(6) - INTERVAL 150 DAY);

-- ---------- 3. Books, with real cover artwork from Open Library ----------

INSERT INTO books (title, author, isbn, category, publication_year, replacement_cost, cover_image_url, deleted_at, created_at, updated_at) VALUES
('Clean Code',                             'Robert C. Martin',        '9780132350884', 'Technology',      2008,  899.00, 'https://covers.openlibrary.org/b/isbn/9780132350884-L.jpg', NULL, NOW(6) - INTERVAL 300 DAY, NOW(6) - INTERVAL 300 DAY),
('Sapiens',                                'Yuval Noah Harari',       '9780062316097', 'History',         2011,  699.00, 'https://covers.openlibrary.org/b/isbn/9780062316097-L.jpg', NULL, NOW(6) - INTERVAL 290 DAY, NOW(6) - INTERVAL 290 DAY),
('Dune',                                   'Frank Herbert',           '9780441172719', 'Science Fiction', 1965,  599.00, 'https://covers.openlibrary.org/b/isbn/9780441172719-L.jpg', NULL, NOW(6) - INTERVAL 280 DAY, NOW(6) - INTERVAL 280 DAY),
('Atomic Habits',                          'James Clear',             '9780735211292', 'Self-Help',       2018,  649.00, 'https://covers.openlibrary.org/b/isbn/9780735211292-L.jpg', NULL, NOW(6) - INTERVAL 270 DAY, NOW(6) - INTERVAL 270 DAY),
('The Name of the Wind',                   'Patrick Rothfuss',        '9780756404741', 'Fantasy',         2007,  549.00, 'https://covers.openlibrary.org/b/isbn/9780756404741-L.jpg', NULL, NOW(6) - INTERVAL 260 DAY, NOW(6) - INTERVAL 260 DAY),
('The Hobbit',                             'J.R.R. Tolkien',          '9780547928227', 'Fantasy',         1937,  499.00, 'https://covers.openlibrary.org/b/isbn/9780547928227-L.jpg', NULL, NOW(6) - INTERVAL 250 DAY, NOW(6) - INTERVAL 250 DAY),
('1984',                                   'George Orwell',           '9780451524935', 'Fiction',         1949,  399.00, 'https://covers.openlibrary.org/b/isbn/9780451524935-L.jpg', NULL, NOW(6) - INTERVAL 240 DAY, NOW(6) - INTERVAL 240 DAY),
('To Kill a Mockingbird',                  'Harper Lee',              '9780061120084', 'Fiction',         1960,  450.00, 'https://covers.openlibrary.org/b/isbn/9780061120084-L.jpg', NULL, NOW(6) - INTERVAL 230 DAY, NOW(6) - INTERVAL 230 DAY),
('The Great Gatsby',                       'F. Scott Fitzgerald',     '9780743273565', 'Fiction',         1925,  550.00, 'https://covers.openlibrary.org/b/isbn/9780743273565-L.jpg', NULL, NOW(6) - INTERVAL 220 DAY, NOW(6) - INTERVAL 220 DAY),
('Pride and Prejudice',                    'Jane Austen',             '9780141439518', 'Romance',         1813,  350.00, 'https://covers.openlibrary.org/b/isbn/9780141439518-L.jpg', NULL, NOW(6) - INTERVAL 210 DAY, NOW(6) - INTERVAL 210 DAY),
('The Midnight Library',                   'Matt Haig',               '9780525559474', 'Fiction',         2020,  599.00, 'https://covers.openlibrary.org/b/isbn/9780525559474-L.jpg', NULL, NOW(6) - INTERVAL 200 DAY, NOW(6) - INTERVAL 200 DAY),
('Project Hail Mary',                      'Andy Weir',               '9780593135204', 'Science Fiction', 2021,  749.00, 'https://covers.openlibrary.org/b/isbn/9780593135204-L.jpg', NULL, NOW(6) - INTERVAL 190 DAY, NOW(6) - INTERVAL 190 DAY),
('Educated',                               'Tara Westover',           '9780399590504', 'Biography',       2018,  599.00, 'https://covers.openlibrary.org/b/isbn/9780399590504-L.jpg', NULL, NOW(6) - INTERVAL 180 DAY, NOW(6) - INTERVAL 180 DAY),
('Becoming',                               'Michelle Obama',          '9781524763138', 'Biography',       2018,  799.00, 'https://covers.openlibrary.org/b/isbn/9781524763138-L.jpg', NULL, NOW(6) - INTERVAL 170 DAY, NOW(6) - INTERVAL 170 DAY),
('The Silent Patient',                     'Alex Michaelides',        '9781250301697', 'Thriller',        2019,  499.00, 'https://covers.openlibrary.org/b/isbn/9781250301697-L.jpg', NULL, NOW(6) - INTERVAL 160 DAY, NOW(6) - INTERVAL 160 DAY),
('Where the Crawdads Sing',                'Delia Owens',             '9780735219090', 'Fiction',         2018,  550.00, 'https://covers.openlibrary.org/b/isbn/9780735219090-L.jpg', NULL, NOW(6) - INTERVAL 150 DAY, NOW(6) - INTERVAL 150 DAY),
('The Song of Achilles',                   'Madeline Miller',         '9780062060624', 'Fantasy',         2011,  499.00, 'https://covers.openlibrary.org/b/isbn/9780062060624-L.jpg', NULL, NOW(6) - INTERVAL 140 DAY, NOW(6) - INTERVAL 140 DAY),
('Circe',                                  'Madeline Miller',         '9780316556347', 'Fantasy',         2018,  599.00, 'https://covers.openlibrary.org/b/isbn/9780316556347-L.jpg', NULL, NOW(6) - INTERVAL 130 DAY, NOW(6) - INTERVAL 130 DAY),
('The Alchemist',                          'Paulo Coelho',            '9780062315007', 'Fiction',         1988,  399.00, 'https://covers.openlibrary.org/b/isbn/9780062315007-L.jpg', NULL, NOW(6) - INTERVAL 120 DAY, NOW(6) - INTERVAL 120 DAY),
('Thinking, Fast and Slow',                'Daniel Kahneman',         '9780374533557', 'Psychology',      2011,  699.00, 'https://covers.openlibrary.org/b/isbn/9780374533557-L.jpg', NULL, NOW(6) - INTERVAL 110 DAY, NOW(6) - INTERVAL 110 DAY),
('A Brief History of Time',                'Stephen Hawking',         '9780553380163', 'Science',         1988,  499.00, 'https://covers.openlibrary.org/b/isbn/9780553380163-L.jpg', NULL, NOW(6) - INTERVAL 100 DAY, NOW(6) - INTERVAL 100 DAY),
('The Pragmatic Programmer',               'David Thomas, Andrew Hunt','9780135957059','Technology',      2019,  999.00, 'https://covers.openlibrary.org/b/isbn/9780135957059-L.jpg', NULL, NOW(6) - INTERVAL 95 DAY,  NOW(6) - INTERVAL 95 DAY),
('Designing Data-Intensive Applications',  'Martin Kleppmann',        '9781449373320', 'Technology',      2017, 1299.00, 'https://covers.openlibrary.org/b/isbn/9781449373320-L.jpg', NULL, NOW(6) - INTERVAL 90 DAY,  NOW(6) - INTERVAL 90 DAY),
('Introduction to Algorithms',             'Thomas H. Cormen et al.', '9780262046305', 'Technology',      2022, 1499.00, 'https://covers.openlibrary.org/b/isbn/9780262046305-L.jpg', NULL, NOW(6) - INTERVAL 85 DAY,  NOW(6) - INTERVAL 85 DAY),
('The Psychology of Money',                'Morgan Housel',           '9780857197689', 'Business',        2020,  499.00, 'https://covers.openlibrary.org/b/isbn/9780857197689-L.jpg', NULL, NOW(6) - INTERVAL 80 DAY,  NOW(6) - INTERVAL 80 DAY),
('Deep Work',                              'Cal Newport',             '9781455586691', 'Business',        2016,  499.00, 'https://covers.openlibrary.org/b/isbn/9781455586691-L.jpg', NULL, NOW(6) - INTERVAL 75 DAY,  NOW(6) - INTERVAL 75 DAY),
('Man''s Search for Meaning',              'Viktor E. Frankl',        '9780807014295', 'Philosophy',      1946,  399.00, 'https://covers.openlibrary.org/b/isbn/9780807014295-L.jpg', NULL, NOW(6) - INTERVAL 70 DAY,  NOW(6) - INTERVAL 70 DAY),
('The Little Prince',                      'Antoine de Saint-Exupéry','9780156012195', 'Children',        1943,  299.00, 'https://covers.openlibrary.org/b/isbn/9780156012195-L.jpg', NULL, NOW(6) - INTERVAL 65 DAY,  NOW(6) - INTERVAL 65 DAY),
('Harry Potter and the Philosopher''s Stone','J.K. Rowling',          '9780747532699', 'Children',        1997,  599.00, 'https://covers.openlibrary.org/b/isbn/9780747532699-L.jpg', NULL, NOW(6) - INTERVAL 60 DAY,  NOW(6) - INTERVAL 60 DAY),
('The Catcher in the Rye',                 'J.D. Salinger',           '9780316769488', 'Fiction',         1951,  450.00, 'https://covers.openlibrary.org/b/isbn/9780316769488-L.jpg', NULL, NOW(6) - INTERVAL 55 DAY,  NOW(6) - INTERVAL 55 DAY);

-- ---------- 4. Physical copies ----------
-- Barcode = DEMO-<last 6 digits of ISBN>-<copy number>

INSERT INTO book_copies (book_id, barcode, status, version, created_at, updated_at)
SELECT b.id,
       CONCAT('DEMO-', RIGHT(b.isbn, 6), '-', LPAD(n.n, 2, '0')),
       'AVAILABLE', 0, NOW(6) - INTERVAL 50 DAY, NOW(6) - INTERVAL 50 DAY
FROM books b
JOIN (
    SELECT '9780132350884' AS isbn, 3 AS copies UNION ALL
    SELECT '9780062316097', 3 UNION ALL
    SELECT '9780441172719', 3 UNION ALL
    SELECT '9780735211292', 4 UNION ALL
    SELECT '9780756404741', 2 UNION ALL
    SELECT '9780547928227', 3 UNION ALL
    SELECT '9780451524935', 3 UNION ALL
    SELECT '9780061120084', 3 UNION ALL
    SELECT '9780743273565', 2 UNION ALL
    SELECT '9780141439518', 3 UNION ALL
    SELECT '9780525559474', 2 UNION ALL
    SELECT '9780593135204', 3 UNION ALL
    SELECT '9780399590504', 2 UNION ALL
    SELECT '9781524763138', 3 UNION ALL
    SELECT '9781250301697', 2 UNION ALL
    SELECT '9780735219090', 2 UNION ALL
    SELECT '9780062060624', 2 UNION ALL
    SELECT '9780316556347', 2 UNION ALL
    SELECT '9780062315007', 3 UNION ALL
    SELECT '9780374533557', 3 UNION ALL
    SELECT '9780553380163', 2 UNION ALL
    SELECT '9780135957059', 3 UNION ALL
    SELECT '9781449373320', 3 UNION ALL
    SELECT '9780262046305', 2 UNION ALL
    SELECT '9780857197689', 3 UNION ALL
    SELECT '9781455586691', 3 UNION ALL
    SELECT '9780807014295', 2 UNION ALL
    SELECT '9780156012195', 2 UNION ALL
    SELECT '9780747532699', 4 UNION ALL
    SELECT '9780316769488', 2
) s ON s.isbn = b.isbn
JOIN (SELECT 1 AS n UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4) n
  ON n.n <= s.copies;

-- ---------- 5. Loans ----------
-- Active loans, requests, overdue items, one lost book, and returned history.

INSERT INTO loans (member_id, copy_id, status, requested_at, borrowed_at, due_date, returned_at, renew_count, approved_by, created_at, updated_at) VALUES
-- Active (ISSUED)
((SELECT id FROM users WHERE email = 'priya.nair@demo.shelfspace.dev'),
 (SELECT id FROM book_copies WHERE barcode = 'DEMO-350884-01'), 'ISSUED',
 NOW(6) - INTERVAL 6 DAY, NOW(6) - INTERVAL 6 DAY, CURDATE() + INTERVAL 8 DAY, NULL, 0,
 (SELECT id FROM users WHERE email = 'librarian@demo.shelfspace.dev'), NOW(6) - INTERVAL 6 DAY, NOW(6) - INTERVAL 6 DAY),
((SELECT id FROM users WHERE email = 'priya.nair@demo.shelfspace.dev'),
 (SELECT id FROM book_copies WHERE barcode = 'DEMO-211292-01'), 'ISSUED',
 NOW(6) - INTERVAL 2 DAY, NOW(6) - INTERVAL 2 DAY, CURDATE() + INTERVAL 12 DAY, NULL, 0,
 (SELECT id FROM users WHERE email = 'librarian@demo.shelfspace.dev'), NOW(6) - INTERVAL 2 DAY, NOW(6) - INTERVAL 2 DAY),
((SELECT id FROM users WHERE email = 'arjun.menon@demo.shelfspace.dev'),
 (SELECT id FROM book_copies WHERE barcode = 'DEMO-373320-01'), 'ISSUED',
 NOW(6) - INTERVAL 10 DAY, NOW(6) - INTERVAL 10 DAY, CURDATE() + INTERVAL 20 DAY, NULL, 1,
 (SELECT id FROM users WHERE email = 'librarian@demo.shelfspace.dev'), NOW(6) - INTERVAL 10 DAY, NOW(6) - INTERVAL 10 DAY),
((SELECT id FROM users WHERE email = 'arjun.menon@demo.shelfspace.dev'),
 (SELECT id FROM book_copies WHERE barcode = 'DEMO-957059-01'), 'ISSUED',
 NOW(6) - INTERVAL 20 DAY, NOW(6) - INTERVAL 20 DAY, CURDATE() + INTERVAL 10 DAY, NULL, 0,
 (SELECT id FROM users WHERE email = 'librarian@demo.shelfspace.dev'), NOW(6) - INTERVAL 20 DAY, NOW(6) - INTERVAL 20 DAY),
((SELECT id FROM users WHERE email = 'sara.iyer@demo.shelfspace.dev'),
 (SELECT id FROM book_copies WHERE barcode = 'DEMO-172719-01'), 'ISSUED',
 NOW(6) - INTERVAL 4 DAY, NOW(6) - INTERVAL 4 DAY, CURDATE() + INTERVAL 10 DAY, NULL, 0,
 (SELECT id FROM users WHERE email = 'librarian@demo.shelfspace.dev'), NOW(6) - INTERVAL 4 DAY, NOW(6) - INTERVAL 4 DAY),
((SELECT id FROM users WHERE email = 'ananya.rao@demo.shelfspace.dev'),
 (SELECT id FROM book_copies WHERE barcode = 'DEMO-316097-01'), 'ISSUED',
 NOW(6) - INTERVAL 1 DAY, NOW(6) - INTERVAL 1 DAY, CURDATE() + INTERVAL 13 DAY, NULL, 0,
 (SELECT id FROM users WHERE email = 'librarian@demo.shelfspace.dev'), NOW(6) - INTERVAL 1 DAY, NOW(6) - INTERVAL 1 DAY),
((SELECT id FROM users WHERE email = 'karthik.subramanian@demo.shelfspace.dev'),
 (SELECT id FROM book_copies WHERE barcode = 'DEMO-533557-01'), 'ISSUED',
 NOW(6) - INTERVAL 12 DAY, NOW(6) - INTERVAL 12 DAY, CURDATE() + INTERVAL 18 DAY, NULL, 0,
 (SELECT id FROM users WHERE email = 'librarian@demo.shelfspace.dev'), NOW(6) - INTERVAL 12 DAY, NOW(6) - INTERVAL 12 DAY),
((SELECT id FROM users WHERE email = 'meera.joshi@demo.shelfspace.dev'),
 (SELECT id FROM book_copies WHERE barcode = 'DEMO-559474-01'), 'ISSUED',
 NOW(6) - INTERVAL 3 DAY, NOW(6) - INTERVAL 3 DAY, CURDATE() + INTERVAL 11 DAY, NULL, 0,
 (SELECT id FROM users WHERE email = 'librarian@demo.shelfspace.dev'), NOW(6) - INTERVAL 3 DAY, NOW(6) - INTERVAL 3 DAY),
((SELECT id FROM users WHERE email = 'nisha.kulkarni@demo.shelfspace.dev'),
 (SELECT id FROM book_copies WHERE barcode = 'DEMO-532699-01'), 'ISSUED',
 NOW(6) - INTERVAL 5 DAY, NOW(6) - INTERVAL 5 DAY, CURDATE() + INTERVAL 9 DAY, NULL, 0,
 (SELECT id FROM users WHERE email = 'librarian@demo.shelfspace.dev'), NOW(6) - INTERVAL 5 DAY, NOW(6) - INTERVAL 5 DAY),
((SELECT id FROM users WHERE email = 'vikram.singh@demo.shelfspace.dev'),
 (SELECT id FROM book_copies WHERE barcode = 'DEMO-524935-01'), 'ISSUED',
 NOW(6) - INTERVAL 15 DAY, NOW(6) - INTERVAL 15 DAY, CURDATE() + INTERVAL 15 DAY, NULL, 2,
 (SELECT id FROM users WHERE email = 'librarian@demo.shelfspace.dev'), NOW(6) - INTERVAL 15 DAY, NOW(6) - INTERVAL 15 DAY),
((SELECT id FROM users WHERE email = 'ananya.rao@demo.shelfspace.dev'),
 (SELECT id FROM book_copies WHERE barcode = 'DEMO-135204-02'), 'ISSUED',
 NOW(6) - INTERVAL 7 DAY, NOW(6) - INTERVAL 7 DAY, CURDATE() + INTERVAL 7 DAY, NULL, 0,
 (SELECT id FROM users WHERE email = 'librarian@demo.shelfspace.dev'), NOW(6) - INTERVAL 7 DAY, NOW(6) - INTERVAL 7 DAY),
((SELECT id FROM users WHERE email = 'karthik.subramanian@demo.shelfspace.dev'),
 (SELECT id FROM book_copies WHERE barcode = 'DEMO-135204-03'), 'ISSUED',
 NOW(6) - INTERVAL 8 DAY, NOW(6) - INTERVAL 8 DAY, CURDATE() + INTERVAL 22 DAY, NULL, 0,
 (SELECT id FROM users WHERE email = 'librarian@demo.shelfspace.dev'), NOW(6) - INTERVAL 8 DAY, NOW(6) - INTERVAL 8 DAY),
-- Overdue (still out)
((SELECT id FROM users WHERE email = 'rahul.verma@demo.shelfspace.dev'),
 (SELECT id FROM book_copies WHERE barcode = 'DEMO-315007-01'), 'OVERDUE',
 NOW(6) - INTERVAL 18 DAY, NOW(6) - INTERVAL 18 DAY, CURDATE() - INTERVAL 11 DAY, NULL, 1,
 (SELECT id FROM users WHERE email = 'librarian@demo.shelfspace.dev'), NOW(6) - INTERVAL 18 DAY, NOW(6) - INTERVAL 18 DAY),
((SELECT id FROM users WHERE email = 'meera.joshi@demo.shelfspace.dev'),
 (SELECT id FROM book_copies WHERE barcode = 'DEMO-301697-01'), 'OVERDUE',
 NOW(6) - INTERVAL 20 DAY, NOW(6) - INTERVAL 20 DAY, CURDATE() - INTERVAL 6 DAY, NULL, 0,
 (SELECT id FROM users WHERE email = 'librarian@demo.shelfspace.dev'), NOW(6) - INTERVAL 20 DAY, NOW(6) - INTERVAL 20 DAY),
((SELECT id FROM users WHERE email = 'dev.patel@demo.shelfspace.dev'),
 (SELECT id FROM book_copies WHERE barcode = 'DEMO-586691-01'), 'OVERDUE',
 NOW(6) - INTERVAL 10 DAY, NOW(6) - INTERVAL 10 DAY, CURDATE() - INTERVAL 3 DAY, NULL, 0,
 (SELECT id FROM users WHERE email = 'librarian@demo.shelfspace.dev'), NOW(6) - INTERVAL 10 DAY, NOW(6) - INTERVAL 10 DAY),
((SELECT id FROM users WHERE email = 'sara.iyer@demo.shelfspace.dev'),
 (SELECT id FROM book_copies WHERE barcode = 'DEMO-120084-01'), 'OVERDUE',
 NOW(6) - INTERVAL 20 DAY, NOW(6) - INTERVAL 20 DAY, CURDATE() - INTERVAL 6 DAY, NULL, 0,
 (SELECT id FROM users WHERE email = 'librarian@demo.shelfspace.dev'), NOW(6) - INTERVAL 20 DAY, NOW(6) - INTERVAL 20 DAY),
((SELECT id FROM users WHERE email = 'ananya.rao@demo.shelfspace.dev'),
 (SELECT id FROM book_copies WHERE barcode = 'DEMO-060624-01'), 'OVERDUE',
 NOW(6) - INTERVAL 19 DAY, NOW(6) - INTERVAL 19 DAY, CURDATE() - INTERVAL 5 DAY, NULL, 1,
 (SELECT id FROM users WHERE email = 'librarian@demo.shelfspace.dev'), NOW(6) - INTERVAL 19 DAY, NOW(6) - INTERVAL 19 DAY),
-- Lost
((SELECT id FROM users WHERE email = 'rahul.verma@demo.shelfspace.dev'),
 (SELECT id FROM book_copies WHERE barcode = 'DEMO-273565-01'), 'LOST',
 NOW(6) - INTERVAL 55 DAY, NOW(6) - INTERVAL 55 DAY, CURDATE() - INTERVAL 48 DAY, NULL, 0,
 (SELECT id FROM users WHERE email = 'librarian@demo.shelfspace.dev'), NOW(6) - INTERVAL 55 DAY, NOW(6) - INTERVAL 55 DAY),
-- Waiting for a librarian to approve
((SELECT id FROM users WHERE email = 'priya.nair@demo.shelfspace.dev'),
 (SELECT id FROM book_copies WHERE barcode = 'DEMO-135204-01'), 'REQUESTED',
 NOW(6) - INTERVAL 2 HOUR, NULL, NULL, NULL, 0, NULL, NOW(6) - INTERVAL 2 HOUR, NOW(6) - INTERVAL 2 HOUR),
((SELECT id FROM users WHERE email = 'nisha.kulkarni@demo.shelfspace.dev'),
 (SELECT id FROM book_copies WHERE barcode = 'DEMO-219090-01'), 'REQUESTED',
 NOW(6) - INTERVAL 1 DAY, NULL, NULL, NULL, 0, NULL, NOW(6) - INTERVAL 1 DAY, NOW(6) - INTERVAL 1 DAY),
((SELECT id FROM users WHERE email = 'vikram.singh@demo.shelfspace.dev'),
 (SELECT id FROM book_copies WHERE barcode = 'DEMO-763138-01'), 'REQUESTED',
 NOW(6) - INTERVAL 5 HOUR, NULL, NULL, NULL, 0, NULL, NOW(6) - INTERVAL 5 HOUR, NOW(6) - INTERVAL 5 HOUR),
-- Returned history
((SELECT id FROM users WHERE email = 'priya.nair@demo.shelfspace.dev'),
 (SELECT id FROM book_copies WHERE barcode = 'DEMO-928227-01'), 'RETURNED',
 NOW(6) - INTERVAL 44 DAY, NOW(6) - INTERVAL 40 DAY, CURDATE() - INTERVAL 26 DAY, NOW(6) - INTERVAL 28 DAY, 0,
 (SELECT id FROM users WHERE email = 'librarian@demo.shelfspace.dev'), NOW(6) - INTERVAL 44 DAY, NOW(6) - INTERVAL 28 DAY),
((SELECT id FROM users WHERE email = 'arjun.menon@demo.shelfspace.dev'),
 (SELECT id FROM book_copies WHERE barcode = 'DEMO-046305-01'), 'RETURNED',
 NOW(6) - INTERVAL 64 DAY, NOW(6) - INTERVAL 60 DAY, CURDATE() - INTERVAL 30 DAY, NOW(6) - INTERVAL 26 DAY, 0,
 (SELECT id FROM users WHERE email = 'librarian@demo.shelfspace.dev'), NOW(6) - INTERVAL 64 DAY, NOW(6) - INTERVAL 26 DAY),
((SELECT id FROM users WHERE email = 'sara.iyer@demo.shelfspace.dev'),
 (SELECT id FROM book_copies WHERE barcode = 'DEMO-439518-01'), 'RETURNED',
 NOW(6) - INTERVAL 54 DAY, NOW(6) - INTERVAL 50 DAY, CURDATE() - INTERVAL 36 DAY, NOW(6) - INTERVAL 35 DAY, 0,
 (SELECT id FROM users WHERE email = 'librarian@demo.shelfspace.dev'), NOW(6) - INTERVAL 54 DAY, NOW(6) - INTERVAL 35 DAY),
((SELECT id FROM users WHERE email = 'rahul.verma@demo.shelfspace.dev'),
 (SELECT id FROM book_copies WHERE barcode = 'DEMO-012195-01'), 'RETURNED',
 NOW(6) - INTERVAL 34 DAY, NOW(6) - INTERVAL 30 DAY, CURDATE() - INTERVAL 23 DAY, NOW(6) - INTERVAL 21 DAY, 0,
 (SELECT id FROM users WHERE email = 'librarian@demo.shelfspace.dev'), NOW(6) - INTERVAL 34 DAY, NOW(6) - INTERVAL 21 DAY),
((SELECT id FROM users WHERE email = 'ananya.rao@demo.shelfspace.dev'),
 (SELECT id FROM book_copies WHERE barcode = 'DEMO-590504-01'), 'RETURNED',
 NOW(6) - INTERVAL 49 DAY, NOW(6) - INTERVAL 45 DAY, CURDATE() - INTERVAL 31 DAY, NOW(6) - INTERVAL 29 DAY, 0,
 (SELECT id FROM users WHERE email = 'librarian@demo.shelfspace.dev'), NOW(6) - INTERVAL 49 DAY, NOW(6) - INTERVAL 29 DAY),
((SELECT id FROM users WHERE email = 'vikram.singh@demo.shelfspace.dev'),
 (SELECT id FROM book_copies WHERE barcode = 'DEMO-380163-01'), 'RETURNED',
 NOW(6) - INTERVAL 74 DAY, NOW(6) - INTERVAL 70 DAY, CURDATE() - INTERVAL 40 DAY, NOW(6) - INTERVAL 38 DAY, 0,
 (SELECT id FROM users WHERE email = 'librarian@demo.shelfspace.dev'), NOW(6) - INTERVAL 74 DAY, NOW(6) - INTERVAL 38 DAY),
((SELECT id FROM users WHERE email = 'nisha.kulkarni@demo.shelfspace.dev'),
 (SELECT id FROM book_copies WHERE barcode = 'DEMO-556347-01'), 'RETURNED',
 NOW(6) - INTERVAL 39 DAY, NOW(6) - INTERVAL 35 DAY, CURDATE() - INTERVAL 21 DAY, NOW(6) - INTERVAL 18 DAY, 0,
 (SELECT id FROM users WHERE email = 'librarian@demo.shelfspace.dev'), NOW(6) - INTERVAL 39 DAY, NOW(6) - INTERVAL 18 DAY),
((SELECT id FROM users WHERE email = 'karthik.subramanian@demo.shelfspace.dev'),
 (SELECT id FROM book_copies WHERE barcode = 'DEMO-014295-01'), 'RETURNED',
 NOW(6) - INTERVAL 84 DAY, NOW(6) - INTERVAL 80 DAY, CURDATE() - INTERVAL 50 DAY, NOW(6) - INTERVAL 47 DAY, 1,
 (SELECT id FROM users WHERE email = 'librarian@demo.shelfspace.dev'), NOW(6) - INTERVAL 84 DAY, NOW(6) - INTERVAL 47 DAY),
((SELECT id FROM users WHERE email = 'meera.joshi@demo.shelfspace.dev'),
 (SELECT id FROM book_copies WHERE barcode = 'DEMO-769488-01'), 'RETURNED',
 NOW(6) - INTERVAL 29 DAY, NOW(6) - INTERVAL 25 DAY, CURDATE() - INTERVAL 11 DAY, NOW(6) - INTERVAL 9 DAY, 0,
 (SELECT id FROM users WHERE email = 'librarian@demo.shelfspace.dev'), NOW(6) - INTERVAL 29 DAY, NOW(6) - INTERVAL 9 DAY),
((SELECT id FROM users WHERE email = 'dev.patel@demo.shelfspace.dev'),
 (SELECT id FROM book_copies WHERE barcode = 'DEMO-439518-02'), 'RETURNED',
 NOW(6) - INTERVAL 32 DAY, NOW(6) - INTERVAL 28 DAY, CURDATE() - INTERVAL 21 DAY, NOW(6) - INTERVAL 20 DAY, 0,
 (SELECT id FROM users WHERE email = 'librarian@demo.shelfspace.dev'), NOW(6) - INTERVAL 32 DAY, NOW(6) - INTERVAL 20 DAY),
-- Cancelled and rejected requests (copies were released)
((SELECT id FROM users WHERE email = 'priya.nair@demo.shelfspace.dev'),
 (SELECT id FROM book_copies WHERE barcode = 'DEMO-769488-02'), 'CANCELLED',
 NOW(6) - INTERVAL 12 DAY, NULL, NULL, NULL, 0, NULL, NOW(6) - INTERVAL 12 DAY, NOW(6) - INTERVAL 12 DAY),
((SELECT id FROM users WHERE email = 'nisha.kulkarni@demo.shelfspace.dev'),
 (SELECT id FROM book_copies WHERE barcode = 'DEMO-315007-02'), 'REJECTED',
 NOW(6) - INTERVAL 7 DAY, NULL, NULL, NULL, 0,
 (SELECT id FROM users WHERE email = 'librarian@demo.shelfspace.dev'), NOW(6) - INTERVAL 7 DAY, NOW(6) - INTERVAL 7 DAY);

-- Copies reflect their current loan state.
UPDATE book_copies c
JOIN loans l ON l.copy_id = c.id
SET c.status = CASE l.status
        WHEN 'ISSUED'    THEN 'BORROWED'
        WHEN 'OVERDUE'   THEN 'BORROWED'
        WHEN 'REQUESTED' THEN 'ON_HOLD'
        WHEN 'LOST'      THEN 'LOST'
        ELSE c.status
    END
WHERE c.barcode LIKE 'DEMO-%'
  AND l.status IN ('ISSUED', 'OVERDUE', 'REQUESTED', 'LOST');

-- ---------- 6. Reservations ----------

INSERT INTO reservations (member_id, book_id, status, held_copy_id, expires_at, created_at, updated_at) VALUES
-- Two people waiting for Project Hail Mary (all copies are out or on hold)
((SELECT id FROM users WHERE email = 'rahul.verma@demo.shelfspace.dev'),
 (SELECT id FROM books WHERE isbn = '9780593135204'), 'WAITING', NULL, NULL,
 NOW(6) - INTERVAL 2 DAY, NOW(6) - INTERVAL 2 DAY),
((SELECT id FROM users WHERE email = 'arjun.menon@demo.shelfspace.dev'),
 (SELECT id FROM books WHERE isbn = '9780593135204'), 'WAITING', NULL, NULL,
 NOW(6) - INTERVAL 1 DAY, NOW(6) - INTERVAL 1 DAY),
-- A copy of The Midnight Library is being held for Sara until tomorrow
((SELECT id FROM users WHERE email = 'sara.iyer@demo.shelfspace.dev'),
 (SELECT id FROM books WHERE isbn = '9780525559474'), 'READY',
 (SELECT id FROM book_copies WHERE barcode = 'DEMO-559474-02'), NOW(6) + INTERVAL 36 HOUR,
 NOW(6) - INTERVAL 12 HOUR, NOW(6) - INTERVAL 12 HOUR),
-- History
((SELECT id FROM users WHERE email = 'arjun.menon@demo.shelfspace.dev'),
 (SELECT id FROM books WHERE isbn = '9780132350884'), 'FULFILLED', NULL, NULL,
 NOW(6) - INTERVAL 40 DAY, NOW(6) - INTERVAL 34 DAY),
((SELECT id FROM users WHERE email = 'meera.joshi@demo.shelfspace.dev'),
 (SELECT id FROM books WHERE isbn = '9781250301697'), 'EXPIRED', NULL, NOW(6) - INTERVAL 8 DAY,
 NOW(6) - INTERVAL 11 DAY, NOW(6) - INTERVAL 8 DAY),
((SELECT id FROM users WHERE email = 'nisha.kulkarni@demo.shelfspace.dev'),
 (SELECT id FROM books WHERE isbn = '9781524763138'), 'CANCELLED', NULL, NULL,
 NOW(6) - INTERVAL 9 DAY, NOW(6) - INTERVAL 9 DAY);

UPDATE book_copies c
JOIN reservations r ON r.held_copy_id = c.id
SET c.status = 'ON_HOLD'
WHERE r.status = 'READY' AND c.barcode LIKE 'DEMO-%';

-- One damaged copy, withdrawn from the shelf.
UPDATE book_copies SET status = 'DAMAGED', updated_at = NOW(6) - INTERVAL 4 DAY
WHERE barcode = 'DEMO-928227-03';

-- ---------- 7. Fines ----------

-- Unpaid overdue fines on loans that are still out.
INSERT INTO fines (loan_id, amount, reason, status, paid_at, waived_by, note, created_at, updated_at)
SELECT l.id, 220.00, 'OVERDUE', 'UNPAID', NULL, NULL, NULL, NOW(6) - INTERVAL 1 DAY, NOW(6) - INTERVAL 1 DAY
FROM loans l JOIN book_copies c ON c.id = l.copy_id
JOIN users u ON u.id = l.member_id
WHERE c.barcode = 'DEMO-315007-01' AND u.email = 'rahul.verma@demo.shelfspace.dev' AND l.status = 'OVERDUE';

INSERT INTO fines (loan_id, amount, reason, status, paid_at, waived_by, note, created_at, updated_at)
SELECT l.id, 60.00, 'OVERDUE', 'UNPAID', NULL, NULL, NULL, NOW(6) - INTERVAL 2 DAY, NOW(6) - INTERVAL 2 DAY
FROM loans l JOIN book_copies c ON c.id = l.copy_id
JOIN users u ON u.id = l.member_id
WHERE c.barcode = 'DEMO-301697-01' AND u.email = 'meera.joshi@demo.shelfspace.dev' AND l.status = 'OVERDUE';

INSERT INTO fines (loan_id, amount, reason, status, paid_at, waived_by, note, created_at, updated_at)
SELECT l.id, 60.00, 'OVERDUE', 'UNPAID', NULL, NULL, NULL, NOW(6) - INTERVAL 3 DAY, NOW(6) - INTERVAL 3 DAY
FROM loans l JOIN book_copies c ON c.id = l.copy_id
JOIN users u ON u.id = l.member_id
WHERE c.barcode = 'DEMO-586691-01' AND u.email = 'dev.patel@demo.shelfspace.dev' AND l.status = 'OVERDUE';

INSERT INTO fines (loan_id, amount, reason, status, paid_at, waived_by, note, created_at, updated_at)
SELECT l.id, 60.00, 'OVERDUE', 'PAID', NOW(6) - INTERVAL 2 DAY, NULL, NULL, NOW(6) - INTERVAL 6 DAY, NOW(6) - INTERVAL 2 DAY
FROM loans l JOIN book_copies c ON c.id = l.copy_id
JOIN users u ON u.id = l.member_id
WHERE c.barcode = 'DEMO-120084-01' AND u.email = 'sara.iyer@demo.shelfspace.dev' AND l.status = 'OVERDUE';

INSERT INTO fines (loan_id, amount, reason, status, paid_at, waived_by, note, created_at, updated_at)
SELECT l.id, 50.00, 'OVERDUE', 'WAIVED', NULL,
       (SELECT id FROM users WHERE email = 'librarian@demo.shelfspace.dev'),
       'First late return - goodwill waiver', NOW(6) - INTERVAL 5 DAY, NOW(6) - INTERVAL 4 DAY
FROM loans l JOIN book_copies c ON c.id = l.copy_id
JOIN users u ON u.id = l.member_id
WHERE c.barcode = 'DEMO-060624-01' AND u.email = 'ananya.rao@demo.shelfspace.dev' AND l.status = 'OVERDUE';

-- Lost book: capped overdue fine plus the replacement cost.
INSERT INTO fines (loan_id, amount, reason, status, paid_at, waived_by, note, created_at, updated_at)
SELECT l.id, 500.00, 'OVERDUE', 'UNPAID', NULL, NULL, NULL, NOW(6) - INTERVAL 48 DAY, NOW(6) - INTERVAL 48 DAY
FROM loans l JOIN book_copies c ON c.id = l.copy_id
JOIN users u ON u.id = l.member_id
WHERE c.barcode = 'DEMO-273565-01' AND u.email = 'rahul.verma@demo.shelfspace.dev' AND l.status = 'LOST';

INSERT INTO fines (loan_id, amount, reason, status, paid_at, waived_by, note, created_at, updated_at)
SELECT l.id, 550.00, 'LOST', 'UNPAID', NULL, NULL, 'Replacement cost charged when the book was reported lost', NOW(6) - INTERVAL 48 DAY, NOW(6) - INTERVAL 48 DAY
FROM loans l JOIN book_copies c ON c.id = l.copy_id
JOIN users u ON u.id = l.member_id
WHERE c.barcode = 'DEMO-273565-01' AND u.email = 'rahul.verma@demo.shelfspace.dev' AND l.status = 'LOST';

-- Fines already settled on returned loans.
INSERT INTO fines (loan_id, amount, reason, status, paid_at, waived_by, note, created_at, updated_at)
SELECT l.id, 20.00, 'OVERDUE', 'PAID', NOW(6) - INTERVAL 25 DAY, NULL, NULL, NOW(6) - INTERVAL 30 DAY, NOW(6) - INTERVAL 25 DAY
FROM loans l JOIN book_copies c ON c.id = l.copy_id
JOIN users u ON u.id = l.member_id
WHERE c.barcode = 'DEMO-046305-01' AND u.email = 'arjun.menon@demo.shelfspace.dev' AND l.status = 'RETURNED';

INSERT INTO fines (loan_id, amount, reason, status, paid_at, waived_by, note, created_at, updated_at)
SELECT l.id, 10.00, 'OVERDUE', 'PAID', NOW(6) - INTERVAL 34 DAY, NULL, NULL, NOW(6) - INTERVAL 36 DAY, NOW(6) - INTERVAL 34 DAY
FROM loans l JOIN book_copies c ON c.id = l.copy_id
JOIN users u ON u.id = l.member_id
WHERE c.barcode = 'DEMO-439518-01' AND u.email = 'sara.iyer@demo.shelfspace.dev' AND l.status = 'RETURNED';

INSERT INTO fines (loan_id, amount, reason, status, paid_at, waived_by, note, created_at, updated_at)
SELECT l.id, 40.00, 'OVERDUE', 'WAIVED', NULL,
       (SELECT id FROM users WHERE email = 'librarian@demo.shelfspace.dev'),
       'Guest courtesy waiver', NOW(6) - INTERVAL 23 DAY, NOW(6) - INTERVAL 21 DAY
FROM loans l JOIN book_copies c ON c.id = l.copy_id
JOIN users u ON u.id = l.member_id
WHERE c.barcode = 'DEMO-012195-01' AND u.email = 'rahul.verma@demo.shelfspace.dev' AND l.status = 'RETURNED';

INSERT INTO fines (loan_id, amount, reason, status, paid_at, waived_by, note, created_at, updated_at)
SELECT l.id, 30.00, 'OVERDUE', 'UNPAID', NULL, NULL, NULL, NOW(6) - INTERVAL 21 DAY, NOW(6) - INTERVAL 18 DAY
FROM loans l JOIN book_copies c ON c.id = l.copy_id
JOIN users u ON u.id = l.member_id
WHERE c.barcode = 'DEMO-556347-01' AND u.email = 'nisha.kulkarni@demo.shelfspace.dev' AND l.status = 'RETURNED';

-- ---------- 8. Notifications ----------

INSERT INTO notifications (user_id, type, title, message, reference_type, reference_id, read_at, created_at) VALUES
((SELECT id FROM users WHERE email = 'priya.nair@demo.shelfspace.dev'),
 'LOAN_APPROVED', '''Clean Code'' is ready to collect',
 'Your request was approved. Due back on the date shown in My Loans.',
 'Loan', (SELECT l.id FROM loans l JOIN book_copies c ON c.id = l.copy_id
          WHERE c.barcode = 'DEMO-350884-01' AND l.status = 'ISSUED' LIMIT 1),
 NULL, NOW(6) - INTERVAL 6 DAY),
((SELECT id FROM users WHERE email = 'priya.nair@demo.shelfspace.dev'),
 'WISHLIST_AVAILABLE', '''Where the Crawdads Sing'' is back in stock',
 'A copy is available again. Borrow it before someone else does.',
 NULL, NULL, NOW(6) - INTERVAL 1 DAY, NOW(6) - INTERVAL 1 DAY),
((SELECT id FROM users WHERE email = 'arjun.menon@demo.shelfspace.dev'),
 'DUE_SOON', '''Designing Data-Intensive Applications'' is due soon',
 'Please return it within the next three days to avoid a fine.',
 'Loan', (SELECT l.id FROM loans l JOIN book_copies c ON c.id = l.copy_id
          WHERE c.barcode = 'DEMO-373320-01' AND l.status = 'ISSUED' LIMIT 1),
 NULL, NOW(6) - INTERVAL 1 DAY),
((SELECT id FROM users WHERE email = 'sara.iyer@demo.shelfspace.dev'),
 'RESERVATION_READY', '''The Midnight Library'' is ready for you',
 'A copy is being held for you until tomorrow. Request it from the book page.',
 'Reservation', (SELECT r.id FROM reservations r JOIN users u ON u.id = r.member_id
                 JOIN books b ON b.id = r.book_id
                 WHERE u.email = 'sara.iyer@demo.shelfspace.dev' AND b.isbn = '9780525559474'
                   AND r.status = 'READY' LIMIT 1),
 NULL, NOW(6) - INTERVAL 12 HOUR),
((SELECT id FROM users WHERE email = 'sara.iyer@demo.shelfspace.dev'),
 'OVERDUE', '''To Kill a Mockingbird'' is overdue',
 'A fine is growing each day. Please return the book as soon as you can.',
 'Loan', (SELECT l.id FROM loans l JOIN book_copies c ON c.id = l.copy_id
          WHERE c.barcode = 'DEMO-120084-01' AND l.status = 'OVERDUE' LIMIT 1),
 NULL, NOW(6) - INTERVAL 5 DAY),
((SELECT id FROM users WHERE email = 'rahul.verma@demo.shelfspace.dev'),
 'OVERDUE', '''The Alchemist'' is overdue',
 'A fine is growing each day. Please return the book as soon as you can.',
 'Loan', (SELECT l.id FROM loans l JOIN book_copies c ON c.id = l.copy_id
          WHERE c.barcode = 'DEMO-315007-01' AND l.status = 'OVERDUE' LIMIT 1),
 NULL, NOW(6) - INTERVAL 9 DAY),
((SELECT id FROM users WHERE email = 'rahul.verma@demo.shelfspace.dev'),
 'WISHLIST_AVAILABLE', '''Becoming'' is back in stock',
 'A copy is available again. Borrow it before someone else does.',
 NULL, NULL, NOW(6) - INTERVAL 3 DAY, NOW(6) - INTERVAL 3 DAY),
((SELECT id FROM users WHERE email = 'meera.joshi@demo.shelfspace.dev'),
 'OVERDUE', '''The Silent Patient'' is overdue',
 'A fine is growing each day. Please return the book as soon as you can.',
 'Loan', (SELECT l.id FROM loans l JOIN book_copies c ON c.id = l.copy_id
          WHERE c.barcode = 'DEMO-301697-01' AND l.status = 'OVERDUE' LIMIT 1),
 NULL, NOW(6) - INTERVAL 4 DAY),
((SELECT id FROM users WHERE email = 'dev.patel@demo.shelfspace.dev'),
 'OVERDUE', '''Deep Work'' is overdue',
 'Your account is suspended until the book is returned and the fine is cleared.',
 'Loan', (SELECT l.id FROM loans l JOIN book_copies c ON c.id = l.copy_id
          WHERE c.barcode = 'DEMO-586691-01' AND l.status = 'OVERDUE' LIMIT 1),
 NULL, NOW(6) - INTERVAL 3 DAY),
((SELECT id FROM users WHERE email = 'ananya.rao@demo.shelfspace.dev'),
 'DUE_SOON', '''Sapiens'' is due soon',
 'Please return it within the next three days to avoid a fine.',
 'Loan', (SELECT l.id FROM loans l JOIN book_copies c ON c.id = l.copy_id
          WHERE c.barcode = 'DEMO-316097-01' AND l.status = 'ISSUED' LIMIT 1),
 NULL, NOW(6) - INTERVAL 10 HOUR),
((SELECT id FROM users WHERE email = 'nisha.kulkarni@demo.shelfspace.dev'),
 'LOAN_APPROVED', '''Harry Potter and the Philosopher''s Stone'' is ready to collect',
 'Your request was approved. Due back on the date shown in My Loans.',
 'Loan', (SELECT l.id FROM loans l JOIN book_copies c ON c.id = l.copy_id
          WHERE c.barcode = 'DEMO-532699-01' AND l.status = 'ISSUED' LIMIT 1),
 NOW(6) - INTERVAL 4 DAY, NOW(6) - INTERVAL 5 DAY),
((SELECT id FROM users WHERE email = 'vikram.singh@demo.shelfspace.dev'),
 'LOAN_APPROVED', '''1984'' is ready to collect',
 'Your request was approved. Due back on the date shown in My Loans.',
 'Loan', (SELECT l.id FROM loans l JOIN book_copies c ON c.id = l.copy_id
          WHERE c.barcode = 'DEMO-524935-01' AND l.status = 'ISSUED' LIMIT 1),
 NOW(6) - INTERVAL 14 DAY, NOW(6) - INTERVAL 15 DAY),
((SELECT id FROM users WHERE email = 'karthik.subramanian@demo.shelfspace.dev'),
 'LOAN_APPROVED', '''Thinking, Fast and Slow'' is ready to collect',
 'Your request was approved. Due back on the date shown in My Loans.',
 'Loan', (SELECT l.id FROM loans l JOIN book_copies c ON c.id = l.copy_id
          WHERE c.barcode = 'DEMO-533557-01' AND l.status = 'ISSUED' LIMIT 1),
 NOW(6) - INTERVAL 11 DAY, NOW(6) - INTERVAL 12 DAY),
((SELECT id FROM users WHERE email = 'arjun.menon@demo.shelfspace.dev'),
 'LOAN_APPROVED', '''Introduction to Algorithms'' is ready to collect',
 'Your request was approved. Due back on the date shown in My Loans.',
 'Loan', (SELECT l.id FROM loans l JOIN book_copies c ON c.id = l.copy_id
          WHERE c.barcode = 'DEMO-046305-01' AND l.status = 'RETURNED' LIMIT 1),
 NOW(6) - INTERVAL 59 DAY, NOW(6) - INTERVAL 60 DAY),
((SELECT id FROM users WHERE email = 'meera.joshi@demo.shelfspace.dev'),
 'HOLD_EXPIRED', 'Your hold on ''The Silent Patient'' expired',
 'The copy was not collected in time and has gone to the next person. You can reserve it again.',
 'Reservation', (SELECT r.id FROM reservations r JOIN users u ON u.id = r.member_id
                 JOIN books b ON b.id = r.book_id
                 WHERE u.email = 'meera.joshi@demo.shelfspace.dev' AND b.isbn = '9781250301697'
                   AND r.status = 'EXPIRED' LIMIT 1),
 NOW(6) - INTERVAL 7 DAY, NOW(6) - INTERVAL 8 DAY);

-- ---------- 9. Wishlists ----------

INSERT INTO wishlist_items (member_id, book_id, created_at) VALUES
((SELECT id FROM users WHERE email = 'priya.nair@demo.shelfspace.dev'),
 (SELECT id FROM books WHERE isbn = '9780735219090'), NOW(6) - INTERVAL 8 DAY),
((SELECT id FROM users WHERE email = 'priya.nair@demo.shelfspace.dev'),
 (SELECT id FROM books WHERE isbn = '9781250301697'), NOW(6) - INTERVAL 20 DAY),
((SELECT id FROM users WHERE email = 'rahul.verma@demo.shelfspace.dev'),
 (SELECT id FROM books WHERE isbn = '9780593135204'), NOW(6) - INTERVAL 4 DAY),
((SELECT id FROM users WHERE email = 'rahul.verma@demo.shelfspace.dev'),
 (SELECT id FROM books WHERE isbn = '9781524763138'), NOW(6) - INTERVAL 6 DAY),
((SELECT id FROM users WHERE email = 'sara.iyer@demo.shelfspace.dev'),
 (SELECT id FROM books WHERE isbn = '9780399590504'), NOW(6) - INTERVAL 12 DAY),
((SELECT id FROM users WHERE email = 'ananya.rao@demo.shelfspace.dev'),
 (SELECT id FROM books WHERE isbn = '9780525559474'), NOW(6) - INTERVAL 2 DAY),
((SELECT id FROM users WHERE email = 'nisha.kulkarni@demo.shelfspace.dev'),
 (SELECT id FROM books WHERE isbn = '9780062060624'), NOW(6) - INTERVAL 5 DAY),
((SELECT id FROM users WHERE email = 'vikram.singh@demo.shelfspace.dev'),
 (SELECT id FROM books WHERE isbn = '9780316556347'), NOW(6) - INTERVAL 9 DAY),
((SELECT id FROM users WHERE email = 'meera.joshi@demo.shelfspace.dev'),
 (SELECT id FROM books WHERE isbn = '9780593135204'), NOW(6) - INTERVAL 1 DAY),
((SELECT id FROM users WHERE email = 'karthik.subramanian@demo.shelfspace.dev'),
 (SELECT id FROM books WHERE isbn = '9780857197689'), NOW(6) - INTERVAL 15 DAY),
((SELECT id FROM users WHERE email = 'dev.patel@demo.shelfspace.dev'),
 (SELECT id FROM books WHERE isbn = '9780735211292'), NOW(6) - INTERVAL 25 DAY),
((SELECT id FROM users WHERE email = 'arjun.menon@demo.shelfspace.dev'),
 (SELECT id FROM books WHERE isbn = '9780156012195'), NOW(6) - INTERVAL 30 DAY);

-- ---------- 10. Audit trail ----------

INSERT INTO audit_log (actor_id, action, entity_type, entity_id, details, created_at) VALUES
((SELECT id FROM users WHERE email = 'librarian@demo.shelfspace.dev'), 'MEMBER_CREATED', 'User',
 (SELECT id FROM users WHERE email = 'priya.nair@demo.shelfspace.dev'),
 'email=priya.nair@demo.shelfspace.dev, role=MEMBER, tier=STUDENT [seed=demo]', NOW(6) - INTERVAL 120 DAY),
((SELECT id FROM users WHERE email = 'librarian@demo.shelfspace.dev'), 'MEMBER_SUSPENDED', 'User',
 (SELECT id FROM users WHERE email = 'dev.patel@demo.shelfspace.dev'),
 'Overdue book and unpaid fine [seed=demo]', NOW(6) - INTERVAL 5 DAY),
((SELECT id FROM users WHERE email = 'librarian@demo.shelfspace.dev'), 'BOOK_CREATED', 'Book',
 (SELECT id FROM books WHERE isbn = '9780735211292'),
 'title=Atomic Habits, copies=4 [seed=demo]', NOW(6) - INTERVAL 270 DAY),
((SELECT id FROM users WHERE email = 'librarian@demo.shelfspace.dev'), 'LOAN_APPROVED', 'Loan',
 (SELECT l.id FROM loans l JOIN book_copies c ON c.id = l.copy_id
  WHERE c.barcode = 'DEMO-350884-01' AND l.status = 'ISSUED' LIMIT 1),
 'dueDate=today + 8 days [seed=demo]', NOW(6) - INTERVAL 6 DAY),
((SELECT id FROM users WHERE email = 'librarian@demo.shelfspace.dev'), 'FINE_WAIVED', 'Fine',
 (SELECT f.id FROM fines f JOIN loans l ON l.id = f.loan_id
  JOIN book_copies c ON c.id = l.copy_id
  WHERE c.barcode = 'DEMO-060624-01' AND f.reason = 'OVERDUE' LIMIT 1),
 'First late return - goodwill waiver [seed=demo]', NOW(6) - INTERVAL 4 DAY);

COMMIT;
