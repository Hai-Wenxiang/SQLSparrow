-- SQLSparrow schema s0262 · 领域=教务 · naming=en · comments=no
-- 业务子域：高校教材征订管理（出版社与供应商/院系专业课程/征订计划审批/采购到货入库/班级领用缴费）
-- >>> DDL
CREATE TABLE publishers (
    publisher_id INTEGER PRIMARY KEY,
    name TEXT NOT NULL,
    city TEXT NOT NULL,
    contact_person TEXT NOT NULL,
    phone TEXT NOT NULL,
    founded_year INTEGER NOT NULL
);
CREATE TABLE suppliers (
    supplier_id INTEGER PRIMARY KEY,
    name TEXT NOT NULL,
    region TEXT NOT NULL,
    credit_rating TEXT NOT NULL,
    cooperation_years INTEGER NOT NULL,
    contact_phone TEXT NOT NULL
);
CREATE TABLE departments (
    dept_id INTEGER PRIMARY KEY,
    dept_name TEXT NOT NULL,
    building TEXT NOT NULL,
    dean TEXT NOT NULL,
    student_count INTEGER NOT NULL
);
CREATE TABLE majors (
    major_id INTEGER PRIMARY KEY,
    dept_id INTEGER NOT NULL REFERENCES departments(dept_id),
    major_name TEXT NOT NULL,
    duration_years INTEGER NOT NULL,
    annual_quota INTEGER NOT NULL
);
CREATE TABLE courses (
    course_id INTEGER PRIMARY KEY,
    course_name TEXT NOT NULL,
    credit REAL NOT NULL,
    dept_id INTEGER NOT NULL REFERENCES departments(dept_id),
    semester TEXT NOT NULL
);
CREATE TABLE textbooks (
    book_id INTEGER PRIMARY KEY,
    isbn TEXT NOT NULL,
    title TEXT NOT NULL,
    author TEXT NOT NULL,
    publisher_id INTEGER NOT NULL REFERENCES publishers(publisher_id),
    edition INTEGER NOT NULL,
    list_price REAL NOT NULL,
    book_type TEXT NOT NULL
);
CREATE TABLE classes (
    class_id INTEGER PRIMARY KEY,
    class_name TEXT NOT NULL,
    major_id INTEGER NOT NULL REFERENCES majors(major_id),
    grade INTEGER NOT NULL,
    head_teacher TEXT NOT NULL,
    student_count INTEGER NOT NULL
);
CREATE TABLE order_plans (
    plan_id INTEGER PRIMARY KEY,
    academic_year TEXT NOT NULL,
    semester TEXT NOT NULL,
    dept_id INTEGER NOT NULL REFERENCES departments(dept_id),
    submit_date TEXT NOT NULL,
    approver TEXT NOT NULL,
    status TEXT NOT NULL
);
CREATE TABLE plan_items (
    item_id INTEGER PRIMARY KEY,
    plan_id INTEGER NOT NULL REFERENCES order_plans(plan_id),
    book_id INTEGER NOT NULL REFERENCES textbooks(book_id),
    required_count INTEGER NOT NULL,
    unit_price REAL NOT NULL
);
CREATE TABLE purchase_orders (
    po_id INTEGER PRIMARY KEY,
    supplier_id INTEGER NOT NULL REFERENCES suppliers(supplier_id),
    order_date TEXT NOT NULL,
    expected_date TEXT NOT NULL,
    total_amount REAL NOT NULL,
    status TEXT NOT NULL
);
CREATE TABLE po_items (
    po_item_id INTEGER PRIMARY KEY,
    po_id INTEGER NOT NULL REFERENCES purchase_orders(po_id),
    book_id INTEGER NOT NULL REFERENCES textbooks(book_id),
    quantity INTEGER NOT NULL,
    unit_cost REAL NOT NULL,
    received_qty INTEGER NOT NULL
);
CREATE TABLE arrivals (
    arrival_id INTEGER PRIMARY KEY,
    po_id INTEGER NOT NULL REFERENCES purchase_orders(po_id),
    arrival_date TEXT NOT NULL,
    warehouse TEXT NOT NULL,
    inspector TEXT NOT NULL,
    qualified_qty INTEGER NOT NULL,
    damaged_qty INTEGER NOT NULL
);
CREATE TABLE distributions (
    dist_id INTEGER PRIMARY KEY,
    class_id INTEGER NOT NULL REFERENCES classes(class_id),
    book_id INTEGER NOT NULL REFERENCES textbooks(book_id),
    dist_date TEXT NOT NULL,
    quantity INTEGER NOT NULL,
    receiver TEXT NOT NULL,
    pay_status TEXT NOT NULL
);
-- >>> SEEDS
INSERT INTO publishers VALUES (1, '高等教育出版社', '北京', '赵立群', '010-58581101', 1954), (2, '人民邮电出版社', '北京', '孙雅婷', '010-81055001', 1953), (3, '机械工业出版社', '北京', '郑海峰', '010-88379800', 1952), (4, '清华大学出版社', '北京', '钱思远', '010-62770175', 1980), (5, '华东师范大学出版社', '上海', '许文澜', '021-62865500', 1957), (6, '电子工业出版社', '北京', '杜若飞', '010-88258888', 1982);
INSERT INTO suppliers VALUES (1, '北京学苑书业有限公司', '华北', '优良', 6, '010-88996655'), (2, '上海文华图书发行公司', '华东', '优良', 5, '021-66554433'), (3, '广州粤教图书配送中心', '华南', '合格', 4, '020-88112299'), (4, '成都蜀都教材发行站', '西南', '合格', 3, '028-87766551'), (5, '武汉江城教育书店', '华中', '受限', 2, '027-85566332'), (6, '南京金陵书城', '华东', '优良', 7, '025-93322110');
INSERT INTO departments VALUES (1, '计算机学院', '笃行楼', '吴振宇', 2860), (2, '经济管理学院', '明德楼', '李嘉宁', 2410), (3, '外国语学院', '文渊楼', '陈书华', 1580), (4, '机械工程学院', '求实楼', '赵铁成', 1920), (5, '数学科学学院', '格致楼', '林清源', 860), (6, '新闻传播学院', '汇文楼', '孙慕晴', 1120);
INSERT INTO majors VALUES (1, 1, '计算机科学与技术', 4, 320), (2, 1, '软件工程', 4, 300), (3, 1, '人工智能', 4, 180), (4, 2, '金融学', 4, 260), (5, 2, '会计学', 4, 240), (6, 2, '工商管理', 4, 220), (7, 3, '英语', 4, 200), (8, 3, '翻译', 4, 120), (9, 4, '机械设计制造及其自动化', 4, 280), (10, 4, '智能制造工程', 4, 160), (11, 5, '数学与应用数学', 4, 150), (12, 6, '新闻学', 4, 140);
INSERT INTO courses VALUES (1, '数据结构', 4.5, 1, '2025-2026-1'), (2, '操作系统', 4.0, 1, '2025-2026-2'), (3, '机器学习导论', 3.0, 1, '2025-2026-2'), (4, '计量经济学', 3.5, 2, '2025-2026-1'), (5, '中级财务会计', 4.0, 2, '2025-2026-1'), (6, '组织行为学', 3.0, 2, '2025-2026-2'), (7, '高级英语', 4.0, 3, '2025-2026-1'), (8, '笔译实务', 2.5, 3, '2025-2026-2'), (9, '机械原理', 4.5, 4, '2025-2026-1'), (10, '工业机器人技术', 3.0, 4, '2025-2026-2'), (11, '数学分析', 6.0, 5, '2025-2026-1'), (12, '高等数学(上)', 5.0, 5, '2022-2023-1'), (13, '新闻采访与写作', 3.5, 6, '2025-2026-1'), (14, '融合新闻报道', 3.0, 6, '2024-2025-2');
INSERT INTO textbooks VALUES (1, '9787040583924', '数据结构（C语言版）', '严蔚敏', 1, 3, 49.5, '必修教材'), (2, '9787115546081', '操作系统导论', '王涛', 2, 2, 59.8, '必修教材'), (3, '9787111633363', '机器学习', '周志华', 3, 1, 88.0, '选修教材'), (4, '9787040455597', '计量经济学', '李子奈', 1, 5, 42.0, '必修教材'), (5, '9787302518896', '中级财务会计（上）', '刘永泽', 4, 7, 55.0, '必修教材'), (6, '9787115479013', '组织行为学（第16版）', '斯蒂芬·罗宾斯', 2, 16, 79.0, '选修教材'), (7, '9787544670156', '高级英语（重排版）', '张汉熙', 5, 3, 38.5, '必修教材'), (8, '9787544659113', '英汉笔译教程', '陈宏薇', 5, 2, 35.0, '选修教材'), (9, '9787111668571', '机械原理', '孙桓', 3, 9, 46.5, '必修教材'), (10, '9787121420977', '工业机器人技术及应用', '张爱红', 6, 2, 45.0, '必修教材'), (11, '9787309156548', '数学分析（上册）', '陈纪修', 5, 3, 58.0, '必修教材'), (12, '9787040497368', '高等数学（上册）', '同济大学数学系', 1, 7, 45.0, '必修教材'), (13, '9787305225971', '新闻采访与写作', '丁柏铨', 4, 4, 39.8, '必修教材'), (14, '9787115430571', '融合新闻报道', '彭兰', 2, 1, 52.0, '选修教材'), (15, '9787115537966', 'Python编程：从入门到实践', '埃里克·马瑟斯', 2, 2, 89.0, '工具书'), (16, '9787544600009', '高等数学习题详解（自编讲义）', '数学科学学院教学组', 5, 6, 22.0, '自编讲义'), (17, '9787302550933', '线性代数', '丘维声', 4, 2, 36.0, '必修教材'), (18, '9787111703491', '会计学原理', '约翰·怀尔德', 3, 22, 68.0, '工具书');
INSERT INTO classes VALUES (1, '计科2201班', 1, 2022, '许建军', 42), (2, '计科2302班', 1, 2023, '韩雪梅', 45), (3, '软工2201班', 2, 2022, '孟庆华', 40), (4, '人工智能2301班', 3, 2023, '宋雨薇', 38), (5, '金融2201班', 4, 2022, '蒋一鸣', 44), (6, '会计2301班', 5, 2023, '陶慧敏', 46), (7, '工商管理2401班', 6, 2024, '董晓峰', 41), (8, '英语2202班', 7, 2022, '范文静', 39), (9, '翻译2301班', 8, 2023, '顾春妮', 35), (10, '机械2201班', 9, 2022, '冯国梁', 43), (11, '智造2401班', 10, 2024, '廖启帆', 37), (12, '新闻2301班', 12, 2023, '白鹭洲', 36);
INSERT INTO order_plans VALUES (1, '2024-2025', '1', 1, '2024-05-08', '吴振宇', '教务处批准'), (2, '2024-2025', '2', 1, '2024-11-15', '吴振宇', '教务处批准'), (3, '2024-2025', '1', 2, '2024-05-12', '李嘉宁', '教务处批准'), (4, '2024-2025', '2', 2, '2024-11-20', '李嘉宁', '已驳回'), (5, '2025-2026', '1', 3, '2025-05-06', '陈书华', '教务处批准'), (6, '2025-2026', '1', 4, '2025-05-18', '赵铁成', '院系已审'), (7, '2025-2026', '2', 5, '2025-11-10', '林清源', '草稿'), (8, '2025-2026', '2', 6, '2025-11-14', '孙慕晴', '院系已审');
INSERT INTO plan_items VALUES (1, 1, 1, 355, 49.5), (2, 1, 15, 120, 89.0), (3, 2, 2, 320, 59.8), (4, 2, 3, 180, 88.0), (5, 3, 5, 240, 55.0), (6, 3, 18, 150, 68.0), (7, 4, 6, 220, 79.0), (8, 5, 7, 200, 38.5), (9, 5, 8, 120, 35.0), (10, 6, 9, 280, 46.5), (11, 6, 10, 160, 45.0), (12, 7, 11, 150, 58.0), (13, 7, 16, 150, 22.0), (14, 7, 17, 120, 36.0), (15, 8, 13, 140, 39.8), (16, 8, 14, 110, 52.0);
INSERT INTO purchase_orders VALUES (1, 1, '2024-06-01', '2024-08-20', 26170.0, '全部到货'), (2, 2, '2024-12-05', '2025-02-15', 30680.0, '全部到货'), (3, 2, '2025-05-20', '2025-07-20', 21180.0, '全部到货'), (4, 6, '2024-06-03', '2024-08-25', 10780.0, '全部到货'), (5, 3, '2023-06-02', '2023-08-25', 19200.0, '全部到货'), (6, 4, '2025-06-15', '2025-08-30', 6168.0, '部分到货'), (7, 1, '2026-04-15', '2026-07-31', 10500.0, '部分到货'), (8, 2, '2025-06-20', '2025-09-05', 10390.0, '部分到货'), (9, 2, '2023-12-04', '2024-02-20', 14760.0, '已退单'), (10, 6, '2023-06-10', '2023-08-25', 3186.0, '全部到货'), (11, 2, '2026-04-10', '2026-06-20', 6840.0, '全部到货');
INSERT INTO po_items VALUES (1, 1, 1, 355, 46.0, 355), (2, 1, 15, 120, 82.0, 118), (3, 2, 2, 320, 52.0, 320), (4, 2, 3, 180, 78.0, 180), (5, 3, 5, 240, 49.5, 240), (6, 3, 18, 150, 62.0, 150), (7, 4, 7, 200, 35.0, 200), (8, 4, 8, 120, 31.5, 118), (9, 5, 9, 280, 44.0, 280), (10, 5, 10, 160, 43.0, 160), (11, 6, 7, 120, 35.5, 120), (12, 6, 8, 60, 31.8, 0), (13, 7, 11, 150, 54.0, 150), (14, 7, 16, 120, 20.0, 60), (15, 8, 13, 140, 36.5, 60), (16, 8, 14, 110, 48.0, 0), (17, 9, 12, 360, 41.0, 0), (18, 10, 1, 42, 46.0, 42), (19, 10, 17, 38, 33.0, 38), (20, 11, 3, 90, 76.0, 90);
INSERT INTO arrivals VALUES (1, 1, '2024-07-15', '教材科1号仓', '成国栋', 355, 0), (2, 1, '2024-08-01', '教材科1号仓', '成国栋', 118, 2), (3, 2, '2025-01-10', '教材科2号仓', '何静怡', 500, 0), (4, 3, '2025-06-28', '教材科2号仓', '何静怡', 240, 0), (5, 5, '2023-08-12', '教材科3号仓', '戚美凤', 440, 0), (6, 4, '2024-07-20', '教材科1号仓', '戚美凤', 200, 0), (7, 4, '2024-08-12', '教材科1号仓', '戚美凤', 118, 2), (8, 6, '2025-07-18', '教材科1号仓', '成国栋', 120, 0), (9, 7, '2026-05-28', '教材科3号仓', '何静怡', 210, 0), (10, 8, '2026-03-05', '教材科2号仓', '成国栋', 60, 0), (11, 9, '2024-01-15', '教材科2号仓', '戚美凤', 0, 360), (12, 10, '2023-07-22', '教材科1号仓', '戚美凤', 80, 0), (13, 11, '2026-05-30', '教材科2号仓', '何静怡', 90, 0);
INSERT INTO distributions VALUES (1, 1, 1, '2024-09-02', 42, '许建军', '已缴费'), (2, 3, 1, '2024-09-02', 40, '孟庆华', '已缴费'), (3, 4, 3, '2025-03-06', 38, '宋雨薇', '待缴费'), (4, 2, 2, '2025-03-10', 45, '韩雪梅', '已缴费'), (5, 5, 5, '2024-09-05', 44, '蒋一鸣', '已缴费'), (6, 6, 5, '2024-09-05', 46, '陶慧敏', '已缴费'), (7, 8, 7, '2025-09-08', 39, '范文静', '已缴费'), (8, 9, 8, '2025-03-12', 35, '顾春妮', '已减免'), (9, 10, 9, '2023-09-10', 43, '冯国梁', '已缴费'), (10, 11, 10, '2025-03-15', 37, '廖启帆', '待缴费'), (11, 12, 13, '2026-03-10', 36, '白鹭洲', '已缴费'), (12, 1, 15, '2024-10-08', 42, '许建军', '已缴费'), (13, 7, 6, '2025-03-18', 41, '董晓峰', '待缴费'), (14, 4, 15, '2025-03-06', 38, '宋雨薇', '已缴费'), (15, 3, 15, '2024-10-08', 40, '孟庆华', '已缴费'), (16, 5, 18, '2024-09-05', 44, '蒋一鸣', '已减免'), (17, 1, 12, '2022-09-05', 42, '许建军', '已缴费'), (18, 5, 12, '2022-09-05', 44, '蒋一鸣', '已缴费'), (19, 2, 3, '2026-06-05', 45, '韩雪梅', '已缴费');
