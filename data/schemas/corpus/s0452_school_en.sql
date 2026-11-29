-- SQLSparrow schema s0452 · 领域=教务 · naming=en · comments=no
-- 子域=转专业与学籍异动管理
-- >>> DDL
CREATE TABLE colleges (
    college_id INTEGER PRIMARY KEY,
    college_name TEXT NOT NULL,
    dean TEXT NOT NULL,
    office_building TEXT NOT NULL,
    founded_year INTEGER NOT NULL
);
CREATE TABLE majors (
    major_id INTEGER PRIMARY KEY,
    college_id INTEGER NOT NULL REFERENCES colleges(college_id),
    major_name TEXT NOT NULL,
    quota_in INTEGER NOT NULL,
    min_gpa REAL NOT NULL,
    is_hot INTEGER NOT NULL
);
CREATE TABLE students (
    student_id INTEGER PRIMARY KEY,
    student_no TEXT NOT NULL,
    student_name TEXT NOT NULL,
    gender TEXT NOT NULL,
    current_major_id INTEGER NOT NULL REFERENCES majors(major_id),
    gpa REAL NOT NULL,
    enrolled_year INTEGER NOT NULL,
    status TEXT NOT NULL
);
CREATE TABLE transfer_applications (
    app_id INTEGER PRIMARY KEY,
    student_id INTEGER NOT NULL REFERENCES students(student_id),
    target_major_id INTEGER NOT NULL REFERENCES majors(major_id),
    apply_term TEXT NOT NULL,
    current_gpa REAL NOT NULL,
    exam_score INTEGER NOT NULL,
    status TEXT NOT NULL
);
CREATE TABLE staff (
    staff_id INTEGER PRIMARY KEY,
    staff_name TEXT NOT NULL,
    role TEXT NOT NULL,
    college_id INTEGER NOT NULL REFERENCES colleges(college_id),
    hire_date TEXT NOT NULL,
    years_of_service INTEGER NOT NULL
);
CREATE TABLE review_rounds (
    review_id INTEGER PRIMARY KEY,
    app_id INTEGER NOT NULL REFERENCES transfer_applications(app_id),
    round_no INTEGER NOT NULL,
    reviewer_id INTEGER NOT NULL REFERENCES staff(staff_id),
    review_date TEXT NOT NULL,
    score INTEGER NOT NULL,
    conclusion TEXT NOT NULL
);
CREATE TABLE placement_exams (
    exam_id INTEGER PRIMARY KEY,
    app_id INTEGER NOT NULL REFERENCES transfer_applications(app_id),
    subject TEXT NOT NULL,
    score INTEGER NOT NULL,
    exam_date TEXT NOT NULL
);
CREATE TABLE interviews (
    interview_id INTEGER PRIMARY KEY,
    app_id INTEGER NOT NULL REFERENCES transfer_applications(app_id),
    interviewer_id INTEGER NOT NULL REFERENCES staff(staff_id),
    interview_date TEXT NOT NULL,
    score INTEGER NOT NULL,
    comment TEXT NOT NULL
);
CREATE TABLE status_changes (
    change_id INTEGER PRIMARY KEY,
    student_id INTEGER NOT NULL REFERENCES students(student_id),
    change_type TEXT NOT NULL,
    effective_date TEXT NOT NULL,
    approval_no TEXT NOT NULL,
    related_app_id INTEGER,
    approved_credits INTEGER NOT NULL,
    FOREIGN KEY (related_app_id) REFERENCES transfer_applications(app_id)
);
CREATE TABLE courses (
    course_id INTEGER PRIMARY KEY,
    major_id INTEGER NOT NULL REFERENCES majors(major_id),
    course_name TEXT NOT NULL,
    credits REAL NOT NULL,
    term_no INTEGER NOT NULL,
    course_type TEXT NOT NULL
);
CREATE TABLE credit_conversions (
    conv_id INTEGER PRIMARY KEY,
    student_id INTEGER NOT NULL REFERENCES students(student_id),
    related_app_id INTEGER NOT NULL REFERENCES transfer_applications(app_id),
    original_course TEXT NOT NULL,
    original_credit REAL NOT NULL,
    target_course_id INTEGER NOT NULL REFERENCES courses(course_id),
    equivalent_credit REAL NOT NULL,
    result TEXT NOT NULL
);
CREATE TABLE major_capacity_log (
    log_id INTEGER PRIMARY KEY,
    major_id INTEGER NOT NULL REFERENCES majors(major_id),
    term TEXT NOT NULL,
    quota_in INTEGER NOT NULL,
    admitted INTEGER NOT NULL,
    overflow INTEGER NOT NULL
);
CREATE TABLE notices (
    notice_id INTEGER PRIMARY KEY,
    title TEXT NOT NULL,
    publisher_id INTEGER NOT NULL REFERENCES staff(staff_id),
    publish_date TEXT NOT NULL,
    channel TEXT NOT NULL,
    term TEXT NOT NULL,
    view_count INTEGER NOT NULL
);
CREATE TABLE appeal_records (
    appeal_id INTEGER PRIMARY KEY,
    app_id INTEGER NOT NULL REFERENCES transfer_applications(app_id),
    appeal_date TEXT NOT NULL,
    reason TEXT NOT NULL,
    status TEXT NOT NULL,
    days_pending INTEGER NOT NULL
);
-- >>> SEEDS
INSERT INTO colleges VALUES (1, '计算机学院', '周明远', '笃行楼', 1998), (2, '机械工程学院', '郑海峰', '求实楼', 1952), (3, '外国语学院', '林婉如', '文澜楼', 1978), (4, '经济管理学院', '吴国栋', '明理楼', 1985), (5, '数学科学学院', '高翔宇', '格致楼', 1956), (6, '软件学院', '罗志强', '笃行楼', 2002);
INSERT INTO majors VALUES (1, 1, '计算机科学与技术', 25, 3.60, 1), (2, 1, '人工智能', 15, 3.80, 1), (3, 1, '数据科学与大数据技术', 20, 3.40, 1), (4, 2, '机械设计制造及其自动化', 30, 3.00, 0), (5, 2, '智能制造工程', 18, 3.20, 0), (6, 3, '英语', 22, 3.10, 0), (7, 4, '金融学', 28, 3.50, 1), (8, 4, '会计学', 20, 3.20, 0), (9, 5, '数学与应用数学', 24, 3.30, 0), (10, 6, '软件工程', 30, 3.45, 1);
INSERT INTO students VALUES (1, '2022021031', '陈屿', '男', 1, 3.85, 2022, '在读'), (2, '2022011225', '林晓棠', '女', 6, 3.62, 2022, '在读'), (3, '2022021056', '王梓豪', '男', 5, 3.15, 2022, '已毕业'), (4, '2021022008', '苏婉清', '女', 7, 3.58, 2021, '在读'), (5, '2023033417', '周子墨', '男', 4, 3.05, 2023, '在读'), (6, '2022033025', '何雨桐', '女', 2, 3.71, 2022, '在读'), (7, '2023033102', '赵启铭', '男', 5, 3.40, 2023, '在读'), (8, '2021015633', '郑雅雯', '女', 1, 3.88, 2021, '在读'), (9, '2024017820', '沈亦舟', '男', 9, 3.42, 2024, '在读'), (10, '2022022043', '韩笑', '女', 4, 3.28, 2022, '在读'), (11, '2023031544', '冯时', '男', 6, 3.09, 2023, '在读'), (12, '2022044019', '蒋依琳', '女', 3, 3.66, 2022, '在读'), (13, '2023012307', '许天佑', '男', 4, 2.92, 2023, '在读'), (14, '2021022088', '秦朗', '男', 5, 3.51, 2021, '已转出');
INSERT INTO transfer_applications VALUES (1, 1, 1, '2023-2024-1', 3.85, 88, '已录取'), (2, 4, 7, '2023-2024-1', 3.58, 82, '已录取'), (3, 8, 1, '2023-2024-2', 3.88, 91, '已录取'), (4, 6, 2, '2024-2025-1', 3.71, 86, '已录取'), (5, 3, 10, '2024-2025-1', 3.15, 74, '已退回'), (6, 7, 2, '2024-2025-1', 3.40, 79, '复试通过'), (7, 11, 9, '2024-2025-2', 3.09, 68, '已退回'), (8, 12, 3, '2024-2025-2', 3.66, 84, '已录取'), (9, 9, 10, '2025-2026-1', 3.42, 81, '复试通过'), (10, 13, 5, '2025-2026-1', 2.92, 61, '初审通过'), (11, 14, 4, '2025-2026-2', 3.51, 77, '已撤回'), (12, 2, 10, '2025-2026-2', 3.62, 83, '待审核');
INSERT INTO staff VALUES (1, '徐丽娟', '教务员', 1, '2018-07-02', 8), (2, '高鹏', '教务员', 1, '2022-07-04', 4), (3, '孙慧敏', '教学秘书', 2, '2015-03-16', 11), (4, '郑海峰', '院长', 2, '2008-09-01', 18), (5, '马晓芸', '教务员', 4, '2019-11-11', 7), (6, '林婉如', '院长', 3, '2006-04-05', 20), (7, '何俊才', '学籍管理员', 5, '2016-08-29', 10), (8, '黄志成', '教务处督导', 4, '2012-02-20', 14);
INSERT INTO review_rounds VALUES (1, 1, 1, 1, '2023-09-20', 88, '通过'), (2, 1, 2, 8, '2023-10-09', 91, '通过'), (3, 2, 1, 5, '2023-09-21', 84, '通过'), (4, 2, 2, 8, '2023-10-09', 80, '通过'), (5, 3, 1, 2, '2024-03-18', 93, '通过'), (6, 3, 2, 8, '2024-04-02', 89, '通过'), (7, 4, 1, 1, '2024-09-24', 87, '通过'), (8, 5, 1, 8, '2024-09-26', 70, '不通过'), (9, 6, 1, 2, '2024-09-25', 79, '通过'), (10, 7, 1, 8, '2024-09-26', 77, '通过'), (11, 7, 2, 7, '2024-10-21', 82, '通过'), (12, 8, 1, 1, '2025-03-16', 86, '通过'), (13, 9, 1, 8, '2025-09-22', 83, '通过'), (14, 9, 2, 8, '2025-10-10', 82, '有条件通过');
INSERT INTO placement_exams VALUES (1, 1, '高等数学', 88, '2023-09-12'), (2, 1, '大学英语', 85, '2023-09-12'), (3, 2, '管理学原理', 82, '2023-09-13'), (4, 3, '高等数学', 92, '2024-03-10'), (5, 3, '程序设计基础', 95, '2024-03-10'), (6, 4, '线性代数', 86, '2024-09-15'), (7, 4, '大学英语', 90, '2024-09-15'), (8, 5, '程序设计基础', 71, '2024-09-16'), (9, 6, '数据结构', 79, '2024-09-16'), (10, 8, '统计学基础', 84, '2025-03-09'), (11, 8, '大学英语', 79, '2025-03-09'), (12, 9, '数据结构与算法', 81, '2025-09-14');
INSERT INTO interviews VALUES (1, 1, 8, '2023-10-15', 90, '对分布式系统方向理解清晰'), (2, 2, 5, '2023-10-16', 81, '金融建模基础扎实'), (3, 3, 8, '2024-04-12', 92, '有ACM校队竞赛经历'), (4, 4, 2, '2024-10-20', 85, '对大模型评测有初步实践'), (5, 6, 2, '2024-10-21', 78, '表达清晰，项目经历一般'), (6, 7, 7, '2024-10-22', 80, '数学建模获奖，转专业动机明确'), (7, 8, 2, '2025-03-22', 84, '数据工程实习经历加分'), (8, 9, 8, '2025-10-18', 82, '开源社区贡献可查证'), (9, 9, 8, '2025-10-19', 76, '软件工程素养达标'), (10, 10, 3, '2025-10-19', 62, '专业基础薄弱，建议先修课程');
INSERT INTO status_changes VALUES (1, 1, '转入', '2024-02-26', 'XJ-2024-0031', 1, 62), (2, 4, '转入', '2024-02-26', 'XJ-2024-0032', 2, 55), (3, 8, '转入', '2024-09-02', 'XJ-2024-0117', 3, 68), (4, 10, '休学', '2023-09-04', 'XJ-2023-0205', NULL, 0), (5, 10, '复学', '2024-09-02', 'XJ-2024-0098', NULL, 0), (6, 6, '转入', '2025-03-03', 'XJ-2025-0018', 4, 58), (7, 14, '转出', '2025-09-01', 'XJ-2025-0142', NULL, 0), (8, 11, '降级', '2025-09-01', 'XJ-2025-0150', NULL, 0), (9, 12, '转入', '2025-09-01', 'XJ-2025-0156', 8, 60), (10, 13, '降级', '2025-09-01', 'XJ-2025-0151', NULL, 0);
INSERT INTO courses VALUES (1, 1, '数据结构', 4.0, 3, '专业核心'), (2, 1, '操作系统', 4.0, 4, '专业核心'), (3, 1, '机器学习导论', 3.0, 5, '专业选修'), (4, 10, '数据结构与算法', 4.0, 3, '专业核心'), (5, 10, '软件工程导论', 3.0, 4, '专业核心'), (6, 2, '机器学习', 4.0, 4, '专业核心'), (7, 7, '金融学原理', 3.0, 2, '专业核心'), (8, 7, '计量经济学', 3.0, 4, '专业选修'), (9, 9, '数学分析', 6.0, 1, '专业核心'), (10, 9, '高等代数', 5.0, 2, '专业核心'), (11, 3, '数据仓库与ETL', 3.0, 4, '专业核心'), (12, 3, '统计学原理', 3.0, 2, '专业基础');
INSERT INTO credit_conversions VALUES (1, 1, 1, '数学分析', 6.0, 3, 3.0, '认定'), (2, 1, 1, '概率论与数理统计', 4.0, 3, 3.0, '认定'), (3, 4, 2, '会计学原理', 3.0, 7, 2.0, '部分认定'), (4, 8, 3, 'Python程序设计', 3.0, 1, 3.0, '部分认定'), (5, 6, 4, '管理学原理', 3.0, 6, 0.0, '不认定'), (6, 6, 4, '概率论与数理统计', 4.0, 6, 3.0, '部分认定'), (7, 12, 8, '软件工程导论', 3.0, 11, 3.0, '认定'), (8, 12, 8, '数据结构与算法', 4.0, 12, 0.0, '不认定'), (9, 9, 9, '数学分析', 6.0, 4, 0.0, '不认定'), (10, 4, 2, '市场营销', 3.0, 8, 0.0, '不认定');
INSERT INTO major_capacity_log VALUES (1, 1, '2022-2023-1', 25, 18, 0), (2, 1, '2023-2024-1', 25, 24, 0), (3, 1, '2024-2025-1', 25, 25, 1), (4, 7, '2023-2024-1', 28, 19, 0), (5, 7, '2024-2025-1', 28, 26, 0), (6, 10, '2024-2025-1', 30, 21, 0), (7, 10, '2025-2026-1', 30, 18, 0), (8, 2, '2024-2025-1', 15, 14, 0);
INSERT INTO notices VALUES (1, '2022-2023学年第一学期本科生转专业工作通知', 8, '2022-09-05', '官网', '2022-2023-1', 5120), (2, '转专业笔试考场安排及注意事项', 1, '2023-09-08', '公众号', '2023-2024-1', 3480), (3, '2024-2025学年第一学期转专业初审名单公示', 5, '2024-09-18', '公告栏', '2024-2025-1', 2960), (4, '关于人工智能专业转入名额调整的说明', 8, '2024-09-20', '官网', '2024-2025-1', 1875), (5, '2025-2026学年第二学期转专业申请开放预告', 7, '2025-12-10', '公众号', '2025-2026-2', 2210), (6, '学籍异动办理流程图解（2026年修订版）', 7, '2026-02-25', '官网', '2025-2026-2', 4300);
INSERT INTO appeal_records VALUES (1, 5, '2024-10-11', '笔试当天高烧，申请补测成绩认定', '已受理', 6), (2, 7, '2024-11-02', '复试评分与预期差距较大，申请复核', '复核中', 14), (3, 11, '2025-03-20', '撤回系系统误操作，申请恢复申请资格', '驳回', 9), (4, 5, '2024-10-25', '对初审成绩折算方式有异议', '已和解', 21), (5, 9, '2025-10-25', '有条件通过的附加修读要求不明确，申请说明', '已受理', 4), (6, 12, '2026-03-12', '申请将逾期提交的书面材料纳入审核', '待受理', 2);
