-- SQLSparrow schema s0192 · 领域=教务 · naming=en · comments=no
-- >>> DDL
CREATE TABLE instructors (
    instructor_id INTEGER PRIMARY KEY,
    instructor_name TEXT NOT NULL,
    title TEXT NOT NULL,
    expertise TEXT NOT NULL,
    hire_date TEXT NOT NULL,
    course_count INTEGER NOT NULL DEFAULT 0
);
CREATE TABLE students (
    student_id INTEGER PRIMARY KEY,
    student_name TEXT NOT NULL,
    city TEXT NOT NULL,
    register_date TEXT NOT NULL,
    member_level INTEGER NOT NULL DEFAULT 1
);
CREATE TABLE courses (
    course_id INTEGER PRIMARY KEY,
    course_name TEXT NOT NULL,
    instructor_id INTEGER NOT NULL REFERENCES instructors(instructor_id),
    category TEXT NOT NULL,
    price REAL NOT NULL,
    total_hours REAL NOT NULL,
    publish_date TEXT NOT NULL,
    status TEXT NOT NULL
);
CREATE TABLE lessons (
    lesson_id INTEGER PRIMARY KEY,
    course_id INTEGER NOT NULL REFERENCES courses(course_id),
    lesson_name TEXT NOT NULL,
    lesson_order INTEGER NOT NULL,
    video_minutes INTEGER NOT NULL
);
CREATE TABLE enrollments (
    enroll_id INTEGER PRIMARY KEY,
    student_id INTEGER NOT NULL REFERENCES students(student_id),
    course_id INTEGER NOT NULL REFERENCES courses(course_id),
    enroll_date TEXT NOT NULL,
    progress_percent INTEGER NOT NULL DEFAULT 0,
    rating REAL
);
CREATE TABLE watch_logs (
    log_id INTEGER PRIMARY KEY,
    student_id INTEGER NOT NULL REFERENCES students(student_id),
    lesson_id INTEGER NOT NULL REFERENCES lessons(lesson_id),
    watch_date TEXT NOT NULL,
    minutes_watched INTEGER NOT NULL
);
CREATE TABLE quiz_attempts (
    attempt_id INTEGER PRIMARY KEY,
    student_id INTEGER NOT NULL REFERENCES students(student_id),
    lesson_id INTEGER NOT NULL REFERENCES lessons(lesson_id),
    score REAL NOT NULL,
    full_score REAL NOT NULL,
    attempt_date TEXT NOT NULL
);
CREATE TABLE certificates (
    cert_id INTEGER PRIMARY KEY,
    student_id INTEGER NOT NULL REFERENCES students(student_id),
    course_id INTEGER NOT NULL REFERENCES courses(course_id),
    final_score REAL NOT NULL,
    issue_date TEXT NOT NULL
);
-- >>> SEEDS
INSERT INTO instructors VALUES (1, '陈国立', '副教授', '数据库系统', '2015-08-20', 6), (2, '王慧敏', '讲师', '数据分析', '2018-03-01', 4), (3, '李振宇', '高级工程师', 'Python编程', '2019-06-15', 5), (4, '赵文澜', '副教授', '机器学习', '2016-09-10', 3), (5, '孙明哲', '讲师', 'Web开发', '2020-04-01', 4), (6, '周淑芬', '教授', '高等数学', '2010-09-01', 8), (7, '吴桐', '资深项目经理', '项目管理', '2021-05-10', 2), (8, '郑海燕', '设计总监', 'UI设计', '2017-11-20', 3);
INSERT INTO students VALUES (1, '何雨桐', '杭州', '2022-03-15', 3), (2, '罗俊杰', '成都', '2022-07-02', 2), (3, '高梓萱', '上海', '2022-11-20', 3), (4, '杨子墨', '北京', '2023-02-14', 1), (5, '蒋一诺', '广州', '2023-05-30', 2), (6, '任思远', '武汉', '2023-09-12', 1), (7, '方语汐', '深圳', '2024-01-08', 2), (8, '曹俊彦', '南京', '2024-06-25', 1), (9, '华清越', '西安', '2024-12-18', 2), (10, '韦明轩', '苏州', '2025-04-05', 1), (11, '柳初晴', '重庆', '2025-10-11', 2), (12, '姚远航', '长沙', '2026-03-09', 1);
INSERT INTO courses VALUES (1, 'MySQL数据库实战入门', 1, '数据库', 199.00, 32.5, '2022-04-10', '已上线'), (2, 'SQL进阶与查询优化', 1, '数据库', 299.00, 28.0, '2023-03-20', '已上线'), (3, 'Python数据分析实战', 2, '数据分析', 349.00, 45.0, '2022-09-15', '已上线'), (4, 'Pandas数据清洗从入门到精通', 2, '数据分析', 199.00, 24.0, '2024-05-12', '已上线'), (5, 'Python零基础爬虫实战', 3, '编程语言', 259.00, 36.0, '2022-12-01', '已上线'), (6, '机器学习基础与实战', 4, '人工智能', 499.00, 52.0, '2023-08-25', '已上线'), (7, '深度学习入门：PyTorch实践', 4, '人工智能', 599.00, 48.0, '2025-03-18', '已上线'), (8, 'SpringBoot Web开发实战', 5, '后端开发', 399.00, 60.0, '2023-11-06', '已上线'), (9, '前端Vue3组件化开发', 5, '前端开发', 299.00, 38.0, '2024-09-22', '已上线'), (10, '高等数学（考研强化班）', 6, '考研数学', 459.00, 72.0, '2025-06-01', '已上线'), (11, 'UI设计基础课程', 8, '设计', 269.00, 30.0, '2024-03-15', '已上线'), (12, '项目管理实战', 7, '项目管理', 329.00, 26.0, '2023-05-09', '已下架');
INSERT INTO lessons VALUES (1, 1, '环境搭建与数据库基础', 1, 45), (2, 1, '建库建表与约束', 2, 48), (3, 1, '单表查询精讲', 3, 52), (4, 1, '多表连接与子查询', 4, 55), (5, 2, '执行计划解读', 1, 46), (6, 2, '索引原理与优化', 2, 50), (7, 2, '慢查询案例分析', 3, 44), (8, 3, 'NumPy数组运算', 1, 40), (9, 3, 'Pandas数据结构', 2, 42), (10, 3, '数据可视化入门', 3, 38), (11, 3, '综合案例：电商销售分析', 4, 58), (12, 6, '线性回归与梯度下降', 1, 48), (13, 6, '决策树与随机森林', 2, 52), (14, 6, '模型评估与调参', 3, 46), (15, 8, 'Spring核心与IoC', 1, 55), (16, 8, 'RESTful接口设计', 2, 60), (17, 10, '极限与连续强化', 1, 65), (18, 10, '多元微分与极值', 2, 70);
INSERT INTO enrollments VALUES (1, 1, 1, '2022-05-01', 100, 4.8), (2, 2, 1, '2022-06-14', 100, 4.5), (3, 3, 1, '2023-01-09', 85, 4.6), (4, 4, 1, '2023-04-22', 60, 4.2), (5, 1, 3, '2022-10-05', 100, 4.9), (6, 3, 3, '2023-02-11', 100, 4.7), (7, 5, 3, '2023-08-30', 100, 4.4), (8, 2, 5, '2023-03-17', 100, 4.3), (9, 6, 6, '2023-09-10', 55, 4.6), (10, 7, 6, '2023-10-02', 80, 4.8), (11, 3, 6, '2024-01-20', 100, 4.9), (12, 8, 8, '2024-03-03', 40, 4.1), (13, 9, 8, '2024-07-19', 65, 4.5), (14, 5, 9, '2024-10-14', 50, 4.2), (15, 10, 10, '2025-06-20', 30, 4.7), (16, 11, 10, '2025-11-15', 45, 4.5), (17, 4, 2, '2023-05-16', 90, 4.4), (18, 7, 2, '2024-02-08', 100, 4.8), (19, 9, 6, '2025-01-12', 100, 4.6), (20, 12, 10, '2026-04-18', 20, 4.3);
INSERT INTO watch_logs VALUES (1, 1, 1, '2022-05-02', 45), (2, 1, 3, '2022-05-09', 52), (3, 2, 1, '2022-06-15', 45), (4, 1, 8, '2022-10-06', 40), (5, 1, 11, '2022-10-20', 58), (6, 3, 2, '2023-01-12', 48), (7, 3, 9, '2023-02-15', 42), (8, 2, 5, '2023-03-20', 46), (9, 6, 12, '2023-09-12', 48), (10, 7, 13, '2023-10-05', 52), (11, 3, 14, '2024-01-25', 46), (12, 4, 3, '2023-04-25', 52), (13, 8, 15, '2024-03-05', 55), (14, 9, 16, '2024-07-22', 60), (15, 5, 8, '2023-09-01', 40), (16, 10, 17, '2025-06-22', 65), (17, 11, 18, '2025-11-18', 70), (18, 7, 6, '2024-02-15', 50), (19, 9, 12, '2025-01-15', 48), (20, 1, 10, '2022-10-15', 38);
INSERT INTO quiz_attempts VALUES (1, 1, 4, 92, 100, '2022-05-16'), (2, 2, 4, 78, 100, '2022-06-20'), (3, 1, 11, 88, 100, '2022-10-22'), (4, 3, 4, 95, 100, '2023-01-20'), (5, 3, 11, 91, 100, '2023-02-20'), (6, 5, 11, 82, 100, '2023-09-03'), (7, 2, 7, 69, 100, '2023-03-28'), (8, 6, 14, 84, 100, '2023-09-20'), (9, 7, 14, 90, 100, '2023-10-10'), (10, 3, 14, 93, 100, '2024-01-28'), (11, 4, 4, 75, 100, '2023-05-02'), (12, 8, 16, 80, 100, '2024-03-12'), (13, 9, 16, 86, 100, '2024-07-25'), (14, 7, 7, 88, 100, '2024-02-20'), (15, 10, 18, 77, 100, '2025-06-28'), (16, 11, 18, 83, 100, '2025-11-22'), (17, 4, 7, 81, 100, '2023-05-28'), (18, 9, 14, 89, 100, '2025-01-20'), (19, 12, 18, 66, 100, '2026-04-22'), (20, 5, 11, 94, 100, '2024-02-25');
INSERT INTO certificates VALUES (1, 1, 1, 92, '2022-07-10'), (2, 2, 1, 85, '2022-08-20'), (3, 1, 3, 88, '2022-12-15'), (4, 3, 1, 95, '2023-03-05'), (5, 3, 3, 91, '2023-04-10'), (6, 2, 5, 82, '2023-05-25'), (7, 3, 6, 93, '2024-03-08'), (8, 7, 2, 88, '2024-04-15'), (9, 5, 3, 82, '2024-09-05'), (10, 9, 6, 89, '2025-08-10');
