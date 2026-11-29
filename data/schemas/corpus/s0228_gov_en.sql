-- SQLSparrow schema s0228 · 领域=政务 · naming=en · comments=no
-- 业务子域：未成年人保护联动处置（线索报告/风险评估/多部门处置/安置回访/补贴）
-- >>> DDL
CREATE TABLE minor (
    minor_id INTEGER PRIMARY KEY,
    name TEXT NOT NULL,
    gender TEXT NOT NULL,
    birth_date TEXT NOT NULL,
    district TEXT NOT NULL,
    school_stage TEXT NOT NULL,
    risk_level INTEGER NOT NULL DEFAULT 1
);
CREATE TABLE guardian (
    guardian_id INTEGER PRIMARY KEY,
    minor_id INTEGER NOT NULL REFERENCES minor(minor_id),
    name TEXT NOT NULL,
    relation TEXT NOT NULL,
    employment TEXT NOT NULL,
    custody_type TEXT NOT NULL,
    family_income REAL NOT NULL DEFAULT 0
);
CREATE TABLE school (
    school_id INTEGER PRIMARY KEY,
    school_name TEXT NOT NULL,
    district TEXT NOT NULL,
    school_type TEXT NOT NULL,
    student_count INTEGER NOT NULL
);
CREATE TABLE grid_worker (
    worker_id INTEGER PRIMARY KEY,
    name TEXT NOT NULL,
    district TEXT NOT NULL,
    community TEXT NOT NULL,
    phone TEXT NOT NULL,
    annual_visits INTEGER NOT NULL DEFAULT 0
);
CREATE TABLE report_record (
    report_id INTEGER PRIMARY KEY,
    reporter_type TEXT NOT NULL,
    minor_id INTEGER NOT NULL REFERENCES minor(minor_id),
    report_date TEXT NOT NULL,
    report_channel TEXT NOT NULL,
    content_category TEXT NOT NULL,
    urgency TEXT NOT NULL,
    deadline_days INTEGER NOT NULL,
    status TEXT NOT NULL
);
CREATE TABLE risk_assessment (
    assess_id INTEGER PRIMARY KEY,
    minor_id INTEGER NOT NULL REFERENCES minor(minor_id),
    worker_id INTEGER NOT NULL REFERENCES grid_worker(worker_id),
    assess_date TEXT NOT NULL,
    assess_type TEXT NOT NULL,
    score INTEGER NOT NULL,
    conclusion TEXT NOT NULL,
    advice TEXT NOT NULL
);
CREATE TABLE joint_action (
    action_id INTEGER PRIMARY KEY,
    report_id INTEGER NOT NULL REFERENCES report_record(report_id),
    lead_dept TEXT NOT NULL,
    action_date TEXT NOT NULL,
    measure TEXT NOT NULL,
    budget REAL NOT NULL DEFAULT 0,
    result TEXT NOT NULL
);
CREATE TABLE shelter (
    shelter_id INTEGER PRIMARY KEY,
    minor_id INTEGER NOT NULL REFERENCES minor(minor_id),
    start_date TEXT NOT NULL,
    end_date TEXT,
    place TEXT NOT NULL,
    daily_cost REAL NOT NULL,
    leave_reason TEXT NOT NULL
);
CREATE TABLE counseling (
    counsel_id INTEGER PRIMARY KEY,
    minor_id INTEGER NOT NULL REFERENCES minor(minor_id),
    counselor TEXT NOT NULL,
    counsel_date TEXT NOT NULL,
    sessions INTEGER NOT NULL,
    counsel_type TEXT NOT NULL,
    score_before INTEGER NOT NULL,
    score_after INTEGER NOT NULL,
    improvement TEXT NOT NULL
);
CREATE TABLE family_edu (
    edu_id INTEGER PRIMARY KEY,
    guardian_id INTEGER NOT NULL REFERENCES guardian(guardian_id),
    instructor TEXT NOT NULL,
    edu_date TEXT NOT NULL,
    hours REAL NOT NULL,
    topic TEXT NOT NULL,
    exam_result TEXT NOT NULL
);
CREATE TABLE revisit (
    revisit_id INTEGER PRIMARY KEY,
    minor_id INTEGER NOT NULL REFERENCES minor(minor_id),
    worker_id INTEGER NOT NULL REFERENCES grid_worker(worker_id),
    revisit_date TEXT NOT NULL,
    channel TEXT NOT NULL,
    duration_hours REAL NOT NULL,
    situation TEXT NOT NULL,
    next_date TEXT NOT NULL
);
CREATE TABLE subsidy (
    subsidy_id INTEGER PRIMARY KEY,
    minor_id INTEGER NOT NULL REFERENCES minor(minor_id),
    subsidy_type TEXT NOT NULL,
    monthly_amount REAL NOT NULL,
    start_month TEXT NOT NULL,
    end_month TEXT NOT NULL,
    granted_months INTEGER NOT NULL,
    pay_status TEXT NOT NULL
);
-- >>> SEEDS
INSERT INTO minor VALUES (1,'王小雨','女','2014-03-12','江汉区','初中',2),(2,'李子航','男','2012-07-25','武昌区','初中',3),(3,'张思彤','女','2016-11-08','洪山区','小学',1),(4,'刘沐辰','男','2013-05-19','江岸区','初中',4),(5,'陈梓萱','女','2015-09-30','汉阳区','小学',2),(6,'杨承宇','男','2011-01-16','青山区','高中',1),(7,'赵语汐','女','2017-04-22','东西湖区','小学',3),(8,'黄一鸣','男','2015-12-05','江夏区','小学',2),(9,'周芷若','女','2013-08-14','汉南区','初中',1),(10,'吴俊杰','男','2010-10-27','蔡甸区','辍学',4);
INSERT INTO guardian VALUES (1,1,'王建国','父亲','务农','共同监护',3200.00),(2,2,'李梅','母亲','务工','单方监护',4100.00),(3,3,'张卫东','父亲','个体','共同监护',5600.00),(4,4,'刘芳','母亲','失业','单方监护',1800.00),(5,5,'陈志强','父亲','公职','共同监护',8200.00),(6,6,'杨秀兰','祖母','务农','委托照护',2600.00),(7,7,'赵鹏','父亲','务工','共同监护',4700.00),(8,8,'黄丽','母亲','个体','单方监护',5100.00),(9,9,'周海涛','父亲','务农','共同监护',3000.00),(10,10,'吴天成','兄','务工','委托照护',3900.00);
INSERT INTO school VALUES (1,'武汉市第一初级中学','江汉区','公办',1860),(2,'洪山区第二小学','洪山区','公办',1240),(3,'武昌实验寄宿学校','武昌区','民办',980),(4,'江夏区明熙小学','江夏区','公办',860),(5,'武汉市特殊教育学校','江岸区','特殊教育',420);
INSERT INTO grid_worker VALUES (1,'徐海燕','江汉区','民意街道天仁社区','139****4102',58),(2,'万志强','武昌区','中南路街道洪山社区','158****7781',72),(3,'胡晓芸','洪山区','珞南街道丽岛社区','137****2264',65),(4,'罗永康','江岸区','四唯街道麟趾社区','186****5519',49),(5,'雷雨薇','东西湖区','常青花园第三社区','150****9033',61),(6,'田文博','江夏区','纸坊街道龙井社区','133****8846',37);
INSERT INTO report_record VALUES (1,'学校',1,'2025-03-10','12345热线','监护缺失','紧急',7,'已办结'),(2,'社区',2,'2025-06-18','基层上报','心理危机','紧急',5,'办理中'),(3,'邻居',4,'2024-11-22','12345热线','疑似家暴','特急',3,'已办结'),(4,'学校',7,'2025-09-02','基层上报','校园欺凌','紧急',7,'已办结'),(5,'网络平台',10,'2023-05-16','网络巡查','流浪失管','常规',15,'已办结'),(6,'医院',8,'2026-01-13','部门移交','意外伤害','特急',3,'办理中'),(7,'社区',5,'2024-04-25','基层上报','监护缺失','常规',15,'已办结'),(8,'学校',9,'2026-03-30','12345热线','校园欺凌','紧急',7,'待受理'),(9,'部门移交',6,'2022-12-08','部门移交','监护缺失','常规',15,'已办结'),(10,'邻居',3,'2026-05-04','基层上报','心理危机','紧急',5,'办理中'),(11,'学校',10,'2022-06-15','基层上报','辍学失学','常规',15,'已办结'),(12,'医院',2,'2023-09-18','部门移交','意外伤害','紧急',7,'已办结');
INSERT INTO risk_assessment VALUES (1,1,1,'2025-03-14','入户评估',62,'中风险','母亲外出务工，父亲居家，建议每周走访'),(2,2,2,'2025-06-20','入户评估',78,'高风险','心理危机转介心理辅导'),(3,4,4,'2024-11-25','专项评估',88,'危急','启动临时安置并司法介入'),(4,7,5,'2025-09-05','入户评估',55,'中风险','协调学校心理老师介入'),(5,10,6,'2023-05-20','入户评估',82,'高风险','劝返复学并申请生活补贴'),(6,8,2,'2026-01-15','复评',40,'低风险','伤愈良好，结束重点关注'),(7,3,3,'2026-05-06','复评',48,'中风险','亲子关系紧张，安排家庭指导'),(8,9,1,'2026-03-31','复评',25,'低风险','维持常态关注');
INSERT INTO joint_action VALUES (1,1,'民政局','2025-03-16','临时安置',8600.00,'已处置'),(2,2,'检察院','2025-06-25','心理干预',4200.00,'持续跟踪'),(3,3,'公安局','2024-11-28','训诫教育',0.00,'移交司法'),(4,4,'教育局','2025-09-10','转学安置',12000.00,'已处置'),(5,5,'民政局','2023-05-22','劝返复学',6800.00,'已处置'),(6,6,'卫健委','2026-01-16','医疗救助',15600.00,'持续跟踪'),(7,10,'妇联','2026-05-08','心理干预',3000.00,'部分处置'),(8,11,'教育局','2022-06-20','劝返复学',5200.00,'已处置');
INSERT INTO shelter VALUES (1,4,'2024-11-29','2025-02-20','市未成年人保护中心',180.00,'监护人接回'),(2,10,'2023-05-25','2023-08-30','市未成年人保护中心',160.00,'返校寄宿'),(3,1,'2025-03-18','2025-04-02','市未成年人保护中心',180.00,'评估期满'),(4,7,'2025-09-12','2025-10-20','指定受托监护人住所',90.00,'监护人接回'),(5,2,'2025-07-01','2025-07-30','市未成年人保护中心',180.00,'转福利院'),(6,10,'2022-09-05','2022-11-15','市福利院',140.00,'监护人接回');
INSERT INTO counseling VALUES (1,2,'心理咨询师-沈静','2025-07-05',8,'个体辅导',31,58,'明显改善'),(2,4,'心理咨询师-沈静','2024-12-10',12,'个体辅导',24,46,'轻微改善'),(3,7,'心理老师-潘悦','2025-09-20',6,'团体辅导',45,66,'明显改善'),(4,3,'家庭指导师-袁方','2026-05-10',4,'家庭辅导',52,60,'轻微改善'),(5,10,'心理咨询师-沈静','2023-06-02',10,'个体辅导',28,44,'轻微改善'),(6,1,'心理老师-潘悦','2025-04-08',5,'团体辅导',58,72,'明显改善'),(7,2,'家庭指导师-袁方','2025-11-15',3,'家庭辅导',58,55,'反复'),(8,6,'心理老师-潘悦','2022-12-20',4,'团体辅导',50,68,'明显改善');
INSERT INTO family_edu VALUES (1,2,'袁方','2025-08-12',3.0,'亲子沟通','合格'),(2,4,'袁方','2024-12-18',4.5,'监护职责','合格'),(3,1,'潘悦','2025-04-20',2.5,'青春期沟通','不合格'),(4,7,'潘悦','2025-10-11',2.0,'防溺水安全','合格'),(5,10,'袁方','2023-06-10',3.5,'监护职责','缺考'),(6,2,'袁方','2025-12-06',3.0,'网瘾干预','合格');
INSERT INTO revisit VALUES (1,1,1,'2025-05-10','入户',1.5,'良好','2025-08-10'),(2,4,4,'2025-03-15','入户',1.0,'一般','2025-06-15'),(3,10,6,'2023-09-12','电话',0.3,'良好','2023-12-12'),(4,7,5,'2025-11-08','视频',0.5,'良好','2026-02-08'),(5,2,2,'2025-10-22','入户',1.2,'一般','2026-01-22'),(6,8,2,'2026-02-14','电话',0.3,'良好','2026-05-14'),(7,6,1,'2023-01-10','入户',0.8,'良好','2023-04-10'),(8,5,3,'2026-06-01','入户',0.6,'恶化','2026-07-01');
INSERT INTO subsidy VALUES (1,10,'基本生活补贴',1350.00,'2022-07','2024-06',24,'已停发'),(2,4,'基本生活补贴',1350.00,'2024-12','2026-12',25,'在发'),(3,8,'医疗救助',400.00,'2026-02','2026-06',5,'在发'),(4,5,'基本生活补贴',1100.00,'2024-05','2026-12',32,'在发'),(5,10,'教育资助',300.00,'2023-09','2024-06',10,'已停发'),(6,7,'基本生活补贴',1200.00,'2025-10','2026-12',15,'在发'),(7,3,'医疗救助',250.00,'2026-05','2026-08',4,'补发中'),(8,2,'基本生活补贴',1350.00,'2025-08','2026-12',17,'在发');
