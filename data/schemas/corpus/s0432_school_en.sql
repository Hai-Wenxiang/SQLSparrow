-- SQLSparrow schema s0432 · 领域=教务 · naming=en · comments=no
-- 子域=少儿编程培训机构
-- >>> DDL
CREATE TABLE students (
    student_id INTEGER PRIMARY KEY,
    student_name TEXT NOT NULL,
    age INTEGER NOT NULL,
    guardian_name TEXT NOT NULL,
    guardian_phone TEXT NOT NULL,
    current_level TEXT NOT NULL,
    enroll_date TEXT NOT NULL
);
CREATE TABLE teachers (
    teacher_id INTEGER PRIMARY KEY,
    teacher_name TEXT NOT NULL,
    specialty TEXT NOT NULL,
    hire_date TEXT NOT NULL,
    teaching_rating REAL NOT NULL
);
CREATE TABLE courses (
    course_id INTEGER PRIMARY KEY,
    course_name TEXT NOT NULL,
    track TEXT NOT NULL,
    total_sessions INTEGER NOT NULL,
    price REAL NOT NULL,
    min_age INTEGER NOT NULL,
    max_age INTEGER NOT NULL
);
CREATE TABLE classes (
    class_id INTEGER PRIMARY KEY,
    course_id INTEGER NOT NULL REFERENCES courses(course_id),
    teacher_id INTEGER NOT NULL REFERENCES teachers(teacher_id),
    class_code TEXT NOT NULL,
    weekday TEXT NOT NULL,
    time_slot TEXT NOT NULL,
    classroom TEXT NOT NULL,
    capacity INTEGER NOT NULL
);
CREATE TABLE enrollments (
    enroll_id INTEGER PRIMARY KEY,
    student_id INTEGER NOT NULL REFERENCES students(student_id),
    class_id INTEGER NOT NULL REFERENCES classes(class_id),
    enroll_date TEXT NOT NULL,
    paid_fee REAL NOT NULL,
    status TEXT NOT NULL,
    completed_sessions INTEGER NOT NULL
);
-- >>> SEEDS
INSERT INTO students VALUES (1, '陈昊然', 9, '陈立', '13957310245', 'L2 进阶', '2022-03-12'), (2, '林诗涵', 8, '林伟国', '13688420917', 'L1 入门', '2022-06-20'), (3, '王子墨', 11, '王建军', '18874561230', 'L3 竞赛', '2022-09-03'), (4, '赵一诺', 7, '赵东升', '13560498871', 'L1 入门', '2023-02-18'), (5, '孙悦溪', 10, '孙志远', '13902157486', 'L2 进阶', '2023-05-27'), (6, '周慕辰', 12, '周海涛', '18645210398', 'L3 竞赛', '2023-08-15'), (7, '吴梓萱', 8, '吴国庆', '13376854290', 'L1 入门', '2024-01-06'), (8, '郑皓轩', 10, '郑卫东', '15862043175', 'L2 进阶', '2024-04-22'), (9, '冯雨桐', 9, '冯春生', '17754892106', 'L2 进阶', '2024-07-30'), (10, '许星辰', 11, '许文军', '13971568042', 'L3 竞赛', '2025-03-14'), (11, '何思远', 7, '何建军', '13548720936', 'L1 入门', '2025-09-08'), (12, '高艺涵', 8, '高凤英', '18697132580', 'L1 入门', '2026-02-25');
INSERT INTO teachers VALUES (1, '刘畅', 'Scratch图形化', '2021-05-10', 4.8), (2, '张明远', 'Python程序设计', '2020-11-23', 4.6), (3, '顾亚楠', '机器人搭建', '2022-03-01', 4.5), (4, '沈宇航', 'C++算法', '2021-09-15', 4.9), (5, '唐嘉懿', 'Scratch图形化', '2023-07-20', 4.3), (6, '陆依霏', 'Python程序设计', '2024-02-28', 4.4);
INSERT INTO courses VALUES (1, 'Scratch趣味编程入门', 'Scratch', 24, 2680.00, 6, 9), (2, 'Scratch动画进阶', 'Scratch', 24, 2980.00, 8, 11), (3, 'Python基础：从小学生到程序员', 'Python', 32, 3980.00, 9, 13), (4, 'Python游戏开发实战', 'Python', 32, 4280.00, 10, 14), (5, '乐高EV3机器人挑战', '机器人', 28, 3580.00, 8, 12), (6, 'C++信奥赛冲刺班', 'C++', 40, 5980.00, 11, 15);
INSERT INTO classes VALUES (1, 1, 1, 'SC2401', '周六', '09:00-10:30', 'A201', 12), (2, 2, 5, 'SC2503', '周日', '14:00-15:30', 'A202', 10), (3, 3, 2, 'PY2305', '周五', '18:30-20:00', 'B101', 14), (4, 4, 2, 'PY2412', '周六', '10:40-12:10', 'B101', 12), (5, 5, 3, 'RB2302', '周日', '09:00-10:30', '机器人教室', 10), (6, 6, 4, 'CXT2408', '周六', '15:00-17:00', 'B203', 8), (7, 1, 5, 'SC2601', '周三', '18:30-20:00', 'A201', 12), (8, 3, 6, 'PY2602', '周日', '16:00-17:30', 'B102', 14), (9, 1, 1, 'SC2203', '周六', '09:00-10:30', 'A201', 12);
INSERT INTO enrollments VALUES (1, 1, 1, '2024-03-02', 2680.00, '已结课', 24), (2, 1, 3, '2025-03-08', 3980.00, '在读', 21), (3, 2, 1, '2024-03-09', 2680.00, '已结课', 24), (4, 2, 2, '2025-09-06', 2980.00, '在读', 12), (5, 3, 6, '2024-09-07', 5980.00, '在读', 28), (6, 4, 1, '2026-03-07', 2680.00, '试听中', 1), (7, 5, 3, '2025-03-15', 3980.00, '在读', 19), (8, 6, 6, '2024-09-14', 5980.00, '在读', 26), (9, 7, 1, '2024-03-16', 2680.00, '已结课', 22), (10, 7, 5, '2025-03-01', 3580.00, '在读', 15), (11, 8, 4, '2024-09-21', 4280.00, '在读', 17), (12, 9, 2, '2025-09-13', 2980.00, '在读', 10), (13, 9, 8, '2026-03-08', 3980.00, '在读', 6), (14, 10, 6, '2025-03-08', 5980.00, '在读', 24), (15, 11, 8, '2026-03-15', 3980.00, '试听中', 2), (16, 2, 9, '2022-06-25', 2680.00, '已退费', 4), (17, 12, 7, '2026-03-07', 2680.00, '在读', 5), (18, 5, 5, '2023-06-03', 3580.00, '已结课', 28);
