-- SQLSparrow schema s0498 · 领域=政务 · naming=en · comments=no
-- 子域=退役军人服务与优抚（待遇申请/抚恤发放/就业培训/纪念活动/走访慰问）
-- >>> DDL
CREATE TABLE veterans (
    veteran_id INTEGER PRIMARY KEY,
    veteran_name TEXT NOT NULL,
    gender TEXT NOT NULL,
    birth_year INTEGER NOT NULL,
    service_branch TEXT NOT NULL,
    enlist_year INTEGER NOT NULL,
    discharge_year INTEGER NOT NULL,
    veteran_type TEXT NOT NULL,
    district TEXT NOT NULL,
    phone TEXT NOT NULL
);
CREATE TABLE service_centers (
    center_id INTEGER PRIMARY KEY,
    center_name TEXT NOT NULL,
    district TEXT NOT NULL,
    address TEXT NOT NULL,
    staff_count INTEGER NOT NULL,
    opened_date TEXT NOT NULL
);
CREATE TABLE benefit_programs (
    program_id INTEGER PRIMARY KEY,
    program_name TEXT NOT NULL,
    program_type TEXT NOT NULL,
    std_amount REAL NOT NULL,
    issuing_dept TEXT NOT NULL
);
CREATE TABLE benefit_applications (
    apply_id INTEGER PRIMARY KEY,
    veteran_id INTEGER NOT NULL REFERENCES veterans(veteran_id),
    program_id INTEGER NOT NULL REFERENCES benefit_programs(program_id),
    apply_date TEXT NOT NULL,
    status TEXT NOT NULL,
    approval_date TEXT
);
CREATE TABLE benefit_payments (
    payment_id INTEGER PRIMARY KEY,
    apply_id INTEGER NOT NULL REFERENCES benefit_applications(apply_id),
    pay_period TEXT NOT NULL,
    amount REAL NOT NULL,
    pay_date TEXT NOT NULL,
    pay_method TEXT NOT NULL
);
CREATE TABLE training_courses (
    course_id INTEGER PRIMARY KEY,
    course_name TEXT NOT NULL,
    category TEXT NOT NULL,
    center_id INTEGER NOT NULL REFERENCES service_centers(center_id),
    start_date TEXT NOT NULL,
    weeks INTEGER NOT NULL,
    quota INTEGER NOT NULL
);
CREATE TABLE training_enrollments (
    enroll_id INTEGER PRIMARY KEY,
    course_id INTEGER NOT NULL REFERENCES training_courses(course_id),
    veteran_id INTEGER NOT NULL REFERENCES veterans(veteran_id),
    enroll_date TEXT NOT NULL,
    attend_status TEXT NOT NULL,
    final_score REAL
);
CREATE TABLE memorial_events (
    event_id INTEGER PRIMARY KEY,
    event_name TEXT NOT NULL,
    event_date TEXT NOT NULL,
    center_id INTEGER NOT NULL REFERENCES service_centers(center_id),
    event_type TEXT NOT NULL,
    capacity INTEGER NOT NULL
);
CREATE TABLE event_participants (
    part_id INTEGER PRIMARY KEY,
    event_id INTEGER NOT NULL REFERENCES memorial_events(event_id),
    veteran_id INTEGER NOT NULL REFERENCES veterans(veteran_id),
    signup_date TEXT NOT NULL,
    attended TEXT NOT NULL
);
CREATE TABLE home_visits (
    visit_id INTEGER PRIMARY KEY,
    veteran_id INTEGER NOT NULL REFERENCES veterans(veteran_id),
    visitor_name TEXT NOT NULL,
    visit_date TEXT NOT NULL,
    visit_type TEXT NOT NULL,
    issue_reported TEXT NOT NULL,
    assist_amount REAL NOT NULL DEFAULT 0
);
-- >>> SEEDS
INSERT INTO veterans VALUES (1, '郑守业', '男', 1962, '陆军', 1980, 1984, '参战退役军人', '拱墅区', '13857102341'), (2, '韩雪松', '男', 1958, '海军', 1976, 1981, '参战退役军人', '上城区', '13967214580'), (3, '吴长根', '男', 1965, '武警', 1983, 1988, '带病回乡退役军人', '拱墅区', '13675840219'), (4, '罗启明', '男', 1970, '空军', 1988, 1992, '普通退役军人', '西湖区', '13564789023'), (5, '冯淑珍', '女', 1968, '陆军', 1986, 1990, '参战退役军人', '滨江区', '13857091264'), (6, '何立春', '男', 1955, '火箭军', 1974, 1980, '伤残退役军人', '上城区', '13705843172'), (7, '蒋向东', '男', 1974, '武警', 1992, 1996, '普通退役军人', '拱墅区', '13357190284'), (8, '杜春来', '男', 1961, '陆军', 1979, 1983, '带病回乡退役军人', '拱墅区', '13609547821'), (9, '阎晓峰', '男', 1985, '海军', 2003, 2008, '普通退役军人', '滨江区', '13905713846'), (10, '彭祖怡', '女', 1990, '空军', 2008, 2013, '普通退役军人', '西湖区', '13587960213'), (11, '邱振邦', '男', 1967, '火箭军', 1985, 1990, '参战退役军人', '拱墅区', '13827490516'), (12, '阮成业', '男', 1959, '陆军', 1978, 1982, '伤残退役军人', '上城区', '13734510862'), (13, '邵一鸣', '男', 1988, '武警', 2006, 2011, '普通退役军人', '滨江区', '13657821039'), (14, '童世坤', '男', 1963, '海军', 1981, 1985, '带病回乡退役军人', '拱墅区', '13968204715');
INSERT INTO service_centers VALUES (1, '拱墅区退役军人服务中心', '拱墅区', '湖墅南路231号', 12, '2019-05-08'), (2, '上城区退役军人服务中心', '上城区', '中河中路102号', 10, '2019-06-15'), (3, '西湖区退役军人服务中心', '西湖区', '文二路388号', 9, '2019-07-20'), (4, '滨江区退役军人服务中心', '滨江区', '江南大道588号', 8, '2020-03-11'), (5, '拱墅区米市巷退役军人服务站', '拱墅区', '米市巷弄堂12号', 4, '2021-04-26');
INSERT INTO benefit_programs VALUES (1, '参战退役军人生活补助', '定期抚恤', 9600.00, '退役军人事务局'), (2, '伤残抚恤金', '定期抚恤', 42480.00, '退役军人事务局'), (3, '带病回乡生活补助', '定期抚恤', 8400.00, '退役军人事务局'), (4, '春节走访慰问金', '慰问金', 1000.00, '退役军人事务局'), (5, '八一慰问金', '慰问金', 800.00, '退役军人事务局'), (6, '退役军人创业贷款贴息', '贴息', 6000.00, '退役军人事务局'), (7, '一次性困难帮扶金', '一次性补助', 5000.00, '退役军人事务局'), (8, '技能培训补贴', '一次性补助', 3000.00, '退役军人事务局');
INSERT INTO benefit_applications VALUES (1, 1, 1, '2022-01-10', '已批准', '2022-01-25'), (2, 2, 1, '2022-01-12', '已批准', '2022-01-28'), (3, 6, 2, '2022-02-08', '已批准', '2022-02-20'), (4, 3, 3, '2022-03-15', '已批准', '2022-03-30'), (5, 8, 3, '2023-01-18', '已批准', '2023-02-01'), (6, 14, 3, '2023-02-10', '已批准', '2023-02-25'), (7, 4, 6, '2023-05-20', '已批准', '2023-06-05'), (8, 9, 8, '2023-09-12', '已批准', '2023-09-28'), (9, 5, 8, '2024-03-08', '已批准', '2024-03-22'), (10, 10, 6, '2024-06-15', '已驳回', NULL), (11, 11, 7, '2024-11-05', '已批准', '2024-11-20'), (12, 13, 8, '2025-04-18', '已批准', '2025-05-06'), (13, 12, 2, '2025-08-20', '受理中', NULL), (14, 7, 3, '2025-10-12', '已批准', '2025-10-27'), (15, 9, 6, '2026-03-15', '受理中', NULL), (16, 10, 7, '2026-05-20', '待补充材料', NULL);
INSERT INTO benefit_payments VALUES (1, 1, '2022上半年', 4800.00, '2022-07-05', '银行代发'), (2, 1, '2022下半年', 4800.00, '2023-01-10', '银行代发'), (3, 2, '2022上半年', 4800.00, '2022-07-05', '银行代发'), (4, 3, '2022年度', 42480.00, '2022-03-05', '银行代发'), (5, 4, '2022年度', 8400.00, '2022-04-10', '社保卡'), (6, 5, '2023年度', 8400.00, '2023-02-15', '社保卡'), (7, 6, '2023年度', 8400.00, '2023-03-05', '社保卡'), (8, 7, '2023年度', 6000.00, '2023-06-20', '银行代发'), (9, 8, '2023下半年', 3000.00, '2023-10-09', '银行代发'), (10, 9, '2024上半年', 3000.00, '2024-04-08', '银行代发'), (11, 11, '2024年度', 5000.00, '2024-12-02', '银行代发'), (12, 12, '2025上半年', 3000.00, '2025-05-20', '银行代发'), (13, 14, '2025年度', 8400.00, '2025-11-08', '社保卡'), (14, 1, '2023上半年', 4800.00, '2023-07-06', '银行代发');
INSERT INTO training_courses VALUES (1, '无人机飞手技能培训', '技能培训', 1, '2023-04-10', 8, 30), (2, '电商运营实战班', '创业辅导', 2, '2023-09-04', 6, 40), (3, '冷链仓储管理员认证', '技能培训', 1, '2024-03-18', 10, 25), (4, '货车驾驶A2增驾培训', '技能培训', 3, '2024-05-13', 12, 20), (5, '成考冲刺学历提升班', '学历提升', 2, '2024-08-26', 14, 50), (6, '军创企业财税训练营', '创业辅导', 4, '2025-03-24', 5, 30), (7, '消防设施操作员培训', '技能培训', 1, '2025-09-08', 9, 35), (8, '咖啡师职业技能班', '技能培训', 4, '2026-03-02', 6, 20);
INSERT INTO training_enrollments VALUES (1, 1, 1, '2023-03-28', '结业', 88.0), (2, 1, 3, '2023-03-30', '结业', 76.0), (3, 2, 4, '2023-08-25', '结业', 92.0), (4, 2, 9, '2023-08-27', '未结业', 55.0), (5, 3, 5, '2024-03-05', '结业', 85.0), (6, 3, 7, '2024-03-06', '结业', 81.0), (7, 4, 2, '2024-04-22', '结业', 90.0), (8, 5, 10, '2024-08-15', '结业', 87.0), (9, 5, 13, '2024-08-16', '在训', NULL), (10, 6, 4, '2025-03-12', '结业', 94.0), (11, 6, 11, '2025-03-13', '结业', 82.0), (12, 7, 8, '2025-08-25', '在训', NULL), (13, 7, 1, '2025-08-26', '在训', NULL), (14, 8, 9, '2026-02-20', '退训', NULL);
INSERT INTO memorial_events VALUES (1, '清明祭扫革命烈士陵园', '2022-04-05', 1, '纪念活动', 120), (2, '八一建军节座谈会', '2022-08-01', 2, '纪念活动', 80), (3, '光荣牌集中悬挂仪式', '2023-05-20', 1, '荣誉表彰', 60), (4, '退役军人保障法宣讲', '2023-11-15', 3, '政策宣讲', 150), (5, '烈士纪念日公祭活动', '2024-09-30', 2, '纪念活动', 200), (6, '老兵口述历史分享会', '2025-07-18', 1, '纪念活动', 90), (7, '优抚政策进社区宣讲', '2025-11-08', 5, '政策宣讲', 100), (8, '建军98周年表彰大会', '2026-08-01', 1, '荣誉表彰', 150);
INSERT INTO event_participants VALUES (1, 1, 1, '2022-03-28', '已参加'), (2, 1, 3, '2022-03-30', '已参加'), (3, 2, 2, '2022-07-20', '已参加'), (4, 2, 4, '2022-07-22', '未参加'), (5, 3, 6, '2023-05-08', '已参加'), (6, 3, 11, '2023-05-10', '已参加'), (7, 4, 5, '2023-11-01', '已参加'), (8, 5, 12, '2024-09-15', '已参加'), (9, 5, 2, '2024-09-16', '已参加'), (10, 6, 8, '2025-07-05', '已参加'), (11, 6, 13, '2025-07-06', '未参加'), (12, 7, 14, '2025-10-28', '已参加'), (13, 8, 1, '2026-07-25', '已参加'), (14, 8, 11, '2026-07-26', '已参加');
INSERT INTO home_visits VALUES (1, 1, '沈慧芳', '2022-06-15', '常态化联系', '无', 0.00), (2, 3, '沈慧芳', '2023-01-18', '节日慰问', '高血压随访', 500.00), (3, 8, '沈慧芳', '2023-06-20', '困难摸排', '住院费用压力', 3000.00), (4, 2, '陈志明', '2024-01-12', '节日慰问', '无', 1000.00), (5, 14, '陈志明', '2024-01-15', '节日慰问', '独居老人照料', 1000.00), (6, 6, '王亚楠', '2024-04-22', '常态化联系', '辅助器具更换', 0.00), (7, 12, '王亚楠', '2025-02-05', '节日慰问', '无', 800.00), (8, 11, '王亚楠', '2025-06-18', '困难摸排', '子女就业咨询', 0.00), (9, 4, '李文静', '2025-09-10', '常态化联系', '无', 0.00), (10, 9, '李文静', '2026-01-20', '节日慰问', '无', 800.00), (11, 10, '李文静', '2026-03-25', '常态化联系', '求职辅导需求', 0.00), (12, 13, '周明磊', '2026-05-12', '困难摸排', '创业资金缺口', 0.00);
