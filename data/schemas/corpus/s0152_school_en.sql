-- SQLSparrow schema s0152 · 领域=教务 · naming=en · comments=no
-- >>> DDL
CREATE TABLE departments (
    dept_id INTEGER PRIMARY KEY,
    dept_name TEXT NOT NULL,
    dean TEXT NOT NULL,
    office_room TEXT,
    phone TEXT,
    founded_year INTEGER NOT NULL
);
CREATE TABLE teachers (
    teacher_id INTEGER PRIMARY KEY,
    teacher_name TEXT NOT NULL,
    dept_id INTEGER NOT NULL REFERENCES departments(dept_id),
    title TEXT NOT NULL,
    hire_date TEXT NOT NULL,
    monthly_salary REAL NOT NULL
);
CREATE TABLE classes (
    class_id INTEGER PRIMARY KEY,
    class_name TEXT NOT NULL,
    dept_id INTEGER NOT NULL REFERENCES departments(dept_id),
    grade INTEGER NOT NULL,
    advisor TEXT NOT NULL,
    student_count INTEGER NOT NULL DEFAULT 0
);
CREATE TABLE students (
    student_id INTEGER PRIMARY KEY,
    student_name TEXT NOT NULL,
    gender TEXT NOT NULL,
    class_id INTEGER NOT NULL REFERENCES classes(class_id),
    hometown TEXT,
    birth_date TEXT NOT NULL,
    enrolled_year INTEGER NOT NULL
);
CREATE TABLE courses (
    course_id INTEGER PRIMARY KEY,
    course_name TEXT NOT NULL,
    credit REAL NOT NULL,
    course_type TEXT NOT NULL,
    hours INTEGER NOT NULL
);
CREATE TABLE classrooms (
    room_id INTEGER PRIMARY KEY,
    building TEXT NOT NULL,
    room_no TEXT NOT NULL,
    capacity INTEGER NOT NULL,
    room_type TEXT NOT NULL
);
CREATE TABLE course_schedules (
    schedule_id INTEGER PRIMARY KEY,
    course_id INTEGER NOT NULL REFERENCES courses(course_id),
    teacher_id INTEGER NOT NULL REFERENCES teachers(teacher_id),
    class_id INTEGER NOT NULL REFERENCES classes(class_id),
    room_id INTEGER NOT NULL REFERENCES classrooms(room_id),
    weekday TEXT NOT NULL,
    section TEXT NOT NULL,
    semester TEXT NOT NULL
);
CREATE TABLE enrollments (
    enroll_id INTEGER PRIMARY KEY,
    student_id INTEGER NOT NULL REFERENCES students(student_id),
    course_id INTEGER NOT NULL REFERENCES courses(course_id),
    semester TEXT NOT NULL,
    enroll_date TEXT NOT NULL,
    status TEXT NOT NULL
);
CREATE TABLE exam_scores (
    score_id INTEGER PRIMARY KEY,
    student_id INTEGER NOT NULL REFERENCES students(student_id),
    course_id INTEGER NOT NULL REFERENCES courses(course_id),
    semester TEXT NOT NULL,
    exam_date TEXT NOT NULL,
    score REAL NOT NULL
);
CREATE TABLE scholarships (
    scholarship_id INTEGER PRIMARY KEY,
    student_id INTEGER NOT NULL REFERENCES students(student_id),
    award_year INTEGER NOT NULL,
    amount REAL NOT NULL,
    level TEXT NOT NULL
);
CREATE TABLE clubs (
    club_id INTEGER PRIMARY KEY,
    club_name TEXT NOT NULL,
    category TEXT NOT NULL,
    founded_date TEXT NOT NULL,
    member_count INTEGER NOT NULL DEFAULT 0,
    annual_budget REAL NOT NULL DEFAULT 0
);
CREATE TABLE club_members (
    cm_id INTEGER PRIMARY KEY,
    club_id INTEGER NOT NULL REFERENCES clubs(club_id),
    student_id INTEGER NOT NULL REFERENCES students(student_id),
    join_date TEXT NOT NULL,
    position TEXT NOT NULL
);
CREATE TABLE dormitories (
    dorm_id INTEGER PRIMARY KEY,
    building_name TEXT NOT NULL,
    room_no TEXT NOT NULL,
    capacity INTEGER NOT NULL,
    floor INTEGER NOT NULL,
    monthly_fee REAL NOT NULL
);
CREATE TABLE dorm_assignments (
    da_id INTEGER PRIMARY KEY,
    dorm_id INTEGER NOT NULL REFERENCES dormitories(dorm_id),
    student_id INTEGER NOT NULL REFERENCES students(student_id),
    checkin_date TEXT NOT NULL,
    bed_no INTEGER NOT NULL
);
-- >>> SEEDS
INSERT INTO departments VALUES (1, '计算机学院', '陈国栋', '教一楼301', '0571-88100101', 1998), (2, '外国语学院', '林晓梅', '教二楼201', '0571-88100102', 1995), (3, '机械工程学院', '王铁军', '实验楼105', '0571-88100103', 1987), (4, '经济管理学院', '郑淑华', '行政楼402', '0571-88100104', 2001), (5, '数学学院', '孙立春', '教三楼108', '0571-88100105', 1985), (6, '艺术设计学院', '何婉清', '艺术楼210', '0571-88100106', 2008);
INSERT INTO teachers VALUES (1, '罗建平', 1, '教授', '2005-03-01', 14800), (2, '许文澜', 1, '副教授', '2012-09-10', 11200), (3, '唐明远', 1, '讲师', '2018-07-05', 8600), (4, '林晓芳', 2, '副教授', '2010-03-15', 10800), (5, '高翔', 2, '讲师', '2019-09-01', 8200), (6, '何国栋', 3, '教授', '2003-04-20', 15600), (7, '宋春华', 4, '副教授', '2011-06-18', 11500), (8, '黄雅琴', 4, '讲师', '2020-02-24', 8000), (9, '高丽红', 5, '教授', '2001-10-08', 16200), (10, '冯世纪', 6, '讲师', '2021-03-12', 7900);
INSERT INTO classes VALUES (1, '计科2201', 1, 2022, '陈建国', 32), (2, '计科2301', 1, 2023, '刘海燕', 30), (3, '英语2201', 2, 2022, '王丽娟', 28), (4, '机械2201', 3, 2022, '张铁柱', 35), (5, '会计2301', 4, 2023, '李慧敏', 40), (6, '数应2401', 5, 2024, '蒋文静', 26), (7, '计科2401', 1, 2024, '钱志刚', 34);
INSERT INTO students VALUES (20220101, '张伟', '男', 1, '浙江杭州', '2004-05-12', 2022), (20220102, '王芳', '女', 1, '浙江宁波', '2004-08-23', 2022), (20220105, '李强', '男', 1, '江苏南京', '2003-12-02', 2022), (20220108, '陈静', '女', 1, '浙江温州', '2004-03-17', 2022), (20220115, '郑浩', '男', 4, '河南郑州', '2004-02-08', 2022), (20230101, '刘洋', '男', 2, '安徽合肥', '2005-01-30', 2023), (20230102, '赵磊', '男', 2, '山东济南', '2005-06-11', 2023), (20230106, '孙丽', '女', 2, '浙江绍兴', '2005-09-25', 2023), (20230111, '吴敏', '女', 3, '浙江嘉兴', '2004-11-14', 2022), (20220118, '冯雪', '女', 4, '湖南长沙', '2004-07-19', 2022), (20230110, '韩梅', '女', 5, '四川成都', '2005-04-22', 2023), (20230115, '曹阳', '男', 5, '江苏苏州', '2005-10-03', 2023), (20240101, '蒋涛', '男', 6, '浙江金华', '2006-01-16', 2024), (20240103, '沈梦琪', '女', 6, '浙江湖州', '2006-05-28', 2024), (20240105, '杨帆', '男', 7, '浙江台州', '2006-03-09', 2024), (20240108, '徐婷婷', '女', 6, '上海', '2006-08-30', 2024);
INSERT INTO courses VALUES (1, '高等数学', 5.0, '必修', 80), (2, '大学英语', 4.0, '必修', 64), (3, '数据结构', 4.0, '必修', 64), (4, '操作系统', 3.5, '必修', 56), (5, '数据库原理', 3.5, '必修', 56), (6, 'Python程序设计', 2.5, '选修', 40), (7, '电子商务概论', 2.0, '选修', 32), (8, '线性代数', 3.0, '必修', 48);
INSERT INTO classrooms VALUES (1, '教一楼', '101', 120, '多媒体教室'), (2, '教一楼', '302', 60, '普通教室'), (3, '教二楼', '105', 80, '多媒体教室'), (4, '实验楼', '201', 50, '机房'), (5, '实验楼', '305', 45, '实验室'), (6, '教三楼', '208', 100, '普通教室');
INSERT INTO course_schedules VALUES (1, 3, 2, 1, 4, '周一', '1-2节', '2022-2023-1'), (2, 1, 9, 1, 6, '周二', '3-4节', '2022-2023-1'), (3, 2, 4, 1, 3, '周三', '1-2节', '2022-2023-1'), (4, 5, 2, 1, 4, '周四', '3-4节', '2023-2024-1'), (5, 4, 1, 1, 4, '周一', '1-2节', '2023-2024-2'), (6, 1, 9, 2, 6, '周二', '3-4节', '2023-2024-1'), (7, 3, 2, 2, 4, '周三', '1-2节', '2024-2025-1'), (8, 6, 3, 1, 4, '周五', '5-6节', '2024-2025-1'), (9, 7, 7, 5, 1, '周四', '1-2节', '2024-2025-1'), (10, 2, 5, 3, 3, '周二', '3-4节', '2022-2023-1'), (11, 4, 1, 7, 4, '周四', '3-4节', '2025-2026-1'), (12, 5, 2, 7, 4, '周二', '1-2节', '2025-2026-1');
INSERT INTO enrollments VALUES (1, 20220101, 1, '2022-2023-1', '2022-09-05', '已通过'), (2, 20220101, 3, '2022-2023-1', '2022-09-05', '已通过'), (3, 20220102, 1, '2022-2023-1', '2022-09-05', '已通过'), (4, 20220102, 2, '2022-2023-1', '2022-09-05', '已通过'), (5, 20220105, 3, '2022-2023-1', '2022-09-05', '已通过'), (6, 20220105, 4, '2023-2024-2', '2024-02-20', '已通过'), (7, 20220108, 1, '2022-2023-1', '2022-09-05', '已通过'), (8, 20220108, 6, '2024-2025-1', '2024-09-08', '已通过'), (9, 20220115, 2, '2022-2023-1', '2022-09-06', '已通过'), (10, 20220115, 4, '2023-2024-2', '2024-02-20', '已通过'), (11, 20230101, 3, '2023-2024-1', '2023-09-04', '已通过'), (12, 20230102, 1, '2023-2024-1', '2023-09-04', '已通过'), (13, 20230102, 6, '2024-2025-1', '2024-09-08', '已退选'), (14, 20230106, 3, '2023-2024-1', '2023-09-04', '已通过'), (15, 20230111, 2, '2022-2023-1', '2022-09-06', '已通过'), (16, 20230111, 5, '2023-2024-1', '2023-09-05', '已通过'), (17, 20240101, 8, '2025-2026-1', '2025-09-06', '已通过'), (18, 20240103, 8, '2025-2026-1', '2025-09-06', '已通过'), (19, 20240105, 3, '2025-2026-1', '2025-09-05', '已通过'), (20, 20220102, 7, '2024-2025-1', '2024-09-08', '已退选');
INSERT INTO exam_scores VALUES (1, 20220101, 1, '2022-2023-1', '2023-01-04', 88.5), (2, 20220101, 3, '2022-2023-1', '2023-01-06', 92.0), (3, 20220102, 1, '2022-2023-1', '2023-01-04', 76.0), (4, 20220102, 2, '2022-2023-1', '2023-01-05', 85.0), (5, 20220105, 3, '2022-2023-1', '2023-01-06', 64.5), (6, 20220108, 1, '2022-2023-1', '2023-01-04', 90.0), (7, 20220115, 2, '2022-2023-1', '2023-01-05', 58.0), (8, 20220105, 4, '2023-2024-2', '2024-06-26', 61.0), (9, 20220115, 4, '2023-2024-2', '2024-06-26', 73.5), (10, 20230101, 3, '2023-2024-1', '2024-01-08', 81.0), (11, 20230102, 1, '2023-2024-1', '2024-01-07', 69.5), (12, 20230106, 3, '2023-2024-1', '2024-01-08', 95.0), (13, 20230111, 2, '2022-2023-1', '2023-01-05', 78.0), (14, 20230111, 5, '2023-2024-1', '2024-01-10', 88.0), (15, 20220108, 6, '2024-2025-1', '2025-01-11', 77.0), (16, 20240101, 8, '2025-2026-1', '2025-12-29', 86.0), (17, 20240103, 8, '2025-2026-1', '2025-12-29', 93.0), (18, 20240105, 3, '2025-2026-1', '2026-01-06', 70.5), (19, 20220115, 2, '2023-2024-1', '2024-01-08', 72.0), (20, 20240103, 2, '2025-2026-1', '2026-01-07', 89.5);
INSERT INTO scholarships VALUES (1, 20220101, 2023, 6000, '一等奖'), (2, 20220102, 2023, 4000, '二等奖'), (3, 20230106, 2024, 6000, '一等奖'), (4, 20220108, 2023, 4000, '二等奖'), (5, 20220105, 2024, 2000, '三等奖'), (6, 20230111, 2024, 4000, '二等奖'), (7, 20240103, 2025, 6000, '一等奖'), (8, 20230102, 2025, 2000, '三等奖');
INSERT INTO clubs VALUES (1, '动漫社', '文艺类', '2015-09-01', 86, 3000), (2, '篮球社', '体育类', '2010-04-15', 65, 5000), (3, '编程协会', '科技类', '2012-10-20', 58, 8000), (4, '辩论队', '人文类', '2008-03-05', 40, 3500), (5, '摄影协会', '艺术类', '2016-05-12', 72, 4000), (6, '志愿者协会', '公益类', '2005-11-08', 120, 6000);
INSERT INTO club_members VALUES (1, 1, 20220102, '2022-10-15', '成员'), (2, 3, 20220101, '2022-09-20', '会长'), (3, 3, 20230101, '2023-09-18', '技术部长'), (4, 2, 20220115, '2022-10-08', '成员'), (5, 2, 20230102, '2023-10-12', '队长'), (6, 4, 20230111, '2023-09-25', '主力辩手'), (7, 5, 20220108, '2022-09-30', '副会长'), (8, 6, 20230106, '2023-10-20', '成员'), (9, 5, 20240103, '2024-10-10', '成员'), (10, 6, 20220105, '2022-11-05', '副会长');
INSERT INTO dormitories VALUES (1, '紫荆1号楼', '302', 4, 3, 900), (2, '紫荆1号楼', '305', 4, 3, 900), (3, '紫荆2号楼', '408', 4, 4, 1000), (4, '丹枫苑', '201', 6, 2, 600), (5, '丹枫苑', '504', 6, 5, 600), (6, '香樟苑', '110', 2, 1, 1400);
INSERT INTO dorm_assignments VALUES (1, 1, 20220101, '2022-09-01', 1), (2, 1, 20220105, '2022-09-01', 2), (3, 2, 20220115, '2022-09-01', 1), (4, 2, 20240105, '2024-09-02', 2), (5, 3, 20230101, '2023-09-03', 1), (6, 3, 20230102, '2023-09-03', 2), (7, 3, 20240101, '2024-09-04', 3), (8, 4, 20220102, '2022-09-01', 1), (9, 4, 20220108, '2022-09-01', 2), (10, 4, 20230111, '2023-09-03', 3), (11, 5, 20230106, '2023-09-03', 1), (12, 5, 20230110, '2023-09-03', 2), (13, 5, 20240103, '2024-09-05', 3), (14, 6, 20240108, '2024-09-05', 1);
