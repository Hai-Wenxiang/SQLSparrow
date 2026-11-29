-- SQLSparrow schema s0032 · 领域=教务 · naming=mixed · comments=no
-- >>> DDL
CREATE TABLE "班级表" (
    class_id INTEGER PRIMARY KEY,
    class_name TEXT NOT NULL,
    grade TEXT NOT NULL,
    head_teacher TEXT NOT NULL,
    student_count INTEGER NOT NULL
);
CREATE TABLE "教师表" (
    teacher_id INTEGER PRIMARY KEY,
    name TEXT NOT NULL,
    subject TEXT NOT NULL,
    title TEXT NOT NULL,
    hire_date TEXT NOT NULL
);
CREATE TABLE "学生表" (
    student_id INTEGER PRIMARY KEY,
    name TEXT NOT NULL,
    gender TEXT NOT NULL,
    birth_date TEXT NOT NULL,
    class_id INTEGER NOT NULL REFERENCES "班级表"(class_id),
    hometown TEXT NOT NULL,
    enrollment_year INTEGER NOT NULL
);
CREATE TABLE "课程表" (
    course_id INTEGER PRIMARY KEY,
    course_name TEXT NOT NULL,
    credit REAL NOT NULL,
    teacher_id INTEGER NOT NULL REFERENCES "教师表"(teacher_id),
    semester TEXT NOT NULL
);
CREATE TABLE "选课表" (
    enroll_id INTEGER PRIMARY KEY,
    student_id INTEGER NOT NULL REFERENCES "学生表"(student_id),
    course_id INTEGER NOT NULL REFERENCES "课程表"(course_id),
    score INTEGER NOT NULL,
    term TEXT NOT NULL
);
CREATE TABLE "奖学金表" (
    award_id INTEGER PRIMARY KEY,
    student_id INTEGER NOT NULL REFERENCES "学生表"(student_id),
    award_name TEXT NOT NULL,
    amount REAL NOT NULL,
    award_date TEXT NOT NULL
);
-- >>> SEEDS
INSERT INTO "班级表" VALUES
(1,'高一(1)班','高一','王建国',3),
(2,'高一(2)班','高一','刘芳',3),
(3,'高二(1)班','高二','陈美玲',4),
(4,'高二(2)班','高二','周正阳',3),
(5,'高三(1)班','高三','林晓芸',2);
INSERT INTO "教师表" VALUES
(1,'王建国','语文','高级教师','2005-08-20'),
(2,'刘芳','数学','一级教师','2012-03-15'),
(3,'陈美玲','英语','高级教师','2008-09-01'),
(4,'周正阳','物理','特级教师','2001-07-10'),
(5,'林晓芸','化学','一级教师','2015-08-25'),
(6,'郑国栋','体育','二级教师','2019-09-02');
INSERT INTO "学生表" VALUES
(1,'陈子昂','男','2009-03-12',1,'杭州',2024),
(2,'林思齐','女','2009-07-25',1,'苏州',2024),
(3,'黄博文','男','2009-11-02',1,'宁波',2024),
(4,'徐若涵','女','2009-05-18',2,'南京',2024),
(5,'杨振宇','男','2009-09-09',2,'无锡',2024),
(6,'何静怡','女','2009-01-30',2,'常州',2024),
(7,'罗浩轩','男','2008-04-22',3,'武汉',2023),
(8,'高欣然','女','2008-08-15',3,'长沙',2023),
(9,'谢明轩','男','2008-10-08',3,'郑州',2023),
(10,'邓雨薇','女','2008-06-03',3,'洛阳',2023),
(11,'曾子墨','男','2008-02-14',4,'成都',2023),
(12,'彭诗涵','女','2008-12-21',4,'重庆',2023),
(13,'卢俊杰','男','2008-09-17',4,'绵阳',2023),
(14,'傅天磊','男','2007-05-26',5,'西安',2022),
(15,'白雪晴','女','2007-03-08',5,'兰州',2022);
INSERT INTO "课程表" VALUES
(1,'语文',4,1,'2024-2025-1'),
(2,'数学',5,2,'2024-2025-1'),
(3,'英语',4,3,'2024-2025-2'),
(4,'物理',3,4,'2024-2025-2'),
(5,'化学',3,5,'2025-2026-1'),
(6,'体育',1,6,'2025-2026-1');
INSERT INTO "选课表" VALUES
(1,1,1,85,'2024-2025-1'),
(2,1,2,78,'2024-2025-1'),
(3,2,3,92,'2024-2025-2'),
(4,2,1,88,'2024-2025-1'),
(5,3,2,95,'2024-2025-1'),
(6,3,4,81,'2024-2025-2'),
(7,4,3,76,'2024-2025-2'),
(8,5,2,69,'2024-2025-1'),
(9,5,4,73,'2024-2025-2'),
(10,6,1,90,'2024-2025-1'),
(11,7,4,88,'2024-2025-2'),
(12,8,2,97,'2024-2025-1'),
(13,9,3,65,'2024-2025-2'),
(14,10,1,72,'2024-2025-1'),
(15,11,4,93,'2024-2025-2'),
(16,12,5,84,'2025-2026-1'),
(17,13,5,58,'2025-2026-1'),
(18,14,4,66,'2024-2025-2'),
(19,15,1,79,'2024-2025-1'),
(20,6,6,95,'2025-2026-1');
INSERT INTO "奖学金表" VALUES
(1,3,'校级三好学生',500.00,'2025-01-10'),
(2,8,'数学竞赛一等奖',1000.00,'2025-03-20'),
(3,11,'物理竞赛省二等奖',1500.00,'2025-04-15'),
(4,2,'英语演讲比赛一等奖',800.00,'2025-05-22'),
(5,7,'校一等奖学金',2000.00,'2026-01-15'),
(6,12,'化学实验技能大赛二等奖',600.00,'2026-04-18');
