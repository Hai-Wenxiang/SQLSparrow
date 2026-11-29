-- SQLSparrow schema s0502 · 领域=教务 · naming=en · comments=no
-- >>> DDL
CREATE TABLE textbooks (
    textbook_id INTEGER PRIMARY KEY,
    isbn TEXT NOT NULL,
    title TEXT NOT NULL,
    publisher TEXT NOT NULL,
    edition_year INTEGER NOT NULL,
    list_price REAL NOT NULL,
    category TEXT NOT NULL
);
CREATE TABLE courses (
    course_id INTEGER PRIMARY KEY,
    course_code TEXT NOT NULL,
    course_name TEXT NOT NULL,
    semester TEXT NOT NULL,
    instructor TEXT NOT NULL,
    major TEXT NOT NULL,
    credit REAL NOT NULL
);
CREATE TABLE requisitions (
    requisition_id INTEGER PRIMARY KEY,
    course_id INTEGER NOT NULL REFERENCES courses(course_id),
    term TEXT NOT NULL,
    submit_date TEXT NOT NULL,
    student_count INTEGER NOT NULL,
    status TEXT NOT NULL
);
CREATE TABLE requisition_items (
    item_id INTEGER PRIMARY KEY,
    requisition_id INTEGER NOT NULL REFERENCES requisitions(requisition_id),
    textbook_id INTEGER NOT NULL REFERENCES textbooks(textbook_id),
    quantity INTEGER NOT NULL,
    unit_price REAL NOT NULL,
    subtotal REAL NOT NULL
);
-- >>> SEEDS
INSERT INTO textbooks VALUES (1, '9787111703621', '计算机组成与设计：硬件软件接口', '机械工业出版社', 2022, 89.00, '教材'), (2, '9787040598245', '高等数学（第七版）上册', '高等教育出版社', 2022, 45.00, '教材'), (3, '9787302618974', 'Python程序设计基础（第3版）', '清华大学出版社', 2023, 59.80, '教材'), (4, '9787115562317', '数据结构与算法分析（Java版）', '人民邮电出版社', 2023, 79.00, '教材'), (5, '9787300302588', '微观经济学（第八版）', '中国人民大学出版社', 2023, 68.00, '教辅'), (6, '9787544656874', '大学英语综合教程4（修订版）', '上海外语教育出版社', 2021, 42.50, '教材'), (7, '9787115644327', '大数据导论（第2版）', '人民邮电出版社', 2024, 66.00, '教材'), (8, '9787040612354', '线性代数（第七版）', '高等教育出版社', 2024, 39.00, '教材'), (9, '9787121424119', '人工智能基础（英文改编版）', '电子工业出版社', 2024, 88.00, '教材');
INSERT INTO courses VALUES (1, 'CS2104', '计算机组成原理', '2023-2024-1', '蒋立群', '计算机科学与技术', 4.0), (2, 'MA1102', '高等数学A（上）', '2022-2023-1', '钱望舒', '数学与应用数学', 5.0), (3, 'CS1302', 'Python程序设计', '2023-2024-2', '童世昌', '计算机科学与技术', 3.0), (4, 'CS2205', '数据结构与算法', '2024-2025-1', '罗文茵', '软件工程', 4.5), (5, 'EC2101', '微观经济学', '2023-2024-1', '邵芸', '经济学', 3.5), (6, 'EN1203', '大学英语（四）', '2022-2023-2', '秦朗', '英语', 2.0), (7, 'DS3101', '大数据技术导论', '2024-2025-2', '童世昌', '数据科学与大数据技术', 3.0), (8, 'MA1103', '线性代数', '2023-2024-2', '钱望舒', '数学与应用数学', 3.0), (9, 'AI2202', '人工智能基础', '2025-2026-1', '蒋立群', '人工智能', 3.5);
INSERT INTO requisitions VALUES (1, 2, '2022-2023-1', '2022-06-10', 186, 'approved'), (2, 6, '2022-2023-2', '2022-12-05', 154, 'approved'), (3, 1, '2023-2024-1', '2023-06-18', 203, 'approved'), (4, 5, '2023-2024-1', '2023-06-25', 96, 'approved'), (5, 3, '2023-2024-2', '2023-12-11', 178, 'approved'), (6, 8, '2023-2024-2', '2023-12-15', 141, 'approved'), (7, 4, '2024-2025-1', '2024-06-20', 167, 'approved'), (8, 5, '2024-2025-1', '2024-06-24', 88, 'rejected'), (9, 7, '2024-2025-2', '2024-12-09', 122, 'submitted'), (10, 9, '2025-2026-1', '2025-06-16', 145, 'approved'), (11, 2, '2025-2026-1', '2025-06-20', 171, 'draft'), (12, 4, '2025-2026-1', '2025-06-21', 160, 'submitted'), (13, 3, '2025-2026-2', '2026-03-06', 175, 'approved'), (14, 8, '2025-2026-2', '2026-03-08', 138, 'approved');
INSERT INTO requisition_items VALUES (1, 1, 2, 186, 45.00, 8370.00), (2, 2, 6, 154, 42.50, 6545.00), (3, 3, 1, 203, 89.00, 18067.00), (4, 4, 5, 96, 68.00, 6528.00), (5, 5, 3, 178, 59.80, 10644.40), (6, 6, 8, 141, 39.00, 5499.00), (7, 7, 4, 167, 79.00, 13193.00), (8, 10, 9, 145, 88.00, 12760.00), (9, 12, 4, 160, 79.00, 12640.00), (10, 11, 2, 171, 45.00, 7695.00), (11, 11, 8, 171, 39.00, 6669.00), (12, 13, 3, 175, 59.80, 10465.00), (13, 14, 8, 138, 39.00, 5382.00), (14, 9, 7, 122, 66.00, 8052.00);
