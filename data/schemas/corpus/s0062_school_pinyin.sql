-- SQLSparrow schema s0062 · 领域=教务 · naming=pinyin · comments=no
-- >>> DDL
CREATE TABLE xy (
    xy_id INTEGER PRIMARY KEY,
    xym TEXT NOT NULL,
    xzr TEXT NOT NULL,
    szs INTEGER NOT NULL
);
CREATE TABLE bj (
    bj_id INTEGER PRIMARY KEY,
    bjm TEXT NOT NULL,
    xy_id INTEGER NOT NULL REFERENCES xy(xy_id),
    bzr TEXT NOT NULL,
    rs INTEGER NOT NULL
);
CREATE TABLE xs (
    xs_id INTEGER PRIMARY KEY,
    xsm TEXT NOT NULL,
    xb TEXT NOT NULL,
    csrq TEXT NOT NULL,
    rxnf INTEGER NOT NULL,
    bj_id INTEGER NOT NULL REFERENCES bj(bj_id)
);
CREATE TABLE js (
    js_id INTEGER PRIMARY KEY,
    jsm TEXT NOT NULL,
    zc TEXT NOT NULL,
    gznx INTEGER NOT NULL,
    xy_id INTEGER NOT NULL REFERENCES xy(xy_id)
);
CREATE TABLE kc (
    kc_id INTEGER PRIMARY KEY,
    kcm TEXT NOT NULL,
    xf REAL NOT NULL,
    js_id INTEGER NOT NULL REFERENCES js(js_id)
);
CREATE TABLE xk (
    xk_id INTEGER PRIMARY KEY,
    xs_id INTEGER NOT NULL REFERENCES xs(xs_id),
    kc_id INTEGER NOT NULL REFERENCES kc(kc_id),
    xq TEXT NOT NULL,
    cj INTEGER NOT NULL
);
CREATE TABLE kcsj (
    kcsj_id INTEGER PRIMARY KEY,
    kc_id INTEGER NOT NULL REFERENCES kc(kc_id),
    js_id INTEGER NOT NULL REFERENCES js(js_id),
    xqj TEXT NOT NULL,
    jc TEXT NOT NULL,
    jxl TEXT NOT NULL,
    jsh TEXT NOT NULL,
    xrl INTEGER NOT NULL
);
CREATE TABLE jxj (
    jxj_id INTEGER PRIMARY KEY,
    xs_id INTEGER NOT NULL REFERENCES xs(xs_id),
    jxjm TEXT NOT NULL,
    je REAL NOT NULL,
    frq TEXT NOT NULL
);
-- >>> SEEDS
INSERT INTO xy VALUES
(1,'计算机学院','张伟明',1850),
(2,'电子工程学院','李国强',1420),
(3,'经济管理学院','王淑芬',1610),
(4,'外国语学院','陈丽华',980),
(5,'数学学院','刘建国',760);
INSERT INTO bj VALUES
(1,'计算机2201班',1,'张伟明',32),
(2,'计算机2301班',1,'周晓东',35),
(3,'电子2202班',2,'李国强',30),
(4,'会计2201班',3,'王淑芬',28),
(5,'英语2201班',4,'陈丽华',26),
(6,'数学2201班',5,'刘建国',29),
(7,'电子2301班',2,'赵铁柱',33),
(8,'会计2301班',3,'钱美玲',27);
INSERT INTO xs VALUES
(1,'陈浩','男','2004-03-12',2022,1),
(2,'林雨欣','女','2004-07-25',2022,1),
(3,'黄志强','男','2003-11-08',2022,1),
(4,'吴佳琪','女','2004-01-30',2023,2),
(5,'徐子轩','男','2004-09-18',2023,2),
(6,'郑晓彤','女','2003-12-22',2022,3),
(7,'何俊杰','男','2004-05-06',2022,3),
(8,'罗思雨','女','2004-11-11',2022,4),
(9,'高子墨','男','2003-10-15',2022,4),
(10,'马诗涵','女','2004-08-03',2022,5),
(11,'唐嘉铭','男','2004-02-27',2022,6),
(12,'韩雪莹','女','2004-04-19',2022,5);
INSERT INTO js VALUES
(1,'孙建国','教授',28,1),
(2,'杨红梅','副教授',19,1),
(3,'朱光辉','讲师',11,2),
(4,'胡晓燕','副教授',16,3),
(5,'郭永强','教授',25,5),
(6,'邓丽娟','讲师',8,4),
(7,'曹志远','副教授',15,1),
(8,'彭春花','讲师',6,5);
INSERT INTO kc VALUES
(1,'数据结构',4.0,2),
(2,'操作系统',4.5,1),
(3,'数据库原理',3.5,7),
(4,'高等数学',5.0,5),
(5,'微观经济学',3.0,4),
(6,'英语听说',2.5,6),
(7,'电路分析',4.0,3),
(8,'机器学习导论',3.0,2);
INSERT INTO xk VALUES
(1,1,1,'2023-2024-1',88),
(2,1,2,'2024-2025-1',92),
(3,1,3,'2024-2025-2',79),
(4,2,1,'2023-2024-1',95),
(5,2,4,'2023-2024-1',68),
(6,3,1,'2023-2024-1',55),
(7,3,2,'2024-2025-1',73),
(8,4,4,'2023-2024-1',90),
(9,4,5,'2024-2025-1',85),
(10,5,2,'2024-2025-1',61),
(11,5,8,'2025-2026-1',94),
(12,6,4,'2023-2024-1',77),
(13,6,5,'2024-2025-1',82),
(14,7,7,'2023-2024-2',66),
(15,8,5,'2024-2025-1',58),
(16,8,6,'2024-2025-2',88),
(17,9,4,'2022-2023-2',71),
(18,10,6,'2024-2025-1',93),
(19,11,4,'2022-2023-2',84),
(20,12,6,'2025-2026-1',76);
INSERT INTO kcsj VALUES
(1,1,2,'星期一','1-2节','逸夫楼','A301',60),
(2,2,1,'星期二','3-4节','逸夫楼','A302',55),
(3,3,7,'星期三','1-2节','实验楼','B205',45),
(4,4,5,'星期一','5-6节','教学楼','C101',90),
(5,5,4,'星期四','3-4节','教学楼','C105',50),
(6,6,6,'星期五','1-2节','外语楼','D201',40),
(7,7,3,'星期二','5-6节','实验楼','B210',50),
(8,8,2,'星期三','3-4节','逸夫楼','A303',45),
(9,1,7,'星期四','1-2节','实验楼','B206',40),
(10,4,5,'星期三','5-6节','教学楼','C102',90);
INSERT INTO jxj VALUES
(1,2,'国家励志奖学金',5000.00,'2024-10-15'),
(2,4,'一等奖学金',3000.00,'2024-10-15'),
(3,5,'二等奖学金',2000.00,'2025-10-20'),
(4,10,'一等奖学金',3000.00,'2025-10-20'),
(5,11,'三等奖学金',1000.00,'2023-10-18'),
(6,1,'二等奖学金',2000.00,'2025-10-20'),
(7,9,'三等奖学金',1000.00,'2022-10-19'),
(8,12,'二等奖学金',2000.00,'2026-01-15');
