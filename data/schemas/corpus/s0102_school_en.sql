-- SQLSparrow schema s0102 · 领域=教务 · naming=en · comments=no
-- >>> DDL
CREATE TABLE departments (
    department_id INTEGER PRIMARY KEY,
    department_name TEXT NOT NULL,
    head_name TEXT NOT NULL,
    established_year INTEGER NOT NULL,
    annual_budget REAL NOT NULL
);
CREATE TABLE teachers (
    teacher_id INTEGER PRIMARY KEY,
    teacher_name TEXT NOT NULL,
    department_id INTEGER NOT NULL REFERENCES departments(department_id),
    title TEXT NOT NULL,
    hire_date TEXT NOT NULL,
    monthly_salary REAL NOT NULL
);
CREATE TABLE classes (
    class_id INTEGER PRIMARY KEY,
    class_name TEXT NOT NULL,
    grade INTEGER NOT NULL,
    advisor_id INTEGER NOT NULL REFERENCES teachers(teacher_id),
    student_count INTEGER NOT NULL DEFAULT 0
);
CREATE TABLE students (
    student_id INTEGER PRIMARY KEY,
    student_name TEXT NOT NULL,
    gender TEXT NOT NULL,
    class_id INTEGER NOT NULL REFERENCES classes(class_id),
    enrollment_year INTEGER NOT NULL,
    hometown TEXT,
    gaokao_score INTEGER
);
CREATE TABLE courses (
    course_id INTEGER PRIMARY KEY,
    course_name TEXT NOT NULL,
    credit REAL NOT NULL,
    department_id INTEGER NOT NULL REFERENCES departments(department_id),
    teacher_id INTEGER NOT NULL REFERENCES teachers(teacher_id),
    semester_hours INTEGER NOT NULL
);
CREATE TABLE classrooms (
    room_id INTEGER PRIMARY KEY,
    building TEXT NOT NULL,
    room_no TEXT NOT NULL,
    capacity INTEGER NOT NULL,
    has_projector INTEGER NOT NULL DEFAULT 0
);
CREATE TABLE course_schedules (
    schedule_id INTEGER PRIMARY KEY,
    course_id INTEGER NOT NULL REFERENCES courses(course_id),
    room_id INTEGER NOT NULL REFERENCES classrooms(room_id),
    weekday INTEGER NOT NULL,
    start_section INTEGER NOT NULL,
    end_section INTEGER NOT NULL,
    term TEXT NOT NULL
);
CREATE TABLE enrollments (
    enrollment_id INTEGER PRIMARY KEY,
    student_id INTEGER NOT NULL REFERENCES students(student_id),
    course_id INTEGER NOT NULL REFERENCES courses(course_id),
    term TEXT NOT NULL,
    enroll_date TEXT NOT NULL,
    is_repeat INTEGER NOT NULL DEFAULT 0
);
CREATE TABLE exam_scores (
    score_id INTEGER PRIMARY KEY,
    student_id INTEGER NOT NULL REFERENCES students(student_id),
    course_id INTEGER NOT NULL REFERENCES courses(course_id),
    term TEXT NOT NULL,
    exam_date TEXT NOT NULL,
    score REAL NOT NULL
);
CREATE TABLE scholarships (
    scholarship_id INTEGER PRIMARY KEY,
    student_id INTEGER NOT NULL REFERENCES students(student_id),
    amount REAL NOT NULL,
    level TEXT NOT NULL,
    awarded_date TEXT NOT NULL
);
CREATE TABLE clubs (
    club_id INTEGER PRIMARY KEY,
    club_name TEXT NOT NULL,
    founded_date TEXT NOT NULL,
    president_id INTEGER NOT NULL REFERENCES students(student_id),
    member_count INTEGER NOT NULL DEFAULT 0
);
CREATE TABLE club_members (
    club_member_id INTEGER PRIMARY KEY,
    club_id INTEGER NOT NULL REFERENCES clubs(club_id),
    student_id INTEGER NOT NULL REFERENCES students(student_id),
    join_date TEXT NOT NULL,
    role TEXT NOT NULL,
    bonus_points REAL NOT NULL DEFAULT 0
);
CREATE TABLE dormitories (
    dorm_id INTEGER PRIMARY KEY,
    building_name TEXT NOT NULL,
    floor INTEGER NOT NULL,
    room_no TEXT NOT NULL,
    bed_count INTEGER NOT NULL,
    occupied_beds INTEGER NOT NULL DEFAULT 0
);
CREATE TABLE dorm_assignments (
    assignment_id INTEGER PRIMARY KEY,
    student_id INTEGER NOT NULL REFERENCES students(student_id),
    dorm_id INTEGER NOT NULL REFERENCES dormitories(dorm_id),
    checkin_date TEXT NOT NULL
);
CREATE TABLE tuition_payments (
    payment_id INTEGER PRIMARY KEY,
    student_id INTEGER NOT NULL REFERENCES students(student_id),
    semester TEXT NOT NULL,
    amount REAL NOT NULL,
    pay_date TEXT NOT NULL,
    status TEXT NOT NULL
);
-- >>> SEEDS
INSERT INTO departments VALUES (1, '计算机学院', '王立群', 1993, 8600000), (2, '外国语学院', '陈曼丽', 1985, 5200000), (3, '机械工程学院', '孙国栋', 1958, 7300000), (4, '经济管理学院', '林芳华', 1990, 6100000), (5, '数学学院', '周正廷', 1978, 4300000), (6, '艺术设计学院', '吴亚楠', 2004, 2800000);
INSERT INTO teachers VALUES (1, '张海涛', 1, '教授', '2018-03-01', 15800), (2, '李文静', 1, '副教授', '2019-09-02', 11800), (3, '王雪松', 1, '讲师', '2022-07-15', 8600), (4, '陈丽华', 2, '教授', '2020-04-01', 15200), (5, '刘俊杰', 2, '副教授', '2022-02-24', 11200), (6, '杨光', 3, '教授', '2019-09-01', 16500), (7, '赵美琳', 3, '讲师', '2023-08-28', 8200), (8, '黄志远', 4, '副教授', '2021-06-11', 12000), (9, '徐若涵', 4, '讲师', '2024-03-18', 8800), (10, '孙立军', 5, '教授', '2020-10-09', 17000), (11, '何晓萌', 5, '讲师', '2025-02-17', 8400), (12, '高翔', 6, '讲师', '2022-12-06', 9000);
INSERT INTO classes VALUES (1, '计算机2301班', 2023, 1, 32), (2, '计算机2302班', 2023, 2, 31), (3, '计算机2401班', 2024, 3, 30), (4, '英语2301班', 2023, 4, 35), (5, '机械2401班', 2024, 7, 34), (6, '会计2301班', 2023, 8, 40), (7, '数学2501班', 2025, 10, 28), (8, '视觉传达2401班', 2024, 12, 26), (9, '计算机2201班', 2022, 1, 33), (10, '英语2201班', 2022, 4, 36);
INSERT INTO students VALUES (20221101, '沈亦飞', '男', 9, 2022, '浙江嘉兴', 612), (20222201, '覃丽丽', '女', 10, 2022, '广西桂林', 598), (20231101, '张一鸣', '男', 1, 2023, '浙江杭州', 631), (20231102, '王小雨', '女', 1, 2023, '江苏苏州', 622), (20231105, '李子豪', '男', 1, 2023, '安徽合肥', 607), (20231108, '徐静怡', '女', 1, 2023, '浙江温州', 615), (20231201, '陈梦瑶', '女', 2, 2023, '上海', 629), (20231206, '何俊杰', '男', 2, 2023, '江苏南京', 604), (20232101, '杨婉清', '女', 4, 2023, '湖南长沙', 618), (20232201, '吴佳琪', '女', 6, 2023, '广东广州', 609), (20234101, '赵天磊', '男', 3, 2024, '山东济南', 626), (20234102, '孙雨薇', '女', 3, 2024, '浙江宁波', 611), (20234105, '马晓东', '男', 3, 2024, '河北石家庄', 601), (20235101, '周子涵', '男', 5, 2024, '四川成都', 619), (20235201, '郑凯文', '男', 8, 2024, '湖北武汉', 596), (20256101, '林梓涵', '女', 7, 2025, '江西南昌', 624), (20256102, '黄浩然', '男', 7, 2025, '福建厦门', 613), (20256105, '高雨桐', '女', 7, 2025, '浙江绍兴', 620);
INSERT INTO courses VALUES (1, '数据结构', 4.0, 1, 2, 64), (2, '操作系统', 3.5, 1, 1, 56), (3, '机器学习导论', 3.0, 1, 3, 48), (4, '高级英语口译', 2.5, 2, 4, 32), (5, '英美文学赏析', 2.0, 2, 5, 32), (6, '机械设计基础', 4.0, 3, 6, 64), (7, '工程制图', 3.0, 3, 7, 48), (8, '管理会计', 3.0, 4, 8, 48), (9, '概率论与数理统计', 3.5, 5, 10, 56), (10, '摄影基础', 2.0, 6, 12, 32);
INSERT INTO classrooms VALUES (1, '明理楼', '101', 60, 1), (2, '明理楼', '102', 60, 1), (3, '明理楼', '305', 120, 1), (4, '博学楼', '201', 45, 0), (5, '博学楼', '202', 45, 0), (6, '博学楼', '408', 150, 1), (7, '格物楼', '110', 40, 1), (8, '格物楼', '220', 35, 0), (9, '致远楼', '501', 80, 1), (10, '致远楼', '502', 80, 1);
INSERT INTO course_schedules VALUES (1, 1, 3, 1, 1, 2, '2025-2026-1'), (2, 2, 3, 3, 3, 4, '2025-2026-1'), (3, 3, 10, 2, 5, 6, '2025-2026-1'), (4, 4, 1, 1, 3, 4, '2025-2026-1'), (5, 6, 7, 2, 1, 2, '2025-2026-1'), (6, 8, 5, 4, 3, 4, '2024-2025-2'), (7, 9, 6, 2, 3, 4, '2024-2025-2'), (8, 10, 9, 5, 7, 8, '2024-2025-2'), (9, 1, 2, 4, 3, 4, '2024-2025-1'), (10, 5, 4, 3, 5, 6, '2024-2025-1'), (11, 7, 8, 1, 1, 2, '2024-2025-1'), (12, 9, 6, 4, 1, 2, '2025-2026-1');
INSERT INTO enrollments VALUES (1, 20231101, 1, '2024-2025-1', '2024-09-02', 0), (2, 20231102, 1, '2024-2025-1', '2024-09-02', 0), (3, 20231105, 1, '2024-2025-1', '2024-09-03', 0), (4, 20231101, 2, '2024-2025-1', '2024-09-03', 0), (5, 20231201, 4, '2024-2025-1', '2024-09-04', 0), (6, 20232101, 4, '2024-2025-1', '2024-09-04', 0), (7, 20234101, 3, '2024-2025-2', '2025-02-20', 0), (8, 20234102, 3, '2024-2025-2', '2025-02-20', 0), (9, 20235101, 6, '2024-2025-2', '2025-02-21', 0), (10, 20231102, 2, '2024-2025-1', '2024-09-05', 0), (11, 20231108, 1, '2025-2026-1', '2025-09-01', 0), (12, 20231206, 2, '2025-2026-1', '2025-09-02', 0), (13, 20231201, 5, '2024-2025-1', '2024-09-06', 0), (14, 20222201, 9, '2024-2025-2', '2025-02-24', 0), (15, 20235201, 10, '2025-2026-1', '2025-09-03', 0), (16, 20256101, 9, '2025-2026-1', '2025-09-04', 0), (17, 20231101, 3, '2025-2026-1', '2025-09-05', 0), (18, 20234105, 1, '2025-2026-1', '2025-09-05', 1);
INSERT INTO exam_scores VALUES (1, 20231101, 1, '2024-2025-1', '2025-01-08', 88.0), (2, 20231102, 1, '2024-2025-1', '2025-01-08', 92.0), (3, 20231105, 1, '2024-2025-1', '2025-01-08', 76.5), (4, 20231101, 2, '2024-2025-1', '2025-01-10', 81.0), (5, 20231102, 2, '2024-2025-1', '2025-01-10', 68.0), (6, 20231201, 4, '2024-2025-1', '2025-01-09', 90.0), (7, 20232101, 4, '2024-2025-1', '2025-01-09', 85.5), (8, 20234101, 3, '2024-2025-2', '2025-06-24', 94.0), (9, 20234102, 3, '2024-2025-2', '2025-06-24', 88.0), (10, 20235101, 6, '2024-2025-2', '2025-06-25', 79.0), (11, 20231201, 5, '2024-2025-1', '2025-01-12', 73.0), (12, 20222201, 9, '2024-2025-2', '2025-06-26', 96.0), (13, 20231108, 1, '2025-2026-1', '2026-01-07', 83.5), (14, 20231206, 2, '2025-2026-1', '2026-01-09', 77.0), (15, 20235201, 10, '2025-2026-1', '2026-01-12', 91.0), (16, 20256101, 9, '2025-2026-1', '2026-01-12', 84.0), (17, 20231101, 3, '2025-2026-1', '2026-01-13', 89.0), (18, 20234105, 1, '2025-2026-1', '2026-01-07', 65.5), (19, 20221101, 1, '2024-2025-1', '2025-01-08', 74.0), (20, 20222201, 4, '2023-2024-1', '2024-01-09', 87.0);
INSERT INTO scholarships VALUES (1, 20231102, 8000, '一等', '2024-10-15'), (2, 20232101, 3000, '二等', '2024-10-15'), (3, 20234101, 8000, '一等', '2025-10-14'), (4, 20256101, 3000, '二等', '2025-10-14'), (5, 20231101, 2000, '三等', '2024-10-15'), (6, 20234102, 2000, '三等', '2025-10-14'), (7, 20222201, 8000, '一等', '2023-11-20'), (8, 20235101, 3000, '二等', '2026-10-13');
INSERT INTO clubs VALUES (1, '篮球协会', '2019-10-15', 20221101, 86), (2, '星空天文社', '2021-11-20', 20222201, 54), (3, '轮滑社', '2023-03-01', 20231105, 47), (4, '校辩论队', '2018-12-12', 20231201, 38), (5, '摄影协会', '2022-05-25', 20234101, 62), (6, '青年志愿者联合会', '2020-04-08', 20232101, 120);
INSERT INTO club_members VALUES (1, 1, 20231101, '2023-09-20', '队员', 4.0), (2, 1, 20231105, '2023-09-20', '队员', 4.0), (3, 1, 20221101, '2022-10-15', '会长', 12.0), (4, 2, 20231101, '2024-03-05', '会员', 2.0), (5, 2, 20222201, '2022-11-20', '会长', 12.0), (6, 2, 20231108, '2024-03-08', '干事', 6.0), (7, 3, 20231105, '2023-03-10', '会长', 10.0), (8, 3, 20234101, '2024-09-15', '队员', 3.0), (9, 4, 20231201, '2023-09-25', '队长', 12.0), (10, 4, 20232101, '2023-09-25', '队员', 4.0), (11, 4, 20231206, '2023-09-25', '队员', 4.0), (12, 5, 20234101, '2023-05-25', '会长', 10.0), (13, 5, 20234102, '2024-09-16', '会员', 2.0), (14, 6, 20232101, '2023-09-12', '负责人', 12.0), (15, 6, 20235201, '2024-10-09', '干事', 6.0);
INSERT INTO dormitories VALUES (1, '紫荆公寓', 1, '101', 6, 5), (2, '紫荆公寓', 1, '102', 6, 6), (3, '紫荆公寓', 2, '201', 4, 4), (4, '丹枫苑', 1, '105', 4, 3), (5, '丹枫苑', 2, '208', 4, 4), (6, '丹枫苑', 3, '302', 6, 2), (7, '听涛苑', 2, '210', 4, 4), (8, '听涛苑', 3, '315', 4, 3);
INSERT INTO dorm_assignments VALUES (1, 20231101, 1, '2023-09-02'), (2, 20231102, 1, '2023-09-02'), (3, 20231105, 2, '2023-09-03'), (4, 20231201, 3, '2023-09-02'), (5, 20231206, 3, '2023-09-03'), (6, 20231108, 1, '2023-09-04'), (7, 20256102, 2, '2025-09-06'), (8, 20232201, 4, '2023-09-05'), (9, 20234101, 5, '2024-09-01'), (10, 20234102, 5, '2024-09-01'), (11, 20234105, 7, '2024-09-02'), (12, 20235101, 6, '2024-09-02'), (13, 20235201, 8, '2024-09-03'), (14, 20221101, 2, '2022-09-04');
INSERT INTO tuition_payments VALUES (1, 20231101, '2023-2024-1', 5800, '2023-08-25', '已缴费'), (2, 20231101, '2024-2025-1', 5800, '2024-08-28', '已缴费'), (3, 20231102, '2023-2024-1', 5800, '2023-08-26', '已缴费'), (4, 20231102, '2024-2025-1', 5800, '2024-08-30', '欠费'), (5, 20231105, '2023-2024-1', 5800, '2023-08-24', '已缴费'), (6, 20231201, '2023-2024-1', 5800, '2023-08-27', '已缴费'), (7, 20221101, '2022-2023-1', 5600, '2022-08-30', '已缴费'), (8, 20221101, '2023-2024-1', 5600, '2023-09-01', '已缴费'), (9, 20221101, '2024-2025-1', 5600, '2024-09-02', '已缴费'), (10, 20222201, '2022-2023-1', 5300, '2022-08-31', '已缴费'), (11, 20222201, '2023-2024-1', 5300, '2023-08-29', '已缴费'), (12, 20234101, '2024-2025-1', 5800, '2024-08-26', '已缴费'), (13, 20234102, '2024-2025-1', 5800, '2024-08-27', '已缴费'), (14, 20256101, '2025-2026-1', 5800, '2025-08-29', '已缴费'), (15, 20256101, '2025-2026-2', 2900, '2026-02-25', '已缴费'), (16, 20231206, '2023-2024-1', 5800, '2023-09-05', '欠费');
