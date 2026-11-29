-- SQLSparrow schema s0252 · 领域=教务 · naming=en · comments=no
-- 业务子域：研究生培养管理（导师双选/课程与助教/资格考试/开题中期/答辩奖学金）
-- >>> DDL
CREATE TABLE departments (
    dept_id INTEGER PRIMARY KEY,
    dept_name TEXT NOT NULL,
    college TEXT NOT NULL,
    phone TEXT NOT NULL,
    grad_quota INTEGER NOT NULL
);
CREATE TABLE supervisors (
    supervisor_id INTEGER PRIMARY KEY,
    name TEXT NOT NULL,
    title TEXT NOT NULL,
    dept_id INTEGER NOT NULL REFERENCES departments(dept_id),
    quota INTEGER NOT NULL,
    expertise TEXT NOT NULL,
    hire_date TEXT NOT NULL
);
CREATE TABLE grad_students (
    student_id INTEGER PRIMARY KEY,
    name TEXT NOT NULL,
    gender TEXT NOT NULL,
    degree_type TEXT NOT NULL,
    enroll_year INTEGER NOT NULL,
    dept_id INTEGER NOT NULL REFERENCES departments(dept_id),
    supervisor_id INTEGER NOT NULL REFERENCES supervisors(supervisor_id),
    gpa REAL NOT NULL,
    status TEXT NOT NULL
);
CREATE TABLE selection_rounds (
    round_id INTEGER PRIMARY KEY,
    round_name TEXT NOT NULL,
    dept_id INTEGER NOT NULL REFERENCES departments(dept_id),
    start_date TEXT NOT NULL,
    end_date TEXT NOT NULL,
    planned_quota INTEGER NOT NULL,
    status TEXT NOT NULL
);
CREATE TABLE preferences (
    pref_id INTEGER PRIMARY KEY,
    round_id INTEGER NOT NULL REFERENCES selection_rounds(round_id),
    student_id INTEGER NOT NULL REFERENCES grad_students(student_id),
    supervisor_id INTEGER NOT NULL REFERENCES supervisors(supervisor_id),
    rank_no INTEGER NOT NULL,
    submit_date TEXT NOT NULL,
    result TEXT NOT NULL
);
CREATE TABLE courses (
    course_id INTEGER PRIMARY KEY,
    course_name TEXT NOT NULL,
    credit REAL NOT NULL,
    course_type TEXT NOT NULL,
    dept_id INTEGER NOT NULL REFERENCES departments(dept_id),
    teacher_id INTEGER NOT NULL REFERENCES supervisors(supervisor_id),
    semester TEXT NOT NULL
);
CREATE TABLE enrollments (
    enroll_id INTEGER PRIMARY KEY,
    student_id INTEGER NOT NULL REFERENCES grad_students(student_id),
    course_id INTEGER NOT NULL REFERENCES courses(course_id),
    grade REAL,
    status TEXT NOT NULL
);
CREATE TABLE ta_positions (
    position_id INTEGER PRIMARY KEY,
    course_id INTEGER NOT NULL REFERENCES courses(course_id),
    hours_per_week INTEGER NOT NULL,
    stipend REAL NOT NULL,
    openings INTEGER NOT NULL,
    semester TEXT NOT NULL
);
CREATE TABLE ta_applications (
    ta_app_id INTEGER PRIMARY KEY,
    position_id INTEGER NOT NULL REFERENCES ta_positions(position_id),
    student_id INTEGER NOT NULL REFERENCES grad_students(student_id),
    apply_date TEXT NOT NULL,
    gpa_at_apply REAL NOT NULL,
    status TEXT NOT NULL
);
CREATE TABLE qualifying_exams (
    qual_id INTEGER PRIMARY KEY,
    student_id INTEGER NOT NULL REFERENCES grad_students(student_id),
    exam_date TEXT NOT NULL,
    subject TEXT NOT NULL,
    score REAL,
    result TEXT NOT NULL
);
CREATE TABLE thesis_proposals (
    proposal_id INTEGER PRIMARY KEY,
    student_id INTEGER NOT NULL REFERENCES grad_students(student_id),
    thesis_title TEXT NOT NULL,
    proposal_date TEXT NOT NULL,
    score REAL,
    result TEXT NOT NULL
);
CREATE TABLE mid_reviews (
    review_id INTEGER PRIMARY KEY,
    student_id INTEGER NOT NULL REFERENCES grad_students(student_id),
    review_date TEXT NOT NULL,
    progress_score REAL NOT NULL,
    result TEXT NOT NULL
);
CREATE TABLE thesis_defenses (
    defense_id INTEGER PRIMARY KEY,
    student_id INTEGER NOT NULL REFERENCES grad_students(student_id),
    thesis_title TEXT NOT NULL,
    defense_date TEXT NOT NULL,
    degree TEXT NOT NULL,
    score REAL,
    result TEXT NOT NULL
);
CREATE TABLE defense_committees (
    committee_id INTEGER PRIMARY KEY,
    defense_id INTEGER NOT NULL REFERENCES thesis_defenses(defense_id),
    member_name TEXT NOT NULL,
    member_unit TEXT NOT NULL,
    role TEXT NOT NULL,
    member_score REAL
);
CREATE TABLE scholarships (
    scholar_id INTEGER PRIMARY KEY,
    student_id INTEGER NOT NULL REFERENCES grad_students(student_id),
    award_year INTEGER NOT NULL,
    level TEXT NOT NULL,
    amount REAL NOT NULL,
    status TEXT NOT NULL
);
-- >>> SEEDS
INSERT INTO departments VALUES (1,'计算机科学与技术学院','信息学部','0571-87951111',120), (2,'机械工程学院','工学部','0571-87952222',95), (3,'经济学院','社会科学学部','0571-87953333',88), (4,'外国语学院','人文社科学部','0571-87954444',64), (5,'生命科学学院','理学部','0571-87955555',72), (6,'马克思主义学院','人文社科学部','0571-87956666',40);
INSERT INTO supervisors VALUES (1,'郑树声','教授',1,4,'机器学习与数据挖掘','2008-07-01'), (2,'陆秉文','副教授',1,3,'分布式系统','2012-03-01'), (3,'倪海宁','研究员',1,2,'智能感知与边缘计算','2015-09-01'), (4,'高振宇','教授',2,3,'机器人控制','2010-05-01'), (5,'宋长青','副教授',2,2,'精密加工','2013-11-01'), (6,'沈望舒','教授',3,3,'微观经济理论与应用','2009-08-01'), (7,'甄世昌','副教授',3,2,'计量经济学','2014-06-01'), (8,'韩明玉','教授',4,2,'翻译学与语料库','2011-04-01'), (9,'卓玛','副教授',4,2,'二语习得','2016-12-01'), (10,'庄鹤鸣','研究员',5,3,'分子遗传学','2012-10-01'), (11,'柏清岚','副教授',5,2,'细胞生物学','2015-03-01'), (12,'茅以宁','教授',6,2,'思想政治教育','2010-09-01');
INSERT INTO grad_students VALUES (1,'林晨阳','男','博士',2022,1,1,3.80,'在读'), (2,'苏晚晴','女','学术型硕士',2022,1,2,3.72,'已毕业'), (3,'郑逸飞','男','专业型硕士',2022,2,4,3.61,'已毕业'), (4,'许静怡','女','学术型硕士',2023,1,1,3.65,'在读'), (5,'韩子昂','男','博士',2023,1,1,3.88,'在读'), (6,'宋知遥','女','学术型硕士',2023,3,6,3.58,'已毕业'), (7,'唐诗涵','女','专业型硕士',2023,3,7,3.45,'已毕业'), (8,'程亦凡','男','博士',2023,5,10,3.79,'延期毕业'), (9,'罗曼琳','女','学术型硕士',2024,3,6,3.55,'已毕业'), (10,'贾云帆','男','专业型硕士',2024,3,7,3.38,'在读'), (11,'魏子墨','男','学术型硕士',2024,1,2,3.50,'在读'), (12,'钟灵毓','女','学术型硕士',2024,4,8,3.66,'在读'), (13,'邵星野','男','专业型硕士',2025,1,3,3.42,'在读'), (14,'尹初夏','女','学术型硕士',2025,5,10,3.61,'在读'), (15,'任逍遥','男','专业型硕士',2025,3,6,3.30,'在读'), (16,'沈书言','女','学术型硕士',2026,4,9,3.70,'在读'), (17,'顾清晏','男','学术型硕士',2026,3,6,3.48,'在读'), (18,'聂雨桐','女','专业型硕士',2026,3,7,3.52,'在读');
INSERT INTO selection_rounds VALUES (1,'2023级硕士研究生师生双选（计算机学院）',1,'2023-09-01','2023-09-20',26,'已结束'), (2,'2024级硕士研究生师生双选（经济学院）',3,'2024-09-01','2024-09-18',30,'已结束'), (3,'2025级研究生师生双选（计算机学院）',1,'2025-09-02','2025-09-22',28,'已结束'), (4,'2026级研究生师生双选（经济学院）',3,'2026-09-03','2026-09-25',32,'进行中'), (5,'2026级博士研究生师生双选（生命科学学院）',5,'2026-09-10','2026-09-30',18,'进行中'), (6,'2027级硕士研究生师生双选（机械工程学院）',2,'2027-09-01','2027-09-20',22,'未开始');
INSERT INTO preferences VALUES (1,1,4,1,1,'2023-09-02','中选'), (2,1,4,2,2,'2023-09-02','未中'), (3,1,5,1,1,'2023-09-03','中选'), (4,2,9,6,1,'2024-09-03','中选'), (5,2,9,7,2,'2024-09-03','未中'), (6,2,10,7,1,'2024-09-04','中选'), (7,3,13,3,1,'2025-09-03','中选'), (8,3,13,1,2,'2025-09-03','未中'), (9,4,17,6,1,'2026-09-05','待处理'), (10,4,17,7,2,'2026-09-05','待处理'), (11,4,18,7,1,'2026-09-06','待处理');
INSERT INTO courses VALUES (1,'高级机器学习',3.0,'专业必修',1,1,'2024-2025-2'), (2,'高级操作系统',3.0,'专业必修',1,2,'2023-2024-1'), (3,'计算理论导论',2.5,'专业选修',1,3,'2024-2025-1'), (4,'机器人控制前沿',2.0,'专业选修',2,4,'2025-2026-1'), (5,'中级微观经济学',3.0,'专业必修',3,6,'2024-2025-1'), (6,'应用计量经济学',3.0,'专业选修',3,7,'2025-2026-1'), (7,'学术英语写作',2.0,'公共必修',4,8,'2024-2025-2'), (8,'翻译理论与实践',2.5,'专业必修',4,9,'2025-2026-1'), (9,'分子生物学进展',2.5,'专业选修',5,10,'2024-2025-1'), (10,'学术规范与论文写作',1.5,'公共必修',6,12,'2025-2026-1');
INSERT INTO enrollments VALUES (1,4,2,88.0,'通过'), (2,4,3,91.0,'通过'), (3,4,1,86.0,'通过'), (4,5,2,93.0,'通过'), (5,5,3,89.0,'通过'), (6,5,7,84.0,'通过'), (7,9,5,90.0,'通过'), (8,9,6,87.0,'通过'), (9,10,5,NULL,'在修'), (10,10,6,58.0,'重修'), (11,10,6,74.0,'通过'), (12,11,1,82.0,'通过'), (13,11,3,79.0,'通过'), (14,12,7,92.0,'通过'), (15,12,8,NULL,'在修'), (16,13,4,NULL,'在修'), (17,13,10,NULL,'在修'), (18,14,9,85.0,'通过'), (19,16,7,88.0,'免修'), (20,15,6,NULL,'在修');
INSERT INTO ta_positions VALUES (1,2,8,800.00,2,'2023-2024-1'), (2,5,6,600.00,1,'2024-2025-1'), (3,7,10,1200.00,2,'2024-2025-2'), (4,6,8,900.00,1,'2025-2026-1'), (5,10,6,700.00,1,'2025-2026-1'), (6,9,8,800.00,1,'2024-2025-1');
INSERT INTO ta_applications VALUES (1,2,4,'2023-08-28',3.65,'已录用'), (2,2,11,'2023-08-29',3.50,'未录用'), (3,3,12,'2024-08-26',3.66,'已录用'), (4,4,15,'2025-08-25',3.30,'待审核'), (5,4,10,'2025-08-26',3.38,'未录用'), (6,5,9,'2024-08-27',3.55,'已录用'), (7,6,14,'2025-08-28',3.61,'已退出'), (8,3,5,'2024-08-30',3.88,'未录用');
INSERT INTO qualifying_exams VALUES (1,1,'专业基础','2023-03-18',86.0,'通过'), (2,1,'综合能力','2023-09-16',81.0,'通过'), (3,5,'专业基础','2024-03-15',52.0,'不通过'), (4,5,'专业基础','2024-09-14',74.0,'通过'), (5,8,'专业基础','2024-06-20',83.0,'通过'), (6,8,'综合能力','2024-12-14',55.0,'不通过'), (7,8,'综合能力','2025-06-13',71.0,'通过'), (8,13,'专业基础','2026-03-20',NULL,'缓考'), (9,1,'英语','2023-03-18',89.0,'通过');
INSERT INTO thesis_proposals VALUES (1,2,'面向日志异常检测的图神经网络方法研究','2023-03-10',88.0,'通过'), (2,3,'大型风电主轴轴承寿命预测模型','2023-04-12',82.0,'通过'), (3,4,'低资源场景下的增量学习鲁棒性研究','2024-11-08',85.0,'通过'), (4,5,'图结构数据的对比式预训练','2024-12-06',76.0,'修改后通过'), (5,6,'数字平台生态中的互补者创新激励','2024-10-15',89.0,'通过'), (6,7,'跨境电商品牌出海的定价策略','2024-11-20',60.0,'不通过'), (7,7,'跨境电商品牌出海的定价策略（修订）','2025-03-14',80.0,'通过'), (8,9,'环境规制与企业绿色创新','2025-11-12',84.0,'通过'), (9,12,'外交话语的翻译规范变迁','2025-12-10',87.0,'通过');
INSERT INTO mid_reviews VALUES (1,4,'2025-03-12',92.0,'优秀'), (2,5,'2025-03-14',85.0,'良好'), (3,6,'2025-04-10',78.0,'合格'), (4,9,'2025-12-16',84.0,'良好'), (5,10,'2025-12-17',75.0,'合格'), (6,11,'2025-12-18',90.0,'优秀'), (7,8,'2025-05-20',58.0,'不合格'), (8,13,'2026-03-16',83.0,'良好');
INSERT INTO thesis_defenses VALUES (1,2,'面向日志异常检测的图神经网络方法研究','2025-06-08','学术型硕士',87.0,'通过'), (2,3,'大型风电主轴轴承寿命预测模型','2025-06-10','专业型硕士',92.0,'优秀'), (3,7,'跨境电商品牌出海的定价策略','2026-06-05','专业型硕士',83.0,'通过'), (4,6,'数字平台生态中的互补者创新激励','2026-06-06','学术型硕士',90.0,'优秀'), (5,9,'环境规制与企业绿色创新','2026-06-08','学术型硕士',81.0,'通过'), (6,10,'跨境直播电商供应链协同优化','2026-06-09','专业型硕士',62.0,'暂缓通过');
INSERT INTO defense_committees VALUES (1,1,'郑树声','计算机科学与技术学院','主席',88.0), (2,1,'陆秉文','计算机科学与技术学院','委员',86.0), (3,1,'章含玉','软件工程学院','委员',87.0), (4,2,'高振宇','机械工程学院','主席',93.0), (5,2,'宋长青','机械工程学院','委员',91.0), (6,2,'凌志远','信息技术研究院','委员',92.0), (7,3,'甄世昌','经济学院','主席',83.0), (8,3,'沈望舒','经济学院','委员',82.0), (9,3,'钱蕴秋','商学院','委员',84.0), (10,4,'沈望舒','经济学院','主席',91.0), (11,4,'甄世昌','经济学院','委员',89.0), (12,4,'闻人静','数字经济研究院','委员',90.0), (13,5,'甄世昌','经济学院','主席',80.0), (14,5,'沈望舒','经济学院','委员',82.0), (15,5,'浦文澜','公共管理学院','委员',81.0), (16,6,'甄世昌','经济学院','主席',61.0), (17,6,'沈望舒','经济学院','委员',63.0), (18,6,'浦文澜','公共管理学院','委员',62.0);
INSERT INTO scholarships VALUES (1,2,2023,'一等学业奖学金',12000.00,'已发放'), (2,4,2024,'一等学业奖学金',12000.00,'已发放'), (3,5,2025,'国家奖学金',20000.00,'已发放'), (4,6,2025,'一等学业奖学金',12000.00,'已发放'), (5,9,2024,'二等学业奖学金',8000.00,'已发放'), (6,12,2025,'二等学业奖学金',8000.00,'已发放'), (7,13,2026,'二等学业奖学金',8000.00,'公示中'), (8,16,2026,'三等学业奖学金',5000.00,'公示中'), (9,15,2025,'三等学业奖学金',5000.00,'已发放'), (10,6,2024,'一等学业奖学金',12000.00,'已取消');
