-- SQLSparrow schema s0232 · 领域=教务 · naming=en · comments=no
-- 业务子域：留学生中文预科教学（师资/预科班/学员管理/选课/HSK考试）
-- >>> DDL
CREATE TABLE instructors (
    instructor_id INTEGER PRIMARY KEY,
    instructor_name TEXT NOT NULL,
    title TEXT NOT NULL,
    specialty TEXT NOT NULL,
    hire_date TEXT NOT NULL,
    teaching_load INTEGER NOT NULL DEFAULT 12
);
CREATE TABLE prep_classes (
    class_id INTEGER PRIMARY KEY,
    class_name TEXT NOT NULL,
    hsk_target_level TEXT NOT NULL,
    term TEXT NOT NULL,
    classroom TEXT NOT NULL,
    instructor_id INTEGER NOT NULL REFERENCES instructors(instructor_id),
    capacity INTEGER NOT NULL DEFAULT 25
);
CREATE TABLE students (
    student_id INTEGER PRIMARY KEY,
    full_name TEXT NOT NULL,
    nationality TEXT NOT NULL,
    gender TEXT NOT NULL,
    birth_date TEXT NOT NULL,
    class_id INTEGER NOT NULL REFERENCES prep_classes(class_id),
    scholarship_type TEXT NOT NULL,
    scholarship_amount REAL NOT NULL DEFAULT 0,
    enrollment_status TEXT NOT NULL,
    enroll_date TEXT NOT NULL
);
CREATE TABLE courses (
    course_id INTEGER PRIMARY KEY,
    course_name TEXT NOT NULL,
    course_type TEXT NOT NULL,
    weekly_hours INTEGER NOT NULL,
    instructor_id INTEGER NOT NULL REFERENCES instructors(instructor_id)
);
CREATE TABLE course_selections (
    selection_id INTEGER PRIMARY KEY,
    student_id INTEGER NOT NULL REFERENCES students(student_id),
    course_id INTEGER NOT NULL REFERENCES courses(course_id),
    term TEXT NOT NULL,
    midterm_score INTEGER NOT NULL,
    final_score INTEGER NOT NULL,
    attendance_rate INTEGER NOT NULL
);
CREATE TABLE hsk_results (
    result_id INTEGER PRIMARY KEY,
    student_id INTEGER NOT NULL REFERENCES students(student_id),
    exam_level TEXT NOT NULL,
    exam_date TEXT NOT NULL,
    listening_score INTEGER NOT NULL,
    reading_score INTEGER NOT NULL,
    writing_score INTEGER NOT NULL,
    total_score INTEGER NOT NULL,
    pass_flag TEXT NOT NULL
);
-- >>> SEEDS
INSERT INTO instructors VALUES (1,'Prof. Li Weiming','Professor','Teaching Chinese as Foreign Language','2005-09-01',14), (2,'Dr. Chen Lili','Associate Professor','Applied Linguistics','2011-03-15',12), (3,'Ms. Wang Yan','Senior Lecturer','Teaching Chinese as Foreign Language','2014-08-25',16), (4,'Mr. Zhang Hao','Lecturer','Linguistics','2018-02-26',14), (5,'Ms. Zhao Min','Associate Professor','Second Language Acquisition','2010-09-06',12), (6,'Mr. Liu Qiang','Senior Lecturer','Cross-cultural Communication','2016-08-22',15), (7,'Ms. Sun Juan','Lecturer','Teaching Chinese as Foreign Language','2019-09-02',16), (8,'Mr. Zhou Jian','Professor','Applied Linguistics','2008-03-03',10);
INSERT INTO prep_classes VALUES (1,'Prep-A1 Day Class 1','HSK2','2023 Fall','Teaching Building B 301',3,25), (2,'Prep-A2 Day Class 1','HSK3','2023 Fall','Teaching Building B 302',2,28), (3,'Prep-B1 Intensive Class','HSK4','2024 Spring','International Dorm L1 105',1,22), (4,'Prep-A1 Day Class 2','HSK2','2024 Fall','Teaching Building C 208',7,26), (5,'Prep-B2 Science Track','HSK5','2024 Fall','Science Building 402',5,20), (6,'Prep-A2 Evening Class','HSK3','2025 Spring','Online Classroom 3',4,30), (7,'Prep-C1 Advanced Class','HSK6','2025 Fall','International Dorm L1 202',8,18), (8,'Prep-A1 Day Class 3','HSK2','2025 Fall','Teaching Building B 305',7,24);
INSERT INTO students VALUES (1,'Ahmad Khan','Pakistan','M','2003-05-12',1,'Chinese Government Scholarship',25000.0,'enrolled','2023-09-01'), (2,'Siti Rahmawati','Indonesia','F','2004-02-20',1,'Confucius Institute Scholarship',22000.0,'completed','2023-09-01'), (3,'Dmitry Sokolov','Russia','M','2002-11-03',1,'Self-funded',0.0,'probation','2023-09-03'), (4,'Ngo Thi Mai Anh','Vietnam','F','2003-08-17',2,'University Scholarship',15000.0,'enrolled','2023-09-02'), (5,'Kareem Hassan','Egypt','M','2001-12-25',2,'Chinese Government Scholarship',25000.0,'enrolled','2023-09-02'), (6,'Aigerim Serik','Kazakhstan','F','2004-06-30',2,'Self-funded',0.0,'probation','2023-09-05'), (7,'Chidi Okafor','Nigeria','M','2003-03-14',3,'Chinese Government Scholarship',25000.0,'enrolled','2024-03-01'), (8,'Le Quang Hung','Vietnam','M','2004-09-09',3,'Self-funded',0.0,'enrolled','2024-03-02'), (9,'Anisa Rahman','Bangladesh','F','2003-07-21',3,'Confucius Institute Scholarship',22000.0,'enrolled','2024-03-01'), (10,'Carlos Silva','Brazil','M','2002-04-11',4,'Self-funded',0.0,'enrolled','2024-09-01'), (11,'Ploy Chaiyaphon','Thailand','F','2004-10-05',4,'University Scholarship',15000.0,'enrolled','2024-09-02'), (12,'Aliyev Rahim','Azerbaijan','M','2003-01-28',5,'Chinese Government Scholarship',25000.0,'enrolled','2024-09-01'), (13,'Nguyen Thao Vy','Vietnam','F','2004-05-16',5,'Self-funded',0.0,'suspended','2024-09-03'), (14,'Bat-Erdene Tugs','Mongolia','M','2003-12-08',6,'Chinese Government Scholarship',25000.0,'enrolled','2025-03-03'), (15,'Laila Azizi','Morocco','F','2004-08-23',6,'University Scholarship',15000.0,'enrolled','2025-03-02'), (16,'Ivan Petrov','Russia','M','2002-10-19',7,'Self-funded',0.0,'withdrawn','2025-09-01');
INSERT INTO courses VALUES (1,'Comprehensive Chinese I','Language Core',10,1), (2,'Comprehensive Chinese II','Language Core',10,2), (3,'HSK3 Intensive Reading','Test Prep',4,3), (4,'HSK4 Intensive Listening','Test Prep',4,4), (5,'Chinese Characters Workshop','Literacy',2,7), (6,'Oral Chinese Practice','Language Skills',4,6), (7,'Chinese Culture Overview','Culture',2,8), (8,'Academic Chinese for STEM','ESP',4,5), (9,'Business Chinese Basics','ESP',4,3), (10,'HSK5 Sprint Course','Test Prep',6,5);
INSERT INTO course_selections VALUES (1,1,1,'2023 Fall',78,85,96), (2,1,3,'2023 Fall',65,72,88), (3,1,5,'2023 Fall',82,88,92), (4,2,1,'2023 Fall',88,93,98), (5,2,6,'2023 Fall',90,94,95), (6,2,7,'2023 Fall',76,81,90), (7,3,1,'2023 Fall',55,48,61), (8,3,3,'2023 Fall',60,52,70), (9,4,2,'2024 Spring',71,79,93), (10,4,4,'2024 Spring',68,75,89), (11,5,2,'2024 Spring',83,90,97), (12,5,8,'2024 Spring',77,84,91), (13,7,1,'2024 Spring',66,74,87), (14,7,6,'2024 Spring',70,77,84), (15,10,3,'2024 Fall',59,66,78), (16,10,1,'2024 Fall',62,70,81), (17,11,5,'2024 Fall',85,91,96), (18,12,10,'2024 Fall',73,80,90), (19,14,1,'2025 Spring',80,86,94), (20,14,9,'2025 Spring',69,76,88);
INSERT INTO hsk_results VALUES (1,1,'HSK3','2024-05-18',85,80,75,240,'pass'), (2,2,'HSK4','2024-06-15',90,85,80,255,'pass'), (3,2,'HSK5','2025-05-17',82,78,70,230,'pass'), (4,4,'HSK3','2024-05-18',78,70,65,213,'pass'), (5,5,'HSK4','2024-06-15',75,68,62,205,'pass'), (6,3,'HSK3','2024-05-18',55,48,42,145,'fail'), (7,7,'HSK3','2024-12-07',70,62,58,190,'pass'), (8,8,'HSK3','2024-12-07',60,55,45,160,'fail'), (9,11,'HSK3','2025-05-18',88,82,76,246,'pass'), (10,12,'HSK4','2025-06-14',80,74,66,220,'pass'), (11,14,'HSK3','2025-12-06',76,70,64,210,'pass'), (12,15,'HSK3','2025-12-06',65,58,52,175,'fail'), (13,14,'HSK4','2026-05-16',72,66,58,196,'pass'), (14,15,'HSK3','2026-05-16',70,64,56,190,'pass');
