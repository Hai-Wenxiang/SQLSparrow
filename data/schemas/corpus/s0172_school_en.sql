-- SQLSparrow schema s0172 · 领域=教务 · naming=en · comments=no
-- >>> DDL
CREATE TABLE departments (
    dept_id INTEGER PRIMARY KEY,
    dept_name TEXT NOT NULL,
    dean TEXT,
    phone TEXT,
    building TEXT,
    teacher_count INTEGER NOT NULL DEFAULT 0
);
CREATE TABLE teachers (
    teacher_id INTEGER PRIMARY KEY,
    name TEXT NOT NULL,
    dept_id INTEGER NOT NULL REFERENCES departments(dept_id),
    title TEXT NOT NULL,
    hire_date TEXT NOT NULL,
    phone TEXT,
    weekly_hours INTEGER NOT NULL DEFAULT 0
);
CREATE TABLE classes (
    class_id INTEGER PRIMARY KEY,
    class_name TEXT NOT NULL,
    dept_id INTEGER NOT NULL REFERENCES departments(dept_id),
    grade INTEGER NOT NULL,
    head_teacher_id INTEGER NOT NULL REFERENCES teachers(teacher_id),
    student_count INTEGER NOT NULL DEFAULT 0
);
CREATE TABLE students (
    student_id INTEGER PRIMARY KEY,
    name TEXT NOT NULL,
    gender TEXT NOT NULL,
    class_id INTEGER NOT NULL REFERENCES classes(class_id),
    birth_date TEXT NOT NULL,
    hometown TEXT,
    enrollment_year INTEGER NOT NULL
);
CREATE TABLE courses (
    course_id INTEGER PRIMARY KEY,
    course_name TEXT NOT NULL,
    dept_id INTEGER NOT NULL REFERENCES departments(dept_id),
    credit REAL NOT NULL,
    course_type TEXT NOT NULL
);
CREATE TABLE course_schedules (
    schedule_id INTEGER PRIMARY KEY,
    course_id INTEGER NOT NULL REFERENCES courses(course_id),
    teacher_id INTEGER NOT NULL REFERENCES teachers(teacher_id),
    class_id INTEGER NOT NULL REFERENCES classes(class_id),
    semester TEXT NOT NULL,
    weekday INTEGER NOT NULL,
    periods TEXT NOT NULL,
    classroom TEXT NOT NULL,
    weekly_hours INTEGER NOT NULL DEFAULT 2
);
CREATE TABLE enrollments (
    enroll_id INTEGER PRIMARY KEY,
    student_id INTEGER NOT NULL REFERENCES students(student_id),
    course_id INTEGER NOT NULL REFERENCES courses(course_id),
    semester TEXT NOT NULL,
    enroll_date TEXT NOT NULL,
    retry_flag INTEGER NOT NULL DEFAULT 0
);
CREATE TABLE exam_scores (
    score_id INTEGER PRIMARY KEY,
    enroll_id INTEGER NOT NULL REFERENCES enrollments(enroll_id),
    midterm REAL NOT NULL,
    final REAL NOT NULL,
    total REAL NOT NULL
);
CREATE TABLE scholarships (
    scholarship_id INTEGER PRIMARY KEY,
    student_id INTEGER NOT NULL REFERENCES students(student_id),
    scholarship_name TEXT NOT NULL,
    amount REAL NOT NULL,
    award_year INTEGER NOT NULL,
    level TEXT NOT NULL
);
CREATE TABLE dormitories (
    dorm_id INTEGER PRIMARY KEY,
    building_name TEXT NOT NULL,
    room_no TEXT NOT NULL,
    capacity INTEGER NOT NULL,
    occupied INTEGER NOT NULL DEFAULT 0,
    gender TEXT NOT NULL
);
CREATE TABLE dorm_assignments (
    assign_id INTEGER PRIMARY KEY,
    student_id INTEGER NOT NULL REFERENCES students(student_id),
    dorm_id INTEGER NOT NULL REFERENCES dormitories(dorm_id),
    bed_no INTEGER NOT NULL,
    checkin_date TEXT NOT NULL
);
-- >>> SEEDS
INSERT INTO departments VALUES (1, '计算机学院', '陈永康', '0571-88102201', '明理楼', 86), (2, '软件学院', '杜文彬', '0571-88102202', '明理楼', 74), (3, '电子信息学院', '高建华', '0571-88102203', '格致楼', 58), (4, '机械工程学院', '罗大伟', '0571-88102204', '格致楼', 52), (5, '经济管理学院', '孙雅琴', '0571-88102205', '博学楼', 66), (6, '外国语学院', '林晓梅', '0571-88102206', '博学楼', 48), (7, '数学学院', '赵国庆', '0571-88102207', '知行楼', 42), (8, '马克思主义学院', '何丽华', '0571-88102208', '知行楼', 21);
INSERT INTO teachers VALUES (1, '张伟明', 1, '教授', '2010-03-15', '13905711234', 10), (2, '李慧芳', 1, '副教授', '2013-09-01', '13905715678', 12), (3, '王志远', 1, '讲师', '2018-02-26', '13905719012', 14), (4, '刘晓东', 2, '教授', '2009-06-20', '13857113456', 12), (5, '陈桂英', 2, '副教授', '2014-11-11', '13857117890', 10), (6, '杨海涛', 3, '讲师', '2019-03-18', '13706712345', 14), (7, '赵春梅', 3, '副教授', '2012-10-08', '13706716789', 12), (8, '周建国', 4, '教授', '2008-04-22', '13606510123', 12), (9, '吴丽萍', 4, '讲师', '2020-09-01', '13606514567', 16), (10, '郑爽爽', 5, '副教授', '2015-05-30', '13588770123', 10), (11, '冯建华', 5, '讲师', '2021-02-25', '13588774567', 14), (12, '蒋淑琴', 6, '教授', '2011-09-13', '13429111234', 12), (13, '沈国栋', 7, '副教授', '2016-03-07', '13429115678', 12), (14, '韩雪梅', 7, '讲师', '2022-09-01', '13357191234', 14), (15, '曹明辉', 8, '讲师', '2023-02-20', '13357195678', 8);
INSERT INTO classes VALUES (1, '计算机2101班', 1, 2021, 1, 32), (2, '计算机2202班', 1, 2022, 2, 30), (3, '软件2201班', 2, 2022, 4, 35), (4, '软件2301班', 2, 2023, 5, 33), (5, '电信2102班', 3, 2021, 6, 31), (6, '电信2301班', 3, 2023, 7, 29), (7, '机械2201班', 4, 2022, 8, 34), (8, '工商2201班', 5, 2022, 10, 36);
INSERT INTO students VALUES (1, '李明轩', '男', 1, '2003-05-12', '浙江杭州', 2021), (2, '王雨欣', '女', 1, '2003-11-03', '浙江宁波', 2021), (3, '张子豪', '男', 1, '2003-08-21', '江苏南京', 2021), (4, '刘思远', '男', 2, '2004-01-17', '浙江温州', 2022), (5, '陈佳怡', '女', 2, '2004-03-29', '浙江绍兴', 2022), (6, '杨博文', '男', 2, '2004-07-09', '安徽合肥', 2022), (7, '赵欣悦', '女', 3, '2004-02-14', '浙江嘉兴', 2022), (8, '黄浩然', '男', 3, '2004-09-25', '江西南昌', 2022), (9, '周梦洁', '女', 3, '2004-12-01', '浙江金华', 2022), (10, '吴俊杰', '男', 4, '2005-04-18', '浙江台州', 2023), (11, '徐紫涵', '女', 4, '2005-06-30', '浙江丽水', 2023), (12, '孙浩宇', '男', 4, '2005-02-08', '江苏苏州', 2023), (13, '马嘉玲', '女', 5, '2003-10-16', '浙江湖州', 2021), (14, '朱立成', '男', 5, '2003-12-27', '上海', 2021), (15, '胡欣然', '女', 6, '2005-05-22', '浙江舟山', 2023), (16, '郭天佑', '男', 6, '2005-08-14', '浙江衢州', 2023), (17, '林诗涵', '女', 7, '2004-10-06', '浙江杭州', 2022), (18, '何嘉豪', '男', 7, '2004-04-02', '浙江义乌', 2022), (19, '高静怡', '女', 8, '2004-06-11', '浙江宁波', 2022), (20, '罗志强', '男', 8, '2004-01-25', '浙江温州', 2022);
INSERT INTO courses VALUES (1, '数据结构', 1, 4.0, '必修'), (2, '操作系统', 1, 4.0, '必修'), (3, '机器学习导论', 1, 3.0, '选修'), (4, '软件工程', 2, 4.0, '必修'), (5, '数据库原理', 2, 3.5, '必修'), (6, 'Java程序设计', 2, 3.0, '选修'), (7, '信号与系统', 3, 4.0, '必修'), (8, '嵌入式系统', 3, 3.0, '选修'), (9, '机械设计基础', 4, 4.0, '必修'), (10, '微观经济学', 5, 3.0, '必修'), (11, '市场营销学', 5, 2.5, '选修'), (12, '大学英语（四）', 6, 2.0, '必修');
INSERT INTO course_schedules VALUES (1, 1, 1, 1, '2024-2025-1', 1, '1-2节', '明理楼A201', 4), (2, 1, 1, 2, '2025-2026-1', 2, '3-4节', '明理楼A201', 4), (3, 2, 2, 1, '2024-2025-2', 3, '1-2节', '明理楼A305', 4), (4, 2, 2, 2, '2025-2026-1', 1, '5-6节', '明理楼A305', 4), (5, 3, 3, 2, '2025-2026-1', 4, '7-8节', '明理楼B102', 2), (6, 4, 4, 3, '2024-2025-1', 2, '1-2节', '明理楼B204', 4), (7, 4, 4, 4, '2025-2026-1', 3, '3-4节', '明理楼B204', 4), (8, 5, 5, 3, '2024-2025-2', 5, '1-2节', '明理楼C110', 4), (9, 5, 5, 4, '2025-2026-1', 2, '5-6节', '明理楼C110', 4), (10, 6, 5, 4, '2025-2026-1', 5, '7-8节', '明理楼C113', 2), (11, 7, 6, 5, '2024-2025-1', 1, '1-2节', '格致楼D201', 4), (12, 7, 7, 6, '2025-2026-1', 4, '3-4节', '格致楼D201', 4), (13, 8, 6, 5, '2024-2025-2', 3, '7-8节', '格致楼D305', 2), (14, 8, 7, 6, '2025-2026-1', 1, '1-2节', '格致楼D305', 4), (15, 9, 8, 7, '2024-2025-1', 2, '1-2节', '格致楼E102', 4), (16, 10, 10, 8, '2024-2025-2', 4, '3-4节', '博学楼F201', 3), (17, 11, 11, 8, '2025-2026-1', 5, '5-6节', '博学楼F203', 2), (18, 12, 12, 7, '2025-2026-1', 3, '1-2节', '博学楼G105', 2);
INSERT INTO enrollments VALUES (1, 1, 1, '2024-2025-1', '2024-09-02', 0), (2, 2, 1, '2024-2025-1', '2024-09-02', 0), (3, 3, 1, '2024-2025-1', '2024-09-03', 0), (4, 1, 2, '2024-2025-2', '2025-02-24', 0), (5, 2, 2, '2024-2025-2', '2025-02-24', 0), (6, 4, 4, '2024-2025-1', '2024-09-04', 0), (7, 5, 4, '2024-2025-1', '2024-09-04', 0), (8, 4, 5, '2024-2025-2', '2025-02-25', 0), (9, 6, 5, '2024-2025-2', '2025-02-25', 1), (10, 7, 7, '2024-2025-1', '2024-09-05', 0), (11, 8, 7, '2024-2025-1', '2024-09-05', 0), (12, 7, 8, '2024-2025-2', '2025-02-26', 0), (13, 9, 8, '2024-2025-2', '2025-02-26', 1), (14, 13, 10, '2024-2025-2', '2025-02-27', 0), (15, 14, 10, '2024-2025-2', '2025-02-27', 0), (16, 10, 5, '2025-2026-1', '2025-09-01', 0), (17, 15, 8, '2025-2026-2', '2026-03-02', 0), (18, 16, 8, '2025-2026-1', '2025-09-02', 0), (19, 17, 3, '2025-2026-1', '2025-09-03', 0), (20, 19, 11, '2025-2026-2', '2026-03-02', 0);
INSERT INTO exam_scores VALUES (1, 1, 78, 85, 82.2), (2, 2, 85, 92, 89.2), (3, 3, 60, 71, 66.6), (4, 4, 90, 88, 88.8), (5, 5, 72, 80, 76.8), (6, 6, 88, 94, 91.6), (7, 7, 65, 77, 72.2), (8, 8, 80, 76, 77.6), (9, 9, 55, 63, 59.8), (10, 10, 92, 95, 93.8), (11, 11, 70, 82, 77.2), (12, 12, 84, 90, 87.6), (13, 13, 58, 66, 62.8), (14, 14, 76, 83, 80.2), (15, 15, 89, 93, 91.4), (16, 16, 67, 74, 71.2), (17, 17, 81, 87, 84.6), (18, 18, 74, 69, 71.0), (19, 19, 95, 97, 96.2), (20, 20, 62, 70, 66.8);
INSERT INTO scholarships VALUES (1, 2, '国家奖学金', 8000, 2024, '国家级'), (2, 6, '国家奖学金', 8000, 2025, '国家级'), (3, 10, '国家奖学金', 8000, 2025, '国家级'), (4, 3, '校一等奖学金', 3000, 2024, '校级'), (5, 14, '校一等奖学金', 3000, 2024, '校级'), (6, 19, '校一等奖学金', 3000, 2025, '校级'), (7, 5, '校二等奖学金', 2000, 2024, '校级'), (8, 11, '校二等奖学金', 2000, 2025, '校级'), (9, 17, '企业冠名奖学金', 5000, 2026, '企业级'), (10, 1, '校三等奖学金', 1000, 2026, '校级');
INSERT INTO dormitories VALUES (1, '紫荆公寓1栋', '101', 4, 4, '男'), (2, '紫荆公寓1栋', '215', 4, 3, '男'), (3, '紫荆公寓3栋', '306', 4, 4, '女'), (4, '紫荆公寓3栋', '402', 4, 3, '女'), (5, '丹桂苑2栋', '108', 6, 2, '男'), (6, '丹桂苑2栋', '219', 6, 2, '女'), (7, '雪松苑1栋', '505', 4, 2, '男'), (8, '雪松苑1栋', '512', 4, 0, '女');
INSERT INTO dorm_assignments VALUES (1, 1, 1, 1, '2021-09-04'), (2, 3, 1, 2, '2021-09-04'), (3, 2, 3, 1, '2021-09-04'), (4, 13, 3, 2, '2021-09-04'), (5, 4, 2, 1, '2022-09-03'), (6, 6, 2, 2, '2022-09-03'), (7, 5, 3, 3, '2022-09-03'), (8, 7, 4, 1, '2022-09-03'), (9, 9, 3, 4, '2022-09-03'), (10, 17, 4, 2, '2022-09-03'), (11, 8, 5, 3, '2022-09-03'), (12, 18, 5, 4, '2022-09-03'), (13, 19, 6, 1, '2022-09-03'), (14, 10, 1, 3, '2023-09-02'), (15, 12, 1, 4, '2023-09-02'), (16, 11, 3, 4, '2023-09-02'), (17, 15, 6, 2, '2023-09-02'), (18, 14, 7, 1, '2021-09-04'), (19, 16, 7, 2, '2023-09-02'), (20, 20, 2, 3, '2022-09-03');
