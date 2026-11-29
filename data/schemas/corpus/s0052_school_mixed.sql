-- SQLSparrow schema s0052 · 领域=教务 · naming=mixed · comments=no
-- >>> DDL
CREATE TABLE "学生表" (
    student_id INTEGER PRIMARY KEY,
    student_name TEXT NOT NULL,
    gender TEXT NOT NULL,
    major TEXT NOT NULL,
    enrollment_date TEXT NOT NULL,
    entrance_score REAL NOT NULL
);
CREATE TABLE "课程表" (
    course_id INTEGER PRIMARY KEY,
    course_name TEXT NOT NULL,
    credit REAL NOT NULL,
    teacher_name TEXT NOT NULL,
    semester TEXT NOT NULL,
    course_hours INTEGER NOT NULL
);
CREATE TABLE "成绩表" (
    score_id INTEGER PRIMARY KEY,
    student_id INTEGER NOT NULL REFERENCES "学生表"(student_id),
    course_id INTEGER NOT NULL REFERENCES "课程表"(course_id),
    exam_date TEXT NOT NULL,
    exam_type TEXT NOT NULL,
    score REAL NOT NULL
);
-- >>> SEEDS
INSERT INTO "学生表" VALUES
(1,'陈志远','男','计算机科学与技术','2022-09-01',612),
(2,'王雪柔','女','软件工程','2022-09-01',598),
(3,'李昊然','男','计算机科学与技术','2023-09-01',625),
(4,'赵一诺','女','数据科学','2023-09-01',640),
(5,'孙博文','男','软件工程','2024-09-01',587),
(6,'周雅琴','女','数据科学','2024-09-01',603),
(7,'吴子轩','男','网络工程','2025-09-01',574),
(8,'郑晓彤','女','计算机科学与技术','2025-09-01',618),
(9,'冯立群','男','网络工程','2022-09-01',590),
(10,'蒋依琳','女','软件工程','2026-09-01',595);
INSERT INTO "课程表" VALUES
(1,'高等数学A(上)',5.0,'张立敏','2024-2025-1',80),
(2,'数据结构',4.5,'王建国','2024-2025-1',64),
(3,'操作系统',4.0,'刘晓东','2025-2026-2',64),
(4,'大学英语III',3.0,'陈美琳','2024-2025-2',48),
(5,'线性代数',3.5,'张立敏','2025-2026-1',56),
(6,'计算机网络',4.0,'王建国','2025-2026-1',64);
INSERT INTO "成绩表" VALUES
(1,1,1,'2024-01-10','期末',91),
(2,1,2,'2024-06-20','期末',88),
(3,2,1,'2024-01-10','期末',84),
(4,2,4,'2024-06-18','期末',79),
(5,3,1,'2025-01-08','期末',95),
(6,3,2,'2025-01-15','期末',90),
(7,4,2,'2025-01-15','期末',86),
(8,4,3,'2025-06-25','期末',92),
(9,5,2,'2025-06-25','期末',71),
(10,5,5,'2025-06-28','期末',66),
(11,6,1,'2025-01-08','期末',77),
(12,6,6,'2026-01-12','期末',83),
(13,7,5,'2026-01-12','期末',58),
(14,7,5,'2026-02-28','补考',71),
(15,8,6,'2026-06-24','期末',89),
(16,9,4,'2024-06-18','期末',82),
(17,10,4,'2026-06-24','期末',85);
