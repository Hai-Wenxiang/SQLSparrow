-- SQLSparrow schema s0402 · 领域=教务 · naming=en · comments=no
-- >>> DDL
CREATE TABLE colleges (
    college_id INTEGER PRIMARY KEY,
    college_name TEXT NOT NULL,
    campus TEXT NOT NULL,
    contact_phone TEXT,
    established_year INTEGER NOT NULL
);
CREATE TABLE students (
    student_id INTEGER PRIMARY KEY,
    student_name TEXT NOT NULL,
    college_id INTEGER NOT NULL REFERENCES colleges(college_id),
    grade TEXT NOT NULL,
    major TEXT NOT NULL,
    completed_credits INTEGER NOT NULL DEFAULT 0,
    phone TEXT
);
CREATE TABLE gown_styles (
    style_id INTEGER PRIMARY KEY,
    style_name TEXT NOT NULL,
    degree_level TEXT NOT NULL,
    color TEXT NOT NULL,
    rental_price REAL NOT NULL,
    deposit REAL NOT NULL
);
CREATE TABLE size_batches (
    batch_id INTEGER PRIMARY KEY,
    style_id INTEGER NOT NULL REFERENCES gown_styles(style_id),
    size_code TEXT NOT NULL,
    quantity INTEGER NOT NULL,
    supplier TEXT NOT NULL,
    arrive_date TEXT NOT NULL
);
CREATE TABLE ceremonies (
    ceremony_id INTEGER PRIMARY KEY,
    ceremony_name TEXT NOT NULL,
    ceremony_date TEXT NOT NULL,
    venue TEXT NOT NULL,
    graduate_count INTEGER NOT NULL
);
CREATE TABLE pickup_points (
    point_id INTEGER PRIMARY KEY,
    point_name TEXT NOT NULL,
    location TEXT NOT NULL,
    manager TEXT NOT NULL,
    capacity INTEGER NOT NULL
);
CREATE TABLE rental_orders (
    order_id INTEGER PRIMARY KEY,
    student_id INTEGER NOT NULL REFERENCES students(student_id),
    style_id INTEGER NOT NULL REFERENCES gown_styles(style_id),
    size_code TEXT NOT NULL,
    ceremony_id INTEGER NOT NULL REFERENCES ceremonies(ceremony_id),
    order_date TEXT NOT NULL,
    pickup_date TEXT,
    rental_fee REAL NOT NULL,
    status TEXT NOT NULL
);
CREATE TABLE order_payments (
    payment_id INTEGER PRIMARY KEY,
    order_id INTEGER NOT NULL REFERENCES rental_orders(order_id),
    fee_type TEXT NOT NULL,
    amount REAL NOT NULL,
    pay_method TEXT NOT NULL,
    pay_date TEXT NOT NULL
);
CREATE TABLE returns (
    return_id INTEGER PRIMARY KEY,
    order_id INTEGER NOT NULL REFERENCES rental_orders(order_id),
    return_date TEXT NOT NULL,
    gown_condition TEXT NOT NULL,
    processing_min INTEGER NOT NULL DEFAULT 0,
    inspector TEXT NOT NULL
);
CREATE TABLE damage_charges (
    charge_id INTEGER PRIMARY KEY,
    return_id INTEGER NOT NULL REFERENCES returns(return_id),
    damage_desc TEXT NOT NULL,
    charge_amount REAL NOT NULL,
    settle_status TEXT NOT NULL
);
CREATE TABLE volunteers (
    shift_id INTEGER PRIMARY KEY,
    student_id INTEGER NOT NULL REFERENCES students(student_id),
    ceremony_id INTEGER NOT NULL REFERENCES ceremonies(ceremony_id),
    point_id INTEGER NOT NULL REFERENCES pickup_points(point_id),
    shift_date TEXT NOT NULL,
    duty_role TEXT NOT NULL,
    service_hours REAL NOT NULL DEFAULT 0
);
-- >>> SEEDS
INSERT INTO colleges VALUES (1, '机械工程学院', '翠屏校区', '0571-88201001', 1958), (2, '计算机学院', '翠屏校区', '0571-88201002', 1985), (3, '经济管理学院', '文汇校区', '0571-88201003', 1982), (4, '医学院', '白杨校区', '0571-88201004', 1956), (5, '生命科学学院', '白杨校区', '0571-88201005', 1978), (6, '人文学院', '文汇校区', '0571-88201006', 1975);
INSERT INTO students VALUES (1, '陈嘉树', 1, '2018级', '机械工程', 172, '13800011001'), (2, '林晚晴', 1, '2018级', '工业设计', 168, '13800011002'), (3, '沈若鸿', 5, '2019级', '分子生物学', 84, '13800011003'), (4, '顾之尧', 2, '2019级', '软件工程', 176, '13800011004'), (5, '苏念安', 2, '2020级', '数据科学', 148, '13800011005'), (6, '陆天泽', 3, '2019级', '会计学', 170, '13800011006'), (7, '姜雨薇', 3, '2020级', '金融学', 152, '13800011007'), (8, '卫东旭', 4, '2019级', '临床医学', 188, '13800011008'), (9, '温书宁', 4, '2020级', '护理学', 160, '13800011009'), (10, '程一鸣', 1, '2021级', '机器人工程', 165, '13800011010'), (11, '岳晓彤', 6, '2020级', '中国现当代文学', 90, '13800011011'), (12, '邵柏舟', 2, '2021级', '人工智能', 158, '13800011012'), (13, '童语汐', 3, '2022级', '国际经济与贸易', 149, '13800011013'), (14, '齐慕远', 5, '2023级', '材料物理', 78, '13800011014'), (15, '韩沐阳', 1, '2022级', '车辆工程', 163, '13800011015');
INSERT INTO gown_styles VALUES (1, '学士服·经典黑', '学士', '黑色', 45.00, 100.00), (2, '学士服·绲金边', '学士', '黑金', 55.00, 120.00), (3, '硕士服·藏青蓝', '硕士', '藏青', 60.00, 130.00), (4, '硕士服·绲银边', '硕士', '藏青银', 70.00, 150.00), (5, '博士服·猩红垂布', '博士', '黑红', 85.00, 180.00), (6, '导师服·全猩红', '博士', '全红', 110.00, 200.00);
INSERT INTO size_batches VALUES (1, 1, 'M', 220, '苏纺集团', '2022-05-28'), (2, 1, 'L', 260, '苏纺集团', '2022-05-28'), (3, 3, 'M', 120, '杭锦服饰', '2022-06-02'), (4, 2, 'L', 180, '苏纺集团', '2023-05-30'), (5, 4, 'M', 90, '杭锦服饰', '2023-06-03'), (6, 5, 'L', 45, '京华礼服厂', '2023-06-05'), (7, 1, 'XL', 150, '苏纺集团', '2024-05-31'), (8, 3, 'XL', 95, '杭锦服饰', '2024-06-04'), (9, 6, 'M', 20, '京华礼服厂', '2025-06-01'), (10, 2, 'M', 200, '苏纺集团', '2025-06-02'), (11, 4, 'L', 88, '杭锦服饰', '2026-06-05'), (12, 5, 'XL', 30, '京华礼服厂', '2026-06-06');
INSERT INTO ceremonies VALUES (1, '2022届毕业典礼', '2022-06-18', '露天体育场', 3200), (2, '2023届毕业典礼', '2023-06-17', '露天体育场', 3350), (3, '2024届毕业典礼', '2024-06-15', '大礼堂', 3400), (4, '2025届毕业典礼', '2025-06-21', '大礼堂', 3520), (5, '2026届毕业典礼', '2026-06-20', '露天体育场', 3680);
INSERT INTO pickup_points VALUES (1, '银杏广场A区', '东门银杏广场', '马俊', 200), (2, '图书馆北广场', '图书馆北侧', '韩雪', 150), (3, '体育馆东门', '体育馆东通道', '郑楠', 180), (4, '大学生活动中心', '活动中心一层大厅', '冯蕾', 120), (5, '南苑宿舍区', '南苑篮球场', '高翔', 160), (6, '研究生院楼前', '研究生院广场', '沈玉', 100);
INSERT INTO rental_orders VALUES (1, 1, 1, 'L', 1, '2022-05-20', '2022-06-10', 45.00, '已归还'), (2, 2, 1, 'M', 1, '2022-05-21', '2022-06-11', 45.00, '已归还'), (3, 3, 3, 'M', 1, '2022-05-23', '2022-06-12', 60.00, '逾期未还'), (4, 4, 2, 'L', 2, '2023-05-22', '2023-06-09', 55.00, '已归还'), (5, 5, 4, 'M', 2, '2023-05-24', NULL, 70.00, '已取消'), (6, 6, 1, 'XL', 2, '2023-05-26', '2023-06-10', 45.00, '已归还'), (7, 7, 3, 'XL', 3, '2024-05-25', '2024-06-08', 60.00, '已归还'), (8, 8, 5, 'L', 3, '2024-05-27', '2024-06-09', 85.00, '已归还'), (9, 9, 1, 'M', 3, '2024-05-28', '2024-06-10', 45.00, '逾期未还'), (10, 10, 2, 'M', 4, '2025-05-24', '2025-06-12', 55.00, '已归还'), (11, 11, 6, 'M', 4, '2025-05-26', '2025-06-12', 110.00, '已归还'), (12, 12, 4, 'L', 4, '2025-05-28', NULL, 70.00, '已预订'), (13, 13, 1, 'L', 5, '2026-05-26', '2026-06-09', 45.00, '已领取'), (14, 14, 3, 'L', 5, '2026-05-27', '2026-06-10', 60.00, '已领取'), (15, 15, 5, 'XL', 5, '2026-05-28', NULL, 85.00, '已预订');
INSERT INTO order_payments VALUES (1, 1, '租金', 45.00, '微信', '2022-05-20'), (2, 1, '押金', 100.00, '微信', '2022-05-20'), (3, 2, '租金', 45.00, '支付宝', '2022-05-21'), (4, 3, '租金', 60.00, '校园卡', '2022-05-23'), (5, 4, '租金', 55.00, '支付宝', '2023-05-22'), (6, 4, '押金', 120.00, '支付宝', '2023-05-22'), (7, 5, '押金', 150.00, '微信', '2023-05-24'), (8, 6, '租金', 45.00, '微信', '2023-05-26'), (9, 7, '租金', 60.00, '支付宝', '2024-05-25'), (10, 8, '租金', 85.00, '校园卡', '2024-05-27'), (11, 8, '押金', 180.00, '校园卡', '2024-05-27'), (12, 9, '租金', 45.00, '微信', '2024-05-28'), (13, 10, '租金', 55.00, '支付宝', '2025-05-24'), (14, 11, '租金', 110.00, '微信', '2025-05-26'), (15, 12, '租金', 70.00, '微信', '2025-05-28'), (16, 12, '押金', 150.00, '支付宝', '2025-05-28'), (17, 13, '租金', 45.00, '支付宝', '2026-05-26'), (18, 14, '租金', 60.00, '微信', '2026-05-27'), (19, 14, '押金', 130.00, '微信', '2026-05-27'), (20, 15, '租金', 85.00, '校园卡', '2026-05-28');
INSERT INTO returns VALUES (1, 1, '2022-06-15', '需干洗', 12, '马俊'), (2, 2, '2022-06-15', '完好', 8, '马俊'), (3, 4, '2023-06-14', '需干洗', 10, '韩雪'), (4, 6, '2023-06-16', '破损', 25, '郑楠'), (5, 7, '2024-06-13', '完好', 9, '冯蕾'), (6, 8, '2024-06-13', '需干洗', 11, '高翔'), (7, 10, '2025-06-17', '破损', 22, '沈玉'), (8, 11, '2025-06-18', '完好', 7, '沈玉');
INSERT INTO damage_charges VALUES (1, 1, '干洗费', 15.00, '已缴纳'), (2, 3, '干洗费', 15.00, '已缴纳'), (3, 4, '下摆撕裂修补费', 30.00, '已缴纳'), (4, 6, '流苏丢失赔偿', 40.00, '未缴纳'), (5, 7, '袖口纽扣崩落赔偿', 10.00, '已减免'), (6, 7, '方巾染色清洗费', 12.00, '已缴纳');
INSERT INTO volunteers VALUES (1, 12, 5, 1, '2026-06-19', '登记发放', 6.0), (2, 13, 5, 1, '2026-06-20', '登记发放', 6.5), (3, 14, 5, 2, '2026-06-19', '引导咨询', 5.5), (4, 15, 5, 2, '2026-06-20', '验收回收', 6.0), (5, 10, 4, 3, '2025-06-21', '验收回收', 5.5), (6, 11, 4, 3, '2025-06-20', '登记发放', 6.0), (7, 7, 3, 4, '2024-06-15', '引导咨询', 5.0), (8, 9, 3, 5, '2024-06-14', '登记发放', 6.0), (9, 4, 2, 6, '2023-06-17', '引导咨询', 5.5), (10, 5, 2, 6, '2023-06-17', '验收回收', 6.0);
