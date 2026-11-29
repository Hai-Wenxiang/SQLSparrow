-- SQLSparrow schema s0150 · 领域=图书馆 · naming=en · comments=no
-- >>> DDL
CREATE TABLE branches (
    branch_id INTEGER PRIMARY KEY,
    branch_name TEXT NOT NULL,
    address TEXT,
    open_year INTEGER NOT NULL
);
CREATE TABLE staff (
    staff_id INTEGER PRIMARY KEY,
    name TEXT NOT NULL,
    role TEXT NOT NULL,
    branch_id INTEGER NOT NULL REFERENCES branches(branch_id),
    hire_year INTEGER NOT NULL
);
CREATE TABLE shelves (
    shelf_id INTEGER PRIMARY KEY,
    location TEXT NOT NULL,
    floor INTEGER NOT NULL,
    capacity INTEGER NOT NULL,
    branch_id INTEGER NOT NULL REFERENCES branches(branch_id)
);
CREATE TABLE readers (
    reader_id INTEGER PRIMARY KEY,
    name TEXT NOT NULL,
    reader_type TEXT NOT NULL,
    phone TEXT,
    registered_date TEXT NOT NULL,
    branch_id INTEGER REFERENCES branches(branch_id)
);
CREATE TABLE books (
    book_id INTEGER PRIMARY KEY,
    title TEXT NOT NULL,
    author TEXT NOT NULL,
    category TEXT NOT NULL,
    shelf_id INTEGER NOT NULL REFERENCES shelves(shelf_id),
    publish_year INTEGER,
    price REAL,
    copies INTEGER NOT NULL DEFAULT 1
);
CREATE TABLE borrow_records (
    record_id INTEGER PRIMARY KEY,
    book_id INTEGER NOT NULL REFERENCES books(book_id),
    reader_id INTEGER NOT NULL REFERENCES readers(reader_id),
    borrow_date TEXT NOT NULL,
    due_date TEXT NOT NULL,
    return_date TEXT,
    fine REAL NOT NULL DEFAULT 0
);
CREATE TABLE reservations (
    reservation_id INTEGER PRIMARY KEY,
    book_id INTEGER NOT NULL REFERENCES books(book_id),
    reader_id INTEGER NOT NULL REFERENCES readers(reader_id),
    reserve_date TEXT NOT NULL,
    status TEXT NOT NULL
);
CREATE TABLE events (
    event_id INTEGER PRIMARY KEY,
    title TEXT NOT NULL,
    category TEXT NOT NULL,
    event_date TEXT NOT NULL,
    capacity INTEGER NOT NULL,
    registered_count INTEGER NOT NULL DEFAULT 0,
    branch_id INTEGER NOT NULL REFERENCES branches(branch_id)
);
CREATE TABLE event_registrations (
    reg_id INTEGER PRIMARY KEY,
    event_id INTEGER NOT NULL REFERENCES events(event_id),
    reader_id INTEGER NOT NULL REFERENCES readers(reader_id),
    reg_date TEXT NOT NULL
);
-- >>> SEEDS
INSERT INTO branches VALUES (1, 'Central Library', 'No.88 Wenhua Avenue', 1985), (2, 'Riverside Branch', 'No.21 Binjiang Road', 2003), (3, 'Science Park Branch', 'No.7 Innovation Street', 2012), (4, 'Old Town Branch', 'No.45 South Street', 1998), (5, 'University Town Branch', 'No.12 Xueyuan Road', 2018);
INSERT INTO staff VALUES (1, 'Margaret Chen', 'head librarian', 1, 2005), (2, 'David Osei', 'librarian', 1, 2012), (3, 'Sarah Whitfield', 'librarian', 2, 2016), (4, 'James Nolan', 'circulation clerk', 2, 2019), (5, 'Priya Raman', 'librarian', 3, 2018), (6, 'Tom Becker', 'circulation clerk', 3, 2021), (7, 'Alice Kong', 'head librarian', 4, 2009), (8, 'Hana Sato', 'children program coordinator', 5, 2020);
INSERT INTO shelves VALUES (1, 'Fiction A', 2, 4000, 1), (2, 'Fiction B', 2, 3800, 1), (3, 'Technology', 3, 5200, 1), (4, 'History', 1, 3000, 1), (5, 'Children Books', 1, 2600, 2), (6, 'Fiction C', 2, 2400, 3), (7, 'Reference', 1, 1800, 4), (8, 'Teen Zone', 2, 2200, 5);
INSERT INTO readers VALUES (1, 'Emma Wilson', 'adult', '555-0142', '2022-01-15', 1), (2, 'Liam Zhang', 'student', '555-0187', '2022-04-02', 3), (3, 'Olivia Brown', 'adult', '555-0121', '2022-06-18', 1), (4, 'Noah Patel', 'senior', '555-0166', '2022-09-27', 4), (5, 'Ava Martin', 'student', '555-0153', '2023-02-11', 5), (6, 'Ethan Kim', 'adult', '555-0134', '2023-05-06', 2), (7, 'Sophia Reyes', 'child', '555-0198', '2023-08-20', 2), (8, 'Mason Lee', 'adult', '555-0175', '2023-11-14', 1), (9, 'Isabella Novak', 'student', '555-0110', '2024-03-09', 3), (10, 'Lucas Fischer', 'adult', '555-0129', '2024-06-25', 1), (11, 'Mia Torres', 'child', '555-0182', '2024-10-05', 5), (12, 'Jack Morse', 'adult', '555-0148', '2025-01-19', 4), (13, 'Chloe Adams', 'senior', '555-0139', '2025-05-22', 2), (14, 'Henry Zhu', 'student', '555-0163', '2025-11-03', 3), (15, 'Grace Bell', 'adult', '555-0157', '2026-03-30', 1);
INSERT INTO books VALUES (1, 'The Midnight Library', 'Matt Haig', 'Fiction', 1, 2020, 16.99, 6), (2, 'Klara and the Sun', 'Kazuo Ishiguro', 'Fiction', 1, 2021, 15.50, 4), (3, 'Educated', 'Tara Westover', 'Biography', 4, 2018, 14.00, 5), (4, 'Clean Code', 'Robert C. Martin', 'Technology', 3, 2008, 42.99, 3), (5, 'The Pragmatic Programmer', 'Andrew Hunt', 'Technology', 3, 1999, 49.95, 2), (6, 'Sapiens', 'Yuval Noah Harari', 'History', 4, 2011, 22.00, 8), (7, 'Where the Crawdads Sing', 'Delia Owens', 'Fiction', 2, 2018, 18.00, 7), (8, 'The Very Hungry Caterpillar', 'Eric Carle', 'Children', 5, 1969, 8.99, 12), (9, 'Matilda', 'Roald Dahl', 'Children', 5, 1988, 7.99, 9), (10, 'Guns, Germs, and Steel', 'Jared Diamond', 'History', 4, 1997, 24.50, 4), (11, 'Atomic Habits', 'James Clear', 'Self-Help', 7, 2018, 25.99, 10), (12, 'Dune', 'Frank Herbert', 'Fiction', 2, 1965, 19.50, 5), (13, 'The Hobbit', 'J.R.R. Tolkien', 'Fiction', 2, 1937, 17.00, 6), (14, 'Percy Jackson: The Lightning Thief', 'Rick Riordan', 'Teen', 8, 2005, 9.99, 8), (15, 'The Fault in Our Stars', 'John Green', 'Teen', 8, 2012, 12.99, 6), (16, 'Thinking, Fast and Slow', 'Daniel Kahneman', 'Psychology', 7, 2011, 20.00, 3), (17, 'The Splendid and the Vile', 'Erik Larson', 'History', 4, 2020, 21.00, 4), (18, 'Python Crash Course', 'Eric Matthes', 'Technology', 3, 2019, 39.95, 5);
INSERT INTO borrow_records VALUES (1, 1, 1, '2022-02-10', '2022-03-10', '2022-03-08', 0.00), (2, 6, 3, '2022-05-14', '2022-06-13', '2022-06-20', 1.40), (3, 8, 7, '2022-07-21', '2022-08-20', '2022-08-15', 0.00), (4, 4, 2, '2022-10-03', '2022-11-02', '2022-11-09', 1.40), (5, 7, 6, '2023-01-17', '2023-02-16', '2023-02-10', 0.00), (6, 12, 8, '2023-04-25', '2023-05-24', '2023-06-01', 1.60), (7, 3, 4, '2023-07-08', '2023-08-07', '2023-08-01', 0.00), (8, 9, 11, '2023-10-12', '2023-11-11', '2023-11-05', 0.00), (9, 11, 5, '2024-01-30', '2024-02-28', '2024-03-05', 1.00), (10, 18, 9, '2024-04-18', '2024-05-17', '2024-05-12', 0.00), (11, 1, 10, '2024-07-06', '2024-08-05', '2024-08-02', 0.00), (12, 13, 2, '2024-10-22', '2024-11-21', '2024-11-19', 0.00), (13, 14, 11, '2025-02-14', '2025-03-15', '2025-03-21', 1.20), (14, 16, 6, '2025-05-09', '2025-06-08', '2025-06-02', 0.00), (15, 5, 14, '2025-08-27', '2025-09-26', '2025-09-30', 0.80), (16, 7, 12, '2025-11-11', '2025-12-10', '2025-12-08', 0.00), (17, 2, 13, '2026-10-20', '2026-11-19', NULL, 0.00), (18, 6, 15, '2026-04-07', '2026-05-07', '2026-05-05', 0.00), (19, 14, 3, '2026-06-16', '2026-07-16', '2026-07-20', 0.80), (20, 18, 15, '2026-10-12', '2026-11-11', NULL, 0.00);
INSERT INTO reservations VALUES (1, 12, 3, '2023-03-20', 'fulfilled'), (2, 5, 9, '2024-03-01', 'fulfilled'), (3, 11, 6, '2024-01-15', 'fulfilled'), (4, 13, 10, '2024-10-10', 'expired'), (5, 14, 11, '2025-02-01', 'fulfilled'), (6, 16, 12, '2025-04-28', 'cancelled'), (7, 7, 15, '2026-03-15', 'fulfilled'), (8, 18, 5, '2026-06-02', 'waiting'), (9, 1, 14, '2026-08-11', 'waiting'), (10, 16, 9, '2026-09-30', 'waiting');
INSERT INTO events VALUES (1, 'Story Time Saturday', 'children', '2024-06-15', 40, 38, 5), (2, 'Author Talk: Modern Fiction', 'author talk', '2024-09-21', 120, 96, 1), (3, 'Coding Club for Teens', 'workshop', '2025-03-08', 25, 25, 3), (4, 'Local History Exhibit Walkthrough', 'exhibit', '2025-07-19', 60, 41, 4), (5, 'Summer Reading Kickoff', 'children', '2026-06-06', 80, 74, 2), (6, 'Financial Literacy Workshop', 'workshop', '2026-09-12', 35, 22, 1), (7, 'Poetry Open Mic', 'community', '2026-10-24', 50, 47, 1);
INSERT INTO event_registrations VALUES (1, 1, 11, '2024-05-20'), (2, 1, 7, '2024-05-22'), (3, 1, 5, '2024-05-25'), (4, 2, 1, '2024-08-12'), (5, 2, 8, '2024-08-15'), (6, 2, 10, '2024-08-20'), (7, 3, 2, '2025-01-30'), (8, 3, 9, '2025-02-03'), (9, 3, 14, '2025-02-10'), (10, 4, 12, '2025-06-01'), (11, 4, 13, '2025-06-05'), (12, 5, 11, '2026-05-15'), (13, 5, 7, '2026-05-18'), (14, 6, 3, '2026-08-20'), (15, 7, 6, '2026-09-25');
