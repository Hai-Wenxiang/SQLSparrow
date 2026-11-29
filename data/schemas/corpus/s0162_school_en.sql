-- SQLSparrow schema s0162 · 领域=教务 · naming=en · comments=no
-- >>> DDL
CREATE TABLE teachers (
    teacher_id INTEGER PRIMARY KEY,
    name TEXT NOT NULL,
    gender TEXT NOT NULL,
    title TEXT NOT NULL,
    department TEXT NOT NULL,
    hire_date TEXT NOT NULL,
    class_hours INTEGER NOT NULL
);
CREATE TABLE classes (
    class_id INTEGER PRIMARY KEY,
    class_name TEXT NOT NULL,
    grade TEXT NOT NULL,
    head_teacher_id INTEGER NOT NULL REFERENCES teachers(teacher_id),
    student_count INTEGER NOT NULL
);
CREATE TABLE students (
    student_id INTEGER PRIMARY KEY,
    name TEXT NOT NULL,
    gender TEXT NOT NULL,
    birth_date TEXT NOT NULL,
    height_cm REAL NOT NULL,
    class_id INTEGER NOT NULL REFERENCES classes(class_id),
    enrollment_year INTEGER NOT NULL
);
CREATE TABLE courses (
    course_id INTEGER PRIMARY KEY,
    course_name TEXT NOT NULL,
    teacher_id INTEGER NOT NULL REFERENCES teachers(teacher_id),
    credit REAL NOT NULL,
    semester TEXT NOT NULL
);
CREATE TABLE enrollments (
    enroll_id INTEGER PRIMARY KEY,
    student_id INTEGER NOT NULL REFERENCES students(student_id),
    course_id INTEGER NOT NULL REFERENCES courses(course_id),
    enroll_date TEXT NOT NULL,
    is_audit INTEGER NOT NULL
);
CREATE TABLE scores (
    score_id INTEGER PRIMARY KEY,
    enroll_id INTEGER NOT NULL REFERENCES enrollments(enroll_id),
    exam_type TEXT NOT NULL,
    exam_date TEXT NOT NULL,
    score REAL NOT NULL
);
-- >>> SEEDS
INSERT INTO teachers VALUES (1, '张建国', '男', '高级教师', '数学组', '2015-08-20', 14), (2, '李秀英', '女', '一级教师', '语文组', '2018-03-12', 12), (3, '王海涛', '男', '高级教师', '英语组', '2012-09-01', 10), (4, '陈静', '女', '一级教师', '物理组', '2019-09-02', 12), (5, '刘志强', '男', '二级教师', '化学组', '2023-08-30', 8), (6, '赵雅萍', '女', '一级教师', '数学组', '2017-02-25', 14), (7, '孙明辉', '男', '高级教师', '体育组', '2010-09-01', 16), (8, '周丽敏', '女', '二级教师', '英语组', '2023-09-01', 12), (9, '吴国栋', '男', '一级教师', '物理组', '2022-03-15', 12), (10, '郑晓芳', '女', '高级教师', '化学组', '2013-09-02', 10);
INSERT INTO classes VALUES (1, '高一(1)班', '2024级', 6, 45), (2, '高一(2)班', '2024级', 6, 44), (3, '高二(1)班', '2023级', 1, 48), (4, '高二(2)班', '2023级', 9, 47), (5, '高三(1)班', '2022级', 3, 50), (6, '高三(2)班', '2022级', 10, 49);
INSERT INTO students VALUES (1, '陈明轩', '男', '2008-05-16', 172.5, 3, 2023), (2, '林诗涵', '女', '2008-11-03', 160.0, 3, 2023), (3, '黄子豪', '男', '2007-09-21', 178.0, 4, 2023), (4, '徐若彤', '女', '2008-03-12', 163.5, 4, 2023), (5, '何俊杰', '男', '2007-12-30', 175.0, 1, 2024), (6, '高欣怡', '女', '2009-02-14', 158.0, 1, 2024), (7, '罗浩宇', '男', '2009-07-08', 165.5, 1, 2024), (8, '宋佳琪', '女', '2009-04-26', 159.5, 2, 2024), (9, '谢天佑', '男', '2009-10-19', 168.0, 2, 2024), (10, '唐雨薇', '女', '2009-06-01', 156.0, 2, 2024), (11, '董志远', '男', '2006-08-23', 180.0, 5, 2022), (12, '曹雪莹', '女', '2007-01-15', 166.0, 5, 2022), (13, '袁文博', '男', '2006-11-27', 176.5, 6, 2022), (14, '邓思琪', '女', '2007-05-09', 164.0, 6, 2022), (15, '马晨阳', '男', '2007-03-18', 173.0, 6, 2022);
INSERT INTO courses VALUES (1, '数学思维拓展', 1, 2.0, '2024-2025学年第一学期'), (2, '语文现代文阅读', 2, 2.0, '2024-2025学年第一学期'), (3, '英语听说强化', 3, 2.0, '2024-2025学年第二学期'), (4, '物理力学专题', 4, 3.0, '2024-2025学年第二学期'), (5, '化学实验基础', 5, 2.0, '2025-2026学年第一学期'), (6, '篮球专项训练', 7, 1.0, '2025-2026学年第一学期'), (7, '英语报刊阅读', 8, 2.0, '2025-2026学年第二学期'), (8, '解析几何进阶', 6, 3.0, '2025-2026学年第二学期');
INSERT INTO enrollments VALUES (1, 1, 1, '2024-09-06', 0), (2, 2, 2, '2024-09-06', 0), (3, 3, 4, '2025-02-25', 0), (4, 4, 4, '2025-02-25', 0), (5, 5, 1, '2024-09-06', 0), (6, 6, 2, '2024-09-06', 0), (7, 7, 6, '2025-09-10', 0), (8, 8, 5, '2025-09-10', 0), (9, 9, 5, '2025-09-10', 0), (10, 10, 6, '2025-09-10', 0), (11, 11, 8, '2026-02-20', 0), (12, 12, 8, '2026-02-20', 0), (13, 13, 7, '2026-02-20', 0), (14, 14, 3, '2025-02-25', 0), (15, 15, 3, '2025-02-25', 1), (16, 1, 3, '2025-02-25', 0), (17, 5, 4, '2025-02-25', 0), (18, 8, 8, '2026-02-20', 0), (19, 12, 5, '2025-09-10', 0), (20, 2, 7, '2026-02-20', 1);
INSERT INTO scores VALUES (1, 1, '期中', '2024-11-15', 86.0), (2, 1, '期末', '2025-01-10', 91.0), (3, 2, '期中', '2024-11-15', 78.0), (4, 2, '期末', '2025-01-10', 82.0), (5, 5, '期末', '2025-01-10', 74.0), (6, 6, '期中', '2024-11-15', 88.0), (7, 6, '期末', '2025-01-10', 93.0), (8, 3, '期中', '2025-04-18', 72.0), (9, 3, '期末', '2025-06-20', 76.0), (10, 4, '期中', '2025-04-18', 95.0), (11, 4, '期末', '2025-06-20', 97.0), (12, 17, '期末', '2025-06-20', 70.0), (13, 14, '期中', '2025-04-18', 84.0), (14, 14, '期末', '2025-06-20', 87.0), (15, 8, '期中', '2025-11-14', 90.0), (16, 9, '期中', '2025-11-14', 77.0), (17, 8, '期末', '2026-01-09', 94.0), (18, 19, '期末', '2026-01-09', 85.0), (19, 7, '期中', '2025-11-14', 96.0), (20, 13, '期中', '2026-04-17', 89.0);
