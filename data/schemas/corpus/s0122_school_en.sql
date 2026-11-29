-- SQLSparrow schema s0122 · 领域=教务 · naming=en · comments=no
-- >>> DDL
CREATE TABLE departments (
    dept_id INTEGER PRIMARY KEY,
    dept_name TEXT NOT NULL,
    building TEXT NOT NULL,
    established_year INTEGER NOT NULL
);
CREATE TABLE majors (
    major_id INTEGER PRIMARY KEY,
    major_name TEXT NOT NULL,
    dept_id INTEGER NOT NULL REFERENCES departments(dept_id),
    duration_years INTEGER NOT NULL
);
CREATE TABLE classes (
    class_id INTEGER PRIMARY KEY,
    class_name TEXT NOT NULL,
    major_id INTEGER NOT NULL REFERENCES majors(major_id),
    grade INTEGER NOT NULL,
    student_count INTEGER NOT NULL,
    advisor TEXT NOT NULL
);
CREATE TABLE students (
    student_id INTEGER PRIMARY KEY,
    student_no TEXT NOT NULL,
    name TEXT NOT NULL,
    gender TEXT NOT NULL,
    birth_date TEXT NOT NULL,
    class_id INTEGER NOT NULL REFERENCES classes(class_id),
    hometown TEXT NOT NULL,
    enrollment_year INTEGER NOT NULL
);
CREATE TABLE teachers (
    teacher_id INTEGER PRIMARY KEY,
    name TEXT NOT NULL,
    title TEXT NOT NULL,
    dept_id INTEGER NOT NULL REFERENCES departments(dept_id),
    hire_date TEXT NOT NULL,
    salary REAL NOT NULL
);
CREATE TABLE dormitories (
    dorm_id INTEGER PRIMARY KEY,
    building_name TEXT NOT NULL,
    room_no TEXT NOT NULL,
    capacity INTEGER NOT NULL,
    occupied INTEGER NOT NULL,
    room_fee REAL NOT NULL
);
CREATE TABLE courses (
    course_id INTEGER PRIMARY KEY,
    course_name TEXT NOT NULL,
    credit REAL NOT NULL,
    hours INTEGER NOT NULL,
    dept_id INTEGER NOT NULL REFERENCES departments(dept_id)
);
CREATE TABLE offerings (
    offer_id INTEGER PRIMARY KEY,
    course_id INTEGER NOT NULL REFERENCES courses(course_id),
    teacher_id INTEGER NOT NULL REFERENCES teachers(teacher_id),
    semester TEXT NOT NULL,
    classroom TEXT NOT NULL,
    capacity INTEGER NOT NULL,
    enrolled_count INTEGER NOT NULL
);
CREATE TABLE scores (
    score_id INTEGER PRIMARY KEY,
    student_id INTEGER NOT NULL REFERENCES students(student_id),
    offer_id INTEGER NOT NULL REFERENCES offerings(offer_id),
    score REAL NOT NULL
);
CREATE TABLE dorm_assignment (
    assign_id INTEGER PRIMARY KEY,
    student_id INTEGER NOT NULL REFERENCES students(student_id),
    dorm_id INTEGER NOT NULL REFERENCES dormitories(dorm_id),
    bed_no INTEGER NOT NULL,
    check_in_date TEXT NOT NULL
);
CREATE TABLE scholarships (
    scholarship_id INTEGER PRIMARY KEY,
    student_id INTEGER NOT NULL REFERENCES students(student_id),
    amount REAL NOT NULL,
    sch_year INTEGER NOT NULL,
    level TEXT NOT NULL
);
CREATE TABLE tuition_fees (
    fee_id INTEGER PRIMARY KEY,
    student_id INTEGER NOT NULL REFERENCES students(student_id),
    semester TEXT NOT NULL,
    tuition_amount REAL NOT NULL,
    paid_amount REAL NOT NULL,
    pay_date TEXT NOT NULL
);
-- >>> SEEDS
INSERT INTO departments VALUES (1,'计算机科学与技术学院','笃行楼',1998),(2,'电子工程学院','致远楼',1995),(3,'外国语学院','文渊楼',1987),(4,'经济管理学院','明理楼',1993),(5,'机械工程学院','求实楼',1990),(6,'数学学院','格致楼',1982);
INSERT INTO majors VALUES (1,'计算机科学与技术',1,4),(2,'软件工程',1,4),(3,'人工智能',1,4),(4,'通信工程',2,4),(5,'英语',3,4),(6,'金融学',4,4),(7,'会计学',4,4),(8,'机械设计制造及其自动化',5,4);
INSERT INTO classes VALUES (1,'计科2201班',1,2022,32,'高建平'),(2,'计科2301班',1,2023,35,'陈立群'),(3,'软工2202班',2,2022,30,'王晓峰'),(4,'软工2401班',2,2024,33,'刘洋'),(5,'通信2201班',4,2022,28,'孙梅'),(6,'金融2301班',6,2023,36,'李红梅'),(7,'会计2201班',7,2022,34,'赵国庆'),(8,'机械2401班',8,2024,31,'钱进');
INSERT INTO students VALUES (1,'202220101','张伟','男','2004-03-12',1,'杭州',2022),(2,'202220102','王芳','女','2004-07-25',1,'苏州',2022),(3,'202220201','李娜','女','2003-11-08',3,'南京',2022),(4,'202220202','刘强','男','2004-01-19',3,'徐州',2022),(5,'202230101','陈静','女','2005-02-14',2,'成都',2023),(6,'202230102','杨帆','男','2004-09-30',2,'重庆',2023),(7,'202230201','赵磊','男','2005-05-22',6,'武汉',2023),(8,'202220301','孙悦','女','2004-04-02',5,'长沙',2022),(9,'202240101','周涛','男','2006-06-18',4,'西安',2024),(10,'202240102','吴婷婷','女','2006-08-09',4,'郑州',2024),(11,'202220401','郑凯','男','2004-12-05',7,'南昌',2022),(12,'202230301','冯雪','女','2005-10-21',6,'合肥',2023),(13,'202240201','许阳','男','2006-03-27',8,'沈阳',2024),(14,'202220501','韩梅梅','女','2003-09-15',5,'济南',2022),(15,'202240103','曹志远','男','2006-05-16',4,'石家庄',2024);
INSERT INTO teachers VALUES (1,'高建平','副教授',1,'2010-07-01',12500.0),(2,'陈立群','教授',1,'2005-09-01',15800.0),(3,'王晓峰','讲师',1,'2018-03-01',9200.0),(4,'刘洋','副教授',1,'2014-06-30',11800.0),(5,'孙梅','讲师',2,'2019-09-01',8800.0),(6,'李红梅','教授',4,'2003-08-25',16200.0),(7,'赵国庆','副教授',4,'2012-02-20',12600.0),(8,'钱进','讲师',5,'2020-07-15',8600.0),(9,'周文静','讲师',3,'2021-03-01',7900.0),(10,'吴德海','教授',6,'2001-09-10',15500.0);
INSERT INTO dormitories VALUES (1,'梅园1栋','101',4,2,1200.0),(2,'梅园1栋','102',4,2,1200.0),(3,'竹园2栋','305',6,3,900.0),(4,'竹园2栋','306',6,4,900.0),(5,'兰园3栋','210',4,4,1500.0),(6,'兰园3栋','211',4,0,1500.0);
INSERT INTO courses VALUES (1,'数据结构',4.0,64,1),(2,'操作系统',4.0,64,1),(3,'计算机网络',3.5,56,1),(4,'数据库原理',3.0,48,1),(5,'机器学习',3.0,48,1),(6,'信号与系统',4.0,64,2),(7,'数字电路',3.5,56,2),(8,'高级英语视听说',2.0,32,3),(9,'微观经济学',3.0,48,4),(10,'财务管理',3.0,48,4),(11,'机械制图',3.5,56,5),(12,'高等数学',5.0,80,6);
INSERT INTO offerings VALUES (1,1,1,'2024-2025-1','笃行楼A201',60,55),(2,2,2,'2024-2025-1','笃行楼A202',60,58),(3,3,4,'2024-2025-1','笃行楼B105',55,52),(4,4,3,'2024-2025-2','笃行楼B105',55,49),(5,5,2,'2025-2026-1','笃行楼A301',45,44),(6,6,5,'2024-2025-1','致远楼201',50,47),(7,7,5,'2024-2025-2','致远楼203',50,45),(8,8,9,'2025-2026-1','文渊楼302',40,36),(9,9,6,'2024-2025-2','明理楼110',65,62),(10,10,7,'2025-2026-1','明理楼112',65,60),(11,11,8,'2024-2025-1','求实楼115',45,41),(12,12,10,'2024-2025-1','格致楼101',70,68),(13,3,2,'2025-2026-1','笃行楼A202',60,51),(14,9,7,'2025-2026-1','明理楼110',65,57);
INSERT INTO scores VALUES (1,1,1,88.0),(2,1,3,76.0),(3,2,1,92.5),(4,2,2,85.0),(5,3,3,64.0),(6,3,8,90.0),(7,4,3,58.0),(8,4,2,71.0),(9,5,2,83.5),(10,5,5,77.0),(11,6,2,69.0),(12,6,5,88.0),(13,7,9,81.0),(14,7,14,74.5),(15,8,11,86.0),(16,9,11,82.0),(17,9,12,79.0),(18,10,12,91.0),(19,11,10,68.0),(20,12,9,85.5);
INSERT INTO dorm_assignment VALUES (1,1,1,1,'2022-09-01'),(2,4,1,2,'2022-09-02'),(3,6,2,1,'2023-09-01'),(4,7,2,2,'2023-09-01'),(5,9,5,1,'2024-09-01'),(6,11,5,2,'2022-09-04'),(7,13,5,3,'2024-09-02'),(8,15,5,4,'2024-09-05'),(9,2,3,1,'2022-09-01'),(10,5,3,2,'2023-09-01'),(11,8,3,3,'2022-09-03'),(12,3,4,1,'2022-09-02'),(13,10,4,2,'2024-09-01'),(14,12,4,3,'2023-09-02'),(15,14,4,4,'2022-09-01');
INSERT INTO scholarships VALUES (1,2,8000.0,2023,'一等'),(2,1,5000.0,2023,'二等'),(3,3,3000.0,2024,'三等'),(4,5,8000.0,2024,'一等'),(5,6,5000.0,2024,'二等'),(6,7,5000.0,2025,'二等'),(7,10,8000.0,2025,'一等'),(8,13,3000.0,2025,'三等'),(9,1,3000.0,2026,'三等'),(10,9,8000.0,2026,'一等');
INSERT INTO tuition_fees VALUES (1,1,'2022-2023-1',5000.0,5000.0,'2022-08-28'),(2,1,'2023-2024-1',5000.0,5000.0,'2023-08-30'),(3,2,'2022-2023-1',5000.0,5000.0,'2022-08-30'),(4,3,'2022-2023-1',4800.0,4800.0,'2022-09-01'),(5,5,'2023-2024-1',5200.0,5200.0,'2023-08-29'),(6,5,'2024-2025-1',5200.0,2600.0,'2024-09-05'),(7,7,'2023-2024-1',4600.0,4600.0,'2023-09-02'),(8,9,'2024-2025-1',5400.0,5400.0,'2024-08-31'),(9,10,'2024-2025-1',5400.0,5400.0,'2024-09-01'),(10,13,'2024-2025-1',5000.0,2600.0,'2024-09-10'),(11,4,'2022-2023-1',4800.0,4800.0,'2022-09-02'),(12,12,'2023-2024-1',4600.0,4600.0,'2023-08-31'),(13,5,'2025-2026-1',5200.0,5200.0,'2025-08-28'),(14,9,'2025-2026-2',5400.0,5400.0,'2026-02-27'),(15,15,'2025-2026-1',5000.0,5000.0,'2025-08-30'),(16,13,'2025-2026-1',5000.0,5000.0,'2025-09-01'),(17,10,'2025-2026-1',5400.0,2700.0,'2025-09-03'),(18,7,'2025-2026-1',4600.0,4600.0,'2025-08-29');
