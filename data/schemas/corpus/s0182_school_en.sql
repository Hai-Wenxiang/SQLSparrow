-- SQLSparrow schema s0182 · 领域=教务 · naming=en · comments=no
-- >>> DDL
CREATE TABLE students (
    student_id INTEGER PRIMARY KEY,
    full_name TEXT NOT NULL,
    gender TEXT NOT NULL,
    grade INTEGER NOT NULL,
    major TEXT NOT NULL,
    enrollment_date TEXT NOT NULL,
    gpa REAL NOT NULL
);
CREATE TABLE courses (
    course_id INTEGER PRIMARY KEY,
    course_name TEXT NOT NULL,
    instructor TEXT NOT NULL,
    credits INTEGER NOT NULL,
    semester TEXT NOT NULL,
    department TEXT NOT NULL
);
CREATE TABLE enrollments (
    enrollment_id INTEGER PRIMARY KEY,
    student_id INTEGER NOT NULL REFERENCES students(student_id),
    course_id INTEGER NOT NULL REFERENCES courses(course_id),
    term TEXT NOT NULL,
    score INTEGER NOT NULL,
    attendance_rate REAL NOT NULL
);
-- >>> SEEDS
INSERT INTO students VALUES (1, '林晨曦', 'F', 2022, '计算机科学与技术', '2022-09-01', 3.82), (2, '王子谦', 'M', 2022, '软件工程', '2022-09-01', 3.65), (3, '李书瑶', 'F', 2022, '数据科学', '2022-09-01', 3.91), (4, '张一鸣', 'M', 2023, '计算机科学与技术', '2023-09-04', 3.20), (5, '陈墨涵', 'F', 2023, '人工智能', '2023-09-04', 3.47), (6, '刘思远', 'M', 2023, '软件工程', '2023-09-04', 2.88), (7, '赵若彤', 'F', 2024, '数据科学', '2024-09-02', 3.75), (8, '孙浩然', 'M', 2024, '网络空间安全', '2024-09-02', 3.05), (9, '吴雅婷', 'F', 2024, '人工智能', '2024-09-02', 3.58), (10, '郑博文', 'M', 2025, '计算机科学与技术', '2025-09-01', 3.12), (11, '冯雨桐', 'F', 2025, '软件工程', '2025-09-01', 3.66), (12, '高子墨', 'M', 2025, '数据科学', '2025-09-01', 2.94), (13, '苏婉清', 'F', 2026, '网络空间安全', '2026-09-01', 3.40), (14, '何俊杰', 'M', 2026, '计算机科学与技术', '2026-09-01', 3.25);
INSERT INTO courses VALUES (1, '计算机导论', '罗建平', 3, '2022-Fall', '计算机学院'), (2, '数据结构', '罗建平', 4, '2023-Spring', '计算机学院'), (3, '数据库系统', '沈国栋', 4, '2024-Fall', '计算机学院'), (4, '机器学习', '江雪梅', 4, '2025-Spring', '计算机学院'), (5, '高等数学(上)', '钱伟', 5, '2022-Fall', '数学学院'), (6, '线性代数', '钱伟', 3, '2023-Spring', '数学学院'), (7, '软件工程导论', '唐立群', 3, '2024-Fall', '软件学院'), (8, '软件测试', '唐立群', 3, '2026-Fall', '软件学院');
INSERT INTO enrollments VALUES (1, 1, 2, '2023-Spring', 92, 0.96), (2, 1, 3, '2024-Fall', 88, 0.92), (3, 1, 4, '2025-Spring', 95, 0.98), (4, 2, 1, '2022-Fall', 83, 0.91), (5, 2, 3, '2024-Fall', 79, 0.85), (6, 2, 7, '2024-Fall', 90, 0.94), (7, 3, 2, '2023-Spring', 94, 0.97), (8, 3, 4, '2025-Spring', 91, 0.95), (9, 3, 7, '2024-Fall', 87, 0.89), (10, 4, 2, '2024-Spring', 76, 0.82), (11, 5, 5, '2023-Fall', 68, 0.75), (12, 5, 4, '2025-Spring', 83, 0.91), (13, 6, 7, '2025-Fall', 81, 0.88), (14, 7, 3, '2025-Fall', 89, 0.93), (15, 8, 1, '2024-Fall', 84, 0.95), (16, 8, 6, '2025-Spring', 77, 0.86), (17, 9, 4, '2025-Spring', 90, 0.92), (18, 10, 1, '2025-Fall', 71, 0.80), (19, 11, 8, '2026-Fall', 86, 0.90), (20, 13, 8, '2026-Fall', 93, 0.96);
