-- SQLSparrow schema s0020 · 领域=图书馆 · naming=mixed · comments=no
-- >>> DDL
CREATE TABLE branches (
    branch_id INTEGER PRIMARY KEY,
    馆名 TEXT NOT NULL,
    address TEXT NOT NULL,
    city TEXT NOT NULL,
    open_year INTEGER NOT NULL,
    seat_count INTEGER NOT NULL
);
CREATE TABLE librarians (
    staff_id INTEGER PRIMARY KEY,
    姓名 TEXT NOT NULL,
    role TEXT NOT NULL,
    branch_id INTEGER NOT NULL REFERENCES branches(branch_id),
    hire_date TEXT NOT NULL,
    salary REAL NOT NULL
);
CREATE TABLE books (
    book_id INTEGER PRIMARY KEY,
    书名 TEXT NOT NULL,
    author TEXT NOT NULL,
    publisher TEXT NOT NULL,
    publish_year INTEGER NOT NULL,
    category TEXT NOT NULL,
    price REAL NOT NULL,
    total_copies INTEGER NOT NULL,
    available_copies INTEGER NOT NULL,
    shelf_no TEXT NOT NULL
);
CREATE TABLE readers (
    reader_id INTEGER PRIMARY KEY,
    姓名 TEXT NOT NULL,
    gender TEXT NOT NULL,
    reader_type TEXT NOT NULL,
    department TEXT NOT NULL,
    phone TEXT NOT NULL,
    register_date TEXT NOT NULL,
    credit_score INTEGER NOT NULL
);
CREATE TABLE borrow_records (
    record_id INTEGER PRIMARY KEY,
    book_id INTEGER NOT NULL REFERENCES books(book_id),
    reader_id INTEGER NOT NULL REFERENCES readers(reader_id),
    borrow_date TEXT NOT NULL,
    due_date TEXT NOT NULL,
    return_date TEXT,
    renew_count INTEGER NOT NULL
);
CREATE TABLE fines (
    fine_id INTEGER PRIMARY KEY,
    record_id INTEGER NOT NULL REFERENCES borrow_records(record_id),
    reader_id INTEGER NOT NULL REFERENCES readers(reader_id),
    amount REAL NOT NULL,
    reason TEXT NOT NULL,
    paid_status TEXT NOT NULL,
    pay_date TEXT
);
CREATE TABLE reservations (
    reservation_id INTEGER PRIMARY KEY,
    book_id INTEGER NOT NULL REFERENCES books(book_id),
    reader_id INTEGER NOT NULL REFERENCES readers(reader_id),
    reserve_date TEXT NOT NULL,
    status TEXT NOT NULL,
    queue_no INTEGER NOT NULL
);
CREATE TABLE reading_rooms (
    room_id INTEGER PRIMARY KEY,
    branch_id INTEGER NOT NULL REFERENCES branches(branch_id),
    room_name TEXT NOT NULL,
    capacity INTEGER NOT NULL,
    floor INTEGER NOT NULL
);
CREATE TABLE seat_reservations (
    booking_id INTEGER PRIMARY KEY,
    room_id INTEGER NOT NULL REFERENCES reading_rooms(room_id),
    reader_id INTEGER NOT NULL REFERENCES readers(reader_id),
    booking_date TEXT NOT NULL,
    time_slot TEXT NOT NULL,
    seat_no INTEGER NOT NULL,
    status TEXT NOT NULL
);
CREATE TABLE book_reviews (
    review_id INTEGER PRIMARY KEY,
    book_id INTEGER NOT NULL REFERENCES books(book_id),
    reader_id INTEGER NOT NULL REFERENCES readers(reader_id),
    rating INTEGER NOT NULL,
    comment TEXT NOT NULL,
    review_date TEXT NOT NULL
);
CREATE TABLE lectures (
    event_id INTEGER PRIMARY KEY,
    title TEXT NOT NULL,
    speaker TEXT NOT NULL,
    branch_id INTEGER NOT NULL REFERENCES branches(branch_id),
    event_date TEXT NOT NULL,
    capacity INTEGER NOT NULL,
    registered_count INTEGER NOT NULL
);
CREATE TABLE event_registrations (
    reg_id INTEGER PRIMARY KEY,
    event_id INTEGER NOT NULL REFERENCES lectures(event_id),
    reader_id INTEGER NOT NULL REFERENCES readers(reader_id),
    register_time TEXT NOT NULL,
    attended INTEGER NOT NULL
);
CREATE TABLE purchase_orders (
    po_id INTEGER PRIMARY KEY,
    book_id INTEGER NOT NULL REFERENCES books(book_id),
    branch_id INTEGER NOT NULL REFERENCES branches(branch_id),
    supplier TEXT NOT NULL,
    quantity INTEGER NOT NULL,
    unit_price REAL NOT NULL,
    order_date TEXT NOT NULL,
    status TEXT NOT NULL
);
-- >>> SEEDS
INSERT INTO branches VALUES (1, '主图书馆', '学府大道1000号', '武汉', 2008, 1200), (2, '东区分馆', '东湖路88号', '武汉', 2015, 600), (3, '南湖分馆', '南湖大道256号', '武汉', 2019, 450), (4, '滨江阅览中心', '滨江大道19号', '鄂州', 2022, 300), (5, '光谷阅览驿站', '光谷大道特1号', '武汉', 2024, 150);
INSERT INTO librarians VALUES (1, '许海峰', '馆长', 1, '2015-07-01', 12000.00), (2, '何丽萍', '借阅管理员', 1, '2018-03-12', 6800.00), (3, '孙志刚', '借阅管理员', 1, '2021-09-01', 6200.00), (4, '梁静怡', '参考咨询员', 2, '2020-05-18', 7000.00), (5, '郭建波', '系统管理员', 1, '2019-11-20', 8500.00), (6, '唐雪', '借阅管理员', 3, '2022-04-11', 5800.00), (7, '邓晓峰', '参考咨询员', 4, '2023-02-20', 6600.00), (8, '曹敏', '流通部主管', 2, '2016-08-15', 9200.00);
INSERT INTO books VALUES (1, '活着', '余华', '作家出版社', 2021, '文学', 45.00, 5, 3, 'A-01'), (2, '三体', '刘慈欣', '重庆出版社', 2018, '科幻', 93.00, 6, 4, 'A-02'), (3, '人类简史', '尤瓦尔·赫拉利', '中信出版社', 2017, '历史', 68.00, 4, 2, 'B-05'), (4, '红楼梦', '曹雪芹', '人民文学出版社', 2020, '文学', 59.70, 5, 4, 'B-01'), (5, '百年孤独', '加西亚·马尔克斯', '南海出版公司', 2017, '文学', 55.00, 3, 1, 'B-03'), (6, '算法导论', '托马斯·科尔曼', '机械工业出版社', 2013, '计算机', 128.00, 3, 1, 'C-02'), (7, '平凡的世界', '路遥', '北京十月文艺出版社', 2021, '文学', 108.00, 4, 3, 'B-02'), (8, '围城', '钱钟书', '人民文学出版社', 2019, '文学', 36.00, 4, 4, 'B-04'), (9, '小王子', '圣埃克苏佩里', '人民文学出版社', 2018, '儿童', 25.00, 6, 5, 'D-01'), (10, '深度学习', '伊恩·古德费洛', '人民邮电出版社', 2017, '计算机', 168.00, 2, 0, 'C-01'), (11, '乡土中国', '费孝通', '北京大学出版社', 2022, '社会学', 28.00, 5, 4, 'B-06'), (12, '明朝那些事儿', '当年明月', '浙江人民出版社', 2020, '历史', 96.00, 4, 2, 'B-07'), (13, '乌合之众', '古斯塔夫·勒庞', '中央编译出版社', 2015, '社会学', 32.00, 3, 2, 'B-08'), (14, '边城', '沈从文', '长江文艺出版社', 2021, '文学', 30.00, 3, 3, 'B-09');
INSERT INTO readers VALUES (1, '赵书宇', '男', '本科生', '计算机学院', '13800138001', '2022-09-01', 100), (2, '钱晓雯', '女', '本科生', '外国语学院', '13800138002', '2022-09-01', 95), (3, '孙浩然', '男', '研究生', '软件学院', '13800138003', '2022-10-15', 100), (4, '李佳琪', '女', '研究生', '经济学院', '13800138004', '2023-03-06', 90), (5, '周明德', '男', '教师', '物理学院', '13800138005', '2022-03-01', 100), (6, '吴丽娜', '女', '教师', '文学院', '13800138006', '2022-03-01', 100), (7, '郑一鸣', '男', '本科生', '数学学院', '13800138007', '2023-09-04', 85), (8, '王思颖', '女', '本科生', '计算机学院', '13800138008', '2023-09-04', 100), (9, '冯国梁', '男', '教师', '历史学院', '13800138009', '2022-03-01', 95), (10, '陈雅静', '女', '研究生', '文学院', '13800138010', '2024-03-11', 100), (11, '罗天成', '男', '本科生', '经济学院', '13800138011', '2024-09-02', 80), (12, '黄婉清', '女', '本科生', '外国语学院', '13800138012', '2025-09-01', 100);
INSERT INTO borrow_records VALUES (1, 1, 1, '2022-10-08', '2022-11-07', '2022-11-02', 0), (2, 2, 2, '2022-11-15', '2022-12-15', '2022-12-10', 0), (3, 6, 3, '2023-03-20', '2023-04-19', NULL, 0), (4, 4, 4, '2023-05-12', '2023-06-11', '2023-06-08', 1), (5, 7, 5, '2023-09-01', '2023-10-01', '2023-09-25', 0), (6, 3, 6, '2023-11-10', '2023-12-10', '2023-12-09', 0), (7, 9, 7, '2024-03-18', '2024-04-17', '2024-04-10', 0), (8, 2, 8, '2024-04-22', '2024-05-22', '2024-05-20', 1), (9, 11, 9, '2024-06-30', '2024-07-30', '2024-07-28', 0), (10, 10, 3, '2024-09-05', '2024-10-05', '2024-10-18', 0), (11, 1, 10, '2024-11-11', '2024-12-11', '2024-12-05', 0), (12, 12, 1, '2025-03-03', '2025-04-02', '2025-03-30', 0), (13, 5, 2, '2025-05-19', '2025-06-18', '2025-06-25', 1), (14, 13, 11, '2025-09-08', '2025-10-08', '2025-10-12', 0), (15, 4, 12, '2025-10-20', '2025-11-19', '2025-11-15', 0), (16, 7, 4, '2026-01-12', '2026-02-11', '2026-02-11', 1), (17, 14, 8, '2026-03-25', '2026-04-24', '2026-04-20', 0), (18, 2, 5, '2026-06-08', '2026-07-08', NULL, 0), (19, 6, 10, '2026-08-30', '2026-09-29', NULL, 1), (20, 9, 11, '2026-10-12', '2026-11-11', NULL, 0);
INSERT INTO fines VALUES (1, 3, 3, 128.00, '图书遗失赔偿', '已缴清', '2023-05-10'), (2, 10, 3, 6.50, '逾期归还', '已缴清', '2024-10-18'), (3, 13, 2, 3.50, '逾期归还', '已缴清', '2025-06-25'), (4, 16, 4, 15.00, '书脊破损赔偿', '已缴清', '2026-02-12'), (5, 14, 11, 2.00, '逾期归还', '已缴清', '2025-10-12'), (6, 18, 5, 54.00, '逾期归还', '未缴清', NULL);
INSERT INTO reservations VALUES (1, 10, 1, '2024-09-06', '已通知取书', 1), (2, 10, 4, '2024-09-07', '排队中', 2), (3, 5, 3, '2025-06-26', '已取消', 1), (4, 2, 11, '2026-06-09', '已通知取书', 1), (5, 6, 12, '2026-09-01', '排队中', 2), (6, 7, 12, '2026-02-12', '已取书', 1), (7, 1, 8, '2026-10-15', '排队中', 1), (8, 13, 5, '2025-09-09', '已取书', 1);
INSERT INTO reading_rooms VALUES (1, 1, '综合阅览室', 400, 2), (2, 1, '电子阅览室', 120, 3), (3, 1, '自习室', 300, 4), (4, 2, '综合阅览室', 250, 1), (5, 2, '自习室', 180, 2), (6, 3, '综合阅览室', 200, 1), (7, 3, '研讨间', 40, 2), (8, 4, '滨江阅览室', 150, 1);
INSERT INTO seat_reservations VALUES (1, 1, 1, '2024-12-20', '08:00-12:00', 36, '已完成'), (2, 3, 2, '2024-12-21', '14:00-18:00', 102, '已完成'), (3, 2, 3, '2025-04-15', '09:00-12:00', 15, '已完成'), (4, 5, 4, '2025-06-10', '08:00-12:00', 8, '已违约'), (5, 1, 5, '2025-09-12', '14:00-18:00', 210, '已完成'), (6, 8, 6, '2025-11-08', '08:00-12:00', 77, '已完成'), (7, 4, 7, '2026-01-19', '14:00-18:00', 45, '已完成'), (8, 3, 8, '2026-03-16', '08:00-12:00', 233, '已取消'), (9, 6, 9, '2026-04-22', '09:00-12:00', 19, '已完成'), (10, 7, 10, '2026-05-14', '14:00-17:00', 3, '已完成'), (11, 1, 11, '2026-09-08', '08:00-12:00', 156, '已完成'), (12, 5, 12, '2026-09-15', '14:00-18:00', 2, '已完成'), (13, 2, 1, '2026-10-26', '09:00-12:00', 31, '已完成'), (14, 3, 3, '2026-11-09', '14:00-18:00', 118, '待签到');
INSERT INTO book_reviews VALUES (1, 1, 1, 5, '福贵的一生让人泪目，读完久久不能平静', '2022-11-03'), (2, 2, 2, 5, '黑暗森林法则太震撼了', '2022-12-11'), (3, 6, 3, 4, '经典教材，翻译略生硬', '2023-05-04'), (4, 4, 4, 5, '常读常新的名著', '2023-06-09'), (5, 7, 5, 5, '平凡人的不平凡人生', '2023-09-26'), (6, 3, 6, 4, '视角新颖，部分论断存疑', '2023-12-10'), (7, 9, 7, 5, '写给大人的童话', '2024-04-18'), (8, 2, 8, 4, '第二部比第一部更宏大', '2024-05-21'), (9, 11, 9, 5, '理解中国社会的钥匙', '2024-07-29'), (10, 12, 1, 4, '通俗明快，通勤路上读完', '2025-03-31'), (11, 5, 2, 3, '人名太绕，需要画族谱', '2025-06-26'), (12, 14, 8, 5, '湘西的风土人情扑面而来', '2026-04-21');
INSERT INTO lectures VALUES (1, '人工智能与未来图书馆', '许海峰', 1, '2023-04-15', 200, 186), (2, '宋史中的市民生活', '冯国梁', 1, '2024-05-18', 150, 150), (3, '量子计算入门', '周明德', 2, '2024-11-09', 120, 96), (4, '如何读一本小说', '吴丽娜', 3, '2025-04-26', 80, 74), (5, '数据素养与信息检索', '郭建波', 1, '2025-10-11', 200, 158), (6, '古籍修复体验课', '唐雪', 3, '2026-05-16', 40, 40);
INSERT INTO event_registrations VALUES (1, 1, 1, '2023-04-01 09:15:00', 1), (2, 1, 2, '2023-04-01 10:02:00', 1), (3, 1, 3, '2023-04-02 08:40:00', 0), (4, 2, 9, '2024-05-02 14:20:00', 1), (5, 2, 6, '2024-05-03 09:05:00', 1), (6, 3, 3, '2024-10-15 11:30:00', 1), (7, 3, 1, '2024-10-15 16:08:00', 0), (8, 4, 10, '2025-04-10 10:22:00', 1), (9, 4, 2, '2025-04-11 13:47:00', 1), (10, 5, 8, '2025-09-20 15:36:00', 1), (11, 5, 4, '2025-09-21 09:12:00', 1), (12, 6, 12, '2026-04-28 08:55:00', 1);
INSERT INTO purchase_orders VALUES (1, 1, 1, '新华书店武汉发行所', 10, 38.00, '2022-08-15', '已完成'), (2, 2, 1, '新华书店武汉发行所', 8, 80.00, '2022-08-15', '已完成'), (3, 6, 1, '华章图书直销中心', 5, 110.00, '2023-03-20', '已完成'), (4, 10, 1, '华章图书直销中心', 4, 150.00, '2023-03-20', '已完成'), (5, 9, 2, '长江传媒采购中心', 15, 20.00, '2024-05-10', '已完成'), (6, 11, 2, '长江传媒采购中心', 10, 25.00, '2024-09-02', '已完成'), (7, 7, 3, '长江传媒采购中心', 6, 95.00, '2025-03-14', '已完成'), (8, 12, 3, '新华书店武汉发行所', 6, 88.00, '2025-06-25', '已完成'), (9, 14, 4, '长江传媒采购中心', 5, 26.00, '2026-04-08', '已完成'), (10, 2, 4, '新华书店武汉发行所', 6, 85.00, '2026-10-12', '待到货');
