-- SQLSparrow schema s0132 · 领域=教务 · naming=en · comments=no
-- >>> DDL
CREATE TABLE departments (
    dept_id INTEGER PRIMARY KEY,
    dept_name TEXT NOT NULL,
    building TEXT NOT NULL,
    annual_budget REAL NOT NULL
);
CREATE TABLE students (
    student_id INTEGER PRIMARY KEY,
    name TEXT NOT NULL,
    gender TEXT NOT NULL,
    dept_id INTEGER NOT NULL REFERENCES departments(dept_id),
    class_name TEXT NOT NULL,
    enrollment_date TEXT NOT NULL,
    gpa REAL NOT NULL
);
CREATE TABLE courses (
    course_id INTEGER PRIMARY KEY,
    course_name TEXT NOT NULL,
    dept_id INTEGER NOT NULL REFERENCES departments(dept_id),
    credits INTEGER NOT NULL,
    weekly_hours INTEGER NOT NULL,
    teacher_name TEXT NOT NULL
);
CREATE TABLE enrollments (
    enrollment_id INTEGER PRIMARY KEY,
    student_id INTEGER NOT NULL REFERENCES students(student_id),
    course_id INTEGER NOT NULL REFERENCES courses(course_id),
    term TEXT NOT NULL,
    score REAL NOT NULL
);
-- >>> SEEDS
INSERT INTO departments VALUES (1,'计算机科学与技术','格物楼',1860000.00),(2,'软件工程','格物楼',1520000.00),(3,'电子信息工程','知行楼',1280000.00),(4,'外国语学院','文渊楼',960000.00),(5,'经济管理学院','明德楼',1100000.00),(6,'数学学院','格物楼',890000.00);
INSERT INTO students VALUES (1,'陈昊','男',1,'计算机2201班','2022-09-01',3.62),(2,'林雨桐','女',1,'计算机2201班','2022-09-01',3.85),(3,'王梓豪','男',2,'软工2202班','2022-09-01',3.10),(4,'苏婉宁','女',4,'英语2203班','2022-09-01',3.78),(5,'郑凯文','男',3,'电信2201班','2022-09-01',2.95),(6,'黄欣怡','女',5,'会计2301班','2023-09-04',3.42),(7,'杨子睿','男',1,'计算机2302班','2023-09-04',3.90),(8,'徐若涵','女',6,'数学2301班','2023-09-04',3.55),(9,'郭俊驰','男',2,'软工2301班','2023-09-04',2.88),(10,'罗诗涵','女',4,'翻译2401班','2024-09-02',3.66),(11,'蒋承志','男',3,'电信2402班','2024-09-02',3.21),(12,'沈梦洁','女',5,'金融2401班','2024-09-02',3.48),(13,'韩磊','男',6,'数学2401班','2024-09-02',2.76),(14,'潘佳琪','女',1,'计算机2501班','2025-09-01',3.72),(15,'袁浩然','男',2,'软工2501班','2025-09-01',3.05);
INSERT INTO courses VALUES (1,'数据结构',1,4,64,'周慧敏'),(2,'操作系统',1,4,64,'吴建平'),(3,'数据库原理',1,3,48,'周慧敏'),(4,'软件工程导论',2,3,48,'马晓东'),(5,'Java程序设计',2,4,64,'马晓东'),(6,'信号与系统',3,4,64,'孙立群'),(7,'大学英语精读',4,3,48,'Linda Carter'),(8,'英美文学选读',4,2,32,'赵慧芳'),(9,'管理会计学',5,3,48,'何志远'),(10,'数学分析',6,5,80,'郑立国');
INSERT INTO enrollments VALUES (1,1,1,'2022-2023-2',88.0),(2,1,2,'2023-2024-1',76.0),(3,1,3,'2023-2024-2',91.0),(4,2,1,'2022-2023-2',95.0),(5,2,3,'2023-2024-1',89.0),(6,3,5,'2022-2023-2',64.0),(7,3,4,'2023-2024-1',71.0),(8,4,7,'2022-2023-2',92.0),(9,5,6,'2022-2023-2',58.0),(10,5,6,'2023-2024-1',66.0),(11,6,9,'2024-2025-1',84.0),(12,7,1,'2024-2025-1',90.0),(13,7,2,'2024-2025-2',87.0),(14,8,10,'2024-2025-1',79.0),(15,9,5,'2024-2025-1',52.0),(16,9,5,'2024-2025-2',63.0),(17,10,8,'2024-2025-2',94.0),(18,11,6,'2024-2025-2',68.0),(19,12,9,'2025-2026-1',81.0),(20,14,10,'2025-2026-1',74.0);
