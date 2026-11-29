-- SQLSparrow schema s0552 · 领域=教务 · naming=en · comments=no
-- 子域=研究生助教（TA）岗位管理（课程设岗/岗位发布/申请遴选/聘任用工/期末考核）
-- >>> DDL
CREATE TABLE departments (
    dept_id INTEGER PRIMARY KEY,
    dept_name TEXT NOT NULL,
    college TEXT NOT NULL,
    office_room TEXT NOT NULL,
    phone TEXT NOT NULL
);
CREATE TABLE courses (
    course_id INTEGER PRIMARY KEY,
    dept_id INTEGER NOT NULL REFERENCES departments(dept_id),
    course_code TEXT NOT NULL,
    course_name TEXT NOT NULL,
    credits REAL NOT NULL,
    term TEXT NOT NULL,
    student_count INTEGER NOT NULL,
    needs_ta INTEGER NOT NULL
);
CREATE TABLE students (
    student_id INTEGER PRIMARY KEY,
    dept_id INTEGER NOT NULL REFERENCES departments(dept_id),
    student_name TEXT NOT NULL,
    gender TEXT NOT NULL,
    grade TEXT NOT NULL,
    gpa REAL NOT NULL,
    degree_type TEXT NOT NULL
);
CREATE TABLE ta_positions (
    position_id INTEGER PRIMARY KEY,
    course_id INTEGER NOT NULL REFERENCES courses(course_id),
    hours_per_week INTEGER NOT NULL,
    stipend_monthly REAL NOT NULL,
    quota INTEGER NOT NULL,
    position_status TEXT NOT NULL
);
CREATE TABLE applications (
    application_id INTEGER PRIMARY KEY,
    position_id INTEGER NOT NULL REFERENCES ta_positions(position_id),
    student_id INTEGER NOT NULL REFERENCES students(student_id),
    apply_date TEXT NOT NULL,
    gpa_snapshot REAL NOT NULL,
    prior_experience TEXT NOT NULL,
    application_status TEXT NOT NULL
);
CREATE TABLE assignments (
    assignment_id INTEGER PRIMARY KEY,
    application_id INTEGER NOT NULL REFERENCES applications(application_id),
    start_date TEXT NOT NULL,
    end_date TEXT,
    actual_hours INTEGER NOT NULL,
    monthly_stipend REAL NOT NULL,
    assignment_status TEXT NOT NULL
);
CREATE TABLE evaluations (
    evaluation_id INTEGER PRIMARY KEY,
    assignment_id INTEGER NOT NULL REFERENCES assignments(assignment_id),
    eval_date TEXT NOT NULL,
    teaching_score INTEGER NOT NULL,
    professor_comment TEXT NOT NULL,
    eval_result TEXT NOT NULL
);
-- >>> SEEDS
INSERT INTO departments VALUES (1, '计算机科学与技术', '信息学院', '明德楼 402', '0571-87952101'), (2, '电子信息工程', '信息学院', '明德楼 415', '0571-87952102'), (3, '应用数学', '理学院', '格致楼 306', '0571-87953307'), (4, '汉语言文学', '人文学院', '慎思楼 210', '0571-88206110'), (5, '工商管理', '商学院', '致用楼 118', '0571-88207325'), (6, '英语', '外国语学院', '同文楼 505', '0571-88209046');
INSERT INTO courses VALUES (1, 1, 'CS201', '数据结构与算法', 4.0, '2023-2024-1', 126, 1), (2, 1, 'CS305', '操作系统', 4.0, '2023-2024-2', 98, 1), (3, 2, 'EE210', '信号与系统', 3.5, '2023-2024-1', 85, 1), (4, 3, 'MA101', '数学分析一', 5.0, '2022-2023-1', 142, 1), (5, 3, 'MA204', '概率论与数理统计', 3.0, '2023-2024-1', 110, 0), (6, 4, 'CH110', '中国古代文学史', 3.0, '2023-2024-2', 76, 1), (7, 5, 'BM221', '市场营销学', 3.0, '2022-2023-2', 132, 1), (8, 6, 'EN118', '学术英语写作', 2.5, '2024-2025-1', 64, 1), (9, 1, 'CS330', '机器学习导论', 3.5, '2024-2025-2', 115, 1), (10, 3, 'MA310', '常微分方程', 3.0, '2025-2026-1', 58, 1), (11, 5, 'BM305', '运营管理', 3.0, '2025-2026-2', 89, 1), (12, 4, 'CH256', '古典文献学', 2.5, '2026-2027-1', 52, 1);
INSERT INTO students VALUES (1, 1, '傅朗月', '男', '2022硕', 3.82, '硕士'), (2, 1, '祁雨眠', '女', '2022硕', 3.65, '硕士'), (3, 2, '岑向北', '男', '2023博', 3.91, '博士'), (4, 3, '聂星回', '女', '2022硕', 3.74, '硕士'), (5, 3, '糜九章', '男', '2023硕', 3.58, '硕士'), (6, 4, '阮朝暮', '女', '2023硕', 3.87, '硕士'), (7, 5, '薛惊蛰', '男', '2022硕', 3.49, '硕士'), (8, 6, '柳闻莺', '女', '2024硕', 3.93, '硕士'), (9, 1, '斐远山', '男', '2024硕', 3.62, '硕士'), (10, 2, '季白露', '女', '2024博', 3.85, '博士'), (11, 3, '杭秋分', '男', '2025硕', 3.70, '硕士'), (12, 5, '祖小满', '女', '2025硕', 3.55, '硕士');
INSERT INTO ta_positions VALUES (1, 1, 10, 1800, 2, '已满员'), (2, 2, 12, 2000, 2, '已满员'), (3, 3, 8, 1500, 1, '已满员'), (4, 4, 12, 2000, 2, '已满员'), (5, 6, 6, 1200, 1, '已满员'), (6, 7, 10, 1800, 2, '已满员'), (7, 8, 8, 1500, 1, '已满员'), (8, 9, 12, 2200, 2, '招聘中'), (9, 11, 8, 1500, 1, '已满员'), (10, 12, 9, 1200, 1, '已满员'), (11, 10, 8, 1500, 1, '已关闭');
INSERT INTO applications VALUES (1, 1, 1, '2023-06-12', 3.80, '无', '已录用'), (2, 1, 2, '2023-06-13', 3.65, '有', '已录用'), (3, 1, 7, '2023-06-15', 3.49, '无', '已拒绝'), (4, 2, 1, '2024-01-08', 3.82, '有', '已录用'), (5, 2, 2, '2024-01-09', 3.65, '有', '已录用'), (6, 3, 3, '2023-09-05', 3.91, '有', '已录用'), (7, 4, 4, '2022-09-03', 3.74, '有', '已录用'), (8, 4, 5, '2022-09-04', 3.58, '无', '已录用'), (9, 5, 6, '2023-12-08', 3.87, '无', '已录用'), (10, 6, 7, '2022-12-05', 3.49, '有', '已录用'), (11, 9, 7, '2025-12-03', 3.49, '有', '初筛通过'), (12, 7, 8, '2024-09-05', 3.93, '无', '已录用'), (13, 8, 1, '2024-12-08', 3.82, '有', '面试中'), (14, 8, 9, '2024-12-10', 3.62, '无', '初筛通过'), (15, 8, 2, '2024-12-11', 3.65, '有', '已提交'), (16, 9, 12, '2025-12-04', 3.55, '无', '已录用'), (17, 10, 6, '2026-09-05', 3.87, '有', '已录用'), (18, 10, 11, '2026-09-06', 3.70, '无', '已提交');
INSERT INTO assignments VALUES (1, 1, '2023-09-01', '2024-01-15', 10, 1800, '已结束'), (2, 2, '2023-09-01', '2024-01-15', 11, 1800, '已结束'), (3, 4, '2024-02-26', '2024-06-30', 12, 2000, '已结束'), (4, 5, '2024-02-26', '2024-06-30', 12, 2000, '已结束'), (5, 6, '2023-09-11', '2024-01-12', 8, 1500, '已结束'), (6, 7, '2022-09-13', '2023-01-13', 12, 2000, '已结束'), (7, 8, '2022-09-13', '2023-01-13', 13, 2000, '已结束'), (8, 9, '2024-02-26', '2024-06-30', 7, 1200, '已结束'), (9, 10, '2023-02-20', '2023-06-30', 10, 1800, '已结束'), (10, 12, '2024-09-16', '2025-01-10', 8, 1500, '已结束'), (11, 17, '2026-09-14', NULL, 9, 1200, '在聘'), (12, 16, '2026-02-23', '2026-06-26', 9, 1500, '中途解聘');
INSERT INTO evaluations VALUES (1, 1, '2024-01-18', 92, '批改细致，答疑及时', '优秀'), (2, 2, '2024-01-18', 85, '课堂表现稳定', '合格'), (3, 3, '2024-07-02', 88, '实验课组织有序', '合格'), (4, 4, '2024-07-02', 78, '作业讲解偏快，需放慢节奏', '合格'), (5, 5, '2024-01-20', 95, '习题课广受好评', '优秀'), (6, 6, '2023-01-16', 81, '按时完成任务', '合格'), (7, 7, '2023-01-16', 69, '多次迟到，批改延迟', '不合格'), (8, 8, '2024-07-03', 90, '文献导读有深度', '优秀'), (9, 9, '2023-07-05', 84, '秩序维护得当', '合格'), (10, 10, '2025-01-13', 87, '写作批改反馈翔实', '合格'), (11, 12, '2026-04-30', 55, '无故缺席习题课两次', '不合格');
