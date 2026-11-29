-- SQLSparrow schema s0242 · 领域=教务 · naming=en · comments=no
-- 业务子域：中外合作办学（合作院校/双学位项目/项目学生/学分互认）
-- >>> DDL
CREATE TABLE partner_universities (
    uni_id INTEGER PRIMARY KEY,
    uni_name TEXT NOT NULL,
    country TEXT NOT NULL,
    qs_rank INTEGER NOT NULL,
    agreement_date TEXT NOT NULL,
    contact_person TEXT NOT NULL
);
CREATE TABLE joint_programs (
    program_id INTEGER PRIMARY KEY,
    uni_id INTEGER NOT NULL REFERENCES partner_universities(uni_id),
    program_name TEXT NOT NULL,
    degree_type TEXT NOT NULL,
    tuition_domestic REAL NOT NULL,
    tuition_foreign REAL NOT NULL,
    language_req TEXT NOT NULL,
    start_year INTEGER NOT NULL,
    status TEXT NOT NULL
);
CREATE TABLE enrolled_students (
    student_id INTEGER PRIMARY KEY,
    program_id INTEGER NOT NULL REFERENCES joint_programs(program_id),
    name TEXT NOT NULL,
    gender TEXT NOT NULL,
    cohort_year INTEGER NOT NULL,
    gpa REAL NOT NULL,
    ielts REAL NOT NULL,
    overseas_status TEXT NOT NULL
);
CREATE TABLE credit_transfers (
    transfer_id INTEGER PRIMARY KEY,
    student_id INTEGER NOT NULL REFERENCES enrolled_students(student_id),
    foreign_course TEXT NOT NULL,
    domestic_course TEXT NOT NULL,
    credits REAL NOT NULL,
    grade INTEGER NOT NULL,
    approved_by TEXT NOT NULL,
    transfer_date TEXT NOT NULL
);
-- >>> SEEDS
INSERT INTO partner_universities VALUES (1, '曼彻斯特大学', '英国', 34, '2022-03-15', '陈立群'), (2, '慕尼黑工业大学', '德国', 37, '2022-06-20', '赵婉婷'), (3, '昆士兰大学', '澳大利亚', 43, '2023-04-11', '林建军'), (4, '多伦多大学', '加拿大', 21, '2023-09-05', '许静怡'), (5, '代尔夫特理工大学', '荷兰', 47, '2024-05-28', '何俊生'), (6, '巴黎高等商学院', '法国', 55, '2025-03-19', '傅晓岚');
INSERT INTO joint_programs VALUES (1, 1, '机械工程（中英双学位）', '本科双学位', 68000, 22000, '雅思6.5', 2023, '招生中'), (2, 2, '智能制造（中德合作）', '本科双学位', 62000, 18000, '德语B1或雅思6.0', 2023, '招生中'), (3, 4, '计算机科学（中加双学位）', '本科双学位', 75000, 28000, '雅思6.5', 2024, '招生中'), (4, 3, '国际商务（中澳本硕连读）', '本硕连读', 58000, 32000, '雅思6.0', 2024, '评估中'), (5, 5, '土木工程（中荷双学位）', '本科双学位', 60000, 15000, '雅思6.0', 2025, '暂停招生'), (6, 6, '奢侈品管理（中法双学位）', '硕士双学位', 88000, 25000, '雅思7.0', 2026, '招生中');
INSERT INTO enrolled_students VALUES (1, 1, '沈一鸣', '男', 2023, 3.62, 7.0, '在国外就读'), (2, 1, '许安然', '女', 2023, 3.48, 6.5, '在国外就读'), (3, 1, '朱浩宇', '男', 2023, 3.15, 6.5, '在读本校'), (4, 2, '顾清越', '女', 2023, 3.77, 6.0, '在国外就读'), (5, 2, '韩志斌', '男', 2023, 2.94, 5.5, '已退出'), (6, 2, '聂海霞', '女', 2024, 3.51, 6.5, '在读本校'), (7, 3, '方子墨', '男', 2024, 3.83, 7.0, '在国外就读'), (8, 3, '姜雨桐', '女', 2024, 3.29, 6.5, '在读本校'), (9, 3, '祁乐言', '男', 2024, 3.05, 6.0, '休学'), (10, 4, '闵思颖', '女', 2024, 3.66, 6.5, '在读本校'), (11, 4, '柏俊杰', '男', 2025, 3.12, 6.0, '在读本校'), (12, 5, '华晓雯', '女', 2025, 3.40, 6.5, '在读本校'), (13, 5, '浦俊豪', '男', 2025, 2.86, 5.5, '已退出'), (14, 6, '宣雨晴', '女', 2026, 3.58, 7.5, '在读本校'), (15, 6, '富文瀚', '男', 2026, 3.21, 6.5, '在读本校');
INSERT INTO credit_transfers VALUES (1, 1, 'Thermofluids 2', '传热学与流体力学', 20, 78, '机械学院教学委员会', '2024-07-05'), (2, 1, 'Mechanics of Materials', '材料力学', 15, 85, '机械学院教学委员会', '2024-07-05'), (3, 2, 'Digital Electronics', '数字电子技术', 15, 72, '机械学院教学委员会', '2024-07-08'), (4, 4, 'Werkstoffkunde', '工程材料基础', 10, 81, '智能制造项目组', '2025-01-16'), (5, 4, 'Fertigungstechnik', '先进制造技术', 10, 76, '智能制造项目组', '2025-01-16'), (6, 7, 'Distributed Systems', '分布式系统', 15, 88, '计算机学院教务办', '2025-06-30'), (7, 7, 'Machine Learning', '机器学习导论', 15, 91, '计算机学院教务办', '2025-06-30'), (8, 7, 'Operating Systems', '操作系统', 10, 74, '计算机学院教务办', '2025-06-30'), (9, 1, 'Control Systems', '自动控制原理', 15, 69, '机械学院教学委员会', '2025-07-04'), (10, 2, 'Signal Processing', '信号与系统', 10, 83, '机械学院教学委员会', '2025-07-04'), (11, 4, 'Technische Mechanik', '理论力学', 10, 88, '智能制造项目组', '2026-01-20'), (12, 7, 'Computer Networks', '计算机网络', 10, 79, '计算机学院教务办', '2026-01-22');
