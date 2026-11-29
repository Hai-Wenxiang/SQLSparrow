-- SQLSparrow schema s0422 · 领域=教务 · naming=en · comments=no
-- >>> DDL
CREATE TABLE competitions (
    comp_id INTEGER PRIMARY KEY,
    comp_name TEXT NOT NULL,
    level TEXT NOT NULL,
    category TEXT NOT NULL,
    host_org TEXT NOT NULL,
    reg_fee REAL NOT NULL,
    comp_date TEXT NOT NULL
);
CREATE TABLE advisors (
    advisor_id INTEGER PRIMARY KEY,
    name TEXT NOT NULL,
    title TEXT NOT NULL,
    dept TEXT NOT NULL,
    max_teams INTEGER NOT NULL
);
CREATE TABLE teams (
    team_id INTEGER PRIMARY KEY,
    team_name TEXT NOT NULL,
    comp_id INTEGER NOT NULL REFERENCES competitions(comp_id),
    advisor_id INTEGER NOT NULL REFERENCES advisors(advisor_id),
    college TEXT NOT NULL,
    member_count INTEGER NOT NULL,
    status TEXT NOT NULL
);
CREATE TABLE team_members (
    member_id INTEGER PRIMARY KEY,
    team_id INTEGER NOT NULL REFERENCES teams(team_id),
    student_no TEXT NOT NULL,
    student_name TEXT NOT NULL,
    major TEXT NOT NULL,
    grade_year INTEGER NOT NULL,
    role TEXT NOT NULL
);
CREATE TABLE registrations (
    reg_id INTEGER PRIMARY KEY,
    team_id INTEGER NOT NULL REFERENCES teams(team_id),
    submit_date TEXT NOT NULL,
    fee_paid REAL NOT NULL,
    payment_status TEXT NOT NULL
);
CREATE TABLE awards (
    award_id INTEGER PRIMARY KEY,
    team_id INTEGER NOT NULL REFERENCES teams(team_id),
    award_level TEXT NOT NULL,
    prize_money REAL NOT NULL,
    award_date TEXT NOT NULL
);
CREATE TABLE trainings (
    training_id INTEGER PRIMARY KEY,
    comp_id INTEGER NOT NULL REFERENCES competitions(comp_id),
    advisor_id INTEGER NOT NULL REFERENCES advisors(advisor_id),
    train_date TEXT NOT NULL,
    location TEXT NOT NULL,
    duration_hours REAL NOT NULL,
    topic TEXT NOT NULL
);
-- >>> SEEDS
INSERT INTO competitions VALUES (1,'全国大学生数学建模竞赛','国家级','数学建模','中国工业与应用数学学会',300.00,'2022-09-15'),(2,'蓝桥杯程序设计大赛','省级','程序设计','工业和信息化部人才交流中心',200.00,'2023-04-08'),(3,'全国大学生机器人大赛','国家级','机器人','中国自动化学会',500.00,'2023-10-21'),(4,'互联网+大学生创新创业大赛','国家级','创新创业','教育部高等教育司',0.00,'2024-06-15'),(5,'省大学生程序设计竞赛','省级','程序设计','省计算机学会',150.00,'2025-05-17'),(6,'校程序设计新生赛','校级','程序设计','计算机学院',30.00,'2026-03-28');
INSERT INTO advisors VALUES (1,'张伟明','教授','计算机学院',3),(2,'李慧','副教授','数学学院',2),(3,'王建军','副教授','自动化学院',2),(4,'赵婷','讲师','软件学院',4),(5,'陈国栋','教授','机器人学院',2),(6,'刘畅','讲师','计算机学院',3),(7,'孙玉洁','副教授','数学学院',2),(8,'周凯','讲师','创新创业学院',3);
INSERT INTO teams VALUES (1,'数模先锋队',1,2,'信息学院',3,'已获奖'),(2,'极限算力队',1,1,'计算机学院',2,'已获奖'),(3,'蓝桥冲刺A组',2,4,'软件学院',2,'已获奖'),(4,'蓝桥冲刺B组',2,6,'计算机学院',2,'已淘汰'),(5,'机器人战队',3,5,'自动化学院',3,'已获奖'),(6,'智能视觉小队',3,1,'计算机学院',2,'已淘汰'),(7,'创客空间队',4,8,'管理学院',2,'已获奖'),(8,'星火创业组',4,8,'经济学院',2,'已入围'),(9,'算法远征队',5,4,'软件学院',2,'已获奖'),(10,'新生一队',6,6,'计算机学院',0,'报名中'),(11,'新生二队',6,1,'计算机学院',0,'报名中'),(12,'数模挑战队',1,7,'信息学院',0,'已退出');
INSERT INTO team_members VALUES (1,1,'2022301101','陈昊','软件工程',2022,'队长'),(2,1,'2022301102','苏婉清','数据科学',2022,'队员'),(3,1,'2021301103','高翔','计算机科学',2021,'队员'),(4,2,'2021302101','罗俊熙','计算机科学',2021,'队长'),(5,2,'2021302102','何雨欣','计算机科学',2021,'队员'),(6,3,'2023303101','黄子轩','软件工程',2023,'队长'),(7,3,'2023303102','林芷若','软件工程',2023,'队员'),(8,4,'2023304101','郑凯文','计算机科学',2023,'队长'),(9,4,'2023304102','沈梦琪','计算机科学',2023,'队员'),(10,5,'2022305101','谢东','自动化',2022,'队长'),(11,5,'2022305102','唐诗雅','自动化',2022,'队员'),(12,5,'2021305103','韩磊','机械电子',2021,'队员'),(13,6,'2022306101','冯雅婷','人工智能',2022,'队长'),(14,6,'2022306102','曹俊杰','计算机科学',2022,'队员'),(15,7,'2023307101','邓紫琪','工商管理',2023,'队长'),(16,7,'2022307102','任思远','市场营销',2022,'队员'),(17,8,'2024308101','曾子航','金融学',2024,'队长'),(18,8,'2024308102','吕佳琪','电子商务',2024,'队员'),(19,9,'2023309101','宋亚轩','软件工程',2023,'队长'),(20,9,'2022309102','顾晓萌','信息安全',2022,'队员');
INSERT INTO registrations VALUES (1,1,'2022-08-20',300.00,'已缴费'),(2,2,'2022-08-21',300.00,'已缴费'),(3,12,'2022-08-22',300.00,'已退款'),(4,3,'2023-02-25',200.00,'已缴费'),(5,4,'2023-02-26',200.00,'已缴费'),(6,5,'2023-09-10',500.00,'已缴费'),(7,6,'2023-09-11',500.00,'已缴费'),(8,7,'2024-04-02',0.00,'已缴费'),(9,8,'2024-04-03',0.00,'已缴费'),(10,9,'2025-03-15',150.00,'已缴费'),(11,10,'2026-02-10',30.00,'待缴费'),(12,11,'2026-02-11',30.00,'待缴费');
INSERT INTO awards VALUES (1,1,'国家二等奖',2000.00,'2022-11-20'),(2,2,'省一等奖',1500.00,'2022-11-20'),(3,3,'省二等奖',1000.00,'2023-06-10'),(4,5,'国家三等奖',2000.00,'2023-12-15'),(5,7,'国家金奖',10000.00,'2024-10-26'),(6,9,'省一等奖',1500.00,'2025-06-21');
INSERT INTO trainings VALUES (1,1,2,'2022-07-12','实验楼A304',3.0,'建模方法与工具链'),(2,1,2,'2022-07-19','实验楼A304',3.0,'论文写作与排版'),(3,2,4,'2023-03-01','软件楼机房2',2.5,'算法真题精讲'),(4,2,4,'2023-03-15','软件楼机房2',2.5,'动态规划专题'),(5,3,5,'2023-09-05','机器人实验室',4.0,'视觉导航联调'),(6,3,1,'2023-09-12','机器人实验室',3.5,'SLAM基础'),(7,4,8,'2024-05-06','创业孵化路演厅',3.0,'商业计划书打磨'),(8,5,4,'2025-04-10','软件楼机房3',3.0,'图论与搜索策略'),(9,6,6,'2026-03-05','计算机学院机房',2.0,'新生赛入门培训'),(10,6,6,'2026-03-12','计算机学院机房',2.0,'STL与调试技巧');
