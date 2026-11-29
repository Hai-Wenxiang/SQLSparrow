-- SQLSparrow schema s0542 · 领域=教务 · naming=en · comments=no
-- 子域=学生资助管理中心（家庭经济困难认定/奖学金评审/助学金发放/助学贷款/勤工助学）
-- >>> DDL
CREATE TABLE colleges (
    college_id INTEGER PRIMARY KEY,
    college_name TEXT NOT NULL,
    campus TEXT NOT NULL,
    student_count INTEGER NOT NULL
);
CREATE TABLE students (
    student_id INTEGER PRIMARY KEY,
    student_name TEXT NOT NULL,
    gender TEXT NOT NULL,
    college_id INTEGER NOT NULL REFERENCES colleges(college_id),
    grade INTEGER NOT NULL,
    major TEXT NOT NULL,
    hometown TEXT NOT NULL,
    monthly_living_cost REAL NOT NULL
);
CREATE TABLE scholarship_programs (
    program_id INTEGER PRIMARY KEY,
    program_name TEXT NOT NULL,
    sponsor TEXT NOT NULL,
    amount REAL NOT NULL,
    quota INTEGER NOT NULL,
    min_gpa REAL NOT NULL
);
CREATE TABLE hardship_assessments (
    assess_id INTEGER PRIMARY KEY,
    student_id INTEGER NOT NULL REFERENCES students(student_id),
    assess_year INTEGER NOT NULL,
    hardship_level TEXT NOT NULL,
    reviewer TEXT NOT NULL,
    assess_date TEXT NOT NULL
);
CREATE TABLE scholarship_applications (
    app_id INTEGER PRIMARY KEY,
    program_id INTEGER NOT NULL REFERENCES scholarship_programs(program_id),
    student_id INTEGER NOT NULL REFERENCES students(student_id),
    apply_date TEXT NOT NULL,
    avg_score REAL NOT NULL,
    status TEXT NOT NULL
);
CREATE TABLE grant_disbursements (
    grant_id INTEGER PRIMARY KEY,
    student_id INTEGER NOT NULL REFERENCES students(student_id),
    semester TEXT NOT NULL,
    monthly_amount REAL NOT NULL,
    months INTEGER NOT NULL,
    total_amount REAL NOT NULL,
    status TEXT NOT NULL
);
CREATE TABLE student_loans (
    loan_id INTEGER PRIMARY KEY,
    student_id INTEGER NOT NULL REFERENCES students(student_id),
    bank TEXT NOT NULL,
    loan_amount REAL NOT NULL,
    loan_date TEXT NOT NULL,
    term_years INTEGER NOT NULL,
    status TEXT NOT NULL
);
CREATE TABLE work_study_jobs (
    job_id INTEGER PRIMARY KEY,
    job_name TEXT NOT NULL,
    department TEXT NOT NULL,
    hourly_pay REAL NOT NULL,
    weekly_hours INTEGER NOT NULL,
    openings INTEGER NOT NULL
);
CREATE TABLE work_study_records (
    record_id INTEGER PRIMARY KEY,
    job_id INTEGER NOT NULL REFERENCES work_study_jobs(job_id),
    student_id INTEGER NOT NULL REFERENCES students(student_id),
    start_date TEXT NOT NULL,
    end_date TEXT,
    work_hours REAL NOT NULL,
    salary REAL NOT NULL,
    status TEXT NOT NULL
);
-- >>> SEEDS
INSERT INTO colleges VALUES (1, '计算机学院', '主校区', 3260), (2, '经济管理学院', '主校区', 2890), (3, '外国语学院', '东校区', 1740), (4, '机械工程学院', '新校区', 2450), (5, '生命科学学院', '新校区', 1580), (6, '艺术设计学院', '东校区', 1130);
INSERT INTO students VALUES (1, '厉致遥', '男', 1, 2023, '软件工程', '安徽六安', 1100.00), (2, '宁未晞', '女', 2, 2024, '会计学', '湖南邵阳', 900.00), (3, '荀映雪', '女', 3, 2023, '英语笔译', '甘肃定西', 850.00), (4, '薄慕之', '男', 4, 2022, '机械设计制造', '河南周口', 1000.00), (5, '井澄泓', '男', 1, 2024, '人工智能', '云南昭通', 950.00), (6, '檀疏影', '女', 5, 2023, '生物技术', '贵州毕节', 800.00), (7, '桂行舟', '男', 2, 2022, '国际经济与贸易', '江西吉安', 1050.00), (8, '米阑珊', '女', 6, 2024, '视觉传达设计', '陕西安康', 920.00), (9, '冀北辰', '男', 4, 2025, '智能制造工程', '山西大同', 880.00), (10, '蹇初霁', '女', 3, 2025, '日语', '湖北恩施', 860.00), (11, '融望舒', '女', 5, 2024, '生物制药', '广西百色', 830.00), (12, '长孙启桉', '男', 1, 2025, '数据科学', '青海海东', 900.00);
INSERT INTO scholarship_programs VALUES (1, '国家奖学金', '国家财政', 8000.00, 6, 3.8), (2, '国家励志奖学金', '国家财政', 5000.00, 40, 3.2), (3, '校长一等奖学金', '学校教育基金会', 6000.00, 10, 3.9), (4, '明德企业奖学金', '明德科技股份有限公司', 4000.00, 15, 3.3), (5, '木兰校友奖学金', '木兰校友基金会', 3000.00, 20, 3.0), (6, '单项特长奖学金', '学校教育基金会', 2000.00, 25, 2.8);
INSERT INTO hardship_assessments VALUES (1, 1, 2024, '比较困难', '辅导员-祁语棠', '2024-09-20'), (2, 2, 2024, '特殊困难', '辅导员-祁语棠', '2024-09-21'), (3, 3, 2024, '比较困难', '辅导员-孟繁星', '2024-09-22'), (4, 6, 2024, '特殊困难', '辅导员-孟繁星', '2024-09-23'), (5, 5, 2025, '一般困难', '辅导员-祁语棠', '2025-09-18'), (6, 9, 2025, '比较困难', '辅导员-孟繁星', '2025-09-19'), (7, 2, 2025, '特殊困难', '辅导员-祁语棠', '2025-09-19'), (8, 11, 2025, '特殊困难', '辅导员-孟繁星', '2025-09-20'), (9, 12, 2025, '一般困难', '辅导员-祁语棠', '2025-09-21'), (10, 4, 2025, '一般困难', '辅导员-孟繁星', '2025-09-22');
INSERT INTO scholarship_applications VALUES (1, 1, 1, '2025-09-25', 3.86, '已发放'), (2, 3, 4, '2024-09-26', 3.92, '已发放'), (3, 2, 2, '2024-09-27', 3.41, '已公示'), (4, 2, 6, '2024-09-27', 3.35, '已发放'), (5, 4, 5, '2025-10-08', 3.44, '初审通过'), (6, 5, 3, '2025-10-09', 3.12, '未通过'), (7, 4, 9, '2025-10-10', 3.52, '初审通过'), (8, 6, 8, '2025-10-11', 2.95, '已发放'), (9, 2, 11, '2025-10-12', 3.28, '已提交'), (10, 1, 7, '2023-09-28', 3.88, '已发放'), (11, 5, 12, '2025-10-13', 3.05, '已提交'), (12, 3, 10, '2026-09-24', 3.91, '已提交');
INSERT INTO grant_disbursements VALUES (1, 2, '2024秋', 430.00, 10, 4300.00, '已发放'), (2, 6, '2024秋', 430.00, 10, 4300.00, '已发放'), (3, 11, '2025春', 430.00, 10, 4300.00, '已发放'), (4, 9, '2025秋', 380.00, 10, 3800.00, '发放中'), (5, 5, '2025秋', 380.00, 10, 3800.00, '发放中'), (6, 1, '2023春', 330.00, 10, 3300.00, '已发放'), (7, 12, '2025秋', 330.00, 10, 3300.00, '发放中'), (8, 4, '2024春', 380.00, 10, 3800.00, '已停发'), (9, 10, '2025春', 330.00, 10, 3300.00, '已发放'), (10, 2, '2025秋', 430.00, 10, 4300.00, '发放中');
INSERT INTO student_loans VALUES (1, 1, '国家开发银行', 8000.00, '2023-09-05', 6, '在贷'), (2, 2, '国家开发银行', 12000.00, '2024-09-12', 8, '在贷'), (3, 3, '国家开发银行', 6000.00, '2023-09-08', 6, '已结清'), (4, 4, '中国银行', 16000.00, '2022-09-15', 10, '在贷'), (5, 6, '国家开发银行', 8000.00, '2023-09-10', 6, '拖欠'), (6, 9, '国家开发银行', 10000.00, '2025-09-18', 8, '在贷'), (7, 11, '农业银行', 12000.00, '2024-09-20', 8, '展期'), (8, 5, '中国银行', 8000.00, '2024-09-22', 6, '在贷');
INSERT INTO work_study_jobs VALUES (1, '图书馆图书整理', '图书馆', 18.00, 8, 6), (2, '机房助管', '计算机学院', 20.00, 10, 4), (3, '校史馆讲解员', '档案馆', 22.00, 6, 3), (4, '食堂帮厨', '后勤服务集团', 16.00, 12, 8), (5, '行政办公室助理', '学生工作处', 19.00, 8, 2), (6, '实验室器材管理', '生命科学学院', 21.00, 9, 3), (7, '校园快递服务中心分拣', '后勤服务集团', 17.00, 10, 6), (8, '校园绿化养护', '后勤服务集团', 15.00, 9, 5);
INSERT INTO work_study_records VALUES (1, 1, 3, '2024-03-01', '2024-07-10', 384.0, 6912.00, '已结薪'), (2, 2, 1, '2024-03-05', '2024-07-15', 480.0, 9600.00, '已结薪'), (3, 4, 2, '2024-09-10', '2025-01-12', 576.0, 9216.00, '已结薪'), (4, 5, 6, '2024-09-12', NULL, 336.0, 6384.00, '在岗'), (5, 1, 10, '2025-03-03', '2025-07-08', 400.0, 7200.00, '已结薪'), (6, 6, 11, '2025-03-10', NULL, 450.0, 9450.00, '在岗'), (7, 3, 8, '2025-09-15', NULL, 240.0, 5280.00, '在岗'), (8, 7, 9, '2025-09-18', '2026-01-10', 500.0, 8500.00, '已结薪'), (9, 2, 12, '2025-09-20', NULL, 420.0, 8400.00, '在岗'), (10, 8, 4, '2025-03-06', '2025-06-20', 288.0, 4320.00, '已离岗'), (11, 4, 5, '2026-03-02', NULL, 360.0, 5760.00, '在岗'), (12, 6, 2, '2026-03-09', NULL, 405.0, 8505.00, '在岗'), (13, 7, 11, '2026-03-16', '2026-05-30', 220.0, 3740.00, '中止'), (14, 1, 12, '2026-03-02', NULL, 320.0, 5760.00, '在岗');
