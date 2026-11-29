-- SQLSparrow schema s0202 · 领域=教务 · naming=en · comments=no
-- 业务子域：国际处学生交换项目管理（合作院校/语言成绩/提名/学分认定/签证保险）
-- >>> DDL
CREATE TABLE partner_universities (
    partner_id INTEGER PRIMARY KEY,
    uni_name TEXT NOT NULL,
    country TEXT NOT NULL,
    city TEXT NOT NULL,
    agreement_date TEXT NOT NULL,
    quota_per_year INTEGER NOT NULL,
    partner_status TEXT NOT NULL DEFAULT 'active'
);
CREATE TABLE exchange_programs (
    program_id INTEGER PRIMARY KEY,
    partner_id INTEGER NOT NULL REFERENCES partner_universities(partner_id),
    program_name TEXT NOT NULL,
    program_type TEXT NOT NULL,
    duration_months INTEGER NOT NULL,
    language TEXT NOT NULL,
    program_status TEXT NOT NULL
);
CREATE TABLE students (
    student_id INTEGER PRIMARY KEY,
    name TEXT NOT NULL,
    gender TEXT NOT NULL,
    major TEXT NOT NULL,
    grade INTEGER NOT NULL,
    gpa REAL NOT NULL,
    college TEXT NOT NULL
);
CREATE TABLE language_tests (
    test_id INTEGER PRIMARY KEY,
    student_id INTEGER NOT NULL REFERENCES students(student_id),
    test_type TEXT NOT NULL,
    total_score REAL NOT NULL,
    test_date TEXT NOT NULL
);
CREATE TABLE applications (
    application_id INTEGER PRIMARY KEY,
    student_id INTEGER NOT NULL REFERENCES students(student_id),
    program_id INTEGER NOT NULL REFERENCES exchange_programs(program_id),
    apply_date TEXT NOT NULL,
    ranking INTEGER NOT NULL,
    app_status TEXT NOT NULL
);
CREATE TABLE nominations (
    nomination_id INTEGER PRIMARY KEY,
    application_id INTEGER NOT NULL REFERENCES applications(application_id),
    nominate_date TEXT NOT NULL,
    nominate_rank INTEGER NOT NULL,
    confirm_status TEXT NOT NULL,
    host_reply_date TEXT
);
CREATE TABLE host_courses (
    course_id INTEGER PRIMARY KEY,
    partner_id INTEGER NOT NULL REFERENCES partner_universities(partner_id),
    course_code TEXT NOT NULL,
    course_title TEXT NOT NULL,
    credits REAL NOT NULL,
    field TEXT NOT NULL
);
CREATE TABLE credit_transfers (
    transfer_id INTEGER PRIMARY KEY,
    application_id INTEGER NOT NULL REFERENCES applications(application_id),
    course_id INTEGER NOT NULL REFERENCES host_courses(course_id),
    grade_char TEXT NOT NULL,
    converted_score REAL NOT NULL,
    transfer_status TEXT NOT NULL
);
CREATE TABLE scholarships (
    scholarship_id INTEGER PRIMARY KEY,
    scholarship_name TEXT NOT NULL,
    funding_org TEXT NOT NULL,
    amount REAL NOT NULL,
    coverage_period TEXT NOT NULL
);
CREATE TABLE scholarship_grants (
    grant_id INTEGER PRIMARY KEY,
    scholarship_id INTEGER NOT NULL REFERENCES scholarships(scholarship_id),
    application_id INTEGER NOT NULL REFERENCES applications(application_id),
    award_amount REAL NOT NULL,
    award_date TEXT NOT NULL,
    grant_status TEXT NOT NULL
);
CREATE TABLE visa_applications (
    visa_id INTEGER PRIMARY KEY,
    application_id INTEGER NOT NULL REFERENCES applications(application_id),
    visa_type TEXT NOT NULL,
    apply_date TEXT NOT NULL,
    visa_fee REAL NOT NULL,
    visa_status TEXT NOT NULL
);
CREATE TABLE insurance_policies (
    policy_id INTEGER PRIMARY KEY,
    application_id INTEGER NOT NULL REFERENCES applications(application_id),
    insurer TEXT NOT NULL,
    premium REAL NOT NULL,
    start_date TEXT NOT NULL,
    end_date TEXT NOT NULL,
    policy_status TEXT NOT NULL
);
-- >>> SEEDS
INSERT INTO partner_universities VALUES (1,'University of Melbourne','Australia','Melbourne','2018-03-15',6,'active'), (2,'University of Manchester','UK','Manchester','2015-09-01',8,'active'), (3,'Universitaet Stuttgart','Germany','Stuttgart','2019-04-20',4,'active'), (4,'Kyoto University','Japan','Kyoto','2012-10-08',5,'active'), (5,'University of Toronto','Canada','Toronto','2020-06-12',4,'suspended'), (6,'Nanyang Technological University','Singapore','Singapore','2017-02-26',10,'active'), (7,'Universite Paris Cite','France','Paris','2021-05-30',3,'active'), (8,'TU Delft','Netherlands','Delft','2022-11-14',4,'active');
INSERT INTO exchange_programs VALUES (1,1,'Semester Exchange - School of CS','semester',6,'english','open'), (2,1,'Summer Research Internship','summer',2,'english','closed'), (3,2,'Dual Degree in Materials Science','dual_degree',24,'english','open'), (4,2,'Semester Exchange - Business School','semester',6,'english','open'), (5,3,'Semester Exchange - Mechanical Eng','semester',6,'german','recruiting'), (6,4,'Semester Exchange - Energy Science','semester',6,'japanese','open'), (7,4,'Summer Field Program','summer',3,'japanese','paused'), (8,6,'Semester Exchange - Media and Communication','semester',6,'english','open'), (9,6,'Dual Degree in Artificial Intelligence','dual_degree',24,'english','open'), (10,7,'Semester Exchange - Design','semester',5,'french','recruiting'), (11,8,'Semester Exchange - Water Management','semester',6,'english','open'), (12,5,'Semester Exchange - Life Sciences','semester',6,'english','paused');
INSERT INTO students VALUES (20221001,'陈雨涵','女','计算机科学与技术',4,3.72,'信息学院'), (20221002,'王子昂','男','机械工程',4,3.45,'机械学院'), (20221003,'李思颖','女','材料科学与工程',4,3.88,'材料学院'), (20221004,'吴子谦','男','能源与动力工程',3,3.21,'能源学院'), (20221005,'赵语桐','女','传播学',3,3.56,'传媒学院'), (20221006,'孙牧遥','男','软件工程',3,3.15,'信息学院'), (20221007,'周茉','女','工商管理',4,3.93,'商学院'), (20221008,'郑北辰','男','土木工程',3,2.98,'土木学院'), (20221009,'冯晓萱','女','环境工程',4,3.64,'环境学院'), (20221010,'许清扬','男','工业设计',4,3.37,'设计学院'), (20221011,'何雨时','女','日语专业',3,3.81,'外国语学院'), (20221012,'秦朗','男','计算机科学与技术',3,3.05,'信息学院'), (20221013,'杨柳','女','传播学',3,3.42,'传媒学院'), (20221014,'苏子墨','男','人工智能',4,3.59,'信息学院');
INSERT INTO language_tests VALUES (1,20221001,'IELTS',6.5,'2023-03-11'), (2,20221001,'IELTS',7.0,'2024-02-17'), (3,20221003,'IELTS',7.5,'2023-10-21'), (4,20221002,'TOEFL',92.0,'2023-09-09'), (5,20221004,'TOEFL',80.0,'2024-03-16'), (6,20221005,'IELTS',6.0,'2024-04-13'), (7,20221007,'IELTS',7.0,'2023-12-02'), (8,20221007,'TOEFL',103.0,'2024-05-25'), (9,20221011,'JLPT',145.0,'2023-07-09'), (10,20221011,'JLPT',155.0,'2024-07-07'), (11,20221012,'TOEFL',76.0,'2024-09-14'), (12,20221012,'TOEFL',85.0,'2025-01-18'), (13,20221010,'IELTS',6.5,'2024-11-23'), (14,20221014,'TOEFL',95.0,'2024-08-10'), (15,20221009,'IELTS',7.0,'2024-06-15'), (16,20221006,'IELTS',5.5,'2025-03-08');
INSERT INTO applications VALUES (1,20221001,1,'2024-03-05',2,'accepted'), (2,20221003,3,'2024-01-20',1,'accepted'), (3,20221002,5,'2025-02-11',3,'nominated'), (4,20221004,6,'2025-03-02',1,'interview'), (5,20221005,8,'2025-03-08',2,'accepted'), (6,20221007,4,'2024-03-12',1,'accepted'), (7,20221011,6,'2024-03-15',2,'nominated'), (8,20221011,10,'2025-04-01',1,'rejected'), (9,20221012,9,'2025-03-20',4,'submitted'), (10,20221014,9,'2025-03-22',2,'interview'), (11,20221010,10,'2025-04-05',3,'withdrawn'), (12,20221009,11,'2026-03-10',1,'submitted'), (13,20221006,8,'2026-03-12',5,'submitted'), (14,20221001,9,'2025-10-14',1,'withdrawn'), (15,20221003,12,'2026-03-15',2,'rejected'), (16,20221004,7,'2024-04-10',1,'accepted'), (17,20221007,9,'2026-03-18',3,'interview'), (18,20221005,10,'2026-04-02',1,'submitted');
INSERT INTO nominations VALUES (1,1,'2024-04-08',1,'confirmed','2024-04-25'), (2,2,'2024-02-25',1,'confirmed','2024-03-10'), (3,3,'2025-03-18',2,'confirmed','2025-04-02'), (4,5,'2025-04-04',1,'confirmed','2025-04-18'), (5,6,'2024-04-15',1,'confirmed','2024-05-03'), (6,7,'2024-04-20',2,'confirmed','2024-05-11'), (7,8,'2025-04-28',1,'declined','2025-05-12'), (8,4,'2025-04-10',1,'pending',NULL), (9,16,'2024-05-06',1,'confirmed','2024-05-20'), (10,17,'2026-04-15',2,'pending',NULL), (11,10,'2025-04-25',2,'pending',NULL);
INSERT INTO host_courses VALUES (1,1,'COMP30019','Graphics and Interaction',7.5,'computer science'), (2,1,'INFO20002','Foundations of Data Science',6.25,'data science'), (3,2,'MATS30201','Advanced Alloy Design',15.0,'materials science'), (4,2,'BMAN20821','Marketing Intelligence',10.0,'business'), (5,3,'MB-ME-4410','Numerische Stromungsmechanik',6.0,'mechanical engineering'), (6,4,'ENERGY201','Advanced Energy Conversion',6.0,'energy'), (7,4,'ENV320','Hydrogen Energy Systems',6.0,'energy'), (8,6,'COMM4021','Digital Media Analytics',4.0,'communication'), (9,6,'AI5201','Deep Learning Fundamentals',4.0,'artificial intelligence'), (10,7,'DSN301','Typographie et Mise en Page',6.0,'design'), (11,8,'CIE4721','Urban Water Systems',6.0,'water management'), (12,8,'MT4450','Coastal Engineering',6.0,'ocean engineering');
INSERT INTO credit_transfers VALUES (1,1,1,'A',92.0,'approved'), (2,1,2,'B',85.0,'approved'), (3,2,3,'A',95.0,'approved'), (4,5,8,'B',88.0,'approved'), (5,6,4,'A',90.0,'approved'), (6,7,6,'B',84.0,'pending'), (7,7,7,'A',91.0,'pending'), (8,3,5,'C',76.0,'approved'), (9,2,4,'B',81.0,'rejected'), (10,14,2,'B',80.0,'rejected'), (11,9,9,'A',93.0,'pending'), (12,5,9,'A',89.0,'approved'), (13,16,7,'B',83.0,'approved'), (14,1,9,'B',86.0,'rejected'), (15,17,6,'A',94.0,'pending');
INSERT INTO scholarships VALUES (1,'国家留学基金委公派奖学金','China Scholarship Council',12000.0,'monthly'), (2,'校级海外交流专项资助','学校国际处',8000.0,'one-time'), (3,'雏鹰计划交换生奖学金','校友基金会',6000.0,'one-time'), (4,'启航双学位助学金','校企合作基金',20000.0,'annual'), (5,'海燕奖学金','地方教育基金会',5000.0,'one-time'), (6,'语言研修资助金','外语学院',3000.0,'one-time');
INSERT INTO scholarship_grants VALUES (1,1,2,12000.0,'2024-06-01','disbursed'), (2,2,1,8000.0,'2024-05-12','disbursed'), (3,2,6,8000.0,'2024-05-20','disbursed'), (4,3,5,6000.0,'2025-05-08','disbursed'), (5,4,2,20000.0,'2024-09-01','granted'), (6,5,3,5000.0,'2025-06-15','disbursed'), (7,5,7,5000.0,'2024-07-02','revoked'), (8,2,16,8000.0,'2024-05-28','disbursed'), (9,6,11,3000.0,'2025-06-30','revoked'), (10,3,3,6000.0,'2025-06-10','granted');
INSERT INTO visa_applications VALUES (1,1,'student','2024-05-06',710.0,'issued'), (2,2,'student','2024-04-02',890.0,'issued'), (3,5,'student','2025-04-25',960.0,'issued'), (4,6,'student','2024-05-10',1180.0,'issued'), (5,3,'student','2024-03-28',75.0,'issued'), (6,16,'exchange','2024-05-15',280.0,'issued'), (7,7,'exchange','2024-05-18',280.0,'issued'), (8,4,'student','2025-05-06',1180.0,'preparing'), (9,10,'student','2025-05-15',890.0,'denied'), (10,17,'student','2026-04-20',890.0,'preparing'), (11,9,'student','2026-05-08',890.0,'submitted'), (12,12,'student','2026-05-12',75.0,'preparing');
INSERT INTO insurance_policies VALUES (1,1,'中国平安',1450.0,'2024-07-01','2025-01-31','expired'), (2,2,'中国平安',5200.0,'2024-09-01','2026-08-31','active'), (3,3,'太平洋保险',4980.0,'2024-09-01','2026-07-31','active'), (4,5,'中国人寿',1500.0,'2025-08-15','2026-02-28','active'), (5,6,'中国平安',1380.0,'2024-09-10','2025-03-31','expired'), (6,16,'太平洋保险',620.0,'2024-07-20','2024-10-20','expired'), (7,7,'中国人寿',1420.0,'2024-10-01','2025-04-30','expired'), (8,4,'中国平安',1600.0,'2025-09-01','2026-03-31','cancelled'), (9,12,'安联保险',2600.0,'2026-08-01','2027-01-31','active'), (10,3,'美亚保险',3300.0,'2025-09-01','2026-06-30','active'), (11,16,'太平洋保险',660.0,'2025-07-15','2025-10-15','cancelled'), (12,5,'众安保险',1450.0,'2026-03-01','2026-08-31','active');
