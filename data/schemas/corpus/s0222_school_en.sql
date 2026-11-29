-- SQLSparrow schema s0222 · 领域=教务 · naming=en · comments=no
-- 业务子域：大学生学科竞赛管理（报名组队/赛场安排/获奖/奖金分配）
-- >>> DDL
CREATE TABLE competition (
    competition_id INTEGER PRIMARY KEY,
    comp_name TEXT NOT NULL,
    subject TEXT NOT NULL,
    organizer_level TEXT NOT NULL,
    comp_date TEXT NOT NULL,
    entry_fee REAL NOT NULL
);
CREATE TABLE school (
    school_id INTEGER PRIMARY KEY,
    school_name TEXT NOT NULL,
    city TEXT NOT NULL,
    school_type TEXT NOT NULL,
    enrolled INTEGER NOT NULL
);
CREATE TABLE advisor (
    advisor_id INTEGER PRIMARY KEY,
    school_id INTEGER NOT NULL REFERENCES school(school_id),
    name TEXT NOT NULL,
    title TEXT NOT NULL,
    phone TEXT NOT NULL,
    hire_date TEXT NOT NULL,
    lead_count INTEGER NOT NULL DEFAULT 0
);
CREATE TABLE team (
    team_id INTEGER PRIMARY KEY,
    competition_id INTEGER NOT NULL REFERENCES competition(competition_id),
    school_id INTEGER NOT NULL REFERENCES school(school_id),
    team_name TEXT NOT NULL,
    formed_date TEXT NOT NULL,
    member_count INTEGER NOT NULL,
    team_status TEXT NOT NULL
);
CREATE TABLE team_member (
    member_id INTEGER PRIMARY KEY,
    team_id INTEGER NOT NULL REFERENCES team(team_id),
    student_no TEXT NOT NULL,
    name TEXT NOT NULL,
    grade TEXT NOT NULL,
    major TEXT NOT NULL,
    role TEXT NOT NULL,
    bonus REAL NOT NULL DEFAULT 0
);
CREATE TABLE registration (
    reg_id INTEGER PRIMARY KEY,
    team_id INTEGER NOT NULL REFERENCES team(team_id),
    advisor_id INTEGER NOT NULL REFERENCES advisor(advisor_id),
    submit_date TEXT NOT NULL,
    review_date TEXT,
    fee_paid REAL NOT NULL,
    reg_status TEXT NOT NULL
);
CREATE TABLE venue (
    venue_id INTEGER PRIMARY KEY,
    competition_id INTEGER NOT NULL REFERENCES competition(competition_id),
    city TEXT NOT NULL,
    venue_name TEXT NOT NULL,
    capacity INTEGER NOT NULL,
    round_name TEXT NOT NULL,
    match_date TEXT NOT NULL
);
CREATE TABLE award (
    award_id INTEGER PRIMARY KEY,
    team_id INTEGER NOT NULL REFERENCES team(team_id),
    prize TEXT NOT NULL,
    prize_money REAL NOT NULL,
    award_date TEXT NOT NULL,
    cert_no TEXT NOT NULL
);
-- >>> SEEDS
INSERT INTO competition VALUES (1,'全国大学生数学建模竞赛','数学','国家级','2025-09-05',300.00),(2,'全国大学生物理学术竞赛','物理','国家级','2025-08-19',400.00),(3,'ACM-ICPC 亚洲区域赛','信息学','国际级','2025-11-14',1800.00),(4,'全国大学生化学实验创新设计竞赛','化学','国家级','2022-07-18',260.00),(5,'RoboMaster 机甲大师高校联盟赛','机器人','国家级','2026-05-16',2000.00),(6,'全国大学生生命科学竞赛（省级赛区）','生物','省级','2023-04-12',150.00);
INSERT INTO school VALUES (1,'浙江大学','杭州','公办',65800),(2,'华中科技大学','武汉','公办',61500),(3,'西安电子科技大学','西安','公办',58600),(4,'南方科技大学','深圳','公办',9800),(5,'西交利物浦大学','苏州','中外合办',23000),(6,'吉林外国语大学','长春','民办',13600);
INSERT INTO advisor VALUES (1,1,'陈嘉树','教授','139****2211','2012-03-01',14),(2,1,'李文澜','副教授','137****5532','2015-09-08',9),(3,2,'王砚秋','副教授','135****8806','2016-06-20',7),(4,3,'赵启铭','讲师','150****3348','2019-03-11',6),(5,3,'孙玉衡','教授','186****9157','2013-04-25',15),(6,4,'郑晚晴','讲师','188****4402','2024-11-06',2),(7,5,'冯慕之','副教授','156****7719','2018-05-14',8),(8,6,'褚一鸣','教授','133****2265','2021-07-19',11);
INSERT INTO team VALUES (1,1,1,'求是建模一队','2025-06-10',3,'已参赛'),(2,1,2,'喻家山数模队','2025-06-12',2,'已参赛'),(3,1,3,'西电建模社一队','2025-06-15',2,'已参赛'),(4,3,1,'浙大ACM紫金队','2025-09-01',3,'已参赛'),(5,3,3,'西电ACM一队','2025-09-03',2,'已参赛'),(6,5,1,'求是机器人战队','2026-02-20',2,'备赛'),(7,5,2,'喻家山机器人队','2026-02-22',2,'报名中'),(8,4,1,'求是化学实验组','2022-05-11',2,'已参赛'),(9,6,2,'喻家山生科队','2023-02-16',2,'已参赛');
INSERT INTO team_member VALUES (1,1,'32301001','陆思远','大三','信息与计算科学','队长',3000.00),(2,1,'32301002','章含玉','大二','应用数学','队员',2500.00),(3,1,'32301003','傅嘉树','大三','统计学','队员',2500.00),(4,2,'32302001','宁雨桐','大二','数学与应用数学','队长',2500.00),(5,2,'32302002','廖俊驰','大三','金融工程','队员',2500.00),(6,3,'32303001','祁明轩','大三','信息工程','队长',1500.00),(7,3,'32303002','毛思齐','大二','计算机科学与技术','队员',1500.00),(8,4,'32404001','聂海川','大三','计算机科学与技术','队长',4500.00),(9,4,'32404002','阮清越','大二','软件工程','队员',4000.00),(10,4,'32404003','汤之尧','大三','人工智能','队员',3500.00),(11,5,'32405001','栾星野','大三','网络工程','队长',1000.00),(12,5,'32405002','闵悦然','大二','物联网工程','队员',1000.00),(13,6,'32606001','薄清岚','大三','机械电子工程','队长',0),(14,6,'32606002','屈望舒','大二','自动化','队员',0),(15,7,'32607001','谌羽飞','大三','机械设计制造及其自动化','队长',0),(16,7,'32607002','姜遇安','大二','机器人工程','队员',0),(17,8,'32208001','艾正则','大三','化学工程与工艺','队长',2000.00),(18,8,'32208002','水冰清','大三','材料化学','队员',2000.00),(19,9,'32309001','竺听澜','大二','生物科学','队长',1000.00),(20,9,'32309002','糜芷宁','大二','生物技术','队员',1000.00);
INSERT INTO registration VALUES (1,1,1,'2025-06-20','2025-06-22',300.00,'已通过'),(2,2,3,'2025-06-21','2025-06-23',300.00,'已通过'),(3,3,4,'2025-06-24','2025-06-26',300.00,'已通过'),(4,4,2,'2025-09-05','2025-09-06',1800.00,'已通过'),(5,5,5,'2025-09-07','2025-09-08',1800.00,'已通过'),(6,6,1,'2026-02-25','2026-02-26',2000.00,'已通过'),(7,7,3,'2026-03-01','2026-03-01',2000.00,'待审核'),(8,8,2,'2022-06-10','2022-06-12',260.00,'已通过'),(9,9,3,'2023-03-20','2023-03-22',150.00,'已通过');
INSERT INTO venue VALUES (1,1,'杭州','浙江大学紫金港校区机房',320,'初赛','2025-09-05'),(2,1,'武汉','华中科技大学大学生活动中心',260,'初赛','2025-09-05'),(3,1,'西安','西安电子科技大学南校区实验楼',300,'初赛','2025-09-05'),(4,3,'杭州','浙江大学紫金港校区机房',300,'复赛','2025-10-18'),(5,3,'上海','华东师范大学闵行校区体育馆',1200,'决赛','2025-11-14'),(6,5,'杭州','浙江大学机器人训练基地',450,'初赛','2026-05-16'),(7,5,'武汉','华中科技大学光谷体育馆',900,'决赛','2026-06-20'),(8,2,'杭州','浙江大学玉泉校区教十一楼',180,'决赛','2025-08-19'),(9,4,'杭州','浙江大学化学实验中心',200,'决赛','2022-07-18'),(10,6,'武汉','华中科技大学生命科学楼',150,'初赛','2023-04-12');
INSERT INTO award VALUES (1,1,'一等奖',8000.00,'2025-11-20','CUMCM2025-HZ-1042'),(2,2,'二等奖',5000.00,'2025-11-20','CUMCM2025-WH-2387'),(3,3,'三等奖',3000.00,'2025-11-20','CUMCM2025-XA-3901'),(4,4,'一等奖',12000.00,'2025-12-08','ICPC2025-YE-018'),(5,5,'优胜奖',2000.00,'2025-12-08','ICPC2025-YE-146'),(6,8,'二等奖',4000.00,'2022-09-28','CECID2022-HZ-076'),(7,9,'三等奖',2000.00,'2023-06-15','LSC2023-WH-053');
